--!strict

local Players = game:GetService("Players")

local RoomSystem = script.Parent
local RoomManager = require(RoomSystem:WaitForChild("RoomManager"))
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local RouteAssignmentService = require(RoomSystem:WaitForChild("RouteAssignmentService"))
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))

local ExpeditionService = {}

type ExpeditionData = {
	Id: string,
	TeamId: string,
	RouteId: string,
	Members: {[Player]: boolean},
	CharacterConnections: {[Player]: RBXScriptConnection},
	Ending: boolean,
}

local Expeditions: {[string]: ExpeditionData} = {}
local PlayerExpeditions: {[Player]: string} = {}
local NextWorldSlot = 0

local DEFAULT_START_ROOM = "MainHall_01"
local WORLD_SLOT_SPACING = 512
local CHARACTER_LOAD_TIMEOUT = 10

local function IsValidId(Value: any): boolean
	return typeof(Value) == "string"
		and #Value > 0
		and #Value <= 48
		and string.match(Value, "^[%w_%-]+$") ~= nil
end

local function GetEntryPoint(Room: Model): BasePart?
	local Points = Room:FindFirstChild("Points")
	local EntryPoint = Points and Points:FindFirstChild("EntryPoint")
	if EntryPoint and EntryPoint:IsA("BasePart") then
		return EntryPoint
	end
	return nil
end

local function PlaceCharacter(Player: Player, Expedition: ExpeditionData, Character: Model)
	local Root = Character:WaitForChild("HumanoidRootPart", CHARACTER_LOAD_TIMEOUT)
	if not Root or not Root:IsA("BasePart") then
		warn("[ExpeditionService] Character root timed out for " .. Player.Name)
		return
	end

	if Expedition.Ending
		or Expeditions[Expedition.Id] ~= Expedition
		or not Expedition.Members[Player]
		or Player.Character ~= Character then
		return
	end

	local CurrentRoom = RouteManager.GetCurrentRoom(Expedition.RouteId)
	if not CurrentRoom then
		warn("[ExpeditionService] No current room for expedition " .. Expedition.Id)
		return
	end

	local EntryPoint = GetEntryPoint(CurrentRoom)
	if not EntryPoint then
		warn("[ExpeditionService] Current room has no EntryPoint: " .. CurrentRoom.Name)
		return
	end

	(Root :: BasePart).CFrame = EntryPoint.CFrame * CFrame.new(0, 3, 0)
	task.wait()

	if Expedition.Ending
		or Expeditions[Expedition.Id] ~= Expedition
		or not Expedition.Members[Player]
		or Player.Character ~= Character then
		return
	end

	local Entered, Error = OccupancyManager.UpdatePlayer(Player)
	if not Entered then
		warn("[ExpeditionService] Initial occupancy failed for " .. Player.Name .. ": " .. tostring(Error))
	end
end

local function AttachPlayer(Expedition: ExpeditionData, Player: Player)
	local Existing = Expedition.CharacterConnections[Player]
	if Existing then
		Existing:Disconnect()
	end
	Expedition.CharacterConnections[Player] = Player.CharacterAdded:Connect(function(Character)
		task.spawn(PlaceCharacter, Player, Expedition, Character)
	end)
	local Character = Player.Character
	if Character then
		task.spawn(PlaceCharacter, Player, Expedition, Character)
	end
end

local function DetachPlayer(Expedition: ExpeditionData, Player: Player)
	local Connection = Expedition.CharacterConnections[Player]
	if Connection then
		Connection:Disconnect()
		Expedition.CharacterConnections[Player] = nil
	end
	Expedition.Members[Player] = nil
	PlayerExpeditions[Player] = nil
	RouteAssignmentService.RemoveTeamMember(Player)
end

function ExpeditionService.StartExpedition(
	ExpeditionId: string,
	Members: {Player},
	StartRoomId: string?
): (boolean, string?)
	if not IsValidId(ExpeditionId) then
		return false, "ExpeditionId must be 1-48 letters, numbers, underscores or hyphens"
	end
	if Expeditions[ExpeditionId] then
		return false, "Expedition already exists"
	end
	if typeof(Members) ~= "table" or #Members == 0 then
		return false, "Expedition requires at least one player"
	end

	local UniqueMembers: {[Player]: boolean} = {}
	for _, Player in ipairs(Members) do
		if typeof(Player) ~= "Instance" or not Player:IsA("Player") or Player.Parent ~= Players then
			return false, "All expedition members must be connected Players"
		end
		if UniqueMembers[Player] then
			return false, "Duplicate player in expedition member list"
		end
		if PlayerExpeditions[Player] or RouteAssignmentService.GetPlayerTeam(Player) then
			return false, Player.Name .. " already belongs to an expedition team"
		end
		UniqueMembers[Player] = true
	end

	local RoomId = StartRoomId or DEFAULT_START_ROOM
	if typeof(RoomId) ~= "string" or RoomId == "" then
		return false, "Invalid starting room id"
	end

	local RouteId = "EXP_" .. ExpeditionId
	local TeamId = ExpeditionId
	local CreatedRoute, RouteError = RouteManager.CreateRoute(RouteId, TeamId)
	if not CreatedRoute then
		return false, RouteError
	end

	NextWorldSlot += 1
	local StartPivot = CFrame.new((NextWorldSlot - 1) * WORLD_SLOT_SPACING, 0, 0)
	local StartRoom, RoomError = RoomManager.Generate(RoomId, StartPivot)
	if not StartRoom then
		RouteManager.RemoveRoute(RouteId)
		return false, RoomError
	end

	local AddedRoom, AddRoomError = RouteManager.AddRoom(RouteId, StartRoom)
	if not AddedRoom then
		RoomManager.Unload(StartRoom)
		RouteManager.RemoveRoute(RouteId)
		return false, AddRoomError
	end

	local Expedition: ExpeditionData = {
		Id = ExpeditionId,
		TeamId = TeamId,
		RouteId = RouteId,
		Members = {},
		CharacterConnections = {},
		Ending = false,
	}

	local Registered: {Player} = {}
	for _, Player in ipairs(Members) do
		local RegisteredOk, RegisterError = RouteAssignmentService.RegisterTeamMember(TeamId, Player)
		if not RegisteredOk then
			for _, RegisteredPlayer in ipairs(Registered) do
				RouteAssignmentService.RemoveTeamMember(RegisteredPlayer)
			end
			RoomManager.Unload(StartRoom)
			RouteManager.RemoveRoute(RouteId)
			return false, RegisterError
		end
		table.insert(Registered, Player)
	end

	local Assigned, AssignmentErrors = RouteAssignmentService.AssignTeamToRoute(TeamId, RouteId)
	if Assigned ~= #Members then
		for _, RegisteredPlayer in ipairs(Registered) do
			RouteAssignmentService.RemoveTeamMember(RegisteredPlayer)
		end
		RoomManager.Unload(StartRoom)
		RouteManager.RemoveRoute(RouteId)
		return false, "Could not assign every expedition member: " .. table.concat(AssignmentErrors, "; ")
	end

	Expeditions[ExpeditionId] = Expedition
	for _, Player in ipairs(Members) do
		Expedition.Members[Player] = true
		PlayerExpeditions[Player] = ExpeditionId
		AttachPlayer(Expedition, Player)
	end
	return true, nil
end

function ExpeditionService.AddPlayer(ExpeditionId: string, Player: Player): (boolean, string?)
	local Expedition = Expeditions[ExpeditionId]
	if not Expedition or Expedition.Ending then
		return false, "Expedition does not exist or is ending"
	end
	if Player.Parent ~= Players then
		return false, "Player is not connected"
	end
	if Expedition.Members[Player] or PlayerExpeditions[Player]
		or RouteAssignmentService.GetPlayerTeam(Player) then
		return false, "Player already belongs to an expedition team"
	end

	local Registered, RegisterError = RouteAssignmentService.RegisterTeamMember(Expedition.TeamId, Player)
	if not Registered then
		return false, RegisterError
	end
	local Assigned, AssignError = RouteAssignmentService.AssignPlayerToRoute(Player, Expedition.RouteId)
	if not Assigned then
		RouteAssignmentService.RemoveTeamMember(Player)
		return false, AssignError
	end

	Expedition.Members[Player] = true
	PlayerExpeditions[Player] = ExpeditionId
	AttachPlayer(Expedition, Player)
	return true, nil
end

function ExpeditionService.RemovePlayer(ExpeditionId: string, Player: Player): (boolean, string?)
	local Expedition = Expeditions[ExpeditionId]
	if not Expedition or not Expedition.Members[Player] then
		return false, "Player is not a member of this expedition"
	end
	DetachPlayer(Expedition, Player)
	if next(Expedition.Members) == nil then
		return ExpeditionService.EndExpedition(ExpeditionId)
	end
	return true, nil
end

function ExpeditionService.EndExpedition(ExpeditionId: string): (boolean, string?)
	local Expedition = Expeditions[ExpeditionId]
	if not Expedition then
		return false, "Expedition does not exist"
	end
	if Expedition.Ending then
		return false, "Expedition is already ending"
	end
	Expedition.Ending = true

	local Members = {}
	for Player in pairs(Expedition.Members) do
		table.insert(Members, Player)
	end
	for _, Player in ipairs(Members) do
		DetachPlayer(Expedition, Player)
	end

	local Rooms = RouteManager.GetRooms(Expedition.RouteId)
	local Errors = {}
	for _, Room in ipairs(Rooms) do
		local Unloaded, UnloadError = RoomManager.Unload(Room)
		if not Unloaded then
			table.insert(Errors, tostring(UnloadError))
		end
	end
	if #Errors > 0 then
		Expedition.Ending = false
		return false, "Room cleanup failed: " .. table.concat(Errors, "; ")
	end

	RouteManager.RemoveRoute(Expedition.RouteId)
	Expeditions[ExpeditionId] = nil
	return true, nil
end

function ExpeditionService.GetPlayerExpedition(Player: Player): string?
	return PlayerExpeditions[Player]
end

function ExpeditionService.GetExpedition(ExpeditionId: string)
	local Expedition = Expeditions[ExpeditionId]
	if not Expedition then
		return nil
	end
	local MemberCount = 0
	for _ in pairs(Expedition.Members) do
		MemberCount += 1
	end
	local CurrentRoom = RouteManager.GetCurrentRoom(Expedition.RouteId)
	return {
		Id = Expedition.Id,
		TeamId = Expedition.TeamId,
		RouteId = Expedition.RouteId,
		MemberCount = MemberCount,
		CurrentRoomName = CurrentRoom and CurrentRoom.Name or nil,
	}
end

Players.PlayerRemoving:Connect(function(Player)
	local ExpeditionId = PlayerExpeditions[Player]
	if ExpeditionId then
		ExpeditionService.RemovePlayer(ExpeditionId, Player)
	end
end)

return ExpeditionService