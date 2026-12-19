--!strict

local Workspace = game:GetService("Workspace")
local ActiveRooms = Workspace:WaitForChild("ActiveRooms")

local ObjectManager = {}

type ObjectRecord = {
	Id: string,
	Instance: Instance,
	State: string,
}

local ObjectsByRoom: {[Model]: {[string]: ObjectRecord}} = {}

local function IsManagedRoom(Room: Model): boolean
	return Room:IsA("Model")
		and Room.Parent == ActiveRooms
		and Room:GetAttribute("IsGeneratedRoom") == true
end

local function IsInsideRoom(Room: Model, Object: Instance): boolean
	return Object ~= Room and Object:IsDescendantOf(Room)
end

function ObjectManager.Register(
	Room: Model,
	ObjectId: string,
	Object: Instance,
	InitialState: string?
): (boolean, string?)
	if not IsManagedRoom(Room) then
		return false, "Room must be an active generated room"
	end
	if typeof(ObjectId) ~= "string" or ObjectId == "" then
		return false, "ObjectId must be a non-empty string"
	end
	if not IsInsideRoom(Room, Object) then
		return false, "Object must be a descendant of the room"
	end

	local RoomObjects = ObjectsByRoom[Room]
	if not RoomObjects then
		RoomObjects = {}
		ObjectsByRoom[Room] = RoomObjects
	end
	if RoomObjects[ObjectId] then
		return false, "ObjectId is already registered: " .. ObjectId
	end

	local State = InitialState or "Ready"
	if State == "" then
		return false, "InitialState cannot be empty"
	end

	RoomObjects[ObjectId] = {
		Id = ObjectId,
		Instance = Object,
		State = State,
	}
	Object:SetAttribute("RoomObjectId", ObjectId)
	Object:SetAttribute("ObjectState", State)
	return true, nil
end

function ObjectManager.Get(Room: Model, ObjectId: string): Instance?
	local RoomObjects = ObjectsByRoom[Room]
	local Record = RoomObjects and RoomObjects[ObjectId]
	if not Record then
		return nil
	end
	if not Record.Instance:IsDescendantOf(Room) then
		RoomObjects[ObjectId] = nil
		return nil
	end
	return Record.Instance
end

function ObjectManager.GetState(Room: Model, ObjectId: string): string?
	local RoomObjects = ObjectsByRoom[Room]
	local Record = RoomObjects and RoomObjects[ObjectId]
	return Record and Record.State or nil
end

function ObjectManager.SetState(
	Room: Model,
	ObjectId: string,
	State: string
): (boolean, string?)
	if typeof(State) ~= "string" or State == "" then
		return false, "State must be a non-empty string"
	end

	local RoomObjects = ObjectsByRoom[Room]
	local Record = RoomObjects and RoomObjects[ObjectId]
	if not Record then
		return false, "Registered object not found: " .. ObjectId
	end
	if not Record.Instance:IsDescendantOf(Room) then
		RoomObjects[ObjectId] = nil
		return false, "Object is no longer inside its room"
	end

	Record.State = State
	Record.Instance:SetAttribute("ObjectState", State)
	return true, nil
end

function ObjectManager.Remove(Room: Model, ObjectId: string): (boolean, string?)
	local RoomObjects = ObjectsByRoom[Room]
	local Record = RoomObjects and RoomObjects[ObjectId]
	if not Record then
		return false, "Registered object not found: " .. ObjectId
	end

	Record.Instance:SetAttribute("RoomObjectId", nil)
	Record.Instance:SetAttribute("ObjectState", nil)
	RoomObjects[ObjectId] = nil
	if next(RoomObjects) == nil then
		ObjectsByRoom[Room] = nil
	end
	return true, nil
end

function ObjectManager.GetAll(Room: Model): {ObjectRecord}
	local Result = {}
	local RoomObjects = ObjectsByRoom[Room]
	if not RoomObjects then
		return Result
	end

	for Id, Record in pairs(RoomObjects) do
		if Record.Instance:IsDescendantOf(Room) then
			table.insert(Result, {
				Id = Id,
				Instance = Record.Instance,
				State = Record.State,
			})
		else
			RoomObjects[Id] = nil
		end
	end
	return Result
end

function ObjectManager.ClearRoom(Room: Model)
	local RoomObjects = ObjectsByRoom[Room]
	if not RoomObjects then
		return
	end

	for _, Record in pairs(RoomObjects) do
		if Record.Instance.Parent then
			Record.Instance:SetAttribute("RoomObjectId", nil)
			Record.Instance:SetAttribute("ObjectState", nil)
		end
	end
	ObjectsByRoom[Room] = nil
end

return ObjectManager