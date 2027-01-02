local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local isMobile = UserInputService.TouchEnabled

local Settings = {
	Running = true,
	Enabled = true,
	FillColor = Color3.fromRGB(255, 55, 75),
	OutlineColor = Color3.fromRGB(255, 45, 65),
	FillTransparency = 0.75,
	OutlineTransparency = 0,

	SilentAimEnabled = true
}

local function getNearestVisibleEnemy(maxDistance)
	maxDistance = maxDistance or 1000

	local myChar = localPlayer.Character
	local camera = workspace.CurrentCamera
	if not myChar or not camera then return nil end

	local myTeam = localPlayer:GetAttribute("TeamId")
	local myMatch = localPlayer:GetAttribute("MatchGUID")
	if myTeam == nil or myMatch == nil then return nil end

	local origin = camera.CFrame.Position

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { myChar }
	rayParams.IgnoreWater = true

	local nearestPlayer = nil
	local shortestDistance = maxDistance

	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer ~= localPlayer then
			local targetChar = targetPlayer.Character
			local humanoid = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
			local targetPart = targetChar and (targetChar:FindFirstChild("Head") or targetChar:FindFirstChild("HumanoidRootPart"))

			if targetChar and targetChar:IsDescendantOf(workspace) and humanoid and humanoid.Health > 0 and targetPart then
				local theirTeam = targetPlayer:GetAttribute("TeamId")
				local theirMatch = targetPlayer:GetAttribute("MatchGUID")

				if theirMatch == myMatch and theirTeam ~= nil and theirTeam ~= myTeam then
					local direction = targetPart.Position - origin
					local distance = direction.Magnitude

					if distance < shortestDistance then
						local result = workspace:Raycast(origin, direction, rayParams)

						if result and result.Instance:IsDescendantOf(targetChar) then
							shortestDistance = distance
							nearestPlayer = targetPlayer
						end
					end
				end
			end
		end
	end

	return nearestPlayer, shortestDistance
end

local highlightFolder = Instance.new("Folder")
highlightFolder.Name = "EnemyHighlights"
highlightFolder.Parent = workspace

local function rebuildHighlights()
	highlightFolder:ClearAllChildren()

	if not Settings.Enabled or not Settings.Running then
		return
	end

	local myChar = localPlayer.Character
	if not myChar then return end

	local myTeam = localPlayer:GetAttribute("TeamId")
	local myMatch = localPlayer:GetAttribute("MatchGUID")

	if myTeam == nil or myMatch == nil then return end

	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer ~= localPlayer then
			local targetChar = targetPlayer.Character
			local humanoid = targetChar and targetChar:FindFirstChildOfClass("Humanoid")

			if targetChar and targetChar:IsDescendantOf(workspace) and humanoid and humanoid.Health > 0 then
				local theirTeam = targetPlayer:GetAttribute("TeamId")
				local theirMatch = targetPlayer:GetAttribute("MatchGUID")

				if theirMatch == myMatch and theirTeam ~= nil and theirTeam ~= myTeam then
					local highlight = Instance.new("Highlight")
					highlight.Name = targetPlayer.Name .. "_Highlight"
					highlight.Adornee = targetChar
					highlight.FillColor = Settings.FillColor
					highlight.OutlineColor = Settings.OutlineColor
					highlight.FillTransparency = Settings.FillTransparency
					highlight.OutlineTransparency = Settings.OutlineTransparency
					highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					highlight.Parent = highlightFolder
				end
			end
		end
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EnemyOutlineMenu"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 220, 0, 88)
mainFrame.Position = UDim2.new(0, 20, 0.5, -44)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 255, 255)
mainStroke.Transparency = 0.88
mainStroke.Thickness = 1
mainStroke.Parent = mainFrame

local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

mainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 0, 34)
title.Position = UDim2.new(0, 14, 0, 2)
title.BackgroundTransparency = 1
title.Text = "ENEMY OUTLINES"
title.TextColor3 = Color3.fromRGB(235, 238, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 36)
divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 0.92
divider.BorderSizePixel = 0
divider.Parent = mainFrame

local destroyBtn = Instance.new("TextButton")
destroyBtn.Name = "DestroyButton"
destroyBtn.Size = UDim2.new(0, 24, 0, 24)
destroyBtn.Position = UDim2.new(1, -32, 0, 6)
destroyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
destroyBtn.BackgroundTransparency = 1
destroyBtn.Text = "×"
destroyBtn.TextColor3 = Color3.fromRGB(160, 165, 180)
destroyBtn.Font = Enum.Font.GothamMedium
destroyBtn.TextSize = 18
destroyBtn.AutoButtonColor = false
destroyBtn.Parent = mainFrame
Instance.new("UICorner", destroyBtn).CornerRadius = UDim.new(0, 6)

destroyBtn.MouseEnter:Connect(function()
	TweenService:Create(destroyBtn, TweenInfo.new(0.15), {
		BackgroundTransparency = 0.85,
		BackgroundColor3 = Color3.fromRGB(255, 70, 85),
		TextColor3 = Color3.fromRGB(255, 110, 120)
	}):Play()
end)

destroyBtn.MouseLeave:Connect(function()
	TweenService:Create(destroyBtn, TweenInfo.new(0.15), {
		BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(160, 165, 180)
	}):Play()
end)

local rowLabel = Instance.new("TextLabel")
rowLabel.Size = UDim2.new(1, -76, 0, 36)
rowLabel.Position = UDim2.new(0, 14, 0, 44)
rowLabel.BackgroundTransparency = 1
rowLabel.Text = "Highlight Enemies"
rowLabel.TextColor3 = Color3.fromRGB(205, 210, 222)
rowLabel.Font = Enum.Font.GothamMedium
rowLabel.TextSize = 13
rowLabel.TextXAlignment = Enum.TextXAlignment.Left
rowLabel.Parent = mainFrame

local switchTrack = Instance.new("TextButton")
switchTrack.Name = "ToggleSwitch"
switchTrack.Size = UDim2.new(0, 42, 0, 22)
switchTrack.Position = UDim2.new(1, -56, 0, 51)
switchTrack.BackgroundColor3 = Color3.fromRGB(56, 189, 120)
switchTrack.Text = ""
switchTrack.AutoButtonColor = false
switchTrack.Parent = mainFrame
Instance.new("UICorner", switchTrack).CornerRadius = UDim.new(1, 0)

local switchKnob = Instance.new("Frame")
switchKnob.Size = UDim2.new(0, 16, 0, 16)
switchKnob.Position = UDim2.new(1, -19, 0.5, -8)
switchKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchTrack
Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

switchTrack.MouseButton1Click:Connect(function()
	Settings.Enabled = not Settings.Enabled

	local targetColor = Settings.Enabled and Color3.fromRGB(56, 189, 120) or Color3.fromRGB(50, 54, 66)
	local targetPos = Settings.Enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)

	TweenService:Create(switchTrack, tweenInfo, { BackgroundColor3 = targetColor }):Play()
	TweenService:Create(switchKnob, tweenInfo, { Position = targetPos }):Play()

	rebuildHighlights()
end)

local function playAnimations(char)
if not char then return end
	local reload = game.ReplicatedStorage.Animations.Gun.Reload
	local shoot = game.ReplicatedStorage.Animations.Gun.Shoot

	local hum = char:FindFirstChild("Animator", true)
	if not hum then return end
	local l1 = hum:LoadAnimation(reload)
	local l2 = hum:LoadAnimation(shoot)

	l2:Play(0.05)
	l2:AdjustSpeed(1.4)
	task.wait(0.5)
	l1:Play()
	l1:AdjustSpeed(0.5)
end

local function getrandompart(char)
	if not char then return nil end

	local validParts = {}
	for _, obj in ipairs(char:GetChildren()) do
		if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
			table.insert(validParts, obj)
		end
	end

	if #validParts == 0 then
		return char:FindFirstChild("HumanoidRootPart")
	end

	return validParts[math.random(1, #validParts)]
end

local function shoot()
	local c = game.Players.LocalPlayer.Character
			if c then
				local gun = c:FindFirstChild("Bluscope")
				if gun then
					local remote = gun:FindFirstChild("ShootStart", true)
					if remote then
						local enemy = getNearestVisibleEnemy(500)
						if enemy then
							local enemyChar = enemy.Character
							if enemyChar then
								local upperTorso = getrandompart(enemyChar)
								if upperTorso then
									remote:FireServer(upperTorso.Position, upperTorso)
									playAnimations(c)
								end
							end
						end
					end
				end
			end
end

local inputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.H and mainFrame.Parent then
		mainFrame.Visible = not mainFrame.Visible
		elseif not gameProcessed and input.KeyCode == Enum.KeyCode.E and Settings.SilentAimEnabled then
		shoot()
	end
end)

local function createDraggableButton(buttonText: string, callback: () -> ())
	local parentTarget = CoreGui
	local success = pcall(function()
		local _ = CoreGui.Name
	end)
	if not success then
		parentTarget = Players.LocalPlayer:WaitForChild("PlayerGui")
	end

	local screenGui = parentTarget:FindFirstChild("DraggableActionGui")
	if not screenGui then
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = "DraggableActionGui"
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = true
		screenGui.Parent = parentTarget
	end

	local button = Instance.new("TextButton")
	button.Name = buttonText .. "_Btn"
	button.Size = UDim2.fromOffset(65, 65)
	button.Position = UDim2.new(0.85, 0, 0.5, 0)
	button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	button.BackgroundTransparency = 0.2
	button.Text = buttonText
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.AutoButtonColor = true
	button.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = button

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.8
	stroke.Thickness = 1.5
	stroke.Parent = button

	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil
	local hasDragged = false
	local dragThreshold = 8

	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			hasDragged = false
			dragStart = input.Position
			startPos = button.Position

			if input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end

			local stateConn
			stateConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					dragInput = nil
					if stateConn then
						stateConn:Disconnect()
					end
				end
			end)
		end
	end)

	button.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart

			if delta.Magnitude > dragThreshold then
				hasDragged = true
				local viewport = workspace.CurrentCamera.ViewportSize
				local btnSize = button.AbsoluteSize

				local targetX = (startPos.X.Scale * viewport.X) + startPos.X.Offset + delta.X
				local targetY = (startPos.Y.Scale * viewport.Y) + startPos.Y.Offset + delta.Y

				local clampedX = math.clamp(targetX, 0, viewport.X - btnSize.X)
				local clampedY = math.clamp(targetY, 0, viewport.Y - btnSize.Y)

				button.Position = UDim2.fromOffset(clampedX, clampedY)
			end
		end
	end)

	button.Activated:Connect(function()
		if not hasDragged and callback then
			callback()
		end
	end)

	return button
end

local btnMob
if isMobile then
	btnMob = createDraggableButton("Shoot", shoot)
end

destroyBtn.MouseButton1Click:Connect(function()
	Settings.Running = false
	inputConnection:Disconnect()
	highlightFolder:Destroy()
	screenGui:Destroy()
	script:Destroy()
	if btnMob then
		btnMob:Destroy()
	end
end)

task.spawn(function()
	while Settings.Running do
		rebuildHighlights()
		task.wait(0.25)
	end
end)
