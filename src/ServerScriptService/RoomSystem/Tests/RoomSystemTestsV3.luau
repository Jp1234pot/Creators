--!strict

local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")
local Original = ServerScriptService:WaitForChild("RoomSystem")

local Tests = {}

function Tests.Run()
	local Temp = Instance.new("Folder")
	Temp.Name = "_RoomSystemTest_" .. string.sub(HttpService:GenerateGUID(false), 1, 8)
	Temp.Parent = ServerScriptService

	for _, Name in ipairs({"RoomRegistry", "RouteManager", "DoorManager", "ObjectManager", "OccupancyManager"}) do
		Original:WaitForChild(Name):Clone().Parent = Temp
	end

	local Controllers = Instance.new("Folder")
	Controllers.Name = "Controllers"
	Controllers.Parent = Temp
	Original.Controllers.BasicRoom:Clone().Parent = Controllers
	Original.RoomManager:Clone().Parent = Temp

	local Registry = require(Temp.RoomRegistry)
	local RoomManager = require(Temp.RoomManager)
	local DoorManager = require(Temp.DoorManager)
	local RouteManager = require(Temp.RouteManager)
	local ObjectManager = require(Temp.ObjectManager)
	local BasicRoom = require(Controllers.BasicRoom)

	local Results = {}
	local MadeRooms: {Model} = {}
	local Suffix = string.sub(HttpService:GenerateGUID(false), 1, 8)
	local RouteA = "TEST_A_" .. Suffix
	local RouteB = "TEST_B_" .. Suffix

	local function Check(Name: string, Callback: () -> any)
		local Ok, Detail = pcall(Callback)
		table.insert(Results, {
			Name = Name,
			Pass = Ok,
			Detail = Ok and tostring(Detail or "ok") or tostring(Detail),
		})
	end

	local function MakeRoom(X: number): Model
		local Room, Error = RoomManager.Generate("Office_01", CFrame.new(X, 0, 800))
		assert(Room, Error)
		table.insert(MadeRooms, Room)
		return Room
	end

	Check("Registry validation", function()
		local Count, Errors = Registry.Refresh()
		assert(Count == 7, "Expected 7 valid templates, got " .. tostring(Count))
		assert(next(Errors) == nil, "Registry returned template errors")
		return "7 valid templates"
	end)

	Check("Room controller lifecycle", function()
		local Room = MakeRoom(100)
		assert(BasicRoom.GetState(Room) == "Ready", "Room did not initialize")
		assert(RoomManager.SetActive(Room))
		assert(BasicRoom.GetState(Room) == "Active")
		assert(RoomManager.SetInactive(Room))
		assert(BasicRoom.GetState(Room) == "Inactive")
		return "Ready -> Active -> Inactive"
	end)

	Check("Door generation and alignment", function()
		local Source = MakeRoom(140)
		local Target, Error = DoorManager.GenerateFromDoor(Source, "Door_01", "Office_01")
		assert(Target, Error)
		table.insert(MadeRooms, Target)

		assert(DoorManager.GetConnectedRoom(Source, "Door_01") == Target, "Connected-room reference did not resolve")
			local Exit = DoorManager.GetExitPoint(Source, "Door_01")
		local Points = Target:FindFirstChild("Points")
		local Entry = Points and Points:FindFirstChild("EntryPoint")
		assert(Exit and Entry and Entry:IsA("BasePart"), "Door markers missing")

		local PositionError = (Exit.Position - Entry.Position).Magnitude
		local FacingDot = Exit.CFrame.LookVector:Dot(Entry.CFrame.LookVector)
		assert(PositionError <= 0.01, "Position error: " .. PositionError)
		assert(FacingDot <= -0.99, "Facing dot: " .. FacingDot)
		return "position error " .. PositionError .. "; facing dot " .. FacingDot
	end)

	Check("Route isolation and route-aware generation", function()
		local SourceA = MakeRoom(200)
		local SourceB = MakeRoom(240)
		assert(RouteManager.CreateRoute(RouteA, "TEAM_A"))
		assert(RouteManager.CreateRoute(RouteB, "TEAM_B"))
		assert(RouteManager.AddRoom(RouteA, SourceA))
		assert(RouteManager.AddRoom(RouteB, SourceB))

		local Target, Error = DoorManager.GenerateFromRoute(RouteA, SourceA, "Door_01", "Office_01")
		assert(Target, Error)
		table.insert(MadeRooms, Target)
		assert(RouteManager.GetRoomRoute(Target) == RouteA)
		assert(#RouteManager.GetRooms(RouteA) == 2)
		assert(#RouteManager.GetRooms(RouteB) == 1)

		local CrossRoute = RouteManager.AddRoom(RouteB, SourceA)
		assert(not CrossRoute, "Cross-route room assignment accepted")
		local Duplicate, DuplicateError = DoorManager.GenerateFromRoute(RouteA, SourceA, "Door_01", "Office_01")
		assert(not Duplicate and DuplicateError, "Connected door accepted a second room")

		assert(RouteManager.SetCurrentRoom(RouteA, Target))
		assert(RouteManager.GetCurrentRoom(RouteA) == Target)
		assert(RouteManager.GetCurrentRoom(RouteB) == SourceB)
		return "route ownership, isolation, and current-room tracking passed"
	end)

	Check("Door link cleanup on unload", function()
		local SourceRoom = MakeRoom(275)
		local TargetRoom, Error = DoorManager.GenerateFromDoor(SourceRoom, "Door_01", "Office_01")
		assert(TargetRoom, Error)
		table.insert(MadeRooms, TargetRoom)
		assert(DoorManager.GetConnectedRoom(SourceRoom, "Door_01") == TargetRoom)
		assert(RoomManager.Unload(TargetRoom))
		assert(DoorManager.GetConnectedRoom(SourceRoom, "Door_01") == nil, "Unloaded target remained connected")
		local Replacement, ReplacementError = DoorManager.GenerateFromDoor(SourceRoom, "Door_01", "Office_01")
		assert(Replacement, ReplacementError)
		table.insert(MadeRooms, Replacement)
		assert(DoorManager.GetConnectedRoom(SourceRoom, "Door_01") == Replacement)
		return "unload clears inbound link and permits regeneration"
	end)

	Check("Object registration and state", function()
		local Room = MakeRoom(300)
		local Interactions = Room:FindFirstChild("Interactions")
		if not Interactions then
			Interactions = Instance.new("Folder")
			Interactions.Name = "Interactions"
			Interactions.Parent = Room
		end
		local Item = Instance.new("Part")
		Item.Name = "TestObject"
		Item.Parent = Interactions

		assert(ObjectManager.Register(Room, "TEST_OBJECT", Item, "Idle"))
		assert(ObjectManager.Get(Room, "TEST_OBJECT") == Item)
		assert(ObjectManager.SetState(Room, "TEST_OBJECT", "Used"))
		assert(ObjectManager.GetState(Room, "TEST_OBJECT") == "Used")
		assert(#ObjectManager.GetAll(Room) == 1)
		local Duplicate = ObjectManager.Register(Room, "TEST_OBJECT", Item)
		assert(not Duplicate, "Duplicate object ID accepted")
		return "registration, lookup, state change, duplicate rejection passed"
	end)

	Check("Unload cleanup", function()
		local Room = MakeRoom(360)
		local Interactions = Instance.new("Folder")
		Interactions.Name = "Interactions"
		Interactions.Parent = Room
		local Item = Instance.new("Part")
		Item.Parent = Interactions
		assert(ObjectManager.Register(Room, "CLEANUP_OBJECT", Item))
		assert(RouteManager.AddRoom(RouteB, Room))
		assert(RoomManager.Unload(Room))
		assert(BasicRoom.GetState(Room) == nil)
		assert(ObjectManager.Get(Room, "CLEANUP_OBJECT") == nil)
		assert(RouteManager.GetRoomRoute(Room) == nil)
		return "controller, object, and route references cleared"
	end)

	RouteManager.RemoveRoute(RouteA)
	RouteManager.RemoveRoute(RouteB)
	for _, Room in ipairs(MadeRooms) do
		if Room.Parent then
			RoomManager.Unload(Room)
		end
	end
	Temp:Destroy()

	local Passed = 0
	for _, Result in ipairs(Results) do
		if Result.Pass then
			Passed += 1
		end
	end
	return {
		Passed = Passed,
		Failed = #Results - Passed,
		Total = #Results,
		Results = Results,
	}
end

return Tests