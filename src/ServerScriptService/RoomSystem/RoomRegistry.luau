--!strict

local ServerStorage = game:GetService("ServerStorage")

local RoomTemplates = ServerStorage:WaitForChild("RoomTemplates")

local RoomRegistry = {}

local Rooms = {}
local Errors = {}

local RequiredAttributes = {
	RoomId = "string",
	RoomClass = "string",
	RoomSize = "string",
	Complexity = "number",
	ControllerId = "string",
	HasMinigame = "boolean",
	HasOccurrences = "boolean",
	Persistent = "boolean",
	MaxOccupants = "number",
}

local RequiredFolders = {
	"Geometry",
	"Doors",
	"Points",
}

local OptionalFolders = {
	"Lighting",
	"Audio",
	"Interactions",
	"Occurrences",
}

local function CheckRoom(Room: Model)
	local Problems = {}

	for Name, ExpectedType in pairs(RequiredAttributes) do
		local Value = Room:GetAttribute(Name)

		if typeof(Value) ~= ExpectedType then
			table.insert(Problems, Name .. " must be a " .. ExpectedType)
		end
	end

	local RoomId = Room:GetAttribute("RoomId")
	local Complexity = Room:GetAttribute("Complexity")
	local MaxOccupants = Room:GetAttribute("MaxOccupants")

	if typeof(RoomId) == "string" and RoomId == "" then
		table.insert(Problems, "RoomId cannot be empty")
	end

	if typeof(Complexity) == "number" and Complexity < 1 then
		table.insert(Problems, "Complexity must be at least 1")
	end

	if typeof(MaxOccupants) == "number" and MaxOccupants < 1 then
		table.insert(Problems, "MaxOccupants must be at least 1")
	end

	local Bounds = Room:FindFirstChild("Bounds")

	if not Bounds or not Bounds:IsA("BasePart") then
		table.insert(Problems, "Missing Bounds Part")
	end

	for _, Name in ipairs(RequiredFolders) do
		local Folder = Room:FindFirstChild(Name)

		if not Folder or not Folder:IsA("Folder") then
			table.insert(Problems, "Missing Folder: " .. Name)
		end
	end

	local Points = Room:FindFirstChild("Points")

	if Points and Points:IsA("Folder") then
		local EntryPoint = Points:FindFirstChild("EntryPoint")

		if not EntryPoint or not EntryPoint:IsA("BasePart") then
			table.insert(Problems, "Missing EntryPoint Part")
		end
	end

	for _, Name in ipairs(OptionalFolders) do
		local Folder = Room:FindFirstChild(Name)

		if Folder and not Folder:IsA("Folder") then
			table.insert(Problems, Name .. " must be a Folder")
		end
	end

	return #Problems == 0, Problems
end

function RoomRegistry.Refresh()
	table.clear(Rooms)
	table.clear(Errors)

	local Ids = {}

	for _, Category in ipairs(RoomTemplates:GetChildren()) do
		if Category:IsA("Folder") then
			for _, Room in ipairs(Category:GetChildren()) do
				if Room:IsA("Model") then
					local Valid, Problems = CheckRoom(Room)
					local RoomId = Room:GetAttribute("RoomId")

					if Valid and typeof(RoomId) == "string" then
						if Ids[RoomId] then
							Valid = false
							table.insert(Problems, "Duplicate RoomId: " .. RoomId)
						else
							Ids[RoomId] = true
						end
					end

					if Valid then
						table.insert(Rooms, Room)
					else
						Errors[Room.Name] = Problems
					end
				end
			end
		end
	end

	table.sort(Rooms, function(A, B)
		return A.Name < B.Name
	end)

	return #Rooms, Errors
end

function RoomRegistry.GetAll()
	return table.clone(Rooms)
end

function RoomRegistry.GetById(RoomId: string): Model?
	for _, Room in ipairs(Rooms) do
		if Room:GetAttribute("RoomId") == RoomId then
			return Room
		end
	end

	return nil
end

function RoomRegistry.GetErrors()
	return table.clone(Errors)
end

RoomRegistry.Refresh()

return RoomRegistry