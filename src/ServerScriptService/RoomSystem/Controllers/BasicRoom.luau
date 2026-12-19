--!strict

local Workspace = game:GetService("Workspace")
local ActiveRooms = Workspace:WaitForChild("ActiveRooms")

local BasicRoom = {}

type RoomData = {
	State: string,
	InitializedAt: number,
}

local RoomDataByModel: {[Model]: RoomData} = {}

local function IsManagedRoom(Room: Model): boolean
	return Room:IsA("Model")
		and Room.Parent == ActiveRooms
		and Room:GetAttribute("IsGeneratedRoom") == true
end

local function ValidateRoom(Room: Model): (boolean, string?)
	if not IsManagedRoom(Room) then
		return false, "Room must be an active generated room"
	end

	local Bounds = Room:FindFirstChild("Bounds")
	local Geometry = Room:FindFirstChild("Geometry")
	local Doors = Room:FindFirstChild("Doors")
	local Points = Room:FindFirstChild("Points")

	if not Bounds or not Bounds:IsA("BasePart") then
		return false, "Room is missing a valid Bounds part"
	end
	if not Geometry or not Geometry:IsA("Folder") then
		return false, "Room is missing Geometry folder"
	end
	if not Doors or not Doors:IsA("Folder") then
		return false, "Room is missing Doors folder"
	end
	if not Points or not Points:IsA("Folder") then
		return false, "Room is missing Points folder"
	end

	local EntryPoint = Points:FindFirstChild("EntryPoint")
	if not EntryPoint or not EntryPoint:IsA("BasePart") then
		return false, "Room is missing a valid EntryPoint"
	end

	return true, nil
end

function BasicRoom.Initialize(Room: Model): (boolean, string?)
	local Valid, Error = ValidateRoom(Room)
	if not Valid then
		return false, Error
	end

	if RoomDataByModel[Room] then
		return true, nil
	end

	RoomDataByModel[Room] = {
		State = "Ready",
		InitializedAt = os.clock(),
	}

	Room:SetAttribute("RoomControllerState", "Ready")
	return true, nil
end

function BasicRoom.Activate(Room: Model): (boolean, string?)
	local Data = RoomDataByModel[Room]
	if not Data then
		return false, "Room has not been initialized"
	end
	if not IsManagedRoom(Room) then
		return false, "Room is no longer active"
	end
	if Data.State == "Active" then
		return true, nil
	end
	if Data.State ~= "Ready" and Data.State ~= "Inactive" then
		return false, "Room cannot activate from state: " .. Data.State
	end

	Data.State = "Active"
	Room:SetAttribute("RoomControllerState", "Active")
	Room:SetAttribute("RoomState", "Active")
	return true, nil
end

function BasicRoom.Deactivate(Room: Model): (boolean, string?)
	local Data = RoomDataByModel[Room]
	if not Data then
		return false, "Room has not been initialized"
	end
	if not IsManagedRoom(Room) then
		return false, "Room is no longer active"
	end
	if Data.State == "Inactive" then
		return true, nil
	end
	if Data.State ~= "Active" then
		return false, "Room cannot deactivate from state: " .. Data.State
	end

	Data.State = "Inactive"
	Room:SetAttribute("RoomControllerState", "Inactive")
	Room:SetAttribute("RoomState", "Inactive")
	return true, nil
end

function BasicRoom.GetState(Room: Model): string?
	local Data = RoomDataByModel[Room]
	return Data and Data.State or nil
end

function BasicRoom.Cleanup(Room: Model): (boolean, string?)
	if not RoomDataByModel[Room] then
		return false, "Room has not been initialized"
	end

	RoomDataByModel[Room] = nil
	if Room.Parent then
		Room:SetAttribute("RoomControllerState", nil)
	end
	return true, nil
end

return BasicRoom