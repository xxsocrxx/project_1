--// AetherUI - Auto-chained dengan loading.lua
--// Repo: https://github.com/xxsocrxx/project_1

--// [1] Otomatis jalankan loading.lua terlebih dahulu
pcall(function()
	local Loader = loadstring(game:HttpGet("https://raw.githubusercontent.com/xxsocrxx/project_1/refs/heads/main/loading.lua?t=" .. os.time()))()
	if Loader and Loader.Play then
		Loader:Play({
			Title = "AETHER HUB",
			Subtitle = "Modern PC & Mobile Interface",
			Emblem = "A",
			Duration = 3,
		})
	end
end)

--// [2] Setelah loading selesai, lanjut build UI
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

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

local Theme = {
	Background = Color3.fromRGB(16, 17, 23),
	Sidebar = Color3.fromRGB(21, 23, 31),
	Card = Color3.fromRGB(28, 31, 41),
	CardHover = Color3.fromRGB(36, 40, 54),
	Topbar = Color3.fromRGB(20, 22, 30),
	Border = Color3.fromRGB(48, 53, 70),
	Accent = Color3.fromRGB(99, 102, 241),
	AccentLight = Color3.fromRGB(129, 140, 248),
	TextPrimary = Color3.fromRGB(243, 244, 248),
	TextSecondary = Color3.fromRGB(156, 163, 175),
	Success = Color3.fromRGB(52, 211, 153),
	Warning = Color3.fromRGB(251, 191, 36),
	Danger = Color3.fromRGB(239, 68, 68),
}

local AetherUI = {}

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

local function MakeDraggable(dragHandle, targetFrame, connections, onClickIfNoDrag)
	local dragging = false
	local dragStart, startPos
	local moved = false

	table.insert(connections, dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if not moved and onClickIfNoDrag then
				onClickIfNoDrag()
			end
		end
	end))
end

function AetherUI:CreateWindow(config)
	config = config or {}
	local TitleText = config.Name or "Aether Hub"
	local SubtitleText = config.Subtitle or "v1.0 • Clean Edition"
	local GuiParent = GetGuiParent()

	local old = GuiParent:FindFirstChild("AetherUI_Screen")
	if old then old:Destroy() end

	local Connections = {}
	local IsMinimized = false
	local IsExpanded = false
	local NormalSize = UDim2.fromOffset(560, 380)
	local ExpandedSize = UDim2.fromOffset(720, 460)

	local ScreenGui = Create("ScreenGui", {
		Name = "AetherUI_Screen",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GuiParent,
	})

	local ResponsiveScale = Create("UIScale", { Scale = 1 })
	local Root = Create("Frame", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = ScreenGui,
	}, { ResponsiveScale })

	local function UpdateResponsiveScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		ResponsiveScale.Scale = math.clamp(math.min(vp.X / 660, vp.Y / 450), 0.62, 1)
	end

	UpdateResponsiveScale()
	if workspace.CurrentCamera then
		table.insert(Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
	end

	local WindowScale = Create("UIScale", { Scale = 0.92 })

	local MainFrame = Create("Frame", {
		Name = "MainFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = NormalSize,
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = Root,
	}, {
		WindowScale,
		Create("UICorner", { CornerRadius = UDim.new(0, 14) }),
		Create("UIStroke", { Color = Theme.Border, Thickness = 1.2, Transparency = 0.25 }),
	})

	Tween(WindowScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

	--// TOPBAR
	local Topbar = Create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = Theme.Topbar,
		BorderSizePixel = 0,
		Parent = MainFrame,
	}, {
		Create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
			BackgroundColor3 = Theme.Border,
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
		}),
	})

	Create("Frame", {
		Size = UDim2.new(1, -150, 1, 0),
		Position = UDim2.fromOffset(16, 0),
		BackgroundTransparency = 1,
		Parent = Topbar,
	}, {
		Create("Frame", {
			Size = UDim2.fromOffset(8, 8),
			Position = UDim2.new(0, 0, 0.5, -4),
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
		Create("TextLabel", {
			Size = UDim2.new(1, -20, 0, 20),
			Position = UDim2.fromOffset(16, 7),
			BackgroundTransparency = 1,
			Text = TitleText,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		Create("TextLabel", {
			Size = UDim2.new(1, -20, 0, 14),
			Position = UDim2.fromOffset(16, 26),
			BackgroundTransparency = 1,
			Text = SubtitleText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})

	local Controls = Create("Frame", {
		Size = UDim2.fromOffset(108, 30),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = Topbar,
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}),
	})

	local function CreateTopbarBtn(symbol, hoverColor)
		local btn = Create("TextButton", {
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = Theme.Card,
			Text = symbol,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = Theme.TextSecondary,
			AutoButtonColor = false,
			Parent = Controls,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 }),
		})

		btn.MouseEnter:Connect(function()
			Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = hoverColor or Theme.CardHover, TextColor3 = Theme.TextPrimary })
		end)
		btn.MouseLeave:Connect(function()
			Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Card, TextColor3 = Theme.TextSecondary })
		end)
		return btn
	end

	local MinimizeBtn = CreateTopbarBtn("–", Theme.CardHover)
	local ExpandBtn   = CreateTopbarBtn("□", Theme.Accent)
	local CloseBtn    = CreateTopbarBtn("×", Theme.Danger)

	MakeDraggable(Topbar, MainFrame, Connections)

	--// FLOATING PILL (FPS & PING)
	local PillScale = Create("UIScale", { Scale = 0 })

	local FloatingPill = Create("Frame", {
		Name = "FloatingStatusPill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(186, 36),
		BackgroundColor3 = Theme.Background,
		Visible = false,
		Parent = Root,
	}, {
		PillScale,
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", { Color = Theme.Accent, Thickness = 1.4, Transparency = 0.25 }),
	})

	local PillDot = Create("Frame", {
		Size = UDim2.fromOffset(8, 8),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		BackgroundColor3 = Theme.Success,
		BorderSizePixel = 0,
		Parent = FloatingPill,
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

	local PillLabel = Create("TextLabel", {
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.fromOffset(28, 0),
		BackgroundTransparency = 1,
		RichText = true,
		Text = "60 FPS  •  0 ms",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = FloatingPill,
	})

	local function SetMinimized(state)
		if IsMinimized == state then return end
		IsMinimized = state
		if state then
			Tween(WindowScale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Scale = 0.85 })
			task.delay(0.18, function()
				if IsMinimized then
					MainFrame.Visible = false
					FloatingPill.Visible = true
					Tween(PillScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				end
			end)
		else
			Tween(PillScale, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Scale = 0 })
			task.delay(0.14, function()
				if not IsMinimized then
					FloatingPill.Visible = false
					MainFrame.Visible = true
					Tween(WindowScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				end
			end)
		end
	end

	MinimizeBtn.MouseButton1Click:Connect(function() SetMinimized(true) end)
	MakeDraggable(FloatingPill, FloatingPill, Connections, function() SetMinimized(false) end)

	ExpandBtn.MouseButton1Click:Connect(function()
		IsExpanded = not IsExpanded
		ExpandBtn.Text = IsExpanded and "❐" or "□"
		Tween(MainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = IsExpanded and ExpandedSize or NormalSize,
		})
	end)

	local function DestroyUI()
		Tween(WindowScale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Scale = 0.8 })
		task.delay(0.2, function()
			for _, conn in ipairs(Connections) do
				if conn.Connected then conn:Disconnect() end
			end
			if ScreenGui then ScreenGui:Destroy() end
		end)
	end

	CloseBtn.MouseButton1Click:Connect(DestroyUI)

	table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == (config.ToggleKey or Enum.KeyCode.RightControl) then
			SetMinimized(not IsMinimized)
		end
	end))

	local frameCount = 0
	local lastCheck = os.clock()

	table.insert(Connections, RunService.RenderStepped:Connect(function()
		frameCount += 1
		local now = os.clock()
		if now - lastCheck >= 0.5 then
			local fps = math.floor((frameCount / (now - lastCheck)) + 0.5)
			frameCount = 0
			lastCheck = now

			local ping = 0
			pcall(function()
				ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
			end)

			local fpsHex = fps >= 50 and "#34D399" or (fps >= 30 and "#FBBF24" or "#EF4444")
			local pingHex = ping <= 80 and "#34D399" or (ping <= 150 and "#FBBF24" or "#EF4444")

			PillLabel.Text = string.format(
				'<font color="%s">%d FPS</font>  <font color="#6B7280">•</font>  <font color="%s">%d ms</font>',
				fpsHex, fps, pingHex, ping
			)
			PillDot.BackgroundColor3 = (fps >= 45 and ping <= 120) and Theme.Success or Theme.Warning
		end
	end))

	--// BODY
	local Body = Create("Frame", {
		Size = UDim2.new(1, 0, 1, -48),
		Position = UDim2.fromOffset(0, 48),
		BackgroundTransparency = 1,
		Parent = MainFrame,
	})

	local Sidebar = Create("ScrollingFrame", {
		Size = UDim2.new(0, 145, 1, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Border,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = Body,
	}, {
		Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
	})

	Create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.fromOffset(145, 0),
		BackgroundColor3 = Theme.Border,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Parent = Body,
	})

	local ContentHolder = Create("Frame", {
		Size = UDim2.new(1, -146, 1, 0),
		Position = UDim2.fromOffset(146, 0),
		BackgroundTransparency = 1,
		Parent = Body,
	})

	--// DROPDOWN POP-UP
	local PopupOverlay = Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 30,
		Parent = MainFrame,
	})

	local PopupScale = Create("UIScale", { Scale = 0.88 })

	local PopupBox = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(300, 240),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 31,
		Parent = PopupOverlay,
	}, {
		PopupScale,
		Create("UICorner", { CornerRadius = UDim.new(0, 12) }),
		Create("UIStroke", { Color = Theme.Accent, Thickness = 1.2, Transparency = 0.35 }),
	})

	local PopupTitle = Create("TextLabel", {
		Size = UDim2.new(1, -48, 0, 40),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = "Select Option",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 32,
		Parent = PopupBox,
	})

	local PopupCloseBtn = Create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0, 20),
		BackgroundColor3 = Theme.Card,
		Text = "×",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.TextSecondary,
		AutoButtonColor = false,
		ZIndex = 32,
		Parent = PopupBox,
	}, { Create("UICorner", { CornerRadius = UDim.new(0, 7) }) })

	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 40),
		BackgroundColor3 = Theme.Border,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 32,
		Parent = PopupBox,
	})

	local PopupList = Create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.fromOffset(0, 44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 32,
		Parent = PopupBox,
	}, {
		Create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
	})

	local function CloseDropdownPopup()
		Tween(PopupOverlay, TweenInfo.new(0.16), { BackgroundTransparency = 1 })
		Tween(PopupScale, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Scale = 0.88 })
		task.delay(0.16, function() PopupOverlay.Visible = false end)
	end

	PopupOverlay.MouseButton1Click:Connect(CloseDropdownPopup)
	PopupCloseBtn.MouseButton1Click:Connect(CloseDropdownPopup)

	local function OpenDropdownPopup(title, options, currentSelected, onSelect)
		PopupTitle.Text = title
		for _, child in ipairs(PopupList:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end

		for _, opt in ipairs(options) do
			local isSelected = (opt == currentSelected)
			local itemBtn = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = isSelected and Theme.Accent or Theme.Card,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 33,
				Parent = PopupList,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
				Create("UIStroke", {
					Color = isSelected and Theme.AccentLight or Theme.Border,
					Thickness = 1,
					Transparency = isSelected and 0.2 or 0.55,
				}),
				Create("TextLabel", {
					Size = UDim2.new(1, -34, 1, 0),
					Position = UDim2.fromOffset(12, 0),
					BackgroundTransparency = 1,
					Text = tostring(opt),
					Font = isSelected and Enum.Font.GothamBold or Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 34,
				}),
				Create("TextLabel", {
					Size = UDim2.fromOffset(24, 34),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					BackgroundTransparency = 1,
					Text = isSelected and "✓" or "",
					Font = Enum.Font.GothamBold,
					TextSize = 14,
					TextColor3 = Theme.TextPrimary,
					ZIndex = 34,
				}),
			})

			itemBtn.MouseEnter:Connect(function()
				if not isSelected then Tween(itemBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.CardHover }) end
			end)
			itemBtn.MouseLeave:Connect(function()
				if not isSelected then Tween(itemBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Card }) end
			end)
			itemBtn.MouseButton1Click:Connect(function()
				onSelect(opt)
				CloseDropdownPopup()
			end)
		end

		PopupOverlay.Visible = true
		PopupScale.Scale = 0.88
		Tween(PopupOverlay, TweenInfo.new(0.18), { BackgroundTransparency = 0.45 })
		Tween(PopupScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	end

	--// NOTIFICATIONS
	local NotifyHolder = Create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 270, 0.6, 0),
		BackgroundTransparency = 1,
		Parent = Root,
	}, {
		Create("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
		}),
	})

	local Window = {}
	local Tabs = {}
	local ActiveTab = nil

	function Window:Destroy() DestroyUI() end

	function Window:Notify(cfg)
		cfg = cfg or {}
		local duration = cfg.Duration or 3
		local card = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 60),
			BackgroundColor3 = Theme.Sidebar,
			BackgroundTransparency = 1,
			Parent = NotifyHolder,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
			Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.2 }),
			Create("Frame", {
				Size = UDim2.new(0, 3, 1, -16),
				Position = UDim2.fromOffset(0, 8),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			Create("TextLabel", {
				Size = UDim2.new(1, -20, 0, 18),
				Position = UDim2.fromOffset(12, 8),
				BackgroundTransparency = 1,
				Text = cfg.Title or "Notification",
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			Create("TextLabel", {
				Size = UDim2.new(1, -20, 0, 26),
				Position = UDim2.fromOffset(12, 26),
				BackgroundTransparency = 1,
				Text = cfg.Content or "",
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextColor3 = Theme.TextSecondary,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			}),
		})

		Tween(card, TweenInfo.new(0.22), { BackgroundTransparency = 0 })
		task.delay(duration, function()
			if card and card.Parent then
				Tween(card, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
				task.delay(0.2, function() if card then card:Destroy() end end)
			end
		end)
	end

	function Window:CreateTab(tabName)
		local TabBtn = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Theme.Sidebar,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = Sidebar,
		}, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })

		local TabIndicator = Create("Frame", {
			Size = UDim2.new(0, 3, 0, 16),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = TabBtn,
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		local TabLabel = Create("TextLabel", {
			Size = UDim2.new(1, -18, 1, 0),
			Position = UDim2.fromOffset(12, 0),
			BackgroundTransparency = 1,
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = TabBtn,
		})

		local Page = Create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Border,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			Parent = ContentHolder,
		}, {
			Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
			Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
		})

		local TabObj = { Button = TabBtn, Indicator = TabIndicator, Label = TabLabel, Page = Page }

		local function SelectTab()
			for _, t in ipairs(Tabs) do
				t.Page.Visible = false
				Tween(t.Button, TweenInfo.new(0.15), { BackgroundTransparency = 1 })
				Tween(t.Indicator, TweenInfo.new(0.15), { BackgroundTransparency = 1 })
				Tween(t.Label, TweenInfo.new(0.15), { TextColor3 = Theme.TextSecondary })
				t.Label.Font = Enum.Font.GothamMedium
			end
			ActiveTab = TabObj
			Page.Visible = true
			Tween(TabBtn, TweenInfo.new(0.18), { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0 })
			Tween(TabIndicator, TweenInfo.new(0.18), { BackgroundTransparency = 0 })
			Tween(TabLabel, TweenInfo.new(0.18), { TextColor3 = Theme.TextPrimary })
			TabLabel.Font = Enum.Font.GothamBold
		end

		TabBtn.MouseButton1Click:Connect(SelectTab)
		table.insert(Tabs, TabObj)
		if not ActiveTab then SelectTab() end

		function TabObj:CreateSection(title)
			Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
				Text = string.upper(title),
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.AccentLight,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = Page,
			})
		end

		function TabObj:CreateButton(cfg)
			local btn = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundColor3 = Theme.Card,
				Text = "",
				AutoButtonColor = false,
				Parent = Page,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 }),
				Create("TextLabel", {
					Size = UDim2.new(1, -50, 1, 0),
					Position = UDim2.fromOffset(14, 0),
					BackgroundTransparency = 1,
					Text = cfg.Name or "Button",
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Create("TextLabel", {
					Size = UDim2.fromOffset(24, 40),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					BackgroundTransparency = 1,
					Text = "›",
					Font = Enum.Font.GothamBold,
					TextSize = 18,
					TextColor3 = Theme.TextSecondary,
				}),
			})

			btn.MouseEnter:Connect(function() Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.CardHover }) end)
			btn.MouseLeave:Connect(function() Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Card }) end)
			btn.MouseButton1Click:Connect(function()
				if cfg.Callback then cfg.Callback() end
			end)
		end

		function TabObj:CreateToggle(cfg)
			local state = cfg.Default or false

			local holder = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundColor3 = Theme.Card,
				Text = "",
				AutoButtonColor = false,
				Parent = Page,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 }),
				Create("TextLabel", {
					Size = UDim2.new(1, -70, 1, 0),
					Position = UDim2.fromOffset(14, 0),
					BackgroundTransparency = 1,
					Text = cfg.Name or "Toggle",
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			})

			local track = Create("Frame", {
				Size = UDim2.fromOffset(40, 22),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				BackgroundColor3 = state and Theme.Accent or Theme.Border,
				BorderSizePixel = 0,
				Parent = holder,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

			local knob = Create("Frame", {
				Size = UDim2.fromOffset(16, 16),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = Theme.TextPrimary,
				BorderSizePixel = 0,
				Parent = track,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

			local function SetState(val)
				state = val
				Tween(track, TweenInfo.new(0.18), { BackgroundColor3 = state and Theme.Accent or Theme.Border })
				Tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				})
				if cfg.Callback then cfg.Callback(state) end
			end

			holder.MouseButton1Click:Connect(function() SetState(not state) end)
			return { Set = SetState }
		end

		function TabObj:CreateSlider(cfg)
			local minVal = cfg.Min or 0
			local maxVal = cfg.Max or 100
			local current = math.clamp(cfg.Default or minVal, minVal, maxVal)
			local suffix = cfg.Suffix or ""

			local card = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 56),
				BackgroundColor3 = Theme.Card,
				Parent = Page,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 }),
				Create("TextLabel", {
					Size = UDim2.new(1, -90, 0, 22),
					Position = UDim2.fromOffset(14, 6),
					BackgroundTransparency = 1,
					Text = cfg.Name or "Slider",
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			})

			local valLabel = Create("TextLabel", {
				Size = UDim2.fromOffset(70, 22),
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -14, 0, 6),
				BackgroundTransparency = 1,
				Text = tostring(current) .. suffix,
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = Theme.AccentLight,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = card,
			})

			local barBg = Create("TextButton", {
				Size = UDim2.new(1, -28, 0, 8),
				Position = UDim2.fromOffset(14, 36),
				BackgroundColor3 = Theme.Background,
				Text = "",
				AutoButtonColor = false,
				Parent = card,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

			local pct = (current - minVal) / math.max(maxVal - minVal, 1)
			local barFill = Create("Frame", {
				Size = UDim2.fromScale(pct, 1),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Parent = barBg,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

			local sliding = false
			local function UpdateFromInput(inputPosX)
				local rel = math.clamp((inputPosX - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
				current = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
				barFill.Size = UDim2.fromScale(rel, 1)
				valLabel.Text = tostring(current) .. suffix
				if cfg.Callback then cfg.Callback(current) end
			end

			barBg.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					UpdateFromInput(input.Position.X)
				end
			end)
			table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					UpdateFromInput(input.Position.X)
				end
			end))
			table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					sliding = false
				end
			end))
		end

		function TabObj:CreateDropdown(cfg)
			local options = cfg.Options or {}
			local selected = cfg.Default or options[1] or "None"

			local btn = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 42),
				BackgroundColor3 = Theme.Card,
				Text = "",
				AutoButtonColor = false,
				Parent = Page,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 }),
				Create("TextLabel", {
					Size = UDim2.new(0.5, -14, 1, 0),
					Position = UDim2.fromOffset(14, 0),
					BackgroundTransparency = 1,
					Text = cfg.Name or "Dropdown",
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			})

			local valuePill = Create("Frame", {
				Size = UDim2.new(0.46, 0, 0, 26),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				BackgroundColor3 = Theme.Sidebar,
				Parent = btn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				Create("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.4 }),
			})

			local valueText = Create("TextLabel", {
				Size = UDim2.new(1, -24, 1, 0),
				Position = UDim2.fromOffset(10, 0),
				BackgroundTransparency = 1,
				Text = tostring(selected),
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.AccentLight,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = valuePill,
			})

			Create("TextLabel", {
				Size = UDim2.fromOffset(18, 26),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				BackgroundTransparency = 1,
				Text = "▾",
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = Theme.TextSecondary,
				Parent = valuePill,
			})

			btn.MouseEnter:Connect(function() Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.CardHover }) end)
			btn.MouseLeave:Connect(function() Tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Card }) end)

			btn.MouseButton1Click:Connect(function()
				OpenDropdownPopup(cfg.Name or "Select Option", options, selected, function(choice)
					selected = choice
					valueText.Text = tostring(choice)
					if cfg.Callback then cfg.Callback(choice) end
				end)
			end)

			return {
				Set = function(val)
					selected = val
					valueText.Text = tostring(val)
				end,
				Refresh = function(newOptions)
					options = newOptions or {}
				end,
			}
		end

		return TabObj
	end

	return Window
end

--// [3] ISI MENU UI KAMU (edit tab & fitur di bawah ini)
local Window = AetherUI:CreateWindow({
	Name = "Aether Hub",
	Subtitle = "v1.0 • PC & Mobile",
})

local MainTab = Window:CreateTab("Main")
local VisualTab = Window:CreateTab("Visuals")
local SettingsTab = Window:CreateTab("Settings")

MainTab:CreateSection("Character")

MainTab:CreateToggle({
	Name = "Auto Sprint",
	Default = false,
	Callback = function(val)
		print("Auto Sprint:", val)
	end,
})

MainTab:CreateSlider({
	Name = "WalkSpeed",
	Min = 16,
	Max = 100,
	Default = 16,
	Suffix = " ws",
	Callback = function(val)
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = val end
	end,
})

MainTab:CreateDropdown({
	Name = "Mode Kamera",
	Options = { "Classic", "Smooth Follow", "Cinematic", "First Person", "Free Cam" },
	Default = "Classic",
	Callback = function(selected)
		Window:Notify({
			Title = "Mode Dipilih",
			Content = "Kamu memilih: " .. selected,
			Duration = 2.5,
		})
	end,
})

MainTab:CreateButton({
	Name = "Tes Notifikasi",
	Callback = function()
		Window:Notify({
			Title = "Berhasil!",
			Content = "Loading & UI tersambung mulus.",
			Duration = 3,
		})
	end,
})

VisualTab:CreateSection("Display")
VisualTab:CreateDropdown({
	Name = "Kualitas Grafik",
	Options = { "Low (Boost FPS)", "Balanced", "High", "Ultra" },
	Default = "Balanced",
	Callback = function(opt)
		print("Grafik:", opt)
	end,
})

SettingsTab:CreateSection("Info")
SettingsTab:CreateButton({
	Name = "Reset WalkSpeed",
	Callback = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
		Window:Notify({ Title = "Reset", Content = "WalkSpeed kembali ke 16.", Duration = 2 })
	end,
})

return AetherUI
