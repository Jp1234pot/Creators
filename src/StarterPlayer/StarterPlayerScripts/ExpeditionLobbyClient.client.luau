--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Remote = ReplicatedStorage:WaitForChild("RoomSystem"):WaitForChild("Remotes"):WaitForChild("ExpeditionLobby") :: RemoteEvent
local Gui = Instance.new("ScreenGui")
Gui.Name = "ExpeditionLobby"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 30
Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local Panel = Instance.new("Frame")
Panel.Name = "Panel"
Panel.AnchorPoint = Vector2.new(0.5,0.5)
Panel.Position = UDim2.fromScale(0.5,0.5)
Panel.Size = UDim2.new(0.9,0,0,570)
Panel.BackgroundColor3 = Color3.fromRGB(25,29,28)
Panel.BorderSizePixel = 0
Panel.Parent = Gui
local Constraint = Instance.new("UISizeConstraint")
Constraint.MaxSize = Vector2.new(440,570)
Constraint.MinSize = Vector2.new(280,320)
Constraint.Parent = Panel
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0,10)
Corner.Parent = Panel
local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0,14)
Padding.PaddingBottom = UDim.new(0,14)
Padding.PaddingLeft = UDim.new(0,14)
Padding.PaddingRight = UDim.new(0,14)
Padding.Parent = Panel
local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0,7)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Panel
local function label(name: string, text: string, height: number, order: number): TextLabel
 local item = Instance.new("TextLabel")
 item.Name=name item.Size=UDim2.new(1,0,0,height) item.BackgroundTransparency=1
 item.TextColor3=Color3.fromRGB(232,230,216) item.TextSize=14 item.Font=Enum.Font.Gotham
 item.TextXAlignment=Enum.TextXAlignment.Left item.TextWrapped=true item.Text=text
 item.LayoutOrder=order item.Parent=Panel
 return item
end
local function button(name: string, text: string, order: number, callback: ()->(), parent: Instance?): TextButton
 local item=Instance.new("TextButton")
 item.Name=name item.Size=UDim2.new(1,0,0,34) item.BackgroundColor3=Color3.fromRGB(61,75,65)
 item.BorderSizePixel=0 item.TextColor3=Color3.fromRGB(245,243,230) item.TextSize=14
 item.Font=Enum.Font.GothamMedium item.Text=text item.LayoutOrder=order item.Parent=parent or Panel
 local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,6) c.Parent=item
 item.Activated:Connect(callback)
 return item
end
label("Title","ROOM ZERO  /  EXPEDITION",26,1)
local Status=label("Status","Create a party to begin.",30,2)
local Members=label("Members","No active party",58,3)
local InviteText=label("Invitation","",24,4)
local Party: any=nil
local Invitation: any=nil
local Ready=false
local Create: TextButton
local ReadyButton: TextButton
local Start: TextButton
local Leave: TextButton
local Accept: TextButton
local Decline: TextButton
local InviteHeader: TextLabel
local Notice=label("Notice","",25,12)
local InviteButtons: {TextButton}={}
local InviteList: ScrollingFrame
local function clearInvites()
 for _, item in ipairs(InviteButtons) do item:Destroy() end
 table.clear(InviteButtons)
end
local function refresh()
 local inParty=Party~=nil
 Create.Visible=not inParty
 ReadyButton.Visible=inParty
 Start.Visible=inParty and Party.LeaderUserId==LocalPlayer.UserId
 Leave.Visible=inParty
 Accept.Visible=Invitation~=nil
 Decline.Visible=Invitation~=nil
 InviteText.Text=Invitation and ("Invited by "..Invitation.InviterName) or ""
 ReadyButton.Text=Ready and "Set Not Ready" or "Ready"
 if inParty then
  Status.Text="Party  "..Party.Id.."  /  "..tostring(Party.MemberCount).."/"..tostring(Party.MaxPartySize)
  local lines={}
  for _, member in ipairs(Party.Members) do
   table.insert(lines,member.DisplayName.."  ["..(member.IsLeader and "LEADER" or (member.Ready and "READY" or "NOT READY")).."]")
  end
  Members.Text=table.concat(lines,"\n")
  Start.Text=Party.Starting and "Starting..." or "Start Expedition"
  Start.Active=not Party.Starting Start.AutoButtonColor=not Party.Starting
 else
  Status.Text="Create a party to begin." Members.Text="No active party"
 end
 clearInvites()
 local canInvite=inParty and Party.LeaderUserId==LocalPlayer.UserId and Party.MemberCount<Party.MaxPartySize
 InviteHeader.Visible=canInvite
 if canInvite then
  for _, candidate in ipairs(Players:GetPlayers()) do
   if candidate~=LocalPlayer then
    local member=false
    for _, data in ipairs(Party.Members) do if data.UserId==candidate.UserId then member=true break end end
    if not member then
     local target=candidate
     local b=button("Invite_"..tostring(target.UserId),"Invite "..target.DisplayName,13+#InviteButtons,function()
      Remote:FireServer({Action="Invite",TargetUserId=target.UserId})
     end,InviteList)
     table.insert(InviteButtons,b)
    end
   end
  end
 end
end
Create=button("CreateParty","Create Party",5,function() Remote:FireServer({Action="Create"}) end)
ReadyButton=button("Ready","Ready",6,function()
 Ready=not Ready
 Remote:FireServer({Action="Ready",Ready=Ready})
 ReadyButton.Text=Ready and "Set Not Ready" or "Ready"
end)
Start=button("Start","Start Expedition",7,function() Remote:FireServer({Action="Start"}) end)
Leave=button("Leave","Leave Party",8,function() Remote:FireServer({Action="Leave"}) end)
Accept=button("Accept","Accept Invitation",9,function()
 Remote:FireServer({Action="RespondInvite",Accept=true})
 Invitation=nil refresh()
end)
Decline=button("Decline","Decline Invitation",10,function()
 Remote:FireServer({Action="RespondInvite",Accept=false})
 Invitation=nil refresh()
end)
InviteHeader=label("InviteHeader","AVAILABLE PLAYERS",22,11)
InviteList=Instance.new("ScrollingFrame")
InviteList.Name="InviteList"
InviteList.Size=UDim2.new(1,0,0,96)
InviteList.BackgroundTransparency=1
InviteList.BorderSizePixel=0
InviteList.ScrollBarThickness=4
InviteList.AutomaticCanvasSize=Enum.AutomaticSize.Y
InviteList.CanvasSize=UDim2.new(0,0,0,0)
InviteList.ScrollingDirection=Enum.ScrollingDirection.Y
InviteList.LayoutOrder=12
InviteList.Parent=Panel
local InviteLayout=Instance.new("UIListLayout")
InviteLayout.Padding=UDim.new(0,5)
InviteLayout.SortOrder=Enum.SortOrder.LayoutOrder
InviteLayout.Parent=InviteList
Remote.OnClientEvent:Connect(function(data)
 if typeof(data)~="table" then return end
 if data.Type=="State" then
  Party=data.Party Invitation=data.Invitation Ready=false
  if Party then
   for _, member in ipairs(Party.Members) do if member.UserId==LocalPlayer.UserId then Ready=member.Ready end end
  end
  refresh()
 elseif data.Type=="Notice" and typeof(data.Message)=="string" then
  Notice.Text=data.Message
  Notice.TextColor3=data.Success and Color3.fromRGB(145,205,155) or Color3.fromRGB(225,155,145)
 end
end)
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)
refresh()
Remote:FireServer({Action="Sync"})
print("[ExpeditionLobby] Client ready")