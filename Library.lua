--[[
    WHITE GLASS UI
    Hybrid Roblox UI Library
    Style: medium transparency, white accent, spacious layout

    Executor-oriented client UI library.
    Load with: local Library = loadstring(game:HttpGet("RAW_URL"))()
    Then call Library:CreateWindow(...).
    This library creates UI only; connect callbacks to your own scripts.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

local THEME = {
    Background = Color3.fromRGB(15, 17, 22),
    Sidebar = Color3.fromRGB(20, 23, 30),
    Panel = Color3.fromRGB(31, 35, 44),
    PanelAlt = Color3.fromRGB(42, 47, 58),
    Stroke = Color3.fromRGB(112, 119, 134),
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
