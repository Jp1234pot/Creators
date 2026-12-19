--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local OccupancyManager = require(script.Parent:WaitForChild("OccupancyManager"))

local Accumulator = 0
local UpdateInterval = 0.25

Players.PlayerRemoving:Connect(function(Player)
	OccupancyManager.RemovePlayer(Player)
end)

RunService.Heartbeat:Connect(function(DeltaTime)
	Accumulator += DeltaTime
	if Accumulator < UpdateInterval then
		return
	end
	Accumulator = 0

	for _, Player in ipairs(Players:GetPlayers()) do
		OccupancyManager.UpdatePlayer(Player)
	end
end)