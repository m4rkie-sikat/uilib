--[[
    WHITE GLASS UI
    Hybrid Roblox UI Library
    Style: medium transparency, white accent, spacious layout

    Use as a ModuleScript in Roblox Studio.
    Require this module from a LocalScript.
    This library creates UI only; connect callbacks to your own game logic.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

local THEME = {
    Background = Color3.fromRGB(17, 19, 23),
    Sidebar = Color3.fromRGB(22, 24, 29),
    Panel = Color3.fromRGB(29, 32, 38),
    PanelAlt = Color3.fromRGB(35, 38, 45),
    Stroke = Color3.fromRGB(75, 79, 88),
    Text = Color3.fromRGB(244, 245, 248),
    Muted = Color3.fromRGB(157, 162, 173),
    Accent = Color3.fromRGB(240, 242, 246),
    AccentText = Color3.fromRGB(25, 27, 31),
    Off = Color3.fromRGB(67, 71, 80),
    Good = Color3.fromRGB(130, 210, 160),
}

local function create(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", {
        Color = color or THEME.Stroke,
        Transparency = transparency or 0.35,
        Thickness = 1,
    }, parent)
end

local function padding(parent, left, right, top, bottom)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 12),
        PaddingRight = UDim.new(0, right or 12),
        PaddingTop = UDim.new(0, top or 12),
        PaddingBottom = UDim.new(0, bottom or 12),
    }, parent)
end

local function label(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 13,
        TextColor3 = color or THEME.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end

local function buttonBase(parent, text, height)
    local b = create("TextButton", {
        AutoButtonColor = false,
        Text = text or "",
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = THEME.Text,
        BackgroundColor3 = THEME.PanelAlt,
        Size = UDim2.new(1, 0, 0, height or 40),
    }, parent)
    corner(b, 9)
    stroke(b, THEME.Stroke, 0.55)
    return b
end

local function tween(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function makeRow(parent, height)
    local row = create("Frame", {
        BackgroundColor3 = THEME.Panel,
        BackgroundTransparency = 0.12,
        Size = UDim2.new(1, 0, 0, height or 52),
    }, parent)
    corner(row, 10)
    stroke(row, THEME.Stroke, 0.62)
    padding(row, 14, 14, 7, 7)
    return row
end

local function addList(parent, gap)
    local list = create("UIListLayout", {
        Padding = UDim.new(0, gap or 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
    return list
end

local function setCanvas(scroller, layout, extra)
    local function update()
        scroller.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + (extra or 8))
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
    task.defer(update)
end

function Library:CreateWindow(options)
    options = options or {}
    local player = Players.LocalPlayer
    assert(player, "WhiteGlassUI must be required from a LocalScript")

    local gui = create("ScreenGui", {
        Name = options.Name or "WhiteGlassUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, player:WaitForChild("PlayerGui"))

    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(900, 590),
        BackgroundColor3 = THEME.Background,
        BackgroundTransparency = 0.12,
        ClipsDescendants = true,
    }, gui)
    corner(root, 16)
    stroke(root, THEME.Stroke, 0.2)

    local top = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = THEME.Panel,
        BackgroundTransparency = 0.12,
    }, root)
    local title = label(top, options.Title or "White Glass", 16, THEME.Text, true)
    title.Position = UDim2.fromOffset(20, 0)
    title.Size = UDim2.new(1, -150, 1, 0)

    local close = create("TextButton", {
        Text = "×", Font = Enum.Font.Gotham, TextSize = 25,
        TextColor3 = THEME.Muted, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(48, 44), Position = UDim2.new(1, -52, 0, 5),
    }, top)
    local minimize = create("TextButton", {
        Text = "—", Font = Enum.Font.Gotham, TextSize = 20,
        TextColor3 = THEME.Muted, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(42, 44), Position = UDim2.new(1, -94, 0, 5),
    }, top)

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 54),
        Size = UDim2.new(0, 174, 1, -54),
        BackgroundColor3 = THEME.Sidebar,
        BackgroundTransparency = 0.12,
    }, root)
    padding(sidebar, 12, 12, 16, 12)
    local sideList = create("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(), ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.Stroke,
    }, sidebar)
    local sideLayout = addList(sideList, 8)
    setCanvas(sideList, sideLayout, 5)

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(174, 54),
        Size = UDim2.new(1, -174, 1, -54),
        BackgroundTransparency = 1,
    }, root)
    padding(content, 18, 18, 16, 14)

    local tabHeader = create("ScrollingFrame", {
        Name = "TabHeader",
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 42),
        CanvasSize = UDim2.new(), ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
    }, content)
    local tabHeaderLayout = create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabHeader)
    setCanvas(tabHeader, tabHeaderLayout, 8)

    local pages = create("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(0, 52),
        Size = UDim2.new(1, 0, 1, -52),
        BackgroundTransparency = 1,
    }, content)

    local self = setmetatable({
        Gui = gui, Root = root, Sidebar = sideList, TabHeader = tabHeader,
        Pages = pages, Tabs = {}, CurrentTab = nil, Theme = THEME,
        _connections = {}, _destroyed = false,
    }, Library)

    -- Drag the window from its top bar.
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    close.MouseButton1Click:Connect(function() self:Unload() end)
    minimize.MouseButton1Click:Connect(function()
        local hidden = pages.Visible
        pages.Visible = not hidden
        tabHeader.Visible = not hidden
        sidebar.Visible = not hidden
        root.Size = hidden and UDim2.fromOffset(310, 54) or (options.Size or UDim2.fromOffset(900, 590))
    end)

    return self
end

function Library:CreateTab(name, iconName)
    local sideButton = buttonBase(self.Sidebar, (iconName and (iconName .. "   ") or "") .. tostring(name), 42)
    sideButton.TextXAlignment = Enum.TextXAlignment.Left
    sideButton.TextSize = 12
    sideButton.BackgroundTransparency = 0.35

    local tabButton = buttonBase(self.TabHeader, tostring(name), 36)
    tabButton.Size = UDim2.fromOffset(math.max(90, #tostring(name) * 9 + 34), 36)
    tabButton.BackgroundTransparency = 0.25

    local page = create("ScrollingFrame", {
        Name = tostring(name) .. "Page",
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(), ScrollBarThickness = 4,
        ScrollBarImageColor3 = THEME.Stroke,
        Visible = false,
    }, self.Pages)
    local pageLayout = addList(page, 14)
    setCanvas(page, pageLayout, 16)
    padding(page, 2, 8, 2, 10)

    local tab = {
        Name = name, Page = page, SidebarButton = sideButton,
        HeaderButton = tabButton, Layout = pageLayout, Sections = {},
    }
    table.insert(self.Tabs, tab)

    local function selectTab()
        for _, other in ipairs(self.Tabs) do
            local active = other == tab
            other.Page.Visible = active
            other.SidebarButton.BackgroundColor3 = active and THEME.PanelAlt or THEME.Panel
            other.SidebarButton.TextColor3 = active and THEME.Text or THEME.Muted
            other.HeaderButton.BackgroundColor3 = active and THEME.Accent or THEME.PanelAlt
            other.HeaderButton.TextColor3 = active and THEME.AccentText or THEME.Muted
        end
        self.CurrentTab = tab
    end
    sideButton.MouseButton1Click:Connect(selectTab)
    tabButton.MouseButton1Click:Connect(selectTab)

    if #self.Tabs == 1 then selectTab() end

    function tab:AddSection(sectionName)
        local card = create("Frame", {
            Name = tostring(sectionName),
            BackgroundColor3 = THEME.Panel,
            BackgroundTransparency = 0.10,
            Size = UDim2.new(1, 0, 0, 60),
            AutomaticSize = Enum.AutomaticSize.Y,
        }, page)
        corner(card, 13)
        stroke(card, THEME.Stroke, 0.38)
        padding(card, 16, 16, 14, 16)
        local layout = addList(card, 10)
        local heading = label(card, sectionName, 15, THEME.Text, true)
        heading.Size = UDim2.new(1, 0, 0, 25)

        local section = { Frame = card, Layout = layout }
        table.insert(tab.Sections, section)

        local function rowLabel(text, desc)
            local row = makeRow(card, desc and 62 or 48)
            local titleLabel = label(row, text, 13, THEME.Text, true)
            titleLabel.Size = UDim2.new(1, -8, 0, 20)
            if desc then
                local sub = label(row, desc, 11, THEME.Muted, false)
                sub.Position = UDim2.fromOffset(0, 22)
                sub.Size = UDim2.new(1, -8, 0, 18)
            end
            return row
        end

        function section:AddLabel(text)
            local l = label(card, text, 12, THEME.Muted, false)
            l.Size = UDim2.new(1, 0, 0, 25)
            return { SetText = function(_, value) l.Text = tostring(value) end, Instance = l }
        end

        function section:AddButton(text, callback)
            local b = buttonBase(card, text, 44)
            b.MouseButton1Click:Connect(function()
                if callback then task.spawn(callback) end
            end)
            return { Instance = b }
        end

        function section:AddToggle(text, options)
            options = options or {}
            local row = rowLabel(text, options.Description)
            local state = options.Default == true
            local switch = create("TextButton", {
                Text = "", AutoButtonColor = false,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -2, 0.5, 0),
                Size = UDim2.fromOffset(48, 26),
                BackgroundColor3 = state and THEME.Accent or THEME.Off,
            }, row)
            corner(switch, 20)
            local knob = create("Frame", {
                Size = UDim2.fromOffset(18, 18),
                Position = state and UDim2.new(1, -22, 0.5, -9) or UDim2.new(0, 4, 0.5, -9),
                BackgroundColor3 = state and THEME.AccentText or THEME.Text,
            }, switch)
            corner(knob, 20)
            local function set(value, silent)
                state = value == true
                tween(switch, { BackgroundColor3 = state and THEME.Accent or THEME.Off })
                tween(knob, { Position = state and UDim2.new(1, -22, 0.5, -9) or UDim2.new(0, 4, 0.5, -9) })
                if not silent and options.Callback then options.Callback(state) end
            end
            switch.MouseButton1Click:Connect(function() set(not state) end)
            return { Set = set, Get = function() return state end, Instance = row }
        end

        function section:AddSlider(text, options)
            options = options or {}
            local min = options.Min or 0
            local max = options.Max or 100
            local value = math.clamp(options.Default or min, min, max)
            local row = rowLabel(text)
            row.Size = UDim2.new(1, 0, 0, 76)
            local valueText = label(row, tostring(value), 12, THEME.Muted, false)
            valueText.TextXAlignment = Enum.TextXAlignment.Right
            valueText.Position = UDim2.new(0, 0, 0, 0)
            local bar = create("TextButton", {
                Text = "", AutoButtonColor = false,
                Position = UDim2.new(0, 0, 0, 39),
                Size = UDim2.new(1, 0, 0, 8),
                BackgroundColor3 = THEME.Off,
            }, row)
            corner(bar, 8)
            local fill = create("Frame", {
                Size = UDim2.new((value - min) / math.max(max - min, 0.0001), 0, 1, 0),
                BackgroundColor3 = THEME.Accent,
            }, bar)
            corner(fill, 8)
            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((value - min) / math.max(max - min, 0.0001), 0, 0.5, 0),
                Size = UDim2.fromOffset(16, 16), BackgroundColor3 = THEME.Text,
            }, bar)
            corner(knob, 10)
            local dragging = false
            local function set(v, silent)
                value = math.clamp(v, min, max)
                if options.Rounding ~= nil then
                    local mult = 10 ^ options.Rounding
                    value = math.floor(value * mult + 0.5) / mult
                end
                local alpha = (value - min) / math.max(max - min, 0.0001)
                fill.Size = UDim2.new(alpha, 0, 1, 0)
                knob.Position = UDim2.new(alpha, 0, 0.5, 0)
                valueText.Text = tostring(value)
                if not silent and options.Callback then options.Callback(value) end
            end
            local function fromInput(input)
                local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                set(min + (max - min) * alpha)
            end
            bar.MouseButton1Down:Connect(function(x) dragging = true; fromInput({Position = Vector2.new(x, bar.AbsolutePosition.Y)}) end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then fromInput(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
            end)
            return { Set = set, Get = function() return value end, Instance = row }
        end

        function section:AddDropdown(text, options)
            options = options or {}
            local values = options.Values or {}
            local selected = options.Default
            local row = create("Frame", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 76),
                ClipsDescendants = false,
            }, card)
            label(row, text, 13, THEME.Text, true)
            local pick = buttonBase(row, tostring(selected or "Select...") .. "  ▾", 38)
            pick.Position = UDim2.fromOffset(0, 30)
            local open = false
            local menu = create("Frame", {
                Visible = false, Position = UDim2.fromOffset(0, 72),
                Size = UDim2.new(1, 0, 0, math.min(#values * 34, 170)),
                BackgroundColor3 = THEME.PanelAlt, ZIndex = 10,
            }, row)
            corner(menu, 8); stroke(menu, THEME.Stroke, 0.2)
            local ml = addList(menu, 2); padding(menu, 6, 6, 6, 6)
            for _, option in ipairs(values) do
                local opt = buttonBase(menu, tostring(option), 30)
                opt.ZIndex = 11
                opt.MouseButton1Click:Connect(function()
                    selected = option
                    pick.Text = tostring(option) .. "  ▾"
                    menu.Visible = false
                    open = false
                    if options.Callback then options.Callback(option) end
                end)
            end
            pick.MouseButton1Click:Connect(function()
                open = not open
                menu.Visible = open
                row.Size = UDim2.new(1, 0, 0, open and (82 + math.min(#values * 34, 170)) or 76)
            end)
            return { Set = function(v) selected = v; pick.Text = tostring(v) .. "  ▾" end, Get = function() return selected end, Instance = row }
        end

        function section:AddTextbox(text, options)
            options = options or {}
            local row = rowLabel(text)
            local box = create("TextBox", {
                ClearTextOnFocus = false,
                Text = options.Default or "",
                PlaceholderText = options.Placeholder or "Enter text...",
                Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = THEME.Text, PlaceholderColor3 = THEME.Muted,
                BackgroundColor3 = THEME.PanelAlt,
                Size = UDim2.new(0.52, 0, 0, 32),
                Position = UDim2.new(0.48, 0, 0.5, -16),
            }, row)
            corner(box, 8); padding(box, 8, 8, 2, 2)
            box.FocusLost:Connect(function(enter)
                if options.Callback then options.Callback(box.Text, enter) end
            end)
            return { Set = function(v) box.Text = tostring(v) end, Get = function() return box.Text end, Instance = row }
        end

        function section:AddKeybind(text, options)
            options = options or {}
            local key = options.Default or Enum.KeyCode.RightShift
            local row = rowLabel(text)
            local capture = false
            local keyButton = buttonBase(row, key.Name, 100)
            keyButton.Size = UDim2.fromOffset(110, 32)
            keyButton.Position = UDim2.new(1, -110, 0.5, -16)
            keyButton.MouseButton1Click:Connect(function()
                capture = true
                keyButton.Text = "Press key..."
            end)
            local connection = UserInputService.InputBegan:Connect(function(input, processed)
                if capture and input.UserInputType == Enum.UserInputType.Keyboard then
                    key = input.KeyCode
                    capture = false
                    keyButton.Text = key.Name
                    if options.Callback then options.Callback(key) end
                elseif not processed and input.KeyCode == key and options.Pressed then
                    options.Pressed()
                end
            end)
            return { Set = function(v) key = v; keyButton.Text = v.Name end, Get = function() return key end, Instance = row, Disconnect = function() connection:Disconnect() end }
        end

        return section
    end

    return tab
end

function Library:Notify(title, message, duration)
    local toast = create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -22, 1, 22),
        Size = UDim2.fromOffset(290, 76),
        BackgroundColor3 = THEME.Panel,
        BackgroundTransparency = 0.08,
        ZIndex = 30,
    }, self.Gui)
    corner(toast, 12); stroke(toast, THEME.Stroke, 0.2); padding(toast, 14, 14, 10, 10)
    local t = label(toast, title or "Notification", 13, THEME.Text, true)
    local m = label(toast, message or "", 11, THEME.Muted, false)
    m.Position = UDim2.fromOffset(0, 25)
    m.Size = UDim2.new(1, 0, 0, 30)
    tween(toast, { Position = UDim2.new(1, -22, 1, -22) }, 0.2)
    task.delay(duration or 3, function()
        if toast.Parent then
            tween(toast, { Position = UDim2.new(1, -22, 1, 100), BackgroundTransparency = 1 }, 0.2)
            task.wait(0.25)
            toast:Destroy()
        end
    end)
end

function Library:SetTheme(theme)
    for key, value in pairs(theme or {}) do
        if THEME[key] ~= nil then THEME[key] = value end
    end
end

function Library:Unload()
    if self._destroyed then return end
    self._destroyed = true
    if self.Gui then self.Gui:Destroy() end
end

return Library
