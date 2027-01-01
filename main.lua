-- SE script (Centered Start Position + Collapsible Mobile Menu + Surveillance + Thin HP Tube ESP + Wall Check Tint + Desync)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local GUI_NAME = "SEScriptGui"
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local function clampOffsetToViewport(x, y, width, height)
	local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
	local clampedX = math.clamp(x, 6, math.max(6, vp.X - width - 6))
	local clampedY = math.clamp(y, 6, math.max(6, vp.Y - height - 6))
	return clampedX, clampedY
end

local function makeDraggable(dragHandle, moveTarget, onMoved)
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = moveTarget.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			local absSize = moveTarget.AbsoluteSize
			local x, y = clampOffsetToViewport(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y, absSize.X, absSize.Y)
			moveTarget.Position = UDim2.fromOffset(x, y)
			if onMoved then onMoved(moveTarget.Position) end
		end
	end)
end

-- Свёрнутый бейдж (стартовая точка — центр экрана)
local badgeBtn = Instance.new("TextButton")
badgeBtn.Name = "MenuBadge"
badgeBtn.Size = UDim2.fromOffset(44, 24)
badgeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
badgeBtn.Position = UDim2.fromScale(0.5, 0.5)
badgeBtn.BackgroundColor3 = Color3.fromRGB(18, 19, 24)
badgeBtn.Text = "SE"
badgeBtn.TextColor3 = Color3.fromRGB(235, 238, 245)
badgeBtn.TextSize = 11
badgeBtn.Font = Enum.Font.GothamBold
badgeBtn.AutoButtonColor = false
badgeBtn.Visible = true
badgeBtn.Parent = screenGui

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(0, 7)
badgeCorner.Parent = badgeBtn

local badgeStroke = Instance.new("UIStroke")
badgeStroke.Color = Color3.fromRGB(52, 56, 68)
badgeStroke.Thickness = 1
badgeStroke.Parent = badgeBtn

-- Компактная раскрытая панель (стартовая точка — центр экрана)
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(148, 109)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(17, 18, 23)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 8)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(48, 52, 64)
panelStroke.Thickness = 1
panelStroke.Parent = panel

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 22)
header.BackgroundTransparency = 1
header.Parent = panel

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -30, 1, 0)
titleLbl.Position = UDim2.fromOffset(8, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "SE script"
titleLbl.TextColor3 = Color3.fromRGB(232, 236, 244)
titleLbl.TextSize = 11
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(20, 18)
closeBtn.Position = UDim2.new(1, -23, 0.5, -9)
closeBtn.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
closeBtn.Text = "—"
closeBtn.TextColor3 = Color3.fromRGB(195, 200, 212)
closeBtn.TextSize = 10
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

local function createToggleRow(labelText, yPos)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -12, 0, 23)
	row.Position = UDim2.fromOffset(6, yPos)
	row.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
	row.BorderSizePixel = 0
	row.Parent = panel

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 5)
	rCorner.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -44, 1, 0)
	lbl.Position = UDim2.fromOffset(7, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(214, 218, 228)
	lbl.TextSize = 10
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local track = Instance.new("TextButton")
	track.Size = UDim2.fromOffset(30, 15)
	track.Position = UDim2.new(1, -35, 0.5, -7.5)
	track.BackgroundColor3 = Color3.fromRGB(64, 68, 80)
	track.Text = ""
	track.AutoButtonColor = false
	track.Parent = row

	local tCorner = Instance.new("UICorner")
	tCorner.CornerRadius = UDim.new(1, 0)
	tCorner.Parent = track

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(11, 11)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local kCorner = Instance.new("UICorner")
	kCorner.CornerRadius = UDim.new(1, 0)
	kCorner.Parent = knob

	local state = false
	local function setState(v)
		state = v
		track.BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(64, 68, 80)
		knob.Position = state and UDim2.fromOffset(17, 2) or UDim2.fromOffset(2, 2)
	end

	return track, setState
end

local survTrack, setSurvState = createToggleRow("surveillance", 25)
local espTrack, setEspState = createToggleRow("ESP", 52)
local desyncTrack, setDesyncState = createToggleRow("desync", 79)

local survEnabled = false
local espEnabled = false
local desyncEnabled = false

-- Переводим стартовую позицию из Scale в Offset, чтобы Drag работал ровно от центра
task.defer(function()
	local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
	local bx, by = clampOffsetToViewport(vp.X * 0.5 - badgeBtn.AbsoluteSize.X * 0.5, vp.Y * 0.5 - badgeBtn.AbsoluteSize.Y * 0.5, badgeBtn.AbsoluteSize.X, badgeBtn.AbsoluteSize.Y)
	badgeBtn.AnchorPoint = Vector2.zero
	badgeBtn.Position = UDim2.fromOffset(bx, by)

	local px, py = clampOffsetToViewport(vp.X * 0.5 - panel.AbsoluteSize.X * 0.5, vp.Y * 0.5 - panel.AbsoluteSize.Y * 0.5, panel.AbsoluteSize.X, panel.AbsoluteSize.Y)
	panel.AnchorPoint = Vector2.zero
	panel.Position = UDim2.fromOffset(px, py)
end)

local badgeMoved = false
makeDraggable(badgeBtn, badgeBtn, function() badgeMoved = true end)
makeDraggable(header, panel, nil)

badgeBtn.MouseButton1Click:Connect(function()
	if badgeMoved then badgeMoved = false return end
	local bCenterX = badgeBtn.Position.X.Offset + badgeBtn.AbsoluteSize.X * 0.5
	local bCenterY = badgeBtn.Position.Y.Offset + badgeBtn.AbsoluteSize.Y * 0.5
	local px, py = clampOffsetToViewport(bCenterX - panel.AbsoluteSize.X * 0.5, bCenterY - panel.AbsoluteSize.Y * 0.5, panel.AbsoluteSize.X, panel.AbsoluteSize.Y)
	panel.Position = UDim2.fromOffset(px, py)
	badgeBtn.Visible = false
	panel.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
	local pCenterX = panel.Position.X.Offset + panel.AbsoluteSize.X * 0.5
	local pCenterY = panel.Position.Y.Offset + panel.AbsoluteSize.Y * 0.5
	local bx, by = clampOffsetToViewport(pCenterX - badgeBtn.AbsoluteSize.X * 0.5, pCenterY - badgeBtn.AbsoluteSize.Y * 0.5, badgeBtn.AbsoluteSize.X, badgeBtn.AbsoluteSize.Y)
	badgeBtn.Position = UDim2.fromOffset(bx, by)
	panel.Visible = false
	badgeBtn.Visible = true
end)

-- Локальный маркер "точки зависания" для себя
local anchorPart = Instance.new("Part")
anchorPart.Name = "SE_DesyncAnchor"
anchorPart.Size = Vector3.new(1.4, 1.4, 1.4)
anchorPart.Shape = Enum.PartType.Ball
anchorPart.Material = Enum.Material.Neon
anchorPart.Color = Color3.fromRGB(34, 197, 94)
anchorPart.Transparency = 0.35
anchorPart.Anchored = true
anchorPart.CanCollide = false
anchorPart.CanQuery = false
anchorPart.CanTouch = false
anchorPart.Parent = nil

local desyncCFrame = nil
local savedPhysics = {}

local function clearAnchor()
	anchorPart.Parent = nil
end

local function applyDesyncState(enable)
	desyncEnabled = enable
	setDesyncState(desyncEnabled)

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		desyncCFrame = nil
		clearAnchor()
		return
	end

	if desyncEnabled then
		desyncCFrame = root.CFrame
		anchorPart.CFrame = desyncCFrame
		anchorPart.Parent = Workspace

		savedPhysics = {}
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				savedPhysics[part] = part.AssemblyLinearVelocity
				pcall(function()
					if sethiddenproperty then
						sethiddenproperty(part, "NetworkIsSleeping", true)
					end
				end)
			end
		end
	else
		local currentCF = root.CFrame
		desyncCFrame = nil
		clearAnchor()
		root.CFrame = currentCF
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

local function resetAutoRotate()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and not hum.AutoRotate then
		hum.AutoRotate = true
	end
end

survTrack.MouseButton1Click:Connect(function()
	survEnabled = not survEnabled
	setSurvState(survEnabled)
	if not survEnabled then resetAutoRotate() end
end)

espTrack.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
	setEspState(espEnabled)
end)

desyncTrack.MouseButton1Click:Connect(function()
	applyDesyncState(not desyncEnabled)
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	desyncEnabled = false
	desyncCFrame = nil
	clearAnchor()
	setDesyncState(false)
	task.defer(function()
		local hum = char:WaitForChild("Humanoid", 5)
		if hum then hum.AutoRotate = true end
	end)
end)

local function hasEquippedWeapon()
	local char = LocalPlayer.Character
	if not char then return false end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then return true end
	end
	return false
end

local function getNearestLivingEnemy()
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end

	local bestRoot = nil
	local bestDist = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root then
				local d = (root.Position - myRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestRoot = root
				end
			end
		end
	end
	return bestRoot
end

local function isTargetVisible(targetChar, targetRoot)
	if not Camera or not targetRoot then return false end
	local origin = Camera.CFrame.Position
	local direction = targetRoot.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	if targetChar then table.insert(ignore, targetChar) end
	params.FilterDescendantsInstances = ignore

	local result = Workspace:Raycast(origin, direction, params)
	return result == nil
end

-- ESP: тонкий бокс + узкая колбочка HP + Wall Check Tint
local espFolder = Instance.new("Folder")
espFolder.Name = "ThinBoxHpEsp"
espFolder.Parent = screenGui

local espCache = {}

local function getEspEntry(plr)
	if espCache[plr] then return espCache[plr] end

	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = espFolder

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(238, 242, 248)
	boxStroke.Thickness = 1.15
	boxStroke.Parent = box

	local hpTube = Instance.new("Frame")
	hpTube.BackgroundColor3 = Color3.fromRGB(15, 17, 21)
	hpTube.BorderSizePixel = 0
	hpTube.Visible = false
	hpTube.Parent = espFolder

	local tubeCorner = Instance.new("UICorner")
	tubeCorner.CornerRadius = UDim.new(1, 0)
	tubeCorner.Parent = hpTube

	local tubeStroke = Instance.new("UIStroke")
	tubeStroke.Color = Color3.fromRGB(32, 35, 43)
	tubeStroke.Thickness = 0.8
	tubeStroke.Parent = hpTube

	local hpFill = Instance.new("Frame")
	hpFill.AnchorPoint = Vector2.new(0, 1)
	hpFill.Position = UDim2.new(0, 0, 1, 0)
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpTube

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = hpFill

	local grad = Instance.new("UIGradient")
	grad.Rotation = -90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 68, 68)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 158, 11)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 197, 94)),
	})
	grad.Parent = hpFill

	espCache[plr] = { box = box, boxStroke = boxStroke, hpTube = hpTube, hpFill = hpFill }
	return espCache[plr]
end

local function removeEspEntry(plr)
	local entry = espCache[plr]
	if entry then
		entry.box:Destroy()
		entry.hpTube:Destroy()
		espCache[plr] = nil
	end
end

Players.PlayerRemoving:Connect(removeEspEntry)

RunService.Heartbeat:Connect(function()
	if desyncEnabled and desyncCFrame then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			pcall(function()
				if sethiddenproperty then
					sethiddenproperty(root, "NetworkIsSleeping", true)
				end
			end)
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	Camera = Workspace.CurrentCamera

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	local canSurveil = survEnabled and hum and root and hum.Health > 0 and hasEquippedWeapon()
	if canSurveil then
		local targetRoot = getNearestLivingEnemy()
		if targetRoot then
			hum.AutoRotate = false
			local flatPos = Vector3.new(targetRoot.Position.X, root.Position.Y, targetRoot.Position.Z)
			if (flatPos - root.Position).Magnitude > 0.05 then
				local goalCF = CFrame.lookAt(root.Position, flatPos)
				root.CFrame = root.CFrame:Lerp(goalCF, math.clamp(dt * 15, 0, 1))
			end

			if Camera then
				local camPos = Camera.CFrame.Position
				local camGoal = CFrame.lookAt(camPos, targetRoot.Position + Vector3.new(0, 1.1, 0))
				Camera.CFrame = Camera.CFrame:Lerp(camGoal, math.clamp(dt * 4.5, 0, 1))
			end
		else
			resetAutoRotate()
		end
	else
		resetAutoRotate()
	end

	for plr in pairs(espCache) do
		if not plr.Parent then removeEspEntry(plr) end
	end

	if not espEnabled or not Camera then
		for _, entry in pairs(espCache) do
			entry.box.Visible = false
			entry.hpTube.Visible = false
		end
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local entry = getEspEntry(plr)
			local pChar = plr.Character
			local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
			local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")

			if pHum and pHum.Health > 0 and pRoot then
				local topPos, topOn = Camera:WorldToViewportPoint(pRoot.Position + Vector3.new(0, 3.0, 0))
				local botPos, botOn = Camera:WorldToViewportPoint(pRoot.Position - Vector3.new(0, 3.5, 0))

				if topOn and botOn and topPos.Z > 0 then
					local height = math.max(16, math.abs(botPos.Y - topPos.Y))
					local width = math.clamp(height * 0.56, 12, 220)
					local centerX = (topPos.X + botPos.X) * 0.5
					local leftX = centerX - width * 0.5
					local topY = math.min(topPos.Y, botPos.Y)

					local visible = isTargetVisible(pChar, pRoot)
					entry.boxStroke.Color = visible and Color3.fromRGB(240, 244, 250) or Color3.fromRGB(120, 128, 146)
					entry.boxStroke.Transparency = visible and 0 or 0.45

					entry.box.Size = UDim2.fromOffset(width, height)
					entry.box.Position = UDim2.fromOffset(leftX, topY)
					entry.box.Visible = true

					local hpRatio = math.clamp(pHum.Health / math.max(pHum.MaxHealth, 1), 0, 1)
					local tubeWidth = (height > 90) and 3 or 2
					entry.hpTube.Size = UDim2.fromOffset(tubeWidth, height)
					entry.hpTube.Position = UDim2.fromOffset(leftX + width + 1, topY)
					entry.hpTube.Visible = true
					entry.hpFill.BackgroundTransparency = visible and 0 or 0.35

					entry.hpFill.Size = UDim2.new(1, 0, hpRatio, 0)
				else
					entry.box.Visible = false
					entry.hpTube.Visible = false
				end
			else
				entry.box.Visible = false
				entry.hpTube.Visible = false
			end
		end
	end
end)
