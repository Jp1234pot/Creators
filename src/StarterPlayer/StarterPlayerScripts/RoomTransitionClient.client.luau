--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local RoomState = ReplicatedStorage:WaitForChild("RoomSystem")
	:WaitForChild("Remotes")
	:WaitForChild("RoomState") :: RemoteEvent

local Gui = Instance.new("ScreenGui")
Gui.Name = "RoomTransitionFeedback"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 20
Gui.Parent = Player:WaitForChild("PlayerGui")

local Label = Instance.new("TextLabel")
Label.Name = "Message"
Label.AnchorPoint = Vector2.new(0.5, 0)
Label.Position = UDim2.fromScale(0.5, 0.08)
Label.Size = UDim2.new(0.72, 0, 0, 42)
Label.BackgroundColor3 = Color3.fromRGB(24, 27, 25)
Label.BackgroundTransparency = 0.18
Label.BorderSizePixel = 0
Label.TextColor3 = Color3.fromRGB(232, 230, 216)
Label.TextTransparency = 1
Label.TextSize = 16
Label.Font = Enum.Font.Gotham
Label.TextWrapped = true
Label.Visible = false
Label.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 6)
Corner.Parent = Label

local Padding = Instance.new("UIPadding")
Padding.PaddingLeft = UDim.new(0, 12)
Padding.PaddingRight = UDim.new(0, 12)
Padding.Parent = Label

local Sequence = 0
local function Show(Message: string, Duration: number)
	Sequence += 1
	local Current = Sequence
	Label.Text = Message
	Label.Visible = true
	Label.TextTransparency = 1
	Label.BackgroundTransparency = 1

	TweenService:Create(Label, TweenInfo.new(0.2), {
		TextTransparency = 0,
		BackgroundTransparency = 0.18,
	}):Play()

	task.delay(Duration, function()
		if Current ~= Sequence then
			return
		end
		local Fade = TweenService:Create(Label, TweenInfo.new(0.25), {
			TextTransparency = 1,
			BackgroundTransparency = 1,
		})
		Fade:Play()
		Fade.Completed:Wait()
		if Current == Sequence then
			Label.Visible = false
		end
	end)
end

RoomState.OnClientEvent:Connect(function(Data)
	if typeof(Data) ~= "table" then
		return
	end
	if Data.Status == "Blocked" then
		if typeof(Data.Reason) == "string" then
			Show(Data.Reason, 2.2)
		end
	elseif Data.Status == "Entered" and typeof(Data.RoomName) == "string" then
		Show(Data.RoomName, 1.4)
	end
end)
