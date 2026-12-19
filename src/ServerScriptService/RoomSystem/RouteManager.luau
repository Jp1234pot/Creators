--!strict

local Workspace = game:GetService("Workspace")
local ActiveRooms = Workspace:WaitForChild("ActiveRooms")

local RouteManager = {}

type RouteData = {
	TeamId: string,
	Rooms: {Model},
	RoomSet: {[Model]: boolean},
	CurrentRoom: Model?,
}

local Routes: {[string]: RouteData} = {}
local RoomRoutes: {[Model]: string} = {}
local RoomConnections: {[Model]: RBXScriptConnection} = {}

local function IsValidId(Value: any): boolean
	return typeof(Value) == "string" and Value ~= ""
end

local function IsGeneratedRoom(Room: Model): boolean
	return Room.Parent == ActiveRooms
		and Room:GetAttribute("IsGeneratedRoom") == true
end

function RouteManager.CreateRoute(RouteId: string, TeamId: string): (boolean, string?)
	if not IsValidId(RouteId) then
		return false, "RouteId must be a non-empty string"
	end
	if not IsValidId(TeamId) then
		return false, "TeamId must be a non-empty string"
	end
	if Routes[RouteId] then
		return false, "Route already exists: " .. RouteId
	end

	Routes[RouteId] = {
		TeamId = TeamId,
		Rooms = {},
		RoomSet = {},
		CurrentRoom = nil,
	}
	return true, nil
end

function RouteManager.RemoveRoom(Room: Model): (boolean, string?)
	local RouteId = RoomRoutes[Room]
	if not RouteId then
		return false, "Room is not assigned to a route"
	end

	local Route = Routes[RouteId]
	if Route then
		Route.RoomSet[Room] = nil
		for Index, Item in ipairs(Route.Rooms) do
			if Item == Room then
				table.remove(Route.Rooms, Index)
				break
			end
		end
		if Route.CurrentRoom == Room then
			Route.CurrentRoom = nil
		end
	end

	RoomRoutes[Room] = nil
	local Connection = RoomConnections[Room]
	if Connection then
		Connection:Disconnect()
		RoomConnections[Room] = nil
	end
	if Room.Parent then
		Room:SetAttribute("RouteId", nil)
	end
	return true, nil
end

function RouteManager.AddRoom(RouteId: string, Room: Model): (boolean, string?)
	local Route = Routes[RouteId]
	if not Route then
		return false, "Route not found: " .. RouteId
	end
	if not IsGeneratedRoom(Room) then
		return false, "Room must be an active generated room"
	end
	if Route.RoomSet[Room] then
		return false, "Room is already in this route"
	end

	local ExistingRouteId = RoomRoutes[Room]
	if ExistingRouteId then
		return false, "Room already belongs to route: " .. ExistingRouteId
	end

	Route.RoomSet[Room] = true
	table.insert(Route.Rooms, Room)
	RoomRoutes[Room] = RouteId
	Room:SetAttribute("RouteId", RouteId)

	RoomConnections[Room] = Room.AncestryChanged:Connect(function()
		if Room.Parent ~= ActiveRooms then
			RouteManager.RemoveRoom(Room)
		end
	end)

	if not Route.CurrentRoom then
		Route.CurrentRoom = Room
	end
	return true, nil
end

function RouteManager.SetCurrentRoom(RouteId: string, Room: Model): (boolean, string?)
	local Route = Routes[RouteId]
	if not Route then
		return false, "Route not found: " .. RouteId
	end
	if not Route.RoomSet[Room] then
		return false, "Room does not belong to route: " .. RouteId
	end
	if not IsGeneratedRoom(Room) then
		return false, "Room is no longer active"
	end

	Route.CurrentRoom = Room
	return true, nil
end

function RouteManager.GetCurrentRoom(RouteId: string): Model?
	local Route = Routes[RouteId]
	if not Route then
		return nil
	end
	local Room = Route.CurrentRoom
	if Room and IsGeneratedRoom(Room) then
		return Room
	end
	return nil
end

function RouteManager.GetRooms(RouteId: string): {Model}
	local Route = Routes[RouteId]
	if not Route then
		return {}
	end

	local Result = {}
	for _, Room in ipairs(Route.Rooms) do
		if IsGeneratedRoom(Room) then
			table.insert(Result, Room)
		end
	end
	return Result
end

function RouteManager.GetRoomRoute(Room: Model): string?
	return RoomRoutes[Room]
end

function RouteManager.GetRoute(RouteId: string)
	local Route = Routes[RouteId]
	if not Route then
		return nil
	end

	local RoomIds = {}
	for _, Room in ipairs(Route.Rooms) do
		if IsGeneratedRoom(Room) then
			local RoomId = Room:GetAttribute("RoomId")
			if typeof(RoomId) == "string" then
				table.insert(RoomIds, RoomId)
			end
		end
	end

	local CurrentRoomName = nil
	if Route.CurrentRoom and IsGeneratedRoom(Route.CurrentRoom) then
		CurrentRoomName = Route.CurrentRoom.Name
	end

	return {
		RouteId = RouteId,
		TeamId = Route.TeamId,
		RoomCount = #RoomIds,
		RoomIds = RoomIds,
		CurrentRoomName = CurrentRoomName,
	}
end

function RouteManager.RemoveRoute(RouteId: string): (boolean, string?)
	local Route = Routes[RouteId]
	if not Route then
		return false, "Route not found: " .. RouteId
	end

	for _, Room in ipairs(Route.Rooms) do
		RoomRoutes[Room] = nil
		local Connection = RoomConnections[Room]
		if Connection then
			Connection:Disconnect()
			RoomConnections[Room] = nil
		end
		if Room.Parent then
			Room:SetAttribute("RouteId", nil)
		end
	end

	Routes[RouteId] = nil
	return true, nil
end

return RouteManager