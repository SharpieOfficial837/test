local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Carbon = {
    Theme = {
        Background = Color3.fromRGB(15, 15, 19),
        Sidebar = Color3.fromRGB(11, 11, 14),
        Panel = Color3.fromRGB(18, 18, 23),
        Accent = Color3.fromRGB(113, 111, 239), 
        AccentDark = Color3.fromRGB(75, 73, 160),
        TextMain = Color3.fromRGB(240, 240, 245),
        TextDark = Color3.fromRGB(110, 110, 125),
        Border = Color3.fromRGB(26, 26, 33),
        ControlBackground = Color3.fromRGB(22, 22, 28)
    },
    Registry = {},
    Targets = {}
}

-- High-Fidelity UI Styling Factories
local UI = {}

function UI:CreateCorner(parent, radius)
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, radius)
    Corner.Parent = parent
    return Corner
end

function UI:CreateStroke(parent, color, thickness, transparency)
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = color
    Stroke.Thickness = thickness
    Stroke.Transparency = transparency or 0
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Stroke.Parent = parent
    return Stroke
end

function UI:Tween(object, info, properties)
    local tween = TweenService:Create(object, info, properties)
    tween:Play()
    return tween
end

function UI:EnableSmoothDrag(instance)
    local Dragging, DragInput, DragStart, StartPosition
    Carbon.Targets[instance] = instance.Position

    instance.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Dragging = true
            DragStart = input.Position
            StartPosition = instance.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then Dragging = false end
            end)
        end
    end)

    instance.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then 
            DragInput = input 
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == DragInput and Dragging then
            local delta = input.Position - DragStart
            Carbon.Targets[instance] = UDim2.new(StartPosition.X.Scale, StartPosition.X.Offset + delta.X, StartPosition.Y.Scale, StartPosition.Y.Offset + delta.Y)
        end
    end)
end

-- Base Layout Frame Initialization
function Carbon:Init(projectName)
    local BaseGui = Instance.new("ScreenGui")
    BaseGui.Name = (projectName or "CarbonV4") .. "_Framework"
    BaseGui.Parent = (RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui")) or CoreGui
    BaseGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    BaseGui.DisplayOrder = 999999
    
    self.BaseGui = BaseGui
    self.Windows = {}
    
    RunService.RenderStepped:Connect(function(dt)
        for instance, targetPos in pairs(Carbon.Targets) do
            if instance and instance.Parent and instance.Visible then
                instance.Position = instance.Position:Lerp(targetPos, math.clamp(dt * 18, 0, 1))
            end
        end
    end)
    
    return BaseGui
end

-- Horizontal Telemetry Watermark Layout Engine
function Carbon:CreateWatermark(options)
    options = options or {}
    local Title = options.Title or "CarbonV4"
    local ServerIP = options.Server or "play.bedwars.roblox"
    
    local WatermarkContainer = Instance.new("Frame")
    WatermarkContainer.Name = "WatermarkContainer"
    WatermarkContainer.Parent = self.BaseGui
    WatermarkContainer.BackgroundTransparency = 1
    WatermarkContainer.Position = UDim2.new(0, 15, 0, 15)
    WatermarkContainer.Size = UDim2.new(0, 600, 0, 100)

    local WatermarkLayout = Instance.new("UIListLayout")
    WatermarkLayout.Parent = WatermarkContainer
    WatermarkLayout.SortOrder = Enum.SortOrder.LayoutOrder
    WatermarkLayout.Padding = UDim.new(0, 6)

    local WRow1 = Instance.new("Frame")
    WRow1.Name = "WRow1"
    WRow1.Parent = WatermarkContainer
    WRow1.BackgroundTransparency = 1
    WRow1.Size = UDim2.new(1, 0, 0, 26)
    WRow1.LayoutOrder = 1

    local WRow1Layout = Instance.new("UIListLayout")
    WRow1Layout.Parent = WRow1
    WRow1Layout.FillDirection = Enum.FillDirection.Horizontal
    WRow1Layout.SortOrder = Enum.SortOrder.LayoutOrder
    WRow1Layout.Padding = UDim.new(0, 6)

    local WRow2 = Instance.new("Frame")
    WRow2.Name = "WRow2"
    WRow2.Parent = WatermarkContainer
    WRow2.BackgroundTransparency = 1
    WRow2.Size = UDim2.new(1, 0, 0, 26)
    WRow2.LayoutOrder = 2

    local function CreateTelemetryPill(parent, text, iconId, hasIcon)
        local Pill = Instance.new("Frame")
        Pill.Parent = parent
        Pill.BackgroundColor3 = self.Theme.Sidebar
        Pill.BorderSizePixel = 0
        Pill.AutomaticSize = Enum.AutomaticSize.X
        Pill.Size = UDim2.new(0, 0, 1, 0)
        
        UI:CreateCorner(Pill, 6)
        UI:CreateStroke(Pill, self.Theme.Border, 1)
        
        local PillLayout = Instance.new("UIListLayout")
        PillLayout.Parent = Pill
        PillLayout.FillDirection = Enum.FillDirection.Horizontal
        PillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        PillLayout.SortOrder = Enum.SortOrder.LayoutOrder
        PillLayout.Padding = UDim.new(0, 6)
        
        local Padding = Instance.new("UIPadding")
        Padding.Parent = Pill
        Padding.PaddingLeft = UDim.new(0, 10)
        Padding.PaddingRight = UDim.new(0, 10)
        
        if hasIcon then
            local Icon = Instance.new("ImageLabel")
            Icon.Parent = Pill
            Icon.BackgroundTransparency = 1
            Icon.Size = UDim2.new(0, 13, 0, 13)
            Icon.Image = iconId
            Icon.ImageColor3 = self.Theme.TextDark
            Icon.LayoutOrder = 1
        end
        
        local Label = Instance.new("TextLabel")
        Label.Parent = Pill
        Label.BackgroundTransparency = 1
        Label.AutomaticSize = Enum.AutomaticSize.X
        Label.Size = UDim2.new(0, 0, 1, 0)
        Label.Font = Enum.Font.GothamMedium
        Label.Text = text
        Label.TextColor3 = self.Theme.TextMain
        Label.TextSize = 12
        Label.LayoutOrder = 2
        
        return Label
    end

    CreateTelemetryPill(WRow1, Title, "", false)
    CreateTelemetryPill(WRow1, LocalPlayer.Name, "rbxassetid://136121466564374", true)
    CreateTelemetryPill(WRow1, ServerIP, "rbxassetid://78471907943373", true)

    local StatsPill = Instance.new("Frame")
    StatsPill.Parent = WRow2
    StatsPill.BackgroundColor3 = self.Theme.Sidebar
    StatsPill.Size = UDim2.new(0, 0, 1, 0)
    StatsPill.AutomaticSize = Enum.AutomaticSize.X
    UI:CreateCorner(StatsPill, 6)
    UI:CreateStroke(StatsPill, self.Theme.Border, 1)

    local StatsLayout = Instance.new("UIListLayout")
    StatsLayout.Parent = StatsPill
    StatsLayout.FillDirection = Enum.FillDirection.Horizontal
    StatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    StatsLayout.Padding = UDim.new(0, 8)

    local StatsPadding = Instance.new("UIPadding")
    StatsPadding.Parent = StatsPill
    StatsPadding.PaddingLeft = UDim.new(0, 10)
    StatsPadding.PaddingRight = UDim.new(0, 10)

    local function AddStatTelemetryItem(iconId, text)
        local Icon = Instance.new("ImageLabel")
        Icon.Size = UDim2.new(0, 13, 0, 13)
        Icon.BackgroundTransparency = 1
        Icon.Image = iconId
        Icon.ImageColor3 = self.Theme.TextDark
        Icon.Parent = StatsPill
        
        local Label = Instance.new("TextLabel")
        Label.BackgroundTransparency = 1
        Label.AutomaticSize = Enum.AutomaticSize.X
        Label.Size = UDim2.new(0, 0, 1, 0)
        Label.Font = Enum.Font.GothamMedium
        Label.Text = text
        Label.TextColor3 = self.Theme.TextMain
        Label.TextSize = 12
        Label.Parent = StatsPill
        
        return Label
    end

    local fpsLabel = AddStatTelemetryItem("rbxassetid://10052677864", "0fps")
    local pingLabel = AddStatTelemetryItem("rbxassetid://116858464331400", "0ms")
    local tpsLabel = AddStatTelemetryItem("rbxassetid://10052554790", "0.0TPS")

    task.spawn(function()
        local frames = 0
        local lastT = tick()
        while task.wait(0.05) do
            frames = frames + 1
            local now = tick()
            if now - lastT >= 1 then
                fpsLabel.Text = frames .. "fps"
                frames = 0
                lastT = now
                pcall(function()
                    pingLabel.Text = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) .. "ms"
                    tpsLabel.Text = string.format("%.1fTPS", workspace:GetRealPhysicsFPS())
                end)
            end
        end
    end)
    
    return WatermarkContainer
end

-- Main Window Window Assembly Factory
function Carbon:CreateWindow(options)
    options = options or {}
    local TitleText = options.Title or "carbon<font color='#716FEF'>V4</font>"
    local ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
    
    local MainWindow = Instance.new("Frame")
    MainWindow.Name = "MainWindow"
    MainWindow.Size = UDim2.new(0, 710, 0, 480)
    MainWindow.Position = UDim2.new(0.5, -460, 0.5, -240)
    MainWindow.BackgroundColor3 = self.Theme.Background
    MainWindow.BorderSizePixel = 0
    MainWindow.Parent = self.BaseGui

    UI:CreateCorner(MainWindow, 10)
    UI:CreateStroke(MainWindow, self.Theme.Border, 1)
    UI:EnableSmoothDrag(MainWindow)

    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 190, 1, 0)
    Sidebar.BackgroundColor3 = self.Theme.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = MainWindow
    UI:CreateCorner(Sidebar, 10)

    local SidebarFix = Instance.new("Frame")
    SidebarFix.Size = UDim2.new(0, 20, 1, 0)
    SidebarFix.Position = UDim2.new(1, -20, 0, 0)
    SidebarFix.BackgroundColor3 = self.Theme.Sidebar
    SidebarFix.BorderSizePixel = 0
    SidebarFix.Parent = Sidebar

    local LogoFrame = Instance.new("Frame")
    LogoFrame.Size = UDim2.new(1, 0, 0, 60)
    LogoFrame.BackgroundTransparency = 1
    LogoFrame.Parent = Sidebar

    local LogoText = Instance.new("TextLabel")
    LogoText.Size = UDim2.new(1, -30, 1, 0)
    LogoText.Position = UDim2.new(0, 20, 0, 0)
    LogoText.BackgroundTransparency = 1
    LogoText.Font = Enum.Font.GothamBold
    LogoText.TextXAlignment = Enum.TextXAlignment.Left
    LogoText.TextSize = 20
    LogoText.Text = TitleText
    LogoText.RichText = true
    LogoText.TextColor3 = self.Theme.TextMain
    LogoText.Parent = LogoFrame

    local NavScroll = Instance.new("ScrollingFrame")
    NavScroll.Size = UDim2.new(1, 0, 1, -130)
    NavScroll.Position = UDim2.new(0, 0, 0, 60)
    NavScroll.BackgroundTransparency = 1
    NavScroll.BorderSizePixel = 0
    NavScroll.CanvasSize = UDim2.new(0, 0, 0, 390)
    NavScroll.ScrollBarThickness = 0
    NavScroll.Parent = Sidebar

    local NavLayout = Instance.new("UIListLayout")
    NavLayout.Parent = NavScroll
    NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
    NavLayout.Padding = UDim.new(0, 2)

    local NavPadding = Instance.new("UIPadding")
    NavPadding.Parent = NavScroll
    NavPadding.PaddingLeft = UDim.new(0, 12)
    NavPadding.PaddingRight = UDim.new(0, 12)

    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -190, 1, 0)
    ContentContainer.Position = UDim2.new(0, 190, 0, 0)
    ContentContainer.BackgroundTransparency = 1
    ContentContainer.Parent = MainWindow

    -- User Identity Profile Card Execution
    local ProfileCard = Instance.new("Frame")
    ProfileCard.Size = UDim2.new(1, -24, 0, 50)
    ProfileCard.Position = UDim2.new(0, 12, 1, -62)
    ProfileCard.BackgroundTransparency = 1
    ProfileCard.Parent = Sidebar

    local AvatarImage = Instance.new("ImageLabel")
    AvatarImage.Size = UDim2.new(0, 36, 0, 36)
    AvatarImage.Position = UDim2.new(0, 4, 0.5, -18)
    AvatarImage.BackgroundColor3 = self.Theme.ControlBackground
    AvatarImage.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
    AvatarImage.Parent = ProfileCard
    UI:CreateCorner(AvatarImage, 18)
    UI:CreateStroke(AvatarImage, self.Theme.Border, 1)

    task.spawn(function()
        local s, res = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
        if s then AvatarImage.Image = res end
    end)

    local UserLabel = Instance.new("TextLabel")
    UserLabel.Size = UDim2.new(1, -75, 0, 16)
    UserLabel.Position = UDim2.new(0, 48, 0, 8)
    UserLabel.BackgroundTransparency = 1
    UserLabel.Font = Enum.Font.GothamBold
    UserLabel.Text = "@" .. LocalPlayer.Name
    UserLabel.TextColor3 = self.Theme.TextMain
    UserLabel.TextSize = 12
    UserLabel.TextXAlignment = Enum.TextXAlignment.Left
    UserLabel.Parent = ProfileCard

    local ExpiryLabel = Instance.new("TextLabel")
    ExpiryLabel.Size = UDim2.new(1, -75, 0, 14)
    ExpiryLabel.Position = UDim2.new(0, 48, 0, 24)
    ExpiryLabel.BackgroundTransparency = 1
    ExpiryLabel.Font = Enum.Font.GothamMedium
    ExpiryLabel.Text = options.BuildText or "Release: Build v4.0"
    ExpiryLabel.TextColor3 = self.Theme.TextDark
    ExpiryLabel.TextSize = 10
    ExpiryLabel.TextXAlignment = Enum.TextXAlignment.Left
    ExpiryLabel.Parent = ProfileCard

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == ToggleKey then
            MainWindow.Visible = not MainWindow.Visible
        end
    end)

    local WindowObj = {
        BaseGui = self.BaseGui,
        MainWindow = MainWindow,
        NavScroll = NavScroll,
        ContentContainer = ContentContainer,
        Pages = {},
        Tabs = {},
        FirstTab = nil,
        LayoutIndex = 1
    }
    
    table.insert(self.Windows, WindowObj)
    
    function WindowObj:CreateCategory(name)
        local Header = Instance.new("TextLabel")
        Header.Size = UDim2.new(1, 0, 0, 26)
        Header.BackgroundTransparency = 1
        Header.Font = Enum.Font.GothamBold
        Header.Text = name:upper()
        Header.TextColor3 = Carbon.Theme.TextDark
        Header.TextSize = 9
        Header.TextXAlignment = Enum.TextXAlignment.Left
        Header.LayoutOrder = WindowObj.LayoutIndex
        Header.Parent = WindowObj.NavScroll
        
        local Pad = Instance.new("UIPadding")
        Pad.Parent = Header
        Pad.PaddingLeft = UDim.new(0, 8)
        
        WindowObj.LayoutIndex = WindowObj.LayoutIndex + 1
    end

    function WindowObj:CreateTab(name, iconId)
        local Button = Instance.new("TextButton")
        Button.Size = UDim2.new(1, 0, 0, 34)
        Button.BackgroundTransparency = 1
        Button.Text = ""
        Button.AutoButtonColor = false
        Button.LayoutOrder = WindowObj.LayoutIndex
        Button.Parent = WindowObj.NavScroll
        UI:CreateCorner(Button, 6)
        
        WindowObj.LayoutIndex = WindowObj.LayoutIndex + 1
        
        local Icon = Instance.new("ImageLabel")
        Icon.Size = UDim2.new(0, 16, 0, 16)
        Icon.Position = UDim2.new(0, 10, 0.5, -8)
        Icon.BackgroundTransparency = 1
        Icon.Image = iconId or ""
        Icon.ImageColor3 = Carbon.Theme.TextDark
        Icon.Parent = Button
        
        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, -36, 1, 0)
        Label.Position = UDim2.new(0, 36, 0, 0)
        Label.BackgroundTransparency = 1
        Label.Font = Enum.Font.GothamMedium
        Label.Text = name
        Label.TextColor3 = Carbon.Theme.TextDark
        Label.TextSize = 13
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.Parent = Button
        
        local Page = Instance.new("ScrollingFrame")
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.BorderSizePixel = 0
        Page.ScrollBarThickness = 0
        Page.CanvasSize = UDim2.new(0, 0, 0, 0)
        Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        Page.Visible = false
        Page.Parent = WindowObj.ContentContainer
        
        local PageLayout = Instance.new("UIListLayout")
        PageLayout.Parent = Page
        PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        PageLayout.Padding = UDim.new(0, 14)
        
        local PagePadding = Instance.new("UIPadding")
        PagePadding.Parent = Page
        PagePadding.PaddingLeft = UDim.new(0, 24)
        PagePadding.PaddingRight = UDim.new(0, 24)
        PagePadding.PaddingTop = UDim.new(0, 24)
        PagePadding.PaddingBottom = UDim.new(0, 24)
        
        WindowObj.Pages[name] = Page
        WindowObj.Tabs[name] = {Button = Button, Label = Label, Icon = Icon}
        
        if not WindowObj.FirstTab then
            WindowObj.FirstTab = name
            Page.Visible = true
            Button.BackgroundColor3 = Carbon.Theme.Panel
            Button.BackgroundTransparency = 0.4
            Label.TextColor3 = Carbon.Theme.TextMain
            Icon.ImageColor3 = Carbon.Theme.Accent
        end
        
        Button.MouseButton1Click:Connect(function()
            for tName, tData in pairs(WindowObj.Tabs) do
                if tName == name then
                    tData.Button.BackgroundColor3 = Carbon.Theme.Panel
                    tData.Button.BackgroundTransparency = 0.4
                    tData.Label.TextColor3 = Carbon.Theme.TextMain
                    tData.Icon.ImageColor3 = Carbon.Theme.Accent
                    WindowObj.Pages[tName].Visible = true
                else
                    tData.Button.BackgroundTransparency = 1
                    tData.Label.TextColor3 = Carbon.Theme.TextDark
                    tData.Icon.ImageColor3 = Carbon.Theme.TextDark
                    WindowObj.Pages[tName].Visible = false
                end
            end
        end)
        
        local TabObj = {Page = Page, ElementIndex = 1}
        
        local function CreateItemRow(parent, title, order)
            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, 46)
            Row.BackgroundTransparency = 1
            Row.LayoutOrder = order
            Row.Parent = parent
            
            local Txt1 = Instance.new("TextLabel")
            Txt1.Size = UDim2.new(0.6, 0, 1, 0)
            Txt1.BackgroundTransparency = 1
            Txt1.Font = Enum.Font.GothamBold
            Txt1.Text = title
            Txt1.TextColor3 = Carbon.Theme.TextMain
            Txt1.TextSize = 13
            Txt1.TextXAlignment = Enum.TextXAlignment.Left
            Txt1.Parent = Row
            
            return Row
        end
        
        function TabObj:CreateToggle(title, default, callback)
            local Row = CreateItemRow(TabObj.Page, title, TabObj.ElementIndex)
            TabObj.ElementIndex = TabObj.ElementIndex + 1
            local State = default
            
            local Switch = Instance.new("TextButton")
            Switch.Size = UDim2.new(0, 40, 0, 20)
            Switch.Position = UDim2.new(1, -40, 0.5, -10)
            Switch.BackgroundColor3 = (State and Carbon.Theme.Accent) or Carbon.Theme.ControlBackground
            Switch.Text = ""
            Switch.AutoButtonColor = false
            Switch.Parent = Row
            UI:CreateCorner(Switch, 10)
            local Stroke = UI:CreateStroke(Switch, (State and Carbon.Theme.Accent) or Carbon.Theme.Border, 1)
            
            local Pill = Instance.new("Frame")
            Pill.Size = UDim2.new(0, 14, 0, 14)
            Pill.Position = UDim2.new(0, (State and 22) or 4, 0.5, -7)
            Pill.BackgroundColor3 = Carbon.Theme.TextMain
            Pill.BorderSizePixel = 0
            Pill.Parent = Switch
            UI:CreateCorner(Pill, 7)
            
            Switch.MouseButton1Click:Connect(function()
                State = not State
                UI:Tween(Pill, TweenInfo.new(0.15), {Position = UDim2.new(0, (State and 22) or 4, 0.5, -7)})
                UI:Tween(Switch, TweenInfo.new(0.15), {BackgroundColor3 = (State and Carbon.Theme.Accent) or Carbon.Theme.ControlBackground})
                Stroke.Color = (State and Carbon.Theme.Accent) or Carbon.Theme.Border
                callback(State)
            end)
        end
        
        function TabObj:CreateSlider(title, min, max, default, suffix, callback)
            local Row = CreateItemRow(TabObj.Page, title, TabObj.ElementIndex)
            TabObj.ElementIndex = TabObj.ElementIndex + 1
            suffix = suffix or ""
            
            local ValueLabel = Instance.new("TextLabel")
            ValueLabel.Size = UDim2.new(0, 60, 0, 20)
            ValueLabel.Position = UDim2.new(1, -60, 0.5, -10)
            ValueLabel.BackgroundTransparency = 1
            ValueLabel.Font = Enum.Font.GothamBold
            ValueLabel.Text = tostring(default) .. suffix
            ValueLabel.TextColor3 = Carbon.Theme.Accent
            ValueLabel.TextSize = 12
            ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
            ValueLabel.Parent = Row
            
            local Track = Instance.new("TextButton")
            Track.Size = UDim2.new(0, 130, 0, 4)
            Track.Position = UDim2.new(1, -200, 0.5, -2)
            Track.BackgroundColor3 = Carbon.Theme.ControlBackground
            Track.Text = ""
            Track.AutoButtonColor = false
            Track.Parent = Row
            UI:CreateCorner(Track, 2)
            
            local Fill = Instance.new("Frame")
            Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
            Fill.BackgroundColor3 = Carbon.Theme.Accent
            Fill.BorderSizePixel = 0
            Fill.Parent = Track
            
            local Thumb = Instance.new("Frame")
            Thumb.Size = UDim2.new(0, 10, 0, 10)
            Thumb.Position = UDim2.new((default - min) / (max - min), -5, 0.5, -5)
            Thumb.BackgroundColor3 = Carbon.Theme.TextMain
            Thumb.Parent = Track
            UI:CreateCorner(Thumb, 5)
            
            local Active = false
            local function Update(input)
                local pct = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * pct + 0.5)
                ValueLabel.Text = tostring(val) .. suffix
                Fill.Size = UDim2.new(pct, 0, 1, 0)
                Thumb.Position = UDim2.new(pct, -5, 0.5, -5)
                callback(val)
            end
            
            Track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Active = true; Update(input) end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if Active and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Active = false end
            end)
        end
        
        return TabObj
    end
    
    return WindowObj
end

-- Premium Map-Bound Seamless Radar Integration
function Carbon:CreateRadar(options)
    options = options or {}
    local MapZoom = options.Zoom or 88
    
    local RadarContainer = Instance.new("Frame")
    RadarContainer.Name = "RadarContainer"
    RadarContainer.Size = UDim2.new(0, 280, 0, 280)
    RadarContainer.Position = UDim2.new(0.5, 265, 0.5, -240)
    RadarContainer.BackgroundColor3 = self.Theme.Background
    RadarContainer.Parent = self.BaseGui
    UI:CreateCorner(RadarContainer, 10)
    UI:CreateStroke(RadarContainer, self.Theme.Border, 1)
    UI:EnableSmoothDrag(RadarContainer)

    local RadarCanvas = Instance.new("Frame")
    RadarCanvas.Size = UDim2.new(1, 0, 1, 0)
    RadarCanvas.Position = UDim2.new(0, 0, 0, 0)
    RadarCanvas.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
    RadarCanvas.ClipsDescendants = true
    RadarCanvas.Parent = RadarContainer
    UI:CreateCorner(RadarCanvas, 10)

    for i = 1, 4 do
        local V = Instance.new("Frame")
        V.Size = UDim2.new(0, 1, 1, 0)
        V.Position = UDim2.new(i * 0.2, 0, 0, 0)
        V.BackgroundColor3 = self.Theme.Border
        V.BackgroundTransparency = 0.5
        V.BorderSizePixel = 0
        V.Parent = RadarCanvas
        
        local H = Instance.new("Frame")
        H.Size = UDim2.new(1, 0, 0, 1)
        H.Position = UDim2.new(0, 0, i * 0.2, 0)
        H.BackgroundColor3 = self.Theme.Border
        H.BackgroundTransparency = 0.5
        H.BorderSizePixel = 0
        H.Parent = RadarCanvas
    end

    local function AddCardinalIndicator(text, pos)
        local Lbl = Instance.new("TextLabel")
        Lbl.Size = UDim2.new(0, 14, 0, 14)
        Lbl.Position = pos
        Lbl.AnchorPoint = Vector2.new(0.5, 0.5)
        Lbl.BackgroundTransparency = 1
        Lbl.Font = Enum.Font.GothamBold
        Lbl.Text = text
        Lbl.TextColor3 = self.Theme.TextDark
        Lbl.TextSize = 9
        Lbl.Parent = RadarCanvas
    end
    AddCardinalIndicator("N", UDim2.new(0.5, 0, 0, 14))
    AddCardinalIndicator("S", UDim2.new(0.5, 0, 1, -14))
    AddCardinalIndicator("W", UDim2.new(0, 14, 0.5, 0))
    AddCardinalIndicator("E", UDim2.new(1, -14, 0.5, 0))

    local VisualCone = Instance.new("ImageLabel")
    VisualCone.Name = "VisualCone"
    VisualCone.Size = UDim2.new(0, 160, 0, 160)
    VisualCone.AnchorPoint = Vector2.new(0.5, 0.5)
    VisualCone.Position = UDim2.new(0.5, 0, 0.5, 0)
    VisualCone.BackgroundTransparency = 1
    VisualCone.Image = "rbxassetid://12103138867"
    VisualCone.ImageColor3 = self.Theme.Accent
    VisualCone.ImageTransparency = 0.88
    VisualCone.ZIndex = 2
    VisualCone.Parent = RadarCanvas

    local CenterPivot = Instance.new("Frame")
    CenterPivot.Size = UDim2.new(0, 12, 0, 12)
    CenterPivot.Position = UDim2.new(0.5, 0, 0.5, 0)
    CenterPivot.BackgroundTransparency = 1
    CenterPivot.AnchorPoint = Vector2.new(0.5, 0.5)
    CenterPivot.ZIndex = 5
    CenterPivot.Parent = RadarCanvas

    local PivotArrow = Instance.new("ImageLabel")
    PivotArrow.Size = UDim2.new(1, 4, 1, 4)
    PivotArrow.Position = UDim2.new(0.5, 0, 0.5, 0)
    PivotArrow.AnchorPoint = Vector2.new(0.5, 0.5)
    PivotArrow.BackgroundTransparency = 1
    PivotArrow.Image = "rbxassetid://10747361730"
    PivotArrow.ImageColor3 = self.Theme.Accent
    PivotArrow.Parent = CenterPivot

    local Blips = {}
    local RadarActive = true

    local function UpdateRadarEngine()
        if not RadarActive then
            RadarContainer.Visible = false
            return
        end
        
        local Root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not Root then return end
        
        local CenterPos = Root.Position
        local Look = Camera.CFrame.LookVector
        local Angle = math.atan2(Look.X, Look.Z) + math.pi
        
        VisualCone.Rotation = math.deg(Angle) + 180
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local Char = player.Character
                local TRoot = Char and Char:FindFirstChild("HumanoidRootPart")
                local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
                
                if TRoot and Hum and Hum.Health > 0 then
                    local Blip = Blips[player]
                    if not Blip then
                        Blip = Instance.new("Frame")
                        Blip.Size = UDim2.new(0, 22, 0, 22)
                        Blip.AnchorPoint = Vector2.new(0.5, 0.5)
                        Blip.BackgroundTransparency = 1
                        Blip.ZIndex = 4
                        Blip.Parent = RadarCanvas
                        
                        local Stroke = UI:CreateStroke(Blip, Carbon.Theme.Accent, 1.5)
                        UI:CreateCorner(Blip, 11)
                        
                        local Thumb = Instance.new("ImageLabel")
                        Thumb.Size = UDim2.new(1, 0, 1, 0)
                        Thumb.BackgroundTransparency = 1
                        Thumb.Parent = Blip
                        UI:CreateCorner(Thumb, 11)
                        
                        task.spawn(function()
                            local s, r = pcall(function() return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
                            if s then Thumb.Image = r end
                        end)
                        
                        local Tag = Instance.new("TextLabel")
                        Tag.Size = UDim2.new(0, 80, 0, 12)
                        Tag.Position = UDim2.new(0.5, -40, 1, 2)
                        Tag.BackgroundTransparency = 1
                        Tag.Font = Enum.Font.GothamBold
                        Tag.Text = player.DisplayName
                        Tag.TextColor3 = Carbon.Theme.TextMain
                        Tag.TextSize = 9
                        Tag.Parent = Blip
                        
                        local Dist = Instance.new("TextLabel")
                        Dist.Size = UDim2.new(0, 40, 0, 12)
                        Dist.Position = UDim2.new(0.5, -20, 1, 12)
                        Dist.BackgroundTransparency = 1
                        Dist.Font = Enum.Font.GothamMedium
                        Dist.TextColor3 = Carbon.Theme.Accent
                        Dist.TextSize = 8
                        Dist.Parent = Blip
                        
                        Blips[player] = {Frame = Blip, DistText = Dist, StrokeBorder = Stroke}
                    end
                    
                    if player.Team then
                        Blips[player].StrokeBorder.Color = player.TeamColor.Color
                        Blips[player].DistText.TextColor3 = player.TeamColor.Color
                    else
                        Blips[player].StrokeBorder.Color = Carbon.Theme.Accent
                        Blips[player].DistText.TextColor3 = Carbon.Theme.Accent
                    end
                    
                    local Offset = TRoot.Position - CenterPos
                    local rx = Offset.X * math.cos(Angle) - Offset.Z * math.sin(Angle)
                    local rz = Offset.X * math.sin(Angle) + Offset.Z * math.cos(Angle)
                    
                    local RadX = RadarCanvas.AbsoluteSize.X / 2
                    local pX = (rx / MapZoom) * RadX
                    local pY = (rz / MapZoom) * (RadarCanvas.AbsoluteSize.Y / 2)
                    
                    if math.sqrt(pX^2 + pY^2) < RadX - 10 then
                        Blip.Frame.Visible = true
                        Blip.Frame.Position = UDim2.new(0.5, pX, 0.5, pY)
                        Blip.DistText.Text = math.floor(Offset.Magnitude) .. "m"
                    else
                        Blip.Frame.Visible = false
                    end
                else
                    if Blips[player] then Blips[player].Frame:Destroy(); Blips[player] = nil end
                end
            end
        end
        
        for p, b in pairs(Blips) do
            if not Players:FindFirstChild(p.Name) then b.Frame:Destroy(); Blips[p] = nil end
        end
    end

    local Connection = RunService.RenderStepped:Connect(UpdateRadarEngine)
    
    local RadarObj = {
        Container = RadarContainer,
        Canvas = RadarCanvas
    }
    
    function RadarObj:SetZoom(val)
        MapZoom = val
    end
    
    function RadarObj:SetVisible(state)
        RadarActive = state
        RadarContainer.Visible = state
    end
    
    function RadarObj:Destroy()
        Connection:Disconnect()
        RadarContainer:Destroy()
    end
    
    return RadarObj
end

return Carbon
