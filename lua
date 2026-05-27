-- ====================================================================
-- JOTEX HUB — MULTI-TOOL (AUTO KICK + REJOIN SAME SERVER + KICK + ALLOW)
-- ====================================================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local player = Players.LocalPlayer

-- // CONFIGURAÇÕES DO DETECTOR (ANTI "YOU STOLE")
local keyword = "you stole"
local autoKickMessage = "You stole brainrot flash tp v1.3\nDiscord https://discord.gg/qkRn5VG7ME"

local autoKickEnabled = false 
local guiConnections = {} 

-- // ARQUIVO DE SALVAMENTO
local ArchivoConfig = "JOTEXHUB_AutoKick_Config.json"

-- ========== FRIEND ALLOW LOGIC ==========
local RemoteIndex = {}
local RemoteObjects = {}

local packages = ReplicatedStorage:WaitForChild("Packages", 5)
if packages then
    local net = packages:WaitForChild("Net", 5)
    if net then
        local children = net:GetChildren()
        for i, obj in ipairs(children) do
            if obj:IsA("RemoteEvent") then
                local nextIndex = i + 1
                local nextObj = children[nextIndex]
                if nextObj then
                    RemoteIndex[obj.Name] = nextIndex
                    RemoteObjects[nextIndex] = nextObj
                end
            end
        end
    end
end

local function fireRemote(name, ...)
    local index = RemoteIndex[name]
    if index then
        local remote = RemoteObjects[index]
        if remote then
            remote:FireServer(...)
            return true
        end
    end
    return false
end

-- // FUNÇÕES DE PERSISTÊNCIA
local function GuardarAjustes(isMini, isActive, pos)
    local data = { 
        minimo = isMini, 
        active = isActive,
        posX = pos and pos.X.Scale or 0,
        posOffset = pos and pos.X.Offset or 15,
        posY = pos and pos.Y.Scale or 0,
        posYOffset = pos and pos.Y.Offset or 15
    }
    pcall(function() writefile(ArchivoConfig, HttpService:JSONEncode(data)) end)
end

-- // SISTEMA DE DETECÇÃO LOCAL DE TEXTO
local function hasKeyword(text)
    if typeof(text) ~= "string" then return false end
    return string.find(string.lower(text), keyword) ~= nil
end

local function triggerAutoKick()
    pcall(function()
        player:Kick(autoKickMessage)
    end)
end

local function limparConexoes()
    for _, conn in ipairs(guiConnections) do
        if conn then conn:Disconnect() end
    end
    table.clear(guiConnections)
end

local function scanGuiObjects(parent)
    if not autoKickEnabled then return end
    for _, obj in ipairs(parent:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            if hasKeyword(obj.Text) then
                triggerAutoKick()
                return
            end

            local conn = obj:GetPropertyChangedSignal("Text"):Connect(function()
                if autoKickEnabled and hasKeyword(obj.Text) then
                    triggerAutoKick()
                end
            end)
            table.insert(guiConnections, conn)
        end
    end
end

local function setupGuiWatcher(gui)
    if not autoKickEnabled then return end
    local conn = gui.DescendantAdded:Connect(function(desc)
        if autoKickEnabled and (desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox")) then
            if hasKeyword(desc.Text) then
                triggerAutoKick()
            end

            local txtConn = desc:GetPropertyChangedSignal("Text"):Connect(function()
                if autoKickEnabled and hasKeyword(desc.Text) then
                    triggerAutoKick()
                end
            end)
            table.insert(guiConnections, txtConn)
        end
    end)
    table.insert(guiConnections, conn)
end

local function ligarDetector()
    limparConexoes()
    for _, gui in ipairs(PlayerGui:GetChildren()) do
        setupGuiWatcher(gui)
    end
    local childAddedConn = PlayerGui.ChildAdded:Connect(function(gui)
        if autoKickEnabled then
            setupGuiWatcher(gui)
            scanGuiObjects(gui)
        end
    end)
    table.insert(guiConnections, childAddedConn)
    scanGuiObjects(PlayerGui)
end

-- // INTERFAZ GRÁFICA UNIFICADA
local function IniciarHub()
    if PlayerGui:FindFirstChild("JOTEXHUB_AutoKick") then
        PlayerGui:FindFirstChild("JOTEXHUB_AutoKick"):Destroy()
    end

    local hubMinimized = false
    local initialPos = UDim2.new(0, 15, 0, 15)
    
    if isfile(ArchivoConfig) then
        local s, r = pcall(function() return HttpService:JSONDecode(readfile(ArchivoConfig)) end)
        if s and r then 
            hubMinimized = r.minimo or false
            autoKickEnabled = r.active or false
            if r.posX then
                initialPos = UDim2.new(r.posX, r.posOffset, r.posY, r.posYOffset)
            end
            if autoKickEnabled then ligarDetector() end
        end
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "JOTEXHUB_AutoKick"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local Main = Instance.new("Frame", ScreenGui)
    Main.Size = hubMinimized and UDim2.new(0, 240, 0, 35) or UDim2.new(0, 240, 0, 215)
    Main.Position = initialPos
    Main.BackgroundColor3 = Color3.fromRGB(15, 17, 18)
    Main.BackgroundTransparency = 0.15
    Main.BorderSizePixel = 0
    Main.Active = true
    Main.Draggable = true
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    
    local VerdeNeonBorda = Color3.fromRGB(0, 200, 115)
    local VerdeTextoAceso = Color3.fromRGB(0, 230, 130)
    local VerdeBotaoFundo = Color3.fromRGB(24, 32, 28)
    local VermelhoSuave = Color3.fromRGB(220, 76, 76)
    
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = VerdeNeonBorda
    MainStroke.Thickness = 1.8

    -- TOP BAR
    local Top = Instance.new("Frame", Main)
    Top.Size = UDim2.new(1, 0, 0, 35)
    Top.BackgroundTransparency = 1

    local Title = Instance.new("TextLabel", Top)
    Title.Size = UDim2.new(0, 180, 1, 0)
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.Text = "JOTEX HUB"
    Title.TextColor3 = VerdeTextoAceso
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 13
    Title.BackgroundTransparency = 1
    Title.TextXAlignment = Enum.TextXAlignment.Left

    local MinBtn = Instance.new("TextButton", Top)
    MinBtn.Size = UDim2.new(0, 24, 0, 24)
    MinBtn.Position = UDim2.new(1, -32, 0.5, -12)
    MinBtn.Text = hubMinimized and "+" or "—"
    MinBtn.TextColor3 = Color3.new(0.95, 0.95, 0.95)
    MinBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 34)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.TextSize = 13
    Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", MinBtn).Color = VerdeNeonBorda

    -- CONTAINER INTERNO COM UI LIST LAYOUT
    local Content = Instance.new("Frame", Main)
    Content.Size = UDim2.new(1, 0, 1, -35)
    Content.Position = UDim2.new(0, 0, 0, 35)
    Content.BackgroundTransparency = 1
    Content.Visible = not hubMinimized

    local ListLayout = Instance.new("UIListLayout", Content)
    ListLayout.FillDirection = Enum.FillDirection.Vertical
    ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    ListLayout.Padding = UDim.new(0, 8)

    -- Espaçador inicial simples
    local Spacer = Instance.new("Frame", Content)
    Spacer.Size = UDim2.new(1, 0, 0, 2)
    Spacer.BackgroundTransparency = 1

    -- ================= SEÇÃO KICK =================
    local KickToggleBtn = Instance.new("TextButton", Content)
    KickToggleBtn.Size = UDim2.new(0.92, 0, 0, 32)
    KickToggleBtn.BackgroundColor3 = VerdeBotaoFundo
    KickToggleBtn.Text = "AUTO KICK: " .. (autoKickEnabled and "ON" or "OFF")
    KickToggleBtn.TextColor3 = autoKickEnabled and VerdeTextoAceso or VermelhoSuave
    KickToggleBtn.Font = Enum.Font.GothamBold
    KickToggleBtn.TextSize = 12
    Instance.new("UICorner", KickToggleBtn).CornerRadius = UDim.new(0, 6)
    local ToggleStroke = Instance.new("UIStroke", KickToggleBtn)
    ToggleStroke.Color = autoKickEnabled and VerdeNeonBorda or VermelhoSuave

    local ExtraContainer = Instance.new("Frame", Content)
    ExtraContainer.Size = UDim2.new(0.92, 0, 0, 32)
    ExtraContainer.BackgroundTransparency = 1
    local UIListHorizontal = Instance.new("UIListLayout", ExtraContainer)
    UIListHorizontal.FillDirection = Enum.FillDirection.Horizontal
    UIListHorizontal.HorizontalAlignment = Enum.HorizontalAlignment.Center
    UIListHorizontal.Padding = UDim.new(0, 8)

    local RejoinBtn = Instance.new("TextButton", ExtraContainer)
    RejoinBtn.Size = UDim2.new(0.48, 0, 1, 0)
    RejoinBtn.BackgroundColor3 = Color3.fromRGB(20, 25, 30)
    RejoinBtn.Text = "REJOIN"
    RejoinBtn.TextColor3 = Color3.fromRGB(100, 200, 255)
    RejoinBtn.Font = Enum.Font.GothamBold
    RejoinBtn.TextSize = 11
    Instance.new("UICorner", RejoinBtn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", RejoinBtn).Color = Color3.fromRGB(60, 120, 180)

    local LeaveBtn = Instance.new("TextButton", ExtraContainer)
    LeaveBtn.Size = UDim2.new(0.48, 0, 1, 0)
    LeaveBtn.BackgroundColor3 = Color3.fromRGB(32, 20, 20)
    LeaveBtn.Text = "KICK"
    LeaveBtn.TextColor3 = VermelhoSuave
    LeaveBtn.Font = Enum.Font.GothamBold
    LeaveBtn.TextSize = 11
    Instance.new("UICorner", LeaveBtn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", LeaveBtn).Color = VermelhoSuave

    -- Divisória Visual do Menu
    local Divider = Instance.new("Frame", Content)
    Divider.Size = UDim2.new(0.92, 0, 0, 1)
    Divider.BackgroundColor3 = Color3.fromRGB(35, 40, 45)
    Divider.BorderSizePixel = 0

    -- ================= SEÇÃO AIDEN ALLOW =================
    local AllowDisallowBtn = Instance.new("TextButton", Content)
    AllowDisallowBtn.Size = UDim2.new(0.92, 0, 0, 32)
    AllowDisallowBtn.BackgroundColor3 = VerdeBotaoFundo
    AllowDisallowBtn.Text = "Aiden Allow"
    AllowDisallowBtn.TextColor3 = VerdeTextoAceso
    AllowDisallowBtn.Font = Enum.Font.GothamBold
    AllowDisallowBtn.TextSize = 12
    Instance.new("UICorner", AllowDisallowBtn).CornerRadius = UDim.new(0, 6)
    
    local AllowStroke = Instance.new("UIStroke", AllowDisallowBtn)
    AllowStroke.Color = VerdeNeonBorda

    -- Divisória Visual para o Rodapé
    local BotDivider = Instance.new("Frame", Content)
    BotDivider.Size = UDim2.new(0.92, 0, 0, 1)
    BotDivider.BackgroundColor3 = Color3.fromRGB(35, 40, 45)
    BotDivider.BorderSizePixel = 0

    -- ================= RODAPÉ: DISCORD DA JOTEX HUB =================
    local DiscordFooter = Instance.new("TextLabel", Content)
    DiscordFooter.Size = UDim2.new(0.92, 0, 0, 16)
    DiscordFooter.BackgroundTransparency = 1
    DiscordFooter.Text = "https://discord.gg/qkRn5VG7ME"
    DiscordFooter.TextColor3 = VerdeTextoAceso
    DiscordFooter.Font = Enum.Font.SourceSansBold
    DiscordFooter.TextSize = 12
    DiscordFooter.TextTransparency = 0.3

    -- ================= INTERAÇÕES E CLIQUES =================
    MinBtn.MouseButton1Click:Connect(function()
        hubMinimized = not hubMinimized
        Content.Visible = not hubMinimized
        MinBtn.Text = hubMinimized and "+" or "—"
        Main:TweenSize(hubMinimized and UDim2.new(0, 240, 0, 35) or UDim2.new(0, 240, 0, 215), "Out", "Quad", 0.2, true)
        GuardarAjustes(hubMinimized, autoKickEnabled, Main.Position)
    end)

    KickToggleBtn.MouseButton1Click:Connect(function()
        autoKickEnabled = not autoKickEnabled
        KickToggleBtn.Text = "AUTO KICK: " .. (autoKickEnabled and "ON" or "OFF")
        KickToggleBtn.TextColor3 = autoKickEnabled and VerdeTextoAceso or VermelhoSuave
        ToggleStroke.Color = autoKickEnabled and VerdeNeonBorda or VermelhoSuave
        
        if autoKickEnabled then
            ligarDetector()
        else
            limparConexoes()
        end
        GuardarAjustes(hubMinimized, autoKickEnabled, Main.Position)
    end)

    -- SCRIPT DE REJOIN IGUALZINHO AO OUTRO ENVIADO (DIRETO E FUNCIONAL)
    RejoinBtn.MouseButton1Click:Connect(function()
        TeleportService:Teleport(game.PlaceId, player)
    end)

    LeaveBtn.MouseButton1Click:Connect(function()
        player:Kick("You used the kick.\nDiscord https://discord.gg/qkRn5VG7ME")
    end)

    AllowDisallowBtn.MouseButton1Click:Connect(function()
        AllowDisallowBtn.Text = "SENDING..."
        local fired = fireRemote("RE/PlotService/ToggleFriends") 
        task.wait(0.4)
        if fired then
            AllowDisallowBtn.Text = "ACTION SENT"
        else
            AllowDisallowBtn.Text = "FAILED"
        end
        task.wait(0.8)
        AllowDisallowBtn.Text = "Aiden Allow"
    end)
    
    Main:GetPropertyChangedSignal("Position"):Connect(function()
        GuardarAjustes(hubMinimized, autoKickEnabled, Main.Position)
    end)
end

IniciarHub()
