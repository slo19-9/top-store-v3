
-- TOP STORE | ARABSPIN
-- Standalone Roblox LocalScript
-- UI Edition

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Config = {
    ToggleKey = Enum.KeyCode.F1,
    Accent = Color3.fromRGB(130, 85, 255),
    Background = Color3.fromRGB(15, 16, 23),
    Panel = Color3.fromRGB(23, 24, 34),
    Text = Color3.fromRGB(240, 240, 250),
    Muted = Color3.fromRGB(145, 147, 165),
    Enabled = {}
}

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local old = PlayerGui:FindFirstChild("TopStoreUI")
if old then old:Destroy() end

local GUI = Create("ScreenGui", {
    Name = "TopStoreUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Size = UDim2.fromOffset(650, 420),
    Position = UDim2.new(.5, -325, .5, -210),
    BackgroundColor3 = Config.Background,
    BorderSizePixel = 0
}, GUI)

Create("UICorner", {CornerRadius = UDim.new(0, 12)}, Main)
Create("UIStroke", {
    Color = Config.Accent,
    Transparency = .35,
    Thickness = 1.3
}, Main)

local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 12)}, Header)

Create("TextLabel", {
    Text = "TOP STORE",
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    TextColor3 = Config.Text,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(20, 8),
    Size = UDim2.fromOffset(200, 30),
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("TextLabel", {
    Text = "ARABSPIN  |  PREMIUM EDITION",
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Config.Muted,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(21, 36),
    Size = UDim2.fromOffset(230, 18),
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = Create("TextButton", {
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 25,
    TextColor3 = Config.Text,
    BackgroundColor3 = Color3.fromRGB(45, 38, 55),
    Position = UDim2.new(1, -48, 0, 13),
    Size = UDim2.fromOffset(34, 34),
    BorderSizePixel = 0
}, Header)

Create("UICorner", {CornerRadius = UDim.new(0, 8)}, Close)

local Sidebar = Create("Frame", {
    Position = UDim2.fromOffset(12, 78),
    Size = UDim2.new(0, 145, 1, -90),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 9)}, Sidebar)

local Content = Create("ScrollingFrame", {
    Position = UDim2.fromOffset(170, 78),
    Size = UDim2.new(1, -182, 1, -90),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Config.Accent,
    CanvasSize = UDim2.new()
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 9)}, Content)

local Layout = Create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 14),
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12),
    PaddingBottom = UDim.new(0, 12)
}, Content)

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y + 25)
end)

local CurrentTab = "ESP"
local WaitingForKey = false

local function ClearContent()
    for _, v in ipairs(Content:GetChildren()) do
        if v:IsA("GuiObject") and v ~= Layout then
            v:Destroy()
        end
    end
end

local function Section(name)
    Create("TextLabel", {
        Text = string.upper(name),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Config.Accent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        TextXAlignment = Enum.TextXAlignment.Left
    }, Content)
end

local function Toggle(name, default)
    Config.Enabled[name] = default or false

    local Row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Config.Background,
        BorderSizePixel = 0
    }, Content)

    Create("UICorner", {CornerRadius = UDim.new(0, 7)}, Row)

    Create("TextLabel", {
        Text = name,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Config.Text,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -75, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left
    }, Row)

    local Button = Create("TextButton", {
        Text = "",
        Position = UDim2.new(1, -55, .5, -10),
        Size = UDim2.fromOffset(42, 20),
        BackgroundColor3 = default and Config.Accent or Color3.fromRGB(55, 57, 70),
        BorderSizePixel = 0
    }, Row)

    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, Button)

    local Dot = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = default and UDim2.new(1, -17, 0, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0
    }, Button)

    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, Dot)

    Button.MouseButton1Click:Connect(function()
        Config.Enabled[name] = not Config.Enabled[name]

        TweenService:Create(Button, TweenInfo.new(.15), {
            BackgroundColor3 = Config.Enabled[name] and Config.Accent
                or Color3.fromRGB(55, 57, 70)
        }):Play()

        TweenService:Create(Dot, TweenInfo.new(.15), {
            Position = Config.Enabled[name]
                and UDim2.new(1, -17, 0, 3)
                or UDim2.fromOffset(3, 3)
        }):Play()
    end)
end

local function ButtonRow(name, callback)
    local B = Create("TextButton", {
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Config.Text,
        BackgroundColor3 = Config.Background,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 40)
    }, Content)

    Create("UICorner", {CornerRadius = UDim.new(0, 7)}, B)
    B.MouseButton1Click:Connect(callback)
    return B
end

local function Render(tab)
    CurrentTab = tab
    ClearContent()

    if tab == "ESP" then
        Section("ESP Options")
        Toggle("Enable ESP", false)
        Toggle("Player Boxes", false)
        Toggle("Player Names", false)
        Toggle("Health Bars", false)
        Toggle("Distance Labels", false)
        Toggle("Team Check", false)

    elseif tab == "Aimbot" then
        Section("Aimbot Options")
        Toggle("Enable Aimbot", false)
        Toggle("Hold RMB", true)
        Section("Target Options")
        Toggle("Team Check", false)
        Toggle("Visibility Check", false)

    elseif tab == "Silent Aim" then
        Section("Silent Aim Options")
        Toggle("Enable Silent Aim", false)
        Toggle("Team Check", false)
        Toggle("Visibility Check", false)

    elseif tab == "Settings" then
        Section("Interface Settings")

        local KeyButton = ButtonRow(
            "Toggle Key: " .. Config.ToggleKey.Name,
            function()
                WaitingForKey = true
                KeyButton = nil
            end
        )

        Section("Display")
        ButtonRow("Accent Color: Purple", function()
            Config.Accent = Color3.fromRGB(40, 190, 255)
            Main.UIStroke.Color = Config.Accent
        end)

        ButtonRow("Show Current Key", function()
            print("Current toggle key:", Config.ToggleKey.Name)
        end)

        Section("Information")
        ButtonRow("TOP STORE | ARABSPIN", function() end)
    end
end

local Tabs = {"ESP", "Aimbot", "Silent Aim", "Settings"}

for i, name in ipairs(Tabs) do
    local B = Create("TextButton", {
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Config.Text,
        BackgroundColor3 = Config.Background,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 10 + (i-1)*49),
        Size = UDim2.new(1, -16, 0, 39)
    }, Sidebar)

    Create("UICorner", {CornerRadius = UDim.new(0, 7)}, B)

    B.MouseButton1Click:Connect(function()
        Render(name)
    end)
end

UIS.InputBegan:Connect(function(input, processed)
    if WaitingForKey and input.UserInputType == Enum.UserInputType.Keyboard then
        Config.ToggleKey = input.KeyCode
        WaitingForKey = false
        Render("Settings")
        return
    end

    if processed then return end

    if input.KeyCode == Config.ToggleKey then
        Main.Visible = not Main.Visible
    end
end)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- Drag Window
local dragging, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

Render("ESP")
