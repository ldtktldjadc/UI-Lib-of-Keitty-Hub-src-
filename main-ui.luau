-- StarlightCustom.lua
-- Pure-code Starlight-inspired UI Library (Mobile + Low-End PC optimized, zero external models)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

-- Official Starlight Interface Suite color palette (exact RGB values from Nebula Softworks Themes.Starlight)
local THEME = {
    Sidebar = Color3.fromRGB(27, 29, 33),
    Bg = Color3.fromRGB(23, 25, 29),
    Topbar = Color3.fromRGB(27, 29, 33),
    Group = Color3.fromRGB(33, 36, 42),
    GroupHeader = Color3.fromRGB(27, 29, 33),
    Elem = Color3.fromRGB(27, 29, 34),
    ElemInset = Color3.fromRGB(17, 19, 22),
    ElemHover = Color3.fromRGB(33, 36, 42),
    Stroke = Color3.fromRGB(117, 128, 149),
    StrokeHover = Color3.fromRGB(150, 160, 185),
    Text = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(165, 165, 165),
    SubHover = Color3.fromRGB(185, 185, 185),
    DimText = Color3.fromRGB(95, 100, 112),
    DarkFg = Color3.fromRGB(65, 69, 77),
    DarkFgHover = Color3.fromRGB(85, 89, 97),
    AccentSeq = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(230, 186, 251)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(161, 169, 225)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(138, 201, 242)),
    }),
    AccentBrighter = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(241, 212, 251)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(187, 192, 225)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(195, 227, 242)),
    }),
    AccentSolid = Color3.fromRGB(161, 169, 225),
}

local ICONS = {
    Close = "rbxassetid://16423157073",
    Minimize = "rbxassetid://123097456061373",
    Maximize = "rbxassetid://114684871091583",
    Bell = "rbxassetid://6034304908",
    Search = "rbxassetid://8445471332",
    Dropdown = "rbxassetid://3926305904",
    ColorPicker = "rbxassetid://6031625148",
    Mobile = "rbxassetid://6031097229",
    LoadingCircle = "rbxassetid://80990588449079",
    Check = "rbxassetid://6031094680",
    Warning = "rbxassetid://129398364168201",
}

task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({
            ICONS.Close, ICONS.Minimize, ICONS.Maximize, ICONS.Bell, ICONS.Search,
            ICONS.Dropdown, ICONS.ColorPicker, ICONS.Mobile, ICONS.LoadingCircle, ICONS.Check,
        })
    end)
end)

local FONT_REG = Enum.Font.Gotham
local FONT_MED = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

-- Official Starlight easing curves (Exponential Out & Back Out)
local TW_UI = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local TW_FAST = TweenInfo.new(0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local TW_WIN = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local TW_MORPH = TweenInfo.new(0.85, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local TW_OPEN = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TW_BACK = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TW_DRAG = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

local function tw(inst, props, info)
    if not inst or not inst.Parent then return nil end
    local t = TweenService:Create(inst, info or TW_UI, props)
    t:Play()
    return t
end

local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do
        o[k] = v
    end
    if parent then
        o.Parent = parent
    end
    return o
end

local function corner(parent, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, parent)
end

local function stroke(parent, col, th, tr)
    return new("UIStroke", {
        Color = col or THEME.Stroke,
        Thickness = th or 1,
        Transparency = (tr ~= nil) and tr or 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function addShadow(parent, zIdx, trans)
    local holder = new("Frame", {
        Name = "HISHADOW",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = zIdx or 0,
    }, parent)
    local shadowCol = Color3.fromRGB(19, 21, 24)
    local layers = {
        {
            Name = "antumbraShadow",
            Image = "rbxassetid://5587865193",
            BaseTrans = 0.94,
            SliceCenter = Rect.new(80, 78, 189, 318),
            Position = UDim2.new(0.500462353, 0, 0.5, 0),
            Size = UDim2.new(1.0539248, 0, 1.34, 0),
        },
        {
            Name = "penumbraShadow",
            Image = "rbxassetid://8992230677",
            BaseTrans = 0.55,
            SliceCenter = Rect.new(99, 99, 99, 99),
            Position = UDim2.new(0.501537621, 0, 0.4875, 0),
            Size = UDim2.new(1.175, 0, 1.27, 0),
        },
        {
            Name = "umbraShadow",
            Image = "rbxassetid://76200300325831",
            BaseTrans = 0,
            SliceCenter = Rect.new(46, 43, 351, 355),
            Position = UDim2.new(0.499462366, 0, 0.5, 0),
            Size = UDim2.new(1.02688169, 48, 1.04285705, 48),
        },
    }
    for _, cfg in ipairs(layers) do
        local img = new("ImageLabel", {
            Name = cfg.Name,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = cfg.Position,
            Size = cfg.Size,
            Image = cfg.Image,
            ImageColor3 = shadowCol,
            ImageTransparency = cfg.BaseTrans,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = cfg.SliceCenter,
            SliceScale = 1,
            ZIndex = zIdx or 0,
        }, holder)
        img:SetAttribute("_BaseTrans", cfg.BaseTrans)
    end
    return holder
end

local function fadeShadow(shadowHolder, show, info)
    if not shadowHolder then return end
    for _, ch in ipairs(shadowHolder:GetChildren()) do
        if ch:IsA("ImageLabel") then
            local baseT = tonumber(ch:GetAttribute("_BaseTrans")) or 0
            if show then
                ch.ImageTransparency = 1
                tw(ch, { ImageTransparency = baseT }, info or TW_WIN)
            else
                tw(ch, { ImageTransparency = 1 }, info or TW_WIN)
            end
        end
    end
end

local function accentGrad(parent, rot, brighter)
    return new("UIGradient", {
        Color = brighter and THEME.AccentBrighter or THEME.AccentSeq,
        Rotation = rot or 0,
    }, parent)
end

local function lbl(parent, text, size, col, font, xa)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextSize = size or 13,
        TextColor3 = col or THEME.Text,
        Font = font or FONT_MED,
        TextXAlignment = xa or Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    if pcall(function() return CoreGui.Name end) then
        return CoreGui
    end
    return LP:WaitForChild("PlayerGui")
end

local function getEnv()
    if type(getgenv) == "function" then
        local ok, e = pcall(getgenv)
        if ok and type(e) == "table" then return e end
    end
    return _G
end

local function getViewport()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function getInsetY()
    local ok, v = pcall(function() return GuiService:GetGuiInset().Y end)
    return ok and v or 0
end

local function isPointerDown(inp)
    return inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch
end

local Starlight = {
    WindowKeybind = "K",
    Minimized = false,
    Maximized = false,
    Instance = nil,
    Window = nil,
}

local _conns = {}
local _alive = false
local _blurFx = nil
local function track(c)
    if c then _conns[#_conns + 1] = c end
    return c
end

function Starlight:Destroy()
    _alive = false
    for i = #_conns, 1, -1 do
        local c = _conns[i]
        _conns[i] = nil
        if c and c.Connected then
            c:Disconnect()
        end
    end
    if _blurFx and _blurFx.Parent then
        pcall(function() _blurFx:Destroy() end)
    end
    _blurFx = nil
    pcall(function()
        for _, ch in ipairs(Lighting:GetChildren()) do
            if ch:IsA("BlurEffect") and ch.Name == "StarlightCustom_Blur" then ch:Destroy() end
        end
    end)
    if self.Instance and self.Instance.Parent then
        self.Instance:Destroy()
    end
    self.Instance = nil
    self.Window = nil
end

function Starlight:CreateWindow(cfg)
    cfg = cfg or {}
    self:Destroy()
    _alive = true

    local parent = getGuiParent()
    for _, ch in ipairs(parent:GetChildren()) do
        if ch:IsA("ScreenGui") and ch.Name == "StarlightCustom" then
            ch:Destroy()
        end
    end

    local gui = new("ScreenGui", {
        Name = "StarlightCustom",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    })
    Starlight.Instance = gui
    Starlight.Minimized = false
    Starlight.Maximized = false

    local baseW = 580
    local baseH = 680
    if typeof(cfg.DefaultSize) == "UDim2" and cfg.DefaultSize.X.Offset > 0 then
        baseW = cfg.DefaultSize.X.Offset
        baseH = cfg.DefaultSize.Y.Offset
    end

    -- Background BlurEffect while UI is open
    pcall(function()
        for _, ch in ipairs(Lighting:GetChildren()) do
            if ch:IsA("BlurEffect") and ch.Name == "StarlightCustom_Blur" then ch:Destroy() end
        end
        _blurFx = Instance.new("BlurEffect")
        _blurFx.Name = "StarlightCustom_Blur"
        _blurFx.Size = 0
        _blurFx.Enabled = true
        _blurFx.Parent = Lighting
    end)
    local function setBlur(open)
        if _blurFx and _blurFx.Parent then
            tw(_blurFx, { Size = open and 16 or 0 }, TW_WIN)
        end
    end

    -- Outer shadow wrapper + MainWindow
    local mainWrap = new("Frame", {
        Name = "MainWrap",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(baseW, baseH),
    }, gui)
    local mainShadow = addShadow(mainWrap, 1, 0.68)
    local mainScale = new("UIScale", { Scale = 0.94 }, mainWrap)

    local main = new("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, mainWrap)
    corner(main, 12)
    -- Official Starlight mainWindow outer stroke with Accents.Brighter gradient
    local mainStroke = stroke(main, Color3.new(1, 1, 1), 1, 0.58)
    local mainStrokeGrad = accentGrad(mainStroke, 45, true)
    Starlight.Window = { Instance = mainWrap }

    -- Official Starlight "New Loading Screen" morph animation (compact card -> avatar pop -> morph into full UI)
    local fadeVeil = new("Frame", {
        Name = "NewLoadingScreen",
        BackgroundColor3 = THEME.Topbar,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 90,
        Visible = true,
    }, main)
    corner(fadeVeil, 12)

    local loadContent = new("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(330, 86),
        ZIndex = 91,
    }, fadeVeil)
    local loadIconWrap = new("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(74, 74),
        ZIndex = 91,
    }, loadContent)
    local loadAvatar = new("ImageLabel", {
        BackgroundColor3 = THEME.Group,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(42, 42),
        Image = "",
        ImageTransparency = 1,
        ZIndex = 92,
    }, loadIconWrap)
    corner(loadAvatar, 36)
    local loadRing = new("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(66, 66),
        Image = ICONS.LoadingCircle,
        ImageColor3 = Color3.new(1, 1, 1),
        ImageTransparency = 1,
        ZIndex = 93,
    }, loadIconWrap)
    accentGrad(loadRing, 45, true)

    local loadTextWrap = new("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 86, 0.5, 0),
        Size = UDim2.new(1, -86, 0, 56),
        ClipsDescendants = true,
        ZIndex = 91,
    }, loadContent)
    local loadTitle = lbl(loadTextWrap, cfg.Name or "KeittyHub", 18, THEME.Text, FONT_BOLD)
    loadTitle.Position = UDim2.fromOffset(0, 4)
    loadTitle.Size = UDim2.new(1, 0, 0, 24)
    loadTitle.TextTransparency = 1
    loadTitle.ZIndex = 92
    local loadPlayerName = lbl(loadTextWrap, LP.DisplayName, 18, THEME.Text, FONT_BOLD)
    loadPlayerName.Position = UDim2.fromOffset(0, 32)
    loadPlayerName.Size = UDim2.new(1, 0, 0, 24)
    loadPlayerName.TextTransparency = 1
    loadPlayerName.ZIndex = 92
    accentGrad(loadPlayerName, 0, true)
    local loadSub = lbl(loadTextWrap, "Loading Interface...", 12, THEME.SubText, FONT_MED)
    loadSub.Position = UDim2.fromOffset(0, 30)
    loadSub.Size = UDim2.new(1, 0, 0, 18)
    loadSub.TextTransparency = 1
    loadSub.ZIndex = 92
    local loadVer = lbl(fadeVeil, tostring(cfg.Subtitle or "Starlight") .. "  •  V2", 11, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
    loadVer.AnchorPoint = Vector2.new(0.5, 1)
    loadVer.Position = UDim2.new(0.5, 0, 1, -14)
    loadVer.Size = UDim2.new(1, -24, 0, 16)
    loadVer.TextTransparency = 1
    loadVer.ZIndex = 92

    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size352x352)
        end)
        if ok and url and loadAvatar.Parent then loadAvatar.Image = url end
    end)

    mainScale.Scale = 0.92
    task.defer(function()
        setBlur(true)
        local finalSize = mainWrap.Size
        local finalPos = mainWrap.Position
        local vp = getViewport()
        local iy = getInsetY()
        local compactW = math.min(440, finalSize.X.Offset)
        local compactH = math.min(240, finalSize.Y.Offset)
        mainWrap.Size = UDim2.fromOffset(compactW, compactH)
        mainWrap.Position = UDim2.fromOffset(math.floor((vp.X - compactW) * 0.5), math.floor(iy + (vp.Y - iy - compactH) * 0.5))

        fadeShadow(mainShadow, true, TW_WIN)
        tw(mainScale, { Scale = 1 }, TW_OPEN)
        tw(loadVer, { TextTransparency = 0.35 }, TW_UI)
        task.wait(0.06)
        tw(loadRing, { ImageTransparency = 0 }, TW_WIN)
        tw(loadTitle, { TextTransparency = 0 }, TW_WIN)
        task.wait(0.05)
        tw(loadSub, { TextTransparency = 0 }, TW_WIN)
        tw(loadRing, { Rotation = 450 }, TweenInfo.new(1.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out))

        task.wait(0.58)
        if not fadeVeil.Parent then return end
        loadSub.Text = "Welcome back!"
        tw(loadTitle, { TextTransparency = 1, Position = UDim2.fromOffset(0, -18) }, TW_UI)
        tw(loadPlayerName, { TextTransparency = 0, Position = UDim2.fromOffset(0, 4) }, TW_WIN)
        tw(loadRing, { ImageTransparency = 1 }, TW_FAST)
        tw(loadAvatar, { ImageTransparency = 0, BackgroundTransparency = 0, Size = UDim2.fromOffset(60, 60) }, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out))

        task.wait(0.55)
        if not fadeVeil.Parent then return end
        -- Morph compact loading card smoothly into full Starlight window
        tw(mainWrap, { Size = finalSize, Position = finalPos }, TW_MORPH)
        tw(loadAvatar, { Size = UDim2.fromOffset(74, 74), ImageTransparency = 1, BackgroundTransparency = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In))
        tw(loadPlayerName, { Position = UDim2.fromOffset(0, 28), TextTransparency = 1 }, TW_UI)
        tw(loadSub, { TextTransparency = 1 }, TW_FAST)
        tw(loadVer, { TextTransparency = 1 }, TW_FAST)
        task.wait(0.28)
        if not fadeVeil.Parent then return end
        local t = tw(fadeVeil, { BackgroundTransparency = 1 }, TW_WIN)
        if t then
            t.Completed:Connect(function()
                if not Starlight.Minimized and fadeVeil.Parent then
                    fadeVeil.Visible = false
                    loadContent.Visible = false
                    loadVer.Visible = false
                end
            end)
        end
    end)

    -- Subtle living gradient rotation on outer window stroke (authentic Starlight polish)
    track(RunService.RenderStepped:Connect(function(dt)
        if not mainWrap.Visible then return end
        mainStrokeGrad.Rotation = (mainStrokeGrad.Rotation + dt * 18) % 360
    end))

    local popupOverlay = new("Frame", {
        Name = "PopupOverlay",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 100,
    }, gui)

    -- Portrait Layout: Topbar -> Horizontal Tab Bar -> 1-Column Content -> Compact Footer
    local isTouch = UserInputService.TouchEnabled

    -- Topbar (full width, height 44)
    local topbar = new("Frame", {
        Name = "Topbar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = THEME.Topbar,
        BorderSizePixel = 0,
    }, main)
    new("Frame", {
        BackgroundColor3 = THEME.Stroke,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
    }, topbar)

    local brandIcon = new("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        Image = ICONS.LoadingCircle,
        ImageColor3 = Color3.new(1, 1, 1),
    }, topbar)
    accentGrad(brandIcon, 45, true)
    local brandTitle = lbl(topbar, cfg.Name or "KeittyHub", 14, THEME.Text, FONT_BOLD)
    brandTitle.Position = UDim2.fromOffset(40, 6)
    brandTitle.Size = UDim2.new(1, -196, 0, 17)
    local subLbl = lbl(topbar, cfg.Subtitle or "Prerelease", 11, THEME.SubText, FONT_REG)
    subLbl.Position = UDim2.fromOffset(40, 23)
    subLbl.Size = UDim2.new(1, -196, 0, 14)

    -- 2-Tier Starlight V2 Navigation Bar (Row 1: Segmented Pill Categories, Row 2: Clean Sub-Tabs)
    local sidebar = new("Frame", {
        Name = "TabBar",
        Position = UDim2.fromOffset(0, 44),
        Size = UDim2.new(1, 0, 0, 72),
        BackgroundColor3 = THEME.Sidebar,
        BorderSizePixel = 0,
    }, main)

    local mainTabBar = new("Frame", {
        Name = "MainTabBar",
        BackgroundColor3 = THEME.Topbar,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 38),
    }, sidebar)
    new("Frame", {
        BackgroundColor3 = THEME.Stroke,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
    }, mainTabBar)
    -- Segmented pill track
    local mainTabTrack = new("Frame", {
        Name = "SegmentTrack",
        BackgroundColor3 = THEME.ElemInset,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 5),
        Size = UDim2.new(1, -20, 1, -10),
    }, mainTabBar)
    corner(mainTabTrack, 8)
    stroke(mainTabTrack, THEME.Stroke, 1)
    local mainTabList = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.new(1, -6, 1, -6),
    }, mainTabTrack)
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, mainTabList)

    local subTabBar = new("Frame", {
        Name = "SubTabBar",
        BackgroundColor3 = THEME.Sidebar,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 38),
        Size = UDim2.new(1, 0, 0, 34),
    }, sidebar)
    new("Frame", {
        BackgroundColor3 = THEME.Stroke,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
    }, subTabBar)

    local navScroll = new("ScrollingFrame", {
        Name = "Navigation",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 1, -1),
        ScrollingDirection = Enum.ScrollingDirection.X,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.StrokeHover,
        CanvasSize = UDim2.new(),
    }, subTabBar)
    local navLay = new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, navScroll)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, navScroll)
    navLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        navScroll.CanvasSize = UDim2.fromOffset(navLay.AbsoluteContentSize.X + 20, 0)
    end)

    -- Compact Player Footer (bottom bar, height 40)
    local plrFrame = new("Frame", {
        Name = "Player",
        BackgroundColor3 = THEME.Sidebar,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -40),
        Size = UDim2.new(1, 0, 0, 40),
    }, main)
    new("Frame", {
        BackgroundColor3 = THEME.Stroke,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 1),
    }, plrFrame)
    local plrAvatar = new("ImageLabel", {
        BackgroundColor3 = THEME.Elem,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.fromOffset(26, 26),
        Image = "",
    }, plrFrame)
    corner(plrAvatar, 13)
    stroke(plrAvatar, THEME.Stroke, 1)
    local plrDisp = lbl(plrFrame, LP.DisplayName, 12, THEME.Text, FONT_BOLD)
    plrDisp.Position = UDim2.fromOffset(44, 5)
    plrDisp.Size = UDim2.new(1, -78, 0, 15)
    local plrUser = lbl(plrFrame, "@" .. LP.Name, 10, THEME.SubText, FONT_REG)
    plrUser.Position = UDim2.fromOffset(44, 20)
    plrUser.Size = UDim2.new(1, -78, 0, 14)

    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        end)
        if ok and url and plrAvatar.Parent then
            plrAvatar.Image = url
        end
    end)

    local function makeImgCtrlBtn(assetId, xOff, hoverBg, iconSz)
        local b = new("TextButton", {
            Text = "",
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOff, 0.5, 0),
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = hoverBg or THEME.DarkFg,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, topbar)
        corner(b, 6)
        local bScale = new("UIScale", { Scale = 1 }, b)
        local img = new("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(iconSz or 14, iconSz or 14),
            Image = assetId,
            ImageColor3 = THEME.SubText,
        }, b)
        b.MouseEnter:Connect(function()
            tw(b, { BackgroundTransparency = hoverBg and 0.15 or 0.45 }, TW_FAST)
            tw(img, { ImageColor3 = THEME.Text }, TW_FAST)
            tw(bScale, { Scale = 1.06 }, TW_BACK)
        end)
        b.MouseLeave:Connect(function()
            tw(b, { BackgroundTransparency = 1 }, TW_FAST)
            tw(img, { ImageColor3 = THEME.SubText }, TW_FAST)
            tw(bScale, { Scale = 1 }, TW_BACK)
        end)
        b.MouseButton1Down:Connect(function() tw(bScale, { Scale = 0.9 }, TW_FAST) end)
        b.MouseButton1Up:Connect(function() tw(bScale, { Scale = 1.06 }, TW_BACK) end)
        return b
    end
    local btnClose = makeImgCtrlBtn(ICONS.Close, -10, Color3.fromRGB(205, 60, 72), 13)
    local btnMax = makeImgCtrlBtn(ICONS.Maximize, -38, nil, 13)
    local btnMin = makeImgCtrlBtn(ICONS.Minimize, -66, nil, 13)
    local btnBell = makeImgCtrlBtn(ICONS.Bell, -98, nil, 14)
    local btnSearch = makeImgCtrlBtn(ICONS.Search, -126, nil, 14)

    local searchWrap = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -154, 0.5, 0),
        Size = UDim2.fromOffset(0, 26),
        BackgroundColor3 = THEME.ElemInset,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
    }, topbar)
    corner(searchWrap, 7)
    stroke(searchWrap, THEME.Stroke, 1, 0.65)
    local searchBox = new("TextBox", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        Font = FONT_MED,
        TextSize = 12,
        TextColor3 = THEME.Text,
        PlaceholderColor3 = THEME.DimText,
        PlaceholderText = "Search...",
        Text = "",
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, searchWrap)

    -- Official Starlight Bottom Drag Pill (Back Out taptic feel)
    local dragPill = new("TextButton", {
        Name = "DragPill",
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 10),
        Size = UDim2.fromOffset(100, 4),
        BackgroundColor3 = THEME.Text,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, mainWrap)
    corner(dragPill, 4)
    dragPill.MouseEnter:Connect(function()
        tw(dragPill, { Size = UDim2.fromOffset(122, 4), BackgroundTransparency = 0.45 }, TW_BACK)
    end)
    dragPill.MouseLeave:Connect(function()
        tw(dragPill, { Size = UDim2.fromOffset(100, 4), BackgroundTransparency = 0.7 }, TW_BACK)
    end)
    dragPill.MouseButton1Down:Connect(function()
        tw(dragPill, { Size = UDim2.fromOffset(110, 4), BackgroundTransparency = 0 }, TW_BACK)
    end)
    dragPill.MouseButton1Up:Connect(function()
        tw(dragPill, { Size = UDim2.fromOffset(100, 4), BackgroundTransparency = 0.7 }, TW_BACK)
    end)

    -- Notification container (bottom-right)
    local notifHolder = new("Frame", {
        Name = "Notifications",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, isTouch and -74 or -16),
        Size = UDim2.fromOffset(268, 300),
        ZIndex = 140,
    }, gui)
    new("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, notifHolder)

    local notifCount = 0
    function Starlight:Notification(nCfg)
        nCfg = nCfg or {}
        if not gui.Parent then return end
        notifCount += 1
        local dur = tonumber(nCfg.Duration) or 3.5

        local cardWrap = new("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(264, 58),
            LayoutOrder = notifCount,
            ZIndex = 140,
        }, notifHolder)
        addShadow(cardWrap, 140)
        local nScale = new("UIScale", { Scale = 0.9 }, cardWrap)

        local card = new("Frame", {
            BackgroundColor3 = THEME.Group,
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ClipsDescendants = true,
            ZIndex = 141,
        }, cardWrap)
        corner(card, 7)
        stroke(card, THEME.StrokeHover, 1)

        local bar = new("Frame", {
            Size = UDim2.new(0, 3, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 142,
        }, card)
        accentGrad(bar, 90)

        local t1 = lbl(card, nCfg.Title or "Notification", 13, THEME.Text, FONT_BOLD)
        t1.Position = UDim2.fromOffset(12, 8); t1.Size = UDim2.new(1, -20, 0, 18); t1.ZIndex = 142
        local t2 = lbl(card, nCfg.Content or "", 11, THEME.SubText, FONT_REG)
        t2.Position = UDim2.fromOffset(12, 27); t2.Size = UDim2.new(1, -20, 0, 22); t2.ZIndex = 142

        -- Animated duration progress bar
        local prog = new("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 3, 1, 0),
            Size = UDim2.new(1, -3, 0, 2),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 143,
        }, card)
        accentGrad(prog, 0)
        tw(prog, { Size = UDim2.new(0, 0, 0, 2) }, TweenInfo.new(dur, Enum.EasingStyle.Linear))

        card.Position = UDim2.fromOffset(48, 0)
        tw(card, { Position = UDim2.fromOffset(0, 0) }, TW_OPEN)
        tw(nScale, { Scale = 1 }, TW_OPEN)
        task.delay(dur, function()
            if not cardWrap.Parent then return end
            tw(nScale, { Scale = 0.88 }, TW_FAST)
            tw(card, { Position = UDim2.fromOffset(48, 0), BackgroundTransparency = 1 }, TW_FAST)
            local t = tw(cardWrap, { Size = UDim2.fromOffset(264, 0) }, TW_FAST)
            if t then t.Completed:Connect(function() if cardWrap.Parent then cardWrap:Destroy() end end) else cardWrap:Destroy() end
        end)
    end

    btnBell.MouseButton1Click:Connect(function()
        Starlight:Notification({
            Title = tostring(cfg.Name or "KeittyHub"),
            Content = "UI is active and running smoothly.",
            Duration = 3,
        })
    end)

    -- Content pages container (below 2-tier TabBar, above Footer)
    local pagesHolder = new("Frame", {
        Name = "Elements",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 116),
        Size = UDim2.new(1, -16, 1, -162),
    }, main)

    -- Mobile floating pill toggle (official Starlight icon)
    local mobileBtn = new("TextButton", {
        Name = "MobileToggle",
        Text = "",
        BackgroundColor3 = THEME.Bg,
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.new(0, 12, 0.5, -22),
        Visible = isTouch,
        AutoButtonColor = false,
        ZIndex = 70,
    }, gui)
    corner(mobileBtn, 22)
    local mobStroke = stroke(mobileBtn, Color3.new(1, 1, 1), 1.2, 0.35)
    accentGrad(mobStroke, 45, true)
    local mobIcon = new("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        Image = ICONS.Mobile,
        ImageColor3 = THEME.Text,
        ZIndex = 71,
    }, mobileBtn)
    accentGrad(mobIcon, 45, true)
    addShadow(mobileBtn, 69, 0.72)

    local allCols = {}
    -- Unified pointer dispatcher (zero RenderStepped loops)
    local activeMove, activeEnd = nil, nil
    local function setColsScroll(enabled)
        for _, sf in ipairs(allCols) do
            if sf and sf.Parent then sf.ScrollingEnabled = enabled end
        end
    end
    track(UserInputService.InputChanged:Connect(function(inp)
        if not activeMove then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            activeMove(inp.Position)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if not activeMove and not activeEnd then return end
        if isPointerDown(inp) then
            local e = activeEnd
            activeMove = nil
            activeEnd = nil
            setColsScroll(true)
            if e then e() end
        end
    end))

    -- Responsive viewport fit & resize (targets mainWrap)
    local savedSize = UDim2.fromOffset(baseW, baseH)
    local savedPos = UDim2.new()
    local function fitViewport(center)
        local vp = getViewport()
        local iy = getInsetY()
        if Starlight.Maximized then
            mainWrap.Size = UDim2.new(1, -4, 1, -(iy + 4))
            mainWrap.Position = UDim2.fromOffset(2, iy + 2)
            return
        end
        local maxW = math.max(320, vp.X - 20)
        local maxH = math.max(240, vp.Y - iy - 24)
        local curW = (mainWrap.Size.X.Offset > 0) and mainWrap.Size.X.Offset or baseW
        local curH = (mainWrap.Size.Y.Offset > 0) and mainWrap.Size.Y.Offset or baseH
        local nw = math.min(curW, maxW)
        local nh = math.min(curH, maxH)
        mainWrap.Size = UDim2.fromOffset(nw, nh)
        savedSize = mainWrap.Size
        if center then
            mainWrap.Position = UDim2.fromOffset(math.floor((vp.X - nw) * 0.5), math.floor(iy + (vp.Y - iy - nh) * 0.5))
        else
            mainWrap.Position = UDim2.fromOffset(
                math.clamp(mainWrap.Position.X.Offset, 2, math.max(2, vp.X - nw - 2)),
                math.clamp(mainWrap.Position.Y.Offset, iy + 2, math.max(iy + 2, vp.Y - nh - 2))
            )
        end
        savedPos = mainWrap.Position
    end
    fitViewport(true)

    local function hookCam()
        local cam = workspace.CurrentCamera
        if cam then
            track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() fitViewport(false) end))
        end
    end
    hookCam()
    track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCam))

    -- Shared popups (Dropdown & HSV+Alpha ColorPicker)
    local ddShadowWrap = new("Frame", {
        Name = "DropdownShadow",
        Visible = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 119,
    }, popupOverlay)
    addShadow(ddShadowWrap, 119)

    local ddPop = new("ScrollingFrame", {
        Name = "DropdownPopup",
        Visible = false,
        BackgroundColor3 = THEME.Group,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.AccentSolid,
        CanvasSize = UDim2.new(),
        ZIndex = 120,
        ClipsDescendants = true,
    }, popupOverlay)
    local function syncDdShadow()
        ddShadowWrap.Visible = ddPop.Visible
        ddShadowWrap.Position = ddPop.Position
        ddShadowWrap.Size = ddPop.Size
    end
    ddPop:GetPropertyChangedSignal("Visible"):Connect(syncDdShadow)
    ddPop:GetPropertyChangedSignal("Position"):Connect(syncDdShadow)
    ddPop:GetPropertyChangedSignal("Size"):Connect(syncDdShadow)
    corner(ddPop, 6)
    stroke(ddPop, THEME.StrokeHover, 1)
    local ddLay = new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, ddPop)
    new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, ddPop)
    ddLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ddPop.CanvasSize = UDim2.fromOffset(0, ddLay.AbsoluteContentSize.Y + 8)
    end)

    local ddOwner = nil
    local function closeDd(instant)
        if not ddPop.Visible then return end
        ddOwner = nil
        if instant then
            ddPop.Visible = false
            return
        end
        local w = ddPop.Size.X.Offset
        local t = tw(ddPop, { Size = UDim2.fromOffset(w, 0) }, TW_FAST)
        if t then
            t.Completed:Connect(function()
                if not ddOwner then ddPop.Visible = false end
            end)
        else
            ddPop.Visible = false
        end
    end

    local cpPop = new("Frame", {
        Name = "ColorPickerPopup",
        Visible = false,
        Size = UDim2.fromOffset(232, 224),
        BackgroundColor3 = THEME.Group,
        BorderSizePixel = 0,
        ZIndex = 130,
    }, popupOverlay)
    corner(cpPop, 8)
    stroke(cpPop, THEME.StrokeHover, 1)
    addShadow(cpPop, 129, 0.42)

    local svBox = new("TextButton", {
        Text = "", AutoButtonColor = false,
        Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(184, 132),
        BackgroundColor3 = Color3.fromHSV(0, 1, 1), BorderSizePixel = 0, ZIndex = 131,
    }, cpPop)
    corner(svBox, 5)
    do
        local sOv = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 132 }, svBox)
        corner(sOv, 5)
        new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, sOv)
        local vOv = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 133 }, svBox)
        corner(vOv, 5)
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, vOv)
    end
    local svDot = new("Frame", {
        Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 135,
    }, svBox)
    corner(svDot, 5)
    stroke(svDot, Color3.new(0, 0, 0), 1.5)

    local hueBar = new("TextButton", {
        Text = "", AutoButtonColor = false,
        Position = UDim2.fromOffset(204, 10), Size = UDim2.fromOffset(18, 132),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 131,
    }, cpPop)
    corner(hueBar, 5)
    new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        }),
    }, hueBar)
    local hueInd = new("Frame", { Size = UDim2.new(1, 2, 0, 4), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 135 }, hueBar)

    local alphaBar = new("TextButton", {
        Text = "", AutoButtonColor = false,
        Position = UDim2.fromOffset(10, 150), Size = UDim2.fromOffset(212, 16),
        BackgroundColor3 = Color3.fromRGB(45, 47, 55), BorderSizePixel = 0, ZIndex = 131,
    }, cpPop)
    corner(alphaBar, 4)
    local alphaFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 132 }, alphaBar)
    corner(alphaFill, 4)
    new("UIGradient", { Transparency = NumberSequence.new(1, 0) }, alphaFill)
    local alphaInd = new("Frame", { Size = UDim2.new(0, 4, 1, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 135 }, alphaBar)

    local hexBox = new("TextBox", {
        Position = UDim2.fromOffset(10, 176), Size = UDim2.fromOffset(212, 34),
        BackgroundColor3 = THEME.Elem, BorderSizePixel = 0, Font = FONT_MED, TextSize = 12,
        TextColor3 = THEME.Text, ClearTextOnFocus = false, Text = "#FFFFFF", ZIndex = 132,
    }, cpPop)
    corner(hexBox, 5)
    stroke(hexBox, THEME.Stroke, 1)

    local cpState = { h = 0, s = 1, v = 1, a = 0, hasAlpha = false, cb = nil, anchor = nil }
    local function cpSync(fire)
        local col = Color3.fromHSV(cpState.h, cpState.s, cpState.v)
        svBox.BackgroundColor3 = Color3.fromHSV(cpState.h, 1, 1)
        svDot.Position = UDim2.fromScale(cpState.s, 1 - cpState.v)
        hueInd.Position = UDim2.fromScale(0.5, cpState.h)
        alphaFill.BackgroundColor3 = col
        alphaInd.Position = UDim2.fromScale(1 - cpState.a, 0.5)
        hexBox.Text = string.format("#%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5))
        if fire and cpState.cb then
            cpState.cb(col, cpState.hasAlpha and cpState.a or nil)
        end
    end
    local function updSV(pos)
        local a, s = svBox.AbsolutePosition, svBox.AbsoluteSize
        if s.X <= 0 or s.Y <= 0 then return end
        cpState.s = math.clamp((pos.X - a.X) / s.X, 0, 1)
        cpState.v = math.clamp(1 - (pos.Y - a.Y) / s.Y, 0, 1)
        cpSync(true)
    end
    local function updHue(pos)
        local a, s = hueBar.AbsolutePosition, hueBar.AbsoluteSize
        if s.Y <= 0 then return end
        cpState.h = math.clamp((pos.Y - a.Y) / s.Y, 0, 1)
        cpSync(true)
    end
    local function updAlpha(pos)
        local a, s = alphaBar.AbsolutePosition, alphaBar.AbsoluteSize
        if s.X <= 0 then return end
        cpState.a = math.clamp(1 - (pos.X - a.X) / s.X, 0, 1)
        cpSync(true)
    end
    svBox.InputBegan:Connect(function(i) if isPointerDown(i) then updSV(i.Position); activeMove = updSV end end)
    hueBar.InputBegan:Connect(function(i) if isPointerDown(i) then updHue(i.Position); activeMove = updHue end end)
    alphaBar.InputBegan:Connect(function(i) if isPointerDown(i) then updAlpha(i.Position); activeMove = updAlpha end end)
    hexBox.FocusLost:Connect(function()
        local raw = (hexBox.Text or ""):gsub("#", ""):gsub("%s+", "")
        if #raw == 6 then
            local r, g, b = tonumber(raw:sub(1, 2), 16), tonumber(raw:sub(3, 4), 16), tonumber(raw:sub(5, 6), 16)
            if r and g and b then
                cpState.h, cpState.s, cpState.v = Color3.fromRGB(r, g, b):ToHSV()
                cpSync(true)
                return
            end
        end
        cpSync(false)
    end)

    local function openCp(btn, col, alpha, hasAlpha, cb)
        if cpPop.Visible and cpState.anchor == btn then
            cpPop.Visible = false
            return
        end
        closeDd(true)
        cpState.anchor = btn
        cpState.cb = cb
        cpState.hasAlpha = hasAlpha
        cpState.h, cpState.s, cpState.v = col:ToHSV()
        cpState.a = hasAlpha and math.clamp(tonumber(alpha) or 0, 0, 1) or 0
        alphaBar.Visible = hasAlpha
        cpPop.Size = hasAlpha and UDim2.fromOffset(232, 224) or UDim2.fromOffset(232, 198)
        hexBox.Position = hasAlpha and UDim2.fromOffset(10, 176) or UDim2.fromOffset(10, 152)
        cpSync(false)
        local bp, bs = btn.AbsolutePosition, btn.AbsoluteSize
        local vp = getViewport()
        local ph = cpPop.Size.Y.Offset
        cpPop.Position = UDim2.fromOffset(
            math.clamp(bp.X - 210, 8, math.max(8, vp.X - 240)),
            math.clamp(bp.Y + bs.Y + 6, 8, math.max(8, vp.Y - ph - 8))
        )
        cpPop.Visible = true
    end

    -- Close confirmation modal
    local modalBg = new("Frame", {
        Name = "CloseModalOverlay",
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 95,
        Visible = false,
    }, main)
    corner(modalBg, 8)
    local modalCard = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(286, 134),
        BackgroundColor3 = THEME.Group,
        BorderSizePixel = 0,
        ZIndex = 96,
    }, modalBg)
    corner(modalCard, 8)
    stroke(modalCard, THEME.StrokeHover, 1)
    addShadow(modalCard, 95, 0.35)
    local modalScale = new("UIScale", { Scale = 0.9 }, modalCard)
    local mTitle = lbl(modalCard, "Close Interface?", 15, THEME.Text, FONT_BOLD)
    mTitle.Position = UDim2.fromOffset(16, 14); mTitle.Size = UDim2.new(1, -32, 0, 20); mTitle.ZIndex = 97
    local mDesc = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 36),
        TextWrapped = true,
        Text = "Are you sure you want to close " .. tostring(cfg.Name or "KeittyHub") .. "?",
        Font = FONT_REG,
        TextSize = 12,
        TextColor3 = THEME.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 97,
    }, modalCard)
    local mCancel = new("TextButton", {
        Text = "Cancel", Font = FONT_MED, TextSize = 12, TextColor3 = THEME.Text,
        AutoButtonColor = false, BackgroundColor3 = THEME.Elem, BorderSizePixel = 0,
        Position = UDim2.new(0, 16, 1, -42), Size = UDim2.new(0.5, -22, 0, 28), ZIndex = 97,
    }, modalCard)
    corner(mCancel, 6); stroke(mCancel, THEME.Stroke, 1)
    local mConfirm = new("TextButton", {
        Text = "Close", Font = FONT_BOLD, TextSize = 12, TextColor3 = THEME.Text,
        AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(185, 55, 65), BorderSizePixel = 0,
        Position = UDim2.new(0.5, 6, 1, -42), Size = UDim2.new(0.5, -22, 0, 28), ZIndex = 97,
    }, modalCard)
    corner(mConfirm, 6)

    local function showCloseModal(show)
        if show then
            closeDd(true); cpPop.Visible = false
            modalBg.BackgroundTransparency = 1
            modalScale.Scale = 0.88
            modalBg.Visible = true
            tw(modalBg, { BackgroundTransparency = 0.45 }, TW_UI)
            tw(modalScale, { Scale = 1 }, TW_UI)
        else
            tw(modalScale, { Scale = 0.9 }, TW_FAST)
            local t = tw(modalBg, { BackgroundTransparency = 1 }, TW_FAST)
            if t then t.Completed:Connect(function() if modalBg.Parent then modalBg.Visible = false end end) else modalBg.Visible = false end
        end
    end
    mCancel.MouseButton1Click:Connect(function() showCloseModal(false) end)
    mConfirm.MouseButton1Click:Connect(function() Starlight:Destroy() end)

    -- Minimize / Maximize / Drag / Resize (fade-in / fade-out + scale)
    local function setMax(m, fromDrag)
        if m == Starlight.Maximized then return end
        Starlight.Maximized = m
        local iy = getInsetY()
        if m then
            savedSize = mainWrap.Size
            savedPos = mainWrap.Position
            tw(mainWrap, { Size = UDim2.new(1, -4, 1, -(iy + 4)), Position = UDim2.fromOffset(2, iy + 2) }, TW_WIN)
        else
            tw(mainWrap, { Size = savedSize }, TW_WIN)
            if not fromDrag then
                tw(mainWrap, { Position = savedPos }, TW_WIN)
            end
        end
    end

    local busyMin = false
    local function setMin(h)
        if busyMin then return end
        h = not not h
        Starlight.Minimized = h
        busyMin = true
        closeDd(true)
        cpPop.Visible = false
        if h then
            setBlur(false)
            fadeVeil.BackgroundTransparency = 1
            fadeVeil.Visible = true
            tw(fadeVeil, { BackgroundTransparency = 0 }, TW_WIN)
            fadeShadow(mainShadow, false, TW_WIN)
            local t = tw(mainScale, { Scale = 0.9 }, TW_WIN)
            t.Completed:Connect(function()
                if Starlight.Minimized then
                    mainWrap.Visible = false
                    mobileBtn.Visible = true
                end
                busyMin = false
            end)
        else
            mainWrap.Visible = true
            setBlur(true)
            if not isTouch then mobileBtn.Visible = false end
            mainScale.Scale = 0.88
            fadeVeil.BackgroundTransparency = 0
            fadeVeil.Visible = true
            fadeShadow(mainShadow, true, TW_WIN)
            tw(fadeVeil, { BackgroundTransparency = 1 }, TW_WIN)
            local t = tw(mainScale, { Scale = 1 }, TW_OPEN)
            t.Completed:Connect(function()
                if not Starlight.Minimized and fadeVeil.Parent then fadeVeil.Visible = false end
                busyMin = false
            end)
        end
    end

    btnClose.MouseButton1Click:Connect(function() showCloseModal(true) end)
    btnMin.MouseButton1Click:Connect(function() setMin(true) end)
    btnMax.MouseButton1Click:Connect(function() setMax(not Starlight.Maximized, false) end)

    local dragTween = nil
    local function bindDrag(handle)
        handle.InputBegan:Connect(function(inp)
            if not isPointerDown(inp) then return end
            closeDd(true); cpPop.Visible = false
            if Starlight.Maximized then setMax(false, true) end
            local s0, p0 = inp.Position, mainWrap.Position
            activeMove = function(pos)
                local d = pos - s0
                local targetPos = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
                savedPos = targetPos
                if dragTween then pcall(function() dragTween:Cancel() end) end
                dragTween = tw(mainWrap, { Position = targetPos }, TW_DRAG)
            end
            activeEnd = nil
        end)
    end
    bindDrag(topbar)
    bindDrag(sidebar)
    bindDrag(dragPill)

    local resizeGrip = new("TextButton", {
        Name = "ResizeHandle",
        Text = "◢",
        Font = FONT_MED,
        TextSize = 12,
        TextColor3 = THEME.DimText,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1),
        Size = UDim2.fromOffset(24, 24),
        ZIndex = 30,
    }, main)
    resizeGrip.InputBegan:Connect(function(inp)
        if not isPointerDown(inp) or Starlight.Maximized then return end
        local s0, z0 = inp.Position, mainWrap.AbsoluteSize
        activeMove = function(pos)
            local vp = getViewport()
            local d = pos - s0
            mainWrap.Size = UDim2.fromOffset(
                math.clamp(math.floor(z0.X + d.X), 320, math.max(320, vp.X - 8)),
                math.clamp(math.floor(z0.Y + d.Y), 420, math.max(420, vp.Y - 20))
            )
            savedSize = mainWrap.Size
        end
        activeEnd = nil
    end)

    mobileBtn.InputBegan:Connect(function(inp)
        if not isPointerDown(inp) then return end
        local s0, p0, moved = inp.Position, mobileBtn.Position, false
        activeMove = function(pos)
            local d = pos - s0
            if d.Magnitude > 8 then moved = true end
            if moved then
                tw(mobileBtn, { Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y) }, TW_DRAG)
            end
        end
        activeEnd = function()
            if not moved then setMin(not Starlight.Minimized) end
        end
    end)

    local activeKeyPicker = nil
    local boundKeybinds = {}

    -- Floating Keybind List HUD (hidden on mobile by default)
    local kbShow = not isTouch
    local kbHud = new("Frame", {
        Name = "KeybindHUD",
        Position = UDim2.new(0, 14, 0, 110),
        Size = UDim2.fromOffset(186, 36),
        BackgroundColor3 = THEME.Group,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 65,
    }, gui)
    corner(kbHud, 7)
    stroke(kbHud, THEME.Stroke, 1)
    addShadow(kbHud, 64, 0.45)
    local kbTopLine = new("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        ZIndex = 66,
    }, kbHud)
    accentGrad(kbTopLine, 0)
    local kbTitle = lbl(kbHud, "Keybinds", 12, THEME.Text, FONT_BOLD)
    kbTitle.Position = UDim2.fromOffset(10, 4); kbTitle.Size = UDim2.new(1, -20, 0, 20); kbTitle.ZIndex = 66
    local kbList = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 26),
        Size = UDim2.new(1, -16, 0, 0),
        ZIndex = 66,
    }, kbHud)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, kbList)

    kbHud.InputBegan:Connect(function(inp)
        if not isPointerDown(inp) then return end
        local s0, p0 = inp.Position, kbHud.Position
        activeMove = function(pos)
            local d = pos - s0
            tw(kbHud, { Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y) }, TW_DRAG)
        end
        activeEnd = nil
    end)

    local kbEmptyLbl = lbl(kbList, "None", 11, THEME.DimText, FONT_REG)
    kbEmptyLbl.Size = UDim2.new(1, 0, 0, 16)
    kbEmptyLbl.Visible = false
    kbEmptyLbl.ZIndex = 67

    local function isKeyStillDown(kn)
        if kn == "MB1" then
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif kn == "MB2" then
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        elseif kn == "MB3" then
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
        end
        local kc = Enum.KeyCode[kn]
        if kc then
            return UserInputService:IsKeyDown(kc)
        end
        return false
    end

    local function refreshKeybindMenu()
        if not kbShow or isTouch then
            kbHud.Visible = false
            return
        end
        local cnt = 0
        local maxW = 178
        for _, item in ipairs(boundKeybinds) do
            if item.hudLbl then
                local hasK = (item.key ~= "None" and item.key ~= "")
                if item.state or item.isMenuKey or hasK then
                    if item.isMenuKey then
                        item.hudLbl.Text = string.format("[%s] %s", item.key, item.name)
                        item.hudLbl.TextColor3 = THEME.SubText
                    else
                        item.hudLbl.Text = string.format("[%s] %s (%s)", item.key, item.name, item.mode)
                        item.hudLbl.TextColor3 = item.state and THEME.AccentSolid or THEME.DimText
                    end
                    item.hudLbl.Visible = true
                    cnt += 1
                    maxW = math.max(maxW, #item.hudLbl.Text * 7 + 22)
                else
                    item.hudLbl.Visible = false
                end
            end
        end
        kbEmptyLbl.Visible = (cnt == 0)
        kbHud.Visible = true
        kbHud.Size = UDim2.fromOffset(maxW, 32 + math.max(1, cnt) * 18)
    end

    local holdPollRunning = false
    local function ensureHoldPoll()
        if holdPollRunning then return end
        holdPollRunning = true
        task.spawn(function()
            while _alive and gui.Parent do
                local anyHold = false
                local changed = false
                for _, item in ipairs(boundKeybinds) do
                    if item.mode == "Hold" and item.state then
                        if not isKeyStillDown(item.key) then
                            item.state = false
                            if item.syncVisual then item.syncVisual() end
                            if item.onTrigger then item.onTrigger(false, item.key) end
                            changed = true
                        else
                            anyHold = true
                        end
                    end
                end
                if changed then refreshKeybindMenu() end
                if not anyHold then break end
                task.wait(0.04)
            end
            holdPollRunning = false
        end)
    end

    local function inpToKeyName(inp)
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
            return inp.KeyCode.Name
        elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
            return "MB1"
        elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
            return "MB2"
        elseif inp.UserInputType == Enum.UserInputType.MouseButton3 then
            return "MB3"
        end
        return nil
    end

    track(UserInputService.InputBegan:Connect(function(inp, gp)
        if isPointerDown(inp) then
            local p = inp.Position
            local function inside(o)
                local a, s = o.AbsolutePosition, o.AbsoluteSize
                return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
            end
            if cpPop.Visible and not inside(cpPop) and not (cpState.anchor and cpState.anchor.Parent and inside(cpState.anchor)) then
                cpPop.Visible = false
            end
            if ddPop.Visible and not inside(ddPop) and not (ddOwner and ddOwner.Parent and inside(ddOwner)) then
                closeDd(false)
            end
        end
        if activeKeyPicker then
            local kn = inpToKeyName(inp)
            if kn then
                if kn == "Backspace" or kn == "Escape" then
                    activeKeyPicker("None")
                else
                    activeKeyPicker(kn)
                end
                activeKeyPicker = nil
                return
            elseif isPointerDown(inp) then
                activeKeyPicker(nil)
                activeKeyPicker = nil
                return
            end
        end
        if UserInputService:GetFocusedTextBox() ~= nil or getEnv()._ALSL_PickingMenuKey then return end
        local kn = inpToKeyName(inp)
        if kn then
            local kb = Starlight.WindowKeybind
            if type(kb) == "string" and kb ~= "" and kn == kb and not gp then
                setMin(not Starlight.Minimized)
            end
            local changed = false
            for _, item in ipairs(boundKeybinds) do
                if item.key == kn and not item.isMenuKey then
                    if item.mode == "Toggle" then
                        item.state = not item.state
                        if item.syncVisual then item.syncVisual() end
                        if item.onTrigger then item.onTrigger(item.state, kn) end
                        changed = true
                    elseif item.mode == "Hold" and not item.state then
                        item.state = true
                        if item.syncVisual then item.syncVisual() end
                        if item.onTrigger then item.onTrigger(true, kn) end
                        ensureHoldPoll()
                        changed = true
                    end
                end
            end
            if changed then refreshKeybindMenu() end
        end
    end))

    track(UserInputService.InputEnded:Connect(function(inp)
        if activeKeyPicker then return end
        local kn = inpToKeyName(inp)
        if not kn then return end
        local changed = false
        for _, item in ipairs(boundKeybinds) do
            if item.mode == "Hold" and item.key == kn and item.state then
                item.state = false
                if item.syncVisual then item.syncVisual() end
                if item.onTrigger then item.onTrigger(false, kn) end
                changed = true
            end
        end
        if changed then refreshKeybindMenu() end
    end))

    -- Tab state
    local Window = { Instance = mainWrap }
    function Window:SetKeybindMenu(v)
        kbShow = not not v
        refreshKeybindMenu()
    end
    local allTabs = {}
    local activeTab = nil

    local function styleTab(tab, on, instant)
        local info = instant and TweenInfo.new(0) or TW_UI
        tw(tab.btn, { BackgroundTransparency = on and 0.48 or 1 }, info)
        tw(tab.txt, { TextColor3 = on and THEME.Text or THEME.SubText }, info)
        if tab.txtGrad then tab.txtGrad.Enabled = on end
        tw(tab.bar, { BackgroundTransparency = on and 0 or 1, Size = UDim2.new(on and 0.65 or 0, 0, 0, 2) }, info)
        if tab.ic then
            tw(tab.ic, { TextColor3 = on and THEME.AccentSolid or THEME.SubText }, info)
        end
    end

    local function selectTab(tab)
        if activeTab == tab then return end
        local oldIdx = activeTab and table.find(allTabs, activeTab) or 0
        local newIdx = table.find(allTabs, tab) or 0
        local slideX = (oldIdx > 0 and newIdx < oldIdx) and -16 or 16
        closeDd(true)
        cpPop.Visible = false
        activeTab = tab
        for _, t in ipairs(allTabs) do
            local on = (t == tab)
            t.Active = on
            if on then
                t.page.Position = UDim2.fromOffset(slideX, 4)
                t.page.Visible = true
                tw(t.page, { Position = UDim2.fromOffset(0, 0) }, TW_UI)
            else
                t.page.Visible = false
            end
            styleTab(t, on, false)
        end
    end

    local allSearchRows = {}
    local searchOpen = false
    local function applySearchFilter(query)
        local q = string.lower((query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        for _, item in ipairs(allSearchRows) do
            if item.row and item.row.Parent then
                if q == "" then
                    if not (item.isTouchHidden) then item.row.Visible = true end
                else
                    local match = string.find(string.lower(item.label), q, 1, true) ~= nil
                    item.row.Visible = match and (not item.isTouchHidden)
                end
            end
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        applySearchFilter(searchBox.Text)
    end)
    btnSearch.MouseButton1Click:Connect(function()
        searchOpen = not searchOpen
        if searchOpen then
            searchWrap.Visible = true
            local targetW = math.clamp(mainWrap.AbsoluteSize.X - 184, 110, 190)
            tw(searchWrap, { Size = UDim2.fromOffset(targetW, 24) }, TW_UI)
            brandTitle.Visible = false
            subLbl.Visible = false
            searchBox:CaptureFocus()
        else
            searchBox.Text = ""
            applySearchFilter("")
            local t = tw(searchWrap, { Size = UDim2.fromOffset(0, 24) }, TW_FAST)
            brandTitle.Visible = true
            subLbl.Visible = true
            if t then t.Completed:Connect(function() if not searchOpen and searchWrap.Parent then searchWrap.Visible = false end end) else searchWrap.Visible = false end
        end
    end)

    local function makeRowBase(parentContainer, orderNum, h, autoY, searchLabel, isTouchHidden)
        local r = new("Frame", {
            BackgroundColor3 = THEME.ElemHover,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, h or 30),
            AutomaticSize = autoY and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            LayoutOrder = orderNum,
        }, parentContainer)
        corner(r, 5)
        r.MouseEnter:Connect(function() tw(r, { BackgroundTransparency = 0.65 }, TW_FAST) end)
        r.MouseLeave:Connect(function() tw(r, { BackgroundTransparency = 1 }, TW_FAST) end)
        if searchLabel and searchLabel ~= "" then
            allSearchRows[#allSearchRows + 1] = { row = r, label = searchLabel, isTouchHidden = isTouchHidden }
        end
        return r
    end

    -- Element builder factory shared by Groupbox & Tabbox
    local function attachElements(parentContainer, nextOrderFn)
        local Container = {}

        local function makeRow(h, autoY, searchLabel, isTouchHidden)
            return makeRowBase(parentContainer, nextOrderFn(), h, autoY, searchLabel, isTouchHidden)
        end

        function Container:CreateButton(ec, eidx)
            ec = ec or {}
            local styleMode = tonumber(ec.Style) or 2
            local r = makeRow(34, false, ec.Name)
            r.Name = "BTN_" .. tostring(eidx or ec.Name)
            local bd = new("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = (styleMode == 1) and Color3.new(1, 1, 1) or Color3.fromRGB(27, 29, 34),
                BorderSizePixel = 0,
            }, r)
            corner(bd, 7)
            local st = stroke(bd, (styleMode == 1) and Color3.new(1, 1, 1) or THEME.Stroke, 1, (styleMode == 1) and 0.4 or 0.8)
            local btnGradMain, btnGradBright
            if styleMode == 1 then
                btnGradMain = accentGrad(bd, 0, false)
                btnGradBright = accentGrad(bd, 0, true)
                btnGradBright.Enabled = false
                accentGrad(st, 0, true)
            end
            local ico = ec.IconChar and (tostring(ec.IconChar) .. "  ") or ""
            local hl = lbl(bd, ico .. tostring(ec.Name or "Button"), 13, THEME.Text, FONT_BOLD, Enum.TextXAlignment.Center)
            hl.Size = UDim2.fromScale(1, 1)
            local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, r)
            local bScale = new("UIScale", { Scale = 1 }, bd)
            hit.MouseEnter:Connect(function()
                if styleMode == 1 then
                    btnGradMain.Enabled = false; btnGradBright.Enabled = true
                else
                    tw(bd, { BackgroundColor3 = Color3.fromRGB(33, 36, 42) }, TW_FAST)
                    tw(st, { Transparency = 0.55 }, TW_FAST)
                end
            end)
            hit.MouseLeave:Connect(function()
                tw(bScale, { Scale = 1 }, TW_BACK)
                if styleMode == 1 then
                    btnGradBright.Enabled = false; btnGradMain.Enabled = true
                else
                    tw(bd, { BackgroundColor3 = Color3.fromRGB(27, 29, 34) }, TW_FAST)
                    tw(st, { Transparency = 0.8 }, TW_FAST)
                end
            end)
            hit.MouseButton1Down:Connect(function() tw(bScale, { Scale = 0.96 }, TW_FAST) end)
            hit.MouseButton1Up:Connect(function() tw(bScale, { Scale = 1 }, TW_BACK) end)
            hit.MouseButton1Click:Connect(function()
                if ec.Callback then ec.Callback() end
            end)
            local o = { Instance = r, Values = ec }
            local leftColors, rightColors = 0, 0
            function o:AddColorPicker(cpCfg, cpIdx)
                cpCfg = cpCfg or {}
                local side = (cpCfg.Side == "Right") and "Right" or "Left"
                local col = cpCfg.CurrentValue or Color3.fromRGB(255, 255, 255)
                local hasAlpha = (cpCfg.Transparency ~= nil or cpCfg.Alpha ~= nil)
                local alp = tonumber(cpCfg.Transparency or cpCfg.Alpha) or 0
                local holderPos, holderAnchor
                if side == "Right" then
                    local rx = -(4 + rightColors * 26)
                    rightColors += 1
                    holderAnchor = Vector2.new(1, 0.5)
                    holderPos = UDim2.new(1, rx, 0.5, 0)
                else
                    local lx = 4 + leftColors * 26
                    leftColors += 1
                    holderAnchor = Vector2.new(0, 0.5)
                    holderPos = UDim2.new(0, lx, 0.5, 0)
                end
                local holder = new("Frame", {
                    Name = "CP_" .. tostring(cpIdx or (leftColors + rightColors)),
                    AnchorPoint = holderAnchor,
                    Position = holderPos,
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = THEME.Elem,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 6,
                }, r)
                corner(holder, 5)
                if hasAlpha then
                    local c1 = Color3.fromRGB(190, 194, 204)
                    local c2 = Color3.fromRGB(125, 130, 140)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                end
                local sw = new("TextButton", {
                    Name = "SWATCH_" .. tostring(cpIdx or "CP"),
                    Text = "", AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = col,
                    BackgroundTransparency = hasAlpha and alp or 0,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, holder)
                corner(sw, 5)
                stroke(holder, THEME.StrokeHover, 1)

                local padLeft = (leftColors > 0) and (6 + leftColors * 26) or 0
                local padRight = (rightColors > 0) and (6 + rightColors * 26) or 0
                bd.Position = UDim2.fromOffset(padLeft, 0)
                bd.Size = UDim2.new(1, -(padLeft + padRight), 1, 0)
                hit.Position = UDim2.fromOffset(padLeft, 0)
                hit.Size = UDim2.new(1, -(padLeft + padRight), 1, 0)

                local cpObj = { Instance = sw, Values = cpCfg }
                local function apply(c, a, fire)
                    col = c
                    cpCfg.CurrentValue = c
                    sw.BackgroundColor3 = c
                    if hasAlpha and a ~= nil then
                        alp = a
                        cpCfg.Transparency = a
                        sw.BackgroundTransparency = a
                    end
                    if fire and cpCfg.Callback then cpCfg.Callback(c, a) end
                end
                sw.MouseButton1Click:Connect(function()
                    openCp(sw, col, alp, hasAlpha, function(c, a) apply(c, a, true) end)
                end)
                function cpObj:Set(n)
                    if type(n) == "table" and typeof(n.CurrentValue) == "Color3" then
                        apply(n.CurrentValue, n.Transparency or n.Alpha, false)
                    end
                end
                return cpObj
            end
            local leftColors, rightColors = 0, 0
            function o:AddColorPicker(cpCfg, cpIdx)
                cpCfg = cpCfg or {}
                local side = (cpCfg.Side == "Right") and "Right" or "Left"
                local col = cpCfg.CurrentValue or Color3.fromRGB(255, 255, 255)
                local hasAlpha = (cpCfg.Transparency ~= nil or cpCfg.Alpha ~= nil)
                local alp = tonumber(cpCfg.Transparency or cpCfg.Alpha) or 0
                local holderPos, holderAnchor
                if side == "Right" then
                    local rx = -(4 + rightColors * 26)
                    rightColors += 1
                    holderAnchor = Vector2.new(1, 0.5)
                    holderPos = UDim2.new(1, rx, 0.5, 0)
                else
                    local lx = 4 + leftColors * 26
                    leftColors += 1
                    holderAnchor = Vector2.new(0, 0.5)
                    holderPos = UDim2.new(0, lx, 0.5, 0)
                end
                local holder = new("Frame", {
                    Name = "CP_" .. tostring(cpIdx or (leftColors + rightColors)),
                    AnchorPoint = holderAnchor,
                    Position = holderPos,
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = THEME.Elem,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 6,
                }, r)
                corner(holder, 5)
                if hasAlpha then
                    local c1 = Color3.fromRGB(190, 194, 204)
                    local c2 = Color3.fromRGB(125, 130, 140)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                end
                local sw = new("TextButton", {
                    Name = "SWATCH_" .. tostring(cpIdx or "CP"),
                    Text = "", AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = col,
                    BackgroundTransparency = hasAlpha and alp or 0,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, holder)
                corner(sw, 5)
                stroke(holder, THEME.StrokeHover, 1)

                local padLeft = (leftColors > 0) and (6 + leftColors * 26) or 0
                local padRight = (rightColors > 0) and (6 + rightColors * 26) or 0
                bd.Position = UDim2.fromOffset(padLeft, 0)
                bd.Size = UDim2.new(1, -(padLeft + padRight), 1, 0)
                hit.Position = UDim2.fromOffset(padLeft, 0)
                hit.Size = UDim2.new(1, -(padLeft + padRight), 1, 0)

                local cpObj = { Instance = sw, Values = cpCfg }
                local function apply(c, a, fire)
                    col = c
                    cpCfg.CurrentValue = c
                    sw.BackgroundColor3 = c
                    if hasAlpha and a ~= nil then
                        alp = a
                        cpCfg.Transparency = a
                        sw.BackgroundTransparency = a
                    end
                    if fire and cpCfg.Callback then cpCfg.Callback(c, a) end
                end
                sw.MouseButton1Click:Connect(function()
                    openCp(sw, col, alp, hasAlpha, function(c, a) apply(c, a, true) end)
                end)
                function cpObj:Set(n)
                    if type(n) == "table" and typeof(n.CurrentValue) == "Color3" then
                        apply(n.CurrentValue, n.Transparency or n.Alpha, false)
                    end
                end
                return cpObj
            end
            function o:Set(n)
                if type(n) == "table" and n.Name ~= nil then
                    ec.Name = n.Name
                    hl.Text = ico .. tostring(n.Name)
                end
            end
            return o
        end

        function Container:CreateToggle(ec, eidx)
            ec = ec or {}
            local styleMode = tonumber(ec.Style) or 2
            local val = not not ec.CurrentValue
            local r = makeRow(30, false, ec.Name)
            r.Name = "TOGGLE_" .. tostring(eidx or ec.Name)
            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 13, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 30)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "Toggle", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0)
            hl.Size = UDim2.new(1, -(tx + 54), 1, 0)

            local setVisual
            if styleMode == 1 then
                -- Official Starlight Checkbox (BackgroundTransparency 0.9 -> 0, AccentBrighter on hover, vector check icon)
                local box = new("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -4, 0.5, 0),
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BackgroundTransparency = 0.9,
                    BorderSizePixel = 0,
                }, r)
                corner(box, 6)
                local bStroke = stroke(box, Color3.new(1, 1, 1), 1.2, 0.35)
                local bGradMain = accentGrad(box, 45, false)
                local bGradBright = accentGrad(box, 45, true)
                bGradBright.Enabled = false
                accentGrad(bStroke, 45, true)
                local chkMark = new("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(13, 13),
                    Image = ICONS.Check,
                    ImageColor3 = Color3.new(1, 1, 1),
                    ImageTransparency = 1,
                }, box)
                local chkScale = new("UIScale", { Scale = 0.4 }, chkMark)
                local boxScale = new("UIScale", { Scale = 1 }, box)
                r.MouseEnter:Connect(function()
                    bGradMain.Enabled = false; bGradBright.Enabled = true
                end)
                r.MouseLeave:Connect(function()
                    bGradBright.Enabled = false; bGradMain.Enabled = true
                end)
                setVisual = function(instant)
                    local info = instant and TweenInfo.new(0) or TW_UI
                    tw(box, { BackgroundTransparency = val and 0 or 0.9 }, info)
                    tw(bStroke, { Transparency = val and 0.1 or 0.55 }, info)
                    tw(chkMark, { ImageTransparency = val and 0 or 1 }, info)
                    if instant then
                        chkScale.Scale = val and 1 or 0.4
                    else
                        tw(chkScale, { Scale = val and 1 or 0.4 }, val and TW_BACK or TW_FAST)
                        boxScale.Scale = 0.86
                        tw(boxScale, { Scale = 1 }, TW_BACK)
                    end
                end
            else
                -- Official Starlight Switch (pastel gradient fill + soft glow + stretch knob animation)
                local swGlow = new("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -2, 0.5, 0),
                    Size = UDim2.fromOffset(42, 24),
                    BackgroundColor3 = THEME.AccentSolid,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                }, r)
                corner(swGlow, 12)
                local sw = new("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -4, 0.5, 0),
                    Size = UDim2.fromOffset(38, 20),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                }, r)
                corner(sw, 10)
                local swStroke = stroke(sw, THEME.SubText, 1.2, 0.35)
                local swGrad = accentGrad(sw, 0, false)
                local swStrokeGrad = accentGrad(swStroke, 0, true)
                local knob = new("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundColor3 = THEME.SubText,
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0,
                }, sw)
                corner(knob, 7)
                setVisual = function(instant)
                    local info = instant and TweenInfo.new(0) or TW_UI
                    swGrad.Enabled = val
                    swStrokeGrad.Enabled = val
                    tw(sw, { BackgroundTransparency = val and 0 or 1, BackgroundColor3 = val and Color3.new(1, 1, 1) or THEME.SubText }, info)
                    tw(swStroke, { Color = val and Color3.new(1, 1, 1) or THEME.SubText, Transparency = val and 0.15 or 0.45 }, info)
                    tw(swGlow, { BackgroundTransparency = val and 0.82 or 1 }, info)
                    if not instant then
                        tw(knob, { Size = UDim2.fromOffset(19, 14) }, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
                        task.delay(0.09, function()
                            if knob and knob.Parent then
                                tw(knob, { Size = UDim2.fromOffset(14, 14) }, TW_BACK)
                            end
                        end)
                    end
                    tw(knob, {
                        Position = val and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                        BackgroundColor3 = val and Color3.new(1, 1, 1) or THEME.SubText,
                        BackgroundTransparency = val and 0 or 0.45,
                    }, info)
                end
            end
            setVisual(true)

            local onToggleSyncs = {}
            local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, r)
            local function setVal(v, fire)
                v = not not v
                if v == val then return end
                val = v
                ec.CurrentValue = v
                setVisual(false)
                for _, fn in ipairs(onToggleSyncs) do fn(v) end
                if fire and ec.Callback then ec.Callback(v) end
            end
            hit.MouseButton1Click:Connect(function() setVal(not val, true) end)

            local o = { Instance = r, Values = ec }
            local leftColors, rightColors = 0, 0
            function o:AddColorPicker(cpCfg, cpIdx)
                cpCfg = cpCfg or {}
                local side = (cpCfg.Side == "Right") and "Right" or "Left"
                local col = cpCfg.CurrentValue or Color3.fromRGB(255, 255, 255)
                local hasAlpha = (cpCfg.Transparency ~= nil or cpCfg.Alpha ~= nil)
                local alp = tonumber(cpCfg.Transparency or cpCfg.Alpha) or 0
                local holderPos, holderAnchor
                local swBase = (styleMode == 1) and 30 or 48
                if side == "Right" then
                    local rx = -(swBase + rightColors * 24)
                    rightColors += 1
                    holderAnchor = Vector2.new(1, 0.5)
                    holderPos = UDim2.new(1, rx, 0.5, 0)
                else
                    local lx = 4 + leftColors * 24
                    leftColors += 1
                    holderAnchor = Vector2.new(0, 0.5)
                    holderPos = UDim2.new(0, lx, 0.5, 0)
                end
                local holder = new("Frame", {
                    Name = "CP_" .. tostring(cpIdx or (leftColors + rightColors)),
                    AnchorPoint = holderAnchor,
                    Position = holderPos,
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundColor3 = THEME.Elem,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 6,
                }, r)
                corner(holder, 5)
                if hasAlpha then
                    local c1 = Color3.fromRGB(190, 194, 204)
                    local c2 = Color3.fromRGB(125, 130, 140)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                end
                local sw = new("TextButton", {
                    Name = "SWATCH_" .. tostring(cpIdx or "CP"),
                    Text = "", AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = col,
                    BackgroundTransparency = hasAlpha and alp or 0,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, holder)
                corner(sw, 5)
                stroke(holder, THEME.StrokeHover, 1)

                local newTx = tx + ((leftColors > 0) and (leftColors * 24 + 2) or 0)
                local rightPad = 54 + rightColors * 24
                hl.Position = UDim2.fromOffset(newTx, 0)
                hl.Size = UDim2.new(1, -(newTx + rightPad), 1, 0)
                hit.Position = UDim2.fromOffset(math.max(0, newTx - 2), 0)
                hit.Size = UDim2.new(1, -math.max(0, newTx - 2), 1, 0)

                local cpObj = { Instance = sw, Values = cpCfg }
                local function apply(c, a, fire)
                    col = c
                    cpCfg.CurrentValue = c
                    sw.BackgroundColor3 = c
                    if hasAlpha and a ~= nil then
                        alp = a
                        cpCfg.Transparency = a
                        sw.BackgroundTransparency = a
                    end
                    if fire and cpCfg.Callback then cpCfg.Callback(c, a) end
                end
                sw.MouseButton1Click:Connect(function()
                    openCp(sw, col, alp, hasAlpha, function(c, a) apply(c, a, true) end)
                end)
                function cpObj:Set(n)
                    if type(n) == "table" and typeof(n.CurrentValue) == "Color3" then
                        apply(n.CurrentValue, n.Transparency or n.Alpha, false)
                    end
                end
                return cpObj
            end
            local leftColors, rightColors = 0, 0
            function o:AddColorPicker(cpCfg, cpIdx)
                cpCfg = cpCfg or {}
                local side = (cpCfg.Side == "Right") and "Right" or "Left"
                local col = cpCfg.CurrentValue or Color3.fromRGB(255, 255, 255)
                local hasAlpha = (cpCfg.Transparency ~= nil or cpCfg.Alpha ~= nil)
                local alp = tonumber(cpCfg.Transparency or cpCfg.Alpha) or 0
                local holderPos, holderAnchor
                local swBase = (styleMode == 1) and 30 or 48
                if side == "Right" then
                    local rx = -(swBase + rightColors * 24)
                    rightColors += 1
                    holderAnchor = Vector2.new(1, 0.5)
                    holderPos = UDim2.new(1, rx, 0.5, 0)
                else
                    local lx = 4 + leftColors * 24
                    leftColors += 1
                    holderAnchor = Vector2.new(0, 0.5)
                    holderPos = UDim2.new(0, lx, 0.5, 0)
                end
                local holder = new("Frame", {
                    Name = "CP_" .. tostring(cpIdx or (leftColors + rightColors)),
                    AnchorPoint = holderAnchor,
                    Position = holderPos,
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundColor3 = THEME.Elem,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 6,
                }, r)
                corner(holder, 5)
                if hasAlpha then
                    local c1 = Color3.fromRGB(190, 194, 204)
                    local c2 = Color3.fromRGB(125, 130, 140)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = c2, BorderSizePixel = 0, ZIndex = 6 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 6 }, holder)
                end
                local sw = new("TextButton", {
                    Name = "SWATCH_" .. tostring(cpIdx or "CP"),
                    Text = "", AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = col,
                    BackgroundTransparency = hasAlpha and alp or 0,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, holder)
                corner(sw, 5)
                stroke(holder, THEME.StrokeHover, 1)

                local newTx = tx + ((leftColors > 0) and (leftColors * 24 + 2) or 0)
                local rightPad = 54 + rightColors * 24
                hl.Position = UDim2.fromOffset(newTx, 0)
                hl.Size = UDim2.new(1, -(newTx + rightPad), 1, 0)
                hit.Position = UDim2.fromOffset(math.max(0, newTx - 2), 0)
                hit.Size = UDim2.new(1, -math.max(0, newTx - 2), 1, 0)

                local cpObj = { Instance = sw, Values = cpCfg }
                local function apply(c, a, fire)
                    col = c
                    cpCfg.CurrentValue = c
                    sw.BackgroundColor3 = c
                    if hasAlpha and a ~= nil then
                        alp = a
                        cpCfg.Transparency = a
                        sw.BackgroundTransparency = a
                    end
                    if fire and cpCfg.Callback then cpCfg.Callback(c, a) end
                end
                sw.MouseButton1Click:Connect(function()
                    openCp(sw, col, alp, hasAlpha, function(c, a) apply(c, a, true) end)
                end)
                function cpObj:Set(n)
                    if type(n) == "table" and typeof(n.CurrentValue) == "Color3" then
                        apply(n.CurrentValue, n.Transparency or n.Alpha, false)
                    end
                end
                return cpObj
            end
            function o:_onStateChanged(fn)
                onToggleSyncs[#onToggleSyncs + 1] = fn
            end
            function o:GetValue()
                return val
            end
            function o:Set(n)
                if type(n) ~= "table" then return end
                if n.Name ~= nil then ec.Name = n.Name; hl.Text = tostring(n.Name) end
                if n.CurrentValue ~= nil then setVal(n.CurrentValue, false) end
            end
            return o
        end

        function Container:CreateCheckbox(ec, eidx)
            ec = ec or {}
            ec.Style = 1
            return self:CreateToggle(ec, eidx)
        end

        function Container:CreateSlider(ec, eidx)
            ec = ec or {}
            local rg = ec.Range or { 0, 100 }
            local mn, mx, inc = tonumber(rg[1]) or 0, tonumber(rg[2]) or 100, tonumber(ec.Increment) or 1
            local val = math.clamp(tonumber(ec.CurrentValue) or mn, mn, mx)
            local suffix = tostring(ec.Suffix or "")
            local r = makeRow(42, false, ec.Name)
            r.Name = "SLIDER_" .. tostring(eidx or ec.Name)

            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 22)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "Slider", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0); hl.Size = UDim2.new(1, -(tx + 92), 0, 22)

            local valWrap = new("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -4, 0, 2),
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
            }, r)
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 2),
            }, valWrap)
            local valBox = new("TextBox", {
                BackgroundTransparency = 1, Text = tostring(val), Font = FONT_BOLD, TextSize = 12,
                TextColor3 = THEME.Text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right,
                Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1,
            }, valWrap)
            local maxLbl = lbl(valWrap, suffix .. "/" .. tostring(mx), 12, THEME.DimText, FONT_REG, Enum.TextXAlignment.Left)
            maxLbl.Size = UDim2.fromOffset(0, 18); maxLbl.AutomaticSize = Enum.AutomaticSize.X; maxLbl.LayoutOrder = 2

            local trackBg = new("Frame", {
                BackgroundColor3 = THEME.ElemInset,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(6, 30),
                Size = UDim2.new(1, -12, 0, 5),
            }, r)
            corner(trackBg, 3)
            local fill = new("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Size = UDim2.fromScale(0, 1),
            }, trackBg)
            corner(fill, 3)
            accentGrad(fill, 0)
            local knobHalo = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = THEME.AccentSolid,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            }, fill)
            corner(knobHalo, 9)
            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromOffset(11, 11),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
            }, fill)
            corner(knob, 6)
            local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 22) }, r)
            hit.MouseEnter:Connect(function()
                tw(knob, { Size = UDim2.fromOffset(14, 14) }, TW_BACK)
                tw(knobHalo, { BackgroundTransparency = 0.78 }, TW_FAST)
            end)
            hit.MouseLeave:Connect(function()
                tw(knob, { Size = UDim2.fromOffset(11, 11) }, TW_BACK)
                tw(knobHalo, { BackgroundTransparency = 1 }, TW_FAST)
            end)

            local function snap(n)
                local s = mn + math.floor((n - mn) / inc + 0.5) * inc
                if inc < 1 then s = math.floor(s * 1000 + 0.5) / 1000 end
                return math.clamp(s, mn, mx)
            end
            local function paint(smooth)
                local a = (mx > mn) and math.clamp((val - mn) / (mx - mn), 0, 1) or 0
                if smooth then tw(fill, { Size = UDim2.fromScale(a, 1) }, TW_UI) else fill.Size = UDim2.fromScale(a, 1) end
                valBox.Text = tostring(val)
            end
            paint(false)

            local function setVal(n, fire, smooth)
                local v = snap(n)
                if math.abs(v - val) < 1e-6 then paint(false); return end
                val = v
                ec.CurrentValue = v
                paint(smooth)
                if fire and ec.Callback then ec.Callback(v) end
            end
            local function fromPos(pos)
                local a, s = trackBg.AbsolutePosition, trackBg.AbsoluteSize
                if s.X <= 0 then return end
                setVal(mn + math.clamp((pos.X - a.X) / s.X, 0, 1) * (mx - mn), true, false)
            end
            hit.InputBegan:Connect(function(inp) if isPointerDown(inp) then setColsScroll(false); fromPos(inp.Position); activeMove = fromPos end end)
            valBox.FocusLost:Connect(function()
                local n = tonumber(valBox.Text)
                if n then setVal(n, true, true) else paint(false) end
            end)

            local o = { Instance = r, Values = ec }
            function o:Set(n)
                if type(n) ~= "table" then return end
                if n.Name ~= nil then ec.Name = n.Name; hl.Text = tostring(n.Name) end
                if n.CurrentValue ~= nil then local x = tonumber(n.CurrentValue); if x then setVal(x, false, true) end end
            end
            return o
        end

        function Container:CreateInput(ec, eidx)
            ec = ec or {}
            local r = makeRow(34, false, ec.Name)
            r.Name = "INPUT_" .. tostring(eidx or ec.Name)
            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 34)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "Input", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0); hl.Size = UDim2.new(1, -(tx + 124), 1, 0)

            local boxWrap = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -4, 0.5, 0),
                Size = UDim2.fromOffset(118, 26),
                BackgroundColor3 = THEME.Elem,
                BorderSizePixel = 0,
            }, r)
            corner(boxWrap, 5)
            local bStroke = stroke(boxWrap, THEME.Stroke, 1)
            local tb = new("TextBox", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(1, -16, 1, 0),
                Font = FONT_MED,
                TextSize = 12,
                TextColor3 = THEME.Text,
                PlaceholderColor3 = THEME.DimText,
                PlaceholderText = tostring(ec.PlaceholderText or "Placeholder Text"),
                Text = tostring(ec.CurrentValue or ""),
                TextXAlignment = Enum.TextXAlignment.Right,
                ClearTextOnFocus = not not ec.RemoveTextOnFocus,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, boxWrap)
            tb.Focused:Connect(function() tw(bStroke, { Color = THEME.AccentSolid }, TW_FAST) end)
            if not ec.Enter then
                tb:GetPropertyChangedSignal("Text"):Connect(function()
                    ec.CurrentValue = tb.Text
                    if ec.Callback then ec.Callback(tb.Text) end
                end)
            end
            tb.FocusLost:Connect(function(ent)
                tw(bStroke, { Color = THEME.Stroke }, TW_FAST)
                if not ec.Enter or ent then
                    ec.CurrentValue = tb.Text
                    if ec.Callback then ec.Callback(tb.Text) end
                end
                if ec.RemoveTextAfterFocusLost then tb.Text = "" end
            end)
            local o = { Instance = r, Values = ec }
            function o:Set(n)
                if type(n) ~= "table" then return end
                if n.Name ~= nil then ec.Name = n.Name; hl.Text = tostring(n.Name) end
                if n.CurrentValue ~= nil then ec.CurrentValue = tostring(n.CurrentValue); tb.Text = ec.CurrentValue end
            end
            return o
        end

        function Container:CreateLabel(ec, eidx)
            ec = ec or {}
            local r = makeRow(28, false, ec.Name)
            r.Name = "LBL_" .. tostring(eidx or ec.Name)
            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 28)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0); hl.Size = UDim2.new(1, -(tx + 8), 1, 0)

            local o = { Instance = r, Values = ec }
            function o:Set(n)
                if type(n) == "table" and n.Name ~= nil then
                    ec.Name = n.Name
                    hl.Text = tostring(n.Name)
                end
            end
            local lblLeftColors, lblRightColors = 0, 0
            function o:AddColorPicker(cpCfg, cpIdx)
                cpCfg = cpCfg or {}
                local side = (cpCfg.Side == "Left") and "Left" or "Right"
                local hasAlpha = (cpCfg.Transparency ~= nil) or (cpCfg.Alpha ~= nil)
                local col = typeof(cpCfg.CurrentValue) == "Color3" and cpCfg.CurrentValue or Color3.fromRGB(255, 100, 210)
                local alp = tonumber(cpCfg.Transparency or cpCfg.Alpha) or 0
                local holderPos, holderAnchor
                if side == "Left" then
                    local lx = 4 + lblLeftColors * 26
                    lblLeftColors += 1
                    holderAnchor = Vector2.new(0, 0.5)
                    holderPos = UDim2.new(0, lx, 0.5, 0)
                else
                    local rx = -(4 + lblRightColors * 26)
                    lblRightColors += 1
                    holderAnchor = Vector2.new(1, 0.5)
                    holderPos = UDim2.new(1, rx, 0.5, 0)
                end
                local newTx = tx + ((lblLeftColors > 0) and (lblLeftColors * 26 + 2) or 0)
                local rightPad = 8 + lblRightColors * 26
                hl.Position = UDim2.fromOffset(newTx, 0)
                hl.Size = UDim2.new(1, -(newTx + rightPad), 1, 0)

                local holder = new("Frame", {
                    AnchorPoint = holderAnchor,
                    Position = holderPos,
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = Color3.fromRGB(115, 120, 132),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                }, r)
                corner(holder, 5)
                if hasAlpha then
                    local c1 = Color3.fromRGB(190, 194, 204)
                    local c2 = Color3.fromRGB(125, 130, 140)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0), BackgroundColor3 = c1, BorderSizePixel = 0 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = c2, BorderSizePixel = 0 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = c2, BorderSizePixel = 0 }, holder)
                    new("Frame", { Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = c1, BorderSizePixel = 0 }, holder)
                end
                local sw = new("TextButton", {
                    Name = "SWATCH_" .. tostring(cpIdx or "CP"),
                    Text = "", AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = col,
                    BackgroundTransparency = hasAlpha and alp or 0,
                    BorderSizePixel = 0,
                    ZIndex = 2,
                }, holder)
                corner(sw, 5)
                stroke(holder, THEME.StrokeHover, 1)

                local cpObj = { Instance = sw, Values = cpCfg }
                local function apply(c, a, fire)
                    col = c
                    cpCfg.CurrentValue = c
                    sw.BackgroundColor3 = c
                    if hasAlpha and a ~= nil then
                        alp = a
                        cpCfg.Transparency = a
                        sw.BackgroundTransparency = a
                    end
                    if fire and cpCfg.Callback then cpCfg.Callback(c, a) end
                end
                sw.MouseButton1Click:Connect(function()
                    openCp(sw, col, alp, hasAlpha, function(c, a) apply(c, a, true) end)
                end)
                function cpObj:Set(n)
                    if type(n) == "table" and typeof(n.CurrentValue) == "Color3" then
                        apply(n.CurrentValue, n.Transparency or n.Alpha, false)
                    end
                end
                return cpObj
            end

            function o:AddDropdown(dc)
                dc = dc or {}
                local opts = dc.Options or {}
                local multi = not not dc.MultipleOptions
                local cur = {}
                if type(dc.CurrentOption) == "table" then
                    for _, v in ipairs(dc.CurrentOption) do cur[#cur + 1] = v end
                elseif dc.CurrentOption ~= nil then
                    cur[1] = dc.CurrentOption
                end
                hl.Size = UDim2.new(1, -158, 1, 0)
                local dd = new("TextButton", {
                    Text = "", AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
                    Size = UDim2.fromOffset(128, 24), BackgroundColor3 = THEME.ElemInset, BorderSizePixel = 0,
                }, r)
                corner(dd, 6)
                local st = stroke(dd, THEME.Stroke, 1, 0.72)
                local dh = lbl(dd, "", 12, THEME.Text, FONT_MED)
                dh.Position = UDim2.fromOffset(9, 0); dh.Size = UDim2.new(1, -26, 1, 0)
                local arr = new("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -6, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    Image = ICONS.Dropdown,
                    ImageRectOffset = Vector2.new(324, 524),
                    ImageRectSize = Vector2.new(36, 36),
                    ImageColor3 = THEME.SubText,
                }, dd)

                local function head() dh.Text = (#cur == 0) and tostring(dc.Placeholder or "--") or table.concat(cur, ", ") end
                head()
                dd.MouseEnter:Connect(function() tw(st, { Transparency = 0.4 }, TW_FAST); tw(arr, { ImageColor3 = THEME.Text }, TW_FAST) end)
                dd.MouseLeave:Connect(function() tw(st, { Transparency = 0.72 }, TW_FAST); tw(arr, { ImageColor3 = THEME.SubText }, TW_FAST) end)
                ddPop:GetPropertyChangedSignal("Visible"):Connect(function()
                    local isOpen = ddPop.Visible and ddOwner == dd
                    tw(arr, { Rotation = isOpen and 180 or 0 }, TW_UI)
                end)
                dd.MouseButton1Click:Connect(function()
                    if ddPop.Visible and ddOwner == dd then closeDd(false); return end
                    cpPop.Visible = false
                    ddOwner = dd
                    for _, c in ipairs(ddPop:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    for n, opt in ipairs(opts) do
                        local on = table.find(cur, opt) ~= nil
                        local b = new("TextButton", {
                            Text = "  " .. tostring(opt), AutoButtonColor = false,
                            Font = FONT_MED, TextSize = 12,
                            TextColor3 = on and THEME.Text or THEME.SubText,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            BackgroundColor3 = THEME.ElemHover,
                            BackgroundTransparency = on and 0.2 or 1,
                            BorderSizePixel = 0,
                            Size = UDim2.new(1, 0, 0, 26),
                            LayoutOrder = n, ZIndex = 121,
                        }, ddPop)
                        corner(b, 4)
                        b.MouseButton1Click:Connect(function()
                            if multi then
                                local f = table.find(cur, opt)
                                if f then table.remove(cur, f) else cur[#cur + 1] = opt end
                                local nowOn = table.find(cur, opt) ~= nil
                                tw(b, { BackgroundTransparency = nowOn and 0.2 or 1, TextColor3 = nowOn and THEME.Text or THEME.SubText }, TW_FAST)
                            else
                                cur = { opt }
                                closeDd(false)
                            end
                            dc.CurrentOption = cur
                            head()
                            if dc.Callback then dc.Callback(cur) end
                        end)
                    end
                    local h = math.clamp(#opts * 28 + 8, 36, 175)
                    local a, s = dd.AbsolutePosition, dd.AbsoluteSize
                    local vp = getViewport()
                    local w = math.max(132, math.ceil(s.X))
                    local py = a.Y + s.Y + 4
                    if py + h > vp.Y - 8 then py = math.max(8, a.Y - h - 4) end
                    ddPop.Position = UDim2.fromOffset(math.clamp(a.X, 8, math.max(8, vp.X - w - 8)), py)
                    ddPop.Size = UDim2.fromOffset(w, 0)
                    ddPop.Visible = true
                    tw(ddPop, { Size = UDim2.fromOffset(w, h) }, TW_UI)
                end)
                local d = { Instance = dd, Values = dc }
                function d:Refresh(newOpts)
                    opts = type(newOpts) == "table" and newOpts or {}
                    dc.Options = opts
                end
                function d:Set(n)
                    if type(n) ~= "table" then return end
                    if type(n.Options) == "table" then opts = n.Options; dc.Options = opts end
                    if n.CurrentOption ~= nil then
                        cur = {}
                        if type(n.CurrentOption) == "table" then for _, v in ipairs(n.CurrentOption) do cur[#cur + 1] = v end else cur[1] = n.CurrentOption end
                        dc.CurrentOption = cur
                    end
                    head()
                    if ddOwner == dd then closeDd(true) end
                end
                return d
            end
            return o
        end

        function Container:CreateColorPicker(ec, eidx)
            ec = ec or {}
            local l = self:CreateLabel({ Name = ec.Name or "Color Picker", IconChar = ec.IconChar }, eidx)
            return l:AddColorPicker(ec, eidx)
        end

        function Container:CreateKeybind(ec, eidx)
            ec = ec or {}
            local keyName = tostring(ec.CurrentKeybind or ec.CurrentValue or "None")
            if keyName == "" then keyName = "None" end
            local modeName = tostring(ec.Mode or "Toggle")
            local hideMob = (isTouch and ec.HideOnMobile ~= false)
            local r = makeRow(30, false, ec.Name, hideMob)
            r.Name = "KEYBIND_" .. tostring(eidx or ec.Name)
            if hideMob then
                r.Visible = false
            end

            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 30)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "Keybind", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0)
            hl.Size = UDim2.new(1, -(tx + (ec.IsMenuKey and 78 or 108)), 1, 0)

            local modeBtn = nil
            if not ec.IsMenuKey then
                modeBtn = new("TextButton", {
                    Text = modeName:sub(1, 1),
                    Font = FONT_BOLD,
                    TextSize = 11,
                    TextColor3 = THEME.SubText,
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -78, 0.5, 0),
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = THEME.Elem,
                    BorderSizePixel = 0,
                }, r)
                corner(modeBtn, 5)
                stroke(modeBtn, THEME.Stroke, 1)
            end

            local pill = new("TextButton", {
                Text = keyName,
                Font = FONT_BOLD,
                TextSize = 11,
                TextColor3 = THEME.Text,
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -4, 0.5, 0),
                Size = UDim2.fromOffset(70, 22),
                BackgroundColor3 = THEME.Elem,
                BorderSizePixel = 0,
            }, r)
            corner(pill, 5)
            local pStroke = stroke(pill, THEME.Stroke, 1)

            local hudLbl = lbl(kbList, "", 11, THEME.SubText, FONT_MED)
            hudLbl.Size = UDim2.new(1, 0, 0, 16)
            hudLbl.Visible = false
            hudLbl.ZIndex = 67

            local linkedToggle = ec.LinkedToggle
            local entry
            entry = {
                name = tostring(ec.Name or "Keybind"),
                key = keyName,
                mode = modeName,
                state = (modeName == "Always"),
                isMenuKey = not not ec.IsMenuKey,
                hudLbl = hudLbl,
                syncVisual = function() end,
                onTrigger = function(st, k)
                    if linkedToggle and linkedToggle.Set then
                        linkedToggle:Set({ CurrentValue = st })
                        if linkedToggle.Values and linkedToggle.Values.Callback then
                            linkedToggle.Values.Callback(st)
                        end
                    end
                    if ec.Callback then ec.Callback(st, k) end
                end,
            }
            if linkedToggle and linkedToggle._onStateChanged then
                linkedToggle._onStateChanged(function(v)
                    if entry.state ~= v then
                        entry.state = v
                        entry.syncVisual()
                        refreshKeybindMenu()
                    end
                end)
            end
            entry.syncVisual = function()
                tw(pStroke, { Color = entry.state and THEME.AccentSolid or THEME.Stroke }, TW_FAST)
            end
            entry.syncVisual()
            boundKeybinds[#boundKeybinds + 1] = entry
            refreshKeybindMenu()

            if modeBtn then
                local modes = { "Toggle", "Hold", "Always" }
                modeBtn.MouseButton1Click:Connect(function()
                    local idxM = table.find(modes, entry.mode) or 1
                    entry.mode = modes[(idxM % #modes) + 1]
                    ec.Mode = entry.mode
                    modeBtn.Text = entry.mode:sub(1, 1)
                    local nextState = (entry.mode == "Always")
                    if entry.state ~= nextState then
                        entry.state = nextState
                        entry.syncVisual()
                        entry.onTrigger(entry.state, entry.key)
                    end
                    refreshKeybindMenu()
                end)
            end

            local function setKey(newK, fire)
                if newK == nil then
                    pill.Text = entry.key
                    tw(pStroke, { Color = THEME.Stroke }, TW_FAST)
                    tw(pill, { BackgroundColor3 = THEME.Elem }, TW_FAST)
                    return
                end
                newK = tostring(newK)
                if newK == "" then newK = "None" end
                entry.key = newK
                ec.CurrentKeybind = newK
                pill.Text = newK
                tw(pStroke, { Color = THEME.Stroke }, TW_FAST)
                tw(pill, { BackgroundColor3 = THEME.Elem }, TW_FAST)
                refreshKeybindMenu()
                if fire and ec.ChangedCallback then ec.ChangedCallback(newK) end
            end

            pill.MouseButton1Click:Connect(function()
                pill.Text = "..."
                tw(pStroke, { Color = THEME.AccentSolid }, TW_FAST)
                tw(pill, { BackgroundColor3 = THEME.ElemHover }, TW_FAST)
                task.defer(function()
                    activeKeyPicker = function(picked)
                        setKey(picked, true)
                    end
                end)
            end)

            local o = { Instance = r, Values = ec }
            function o:GetState() return entry.state end
            function o:Set(n)
                if type(n) == "table" then
                    if n.Name ~= nil then ec.Name = n.Name; entry.name = tostring(n.Name); hl.Text = entry.name end
                    if n.Mode ~= nil then entry.mode = tostring(n.Mode); if modeBtn then modeBtn.Text = entry.mode:sub(1, 1) end end
                    if n.CurrentKeybind ~= nil or n.CurrentValue ~= nil then
                        setKey(n.CurrentKeybind or n.CurrentValue, false)
                    end
                elseif type(n) == "string" then
                    setKey(n, false)
                end
                refreshKeybindMenu()
            end
            return o
        end

        function Container:CreateParagraph(ec, eidx)
            ec = ec or {}
            local r = makeRow(0, true, ec.Name)
            r.Name = "PARA_" .. tostring(eidx or ec.Name)
            new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, r)
            local tx = 8
            if ec.IconChar then
                local il = lbl(r, ec.IconChar, 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
                il.Position = UDim2.fromOffset(4, 0); il.Size = UDim2.fromOffset(18, 20)
                tx = 26
            end
            local hl = lbl(r, ec.Name or "Paragraph", 13, THEME.Text, FONT_MED)
            hl.Position = UDim2.fromOffset(tx, 0); hl.Size = UDim2.new(1, -(tx + 8), 0, 20)
            local bodyTxt = new("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(tx, 20),
                Size = UDim2.new(1, -(tx + 8), 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextWrapped = true,
                Text = tostring(ec.Content or ""),
                Font = FONT_REG,
                TextSize = 12,
                TextColor3 = THEME.SubText,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            }, r)
            local o = { Instance = r, Values = ec }
            function o:Set(n)
                if type(n) ~= "table" then return end
                if n.Name ~= nil then ec.Name = n.Name; hl.Text = tostring(n.Name) end
                if n.Content ~= nil then ec.Content = n.Content; bodyTxt.Text = tostring(n.Content) end
            end
            return o
        end

        function Container:CreateDivider()
            local r = makeRow(10)
            new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = THEME.Stroke,
                BackgroundTransparency = 0.8,
                BorderSizePixel = 0,
            }, r)
            return { Instance = r }
        end

        return Container
    end

    -- Tabs management (2-Tier: Top Main Categories + Second Row Sub-Tabs)
    local allTabPages = {}
    local allSections = {}
    local activeSection = nil
    local secOrd = 0

    local function syncMainTabWidths()
        local cnt = #allSections
        if cnt == 0 then return end
        local gap = 4 * (cnt - 1)
        for _, s in ipairs(allSections) do
            s.btn.Size = UDim2.new(1 / cnt, -math.ceil(gap / cnt), 1, 0)
        end
    end

    local function syncSubTabWidths(secObj)
        local list = secObj and secObj.tabs or {}
        local cnt = #list
        local showSub = (cnt > 1)
        subTabBar.Visible = showSub
        sidebar.Size = UDim2.new(1, 0, 0, showSub and 72 or 38)
        pagesHolder.Position = UDim2.fromOffset(8, showSub and 122 or 88)
        pagesHolder.Size = UDim2.new(1, -16, 1, showSub and -168 or -134)
        for _, s in ipairs(allSections) do
            for _, t in ipairs(s.tabs) do
                t.btn.Visible = (s == secObj) and showSub
            end
        end
        if showSub then
            local availW = math.max(300, (mainWrap.AbsoluteSize.X > 0 and mainWrap.AbsoluteSize.X or baseW) - 20)
            local perW = math.max(76, math.floor((availW - 4 * (cnt - 1)) / cnt))
            for _, t in ipairs(list) do
                t.btn.Size = UDim2.fromOffset(perW, 24)
            end
        end
    end

    -- Sliding active pill inside SegmentTrack (glides smoothly across main tabs)
    local mainActivePill = new("Frame", {
        Name = "ActivePill",
        BackgroundColor3 = THEME.Group,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.new(0.2, -6, 1, -6),
        ZIndex = 1,
    }, mainTabTrack)
    corner(mainActivePill, 6)
    local pillStroke = stroke(mainActivePill, Color3.new(1, 1, 1), 1, 0.55)
    accentGrad(pillStroke, 0, true)
    local pillGlow = new("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
    }, mainActivePill)
    corner(pillGlow, 6)
    accentGrad(pillGlow, 0, false)
    mainTabList.ZIndex = 2

    local function syncActivePill(secObj, instant)
        local cnt = #allSections
        if cnt == 0 or not secObj then return end
        local idx = table.find(allSections, secObj) or 1
        local targetPos = UDim2.new((idx - 1) / cnt, 3, 0, 3)
        local targetSize = UDim2.new(1 / cnt, -6, 1, -6)
        if instant then
            mainActivePill.Position = targetPos
            mainActivePill.Size = targetSize
        else
            tw(mainActivePill, { Position = targetPos, Size = targetSize }, TW_UI)
        end
    end

    local function selectSection(secObj)
        if not secObj then return end
        activeSection = secObj
        syncActivePill(secObj, false)
        for _, s in ipairs(allSections) do
            local on = (s == secObj)
            tw(s.txt, { TextColor3 = on and THEME.Text or THEME.SubText }, TW_UI)
            if s.txtGrad then s.txtGrad.Enabled = on end
        end
        syncSubTabWidths(secObj)
        if secObj.lastTab then
            selectTab(secObj.lastTab)
        elseif secObj.tabs[1] then
            selectTab(secObj.tabs[1])
        end
    end

    mainWrap:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if activeSection then
            syncSubTabWidths(activeSection)
            syncActivePill(activeSection, true)
        end
    end)

    function Window:CreateTabSection(secName, showHeader)
        secOrd += 1
        local dispName = tostring((secName and secName ~= "") and secName or "Home")
        local mBtn = new("TextButton", {
            Name = "MAIN_TAB_" .. dispName,
            Text = "", AutoButtonColor = false,
            Size = UDim2.new(0.2, -3, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
            LayoutOrder = secOrd,
        }, mainTabList)
        local mTxt = lbl(mBtn, dispName, 12, THEME.SubText, FONT_BOLD, Enum.TextXAlignment.Center)
        mTxt.Size = UDim2.fromScale(1, 1)
        mTxt.ZIndex = 4
        local mTxtGrad = accentGrad(mTxt, 0, true)
        mTxtGrad.Enabled = false

        local secObj = { name = dispName, btn = mBtn, txt = mTxt, txtGrad = mTxtGrad, tabs = {}, lastTab = nil }
        allSections[#allSections + 1] = secObj
        syncMainTabWidths()
        if activeSection then syncActivePill(activeSection, true) end

        mBtn.MouseButton1Click:Connect(function() selectSection(secObj) end)
        mBtn.MouseEnter:Connect(function()
            if activeSection ~= secObj then tw(mTxt, { TextColor3 = THEME.Text }, TW_FAST) end
        end)
        mBtn.MouseLeave:Connect(function()
            if activeSection ~= secObj then tw(mTxt, { TextColor3 = THEME.SubText }, TW_FAST) end
        end)

        local TS = { Instance = mBtn }
        local subOrd = 0
        function TS:CreateTab(tCfg, tIdx)
            tCfg = tCfg or {}
            local cols = tonumber(tCfg.Columns) or 2
            subOrd += 1
            local btn = new("TextButton", {
                Name = "TAB_" .. tostring(tIdx or tCfg.Name),
                Text = "", AutoButtonColor = false,
                Size = UDim2.fromOffset(88, 24),
                BackgroundColor3 = THEME.ElemHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = subOrd,
                Visible = false,
            }, navScroll)
            corner(btn, 6)

            local txt = lbl(btn, tCfg.Name or "Tab", 12, THEME.SubText, FONT_MED, Enum.TextXAlignment.Center)
            txt.Size = UDim2.new(1, -8, 1, 0)
            txt.Position = UDim2.fromOffset(4, 0)
            local txtGrad = accentGrad(txt, 0, true)
            txtGrad.Enabled = false

            local bar = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, 0),
                Size = UDim2.new(0, 0, 0, 2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            }, btn)
            corner(bar, 2)
            accentGrad(bar, 0)

            local page = new("Frame", {
                Name = "PAGE_" .. tostring(tIdx or tCfg.Name),
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
            }, pagesHolder)

            local colFrames = {}
            for c = 1, cols do
                local sf = new("ScrollingFrame", {
                    Name = "Col_" .. c,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = THEME.StrokeHover,
                    Position = UDim2.new((c - 1) / cols, (c == 1) and 0 or 4, 0, 0),
                    Size = UDim2.new(1 / cols, (cols == 1) and 0 or -4, 1, 0),
                    CanvasSize = UDim2.new(),
                }, page)
                local cl = new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
                new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 4) }, sf)
                cl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    sf.CanvasSize = UDim2.fromOffset(0, cl.AbsoluteContentSize.Y + 12)
                end)
                colFrames[c] = sf
                allCols[#allCols + 1] = sf
            end

            local T = { Active = false, btn = btn, bar = bar, txt = txt, txtGrad = txtGrad, ic = nil, page = page, section = secObj, Instances = { Button = btn, Page = page } }
            allTabs[#allTabs + 1] = T
            allTabPages[#allTabPages + 1] = page
            secObj.tabs[#secObj.tabs + 1] = T

            btn.MouseButton1Click:Connect(function()
                secObj.lastTab = T
                selectTab(T)
            end)
            btn.MouseEnter:Connect(function()
                if not T.Active then tw(txt, { TextColor3 = THEME.Text }, TW_FAST) end
            end)
            btn.MouseLeave:Connect(function()
                if not T.Active then tw(txt, { TextColor3 = THEME.SubText }, TW_FAST) end
            end)
            if not activeSection then
                selectSection(secObj)
            elseif activeSection == secObj then
                syncSubTabWidths(secObj)
            end

            local gbOrd = 0
            function T:CreateGroupbox(gbCfg, gbIdx)
                gbCfg = gbCfg or {}
                gbOrd += 1
                local col = colFrames[math.clamp(tonumber(gbCfg.Column) or 1, 1, cols)]
                local gb = new("Frame", {
                    Name = "GB_" .. tostring(gbIdx or gbCfg.Name),
                    BackgroundColor3 = THEME.Group,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, -2, 0, 42),
                    ClipsDescendants = true,
                    LayoutOrder = gbOrd,
                }, col)
                corner(gb, 10)
                stroke(gb, THEME.Stroke, 1)

                local hdrBg = new("Frame", {
                    BackgroundColor3 = THEME.GroupHeader,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 30),
                }, gb)
                local hdrAccent = new("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 10, 0.5, 0),
                    Size = UDim2.fromOffset(2, 12),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                }, hdrBg)
                corner(hdrAccent, 2)
                accentGrad(hdrAccent, 90)

                local gbTitle = (gbCfg.IconChar and (tostring(gbCfg.IconChar) .. "  ") or "") .. string.upper(tostring(gbCfg.Name or ""))
                local hdr = lbl(hdrBg, gbTitle, 11, THEME.Text, FONT_BOLD)
                hdr.Position = UDim2.fromOffset(18, 0)
                hdr.Size = UDim2.new(1, -26, 1, 0)
                new("Frame", {
                    BackgroundColor3 = THEME.Stroke,
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, 30),
                    Size = UDim2.new(1, 0, 0, 1),
                }, gb)

                local body = new("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(8, 35),
                    Size = UDim2.new(1, -16, 0, 0),
                }, gb)
                local bl = new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, body)
                local lastH = -1
                bl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    local h = math.floor(bl.AbsoluteContentSize.Y)
                    if h == lastH then return end
                    lastH = h
                    body.Size = UDim2.new(1, -16, 0, h)
                    gb.Size = UDim2.new(1, -2, 0, h + 42)
                end)

                local eOrd = 0
                local box = attachElements(body, function() eOrd += 1; return eOrd end)
                box.Instance = gb
                return box
            end

            function T:CreateTabbox(tbCfg, tbIdx)
                tbCfg = tbCfg or {}
                gbOrd += 1
                local styleMode = tonumber(tbCfg.Style) or 1
                local col = colFrames[math.clamp(tonumber(tbCfg.Column) or 1, 1, cols)]
                local wrap = new("Frame", {
                    Name = "TABBOX_" .. tostring(tbIdx or "Tabbox"),
                    BackgroundColor3 = THEME.Group,
                    BackgroundTransparency = (styleMode == 2) and 0 or 1,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, -2, 0, 44),
                    LayoutOrder = gbOrd,
                }, col)
                if styleMode == 2 then
                    corner(wrap, 8)
                    stroke(wrap, THEME.Stroke, 1)
                end

                local bar = new("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset((styleMode == 2) and 8 or 0, (styleMode == 2) and 8 or 0),
                    Size = UDim2.new(1, (styleMode == 2) and -16 or 0, 0, 26),
                }, wrap)
                new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)

                local contentHolder = new("Frame", {
                    BackgroundColor3 = THEME.Group,
                    BackgroundTransparency = (styleMode == 1) and 0 or 1,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset((styleMode == 2) and 8 or 0, (styleMode == 2) and 40 or 32),
                    Size = UDim2.new(1, (styleMode == 2) and -16 or 0, 0, 14),
                }, wrap)
                if styleMode == 1 then
                    corner(contentHolder, 6)
                    stroke(contentHolder, THEME.Stroke, 1)
                end

                local subTabs = {}
                local curSub = nil
                local function syncTabboxSize()
                    local ch = 14
                    if curSub and curSub.layout then
                        ch = math.max(14, math.floor(curSub.layout.AbsoluteContentSize.Y + 12))
                    end
                    contentHolder.Size = UDim2.new(1, (styleMode == 2) and -16 or 0, 0, ch)
                    wrap.Size = UDim2.new(1, -4, 0, ((styleMode == 2) and 48 or 34) + ch)
                end

                local function selectSub(st)
                    curSub = st
                    for _, s in ipairs(subTabs) do
                        local on = (s == st)
                        s.body.Visible = on
                        tw(s.btn, { BackgroundTransparency = on and 0 or 1 }, TW_FAST)
                        tw(s.lbl, { TextColor3 = on and THEME.Text or THEME.SubText }, TW_FAST)
                        if s.stroke then tw(s.stroke, { Transparency = on and 0 or 1 }, TW_FAST) end
                    end
                    syncTabboxSize()
                end

                local TB = { Instance = wrap }
                local sOrd = 0
                function TB:CreateTab(sCfg)
                    sCfg = sCfg or {}
                    sOrd += 1
                    local nameStr = string.upper(tostring(sCfg.Name or "TAB"))
                    local icoStr = sCfg.IconChar and (sCfg.IconChar .. "  ") or ""
                    local bw = math.max(76, #nameStr * 7 + (#icoStr > 0 and 28 or 18))

                    local sb = new("TextButton", {
                        Text = "", AutoButtonColor = false,
                        Size = UDim2.fromOffset(bw, 26),
                        BackgroundColor3 = Color3.fromRGB(38, 42, 52),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        LayoutOrder = sOrd,
                    }, bar)
                    corner(sb, 5)
                    local sStroke = stroke(sb, THEME.StrokeHover, 1)
                    sStroke.Transparency = 1
                    local sLbl = lbl(sb, icoStr .. nameStr, 11, THEME.SubText, FONT_BOLD, Enum.TextXAlignment.Center)
                    sLbl.Size = UDim2.fromScale(1, 1)

                    local sBody = new("Frame", {
                        BackgroundTransparency = 1,
                        Position = UDim2.fromOffset(6, 6),
                        Size = UDim2.new(1, -12, 0, 0),
                        Visible = false,
                    }, contentHolder)
                    local sLay = new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sBody)
                    sLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                        if curSub and curSub.body == sBody then syncTabboxSize() end
                    end)

                    local st = { btn = sb, lbl = sLbl, stroke = sStroke, body = sBody, layout = sLay }
                    subTabs[#subTabs + 1] = st
                    sb.MouseButton1Click:Connect(function() selectSub(st) end)
                    if #subTabs == 1 then selectSub(st) end

                    local eOrd = 0
                    return attachElements(sBody, function() eOrd += 1; return eOrd end)
                end

                return TB
            end

            return T
        end

        return TS
    end

    -- Built-in Home Tab (Image 3 layout)
    function Window:CreateHomeTab(hCfg)
        hCfg = hCfg or {}
        local homeSec = Window:CreateTabSection(hCfg.Name or "Home", true)
        local homeTab = homeSec:CreateTab({ Name = hCfg.Name or "Home", Columns = 1, IconChar = "⌂" }, "HomeTab")
        local page = homeTab.Instances.Page
        local col1 = page:FindFirstChild("Col_1")
        if not col1 then return homeTab end
        for _, ch in ipairs(col1:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end

        -- Top Banner: Avatar + Welcome card
        local banner = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 58), LayoutOrder = 1 }, col1)
        local av = new("ImageLabel", { BackgroundColor3 = THEME.Group, BorderSizePixel = 0, Size = UDim2.fromOffset(56, 56), Image = "" }, banner)
        corner(av, 8); stroke(av, THEME.Stroke, 1)
        task.spawn(function()
            local ok, u = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
            if ok and u and av.Parent then av.Image = u end
        end)
        local wCard = new("Frame", { BackgroundColor3 = THEME.Group, BorderSizePixel = 0, Position = UDim2.fromOffset(64, 0), Size = UDim2.new(1, -64, 0, 56) }, banner)
        corner(wCard, 8); stroke(wCard, THEME.Stroke, 1)
        local wTitle = lbl(wCard, "Hello, " .. LP.DisplayName, 16, THEME.Text, FONT_BOLD)
        wTitle.Position = UDim2.fromOffset(14, 8); wTitle.Size = UDim2.new(1, -24, 0, 22)
        local execName = (type(identifyexecutor) == "function" and select(1, pcall(identifyexecutor)) and identifyexecutor()) or "Executor"
        local wSub = lbl(wCard, LP.Name .. " - " .. tostring(execName) .. " - " .. tostring(hCfg.GameName or "Roblox"), 12, THEME.SubText, FONT_REG)
        wSub.Position = UDim2.fromOffset(14, 30); wSub.Size = UDim2.new(1, -24, 0, 18)

        -- 2-column (or 1-column on narrow mobile) grid container
        local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 286), LayoutOrder = 2 }, col1)
        local leftCol = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.54, -4, 0, 284) }, grid)
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, leftCol)
        local rightCol = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.54, 4, 0, 0), Size = UDim2.new(0.46, -4, 0, 284) }, grid)
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rightCol)

        local function syncHomeLayout()
            local w = col1.AbsoluteSize.X
            if w > 0 and w < 440 then
                leftCol.Size = UDim2.new(1, 0, 0, 284)
                leftCol.Position = UDim2.fromOffset(0, 0)
                rightCol.Size = UDim2.new(1, 0, 0, 284)
                rightCol.Position = UDim2.fromOffset(0, 292)
                grid.Size = UDim2.new(1, -4, 0, 580)
            else
                leftCol.Size = UDim2.new(0.54, -4, 0, 284)
                leftCol.Position = UDim2.fromOffset(0, 0)
                rightCol.Size = UDim2.new(0.46, -4, 0, 284)
                rightCol.Position = UDim2.new(0.54, 4, 0, 0)
                grid.Size = UDim2.new(1, -4, 0, 286)
            end
        end
        col1:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncHomeLayout)
        task.defer(syncHomeLayout)

        local function makeGlowCard(parentCol, h, glowCol, order)
            local card = new("Frame", { BackgroundColor3 = Color3.fromRGB(14, 15, 18), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, h), LayoutOrder = order, ClipsDescendants = true }, parentCol)
            corner(card, 8); stroke(card, THEME.Stroke, 1)
            local glow = new("Frame", { BackgroundColor3 = glowCol, BackgroundTransparency = 0.72, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, card)
            corner(glow, 8)
            new("UIGradient", { Rotation = 135, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.65, 0.9), NumberSequenceKeypoint.new(1, 1) }) }, glow)
            return card
        end

        local function makeTile(parentGrid, title, subText, order)
            local t = new("Frame", { BackgroundColor3 = Color3.fromRGB(22, 24, 29), BackgroundTransparency = 0.25, BorderSizePixel = 0, LayoutOrder = order }, parentGrid)
            corner(t, 6); stroke(t, Color3.fromRGB(45, 48, 56), 1)
            local l1 = lbl(t, title, 12, THEME.Text, FONT_BOLD); l1.Position = UDim2.fromOffset(10, 6); l1.Size = UDim2.new(1, -16, 0, 16)
            local l2 = lbl(t, subText, 11, THEME.SubText, FONT_REG); l2.Position = UDim2.fromOffset(10, 22); l2.Size = UDim2.new(1, -16, 0, 16)
            return l2, t
        end

        -- Server Card
        local srvCard = makeGlowCard(leftCol, 206, Color3.fromRGB(35, 140, 95), 1)
        local srvTitle = lbl(srvCard, "Server", 14, THEME.Text, FONT_BOLD)
        srvTitle.Position = UDim2.fromOffset(12, 8); srvTitle.Size = UDim2.new(1, -24, 0, 18)
        local srvSub = lbl(srvCard, "Information on the session you're currently in", 11, THEME.SubText, FONT_REG)
        srvSub.Position = UDim2.fromOffset(12, 26); srvSub.Size = UDim2.new(1, -24, 0, 16)

        local srvGrid = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 48), Size = UDim2.new(1, -20, 1, -56) }, srvCard)
        new("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 44), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, srvGrid)
        local tPlayers = makeTile(srvGrid, "Players", #Players:GetPlayers() .. " playing", 1)
        makeTile(srvGrid, "Maximum Players", tostring(Players.MaxPlayers) .. " players can join", 2)
        local tPing = makeTile(srvGrid, "Latency", "--ms", 3)
        makeTile(srvGrid, "Server Region", "Global", 4)
        local tTime = makeTile(srvGrid, "In server for", "00:00:00", 5)
        local _, joinTile = makeTile(srvGrid, "Join Script", "Tap to copy join script", 6)
        local joinHit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, joinTile)
        joinHit.MouseButton1Click:Connect(function()
            if type(setclipboard) == "function" then
                pcall(setclipboard, string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s")', game.PlaceId, game.JobId))
            end
            Starlight:Notification({ Title = "Copied!", Content = "Join script copied to clipboard.", Duration = 2.5 })
        end)

        -- Discord Card
        local discCard = makeGlowCard(leftCol, 70, Color3.fromRGB(70, 95, 255), 2)
        local d1 = lbl(discCard, "Discord", 16, THEME.Text, FONT_BOLD); d1.Position = UDim2.fromOffset(14, 14); d1.Size = UDim2.new(1, -24, 0, 22)
        local d2 = lbl(discCard, hCfg.DiscordText or "Tap to join the Discord Server", 12, THEME.SubText, FONT_REG); d2.Position = UDim2.fromOffset(14, 36); d2.Size = UDim2.new(1, -24, 0, 18)
        if hCfg.DiscordInvite then
            local dh = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, discCard)
            dh.MouseButton1Click:Connect(function()
                if type(setclipboard) == "function" then pcall(setclipboard, tostring(hCfg.DiscordInvite)) end
                Starlight:Notification({ Title = "Copied!", Content = "Discord invite copied to clipboard.", Duration = 2.5 })
            end)
        end

        -- Executor Card
        local exCard = makeGlowCard(rightCol, 86, Color3.fromRGB(185, 50, 55), 1)
        local e1 = lbl(exCard, tostring(execName), 15, THEME.Text, FONT_BOLD); e1.Position = UDim2.fromOffset(12, 12); e1.Size = UDim2.new(1, -24, 0, 20)
        local e2 = lbl(exCard, "Your executor seems to support this script.", 12, THEME.SubText, FONT_REG)
        e2.TextWrapped = true; e2.Position = UDim2.fromOffset(12, 36); e2.Size = UDim2.new(1, -24, 0, 38)

        -- Friends Card
        local frCard = makeGlowCard(rightCol, 190, Color3.fromRGB(185, 130, 35), 2)
        local f1 = lbl(frCard, "Friends", 14, THEME.Text, FONT_BOLD); f1.Position = UDim2.fromOffset(12, 8); f1.Size = UDim2.new(1, -24, 0, 18)
        local f2 = lbl(frCard, "Find out what your friends are currently doing", 11, THEME.SubText, FONT_REG); f2.Position = UDim2.fromOffset(12, 26); f2.Size = UDim2.new(1, -24, 0, 16)
        local frGrid = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 50), Size = UDim2.new(1, -20, 1, -58) }, frCard)
        new("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 56), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, frGrid)
        makeTile(frGrid, "In Server", "0 friends", 1)
        makeTile(frGrid, "Offline", "--", 2)
        makeTile(frGrid, "Online", "--", 3)
        makeTile(frGrid, "All", "--", 4)

        -- Lightweight 1s updater (only when Home tab & MainWindow are visible)
        local startClock = os.clock()
        task.spawn(function()
            while _alive and gui.Parent do
                if mainWrap.Visible and page.Visible then
                    tPlayers.Text = #Players:GetPlayers() .. " playing"
                    local sec = math.floor(os.clock() - startClock)
                    tTime.Text = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
                    local okP, ping = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                    if okP and ping then tPing.Text = ping .. "ms" end
                end
                task.wait(1)
            end
        end)

        return homeTab
    end

    gui.Parent = parent
    return Window
end

return Starlight
