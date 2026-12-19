--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local RoomSystem = script.Parent
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))

local ActiveRooms = Workspace:WaitForChild("ActiveRooms")
local OccupancyManager = {}

type RoomData = {
	Occupants: {[Player]: boolean},
	Count: number,
}

local RoomDataByModel: {[Model]: RoomData} = {}
local PlayerRooms: {[Player]: Model} = {}
local PlayerRoutes: {[Player]: string} = {}

local function IsValidRoom(Room: Model): boolean
	return Room.Parent == ActiveRooms
		and Room:GetAttribute("IsGeneratedRoom") == true
		and Room:GetAttribute("RoomState") ~= "Unloading"
end

local function GetRoomData(Room: Model): RoomData
	local Data = RoomDataByModel[Room]
	if not Data then
		Data = {Occupants = {}, Count = 0}
		RoomDataByModel[Room] = Data
	end
	return Data
end

local function IsInside(Room: Model, Position: Vector3): boolean
	local Bounds = Room:FindFirstChild("Bounds")
	if not Bounds or not Bounds:IsA("BasePart") then
		return false
	end
	local Point = Bounds.CFrame:PointToObjectSpace(Position)
	local Half = Bounds.Size * 0.5
	return math.abs(Point.X) <= Half.X
		and math.abs(Point.Y) <= Half.Y
		and math.abs(Point.Z) <= Half.Z
end

local function RemovePlayer(Player: Player)
	local Room = PlayerRooms[Player]
	if Room then
		local Data = RoomDataByModel[Room]
		if Data and Data.Occupants[Player] then
			Data.Occupants[Player] = nil
			Data.Count -= 1
		end
	end
	PlayerRooms[Player] = nil
	PlayerRoutes[Player] = nil
end

function OccupancyManager.SetPlayerRoute(Player: Player, RouteId: string): (boolean, string?)
	if Player.Parent ~= Players then
		return false, "Player is not connected"
	end
	if not RouteManager.GetRoute(RouteId) then
		return false, "Route does not exist"
	end
	RemovePlayer(Player)
	PlayerRoutes[Player] = RouteId
	return true, nil
end

function OccupancyManager.ClearPlayerRoute(Player: Player)
	RemovePlayer(Player)
end

function OccupancyManager.GetPlayerRoute(Player: Player): string?
	return PlayerRoutes[Player]
end

function OccupancyManager.GetRoom(Player: Player): Model?
	local Room = PlayerRooms[Player]
	if Room and IsValidRoom(Room) then
		return Room
	end
	return nil
end

function OccupancyManager.GetCount(Room: Model): number
	local Data = RoomDataByModel[Room]
	return Data and Data.Count or 0
end

function OccupancyManager.GetOccupants(Room: Model): {Player}
	local Result = {}
	local Data = RoomDataByModel[Room]
	if Data then
		for Player in pairs(Data.Occupants) do
			if Player.Parent == Players then
				table.insert(Result, Player)
			end
		end
	end
	return Result
end

function OccupancyManager.Leave(Player: Player): (boolean, string?)
	local Room = PlayerRooms[Player]
	if not Room then
		return false, "Player is not inside a tracked room"
	end
	local Data = RoomDataByModel[Room]
	if Data and Data.Occupants[Player] then
		Data.Occupants[Player] = nil
		Data.Count -= 1
	end
	PlayerRooms[Player] = nil
	return true, nil
end

function OccupancyManager.Enter(Player: Player, Room: Model): (boolean, string?)
	if Player.Parent ~= Players then
		return false, "Player is not connected"
	end
	if not IsValidRoom(Room) then
		return false, "Target is not an active generated room"
	end

	local RouteId = PlayerRoutes[Player]
	if not RouteId or RouteManager.GetRoomRoute(Room) ~= RouteId then
		return false, "Room is not in the player's assigned route"
	end

	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root or not Root:IsA("BasePart") or not IsInside(Room, Root.Position) then
		return false, "Player is not physically inside the target room"
	end

	local Previous = PlayerRooms[Player]
	if Previous == Room then
		return true, nil
	end

	local Data = GetRoomData(Room)
	local MaxOccupants = Room:GetAttribute("MaxOccupants")
	if typeof(MaxOccupants) ~= "number" or MaxOccupants < 1 then
		return false, "Room has an invalid capacity"
	end
	if Data.Count >= MaxOccupants then
		return false, "Room is at capacity"
	end

	if Previous then
		local PreviousData = RoomDataByModel[Previous]
		if PreviousData and PreviousData.Occupants[Player] then
			PreviousData.Occupants[Player] = nil
			PreviousData.Count -= 1
		end
	end

	Data.Occupants[Player] = true
	Data.Count += 1
	PlayerRooms[Player] = Room
	return true, nil
end

function OccupancyManager.UpdatePlayer(Player: Player): (boolean, string?)
	local RouteId = PlayerRoutes[Player]
	if not RouteId then
		return false, "Player has no assigned route"
	end

	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root or not Root:IsA("BasePart") then
		OccupancyManager.Leave(Player)
		return false, "Character root is unavailable"
	end

	local Current = PlayerRooms[Player]
	if Current and IsValidRoom(Current)
		and RouteManager.GetRoomRoute(Current) == RouteId
		and IsInside(Current, Root.Position) then
		return true, nil
	end

	local BestRoom: Model? = nil
	local BestVolume = math.huge
	for _, Room in ipairs(RouteManager.GetRooms(RouteId)) do
		if IsValidRoom(Room) and IsInside(Room, Root.Position) then
			local Bounds = Room:FindFirstChild("Bounds")
			if Bounds and Bounds:IsA("BasePart") then
				local Volume = Bounds.Size.X * Bounds.Size.Y * Bounds.Size.Z
				if Volume < BestVolume then
					BestVolume = Volume
					BestRoom = Room
				end
			end
		end
	end

	if BestRoom then
		return OccupancyManager.Enter(Player, BestRoom)
	end

	OccupancyManager.Leave(Player)
	return false, "Player is outside tracked rooms"
end

function OccupancyManager.CleanupRoom(Room: Model)
	local Data = RoomDataByModel[Room]
	if not Data then
		return
	end
	for Player in pairs(Data.Occupants) do
		if PlayerRooms[Player] == Room then
			PlayerRooms[Player] = nil
		end
	end
	RoomDataByModel[Room] = nil
end

function OccupancyManager.RemovePlayer(Player: Player)
	RemovePlayer(Player)
end

return OccupancyManager