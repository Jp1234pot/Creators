--!strict

local Players = game:GetService("Players")
local RoomSystem = script.Parent
local RouteManager = require(RoomSystem:WaitForChild("RouteManager"))
local OccupancyManager = require(RoomSystem:WaitForChild("OccupancyManager"))

local RouteAssignmentService = {}

local TeamMembers: {[string]: {[Player]: boolean}} = {}
local PlayerTeam: {[Player]: string} = {}

local function IsValidId(Value: any): boolean
	return typeof(Value) == "string" and #Value > 0 and #Value <= 64
end

function RouteAssignmentService.RegisterTeamMember(TeamId: string, Player: Player): (boolean, string?)
	if not IsValidId(TeamId) then
		return false, "Invalid TeamId"
	end
	if Player.Parent ~= Players then
		return false, "Player is not connected"
	end

	local PreviousTeam = PlayerTeam[Player]
	if PreviousTeam == TeamId then
		return true, nil
	end
	if PreviousTeam then
		local PreviousMembers = TeamMembers[PreviousTeam]
		if PreviousMembers then
			PreviousMembers[Player] = nil
			if next(PreviousMembers) == nil then
				TeamMembers[PreviousTeam] = nil
			end
		end
	end

	local Members = TeamMembers[TeamId]
	if not Members then
		Members = {}
		TeamMembers[TeamId] = Members
	end
	Members[Player] = true
	PlayerTeam[Player] = TeamId
	return true, nil
end

function RouteAssignmentService.RemoveTeamMember(Player: Player)
	local TeamId = PlayerTeam[Player]
	if TeamId then
		local Members = TeamMembers[TeamId]
		if Members then
			Members[Player] = nil
			if next(Members) == nil then
				TeamMembers[TeamId] = nil
			end
		end
	end
	PlayerTeam[Player] = nil
	OccupancyManager.ClearPlayerRoute(Player)
end

function RouteAssignmentService.AssignPlayerToRoute(Player: Player, RouteId: string): (boolean, string?)
	if Player.Parent ~= Players then
		return false, "Player is not connected"
	end
	local TeamId = PlayerTeam[Player]
	if not TeamId then
		return false, "Player has no registered expedition team"
	end
	local Route = RouteManager.GetRoute(RouteId)
	if not Route then
		return false, "Route does not exist"
	end
	if Route.TeamId ~= TeamId then
		return false, "Route belongs to another team"
	end
	return OccupancyManager.SetPlayerRoute(Player, RouteId)
end

function RouteAssignmentService.AssignTeamToRoute(TeamId: string, RouteId: string): (number, {string})
	if not IsValidId(TeamId) then
		return 0, {"Invalid TeamId"}
	end
	local Route = RouteManager.GetRoute(RouteId)
	if not Route then
		return 0, {"Route does not exist"}
	end
	if Route.TeamId ~= TeamId then
		return 0, {"Route belongs to another team"}
	end

	local Members = TeamMembers[TeamId]
	if not Members then
		return 0, {"Team has no registered members"}
	end

	local Assigned = 0
	local Errors = {}
	for Player in pairs(Members) do
		if Player.Parent == Players then
			local Ok, Error = OccupancyManager.SetPlayerRoute(Player, RouteId)
			if Ok then
				Assigned += 1
			else
				table.insert(Errors, Player.Name .. ": " .. tostring(Error))
			end
		else
			Members[Player] = nil
			PlayerTeam[Player] = nil
		end
	end
	return Assigned, Errors
end

function RouteAssignmentService.GetPlayerTeam(Player: Player): string?
	return PlayerTeam[Player]
end

Players.PlayerRemoving:Connect(function(Player)
	RouteAssignmentService.RemoveTeamMember(Player)
end)

return RouteAssignmentService