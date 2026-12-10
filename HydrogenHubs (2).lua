--[[
    HYDROGEN HUBS  //  CYBER EDITION  v6.0  (update ke v7.0 lewat tab UPDATE)
    Jenis    : LocalScript saja (StarterPlayer > StarterPlayerScripts)
    Keybind  : RightShift = buka/tutup UI | F = Fly | X = Dash | C (tahan) = Zoom
    Fitur    : 110+ fitur di v6.0, +28 fitur baru setelah update ke v7.0 (tab UPDATE, loading 10 detik)
    Kategori : Player, Movement, ESP, Players, World, Visual, Camera, Teleport, Tools, Settings
]]

----------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------
local Players         = game:GetService("Players")
local TweenService    = game:GetService("TweenService")
local UIS             = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local Lighting        = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser     = game:GetService("VirtualUser")
local StarterGui      = game:GetService("StarterGui")
local GuiService      = game:GetService("GuiService")

local LP  = Players.LocalPlayer
local Cam = workspace.CurrentCamera
local T0  = os.time()

----------------------------------------------------------------
-- THEME
----------------------------------------------------------------
local C = {
	bg    = Color3.fromRGB(9, 9, 12),
	item  = Color3.fromRGB(21, 21, 28),
	red   = Color3.fromRGB(255, 30, 62),
	deep  = Color3.fromRGB(60, 6, 16),
	green = Color3.fromRGB(0, 255, 120),
	cyan  = Color3.fromRGB(0, 210, 255),
	gold  = Color3.fromRGB(255, 196, 46),
	text  = Color3.fromRGB(236, 236, 242),
	sub   = Color3.fromRGB(140, 140, 155),
	line  = Color3.fromRGB(52, 12, 22),
}
local F_TITLE = Enum.Font.Michroma
local F_UI    = Enum.Font.Jura
local F_CODE  = Enum.Font.Code
local FULL    = UDim.new(1, 0)

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local function New(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function Tw(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function Corner(o, r) return New("UICorner", {CornerRadius = r or UDim.new(0, 8)}, o) end

local K = ColorSequenceKeypoint.new
local NEON_RED = ColorSequence.new({K(0, C.red), K(0.5, Color3.fromRGB(70, 0, 14)), K(1, C.red)})
local RAINBOW  = ColorSequence.new({
	K(0, Color3.fromRGB(255, 0, 80)), K(0.2, Color3.fromRGB(255, 220, 0)), K(0.4, Color3.fromRGB(0, 255, 120)),
	K(0.6, Color3.fromRGB(0, 210, 255)), K(0.8, Color3.fromRGB(120, 80, 255)), K(1, Color3.fromRGB(255, 0, 80)),
})

local spinners, conns, neonGrads, logos = {}, {}, {}, {}

local function Neon(o, th)
	local s = New("UIStroke", {Thickness = th or 2, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
	local g = New("UIGradient", {Color = NEON_RED}, s)
	table.insert(spinners, g)
	table.insert(neonGrads, g)
	return s
end

-- Logo atom hidrogen (digambar dari bentuk, tanpa emoji)
local function MakeLogo(parent, size, pos)
	local h = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.fromScale(0.5, 0.5), Size = size, BackgroundTransparency = 1}, parent)
	New("UIAspectRatioConstraint", {AspectRatio = 1}, h)
	for _, rot in ipairs({0, 60, 120}) do
		local r = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.36),
			Rotation = rot, BackgroundTransparency = 1,
		}, h)
		New("UICorner", {CornerRadius = FULL}, r)
		New("UIStroke", {Color = C.red, Thickness = 1.6}, r)
		local a = math.rad(rot)
		local e = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + 0.48 * math.cos(a), 0.5 + 0.48 * math.sin(a)),
			Size = UDim2.fromScale(0.11, 0.11), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3,
		}, h)
		New("UICorner", {CornerRadius = FULL}, e)
	end
	local n = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.26, 0.26), BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 4}, h)
	New("UICorner", {CornerRadius = FULL}, n)
	local ni = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.1, 0.1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5}, h)
	New("UICorner", {CornerRadius = FULL}, ni)
	table.insert(logos, h)
	return h
end

----------------------------------------------------------------
-- GUI ROOT
----------------------------------------------------------------
for _, p in ipairs({LP:FindFirstChildOfClass("PlayerGui"), (gethui and gethui()) or nil}) do
	if p then
		for _, n in ipairs({"HydrogenHubs", "FoxHubs"}) do
			local old = p:FindFirstChild(n)
			if old then old:Destroy() end
		end
	end
end

local Gui = New("ScreenGui", {
	Name = "HydrogenHubs", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
local okParent = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

local TracerLayer = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0}, Gui)

----------------------------------------------------------------
-- TOAST
----------------------------------------------------------------
local Toast = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -70),
	Size = UDim2.fromOffset(270, 38), BackgroundColor3 = C.bg, ZIndex = 50,
}, Gui)
Corner(Toast, UDim.new(0, 8))
local ToastStroke = New("UIStroke", {Color = C.red, Thickness = 1.5}, Toast)
local ToastDot = New("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 12, 0.5, -4), BackgroundColor3 = C.red, ZIndex = 51}, Toast)
Corner(ToastDot, FULL)
local ToastLbl = New("TextLabel", {
	Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(30, 0), BackgroundTransparency = 1, ZIndex = 51,
	Font = F_UI, TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", TextTruncate = Enum.TextTruncate.AtEnd,
}, Toast)

local toastId, toastOn = 0, true
local function Notify(text, col)
	if not toastOn then return end
	toastId += 1
	local id = toastId
	ToastLbl.Text = text
	ToastStroke.Color = col or C.red
	ToastDot.BackgroundColor3 = col or C.red
	Tw(Toast, 0.4, {Position = UDim2.new(0.5, 0, 0, 16)}, Enum.EasingStyle.Back)
	task.delay(1.8, function()
		if id == toastId then Tw(Toast, 0.3, {Position = UDim2.new(0.5, 0, 0, -70)}) end
	end)
end

----------------------------------------------------------------
-- ORB (logo bulat + ring berdenyut)
----------------------------------------------------------------
local ORB = 58
local Orb = New("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 55, 0.5, 0),
	Size = UDim2.fromOffset(0, 0), BackgroundColor3 = C.bg, Text = "", AutoButtonColor = false, ZIndex = 5,
}, Gui)
Corner(Orb, FULL)
Neon(Orb, 2.5)
New("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(30, 6, 12), Color3.fromRGB(8, 8, 10)), Rotation = 90}, Orb)
MakeLogo(Orb, UDim2.fromScale(0.74, 0.74), UDim2.fromScale(0.5, 0.5))

local Ring = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, Orb)
Corner(Ring, FULL)
local RingStroke = New("UIStroke", {Color = C.red, Thickness = 2, Transparency = 0.2}, Ring)
TweenService:Create(Ring, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), {Size = UDim2.fromScale(1.75, 1.75)}):Play()
TweenService:Create(RingStroke, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), {Transparency = 1}):Play()

----------------------------------------------------------------
-- WINDOW
----------------------------------------------------------------
local vp = Cam.ViewportSize
local W, H = math.min(600, vp.X - 24), math.min(390, vp.Y - 24)
local WIN_SIZE = UDim2.fromOffset(W, H)
local lastPos = UDim2.fromScale(0.5, 0.5)

local Win = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = lastPos, Size = UDim2.fromOffset(ORB, ORB),
	BackgroundColor3 = C.bg, ClipsDescendants = true, Visible = false, ZIndex = 5,
}, Gui)
local WinCorner = Corner(Win, FULL)
Neon(Win, 2)
New("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(8, 8, 11), Color3.fromRGB(28, 6, 13)), Rotation = 60}, Win)

local Content = New("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1}, Win)

local Header = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, Content)
MakeLogo(Header, UDim2.fromOffset(34, 34), UDim2.fromOffset(30, 25))
local TitleGhost = New("TextLabel", {
	Position = UDim2.fromOffset(54, 6), Size = UDim2.new(0.6, 0, 0, 22), BackgroundTransparency = 1, TextTransparency = 1,
	Text = "HYDROGEN HUBS", Font = F_TITLE, TextSize = 15, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left,
}, Header)
New("TextLabel", {
	Position = UDim2.fromOffset(54, 6), Size = UDim2.new(0.6, 0, 0, 22), BackgroundTransparency = 1,
	Text = "HYDROGEN HUBS", Font = F_TITLE, TextSize = 15, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Left,
}, Header)
local SubTitle = New("TextLabel", {
	Position = UDim2.fromOffset(55, 29), Size = UDim2.new(0.6, 0, 0, 12), BackgroundTransparency = 1,
	Text = "// CYBER EDITION  v6.0  ::  MULTI-FUNCTION", Font = F_CODE, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Close = New("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = C.deep, Text = "X", Font = F_TITLE, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false,
}, Header)
Corner(Close, UDim.new(0, 7))
New("UIStroke", {Color = C.red, Thickness = 1}, Close)
Close.MouseEnter:Connect(function() Tw(Close, 0.2, {BackgroundColor3 = C.red}) end)
Close.MouseLeave:Connect(function() Tw(Close, 0.2, {BackgroundColor3 = C.deep}) end)

local UserChip = New("TextLabel", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(130, 20),
	BackgroundColor3 = C.item, Text = "@" .. LP.Name, Font = F_CODE, TextSize = 10, TextColor3 = C.sub,
	TextTruncate = Enum.TextTruncate.AtEnd, Visible = W >= 500,
}, Header)
Corner(UserChip, FULL)
New("UIStroke", {Color = C.line, Thickness = 1}, UserChip)

local Divider = New("Frame", {Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, Content)
New("UIGradient", {
	Color = ColorSequence.new(C.red, Color3.fromRGB(40, 0, 8)),
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
}, Divider)

local Side = New("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 56), Size = UDim2.new(0, 128, 1, -64), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Content)
New("UIListLayout", {Padding = UDim.new(0, 4)}, Side)
New("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6)}, Side)

New("Frame", {Position = UDim2.fromOffset(133, 58), Size = UDim2.new(0, 1, 1, -70), BackgroundColor3 = C.line, BorderSizePixel = 0}, Content)
local Pages = New("Frame", {Position = UDim2.fromOffset(142, 56), Size = UDim2.new(1, -152, 1, -64), BackgroundTransparency = 1, ClipsDescendants = true}, Content)

local function Bracket(x, y)
	local f = New("Frame", {
		AnchorPoint = Vector2.new(x, y), Position = UDim2.new(x, x == 0 and 5 or -5, y, y == 0 and 5 or -5),
		Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, ZIndex = 20,
	}, Content)
	New("Frame", {AnchorPoint = Vector2.new(x, y), Position = UDim2.fromScale(x, y), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 20}, f)
	New("Frame", {AnchorPoint = Vector2.new(x, y), Position = UDim2.fromScale(x, y), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 20}, f)
end
Bracket(0, 0) Bracket(1, 0) Bracket(0, 1) Bracket(1, 1)

local Scan = New("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.red, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 15}, Content)
New("UIGradient", {
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)}),
	Rotation = 90,
}, Scan)

----------------------------------------------------------------
-- DRAG
----------------------------------------------------------------
local function Drag(handle, target, onClick)
	local dragging, moved, start, orig = false, false, nil, nil
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, start, orig = true, false, i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					dragging = false
					if onClick and not moved then onClick() end
				end
			end)
		end
	end)
	table.insert(conns, UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			if moved then target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y) end
		end
	end))
end

----------------------------------------------------------------
-- BUKA / TUTUP
----------------------------------------------------------------
local opened, busy = false, false
local function OrbCenter() return Orb.AbsolutePosition + Vector2.new(ORB / 2, ORB / 2) end

local function Open()
	if busy or opened then return end
	busy, opened = true, true
	local oc = OrbCenter()
	Win.Position = UDim2.fromOffset(oc.X, oc.Y)
	Win.Size = UDim2.fromOffset(ORB, ORB)
	WinCorner.CornerRadius = FULL
	Content.GroupTransparency = 1
	Win.Visible = true
	Orb.Visible = false
	Tw(Win, 0.6, {Position = lastPos, Size = WIN_SIZE}, Enum.EasingStyle.Back)
	Tw(WinCorner, 0.6, {CornerRadius = UDim.new(0, 14)})
	task.delay(0.25, function() Tw(Content, 0.4, {GroupTransparency = 0}) end)
	task.delay(0.65, function() busy = false end)
end

local function CloseUI()
	if busy or not opened then return end
	busy, opened = true, false
	lastPos = Win.Position
	Tw(Content, 0.2, {GroupTransparency = 1})
	task.delay(0.15, function()
		local oc = OrbCenter()
		Tw(Win, 0.55, {Position = UDim2.fromOffset(oc.X, oc.Y), Size = UDim2.fromOffset(ORB, ORB)}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		Tw(WinCorner, 0.55, {CornerRadius = FULL})
	end)
	task.delay(0.72, function()
		Win.Visible = false
		Orb.Size = UDim2.fromOffset(0, 0)
		Orb.Visible = true
		Tw(Orb, 0.45, {Size = UDim2.fromOffset(ORB, ORB)}, Enum.EasingStyle.Back)
		busy = false
	end)
end

Drag(Orb, Orb, function() if opened then CloseUI() else Open() end end)
Drag(Header, Win)
Close.MouseButton1Click:Connect(CloseUI)

----------------------------------------------------------------
-- TABS
----------------------------------------------------------------
local tabs, v7Tabs = {}, {}
local function SelectTab(t)
	for _, o in ipairs(tabs) do
		local active = (o == t)
		Tw(o.btn, 0.25, {BackgroundTransparency = active and 0.78 or 1})
		Tw(o.bar, 0.25, {BackgroundTransparency = active and 0 or 1})
		Tw(o.lbl, 0.25, {TextColor3 = active and C.text or C.sub})
		Tw(o.dia, 0.25, {BackgroundColor3 = active and C.red or Color3.fromRGB(70, 70, 82), Rotation = active and 135 or 45})
		if active then
			o.page.Visible = true
			o.page.Position = UDim2.fromOffset(16, 0)
			Tw(o.page, 0.35, {Position = UDim2.fromOffset(0, 0)})
		else
			o.page.Visible = false
		end
	end
end

local function AddTab(name, hidden)
	local btn = New("TextButton", {
		Size = UDim2.new(1, -8, 0, 31), BackgroundColor3 = C.red, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = not hidden,
	}, Side)
	Corner(btn, UDim.new(0, 7))
	local bar = New("Frame", {Position = UDim2.new(0, 0, 0.2, 0), Size = UDim2.new(0, 3, 0.6, 0), BackgroundColor3 = C.red, BackgroundTransparency = 1, BorderSizePixel = 0}, btn)
	Corner(bar, FULL)
	local dia = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = Color3.fromRGB(70, 70, 82), BorderSizePixel = 0}, btn)
	local lbl = New("TextLabel", {
		Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1,
		Text = name:upper(), Font = F_UI, TextSize = 14, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)
	local page = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
		ScrollBarThickness = 3, ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, Pages)
	New("UIListLayout", {Padding = UDim.new(0, 6)}, page)
	New("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)}, page)
	local t = {btn = btn, bar = bar, lbl = lbl, dia = dia, page = page}
	table.insert(tabs, t)
	if hidden then table.insert(v7Tabs, t) end
	btn.MouseButton1Click:Connect(function() SelectTab(t) end)
	btn.MouseEnter:Connect(function() if not page.Visible then Tw(lbl, 0.2, {TextColor3 = C.text}) end end)
	btn.MouseLeave:Connect(function() if not page.Visible then Tw(lbl, 0.2, {TextColor3 = C.sub}) end end)
	return page
end

----------------------------------------------------------------
-- KOMPONEN UI
----------------------------------------------------------------
local function Section(page, text)
	local f = New("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, page)
	New("TextLabel", {
		Size = UDim2.new(1, 0, 1, -4), BackgroundTransparency = 1, Text = "// " .. text:upper(),
		Font = F_CODE, TextSize = 12, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Left,
	}, f)
	local l = New("Frame", {Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, f)
	New("UIGradient", {
		Color = ColorSequence.new(C.red, Color3.fromRGB(40, 0, 8)),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)}),
	}, l)
end

local function Info(page, text, h)
	return New("TextLabel", {
		Size = UDim2.new(1, 0, 0, h or 40), BackgroundTransparency = 1, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
		Text = text, Font = F_CODE, TextSize = 12, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
end

local function ItemFrame(page, h)
	local f = New("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.item}, page)
	Corner(f, UDim.new(0, 8))
	local st = New("UIStroke", {Color = C.line, Thickness = 1}, f)
	return f, st
end

local function Toggle(page, name, desc, cb)
	local f, st = ItemFrame(page, desc and 46 or 36)
	New("TextLabel", {
		Position = UDim2.fromOffset(12, desc and 5 or 0), Size = UDim2.new(1, -80, 0, desc and 20 or 36), BackgroundTransparency = 1,
		Text = name, Font = F_UI, TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	if desc then
		New("TextLabel", {
			Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -80, 0, 16), BackgroundTransparency = 1,
			Text = desc, Font = F_CODE, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
	end
	local sw = New("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(46, 22), BackgroundColor3 = C.red}, f)
	Corner(sw, FULL)
	local swStroke = New("UIStroke", {Color = C.red, Thickness = 1, Transparency = 0.6}, sw)
	local knob = New("Frame", {Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1)}, sw)
	Corner(knob, FULL)
	local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, f)

	local on, obj = false, {}
	function obj.Set(v, silent)
		on = v
		Tw(sw, 0.28, {BackgroundColor3 = v and C.green or C.red})
		Tw(swStroke, 0.28, {Color = v and C.green or C.red})
		Tw(knob, 0.28, {Position = v and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)}, Enum.EasingStyle.Back)
		Tw(st, 0.28, {Color = v and Color3.fromRGB(0, 140, 70) or C.line})
		if not silent then
			cb(v)
			Notify(name .. (v and "  ON" or "  OFF"), v and C.green or C.red)
		end
	end
	function obj.Get() return on end
	hit.MouseButton1Click:Connect(function() obj.Set(not on) end)
	hit.MouseEnter:Connect(function()
		Tw(f, 0.2, {BackgroundColor3 = Color3.fromRGB(30, 30, 40)})
		if not on then Tw(st, 0.2, {Color = Color3.fromRGB(120, 22, 44)}) end
	end)
	hit.MouseLeave:Connect(function()
		Tw(f, 0.2, {BackgroundColor3 = C.item})
		if not on then Tw(st, 0.2, {Color = C.line}) end
	end)
	return obj
end

local function Slider(page, name, min, max, def, cb, dec)
	dec = dec or 0
	local f = ItemFrame(page, 50)
	New("TextLabel", {
		Position = UDim2.fromOffset(12, 6), Size = UDim2.new(0.6, 0, 0, 16), BackgroundTransparency = 1,
		Text = name, Font = F_UI, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	local val = New("TextLabel", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(70, 16), BackgroundTransparency = 1,
		Text = tostring(def), Font = F_CODE, TextSize = 13, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Right,
	}, f)
	local track = New("Frame", {Position = UDim2.new(0, 12, 0, 34), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = Color3.fromRGB(40, 40, 50)}, f)
	Corner(track, FULL)
	local rel0 = (def - min) / (max - min)
	local fill = New("Frame", {Size = UDim2.new(rel0, 0, 1, 0), BackgroundColor3 = C.red}, track)
	Corner(fill, FULL)
	New("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(150, 10, 30), C.red)}, fill)
	local knob = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(rel0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1)}, track)
	Corner(knob, FULL)
	New("UIStroke", {Color = C.red, Thickness = 2}, knob)
	local hit = New("TextButton", {Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = ""}, f)

	local dragging = false
	local function update(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local m = 10 ^ dec
		local v = math.floor((min + (max - min) * rel) * m + 0.5) / m
		val.Text = tostring(v)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, 0, 0.5, 0)
		cb(v)
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			Tw(knob, 0.15, {Size = UDim2.fromOffset(18, 18)})
			update(i.Position.X)
		end
	end)
	table.insert(conns, UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			update(i.Position.X)
		end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Tw(knob, 0.15, {Size = UDim2.fromOffset(14, 14)})
		end
	end))
end

local function Button(page, name, cb)
	local b = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.deep, Text = name, Font = F_UI, TextSize = 15,
		TextColor3 = C.text, AutoButtonColor = false,
	}, page)
	Corner(b, UDim.new(0, 8))
	New("UIStroke", {Color = C.red, Thickness = 1}, b)
	b.MouseEnter:Connect(function() Tw(b, 0.2, {BackgroundColor3 = C.red}) end)
	b.MouseLeave:Connect(function() Tw(b, 0.2, {BackgroundColor3 = C.deep}) end)
	b.MouseButton1Click:Connect(function()
		Tw(b, 0.08, {Size = UDim2.new(1, -8, 0, 32)})
		task.delay(0.08, function() Tw(b, 0.2, {Size = UDim2.new(1, 0, 0, 36)}, Enum.EasingStyle.Back) end)
		cb()
	end)
end

-- Baris pilihan cepat (preset)
local function Segment(page, name, opts, cb)
	local f = ItemFrame(page, 58)
	New("TextLabel", {
		Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1,
		Text = name, Font = F_UI, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
	}, f)
	local box = New("Frame", {Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 24), BackgroundTransparency = 1}, f)
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4)}, box)
	for _, o in ipairs(opts) do
		local b = New("TextButton", {
			Size = UDim2.new(1 / #opts, -4, 1, 0), Text = o[1], Font = F_UI, TextSize = 13, AutoButtonColor = false,
			BackgroundColor3 = C.deep, TextColor3 = C.text,
		}, box)
		Corner(b, UDim.new(0, 6))
		New("UIStroke", {Color = C.red, Thickness = 1, Transparency = 0.4}, b)
		b.MouseEnter:Connect(function() Tw(b, 0.15, {BackgroundColor3 = C.red}) end)
		b.MouseLeave:Connect(function() Tw(b, 0.15, {BackgroundColor3 = C.deep}) end)
		b.MouseButton1Click:Connect(function()
			cb(o[2])
			Notify(name .. ": " .. o[1], C.green)
		end)
	end
end

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------
local function Hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function Root() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end

local T = {}   -- referensi toggle
local V = {}   -- sistem tambahan
local S = {
	-- player
	god = false, speedOn = false, speed = 50, jumpOn = false, jump = 100, infjump = false, autojump = false, antisit = false,
	spin = false, spinSpeed = 20, deathSpot = false, antiRag = false, antifling = false, freeze = false, od = false,
	-- movement
	fly = false, flySpeed = 60, vBoost = false, noclip = false, clicktp = false, slowfall = false, dashPower = 120,
	airwalk = false, climb = false, sprint = false, sprintMul = 2, antivoid = false, autowalk = false, tpDist = 50,
	-- esp & radar
	esp = false, espName = true, espDist = true, espHp = true, espTracer = false, espTeam = false, espOnly = false,
	espRainbow = false, espBox = false, espFill = 0.6, espMax = 1000, alert = false, alertRange = 60,
	radar = false, radarRange = 80, streamer = false,
	-- world & visual
	gravOn = false, gravity = 196.2, cycle = false, cycleSpeed = 0.3,
	trail = false, rbody = false, aura_fire = false, aura_spark = false, aura_glow = false,
	-- camera
	fovOn = false, fov = 70, orbit = false, orbitSpeed = 1, zoomKey = false, zoomFov = 25,
	-- tools
	timer = false, tele = false, joinAlert = false, autoRejoin = false, afk = true,
	-- v6.0 baru
	glide = false, fastfall = false, rain = false, selfchams = false, espHpNum = false, clockHud = false, srvHud = false, memHud = false,
	-- v7.0 (update)
	gwave = false, shake = false, shakeAmt = 1, dutch = false, dutchDeg = 8, lightning = false,
	autosave = false, autoJumpT = false, lowhp = false, stopwatch = false, odo = false,
	compass = false, units = false, alertSound = false, autoWatch = false, espAge = false,
}

----------------------------------------------------------------
-- FLY
----------------------------------------------------------------
local bv, bg
local flyUp, flyDown = false, false
local MobileFly = New("Frame", {Size = UDim2.fromOffset(60, 124), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -90), BackgroundTransparency = 1, Visible = false}, Gui)
local function FlyBtn(txt, y, setter)
	local b = New("TextButton", {Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(60, 56), BackgroundColor3 = C.bg, Text = txt, Font = F_TITLE, TextSize = 14, TextColor3 = C.red, AutoButtonColor = false}, MobileFly)
	Corner(b, UDim.new(0, 12))
	New("UIStroke", {Color = C.red, Thickness = 2}, b)
	b.MouseButton1Down:Connect(function() setter(true) end)
	b.MouseButton1Up:Connect(function() setter(false) end)
	b.MouseLeave:Connect(function() setter(false) end)
end
FlyBtn("UP", 0, function(v) flyUp = v end)
FlyBtn("DN", 68, function(v) flyDown = v end)

local function stopFly()
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local h = Hum()
	if h then h.PlatformStand = false end
	MobileFly.Visible = false
end
local function startFly()
	local r, h = Root(), Hum()
	if not r or not h then return end
	stopFly()
	bv = New("BodyVelocity", {MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero}, r)
	bg = New("BodyGyro", {MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = r.CFrame}, r)
	h.PlatformStand = true
	MobileFly.Visible = UIS.TouchEnabled
end

----------------------------------------------------------------
-- ESP + TAG SYSTEM
----------------------------------------------------------------
local TagColor = {enemy = Color3.fromRGB(255, 30, 62), friend = Color3.fromRGB(0, 255, 120), watch = Color3.fromRGB(255, 200, 0)}
local TagName  = {enemy = "ENEMY", friend = "FRIEND", watch = "WATCH"}
local Tags, rows = {}, {}

local function colorOf(p)
	local t = Tags[p.UserId]
	if t then return TagColor[t] end
	if S.espTeam and p.Team then return p.TeamColor.Color end
	if S.espRainbow then return Color3.fromHSV((os.clock() * 0.35) % 1, 0.9, 1) end
	return C.cyan
end

local esp = {}
local function destroyESP(p)
	local o = esp[p]
	if not o then return end
	for _, v in pairs(o) do pcall(function() v:Destroy() end) end
	esp[p] = nil
end
local function buildESP(p)
	destroyESP(p)
	if p == LP then return end
	local c = p.Character
	local head = c and c:FindFirstChild("Head")
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if not (c and head and hrp) then return end
	local o = {}
	o.hl = New("Highlight", {Name = "HydroESP", Adornee = c, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = S.espFill, OutlineTransparency = 0}, c)
	o.box = New("SelectionBox", {Name = "HydroBox", Adornee = c, LineThickness = 0.04, SurfaceTransparency = 1, Visible = false}, c)
	o.bb = New("BillboardGui", {Name = "HydroTag", Adornee = head, Size = UDim2.fromOffset(160, 50), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true}, c)
	o.name = New("TextLabel", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = F_UI, TextSize = 16, TextStrokeTransparency = 0.3, Text = ""}, o.bb)
	o.info = New("TextLabel", {Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = F_CODE, TextSize = 11, TextStrokeTransparency = 0.4, Text = ""}, o.bb)
	o.hpBg = New("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.fromOffset(70, 5), BackgroundColor3 = Color3.fromRGB(20, 20, 20), BorderSizePixel = 0}, o.bb)
	o.hpFill = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.green, BorderSizePixel = 0}, o.hpBg)
	o.tracer = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.red, BorderSizePixel = 0, Visible = false}, TracerLayer)
	esp[p] = o
end

local function updateESP()
	local camPos = Cam.CFrame.Position
	local vs = Cam.ViewportSize
	for p, o in pairs(esp) do
		local c = p.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp and o.hl.Parent) then
			o.tracer.Visible = false
		else
			local tag = Tags[p.UserId]
			local dist = (hrp.Position - camPos).Magnitude * 0.28
			local show = S.esp and (not S.espOnly or tag ~= nil) and dist <= S.espMax
			local col = colorOf(p)
			o.hl.Enabled = show
			o.hl.FillColor, o.hl.OutlineColor, o.hl.FillTransparency = col, col, S.espFill
			o.box.Visible = show and S.espBox
			o.box.Color3 = col
			o.bb.Enabled = show and (S.espName or S.espDist or S.espHp)
			if o.bb.Enabled then
				o.name.Visible, o.info.Visible, o.hpBg.Visible = S.espName, S.espDist, S.espHp
				o.name.TextColor3, o.info.TextColor3 = col, col
				o.name.Text = (tag and ("[" .. TagName[tag] .. "] ") or "") .. (S.streamer and "Player" or p.DisplayName)
				local txt = S.units and string.format("%d st", math.floor(dist / 0.28)) or string.format("%dm", math.floor(dist))
				if S.espHpNum then txt ..= string.format("  HP %d", math.floor(hum.Health)) end
				if S.espAge then txt ..= string.format("  %dhr", p.AccountAge) end
				o.info.Text = txt
				local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				o.hpFill.Size = UDim2.fromScale(ratio, 1)
				o.hpFill.BackgroundColor3 = C.red:Lerp(C.green, ratio)
			end
			if show and S.espTracer then
				local v, on = Cam:WorldToViewportPoint(hrp.Position)
				if on then
					local a, b = Vector2.new(vs.X / 2, vs.Y), Vector2.new(v.X, v.Y)
					local d = b - a
					o.tracer.Visible = true
					o.tracer.BackgroundColor3 = col
					o.tracer.Size = UDim2.fromOffset(d.Magnitude, 1.5)
					o.tracer.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
					o.tracer.Rotation = math.deg(math.atan2(d.Y, d.X))
				else
					o.tracer.Visible = false
				end
			else
				o.tracer.Visible = false
			end
		end
	end
end

local function refreshESP()
	for p in pairs(esp) do destroyESP(p) end
	if S.esp then
		for _, p in ipairs(Players:GetPlayers()) do buildESP(p) end
	end
end

local function hookPlayer(p)
	p.CharacterAdded:Connect(function()
		if S.esp then task.wait(0.7) buildESP(p) end
	end)
end

local function ApplyTag(p, t)
	Tags[p.UserId] = t
	if rows[p] then rows[p].refresh() end
end

-- Peringatan musuh dekat
local Alert = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -80), Size = UDim2.fromOffset(290, 36),
	BackgroundColor3 = Color3.fromRGB(32, 4, 10), ZIndex = 40,
}, Gui)
Corner(Alert, UDim.new(0, 8))
local AlertStroke = New("UIStroke", {Color = C.red, Thickness = 2}, Alert)
local AlertLbl = New("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = F_UI, TextSize = 16, TextColor3 = C.red, ZIndex = 41}, Alert)
local alertShown = false
local function setAlert(show, text)
	if show then
		AlertLbl.Text = text
		if not alertShown then
			alertShown = true
			if S.alertSound and V.alertSnd then V.alertSnd:Play() end
			Tw(Alert, 0.35, {Position = UDim2.new(0.5, 0, 0, 64)}, Enum.EasingStyle.Back)
		end
	elseif alertShown then
		alertShown = false
		Tw(Alert, 0.3, {Position = UDim2.new(0.5, 0, 0, -80)})
	end
end

-- cari player terdekat (opsional filter)
local function nearest(filter)
	local r = Root()
	if not r then return end
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and (not filter or filter(p)) then
			local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if pr then
				local d = (pr.Position - r.Position).Magnitude
				if not bd or d < bd then best, bd = p, d end
			end
		end
	end
	return best, bd
end

----------------------------------------------------------------
-- LIGHTING / CLICK TP / MISC
----------------------------------------------------------------
local L0 = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart}

local function tpTo(pos)
	local r = Root()
	if not r then return end
	local ray = Cam:ViewportPointToRay(pos.X, pos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {LP.Character}
	local res = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
	if res then r.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0)) end
end
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if S.clicktp and i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		tpTo(UIS:GetMouseLocation())
	end
end))
table.insert(conns, UIS.TouchTapInWorld:Connect(function(pos, processed)
	if S.clicktp and not processed then tpTo(pos) end
end))
table.insert(conns, UIS.JumpRequest:Connect(function()
	if S.infjump then local h = Hum() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end))
LP.Idled:Connect(function()
	if S.afk then VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end
end)
GuiService.ErrorMessageChanged:Connect(function()
	if S.autoRejoin then
		task.wait(2)
		pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
	end
end)

local function Copy(text, label)
	local f = setclipboard or toclipboard
	if f then
		pcall(f, text)
		Notify((label or "Disalin") .. ": " .. text, C.green)
	else
		Notify(text, C.cyan)
	end
end

-- HUD kiri atas
local function HudLabel(y, w)
	local l = New("TextLabel", {
		Position = UDim2.new(0, 10, 0, y), Size = UDim2.fromOffset(w, 22), BackgroundColor3 = C.bg, BackgroundTransparency = 0.2,
		Text = "", Font = F_CODE, TextSize = 13, TextColor3 = C.red, Visible = false,
	}, Gui)
	Corner(l, UDim.new(0, 6))
	New("UIStroke", {Color = C.red, Thickness = 1}, l)
	return l
end
local Hud   = HudLabel(10, 170)
local Timer = HudLabel(36, 170)
local Tele  = HudLabel(62, 340)
Timer.TextColor3, Tele.TextColor3 = C.gold, C.cyan
local Clock = HudLabel(88, 170)
local Srv   = HudLabel(114, 250)
local Mem   = HudLabel(140, 170)
local Stopw = HudLabel(166, 220)
local Odo   = HudLabel(192, 200)
Clock.TextColor3, Srv.TextColor3, Mem.TextColor3, Stopw.TextColor3, Odo.TextColor3 = C.cyan, C.cyan, C.gold, C.green, C.green
local Compass = New("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(190, 24),
	BackgroundColor3 = C.bg, BackgroundTransparency = 0.2, Text = "", Font = F_CODE, TextSize = 14, TextColor3 = C.cyan, Visible = false,
}, Gui)
Corner(Compass, UDim.new(0, 6))
New("UIStroke", {Color = C.cyan, Thickness = 1}, Compass)

local Cross = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Visible = false}, Gui)
New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.red, BorderSizePixel = 0}, Cross)
New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = C.red, BorderSizePixel = 0}, Cross)

local fpsAcc, fpsN, alertT, glitchT = 0, 0, 0, 0
local savedCF

----------------------------------------------------------------
-- SISTEM TAMBAHAN (V)
----------------------------------------------------------------
do
	-- RADAR
	V.radarGui = New("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 60), Size = UDim2.fromOffset(130, 130),
		BackgroundColor3 = C.bg, BackgroundTransparency = 0.25, Visible = false, ZIndex = 10,
	}, Gui)
	Corner(V.radarGui, FULL)
	New("UIStroke", {Color = C.cyan, Thickness = 1.5}, V.radarGui)
	local r2 = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 10}, V.radarGui)
	Corner(r2, FULL)
	New("UIStroke", {Color = C.cyan, Thickness = 1, Transparency = 0.6}, r2)
	New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.cyan, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 10}, V.radarGui)
	New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.cyan, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 10}, V.radarGui)
	local me = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 12}, V.radarGui)
	Corner(me, FULL)
	V.dots = {}

	-- ORBIT ORBS
	V.orbs = {}
	function V.setOrbs(on)
		for _, o in ipairs(V.orbs) do o:Destroy() end
		table.clear(V.orbs)
		if on then
			for i = 1, 6 do
				V.orbs[i] = New("Part", {
					Shape = Enum.PartType.Ball, Size = Vector3.new(0.6, 0.6, 0.6), Material = Enum.Material.Neon, Anchored = true,
					CanCollide = false, CanQuery = false, CanTouch = false, Name = "HydroOrb",
				}, workspace.CurrentCamera)
			end
		end
	end

	-- SNOWFALL
	function V.setSnow(on)
		if V.snow then V.snow:Destroy() V.snow = nil end
		if on then
			V.snow = New("Part", {Size = Vector3.new(120, 1, 120), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Name = "HydroSnow"}, workspace.CurrentCamera)
			New("ParticleEmitter", {
				Rate = 350, Lifetime = NumberRange.new(7, 9), Speed = NumberRange.new(10, 14), EmissionDirection = Enum.NormalId.Bottom,
				SpreadAngle = Vector2.new(20, 20), Size = NumberSequence.new(0.3), LightEmission = 0.6,
				Color = ColorSequence.new(Color3.new(1, 1, 1)), Transparency = NumberSequence.new(0.1),
			}, V.snow)
		end
	end

	-- NEON TRAIL
	V.trailObjs = {}
	function V.setTrail(on)
		for _, o in ipairs(V.trailObjs) do pcall(function() o:Destroy() end) end
		table.clear(V.trailObjs)
		local r = Root()
		if on and r then
			local a0 = New("Attachment", {Name = "HydroA0", Position = Vector3.new(0, 1, 0)}, r)
			local a1 = New("Attachment", {Name = "HydroA1", Position = Vector3.new(0, -1, 0)}, r)
			local tr = New("Trail", {
				Attachment0 = a0, Attachment1 = a1, Lifetime = 0.9, LightEmission = 1, Color = V.trailSeq or RAINBOW,
				Transparency = NumberSequence.new(0, 1), WidthScale = NumberSequence.new(1, 0),
			}, r)
			V.trailObjs = {a0, a1, tr}
		end
	end

	-- NEON BODY
	V.neonOrig = {}
	function V.setNeonBody(on)
		local c = LP.Character
		if not c then return end
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				if on then
					if not V.neonOrig[d] then V.neonOrig[d] = {d.Material, d.Color} end
					d.Material = Enum.Material.Neon
					d.Color = C.red
				elseif V.neonOrig[d] then
					d.Material, d.Color = V.neonOrig[d][1], V.neonOrig[d][2]
					V.neonOrig[d] = nil
				end
			end
		end
	end

	-- RAINBOW BODY
	V.rbOrig, V.rbParts, V.rbT = {}, {}, 0
	function V.setRBody(on)
		if on then
			V.rbParts = {}
			local c = LP.Character
			if not c then return end
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
					V.rbOrig[d] = V.rbOrig[d] or d.Color
					table.insert(V.rbParts, d)
				end
			end
		else
			for d, col in pairs(V.rbOrig) do if d.Parent then d.Color = col end end
			table.clear(V.rbOrig)
			V.rbParts = {}
		end
	end

	-- AURA (api, percikan, cahaya)
	V.auras = {}
	function V.setAura(kind, on)
		if V.auras[kind] then V.auras[kind]:Destroy() V.auras[kind] = nil end
		local r = Root()
		if not (on and r) then return end
		local o
		if kind == "fire" then o = New("Fire", {Color = C.red, SecondaryColor = C.gold, Heat = 9, Size = 6}, r)
		elseif kind == "spark" then o = New("Sparkles", {SparkleColor = C.cyan}, r)
		else o = New("PointLight", {Color = C.red, Brightness = 3, Range = 22}, r) end
		V.auras[kind] = o
	end

	-- EFEK LIGHTING
	V.fx = {}
	local function setFx(name, make, on)
		if V.fx[name] then for _, o in ipairs(V.fx[name]) do o:Destroy() end V.fx[name] = nil end
		if on then V.fx[name] = make() end
	end
	function V.setNight(on)
		setFx("night", function()
			return {New("ColorCorrectionEffect", {Name = "HydroNV", TintColor = Color3.fromRGB(120, 255, 140), Brightness = 0.2, Contrast = 0.3, Saturation = -0.4}, Lighting)}
		end, on)
	end
	function V.setCyber(on)
		setFx("cyber", function()
			return {
				New("ColorCorrectionEffect", {Name = "HydroCyber", TintColor = Color3.fromRGB(255, 205, 225), Saturation = 0.35, Contrast = 0.15}, Lighting),
				New("BloomEffect", {Name = "HydroBloom", Intensity = 0.8, Size = 28, Threshold = 0.9}, Lighting),
			}
		end, on)
	end
	function V.setAtmo(on)
		if on then
			local a = Lighting:FindFirstChildOfClass("Atmosphere")
			if a and a.Name ~= "HydroAtmo" then
				V.atmoOrig = {a, a.Density, a.Offset, a.Color, a.Decay, a.Glare, a.Haze}
			else
				a = New("Atmosphere", {Name = "HydroAtmo"}, Lighting)
				V.atmoOwn = a
			end
			a.Density, a.Offset, a.Glare, a.Haze = 0.38, 0.25, 0.6, 1.6
			a.Color, a.Decay = Color3.fromRGB(255, 70, 90), Color3.fromRGB(120, 10, 30)
		else
			if V.atmoOwn then V.atmoOwn:Destroy() V.atmoOwn = nil end
			if V.atmoOrig then
				local a = V.atmoOrig[1]
				a.Density, a.Offset, a.Color, a.Decay, a.Glare, a.Haze = table.unpack(V.atmoOrig, 2, 7)
				V.atmoOrig = nil
			end
		end
	end

	-- CINEMATIC BARS
	V.barTop = New("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 30}, Gui)
	V.barBot = New("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 30}, Gui)
	function V.setBars(on)
		local s = on and UDim2.new(1, 0, 0.11, 0) or UDim2.new(1, 0, 0, 0)
		Tw(V.barTop, 0.6, {Size = s})
		Tw(V.barBot, 0.6, {Size = s})
	end

	-- X-RAY
	V.xr, V.xrTok = {}, 0
	function V.setXray(on)
		V.xrTok += 1
		local tok = V.xrTok
		if on then
			task.spawn(function()
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					if tok ~= V.xrTok then return end
					if d:IsA("BasePart") and not d:IsDescendantOf(Cam) then
						local m = d:FindFirstAncestorWhichIsA("Model")
						if not (m and m:FindFirstChildOfClass("Humanoid")) then
							V.xr[d] = true
							d.LocalTransparencyModifier = 0.65
						end
					end
					n += 1
					if n % 400 == 0 then task.wait() end
				end
			end)
		else
			for d in pairs(V.xr) do pcall(function() d.LocalTransparencyModifier = 0 end) end
			table.clear(V.xr)
		end
	end

	-- DASH
	V.lastDash = 0
	function V.dash()
		local r = Root()
		if not r or os.clock() - V.lastDash < 0.5 then return end
		V.lastDash = os.clock()
		local look = Cam.CFrame.LookVector
		r.AssemblyLinearVelocity = Vector3.new(look.X, 0.15, look.Z).Unit * S.dashPower
	end

	-- ANTI RAGDOLL
	function V.applyRag(on)
		local h = Hum()
		if h then
			h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not on)
			h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not on)
		end
	end

	V.rp = RaycastParams.new()
	V.rp.FilterType = Enum.RaycastFilterType.Exclude
end

----------------------------------------------------------------
-- SISTEM TAMBAHAN V6 / V7
----------------------------------------------------------------
do
	function V.fxToggle(name, make, on)
		if V.fx[name] then for _, o in ipairs(V.fx[name]) do o:Destroy() end V.fx[name] = nil end
		if on and make then V.fx[name] = make() end
	end
	local function cc(props)
		props.Name = "HydroCC"
		return New("ColorCorrectionEffect", props, Lighting)
	end
	V.cc = cc

	-- Self chams
	function V.setSelfChams(on)
		if V.selfHl then V.selfHl:Destroy() V.selfHl = nil end
		local c = LP.Character
		if on and c then
			V.selfHl = New("Highlight", {Name = "HydroSelf", Adornee = c, FillTransparency = 0.7, OutlineTransparency = 0}, c)
		end
	end

	-- Rain
	function V.setRain(on)
		if V.rain then V.rain:Destroy() V.rain = nil end
		if on then
			V.rain = New("Part", {Size = Vector3.new(100, 1, 100), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Name = "HydroRain"}, workspace.CurrentCamera)
			New("ParticleEmitter", {
				Rate = 500, Lifetime = NumberRange.new(1, 1.3), Speed = NumberRange.new(70, 90), EmissionDirection = Enum.NormalId.Bottom,
				SpreadAngle = Vector2.new(3, 3), Size = NumberSequence.new(0.18), Orientation = Enum.ParticleOrientation.VelocityParallel,
				LightEmission = 0.2, Color = ColorSequence.new(Color3.fromRGB(170, 200, 255)), Transparency = NumberSequence.new(0.35),
			}, V.rain)
		end
	end

	-- Petir
	function V.bolt()
		local e = cc({Brightness = 0.7})
		Tw(e, 0.7, {Brightness = 0})
		task.delay(0.15, function()
			if e.Parent then e.Brightness = 0.9 Tw(e, 0.6, {Brightness = 0}) end
		end)
		task.delay(1, function() e:Destroy() end)
	end

	-- Kembang api
	function V.firework()
		local r = Root()
		if not r then return end
		local p = New("Part", {Size = Vector3.one, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Position = r.Position + Vector3.new(0, 28, 0)}, workspace.CurrentCamera)
		local e = New("ParticleEmitter", {
			Rate = 0, Lifetime = NumberRange.new(1.2, 1.8), Speed = NumberRange.new(25, 45), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new(0.7, 0), LightEmission = 1, Acceleration = Vector3.new(0, -18, 0), Color = RAINBOW,
		}, p)
		e:Emit(120)
		task.delay(3, function() p:Destroy() end)
	end

	-- Confetti layar
	function V.confetti()
		for _ = 1, 40 do
			local f = New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(math.random(), 0, -0.05, 0), Size = UDim2.fromOffset(8, 8),
				Rotation = math.random(0, 90), BackgroundColor3 = Color3.fromHSV(math.random(), 0.8, 1), BorderSizePixel = 0, ZIndex = 45,
			}, Gui)
			Tw(f, math.random(15, 25) / 10, {Position = UDim2.new(math.random(), 0, 1.05, 0), Rotation = f.Rotation + 300}, Enum.EasingStyle.Linear)
			task.delay(2.6, function() f:Destroy() end)
		end
	end

	-- Vignette
	V.vig = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 25}, Gui)
	local function edge(pos, size, rot)
		local f = New("Frame", {Position = pos, Size = size, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 25}, V.vig)
		New("UIGradient", {Rotation = rot, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})}, f)
	end
	edge(UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), 90)
	edge(UDim2.fromScale(0, 0.78), UDim2.fromScale(1, 0.22), 270)
	edge(UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), 0)
	edge(UDim2.fromScale(0.84, 0), UDim2.fromScale(0.16, 1), 180)

	-- Suara peringatan
	V.alertSnd = New("Sound", {SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6}, Gui)

	-- Warna trail
	function V.setTrailColor(key)
		local map = {rainbow = RAINBOW, red = ColorSequence.new(C.red), cyan = ColorSequence.new(C.cyan), green = ColorSequence.new(C.green)}
		V.trailSeq = map[key]
		if V.trailObjs[3] then V.trailObjs[3].Color = V.trailSeq end
	end

	-- Waypoint
	V.slots = {}

	-- Efek kamera (shake / dutch angle)
	RunService:BindToRenderStep("HydroCamFX", Enum.RenderPriority.Camera.Value + 1, function()
		local cam = workspace.CurrentCamera
		if S.shake then
			local a = S.shakeAmt * 0.02
			cam.CFrame *= CFrame.Angles((math.random() - 0.5) * a, (math.random() - 0.5) * a, (math.random() - 0.5) * a)
		end
		if S.dutch then cam.CFrame *= CFrame.Angles(0, 0, math.rad(S.dutchDeg)) end
	end)

	function V.cleanupExtra()
		V.setRain(false)
		V.setSelfChams(false)
		for name in pairs(V.fx) do V.fxToggle(name, nil, false) end
		pcall(function() RunService:UnbindFromRenderStep("HydroCamFX") end)
		if S.gwave then workspace.Gravity = 196.2 end
		V.vig.Visible = false
	end
end

----------------------------------------------------------------
-- LOOP UTAMA
----------------------------------------------------------------
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
	Cam = workspace.CurrentCamera
	local now = os.clock()

	-- animasi UI
	for _, g in ipairs(spinners) do g.Rotation = (g.Rotation + dt * 90) % 360 end
	for _, l in ipairs(logos) do l.Rotation = (l.Rotation + dt * 35) % 360 end
	Scan.Position = UDim2.new(0, 0, (now * 0.22) % 1, -20)
	if glitchT > 0 then
		glitchT -= dt
		if glitchT <= 0 then TitleGhost.TextTransparency = 1 TitleGhost.Position = UDim2.fromOffset(54, 6) end
	elseif math.random() < 0.004 then
		glitchT = 0.1
		TitleGhost.TextTransparency = 0.3
		TitleGhost.Position = UDim2.fromOffset(54 + math.random(-3, 3), 6 + math.random(-1, 1))
	end
	if alertShown then AlertStroke.Transparency = 0.5 * (0.5 + 0.5 * math.sin(now * 10)) end

	-- HUD
	if Hud.Visible then
		fpsAcc += dt fpsN += 1
		if fpsAcc >= 0.5 then
			Hud.Text = string.format("FPS %d   PING %dms", math.floor(fpsN / fpsAcc + 0.5), math.floor(LP:GetNetworkPing() * 1000))
			fpsAcc, fpsN = 0, 0
		end
	end
	if S.timer then
		local s = os.time() - T0
		Timer.Text = string.format("SESI %02d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
	end

	updateESP()

	local h, r = Hum(), Root()

	-- peringatan musuh dekat
	alertT += dt
	if alertT > 0.2 then
		alertT = 0
		local best, bd
		if S.alert and r then
			best, bd = nearest(function(p) return Tags[p.UserId] == "enemy" end)
			if best and bd > S.alertRange / 0.28 then best = nil end
		end
		if best then setAlert(true, string.format("ENEMY NEARBY  -  %s  -  %dm", S.streamer and "Player" or best.DisplayName, math.floor(bd * 0.28)))
		else setAlert(false) end
	end

	-- dunia
	if S.cycle then Lighting.ClockTime = (Lighting.ClockTime + dt * S.cycleSpeed) % 24 end
	if V.snow then V.snow.Position = Cam.CFrame.Position + Vector3.new(0, 40, 0) end
	if V.rain then V.rain.Position = Cam.CFrame.Position + Vector3.new(0, 40, 0) end
	if S.gwave then workspace.Gravity = 100 + 90 * math.sin(now * 1.5) end
	if V.fx.disco then V.fx.disco[1].TintColor = Color3.fromHSV((now * 0.5) % 1, 0.5, 1) end
	if V.selfHl then V.selfHl.FillColor = Color3.fromHSV((now * 0.25) % 1, 0.8, 1) end
	if S.lightning and now > (V.nextBolt or 0) then
		V.nextBolt = now + math.random(4, 10)
		V.bolt()
	end
	if S.clockHud then Clock.Text = os.date("JAM  %H:%M:%S") end
	if S.srvHud then Srv.Text = string.format("PLAYER %d/%d   PING %dms", #Players:GetPlayers(), Players.MaxPlayers, math.floor(LP:GetNetworkPing() * 1000)) end
	if S.memHud then Mem.Text = string.format("MEM %d MB", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb())) end
	if S.stopwatch and V.swStart then
		local e = now - V.swStart
		Stopw.Text = string.format("STOPWATCH %02d:%05.2f", e // 60, e % 60)
	end
	if S.compass then
		local l = Cam.CFrame.LookVector
		local d = math.deg(math.atan2(l.X, -l.Z)) % 360
		local names = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
		Compass.Text = string.format("%s   %03d", names[math.floor((d + 22.5) / 45) % 8 + 1], math.floor(d))
	end

	-- zoom tahan C
	if S.zoomKey then
		if UIS:IsKeyDown(Enum.KeyCode.C) then
			Cam.FieldOfView = S.zoomFov
			V.zoomed = true
		elseif V.zoomed then
			V.zoomed = false
			Cam.FieldOfView = S.fovOn and S.fov or 70
		end
	end

	if not h or not r then return end

	-- fly
	if S.fly and bv and bg then
		local cf = Cam.CFrame
		local dir = Vector3.zero
		local md = h.MoveDirection
		if md.Magnitude > 0 then
			local fl = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			local fr = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
			fl = fl.Magnitude > 0.01 and fl.Unit or Vector3.zero
			fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zero
			dir += cf.LookVector * md:Dot(fl) + cf.RightVector * md:Dot(fr)
		end
		if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) or flyUp then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or flyDown then dir -= Vector3.yAxis end
		if dir.Magnitude > 1 then dir = dir.Unit end
		local sp = S.flySpeed * ((S.vBoost and UIS:IsKeyDown(Enum.KeyCode.LeftShift)) and 2.5 or 1)
		bv.Velocity = dir * sp
		bg.CFrame = cf
	end

	-- player
	if S.speedOn then h.WalkSpeed = S.speed end
	if S.jumpOn then h.UseJumpPower = true h.JumpPower = S.jump end
	if S.god then h.MaxHealth = math.huge h.Health = h.MaxHealth end
	if S.spin and not S.fly then r.CFrame *= CFrame.Angles(0, math.rad(S.spinSpeed), 0) end
	if S.gravOn then workspace.Gravity = S.gravity end
	if S.fovOn and not V.zoomed then Cam.FieldOfView = S.fov end
	if S.antisit and h.Sit then h.Sit = false end
	if S.autojump and h.MoveDirection.Magnitude > 0 then h.Jump = true end
	if S.autowalk then h:Move(Vector3.new(0, 0, -1), true) end

	-- movement
	if S.sprint then
		local base = S.speedOn and S.speed or 16
		h.WalkSpeed = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and base * S.sprintMul or base
	end
	if S.slowfall then
		local v = r.AssemblyLinearVelocity
		if v.Y < -18 then r.AssemblyLinearVelocity = Vector3.new(v.X, -18, v.Z) end
	end
	if S.climb and h.MoveDirection.Magnitude > 0 then
		V.rp.FilterDescendantsInstances = {LP.Character, Cam}
		local hit = workspace:Raycast(r.Position, r.CFrame.LookVector * 3, V.rp)
		if hit then
			local v = r.AssemblyLinearVelocity
			r.AssemblyLinearVelocity = Vector3.new(v.X, 40, v.Z)
		end
	end
	if S.airwalk then
		if not V.air then
			V.airY = r.Position.Y - (h.HipHeight + r.Size.Y / 2) - 0.5
			V.air = New("Part", {
				Size = Vector3.new(8, 1, 8), Anchored = true, Transparency = 0.6, Material = Enum.Material.Neon,
				Color = C.red, Name = "HydroAir",
			}, workspace.CurrentCamera)
		end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then V.airY += 14 * dt end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then V.airY -= 14 * dt end
		V.air.CFrame = CFrame.new(r.Position.X, V.airY, r.Position.Z)
	elseif V.air then
		V.air:Destroy() V.air = nil
	end
	if S.antivoid then
		if h.FloorMaterial ~= Enum.Material.Air and not S.fly then V.lastSafe = r.CFrame end
		if V.lastSafe and r.Position.Y < workspace.FallenPartsDestroyHeight + 60 then
			r.CFrame = V.lastSafe + Vector3.new(0, 5, 0)
			r.AssemblyLinearVelocity = Vector3.zero
		end
	end
	if S.antifling and not S.fly and os.clock() - V.lastDash > 0.8 then
		local limit = math.max(350, h.WalkSpeed * 1.5)
		if r.AssemblyLinearVelocity.Magnitude > limit or r.AssemblyAngularVelocity.Magnitude > 80 then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end
	if S.od then
		h.WalkSpeed = 110
		h.UseJumpPower = true
		h.JumpPower = 110
		if not V.zoomed then Cam.FieldOfView = 85 end
	end

	if S.glide and not S.fly and h.FloorMaterial == Enum.Material.Air and UIS:IsKeyDown(Enum.KeyCode.Space) then
		local v = r.AssemblyLinearVelocity
		if v.Y < -6 then r.AssemblyLinearVelocity = Vector3.new(v.X, -6, v.Z) end
	end
	if S.fastfall and not S.fly and h.FloorMaterial == Enum.Material.Air and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(v.X, -110, v.Z)
	end
	if S.odo then
		local d = (r.Position - (V.lastPos or r.Position)).Magnitude
		if d < 50 then V.odoDist = (V.odoDist or 0) + d * 0.28 end
		V.lastPos = r.Position
		Odo.Text = string.format("JARAK %d m", math.floor(V.odoDist or 0))
	end
	if S.autosave then
		V.asT = (V.asT or 0) + dt
		if V.asT > 30 then
			V.asT = 0
			savedCF = r.CFrame
			Notify("Posisi otomatis disimpan", C.cyan)
		end
	end
	if S.autoJumpT then
		V.ajT = (V.ajT or 0) + dt
		if V.ajT > 20 then V.ajT = 0 h.Jump = true end
	end
	if S.lowhp and h.MaxHealth > 0 and h.Health / h.MaxHealth < 0.25 and now - (V.lowT or 0) > 3 then
		V.lowT = now
		Notify("DARAH RENDAH!", C.red)
	end

	-- visual
	if #V.orbs > 0 then
		for i, o in ipairs(V.orbs) do
			local a = now * 2.2 + i * math.pi / 3
			o.Position = r.Position + Vector3.new(math.cos(a) * 3.2, math.sin(now * 1.6 + i) * 1.4, math.sin(a) * 3.2)
			o.Color = Color3.fromHSV((now * 0.2 + i / 6) % 1, 0.9, 1)
		end
	end
	if S.rbody and #V.rbParts > 0 then
		V.rbT += dt
		if V.rbT > 0.05 then
			V.rbT = 0
			local col = Color3.fromHSV((now * 0.3) % 1, 0.8, 1)
			for _, d in ipairs(V.rbParts) do if d.Parent then d.Color = col end end
		end
	end
	if S.radar then
		local rad, rng = V.radarGui.AbsoluteSize.X / 2 - 8, S.radarRange / 0.28
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				local dot = V.dots[p]
				if pr then
					if not dot then
						dot = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0, ZIndex = 11}, V.radarGui)
						Corner(dot, FULL)
						V.dots[p] = dot
					end
					local lv = Cam.CFrame:VectorToObjectSpace(pr.Position - r.Position)
					local v = Vector2.new(lv.X, lv.Z)
					local edge = v.Magnitude >= rng
					if edge then v = v.Unit * rng end
					local pos = v / rng * rad
					dot.Position = UDim2.new(0.5, pos.X, 0.5, pos.Y)
					dot.BackgroundColor3 = colorOf(p)
					dot.BackgroundTransparency = edge and 0.55 or 0
					dot.Visible = true
				elseif dot then
					dot.Visible = false
				end
			end
		end
	end
	if S.tele then
		local p = r.Position
		Tele.Text = string.format("POS %d, %d, %d   SPD %d   ALT %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z), math.floor(r.AssemblyLinearVelocity.Magnitude), math.floor(p.Y))
	end
	if S.orbit then
		local a = now * 0.5 * S.orbitSpeed
		Cam.CameraType = Enum.CameraType.Scriptable
		Cam.CFrame = CFrame.lookAt(r.Position + Vector3.new(math.cos(a) * 12, 5, math.sin(a) * 12), r.Position + Vector3.new(0, 2, 0))
	end
end))

table.insert(conns, RunService.Stepped:Connect(function()
	if S.noclip and LP.Character then
		for _, p in ipairs(LP.Character:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
		end
	end
end))

-- setiap respawn: pasang ulang fitur yang aktif
local function onChar(c)
	local hum = c:WaitForChild("Humanoid", 5)
	local root = c:WaitForChild("HumanoidRootPart", 5)
	if not (hum and root) then return end
	hum.Died:Connect(function()
		if root and root.Parent then V.deathCF = root.CFrame end
	end)
	task.wait(0.4)
	if S.deathSpot and V.deathCF then
		root.CFrame = V.deathCF
		V.deathCF = nil
	end
	if S.fly then startFly() end
	V.lastSafe = nil
	if S.trail then V.setTrail(true) end
	for _, k in ipairs({"fire", "spark", "glow"}) do
		if S["aura_" .. k] then V.setAura(k, true) end
	end
	if S.rbody then V.setRBody(true) end
	if S.selfchams then V.setSelfChams(true) end
	if S.antiRag then V.applyRag(true) end
	if S.freeze then
		S.freeze = false
		if T.freeze then T.freeze.Set(false, true) end
	end
end
LP.CharacterAdded:Connect(onChar)
if LP.Character then task.spawn(onChar, LP.Character) end

----------------------------------------------------------------
-- BUAT TAB
----------------------------------------------------------------
local PgPlayer  = AddTab("Player")
local PgMove    = AddTab("Movement")
local PgEsp     = AddTab("ESP")
local PgPlayers = AddTab("Players")
local PgWorld   = AddTab("World")
local PgVisual  = AddTab("Visual")
local PgCam     = AddTab("Camera")
local PgTp      = AddTab("Teleport")
local PgTools   = AddTab("Tools")
local PgSet     = AddTab("Settings")
local PgUpdate = AddTab("Update")
do
	local chip = New("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(30, 14),
		BackgroundColor3 = C.cyan, Text = "NEW", Font = F_CODE, TextSize = 9, TextColor3 = C.bg,
	}, tabs[#tabs].btn)
	Corner(chip, FULL)
	TweenService:Create(chip, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.65}):Play()
	V.updChip = chip
end
local PgFun   = AddTab("Fun", true)
local PgMacro = AddTab("Macro", true)
local PgLab   = AddTab("Lab", true)
local PgVis2  = AddTab("Visual+", true)

----------------------------------------------------------------
-- PLAYER
----------------------------------------------------------------
Section(PgPlayer, "Karakter")
T.god = Toggle(PgPlayer, "God Mode", "Kunci darah penuh (tergantung game)", function(v)
	S.god = v
	if not v then local h = Hum() if h then h.MaxHealth = 100 h.Health = 100 end end
end)
T.speed = Toggle(PgPlayer, "Speed", "Atur kecepatan jalan", function(v)
	S.speedOn = v
	if not v then local h = Hum() if h then h.WalkSpeed = 16 end end
end)
Slider(PgPlayer, "Walk Speed", 16, 300, 50, function(v) S.speed = v end)
T.jump = Toggle(PgPlayer, "Super Jump", "Atur kekuatan lompat", function(v)
	S.jumpOn = v
	if not v then local h = Hum() if h then h.JumpPower = 50 end end
end)
Slider(PgPlayer, "Jump Power", 50, 400, 100, function(v) S.jump = v end)
T.infjump = Toggle(PgPlayer, "Infinite Jump", "Lompat terus di udara", function(v) S.infjump = v end)
T.autojump = Toggle(PgPlayer, "Bunny Hop", "Lompat otomatis saat bergerak", function(v) S.autojump = v end)
T.antisit = Toggle(PgPlayer, "Anti Sit", "Tidak bisa terduduk paksa", function(v) S.antisit = v end)
T.spin = Toggle(PgPlayer, "Spin", "Karakter berputar", function(v) S.spin = v end)
Slider(PgPlayer, "Spin Speed", 5, 60, 20, function(v) S.spinSpeed = v end)
Section(PgPlayer, "Proteksi")
T.antiRag = Toggle(PgPlayer, "Anti Ragdoll", "Tidak mudah jatuh / ragdoll", function(v) S.antiRag = v V.applyRag(v) end)
T.antifling = Toggle(PgPlayer, "Anti Fling", "Meredam lontaran kecepatan ekstrem", function(v) S.antifling = v end)
T.freeze = Toggle(PgPlayer, "Freeze Karakter", "Kunci posisi karaktermu", function(v)
	S.freeze = v
	local r = Root()
	if r then r.Anchored = v end
end)
T.deathSpot = Toggle(PgPlayer, "Respawn di Tempat Mati", "Kembali ke titik terakhir saat respawn", function(v) S.deathSpot = v end)
Section(PgPlayer, "Aksi")
Button(PgPlayer, "Duduk", function() local h = Hum() if h then h.Sit = true end end)
Button(PgPlayer, "Reset Karakter", function() local h = Hum() if h then h.Health = 0 end end)
T.od = Toggle(PgPlayer, "HYDROGEN OVERDRIVE", "Speed + Jump + FOV + Cyber Filter sekaligus", function(v)
	S.od = v
	V.setCyber(v)
	T.cyber.Set(v, true)
	if not v then
		local h = Hum()
		if h then h.WalkSpeed = 16 h.JumpPower = 50 end
		Cam.FieldOfView = 70
	end
end)

----------------------------------------------------------------
-- MOVEMENT
----------------------------------------------------------------
Section(PgMove, "Terbang & Tembus")
T.fly = Toggle(PgMove, "Fly  [F]", "WASD + Space/E naik, Q/Ctrl turun", function(v)
	S.fly = v
	if v then startFly() else stopFly() end
end)
Slider(PgMove, "Fly Speed", 10, 300, 60, function(v) S.flySpeed = v end)
T.vBoost = Toggle(PgMove, "Fly Boost", "Tahan Shift saat terbang = 2.5x", function(v) S.vBoost = v end)
T.noclip = Toggle(PgMove, "Noclip", "Tembus tembok & objek", function(v) S.noclip = v end)
T.ghost = Toggle(PgMove, "Ghost Mode", "Fly + Noclip sekaligus", function(v)
	S.fly, S.noclip = v, v
	T.fly.Set(v, true) T.noclip.Set(v, true)
	if v then startFly() else stopFly() end
end)
Section(PgMove, "Gerak Lanjutan")
Button(PgMove, "Dash  [X]", function() V.dash() end)
Slider(PgMove, "Kekuatan Dash", 50, 300, 120, function(v) S.dashPower = v end)
T.slowfall = Toggle(PgMove, "Slow Fall", "Jatuh pelan seperti parasut", function(v) S.slowfall = v end)
T.airwalk = Toggle(PgMove, "Air Walk", "Jalan di udara. Space naik, Ctrl turun", function(v) S.airwalk = v end)
T.climb = Toggle(PgMove, "Wall Climb", "Memanjat dinding saat berjalan ke dinding", function(v) S.climb = v end)
T.sprint = Toggle(PgMove, "Shift Sprint", "Tahan Shift untuk berlari lebih kencang", function(v)
	S.sprint = v
	if not v and not S.speedOn then local h = Hum() if h then h.WalkSpeed = 16 end end
end)
Slider(PgMove, "Pengali Sprint", 1.2, 4, 2, function(v) S.sprintMul = v end, 1)
T.autowalk = Toggle(PgMove, "Auto Walk", "Jalan maju otomatis", function(v)
	S.autowalk = v
	if not v then local h = Hum() if h then h:Move(Vector3.zero) end end
end)
T.antivoid = Toggle(PgMove, "Anti Void", "Kembali ke tanah jika jatuh ke void", function(v) S.antivoid = v end)
T.clicktp = Toggle(PgMove, "Click Teleport", "Ctrl + Klik (PC) / Tap layar (HP)", function(v) S.clicktp = v end)
T.glide = Toggle(PgMove, "Glide", "Tahan Space di udara untuk meluncur", function(v) S.glide = v end)
T.fastfall = Toggle(PgMove, "Fast Fall", "Tahan Ctrl di udara untuk jatuh cepat", function(v) S.fastfall = v end)
Button(PgMove, "Lompat Jauh", function()
	local r = Root()
	if r then
		local look = Cam.CFrame.LookVector
		r.AssemblyLinearVelocity = Vector3.new(look.X * 90, 70, look.Z * 90)
	end
end)
Section(PgMove, "Lompat Posisi")
Slider(PgMove, "Jarak TP (stud)", 10, 200, 50, function(v) S.tpDist = v end)
Button(PgMove, "TP Maju", function()
	local r = Root()
	if r then
		local look = Cam.CFrame.LookVector
		r.CFrame += Vector3.new(look.X, 0, look.Z).Unit * S.tpDist
	end
end)
Button(PgMove, "TP Naik", function()
	local r = Root()
	if r then r.CFrame += Vector3.new(0, S.tpDist, 0) end
end)

----------------------------------------------------------------
-- ESP
----------------------------------------------------------------
Section(PgEsp, "ESP Player")
T.esp = Toggle(PgEsp, "Aktifkan ESP", "Warna mengikuti tanda ENEMY / FRIEND / WATCH", function(v)
	S.esp = v
	refreshESP()
end)
do
	local Legend = New("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, PgEsp)
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center}, Legend)
	for _, e in ipairs({{"ENEMY", TagColor.enemy}, {"FRIEND", TagColor.friend}, {"WATCH", TagColor.watch}, {"NETRAL", C.cyan}}) do
		local chip = New("Frame", {Size = UDim2.fromOffset(60, 20), BackgroundColor3 = C.item}, Legend)
		Corner(chip, FULL)
		New("UIStroke", {Color = e[2], Thickness = 1}, chip)
		local dot = New("Frame", {Position = UDim2.new(0, 7, 0.5, -3), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = e[2]}, chip)
		Corner(dot, FULL)
		New("TextLabel", {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1, Text = e[1], Font = F_CODE, TextSize = 9, TextColor3 = e[2]}, chip)
	end
end
T.espName  = Toggle(PgEsp, "Nama + Tag", nil, function(v) S.espName = v end)
T.espDist  = Toggle(PgEsp, "Jarak", nil, function(v) S.espDist = v end)
T.espHp    = Toggle(PgEsp, "Health Bar", nil, function(v) S.espHp = v end)
T.espTrace = Toggle(PgEsp, "Tracer", "Garis dari bawah layar ke player", function(v) S.espTracer = v end)
T.espBox   = Toggle(PgEsp, "Box ESP", "Kotak 3D di sekeliling player", function(v) S.espBox = v end)
T.espRainbow = Toggle(PgEsp, "Rainbow ESP", "Player netral berwarna pelangi", function(v) S.espRainbow = v end)
T.espTeam  = Toggle(PgEsp, "Warna Tim", "Pakai warna tim jika belum ditandai", function(v) S.espTeam = v end)
T.espOnly  = Toggle(PgEsp, "Hanya Player Bertanda", "Sembunyikan ESP player netral", function(v) S.espOnly = v end)
T.espHpNum = Toggle(PgEsp, "Angka HP", "Tampilkan angka darah di ESP", function(v) S.espHpNum = v end)
Slider(PgEsp, "Transparansi Isi", 0, 1, 0.6, function(v) S.espFill = v end, 2)
Slider(PgEsp, "Jarak Maksimum ESP (m)", 50, 2000, 1000, function(v) S.espMax = v end)
T.espName.Set(true, true) T.espDist.Set(true, true) T.espHp.Set(true, true)
Section(PgEsp, "Radar")
T.radar = Toggle(PgEsp, "Radar", "Minimap radar, warna sesuai tanda player", function(v) S.radar = v V.radarGui.Visible = v end)
Slider(PgEsp, "Jarak Radar (m)", 20, 500, 80, function(v) S.radarRange = v end)
Slider(PgEsp, "Ukuran Radar", 90, 220, 130, function(v) V.radarGui.Size = UDim2.fromOffset(v, v) end)
Section(PgEsp, "Peringatan Musuh")
T.alert = Toggle(PgEsp, "Enemy Alert", "Banner merah jika ENEMY mendekat", function(v)
	S.alert = v
	if not v then setAlert(false) end
end)
Slider(PgEsp, "Jarak Peringatan (m)", 10, 300, 60, function(v) S.alertRange = v end)

----------------------------------------------------------------
-- PLAYERS (tagging)
----------------------------------------------------------------
Section(PgPlayers, "Tandai Player")
Info(PgPlayers, "Tekan ENEMY (merah), FRIEND (hijau) atau WATCH (kuning) pada tiap player. Tekan lagi untuk menghapus tanda.", 40)
Button(PgPlayers, "Auto Tag Berdasarkan Tim", function()
	if not LP.Team then Notify("Game ini tidak memakai tim", C.red) return end
	for p in pairs(rows) do
		if p.Team then ApplyTag(p, (p.Team == LP.Team) and "friend" or "enemy") end
	end
	Notify("Tim sendiri = FRIEND, tim lain = ENEMY", C.green)
end)
Button(PgPlayers, "Tandai Terdekat = ENEMY", function()
	local p = nearest()
	if p then ApplyTag(p, "enemy") Notify(p.DisplayName .. "  ->  ENEMY", TagColor.enemy)
	else Notify("Tidak ada player terdekat", C.red) end
end)
Button(PgPlayers, "Tandai Semua = ENEMY", function()
	for p in pairs(rows) do ApplyTag(p, "enemy") end
	Notify("Semua player ditandai ENEMY", TagColor.enemy)
end)
Button(PgPlayers, "Tandai Semua = FRIEND", function()
	for p in pairs(rows) do ApplyTag(p, "friend") end
	Notify("Semua player ditandai FRIEND", TagColor.friend)
end)
Button(PgPlayers, "Hapus Semua Tanda", function()
	for p in pairs(rows) do ApplyTag(p, nil) end
	Notify("Semua tanda dihapus", C.cyan)
end)
Button(PgPlayers, "Spectate Enemy Terdekat", function()
	local p = nearest(function(x) return Tags[x.UserId] == "enemy" end)
	local ph = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if ph then Cam.CameraSubject = ph Notify("Spectate " .. p.DisplayName, TagColor.enemy)
	else Notify("Belum ada ENEMY tertandai", C.red) end
end)
Button(PgPlayers, "TP ke Friend Terdekat", function()
	local p = nearest(function(x) return Tags[x.UserId] == "friend" end)
	local r, pr = Root(), p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if r and pr then r.CFrame = pr.CFrame * CFrame.new(0, 0, 3) Notify("TP ke " .. p.DisplayName, TagColor.friend)
	else Notify("Belum ada FRIEND tertandai", C.red) end
end)

local ListHolder = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, PgPlayers)
New("UIListLayout", {Padding = UDim.new(0, 6)}, ListHolder)
local EmptyLbl = Info(ListHolder, "Tidak ada player lain di server.", 20)
local function updateEmpty() EmptyLbl.Visible = next(rows) == nil end

local function addRow(p)
	if p == LP or rows[p] then return end
	local f, st = ItemFrame(ListHolder, 70)
	local bar = New("Frame", {Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 3, 1, -16), BackgroundColor3 = C.cyan, BorderSizePixel = 0}, f)
	Corner(bar, FULL)
	local av = New("ImageLabel", {
		Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.fromRGB(10, 10, 14),
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=60&h=60",
	}, f)
	Corner(av, FULL)
	New("TextLabel", {
		Position = UDim2.fromOffset(52, 6), Size = UDim2.new(1, -160, 0, 18), BackgroundTransparency = 1, Text = p.DisplayName,
		Font = F_UI, TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	New("TextLabel", {
		Position = UDim2.fromOffset(52, 24), Size = UDim2.new(1, -160, 0, 14), BackgroundTransparency = 1, Text = "@" .. p.Name,
		Font = F_CODE, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	local function mini(txt, x, cb)
		local b = New("TextButton", {
			Position = UDim2.new(1, x, 0, 10), Size = UDim2.fromOffset(44, 20), BackgroundColor3 = C.deep, Text = txt,
			Font = F_CODE, TextSize = 10, TextColor3 = C.text, AutoButtonColor = false,
		}, f)
		Corner(b, UDim.new(0, 6))
		New("UIStroke", {Color = C.red, Thickness = 1, Transparency = 0.4}, b)
		b.MouseEnter:Connect(function() Tw(b, 0.15, {BackgroundColor3 = C.red}) end)
		b.MouseLeave:Connect(function() Tw(b, 0.15, {BackgroundColor3 = C.deep}) end)
		b.MouseButton1Click:Connect(cb)
	end
	mini("TP", -100, function()
		local r = Root()
		local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r and pr then r.CFrame = pr.CFrame * CFrame.new(0, 0, 3) Notify("TP ke " .. p.DisplayName, C.green)
		else Notify("Player tidak tersedia", C.red) end
	end)
	mini("VIEW", -52, function()
		local ph = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if not ph then Notify("Player tidak tersedia", C.red) return end
		if Cam.CameraSubject == ph then
			Cam.CameraSubject = Hum()
			Notify("Spectate selesai", C.cyan)
		else
			Cam.CameraSubject = ph
			Notify("Spectate " .. p.DisplayName, C.green)
		end
	end)
	local box = New("Frame", {Position = UDim2.fromOffset(10, 42), Size = UDim2.new(1, -20, 0, 22), BackgroundTransparency = 1}, f)
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5)}, box)
	local btns = {}
	for _, t in ipairs({"enemy", "friend", "watch"}) do
		local b = New("TextButton", {
			Size = UDim2.new(1 / 3, -4, 1, 0), Text = TagName[t], Font = F_UI, TextSize = 13, AutoButtonColor = false,
			BackgroundColor3 = C.bg, TextColor3 = TagColor[t],
		}, box)
		Corner(b, UDim.new(0, 6))
		local bs = New("UIStroke", {Color = TagColor[t], Thickness = 1, Transparency = 0.5}, b)
		b.MouseButton1Click:Connect(function()
			local new = (Tags[p.UserId] ~= t) and t or nil
			ApplyTag(p, new)
			Notify(p.DisplayName .. (new and ("  ->  " .. TagName[new]) or "  ->  netral"), new and TagColor[new] or C.cyan)
		end)
		btns[t] = {b = b, s = bs}
	end
	local function refresh()
		local cur = Tags[p.UserId]
		for t, x in pairs(btns) do
			local on = (cur == t)
			Tw(x.b, 0.2, {BackgroundColor3 = on and TagColor[t] or C.bg, TextColor3 = on and C.bg or TagColor[t]})
			Tw(x.s, 0.2, {Transparency = on and 0 or 0.5})
		end
		Tw(bar, 0.2, {BackgroundColor3 = cur and TagColor[cur] or C.cyan})
		Tw(st, 0.2, {Color = cur and TagColor[cur] or C.line})
	end
	rows[p] = {frame = f, refresh = refresh}
	refresh()
	updateEmpty()
end

local function removeRow(p)
	if rows[p] then rows[p].frame:Destroy() rows[p] = nil end
	if V.dots[p] then V.dots[p]:Destroy() V.dots[p] = nil end
	destroyESP(p)
	updateEmpty()
end

for _, p in ipairs(Players:GetPlayers()) do addRow(p) hookPlayer(p) end
Players.PlayerAdded:Connect(function(p)
	addRow(p) hookPlayer(p)
	if S.autoWatch then ApplyTag(p, "watch") end
	if S.joinAlert then Notify((S.streamer and "Player" or p.DisplayName) .. " bergabung", C.green) end
end)
Players.PlayerRemoving:Connect(function(p)
	if S.joinAlert then Notify((S.streamer and "Player" or p.DisplayName) .. " keluar", C.red) end
	removeRow(p)
end)

----------------------------------------------------------------
-- WORLD
----------------------------------------------------------------
Section(PgWorld, "Gravitasi")
T.grav = Toggle(PgWorld, "Custom Gravity", "Ubah gravitasi dunia", function(v)
	S.gravOn = v
	if not v then workspace.Gravity = 196.2 end
end)
Slider(PgWorld, "Gravity", 0, 400, 196, function(v) S.gravity = v end)
Segment(PgWorld, "Preset Gravitasi", {{"Bulan", 30}, {"Mars", 75}, {"Normal", 196.2}, {"Tinggi", 300}}, function(v)
	S.gravOn = false
	T.grav.Set(false, true)
	workspace.Gravity = v
end)
Section(PgWorld, "Waktu & Cahaya")
Slider(PgWorld, "Jam Dunia", 0, 24, 14, function(v) Lighting.ClockTime = v end, 1)
Segment(PgWorld, "Preset Waktu", {{"Pagi", 7}, {"Siang", 13}, {"Sore", 17.5}, {"Malam", 0}}, function(v) Lighting.ClockTime = v end)
T.cycle = Toggle(PgWorld, "Day Night Cycle", "Siang malam berjalan otomatis", function(v) S.cycle = v end)
Slider(PgWorld, "Kecepatan Siklus", 0.05, 2, 0.3, function(v) S.cycleSpeed = v end, 2)
Slider(PgWorld, "Brightness", 0, 6, 2, function(v) Lighting.Brightness = v end, 1)
T.fb = Toggle(PgWorld, "Fullbright", "Terang di mana-mana", function(v)
	if v then
		Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(190, 190, 190)
	else
		Lighting.Brightness = L0.Brightness Lighting.ClockTime = L0.ClockTime
		Lighting.GlobalShadows = L0.GlobalShadows Lighting.Ambient = L0.Ambient
	end
end)
T.fog = Toggle(PgWorld, "No Fog", "Hilangkan kabut", function(v)
	if v then Lighting.FogEnd = 1e6 Lighting.FogStart = 1e6
	else Lighting.FogEnd = L0.FogEnd Lighting.FogStart = L0.FogStart end
end)
T.shadow = Toggle(PgWorld, "No Shadows", "Matikan bayangan (FPS naik)", function(v) Lighting.GlobalShadows = not v end)
Section(PgWorld, "Suasana")
T.atmo = Toggle(PgWorld, "Red Atmosphere", "Kabut atmosfer merah", function(v) V.setAtmo(v) end)
T.snow = Toggle(PgWorld, "Snowfall", "Salju turun di sekitarmu", function(v) V.setSnow(v) end)
T.xray = Toggle(PgWorld, "X-Ray Vision", "Dinding menjadi transparan", function(v) V.setXray(v) end)
T.rain = Toggle(PgWorld, "Rain", "Hujan turun di sekitarmu", function(v) V.setRain(v) end)
local palette = {{"Merah", Color3.fromRGB(255, 40, 70)}, {"Biru", Color3.fromRGB(40, 120, 255)}, {"Hijau", Color3.fromRGB(40, 255, 140)}, {"Ungu", Color3.fromRGB(160, 70, 255)}}
Segment(PgWorld, "Warna Kabut", palette, function(col)
	Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = col, 0, 400
end)
Segment(PgWorld, "Warna Langit", palette, function(col)
	Lighting.OutdoorAmbient, Lighting.ColorShift_Top = col, col
end)

----------------------------------------------------------------
-- VISUAL
----------------------------------------------------------------
Section(PgVisual, "Efek Layar")
T.night = Toggle(PgVisual, "Night Vision", "Penglihatan malam hijau", function(v) V.setNight(v) end)
T.cyber = Toggle(PgVisual, "Cyber Filter", "Warna sinematik + bloom", function(v) V.setCyber(v) end)
T.bars = Toggle(PgVisual, "Cinematic Bars", "Bar hitam ala film", function(v) V.setBars(v) end)
T.cross = Toggle(PgVisual, "Crosshair", "Titik bidik di tengah layar", function(v) Cross.Visible = v end)
Section(PgVisual, "Efek Karakter")
T.trail = Toggle(PgVisual, "Neon Trail", "Jejak pelangi di belakangmu", function(v) S.trail = v V.setTrail(v) end)
T.neonBody = Toggle(PgVisual, "Neon Body", "Tubuh bersinar neon merah", function(v) V.setNeonBody(v) end)
T.rbody = Toggle(PgVisual, "Rainbow Body", "Warna tubuh berganti pelangi", function(v) S.rbody = v V.setRBody(v) end)
T.fire = Toggle(PgVisual, "Fire Aura", "Api menyala di karakter", function(v) S.aura_fire = v V.setAura("fire", v) end)
T.spark = Toggle(PgVisual, "Sparkle Aura", "Percikan cahaya cyan", function(v) S.aura_spark = v V.setAura("spark", v) end)
T.glow = Toggle(PgVisual, "Glow Light", "Karakter memancarkan cahaya merah", function(v) S.aura_glow = v V.setAura("glow", v) end)
T.orbs = Toggle(PgVisual, "Orbit Orbs", "6 elektron neon mengorbit karaktermu", function(v) V.setOrbs(v) end)
T.selfchams = Toggle(PgVisual, "Self Chams", "Karaktermu berpendar pelangi", function(v) S.selfchams = v V.setSelfChams(v) end)

----------------------------------------------------------------
-- CAMERA
----------------------------------------------------------------
Section(PgCam, "Kamera")
T.fov = Toggle(PgCam, "Custom FOV", "Ubah sudut pandang", function(v)
	S.fovOn = v
	if not v then Cam.FieldOfView = 70 end
end)
Slider(PgCam, "FOV", 30, 120, 70, function(v) S.fov = v end)
T.zoomKey = Toggle(PgCam, "Zoom  [tahan C]", "Zoom jarak jauh saat menahan C", function(v)
	S.zoomKey = v
	if not v and V.zoomed then V.zoomed = false Cam.FieldOfView = S.fovOn and S.fov or 70 end
end)
Slider(PgCam, "FOV Zoom", 10, 60, 25, function(v) S.zoomFov = v end)
Button(PgCam, "Unlock Zoom Kamera", function()
	LP.CameraMaxZoomDistance = 100000
	LP.CameraMinZoomDistance = 0
	Notify("Zoom kamera dibuka", C.green)
end)
Slider(PgCam, "Jarak Zoom Maksimum", 20, 1000, 128, function(v) LP.CameraMaxZoomDistance = v end)
T.fpl = Toggle(PgCam, "First Person Lock", "Kunci kamera orang pertama", function(v)
	LP.CameraMode = v and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
end)
T.orbit = Toggle(PgCam, "Orbit Camera", "Kamera sinematik mengelilingi karakter", function(v)
	S.orbit = v
	if not v then Cam.CameraType = Enum.CameraType.Custom end
end)
Slider(PgCam, "Kecepatan Orbit", 0.2, 4, 1, function(v) S.orbitSpeed = v end, 1)
Button(PgCam, "Berhenti Spectate", function()
	local h = Hum()
	if h then Cam.CameraSubject = h end
	Notify("Kamera kembali normal", C.green)
end)

----------------------------------------------------------------
-- TELEPORT
----------------------------------------------------------------
Section(PgTp, "Teleport")
Button(PgTp, "Simpan Posisi", function()
	local r = Root()
	if r then savedCF = r.CFrame Notify("Posisi disimpan", C.green) end
end)
Button(PgTp, "Teleport ke Posisi Tersimpan", function()
	local r = Root()
	if r and savedCF then r.CFrame = savedCF Notify("Kembali ke posisi tersimpan", C.green)
	else Notify("Belum ada posisi tersimpan", C.red) end
end)
Button(PgTp, "Teleport ke Spawn", function()
	local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local r = Root()
	if sp and r then r.CFrame = sp.CFrame + Vector3.new(0, 4, 0) Notify("TP ke Spawn", C.green)
	else Notify("Spawn tidak ditemukan", C.red) end
end)
Button(PgTp, "Tampilkan Koordinat", function()
	local r = Root()
	if r then
		local p = r.Position
		Notify(string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z)), C.green)
	end
end)

----------------------------------------------------------------
-- TOOLS
----------------------------------------------------------------
Section(PgTools, "HUD")
T.hud = Toggle(PgTools, "FPS / Ping HUD", "Tampilkan FPS dan ping", function(v) Hud.Visible = v end)
T.tele = Toggle(PgTools, "Telemetry HUD", "Posisi, kecepatan, ketinggian live", function(v) S.tele = v Tele.Visible = v end)
T.timer = Toggle(PgTools, "Session Timer", "Timer lama bermain", function(v) S.timer = v Timer.Visible = v end)
Section(PgTools, "Server")
T.joinAlert = Toggle(PgTools, "Join Alerts", "Notifikasi saat player masuk / keluar", function(v) S.joinAlert = v end)
T.autoRejoin = Toggle(PgTools, "Auto Rejoin", "Masuk ulang otomatis jika terputus", function(v) S.autoRejoin = v end)
Button(PgTools, "Info Server", function()
	Notify(string.format("%d player  |  ping %dms", #Players:GetPlayers(), math.floor(LP:GetNetworkPing() * 1000)), C.cyan)
end)
Section(PgTools, "Utilitas")
T.streamer = Toggle(PgTools, "Streamer Mode", "Sembunyikan nama player di ESP & notifikasi", function(v)
	S.streamer = v
	UserChip.Text = v and "@hidden" or ("@" .. LP.Name)
end)
Button(PgTools, "FPS Boost", function()
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Beam")) and not d:IsDescendantOf(Cam) then
			d.Enabled = false
			n += 1
		end
	end
	pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	Notify(n .. " efek dimatikan", C.green)
end)
Button(PgTools, "Screenshot Mode (5 dtk)", function()
	Gui.Enabled = false
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	task.delay(5, function()
		Gui.Enabled = true
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
		Notify("Screenshot Mode selesai", C.green)
	end)
end)
Button(PgTools, "Salin Posisi", function()
	local r = Root()
	if r then
		local p = r.Position
		Copy(string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z)), "Posisi disalin")
	end
end)
Button(PgTools, "Salin Place ID", function() Copy(tostring(game.PlaceId), "Place ID disalin") end)
Button(PgTools, "Salin User ID", function() Copy(tostring(LP.UserId), "User ID disalin") end)
Button(PgTools, "Salin Job ID Server", function() Copy(game.JobId ~= "" and game.JobId or "-", "Job ID disalin") end)
Button(PgTools, "Rejoin Server yang Sama", function()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
end)
Section(PgTools, "HUD Tambahan")
T.clockHud = Toggle(PgTools, "Jam Real-Time", "Jam asli di layar", function(v) S.clockHud = v Clock.Visible = v end)
T.srvHud = Toggle(PgTools, "Server HUD", "Jumlah player & ping", function(v) S.srvHud = v Srv.Visible = v end)
T.memHud = Toggle(PgTools, "Memory HUD", "Pemakaian memori game", function(v) S.memHud = v Mem.Visible = v end)

----------------------------------------------------------------
-- SETTINGS
----------------------------------------------------------------
Section(PgSet, "Pengaturan")
T.afk = Toggle(PgSet, "Anti AFK", "Tidak ke-kick karena diam", function(v) S.afk = v end)
T.afk.Set(true, true)
T.notif = Toggle(PgSet, "Notifikasi", "Tampilkan pop-up status", function(v) toastOn = v end)
T.notif.Set(true, true)
T.rainbowUI = Toggle(PgSet, "Rainbow UI", "Border UI berwarna pelangi", function(v)
	for _, g in ipairs(neonGrads) do g.Color = v and RAINBOW or NEON_RED end
end)
Slider(PgSet, "Transparansi UI", 0, 0.6, 0, function(v) Win.BackgroundTransparency = v end, 2)
Button(PgSet, "Rejoin Server", function() TeleportService:Teleport(game.PlaceId, LP) end)
Button(PgSet, "Matikan Semua Fitur", function()
	local keep = {[T.afk] = true, [T.notif] = true, [T.espName] = true, [T.espDist] = true, [T.espHp] = true}
	local prev = toastOn
	toastOn = false
	for _, t in pairs(T) do
		if not keep[t] and t.Get() then t.Set(false) end
	end
	toastOn = prev
	Notify("Semua fitur dimatikan", C.red)
end)
Button(PgSet, "Reset Posisi UI", function()
	lastPos = UDim2.fromScale(0.5, 0.5)
	if opened then Tw(Win, 0.4, {Position = lastPos}) end
	Notify("Posisi UI direset", C.green)
end)
Section(PgSet, "Keybind")
Info(PgSet, "RightShift  : Buka / Tutup UI\nF  : Fly ON/OFF\nX  : Dash\nC (tahan)  : Zoom\nSpace / E  : Naik     Q / Ctrl  : Turun", 80)
Button(PgSet, "Hancurkan UI", function()
	for _, t in pairs(T) do if t.Get() then t.Set(false) end end
	V.setOrbs(false) V.setSnow(false) V.setTrail(false) V.setBars(false) V.setXray(false) V.setAtmo(false)
	V.setNight(false) V.setCyber(false) V.setNeonBody(false) V.setRBody(false) V.cleanupExtra()
	for _, k in ipairs({"fire", "spark", "glow"}) do V.setAura(k, false) end
	if V.air then V.air:Destroy() end
	for _, c in ipairs(conns) do c:Disconnect() end
	stopFly()
	for p in pairs(esp) do destroyESP(p) end
	Gui:Destroy()
end)

----------------------------------------------------------------
-- FITUR V7.0  (tersembunyi sampai update selesai)
----------------------------------------------------------------
-- FUN
Section(PgFun, "Efek Seru")
T.disco = Toggle(PgFun, "Disco Mode", "Warna layar berganti pelangi", function(v)
	V.fxToggle("disco", function() return {V.cc({Saturation = 0.3})} end, v)
end)
T.gwave = Toggle(PgFun, "Gravity Wave", "Gravitasi naik turun seperti gelombang", function(v)
	S.gwave = v
	if not v then workspace.Gravity = 196.2 end
end)
T.lightning = Toggle(PgFun, "Petir", "Kilat acak menyambar layar", function(v) S.lightning = v end)
Button(PgFun, "Kembang Api", function() V.firework() end)
Button(PgFun, "Confetti", function() V.confetti() end)
Segment(PgFun, "Warna Neon Trail", {{"Pelangi", "rainbow"}, {"Merah", "red"}, {"Cyan", "cyan"}, {"Hijau", "green"}}, function(k) V.setTrailColor(k) end)
Section(PgFun, "Kamera Sinematik")
T.shake = Toggle(PgFun, "Camera Shake", "Kamera bergetar halus", function(v) S.shake = v end)
Slider(PgFun, "Kekuatan Getar", 0.2, 5, 1, function(v) S.shakeAmt = v end, 1)
T.dutch = Toggle(PgFun, "Dutch Angle", "Kamera miring ala sinema", function(v) S.dutch = v end)
Slider(PgFun, "Derajat Miring", -30, 30, 8, function(v) S.dutchDeg = v end)

-- MACRO
Section(PgMacro, "Otomatisasi")
T.autosave = Toggle(PgMacro, "Auto Save Posisi", "Simpan posisi otomatis tiap 30 detik", function(v) S.autosave = v end)
T.autoJumpT = Toggle(PgMacro, "Auto Jump Berkala", "Lompat otomatis tiap 20 detik", function(v) S.autoJumpT = v end)
T.lowhp = Toggle(PgMacro, "Low HP Warning", "Peringatan saat darah di bawah 25%", function(v) S.lowhp = v end)
Section(PgMacro, "Waypoint")
Segment(PgMacro, "Simpan Waypoint", {{"Slot 1", 1}, {"Slot 2", 2}, {"Slot 3", 3}}, function(i)
	local r = Root()
	if r then V.slots[i] = r.CFrame end
end)
Segment(PgMacro, "Pergi ke Waypoint", {{"Slot 1", 1}, {"Slot 2", 2}, {"Slot 3", 3}}, function(i)
	local r = Root()
	if r and V.slots[i] then r.CFrame = V.slots[i] else Notify("Slot " .. i .. " kosong", C.red) end
end)
Section(PgMacro, "Pengukur")
T.stopwatch = Toggle(PgMacro, "Stopwatch", "Hitung waktu dari saat dinyalakan", function(v)
	S.stopwatch = v
	Stopw.Visible = v
	if v then V.swStart = os.clock() end
end)
T.odo = Toggle(PgMacro, "Odometer", "Hitung jarak tempuh dalam meter", function(v)
	S.odo = v
	Odo.Visible = v
	if v then V.odoDist, V.lastPos = 0, nil end
end)

-- LAB
Section(PgLab, "Lab")
T.compass = Toggle(PgLab, "Compass HUD", "Arah mata angin di layar", function(v) S.compass = v Compass.Visible = v end)
T.units = Toggle(PgLab, "Satuan Stud", "Jarak ESP dalam stud (bukan meter)", function(v) S.units = v end)
T.espAge = Toggle(PgLab, "Umur Akun di ESP", "Tampilkan umur akun (hari) pemain", function(v) S.espAge = v end)
T.alertSound = Toggle(PgLab, "Alert Sound", "Bunyi saat ENEMY mendekat", function(v) S.alertSound = v end)
T.autoWatch = Toggle(PgLab, "Auto Tag Baru = WATCH", "Player yang baru masuk otomatis WATCH", function(v) S.autoWatch = v end)
Button(PgLab, "Scan Teman Roblox", function()
	task.spawn(function()
		local n = 0
		for p in pairs(rows) do
			local ok, res = pcall(function() return LP:IsFriendsWith(p.UserId) end)
			if ok and res then ApplyTag(p, "friend") n += 1 end
		end
		Notify(n .. " teman Roblox ditandai FRIEND", C.green)
	end)
end)

-- VISUAL+
Section(PgVis2, "Filter Layar")
T.vig = Toggle(PgVis2, "Vignette", "Tepi layar menggelap", function(v) V.vig.Visible = v end)
T.bw = Toggle(PgVis2, "Hitam Putih", nil, function(v) V.fxToggle("bw", function() return {V.cc({Saturation = -1, Contrast = 0.1})} end, v) end)
T.warm = Toggle(PgVis2, "Filter Hangat", nil, function(v) V.fxToggle("warm", function() return {V.cc({TintColor = Color3.fromRGB(255, 225, 190), Saturation = 0.1, Contrast = 0.05})} end, v) end)
T.blur = Toggle(PgVis2, "Blur Ringan", nil, function(v)
	V.fxToggle("blur", function() return {New("BlurEffect", {Name = "HydroBlur", Size = 8}, Lighting)} end, v)
end)
T.dof = Toggle(PgVis2, "Fokus Sinematik", "Depth of field", function(v)
	V.fxToggle("dof", function() return {New("DepthOfFieldEffect", {Name = "HydroDOF", FarIntensity = 0.5, FocusDistance = 25, InFocusRadius = 20, NearIntensity = 0}, Lighting)} end, v)
end)
T.rays = Toggle(PgVis2, "Sinar Matahari", nil, function(v)
	V.fxToggle("rays", function() return {New("SunRaysEffect", {Name = "HydroRays", Intensity = 0.25, Spread = 0.8}, Lighting)} end, v)
end)
T.bloom = Toggle(PgVis2, "Bloom Glow", nil, function(v)
	V.fxToggle("bloom", function() return {New("BloomEffect", {Name = "HydroBloom2", Intensity = 1, Size = 30, Threshold = 0.85}, Lighting)} end, v)
end)

----------------------------------------------------------------
-- UPDATE  (V6.0 -> V7.0, loading 10 detik)
----------------------------------------------------------------
do
	Section(PgUpdate, "Pembaruan Sistem")

	local card = ItemFrame(PgUpdate, 88)
	New("TextLabel", {Position = UDim2.fromOffset(12, 8), Size = UDim2.new(0.5, -12, 0, 14), BackgroundTransparency = 1, Text = "VERSI TERPASANG", Font = F_CODE, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left}, card)
	local verLbl = New("TextLabel", {Position = UDim2.fromOffset(12, 24), Size = UDim2.new(0.5, -12, 0, 30), BackgroundTransparency = 1, Text = "V6.0", Font = F_TITLE, TextSize = 22, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Left}, card)
	New("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.new(0.5, -12, 0, 14), BackgroundTransparency = 1, Text = "VERSI TERBARU", Font = F_CODE, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right}, card)
	New("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 24), Size = UDim2.new(0.5, -12, 0, 30), BackgroundTransparency = 1, Text = "V7.0", Font = F_TITLE, TextSize = 22, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Right}, card)
	local stat = New("TextLabel", {Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1, Text = "Update tersedia: +28 fitur baru", Font = F_CODE, TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)

	local barBox = ItemFrame(PgUpdate, 64)
	local status = New("TextLabel", {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 16), BackgroundTransparency = 1, Text = "Siap memperbarui", Font = F_CODE, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, barBox)
	local track = New("Frame", {Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 12), BackgroundColor3 = Color3.fromRGB(40, 40, 50)}, barBox)
	Corner(track, FULL)
	local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1)}, track)
	Corner(fill, FULL)
	local fillGrad = New("UIGradient", {Color = ColorSequence.new(C.red, C.gold)}, fill)
	local pct = New("TextLabel", {Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 0, 14), BackgroundTransparency = 1, Text = "0%", Font = F_CODE, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left}, barBox)

	local upBtn = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Color3.new(1, 1, 1), Text = "UPDATE KE V7.0", Font = F_TITLE, TextSize = 13,
		TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
	}, PgUpdate)
	Corner(upBtn, UDim.new(0, 9))
	table.insert(spinners, New("UIGradient", {Color = ColorSequence.new(C.red, Color3.fromRGB(255, 110, 20))}, upBtn))
	New("UIStroke", {Color = C.red, Thickness = 1.5, Transparency = 0.3}, upBtn)
	upBtn.MouseEnter:Connect(function() Tw(upBtn, 0.2, {Size = UDim2.new(1, 0, 0, 48)}) end)
	upBtn.MouseLeave:Connect(function() Tw(upBtn, 0.2, {Size = UDim2.new(1, 0, 0, 44)}) end)

	Section(PgUpdate, "Isi Update V7.0")
	local logLines = {}
	for _, line in ipairs({
		"FUN  -  Disco, Gravity Wave, Petir, Kembang Api, Confetti, Camera Shake, Dutch Angle, Warna Trail",
		"MACRO  -  Auto Save, Auto Jump, Waypoint 3 Slot, Stopwatch, Odometer, Low HP Warning",
		"LAB  -  Compass, Satuan Stud, Umur Akun, Alert Sound, Auto Tag WATCH, Scan Teman Roblox",
		"VISUAL+  -  Vignette, Hitam Putih, Filter Hangat, Blur, Fokus Sinematik, Sun Rays, Bloom",
	}) do
		local row = ItemFrame(PgUpdate, 48)
		local lbl = New("TextLabel", {
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, TextWrapped = true,
			Text = "[+] " .. line, Font = F_CODE, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		table.insert(logLines, lbl)
	end

	local Flash = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.cyan, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 30}, Content)
	local function Burst()
		for i = 1, 32 do
			local p = New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7),
				Rotation = math.random(0, 90), BackgroundColor3 = (i % 2 == 0) and C.cyan or C.red, BorderSizePixel = 0, ZIndex = 32,
			}, Content)
			local ang, dist = math.random() * math.pi * 2, math.random(80, 240)
			Tw(p, 0.95, {Position = UDim2.new(0.5, math.cos(ang) * dist, 0.5, math.sin(ang) * dist), BackgroundTransparency = 1, Rotation = p.Rotation + 200})
			task.delay(1, function() p:Destroy() end)
		end
	end

	local updating, updated = false, false
	local stages = {
		{0, "Menghubungi server update"},
		{0.15, "Mengunduh modul fitur"},
		{0.45, "Memverifikasi file"},
		{0.70, "Memasang fitur V7.0"},
		{0.92, "Menyelesaikan instalasi"},
	}

	local function finish()
		updating, updated = false, true
		fill.Size = UDim2.new(1, 0, 1, 0)
		fillGrad.Color = ColorSequence.new(C.green)
		pct.Text = "100%"
		status.Text = "Update selesai - V7.0 terpasang"
		status.TextColor3 = C.green
		verLbl.Text = "V7.0"
		verLbl.TextColor3 = C.green
		stat.Text = "Sistem sudah terbaru. 28 fitur baru aktif."
		upBtn.Text = "SUDAH V7.0 (TERBARU)"
		SubTitle.Text = "// CYBER EDITION  v7.0  ::  MULTI-FUNCTION"
		SubTitle.TextColor3 = C.cyan
		if V.updChip then V.updChip.Visible = false end
		for _, l in ipairs(logLines) do
			l.Text = string.gsub(l.Text, "^%[%+%]", "[OK]")
			l.TextColor3 = C.green
		end
		for _, t in ipairs(v7Tabs) do
			t.btn.Visible = true
			t.btn.BackgroundTransparency = 0.3
			Tw(t.btn, 0.9, {BackgroundTransparency = 1})
		end
		Flash.BackgroundTransparency = 0.5
		Tw(Flash, 1, {BackgroundTransparency = 1})
		Burst()
		Notify("UPDATE SELESAI  -  V7.0  (+28 fitur)", C.green)
	end

	upBtn.MouseButton1Click:Connect(function()
		if updated then Notify("Sudah V7.0 (terbaru)", C.green) return end
		if updating then return end
		updating = true
		upBtn.Text = "MEMPERBARUI..."
		status.TextColor3 = C.text
		Notify("Update dimulai - tunggu 10 detik", C.cyan)
		task.spawn(function()
			local t0 = os.clock()
			while true do
				local p = math.clamp((os.clock() - t0) / 10, 0, 1)
				fill.Size = UDim2.new(p, 0, 1, 0)
				pct.Text = string.format("%d%%", math.floor(p * 100))
				local label = stages[1][2]
				for _, st in ipairs(stages) do
					if p >= st[1] then label = st[2] end
				end
				status.Text = label .. string.rep(".", math.floor(os.clock() * 3) % 4)
				if p >= 1 then break end
				task.wait(0.05)
			end
			finish()
		end)
	end)
end

SelectTab(tabs[1])

----------------------------------------------------------------
-- KEYBIND
----------------------------------------------------------------
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		if opened then CloseUI() else Open() end
	elseif i.KeyCode == Enum.KeyCode.F then
		T.fly.Set(not T.fly.Get())
	elseif i.KeyCode == Enum.KeyCode.X then
		V.dash()
	end
end))

----------------------------------------------------------------
-- INTRO
----------------------------------------------------------------
task.delay(0.3, function()
	Tw(Orb, 0.7, {Size = UDim2.fromOffset(ORB, ORB)}, Enum.EasingStyle.Back)
	Notify("HYDROGEN HUBS loaded", C.red)
end)
