--!strict


local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RoomSystem = script.Parent
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local DoorManager = require(RoomSystem:WaitForChild("DoorManager"))
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))

local Remotes = ReplicatedStorage:WaitForChild("RoomSystem"):WaitForChild("Remotes")
local RoomState = Remotes:WaitForChild("RoomState") :: RemoteEvent

local POLL_INTERVAL = 0.15
local EXIT_RADIUS = 6
local SEND_COOLDOWN = 1
local LastNotice: {[Player]: number} = {}
local TransitionLock: {[Player]: boolean} = {}

local function Send(Player: Player, Status: string, Room: Model?, Reason: string?)
	RoomState:FireClient(Player, {
		Status = Status,
		RoomName = Room and Room.Name or nil,
		Reason = Reason,
	})
end

local function GetRoot(Player: Player): BasePart?
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if Root and Root:IsA("BasePart") then
		return Root
	end
	return nil
end

local function Notify(Player: Player, Status: string, Room: Model?, Reason: string?)
	local Now = os.clock()
	if Now - (LastNotice[Player] or 0) < SEND_COOLDOWN then
		return
	end
	LastNotice[Player] = Now
	Send(Player, Status, Room, Reason)
end

local function TryDoorTransition(Player: Player, SourceRoom: Model, Root: BasePart, RouteId: string): boolean
	local Doors = SourceRoom:FindFirstChild("Doors")
	if not Doors or not Doors:IsA("Folder") then
		return false
	end

	for _, Door in ipairs(Doors:GetChildren()) do
		if not Door:IsA("Model") then
			continue
		end
		local ExitPoint = DoorManager.GetExitPoint(SourceRoom, Door.Name)
		if not ExitPoint or (Root.Position - ExitPoint.Position).Magnitude > EXIT_RADIUS then
			continue
		end

		local TargetRoom = DoorManager.GetConnectedRoom(SourceRoom, Door.Name)
		if not TargetRoom then
			continue
		end
		if RouteManager.GetRoomRoute(TargetRoom) ~= RouteId then
			Notify(Player, "Blocked", SourceRoom, "That doorway is not part of your team's route.")
			return false
		end

		local Entered, Error = OccupancyManager.Enter(Player, TargetRoom)
		if not Entered then
			if Error == "Room is at capacity" then
				Notify(Player, "Blocked", SourceRoom, "The next room is currently full.")
			end
			return false
		end

		local Updated, UpdateError = RouteManager.SetCurrentRoom(RouteId, TargetRoom)
		if not Updated then
			OccupancyManager.Leave(Player)
			local RootSource = SourceRoom:FindFirstChild("Bounds")
			if RootSource and RootSource:IsA("BasePart") then
				Root.CFrame = RootSource.CFrame
				OccupancyManager.Enter(Player, SourceRoom)
			end
			warn("[RoomTransition] Route update failed: " .. tostring(UpdateError))
			return false
		end

		Send(Player, "Entered", TargetRoom, nil)
		return true
	end
	return false
end

local function UpdatePlayer(Player: Player)
	local RouteId = OccupancyManager.GetPlayerRoute(Player)
	if not RouteId then
		return
	end
	local Root = GetRoot(Player)
	if not Root then
		return
	end

	local CurrentRoom = OccupancyManager.GetRoom(Player)
	if not CurrentRoom then
		local Ok = OccupancyManager.UpdatePlayer(Player)
		if Ok then
			Send(Player, "Entered", OccupancyManager.GetRoom(Player), nil)
		end
		return
	end

	if TransitionLock[Player] then
		return
	end
	TransitionLock[Player] = true
	local Ok, Error = pcall(TryDoorTransition, Player, CurrentRoom, Root, RouteId)
	TransitionLock[Player] = nil
	if not Ok then
		warn("[RoomTransition] " .. tostring(Error))
	end
end

Players.PlayerRemoving:Connect(function(Player)
	LastNotice[Player] = nil
	TransitionLock[Player] = nil
	OccupancyManager.RemovePlayer(Player)
end)

task.spawn(function()
	while script.Parent do
		script:SetAttribute("TickCount", (script:GetAttribute("TickCount") or 0) + 1)
		for _, Player in ipairs(Players:GetPlayers()) do
			UpdatePlayer(Player)
		end
		task.wait(POLL_INTERVAL)
	end
end)
