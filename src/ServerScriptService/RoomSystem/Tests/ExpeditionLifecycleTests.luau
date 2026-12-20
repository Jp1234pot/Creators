--!strict

local Players = game:GetService("Players")
local RoomSystem = script.Parent.Parent
local ExpeditionService = require(RoomSystem:WaitForChild("ExpeditionService"))
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local RouteAssignmentService = require(RoomSystem:WaitForChild("RouteAssignmentService"))
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))

local Tests = {}

function Tests.Run()
	local Results = {}
	local Passed = 0
	local Failed = 0
	local function Check(Name: string, Condition: boolean, Detail: string)
		table.insert(Results, {Name = Name, Pass = Condition, Detail = Detail})
		if Condition then Passed += 1 else Failed += 1 end
	end

	local Members = Players:GetPlayers()
	if #Members == 0 then
		return {Passed = 0, Failed = 1, Total = 1, Results = {{
			Name = "Connected player prerequisite",
			Pass = false,
			Detail = "Run in Play mode with at least one connected player",
		}}}
	end

	local Suffix = string.gsub(tostring(os.clock()), "%.", "")
	local IdA = "EXP_TEST_A_" .. Suffix
	local IdB = "EXP_TEST_B_" .. Suffix
	local RouteA = "EXP_" .. IdA
	local RouteB = "EXP_" .. IdB
	local PlayerA = Members[1]
	local PlayerB = Members[2]
	local StartedA = false
	local StartedB = false

	local Ok, Error = ExpeditionService.StartExpedition(IdA, {PlayerA})
	StartedA = Ok
	Check("Create expedition", Ok, tostring(Error))
	if not Ok then
		return {Passed = Passed, Failed = Failed, Total = Passed + Failed, Results = Results}
	end

	task.wait(0.75)
	local RoomA = RouteManager.GetCurrentRoom(RouteA)
	Check("Starting room generated", RoomA ~= nil, RoomA and RoomA.Name or "Missing")
	Check("Player route assigned", OccupancyManager.GetPlayerRoute(PlayerA) == RouteA, tostring(OccupancyManager.GetPlayerRoute(PlayerA)))
	Check("Initial occupancy registered", RoomA ~= nil and OccupancyManager.GetRoom(PlayerA) == RoomA, "Occupancy matches current room")
	local Duplicate = ExpeditionService.StartExpedition(IdA, {PlayerA})
	Check("Duplicate expedition rejected", not Duplicate, "Existing id must not be reused")

	local RivalId = "EXP_TEST_RIVAL_" .. Suffix
	local RivalCreated = RouteManager.CreateRoute(RivalId, "RIVAL_TEAM_" .. Suffix)
	local Cross, CrossError = RouteAssignmentService.AssignPlayerToRoute(PlayerA, RivalId)
	Check("Cross-team route assignment rejected", RivalCreated and not Cross, tostring(CrossError))
	RouteManager.RemoveRoute(RivalId)

	if PlayerB then
		local StartB, StartBError = ExpeditionService.StartExpedition(IdB, {PlayerB})
		StartedB = StartB
		Check("Second expedition created", StartB, tostring(StartBError))
		if StartB then
			task.wait(0.75)
			local RoomB = RouteManager.GetCurrentRoom(RouteB)
			Check("Different players have different routes",
				OccupancyManager.GetPlayerRoute(PlayerA) == RouteA and OccupancyManager.GetPlayerRoute(PlayerB) == RouteB,
				"Each player remains assigned to their own route")
			Check("Different teams have different room instances",
				RoomA ~= nil and RoomB ~= nil and RoomA ~= RoomB,
				"Starting room instances must be independent")
			Check("Starting rooms are spatially separated",
				RoomA ~= nil and RoomB ~= nil and (RoomA:GetPivot().Position - RoomB:GetPivot().Position).Magnitude >= 256,
				"Room pivots must not overlap")
		end
	end

	local RespawnOk, RespawnError = pcall(function() PlayerA:LoadCharacter() end)
	if RespawnOk then task.wait(2.5) end
	Check("Respawn restores room occupancy",
		RespawnOk and RoomA ~= nil and OccupancyManager.GetRoom(PlayerA) == RoomA,
		RespawnOk and "Player returned to current expedition room" or tostring(RespawnError))

	if StartedB then
		local EndB, EndBError = ExpeditionService.EndExpedition(IdB)
		Check("Second expedition cleanup", EndB, tostring(EndBError))
	end
	local EndA, EndAError = ExpeditionService.EndExpedition(IdA)
	Check("Expedition shutdown", EndA, tostring(EndAError))
	Check("Player assignment cleanup",
		RouteAssignmentService.GetPlayerTeam(PlayerA) == nil and OccupancyManager.GetPlayerRoute(PlayerA) == nil,
		"Team and route references cleared")
	Check("Starting room cleanup", RoomA == nil or RoomA.Parent == nil, "Generated room destroyed")
	Check("Expedition registry cleanup", ExpeditionService.GetExpedition(IdA) == nil, "Session removed")

	return {Passed = Passed, Failed = Failed, Total = Passed + Failed, MultiPlayerCoverage = PlayerB ~= nil, Results = Results}
end

return Tests