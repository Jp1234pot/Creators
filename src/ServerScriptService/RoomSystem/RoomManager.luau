--!strict

local Workspace = game:GetService("Workspace")

local RoomSystem = script.Parent
local RoomRegistry = require(RoomSystem:WaitForChild("RoomRegistry"))
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local ObjectManager = require(RoomSystem:WaitForChild("ObjectManager"))
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))
local BasicRoom = require(RoomSystem:WaitForChild("Controllers"):WaitForChild("BasicRoom"))

local ActiveRooms = Workspace:WaitForChild("ActiveRooms")
local RoomManager = {}

local function GetEntryPoint(Room: Model): BasePart?
	local Points = Room:FindFirstChild("Points")
	if not Points or not Points:IsA("Folder") then
		return nil
	end
	local EntryPoint = Points:FindFirstChild("EntryPoint")
	if EntryPoint and EntryPoint:IsA("BasePart") then
		return EntryPoint
	end
	return nil
end

local function PrepareRoom(Room: Model, RoomId: string)
	Room.Name = RoomId
	Room:SetAttribute("IsGeneratedRoom", true)
	Room:SetAttribute("RoomState", "Loading")
end

local function InitializeRoom(Room: Model): (boolean, string?)
	Room.Parent = ActiveRooms
	local Initialized, Error = BasicRoom.Initialize(Room)
	if not Initialized then
		Room:Destroy()
		return false, Error
	end
	Room:SetAttribute("RoomState", "Ready")
	return true, nil
end

function RoomManager.Generate(RoomId: string, TargetPivot: CFrame): (Model?, string?)
	if typeof(TargetPivot) ~= "CFrame" then
		return nil, "Invalid target pivot CFrame"
	end
	RoomRegistry.Refresh()
	local Template = RoomRegistry.GetById(RoomId)
	if not Template then
		return nil, "Room template not found or invalid: " .. RoomId
	end

	local Room = Template:Clone()
	PrepareRoom(Room, RoomId)
	Room:PivotTo(TargetPivot)
	local Initialized, Error = InitializeRoom(Room)
	if not Initialized then
		return nil, Error
	end
	return Room, nil
end

function RoomManager.GenerateAtEntry(
	RoomId: string,
	TargetEntry: CFrame
): (Model?, string?)
	if typeof(TargetEntry) ~= "CFrame" then
		return nil, "Invalid target entry CFrame"
	end
	RoomRegistry.Refresh()
	local Template = RoomRegistry.GetById(RoomId)
	if not Template then
		return nil, "Room template not found or invalid: " .. RoomId
	end

	local EntryPoint = GetEntryPoint(Template)
	if not EntryPoint then
		return nil, "Template has no valid EntryPoint"
	end

	local TemplatePivot = Template:GetPivot()
	local PivotToEntry = TemplatePivot:ToObjectSpace(EntryPoint.CFrame)
	local TargetPivot = TargetEntry * PivotToEntry:Inverse()
	local Room = Template:Clone()
	PrepareRoom(Room, RoomId)
	Room:PivotTo(TargetPivot)

	local Initialized, Error = InitializeRoom(Room)
	if not Initialized then
		return nil, Error
	end
	return Room, nil
end

function RoomManager.GetActiveRooms(): {Model}
	local Rooms = {}
	for _, Room in ipairs(ActiveRooms:GetChildren()) do
		if Room:IsA("Model")
			and Room:GetAttribute("IsGeneratedRoom") == true then
			table.insert(Rooms, Room)
		end
	end
	return Rooms
end

function RoomManager.SetActive(Room: Model): (boolean, string?)
	if Room.Parent ~= ActiveRooms
		or Room:GetAttribute("IsGeneratedRoom") ~= true then
		return false, "Room is not managed by RoomManager"
	end
	return BasicRoom.Activate(Room)
end

function RoomManager.SetInactive(Room: Model): (boolean, string?)
	if Room.Parent ~= ActiveRooms
		or Room:GetAttribute("IsGeneratedRoom") ~= true then
		return false, "Room is not managed by RoomManager"
	end
	return BasicRoom.Deactivate(Room)
end

local function ClearDoorLinks(Room: Model)
	for _, Candidate in ipairs(ActiveRooms:GetChildren()) do
		if not Candidate:IsA("Model") then
			continue
		end
		local Doors = Candidate:FindFirstChild("Doors")
		if not Doors or not Doors:IsA("Folder") then
			continue
		end
		for _, Door in ipairs(Doors:GetChildren()) do
			if not Door:IsA("Model") then
				continue
			end
			local Link = Door:FindFirstChild("ConnectedRoom")
			if Link and Link:IsA("ObjectValue") and (Link.Value == Room or Candidate == Room) then
				Link.Value = nil
				Door:SetAttribute("ConnectedRoomId", nil)
				Door:SetAttribute("IsConnected", nil)
			end
		end
		if Candidate == Room then
			Candidate:SetAttribute("HasDoorConnection", nil)
			Candidate:SetAttribute("ConnectedFromRoomId", nil)
			Candidate:SetAttribute("ConnectedFromDoor", nil)
		end
	end
end

function RoomManager.Unload(Room: Model): (boolean, string?)
	if Room.Parent ~= ActiveRooms
		or Room:GetAttribute("IsGeneratedRoom") ~= true then
		return false, "Room is not managed by RoomManager"
	end

	ClearDoorLinks(Room)

	local RouteId = RouteManager.GetRoomRoute(Room)
	if RouteId then
		local Removed, Error = RouteManager.RemoveRoom(Room)
		if not Removed then
			return false, Error
		end
	end

	OccupancyManager.CleanupRoom(Room)
	ObjectManager.ClearRoom(Room)
	local Cleaned, CleanupError = BasicRoom.Cleanup(Room)
	if not Cleaned then
		return false, CleanupError
	end

	Room:SetAttribute("RoomState", "Unloading")
	Room:Destroy()
	return true, nil
end

return RoomManager