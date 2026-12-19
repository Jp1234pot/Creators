--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RoomSystem = script.Parent
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local DoorManager = require(RoomSystem:WaitForChild("DoorManager"))

local Remotes = ReplicatedStorage:WaitForChild("RoomSystem"):WaitForChild("Remotes")
local RequestRoomEntry = Remotes:WaitForChild("RequestRoomEntry") :: RemoteEvent
local RoomState = Remotes:WaitForChild("RoomState") :: RemoteEvent

local Accumulator = 0
local UpdateInterval = 0.5
local MaxEntryDistance = 12

local function HandleEntry(Player: Player, DoorName: any)
	if typeof(DoorName) ~= "string" or #DoorName < 1 or #DoorName > 48 then
		return
	end

	local RouteId = OccupancyManager.GetPlayerRoute(Player)
	local SourceRoom = OccupancyManager.GetRoom(Player)
	if not RouteId or not SourceRoom then
		return
	end

	local TargetRoom = DoorManager.GetConnectedRoom(SourceRoom, DoorName)
	if not TargetRoom or RouteManager.GetRoomRoute(TargetRoom) ~= RouteId then
		return
	end

	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	local Points = TargetRoom:FindFirstChild("Points")
	local EntryPoint = Points and Points:FindFirstChild("EntryPoint")
	if not Root or not Root:IsA("BasePart")
		or not EntryPoint or not EntryPoint:IsA("BasePart") then
		return
	end

	if (Root.Position - EntryPoint.Position).Magnitude > MaxEntryDistance then
		return
	end

	local Entered = OccupancyManager.Enter(Player, TargetRoom)
	if not Entered then
		return
	end

	RouteManager.SetCurrentRoom(RouteId, TargetRoom)
	RoomState:FireClient(Player, TargetRoom.Name)
end

RequestRoomEntry.OnServerEvent:Connect(HandleEntry)

Players.PlayerRemoving:Connect(function(Player)
	OccupancyManager.RemovePlayer(Player)
end)

RunService.Heartbeat:Connect(function(DeltaTime)
	Accumulator += DeltaTime
	if Accumulator < UpdateInterval then
		return
	end
	Accumulator = 0

	for _, Player in ipairs(Players:GetPlayers()) do
		if not OccupancyManager.GetRoom(Player) then
			OccupancyManager.UpdatePlayer(Player)
		end
	end
end)