--!strict

local Workspace = game:GetService("Workspace")
local RoomSystem = script.Parent
local RoomManager = require(RoomSystem:WaitForChild("RoomManager"))
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))

local ActiveRooms = Workspace:WaitForChild("ActiveRooms")
local DoorManager = {}

local function IsGeneratedRoom(Room: Model): boolean
	return Room.Parent == ActiveRooms
		and Room:GetAttribute("IsGeneratedRoom") == true
		and Room:GetAttribute("RoomState") ~= "Unloading"
end

local function GetDoor(Room: Model, DoorName: string): Model?
	local Doors = Room:FindFirstChild("Doors")
	if not Doors or not Doors:IsA("Folder") then
		return nil
	end
	local Door = Doors:FindFirstChild(DoorName)
	if Door and Door:IsA("Model") then
		return Door
	end
	return nil
end

local function GetExitPoint(Room: Model, DoorName: string): BasePart?
	local Door = GetDoor(Room, DoorName)
	if not Door then
		return nil
	end
	local ExitPoint = Door:FindFirstChild("ExitPoint")
	if ExitPoint and ExitPoint:IsA("BasePart") then
		return ExitPoint
	end
	return nil
end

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

local function GetConnectionValue(Door: Model): ObjectValue?
	local Value = Door:FindFirstChild("ConnectedRoom")
	if Value and Value:IsA("ObjectValue") then
		return Value
	end
	return nil
end

function DoorManager.GetTargetEntryCFrame(
	SourceRoom: Model,
	DoorName: string,
	TargetRoom: Model
): (CFrame?, string?)
	if not IsGeneratedRoom(SourceRoom) or not IsGeneratedRoom(TargetRoom) then
		return nil, "Both rooms must be active generated rooms"
	end
	if SourceRoom == TargetRoom then
		return nil, "A room cannot connect to itself"
	end

	local ExitPoint = GetExitPoint(SourceRoom, DoorName)
	if not ExitPoint then
		return nil, "Source door has no valid ExitPoint: " .. DoorName
	end
	if not GetEntryPoint(TargetRoom) then
		return nil, "Target room has no valid EntryPoint"
	end

	return ExitPoint.CFrame * CFrame.Angles(0, math.pi, 0), nil
end

function DoorManager.Connect(
	SourceRoom: Model,
	DoorName: string,
	TargetRoom: Model
): (boolean, string?)
	if not IsGeneratedRoom(SourceRoom) or not IsGeneratedRoom(TargetRoom) then
		return false, "Both rooms must be active generated rooms"
	end

	local SourceDoor = GetDoor(SourceRoom, DoorName)
	if not SourceDoor then
		return false, "Source door not found: " .. DoorName
	end
	if SourceDoor:GetAttribute("IsConnected") == true then
		return false, "Source door is already connected"
	end

	local TargetEntry, Error = DoorManager.GetTargetEntryCFrame(
		SourceRoom,
		DoorName,
		TargetRoom
	)
	if not TargetEntry then
		return false, Error
	end

	local EntryPoint = GetEntryPoint(TargetRoom)
	if not EntryPoint then
		return false, "Target EntryPoint disappeared"
	end

	local PivotToEntry = TargetRoom:GetPivot():ToObjectSpace(EntryPoint.CFrame)
	TargetRoom:PivotTo(TargetEntry * PivotToEntry:Inverse())

	local Connection = GetConnectionValue(SourceDoor)
	if not Connection then
		Connection = Instance.new("ObjectValue")
		Connection.Name = "ConnectedRoom"
		Connection.Parent = SourceDoor
	end
	Connection.Value = TargetRoom

	SourceDoor:SetAttribute("ConnectedRoomId", TargetRoom:GetAttribute("RoomId"))
	SourceDoor:SetAttribute("IsConnected", true)
	SourceRoom:SetAttribute("HasDoorConnection", true)
	TargetRoom:SetAttribute("HasDoorConnection", true)
	TargetRoom:SetAttribute("ConnectedFromRoomId", SourceRoom:GetAttribute("RoomId"))
	TargetRoom:SetAttribute("ConnectedFromDoor", DoorName)

	return true, nil
end

function DoorManager.GetConnectedRoom(SourceRoom: Model, DoorName: string): Model?
	if not IsGeneratedRoom(SourceRoom) then
		return nil
	end
	local Door = GetDoor(SourceRoom, DoorName)
	if not Door or Door:GetAttribute("IsConnected") ~= true then
		return nil
	end
	local Connection = GetConnectionValue(Door)
	local Target = Connection and Connection.Value
	if Target and Target:IsA("Model") and IsGeneratedRoom(Target) then
		return Target
	end
	return nil
end

function DoorManager.GenerateFromDoor(
	SourceRoom: Model,
	DoorName: string,
	TargetRoomId: string
): (Model?, string?)
	if not IsGeneratedRoom(SourceRoom) then
		return nil, "Source room is not an active generated room"
	end

	local SourceDoor = GetDoor(SourceRoom, DoorName)
	if not SourceDoor then
		return nil, "Source door not found: " .. DoorName
	end
	if SourceDoor:GetAttribute("IsConnected") == true then
		return nil, "Source door is already connected"
	end

	local ExitPoint = GetExitPoint(SourceRoom, DoorName)
	if not ExitPoint then
		return nil, "Source door has no valid ExitPoint: " .. DoorName
	end

	local TargetEntry = ExitPoint.CFrame * CFrame.Angles(0, math.pi, 0)
	local TargetRoom, Error = RoomManager.GenerateAtEntry(TargetRoomId, TargetEntry)
	if not TargetRoom then
		return nil, Error
	end

	local Connected, ConnectError = DoorManager.Connect(SourceRoom, DoorName, TargetRoom)
	if not Connected then
		RoomManager.Unload(TargetRoom)
		return nil, ConnectError
	end
	return TargetRoom, nil
end

function DoorManager.GenerateFromRoute(
	RouteId: string,
	SourceRoom: Model,
	DoorName: string,
	TargetRoomId: string
): (Model?, string?)
	if RouteManager.GetRoomRoute(SourceRoom) ~= RouteId then
		return nil, "Source room does not belong to route: " .. RouteId
	end

	local TargetRoom, Error = DoorManager.GenerateFromDoor(
		SourceRoom,
		DoorName,
		TargetRoomId
	)
	if not TargetRoom then
		return nil, Error
	end

	local Added, AddError = RouteManager.AddRoom(RouteId, TargetRoom)
	if not Added then
		RoomManager.Unload(TargetRoom)
		return nil, AddError
	end
	return TargetRoom, nil
end

function DoorManager.GetExitPoint(Room: Model, DoorName: string): BasePart?
	return GetExitPoint(Room, DoorName)
end

return DoorManager