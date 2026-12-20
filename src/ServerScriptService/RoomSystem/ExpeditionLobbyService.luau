--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoomSystem = script.Parent
local ExpeditionService = require(RoomSystem:WaitForChild("ExpeditionService"))
local Remote = ReplicatedStorage:WaitForChild("RoomSystem"):WaitForChild("Remotes"):WaitForChild("ExpeditionLobby") :: RemoteEvent
local MAX_SIZE = 4
local INVITE_SECONDS = 45
local COOLDOWN = 0.35
type Party = {Id: string, Leader: Player, Members: {[Player]: boolean}, Ready: {[Player]: boolean}, Starting: boolean}
local Parties: {[string]: Party} = {}
local PlayerParty: {[Player]: string} = {}
local Invites: {[Player]: {PartyId: string, Inviter: Player, Expires: number}} = {}
local LastRequest: {[Player]: number} = {}
local Serial = 0

local function count(P: Party): number
 local n = 0
 for member in pairs(P.Members) do if member.Parent == Players then n += 1 end end
 return n
end
local function snapshot(P: Party)
 local members = {}
 for member in pairs(P.Members) do
  if member.Parent == Players then
   table.insert(members, {UserId=member.UserId, Name=member.Name, DisplayName=member.DisplayName, Ready=P.Ready[member] == true, IsLeader=member == P.Leader})
  end
 end
 table.sort(members, function(a,b) if a.IsLeader ~= b.IsLeader then return a.IsLeader end return a.Name < b.Name end)
 return {Id=P.Id, LeaderUserId=P.Leader.UserId, Members=members, MemberCount=#members, MaxPartySize=MAX_SIZE, Starting=P.Starting}
end
local function state(player: Player)
 local id = PlayerParty[player]
 local party = id and Parties[id]
 local invite = Invites[player]
 local payload = nil
 if invite and invite.Expires > os.clock() and Parties[invite.PartyId] then
  payload = {PartyId=invite.PartyId, InviterName=invite.Inviter.DisplayName, InviterUserId=invite.Inviter.UserId}
 elseif invite then Invites[player] = nil end
 Remote:FireClient(player, {Type="State", Party=party and snapshot(party) or nil, Invitation=payload})
end
local function broadcast(party: Party)
 for member in pairs(party.Members) do if member.Parent == Players then state(member) end end
end
local function notice(player: Player, message: string, success: boolean?)
 Remote:FireClient(player, {Type="Notice", Message=message, Success=success == true})
end
local function getParty(player: Player): Party?
 local id = PlayerParty[player]
 return id and Parties[id] or nil
end
local function removeMember(party: Party, player: Player)
 party.Members[player] = nil
 party.Ready[player] = nil
 PlayerParty[player] = nil
 if party.Leader == player then
  local nextLeader: Player? = nil
  for candidate in pairs(party.Members) do
   if candidate.Parent == Players and (not nextLeader or candidate.UserId < nextLeader.UserId) then nextLeader = candidate end
  end
  if nextLeader then party.Leader = nextLeader end
 end
 if next(party.Members) == nil then Parties[party.Id] = nil else broadcast(party) end
 state(player)
end
local function handle(player: Player, request: any)
 if typeof(request) ~= "table" or typeof(request.Action) ~= "string" then return end
 local now = os.clock()
 if now - (LastRequest[player] or 0) < COOLDOWN then return end
 LastRequest[player] = now
 local action = request.Action
 local party = getParty(player)
 if action == "Sync" then state(player) return end
 if action == "Create" then
  if party then notice(player, "You are already in a party.") return end
  Serial += 1
  local id = "PARTY_" .. tostring(Serial) .. "_" .. tostring(player.UserId)
  local created: Party = {Id=id, Leader=player, Members={[player]=true}, Ready={[player]=false}, Starting=false}
  Parties[id] = created
  PlayerParty[player] = id
  Invites[player] = nil
  broadcast(created)
 elseif action == "Leave" then
  if not party or party.Starting then notice(player, "You cannot leave right now.") return end
  removeMember(party, player)
 elseif action == "Invite" then
  if not party or party.Leader ~= player or party.Starting then notice(player, "Only the party leader can invite players.") return end
  if count(party) >= MAX_SIZE then notice(player, "The party is full.") return end
  local targetId = request.TargetUserId
  if typeof(targetId) ~= "number" or targetId % 1 ~= 0 then return end
  local target = Players:GetPlayerByUserId(targetId)
  if not target or target == player then notice(player, "That player is unavailable.") return end
  if PlayerParty[target] then notice(player, "That player is already in a party.") return end
  Invites[target] = {PartyId=party.Id, Inviter=player, Expires=now+INVITE_SECONDS}
  state(target)
  notice(player, "Invitation sent to " .. target.DisplayName .. ".", true)
 elseif action == "RespondInvite" then
  local invite = Invites[player]
  if not invite or invite.Expires <= now then
   Invites[player] = nil
   notice(player, "That invitation has expired.")
   state(player)
   return
  end
  if request.Accept ~= true then Invites[player] = nil state(player) return end
  local invitedParty = Parties[invite.PartyId]
  if not invitedParty or invitedParty.Starting or PlayerParty[player] or count(invitedParty) >= MAX_SIZE then
   Invites[player] = nil
   notice(player, "You can no longer join that party.")
   state(player)
   return
  end
  invitedParty.Members[player] = true
  invitedParty.Ready[player] = false
  PlayerParty[player] = invitedParty.Id
  Invites[player] = nil
  broadcast(invitedParty)
 elseif action == "Ready" then
  if not party or party.Starting then return end
  party.Ready[player] = request.Ready == true
  broadcast(party)
 elseif action == "Start" then
  if not party or party.Leader ~= player or party.Starting then notice(player, "Only the party leader can start the expedition.") return end
  local members = {}
  for member in pairs(party.Members) do
   if member.Parent ~= Players then notice(player, "A party member disconnected. Try again.") return end
   if member ~= party.Leader and party.Ready[member] ~= true then notice(player, "Every other member must be ready.") return end
   table.insert(members, member)
  end
  party.Starting = true
  broadcast(party)
  local expeditionId = "RUN_" .. tostring(party.Leader.UserId) .. "_" .. tostring(math.floor(os.clock()*1000))
  local started, err = ExpeditionService.StartExpedition(expeditionId, members)
  if not started then
   party.Starting = false
   broadcast(party)
   notice(player, "Expedition could not start: " .. tostring(err))
   return
  end
  Parties[party.Id] = nil
  for _, member in ipairs(members) do
   PlayerParty[member] = nil
   Invites[member] = nil
   state(member)
   notice(member, "Expedition started.", true)
  end
 end
end
Remote.OnServerEvent:Connect(function(player, request)
 local ok, err = pcall(handle, player, request)
 if not ok then warn("[ExpeditionLobby] " .. tostring(err)) notice(player, "Lobby request failed.") end
end)
Players.PlayerRemoving:Connect(function(player)
 LastRequest[player] = nil
 Invites[player] = nil
 local party = getParty(player)
 if party then removeMember(party, player) end
 for target, invite in pairs(Invites) do
  if invite.Inviter == player then Invites[target] = nil state(target) end
 end
end)
Players.PlayerAdded:Connect(function(player) task.defer(state, player) end)
for _, player in ipairs(Players:GetPlayers()) do task.defer(state, player) end
print("[ExpeditionLobby] Server-authoritative party service ready")
return {}