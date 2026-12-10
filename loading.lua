--// AetherLoader v1.0 - Standalone Cinematic Loading Screen (PC & Mobile Ready)
--// Upload file ini terpisah di GitHub (misal: loading.lua)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local function GetGuiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then return coreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function Create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local function Tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local AetherLoader = {}

function AetherLoader:Play(config)
	config = config or {}
	local TitleText = config.Title or "AETHER HUB"
	local SubtitleText = config.Subtitle or "Initializing Experience"
	local EmblemText = config.Emblem or "A"
	local AccentColor = config.AccentColor or Color3.fromRGB(99, 102, 241)
	local AccentSecondary = config.AccentSecondary or Color3.fromRGB(56, 189, 248)
	local Duration = config.Duration or 3.2
	local Steps = config.Steps or {
		{ Percent = 20, Text = "Checking environment..." },
		{ Percent = 48, Text = "Loading core modules..." },
		{ Percent = 76, Text = "Optimizing for device..." },
		{ Percent = 95, Text = "Finalizing interface..." },
		{ Percent = 100, Text = "Ready!" },
	}

	local GuiParent = GetGuiParent()
	local old = GuiParent:FindFirstChild("AetherLoader_Screen")
	if old then old:Destroy() end

	local Connections = {}
	local Alive = true

	local ScreenGui = Create("ScreenGui", {
		Name = "AetherLoader_Screen",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GuiParent,
	})

	-- Backdrop gelap halus
	local Backdrop = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 9, 13),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = ScreenGui,
	})

	-- Responsive Scale untuk PC & Mobile
	local ResponsiveScale = Create("UIScale", { Scale = 1 })
	local Root = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = ScreenGui,
	}, { ResponsiveScale })

	local function UpdateScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		ResponsiveScale.Scale = math.clamp(math.min(vp.X / 480, vp.Y / 320), 0.72, 1)
	end
	UpdateScale()
	if workspace.CurrentCamera then
		table.insert(Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale))
	end

	--// MAIN LOADING CARD
	local CardScale = Create("UIScale", { Scale = 0.85 })

	local Card = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(370, 225),
		BackgroundColor3 = Color3.fromRGB(16, 17, 24),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = Root,
	}, {
		CardScale,
		Create("UICorner", { CornerRadius = UDim.new(0, 18) }),
	})

	local CardStroke = Create("UIStroke", {
		Color = Color3.fromRGB(60, 66, 90),
		Thickness = 1.4,
		Transparency = 1,
		Parent = Card,
	})

	local StrokeGrad = Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, AccentColor),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(48, 53, 72)),
			ColorSequenceKeypoint.new(1, AccentSecondary),
		}),
		Parent = CardStroke,
	})

	-- Garis cahaya tipis di atas kartu
	local TopGlow = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.2,
		Parent = Card,
	}, {
		Create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, AccentColor),
				ColorSequenceKeypoint.new(0.5, AccentSecondary),
				ColorSequenceKeypoint.new(1, AccentColor),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0),
				NumberSequenceKeypoint.new(0.75, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})

	--// AMBIENT PARTICLES
	local Particles = {}
	for i = 1, 12 do
		local sz = math.random(2, 4)
		local p = Create("Frame", {
			Size = UDim2.fromOffset(sz, sz),
			Position = UDim2.fromScale(math.random() * 0.9 + 0.05, math.random()),
			BackgroundColor3 = (i % 2 == 0) and AccentColor or AccentSecondary,
			BackgroundTransparency = math.random(55, 80) / 100,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = Card,
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		table.insert(Particles, { Frame = p, Speed = math.random(12, 28) / 100 })
	end

	--// ORBITAL SPINNER & EMBLEM
	local SpinnerHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 24),
		Size = UDim2.fromOffset(64, 64),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = Card,
	})

	-- Ring Luar
	local OuterRing = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(62, 62),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = SpinnerHolder,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local OuterStroke = Create("UIStroke", {
		Color = Color3.fromRGB(255, 255, 255),
		Thickness = 2.6,
		Parent = OuterRing,
	})

	local OuterGrad = Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, AccentColor),
			ColorSequenceKeypoint.new(0.5, AccentSecondary),
			ColorSequenceKeypoint.new(1, AccentColor),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.45, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = OuterStroke,
	})

	-- Ring Dalam (putar berlawanan)
	local InnerRing = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = Color3.fromRGB(23, 25, 36),
		ZIndex = 4,
		Parent = SpinnerHolder,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local InnerStroke = Create("UIStroke", {
		Color = Color3.fromRGB(255, 255, 255),
		Thickness = 1.6,
		Parent = InnerRing,
	})

	local InnerGrad = Create("UIGradient", {
		Color = ColorSequence.new(AccentSecondary, AccentColor),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.6, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = InnerStroke,
	})

	local EmblemLabel = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = EmblemText,
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
		TextColor3 = Color3.fromRGB(245, 247, 255),
		ZIndex = 5,
		Parent = InnerRing,
	})

	--// TITLE & SUBTITLE
	local TitleLabel = Create("TextLabel", {
		Size = UDim2.new(1, -32, 0, 24),
		Position = UDim2.fromOffset(16, 100),
		BackgroundTransparency = 1,
		Text = TitleText,
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		TextColor3 = Color3.fromRGB(245, 247, 252),
		TextTransparency = 1,
		ZIndex = 3,
		Parent = Card,
	})

	local SubLabel = Create("TextLabel", {
		Size = UDim2.new(1, -32, 0, 16),
		Position = UDim2.fromOffset(16, 124),
		BackgroundTransparency = 1,
		Text = SubtitleText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(156, 163, 175),
		TextTransparency = 1,
		ZIndex = 3,
		Parent = Card,
	})

	--// PROGRESS BAR + SHIMMER + STATUS
	local StatusLabel = Create("TextLabel", {
		Size = UDim2.new(0.72, -24, 0, 18),
		Position = UDim2.fromOffset(24, 158),
		BackgroundTransparency = 1,
		Text = "Starting...",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(205, 210, 224),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 1,
		ZIndex = 3,
		Parent = Card,
	})

	local PercentLabel = Create("TextLabel", {
		Size = UDim2.new(0.28, -24, 0, 18),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 158),
		BackgroundTransparency = 1,
		Text = "0%",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = AccentSecondary,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTransparency = 1,
		ZIndex = 3,
		Parent = Card,
	})

	local BarTrack = Create("Frame", {
		Size = UDim2.new(1, -48, 0, 8),
		Position = UDim2.fromOffset(24, 182),
		BackgroundColor3 = Color3.fromRGB(28, 31, 43),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = Card,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local BarFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = BarTrack,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIGradient", {
			Color = ColorSequence.new(AccentColor, AccentSecondary),
		}),
	})

	local Shimmer = Create("Frame", {
		Size = UDim2.new(0.35, 0, 1, 0),
		Position = UDim2.fromScale(-0.4, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = BarFill,
	}, {
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})

	--// ANIMASI LOOP (Spinner, Border, Shimmer, Particles)
	local shimmerX = -0.4
	local elapsedPulse = 0

	table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
		if not Alive then return end
		OuterGrad.Rotation = (OuterGrad.Rotation + dt * 220) % 360
		InnerGrad.Rotation = (InnerGrad.Rotation - dt * 150) % 360
		StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 55) % 360

		elapsedPulse += dt
		local pulse = 1 + math.sin(elapsedPulse * 4) * 0.04
		EmblemLabel.TextSize = math.floor(22 * pulse)

		shimmerX += dt * 1.4
		if shimmerX > 1.4 then shimmerX = -0.4 end
		Shimmer.Position = UDim2.fromScale(shimmerX, 0)

		for _, p in ipairs(Particles) do
			local pos = p.Frame.Position
			local nextY = pos.Y.Scale - (p.Speed * dt)
			if nextY < -0.05 then nextY = 1.05 end
			p.Frame.Position = UDim2.fromScale(pos.X.Scale, nextY)
		end
	end))

	--// ANIMASI MASUK
	Tween(Backdrop, TweenInfo.new(0.35), { BackgroundTransparency = 0.42 })
	Tween(Card, TweenInfo.new(0.35), { BackgroundTransparency = 0 })
	Tween(CardStroke, TweenInfo.new(0.35), { Transparency = 0.15 })
	Tween(CardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	Tween(TitleLabel, TweenInfo.new(0.35), { TextTransparency = 0 })
	Tween(SubLabel, TweenInfo.new(0.4), { TextTransparency = 0 })
	Tween(StatusLabel, TweenInfo.new(0.4), { TextTransparency = 0 })
	Tween(PercentLabel, TweenInfo.new(0.4), { TextTransparency = 0 })

	--// PROSES LOADING STEP BY STEP
	local function RunSequence()
		task.wait(0.35)
		local currentPct = 0
		local stepDelay = math.max(Duration / math.max(#Steps, 1), 0.35)

		for _, step in ipairs(Steps) do
			local targetPct = math.clamp(step.Percent or 100, 0, 100)
			StatusLabel.Text = step.Text or "Loading..."

			Tween(BarFill, TweenInfo.new(stepDelay * 0.85, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(targetPct / 100, 1),
			})

			local startPct = currentPct
			local t0 = os.clock()
			local animTime = stepDelay * 0.85
			while os.clock() - t0 < animTime do
				local alpha = math.clamp((os.clock() - t0) / animTime, 0, 1)
				local shown = math.floor(startPct + (targetPct - startPct) * alpha + 0.5)
				PercentLabel.Text = shown .. "%"
				task.wait()
			end
			currentPct = targetPct
			PercentLabel.Text = targetPct .. "%"
			task.wait(stepDelay * 0.15)
		end

		--// SUKSES: Checkmark + Welcome
		local displayName = (LocalPlayer and (LocalPlayer.DisplayName or LocalPlayer.Name)) or "Player"
		EmblemLabel.Text = "✓"
		EmblemLabel.TextColor3 = Color3.fromRGB(52, 211, 153)
		StatusLabel.Text = "Welcome, " .. displayName .. "!"
		PercentLabel.TextColor3 = Color3.fromRGB(52, 211, 153)

		Tween(InnerRing, TweenInfo.new(0.25), { BackgroundColor3 = Color3.fromRGB(16, 42, 36) })
		task.wait(0.55)

		--// ANIMASI KELUAR
		Tween(CardScale, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Scale = 0.86 })
		Tween(Card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
		Tween(CardStroke, TweenInfo.new(0.25), { Transparency = 1 })
		Tween(Backdrop, TweenInfo.new(0.3), { BackgroundTransparency = 1 })
		Tween(TitleLabel, TweenInfo.new(0.2), { TextTransparency = 1 })
		Tween(SubLabel, TweenInfo.new(0.2), { TextTransparency = 1 })
		Tween(StatusLabel, TweenInfo.new(0.2), { TextTransparency = 1 })
		Tween(PercentLabel, TweenInfo.new(0.2), { TextTransparency = 1 })
		Tween(TopGlow, TweenInfo.new(0.2), { BackgroundTransparency = 1 })

		task.wait(0.32)
		Alive = false
		for _, conn in ipairs(Connections) do
			if conn.Connected then conn:Disconnect() end
		end
		if ScreenGui then ScreenGui:Destroy() end

		if config.OnComplete then
			config.OnComplete()
		end
	end

	if config.Async then
		task.spawn(RunSequence)
	else
		RunSequence()
	end
end

return AetherLoader
