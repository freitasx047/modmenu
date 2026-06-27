--[[
    DARK ADMIN GUI - 100% FULLY FUNCTIONAL
    For Private Testing Only
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ============================================================
-- VARIÁVEIS GLOBAIS
-- ============================================================
local flying = false
local noclip = false
local aimbot = false
local speedHack = false
local superJump = false
local infiniteJump = false
local godMode = false
local espEnabled = false
local antiGravity = false
local invisible = false
local teleportOnClick = false
local freezePlayers = false
local ragdollPlayers = false
local explodePlayers = false
local blindPlayers = false
local loopKill = false
local autoFarm = false
local speedMultiplier = 1
local jumpMultiplier = 1
local walkSpeed = 50
local jumpPower = 150
local flySpeed = 50
local fovValue = 70
local farmRange = 50

-- ============================================================
-- VARIÁVEIS DE CONTROLE
-- ============================================================
local bodyVelocity = nil
local bodyGyro = nil
local espObjects = {}
local frozenPlayers = {}
local loopKillConnection = nil
local flyConnection = nil
local noclipConnection = nil
local godConnection = nil
local antiGravityConnection = nil
local aimbotConnection = nil
local espConnection = nil
local blindConnection = nil
local explodeConnection = nil
local autoFarmConnection = nil
local isFlyingActive = false

-- ============================================================
-- VARIÁVEIS DE UI
-- ============================================================
local isMinimized = false
local isDragging = false
local dragStart = nil
local startPos = nil
local miniButton = nil
local mainFrame = nil
local screenGui = nil
local tpConnection = nil

-- ============================================================
-- FUNÇÕES DE UTILIDADE
-- ============================================================
local function getChar()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        char = LocalPlayer.CharacterAdded:Wait()
    end
    return char
end

local function getHumanoid()
    local char = getChar()
    local hum = char:FindFirstChild("Humanoid")
    if not hum then
        hum = char:WaitForChild("Humanoid", 5)
    end
    return hum
end

local function getRoot()
    local char = getChar()
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
        root = char:WaitForChild("HumanoidRootPart", 5)
    end
    return root
end

local function getPlayers()
    local list = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(list, p)
        end
    end
    return list
end

local function getAlivePlayers()
    local list = {}
    for _, p in pairs(getPlayers()) do
        local c = p.Character
        if c and c:FindFirstChild("Humanoid") then
            local h = c:FindFirstChild("Humanoid")
            if h and h.Health > 0 then
                table.insert(list, p)
            end
        end
    end
    return list
end

local function getAliveNPCs()
    local list = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v ~= getChar() then
            local h = v:FindFirstChild("Humanoid")
            if h and h.Health > 0 and not Players:FindFirstChild(v.Name) then
                local root = v:FindFirstChild("HumanoidRootPart")
                if root then
                    table.insert(list, {Model = v, Humanoid = h, Root = root})
                end
            end
        end
    end
    return list
end

local function getClosestPlayer()
    local root = getRoot()
    if not root then return nil end
    local closest = nil
    local dist = math.huge
    for _, p in pairs(getAlivePlayers()) do
        local c = p.Character
        if c then
            local hr = c:FindFirstChild("HumanoidRootPart")
            if hr then
                local d = (hr.Position - root.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = p
                end
            end
        end
    end
    return closest
end

local function getClosestNPC()
    local root = getRoot()
    if not root then return nil end
    local closest = nil
    local dist = math.huge
    for _, npc in pairs(getAliveNPCs()) do
        if npc.Root then
            local d = (npc.Root.Position - root.Position).Magnitude
            if d < dist then
                dist = d
                closest = npc
            end
        end
    end
    return closest
end

-- ============================================================
-- FUNÇÃO DE LIMPEZA
-- ============================================================
local function cleanup()
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
    if godConnection then godConnection:Disconnect(); godConnection = nil end
    if antiGravityConnection then antiGravityConnection:Disconnect(); antiGravityConnection = nil end
    if aimbotConnection then aimbotConnection:Disconnect(); aimbotConnection = nil end
    if espConnection then espConnection:Disconnect(); espConnection = nil end
    if blindConnection then blindConnection:Disconnect(); blindConnection = nil end
    if explodeConnection then explodeConnection:Disconnect(); explodeConnection = nil end
    if autoFarmConnection then autoFarmConnection:Disconnect(); autoFarmConnection = nil end
    if loopKillConnection then loopKillConnection:Disconnect(); loopKillConnection = nil end
    
    if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    
    for _, v in pairs(espObjects) do 
        pcall(function() v:Destroy() end)
    end
    espObjects = {}
    
    for _, hr in pairs(frozenPlayers) do
        pcall(function() hr.Anchored = false end)
    end
    frozenPlayers = {}
end

-- ============================================================
-- SISTEMA DE FLY CORRIGIDO
-- ============================================================
local function startFly()
    local root = getRoot()
    if not root then return end
    
    local hum = getHumanoid()
    if hum then
        hum.PlatformStand = true
        hum.Sit = false
    end
    
    root.Velocity = Vector3.new()
    root.AssemblyLinearVelocity = Vector3.new()
    root.AssemblyAngularVelocity = Vector3.new()
    
    if bodyVelocity then bodyVelocity:Destroy() end
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bodyVelocity.Velocity = Vector3.new()
    bodyVelocity.Parent = root
    
    if bodyGyro then bodyGyro:Destroy() end
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root
    
    isFlyingActive = true
end

local function stopFly()
    local root = getRoot()
    local hum = getHumanoid()
    
    if hum then
        hum.PlatformStand = false
    end
    
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
    
    if bodyGyro then
        bodyGyro:Destroy()
        bodyGyro = nil
    end
    
    if root then
        root.Velocity = Vector3.new()
        root.AssemblyLinearVelocity = Vector3.new()
        root.AssemblyAngularVelocity = Vector3.new()
    end
    
    isFlyingActive = false
end

local function updateFly()
    if not flying or not isFlyingActive then 
        return 
    end
    
    local root = getRoot()
    if not root or not bodyVelocity or not bodyGyro then
        startFly()
        return
    end
    
    local hum = getHumanoid()
    if hum then
        hum.PlatformStand = true
        hum.Sit = false
    end
    
    local direction = Vector3.new()
    local cam = Workspace.CurrentCamera
    local camCFrame = cam.CFrame
    
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        direction = direction - camCFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        direction = direction + camCFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        direction = direction - camCFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        direction = direction + camCFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        direction = direction + Vector3.new(0, 1, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        direction = direction + Vector3.new(0, -1, 0)
    end
    
    if direction.Magnitude > 0 then
        direction = direction.Unit
        local speed = flySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            speed = speed * 2
        end
        
        bodyVelocity.Velocity = direction * speed
        root.AssemblyLinearVelocity = Vector3.new()
        
        if direction.Magnitude > 0.1 then
            local lookCFrame = CFrame.lookAt(root.Position, root.Position + direction)
            bodyGyro.CFrame = lookCFrame
        end
    else
        bodyVelocity.Velocity = Vector3.new()
        root.AssemblyLinearVelocity = Vector3.new()
    end
    
    root.Velocity = Vector3.new()
    root.AssemblyLinearVelocity = Vector3.new()
    root.AssemblyAngularVelocity = Vector3.new()
end

local function toggleFly(state)
    flying = state
    if flying then
        startFly()
        if not flyConnection then
            flyConnection = RunService.Heartbeat:Connect(updateFly)
        end
    else
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        stopFly()
    end
end

-- ============================================================
-- FUNÇÕES DAS FUNCIONALIDADES
-- ============================================================
local function toggleNoclip(state)
    noclip = state
    if noclip then
        if not noclipConnection then
            noclipConnection = RunService.Stepped:Connect(function()
                if not noclip then 
                    if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
                    return 
                end
                local char = getChar()
                if char then
                    for _, v in pairs(char:GetDescendants()) do
                        if v:IsA("BasePart") then
                            v.CanCollide = false
                        end
                    end
                end
            end)
        end
    else
        if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
        local char = getChar()
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end
    end
end

local function toggleSpeed(state)
    speedHack = state
    local h = getHumanoid()
    if h then
        if speedHack then
            h.WalkSpeed = walkSpeed * speedMultiplier
        else
            h.WalkSpeed = 16
        end
    end
end

local function toggleJump(state)
    superJump = state
    local h = getHumanoid()
    if h then
        if superJump then
            h.JumpPower = jumpPower * jumpMultiplier
        else
            h.JumpPower = 50
        end
    end
end

local function toggleGod(state)
    godMode = state
    if godMode then
        if not godConnection then
            godConnection = RunService.Heartbeat:Connect(function()
                if not godMode then 
                    if godConnection then godConnection:Disconnect(); godConnection = nil end
                    return 
                end
                local h = getHumanoid()
                if h and h.Health > 0 then
                    h.Health = h.MaxHealth
                end
            end)
        end
    else
        if godConnection then godConnection:Disconnect(); godConnection = nil end
    end
end

local function toggleAntiGravity(state)
    antiGravity = state
    if antiGravity then
        if not antiGravityConnection then
            antiGravityConnection = RunService.Heartbeat:Connect(function()
                if not antiGravity then 
                    if antiGravityConnection then antiGravityConnection:Disconnect(); antiGravityConnection = nil end
                    return 
                end
                local root = getRoot()
                if root then
                    root.Velocity = root.Velocity + Vector3.new(0, 30, 0)
                end
            end)
        end
    else
        if antiGravityConnection then antiGravityConnection:Disconnect(); antiGravityConnection = nil end
    end
end

local function toggleAimbot(state)
    aimbot = state
    if aimbot then
        if not aimbotConnection then
            aimbotConnection = RunService.Heartbeat:Connect(function()
                if not aimbot then 
                    if aimbotConnection then aimbotConnection:Disconnect(); aimbotConnection = nil end
                    return 
                end
                local root = getRoot()
                if not root then return end
                
                local target = getClosestPlayer()
                if target then
                    local c = target.Character
                    if c and c:FindFirstChild("HumanoidRootPart") then
                        local hr = c.HumanoidRootPart
                        local cam = Workspace.CurrentCamera
                        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, hr.Position)
                    end
                end
            end)
        end
    else
        if aimbotConnection then aimbotConnection:Disconnect(); aimbotConnection = nil end
    end
end

local function toggleESP(state)
    espEnabled = state
    if espEnabled then
        if not espConnection then
            espConnection = RunService.Heartbeat:Connect(function()
                if not espEnabled then 
                    if espConnection then espConnection:Disconnect(); espConnection = nil end
                    return 
                end
                
                for _, v in pairs(espObjects) do 
                    pcall(function() v:Destroy() end)
                end
                espObjects = {}
                
                local root = getRoot()
                if not root then return end
                
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        local c = p.Character
                        if c and c:FindFirstChild("HumanoidRootPart") then
                            local hr = c.HumanoidRootPart
                            local h = c:FindFirstChild("Humanoid")
                            if h and h.Health > 0 then
                                local d = (hr.Position - root.Position).Magnitude
                                if d < 300 then
                                    local box = Instance.new("BoxHandleAdornment")
                                    box.Size = Vector3.new(4, 6, 4)
                                    box.Adornee = hr
                                    box.Color3 = Color3.fromRGB(150, 0, 255)
                                    box.Transparency = 0.4
                                    box.ZIndex = 0
                                    box.Parent = hr
                                    table.insert(espObjects, box)
                                    
                                    local tag = Instance.new("BillboardGui")
                                    tag.Size = UDim2.new(0, 120, 0, 30)
                                    tag.Adornee = hr
                                    tag.StudsOffset = Vector3.new(0, 4, 0)
                                    tag.Parent = hr
                                    
                                    local lbl = Instance.new("TextLabel")
                                    lbl.Size = UDim2.new(1, 0, 1, 0)
                                    lbl.BackgroundTransparency = 1
                                    lbl.Text = p.Name
                                    lbl.TextColor3 = Color3.fromRGB(200, 150, 255)
                                    lbl.TextScaled = true
                                    lbl.Font = Enum.Font.GothamBold
                                    lbl.Parent = tag
                                    table.insert(espObjects, tag)
                                    
                                    local health = Instance.new("BillboardGui")
                                    health.Size = UDim2.new(0, 120, 0, 20)
                                    health.Adornee = hr
                                    health.StudsOffset = Vector3.new(0, 3, 0)
                                    health.Parent = hr
                                    
                                    local hlbl = Instance.new("TextLabel")
                                    hlbl.Size = UDim2.new(1, 0, 1, 0)
                                    hlbl.BackgroundTransparency = 1
                                    hlbl.Text = tostring(math.round(h.Health)) .. "❤️"
                                    hlbl.TextColor3 = Color3.fromRGB(255, 50, 50)
                                    hlbl.TextScaled = true
                                    hlbl.Font = Enum.Font.Gotham
                                    hlbl.Parent = health
                                    table.insert(espObjects, health)
                                end
                            end
                        end
                    end
                end
            end)
        end
    else
        if espConnection then espConnection:Disconnect(); espConnection = nil end
        for _, v in pairs(espObjects) do 
            pcall(function() v:Destroy() end)
        end
        espObjects = {}
    end
end

local function toggleLoopKill(state)
    loopKill = state
    if loopKill then
        if not loopKillConnection then
            loopKillConnection = RunService.Heartbeat:Connect(function()
                if not loopKill then 
                    if loopKillConnection then loopKillConnection:Disconnect(); loopKillConnection = nil end
                    return 
                end
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= getChar() then
                        local h = v:FindFirstChild("Humanoid")
                        if h and h.Health > 0 then
                            h.Health = 0
                        end
                    end
                end
            end)
        end
    else
        if loopKillConnection then loopKillConnection:Disconnect(); loopKillConnection = nil end
    end
end

local function toggleFreeze(state)
    freezePlayers = state
    if freezePlayers then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local c = p.Character
                if c and c:FindFirstChild("HumanoidRootPart") then
                    local hr = c.HumanoidRootPart
                    hr.Anchored = true
                    table.insert(frozenPlayers, hr)
                end
            end
        end
    else
        for _, hr in pairs(frozenPlayers) do
            if hr then 
                pcall(function() hr.Anchored = false end)
            end
        end
        frozenPlayers = {}
    end
end

local function toggleRagdoll(state)
    ragdollPlayers = state
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c = p.Character
            if c and c:FindFirstChild("Humanoid") then
                local h = c:FindFirstChild("Humanoid")
                h.PlatformStand = ragdollPlayers
            end
        end
    end
end

local function toggleExplode(state)
    explodePlayers = state
    if explodePlayers then
        if not explodeConnection then
            explodeConnection = RunService.Heartbeat:Connect(function()
                if not explodePlayers then 
                    if explodeConnection then explodeConnection:Disconnect(); explodeConnection = nil end
                    return 
                end
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        local c = p.Character
                        if c and c:FindFirstChild("HumanoidRootPart") then
                            local pos = c.HumanoidRootPart.Position
                            local exp = Instance.new("Explosion")
                            exp.Position = pos
                            exp.BlastRadius = 15
                            exp.BlastPressure = 3000
                            exp.Parent = Workspace
                            Debris:AddItem(exp, 0.1)
                        end
                    end
                end
            end)
        end
    else
        if explodeConnection then explodeConnection:Disconnect(); explodeConnection = nil end
    end
end

local function toggleBlind(state)
    blindPlayers = state
    if blindPlayers then
        if not blindConnection then
            blindConnection = RunService.Heartbeat:Connect(function()
                if not blindPlayers then 
                    if blindConnection then blindConnection:Disconnect(); blindConnection = nil end
                    return 
                end
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        local c = p.Character
                        if c and c:FindFirstChild("HumanoidRootPart") then
                            local fog = Instance.new("Part")
                            fog.Size = Vector3.new(25, 25, 25)
                            fog.Position = c.HumanoidRootPart.Position
                            fog.Anchored = true
                            fog.Transparency = 0.85
                            fog.Color = Color3.fromRGB(0, 0, 0)
                            fog.Material = Enum.Material.Neon
                            fog.Parent = Workspace
                            Debris:AddItem(fog, 0.1)
                        end
                    end
                end
            end)
        end
    else
        if blindConnection then blindConnection:Disconnect(); blindConnection = nil end
    end
end

local function toggleInvis(state)
    invisible = state
    local char = getChar()
    if char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Transparency = invisible and 1 or 0
            end
        end
    end
end

local function toggleAutoFarm(state)
    autoFarm = state
    if autoFarm then
        if not autoFarmConnection then
            autoFarmConnection = RunService.Heartbeat:Connect(function()
                if not autoFarm then 
                    if autoFarmConnection then autoFarmConnection:Disconnect(); autoFarmConnection = nil end
                    return 
                end
                local root = getRoot()
                if not root then return end
                
                local target = getClosestNPC()
                if target and target.Root then
                    local dist = (target.Root.Position - root.Position).Magnitude
                    if dist < farmRange then
                        target.Humanoid.Health = target.Humanoid.Health - 10
                    else
                        root.CFrame = CFrame.new(root.Position, target.Root.Position)
                        local vel = (target.Root.Position - root.Position).Unit * 50
                        root.Velocity = Vector3.new(vel.X, root.Velocity.Y, vel.Z)
                    end
                end
            end)
        end
    else
        if autoFarmConnection then autoFarmConnection:Disconnect(); autoFarmConnection = nil end
    end
end

local function toggleTeleport(state)
    teleportOnClick = state
    if teleportOnClick then
        if tpConnection then tpConnection:Disconnect() end
        tpConnection = Mouse.Button1Down:Connect(function()
            if teleportOnClick then
                local target = Mouse.Target
                if target then
                    local root = getRoot()
                    if root then
                        root.CFrame = CFrame.new(target.Position + Vector3.new(0, 2, 0))
                    end
                end
            end
        end)
    else
        if tpConnection then tpConnection:Disconnect(); tpConnection = nil end
    end
end

-- ============================================================
-- INFINITE JUMP
-- ============================================================
UserInputService.JumpRequest:Connect(function()
    if infiniteJump then
        local h = getHumanoid()
        if h and h:GetState() ~= Enum.HumanoidStateType.Dead then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ============================================================
-- CRIAÇÃO DA GUI
-- ============================================================
screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdminGUI"
screenGui.Parent = LocalPlayer.PlayerGui
screenGui.ResetOnSpawn = false

-- Botão Mini (Bolinha)
miniButton = Instance.new("ImageButton")
miniButton.Size = UDim2.new(0, 55, 0, 55)
miniButton.Position = UDim2.new(0, 20, 0, 100)
miniButton.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
miniButton.BackgroundTransparency = 0.1
miniButton.Image = "rbxassetid://6031090982"
miniButton.ImageColor3 = Color3.fromRGB(200, 150, 255)
miniButton.ScaleType = Enum.ScaleType.Fit
miniButton.Visible = false
miniButton.Parent = screenGui

local miniBorder = Instance.new("Frame")
miniBorder.Size = UDim2.new(1, 2, 1, 2)
miniBorder.Position = UDim2.new(0, -1, 0, -1)
miniBorder.BackgroundTransparency = 1
miniBorder.BorderSizePixel = 2
miniBorder.BorderColor3 = Color3.fromRGB(120, 0, 255)
miniBorder.Parent = miniButton

local miniBorderCorner = Instance.new("UICorner")
miniBorderCorner.CornerRadius = UDim.new(1, 0)
miniBorderCorner.Parent = miniBorder

local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(1, 0)
miniCorner.Parent = miniButton

local miniGlow = Instance.new("Frame")
miniGlow.Size = UDim2.new(1, 0, 1, 0)
miniGlow.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
miniGlow.BackgroundTransparency = 0.9
miniGlow.BorderSizePixel = 0
miniGlow.Parent = miniButton

local miniGlowCorner = Instance.new("UICorner")
miniGlowCorner.CornerRadius = UDim.new(1, 0)
miniGlowCorner.Parent = miniGlow

local miniText = Instance.new("TextLabel")
miniText.Size = UDim2.new(1, 0, 1, 0)
miniText.BackgroundTransparency = 1
miniText.Text = "⚡"
miniText.TextColor3 = Color3.fromRGB(255, 255, 255)
miniText.TextScaled = true
miniText.Font = Enum.Font.GothamBold
miniText.Parent = miniButton

-- Frame Principal
mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 450, 0, 700)
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
mainFrame.BackgroundTransparency = 0.02
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local Glass = Instance.new("Frame")
Glass.Size = UDim2.new(1, 0, 1, 0)
Glass.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
Glass.BackgroundTransparency = 0.8
Glass.Parent = mainFrame

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = mainFrame

local Border = Instance.new("Frame")
Border.Size = UDim2.new(1, 2, 1, 2)
Border.Position = UDim2.new(0, -1, 0, -1)
Border.BackgroundTransparency = 1
Border.BorderSizePixel = 2
Border.BorderColor3 = Color3.fromRGB(120, 0, 255)
Border.Parent = mainFrame

local BorderCorner = Instance.new("UICorner")
BorderCorner.CornerRadius = UDim.new(0, 13)
BorderCorner.Parent = Border

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 45)
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
TitleBar.BackgroundTransparency = 0.2
TitleBar.BorderSizePixel = 0
TitleBar.Parent = mainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

local Grad = Instance.new("UIGradient")
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 0, 80)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 0, 150)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 0, 80))
})
Grad.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 50, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ DARK PANEL v3.0 ⚡"
Title.TextColor3 = Color3.fromRGB(200, 150, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
Title.TextStrokeTransparency = 0.3
Title.Parent = TitleBar

local MinBtn = Instance.new("ImageButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -80, 0, 8)
MinBtn.BackgroundTransparency = 1
MinBtn.Image = "rbxassetid://6031090982"
MinBtn.ImageColor3 = Color3.fromRGB(200, 150, 255)
MinBtn.Parent = TitleBar

local CloseBtn = Instance.new("ImageButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -42, 0, 8)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Image = "rbxassetid://6031091063"
CloseBtn.ImageColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Parent = TitleBar

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -12, 1, -55)
ScrollFrame.Position = UDim2.new(0, 6, 0, 50)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 0, 200)
ScrollFrame.Parent = mainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = ScrollFrame

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)
end)

-- ============================================================
-- FUNÇÕES DE UI
-- ============================================================
local function createCategory(name)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 410, 0, 28)
    Frame.BackgroundTransparency = 1
    Frame.Parent = ScrollFrame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = "── " .. name .. " ──"
    Label.TextColor3 = Color3.fromRGB(150, 100, 255)
    Label.TextScaled = true
    Label.Font = Enum.Font.GothamBold
    Label.Parent = Frame
end

local function createToggle(name, callback, default, icon, color)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 410, 0, 42)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
    Frame.BackgroundTransparency = 0.3
    Frame.BorderSizePixel = 0
    Frame.Parent = ScrollFrame

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Hover = Instance.new("Frame")
    Hover.Size = UDim2.new(1, 0, 1, 0)
    Hover.BackgroundColor3 = Color3.fromRGB(100, 0, 200)
    Hover.BackgroundTransparency = 0.95
    Hover.BorderSizePixel = 0
    Hover.Parent = Frame
    local HCorner = Instance.new("UICorner")
    HCorner.CornerRadius = UDim.new(0, 6)
    HCorner.Parent = Hover

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 28, 0, 28)
    IconLabel.Position = UDim2.new(0, 6, 0, 7)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Text = icon or "⚡"
    IconLabel.TextColor3 = Color3.fromRGB(200, 150, 255)
    IconLabel.TextScaled = true
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0, 200, 0, 28)
    Label.Position = UDim2.new(0, 38, 0, 7)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 210, 240)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextScaled = true
    Label.Font = Enum.Font.Gotham
    Label.Parent = Frame

    local Toggle = Instance.new("Frame")
    Toggle.Size = UDim2.new(0, 48, 0, 24)
    Toggle.Position = UDim2.new(1, -54, 0, 9)
    Toggle.BackgroundColor3 = Color3.fromRGB(40, 35, 50)
    Toggle.BorderSizePixel = 0
    Toggle.Parent = Frame

    local TCorner = Instance.new("UICorner")
    TCorner.CornerRadius = UDim.new(1, 0)
    TCorner.Parent = Toggle

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 18, 0, 18)
    Circle.Position = UDim2.new(0, 3, 0, 3)
    Circle.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    Circle.BorderSizePixel = 0
    Circle.Parent = Toggle

    local CCircle = Instance.new("UICorner")
    CCircle.CornerRadius = UDim.new(1, 0)
    CCircle.Parent = Circle

    local state = default or false
    local accent = color or Color3.fromRGB(150, 0, 255)

    local function update(s)
        state = s
        if state then
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = accent}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(0, 27, 0, 3)}):Play()
            TweenService:Create(Hover, TweenInfo.new(0.15), {BackgroundTransparency = 0.9}):Play()
        else
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 35, 50)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0, 3)}):Play()
            TweenService:Create(Hover, TweenInfo.new(0.15), {BackgroundTransparency = 0.95}):Play()
        end
        if callback then callback(state) end
    end

    local Btn = Instance.new("ImageButton")
    Btn.Size = UDim2.new(1, 0, 1, 0)
    Btn.BackgroundTransparency = 1
    Btn.Parent = Frame
    Btn.MouseButton1Click:Connect(function()
        update(not state)
    end)

    Frame.MouseEnter:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.15), {BackgroundTransparency = 0.1}):Play()
    end)
    Frame.MouseLeave:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play()
    end)

    update(state)
    return update
end

local function createSlider(name, min, max, default, callback, icon)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 410, 0, 55)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
    Frame.BackgroundTransparency = 0.3
    Frame.BorderSizePixel = 0
    Frame.Parent = ScrollFrame

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 24, 0, 24)
    IconLabel.Position = UDim2.new(0, 6, 0, 4)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Text = icon or "📊"
    IconLabel.TextColor3 = Color3.fromRGB(200, 150, 255)
    IconLabel.TextScaled = true
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0, 140, 0, 18)
    Label.Position = UDim2.new(0, 34, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 210, 240)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextScaled = true
    Label.Font = Enum.Font.Gotham
    Label.Parent = Frame

    local Value = Instance.new("TextLabel")
    Value.Size = UDim2.new(0, 45, 0, 18)
    Value.Position = UDim2.new(1, -52, 0, 4)
    Value.BackgroundTransparency = 1
    Value.Text = tostring(default)
    Value.TextColor3 = Color3.fromRGB(150, 100, 255)
    Value.TextScaled = true
    Value.Font = Enum.Font.GothamBold
    Value.Parent = Frame

    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(0, 320, 0, 5)
    Track.Position = UDim2.new(0, 34, 0, 34)
    Track.BackgroundColor3 = Color3.fromRGB(40, 35, 50)
    Track.BorderSizePixel = 0
    Track.Parent = Frame

    local TCorner = Instance.new("UICorner")
    TCorner.CornerRadius = UDim.new(1, 0)
    TCorner.Parent = Track

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
    Fill.BorderSizePixel = 0
    Fill.Parent = Track

    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(1, 0)
    FCorner.Parent = Fill

    local Handle = Instance.new("Frame")
    Handle.Size = UDim2.new(0, 16, 0, 16)
    Handle.Position = UDim2.new((default - min) / (max - min), -8, 0, -5.5)
    Handle.BackgroundColor3 = Color3.fromRGB(200, 150, 255)
    Handle.BorderSizePixel = 0
    Handle.Parent = Track

    local HCorner = Instance.new("UICorner")
    HCorner.CornerRadius = UDim.new(1, 0)
    HCorner.Parent = Handle

    local dragging = false
    local val = default

    local function update(input)
        local pos = input.Position.X - Track.AbsolutePosition.X
        local width = Track.AbsoluteSize.X
        if width <= 0 then return end
        local newVal = math.clamp((pos / width) * (max - min) + min, min, max)
        val = math.round(newVal)
        local pct = (val - min) / (max - min)
        Fill.Size = UDim2.new(pct, 0, 1, 0)
        Handle.Position = UDim2.new(pct, -8, 0, -5.5)
        Value.Text = tostring(val)
        if callback then callback(val) end
    end

    Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)

    return function() return val end
end

local function createAction(name, callback, icon, color)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 410, 0, 40)
    Frame.BackgroundColor3 = color or Color3.fromRGB(60, 0, 120)
    Frame.BackgroundTransparency = 0.2
    Frame.BorderSizePixel = 0
    Frame.Parent = ScrollFrame

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 28, 0, 28)
    IconLabel.Position = UDim2.new(0, 6, 0, 6)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Text = icon or "⚡"
    IconLabel.TextColor3 = Color3.fromRGB(200, 150, 255)
    IconLabel.TextScaled = true
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0, 260, 0, 28)
    Label.Position = UDim2.new(0, 38, 0, 6)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 210, 240)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextScaled = true
    Label.Font = Enum.Font.GothamBold
    Label.Parent = Frame

    local Arrow = Instance.new("TextLabel")
    Arrow.Size = UDim2.new(0, 24, 0, 24)
    Arrow.Position = UDim2.new(1, -34, 0, 8)
    Arrow.BackgroundTransparency = 1
    Arrow.Text = "→"
    Arrow.TextColor3 = Color3.fromRGB(150, 100, 255)
    Arrow.TextScaled = true
    Arrow.Font = Enum.Font.GothamBold
    Arrow.Parent = Frame

    local Btn = Instance.new("ImageButton")
    Btn.Size = UDim2.new(1, 0, 1, 0)
    Btn.BackgroundTransparency = 1
    Btn.Parent = Frame
    Btn.MouseButton1Click:Connect(callback)

    Frame.MouseEnter:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.15), {BackgroundTransparency = 0.05}):Play()
        TweenService:Create(Arrow, TweenInfo.new(0.15), {Position = UDim2.new(1, -24, 0, 8)}):Play()
    end)
    Frame.MouseLeave:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.15), {BackgroundTransparency = 0.2}):Play()
        TweenService:Create(Arrow, TweenInfo.new(0.15), {Position = UDim2.new(1, -34, 0, 8)}):Play()
    end)
end

-- ============================================================
-- CRIAÇÃO DOS ELEMENTOS UI
-- ============================================================
createCategory("🛸 MOVEMENT")

local flyToggle = createToggle("FLY MODE", toggleFly, false, "✈️", Color3.fromRGB(0, 200, 255))
local noclipToggle = createToggle("NOCLIP", toggleNoclip, false, "🔮", Color3.fromRGB(180, 0, 255))
local speedToggle = createToggle("SPEED HACK", toggleSpeed, false, "💨", Color3.fromRGB(255, 150, 0))
local jumpToggle = createToggle("SUPER JUMP", toggleJump, false, "⬆️", Color3.fromRGB(0, 255, 150))
local infJumpToggle = createToggle("INFINITE JUMP", function(s) infiniteJump = s end, false, "🔄", Color3.fromRGB(255, 0, 200))
local gravityToggle = createToggle("ANTI GRAVITY", toggleAntiGravity, false, "🌌", Color3.fromRGB(100, 200, 255))

createCategory("⚔️ COMBAT")

local aimbotToggle = createToggle("AIMBOT", toggleAimbot, false, "🎯", Color3.fromRGB(255, 50, 50))
local godToggle = createToggle("GOD MODE", toggleGod, false, "🛡️", Color3.fromRGB(255, 200, 0))
local espToggle = createToggle("ESP", toggleESP, false, "👁️", Color3.fromRGB(50, 255, 50))
local loopKillToggle = createToggle("LOOP KILL ALL", toggleLoopKill, false, "☠️", Color3.fromRGB(255, 0, 0))
local autoFarmToggle = createToggle("AUTO FARM", toggleAutoFarm, false, "🌾", Color3.fromRGB(0, 255, 100))

createCategory("🎭 TROLL OPTIONS")

local freezeToggle = createToggle("FREEZE PLAYERS", toggleFreeze, false, "🧊", Color3.fromRGB(0, 200, 255))
local ragdollToggle = createToggle("RAGDOLL PLAYERS", toggleRagdoll, false, "🦴", Color3.fromRGB(200, 150, 0))
local explodeToggle = createToggle("EXPLODE PLAYERS", toggleExplode, false, "💥", Color3.fromRGB(255, 100, 0))
local blindToggle = createToggle("BLIND PLAYERS", toggleBlind, false, "👁️‍🗨️", Color3.fromRGB(100, 0, 200))
local invisToggle = createToggle("INVISIBILITY", toggleInvis, false, "👻", Color3.fromRGB(200, 100, 255))
local teleportToggle = createToggle("TELEPORT ON CLICK", toggleTeleport, false, "🌀", Color3.fromRGB(0, 255, 200))

createCategory("⚙️ SETTINGS")

local speedSlider = createSlider("Walk Speed", 16, 200, 50, function(v)
    walkSpeed = v
    if speedHack then
        local h = getHumanoid()
        if h then h.WalkSpeed = walkSpeed * speedMultiplier end
    end
end, "💨")

local jumpSlider = createSlider("Jump Power", 50, 600, 150, function(v)
    jumpPower = v
    if superJump then
        local h = getHumanoid()
        if h then h.JumpPower = jumpPower * jumpMultiplier end
    end
end, "⬆️")

local flySlider = createSlider("Fly Speed", 10, 300, 50, function(v)
    flySpeed = v
end, "✈️")

local fovSlider = createSlider("Field of View", 30, 150, 70, function(v)
    fovValue = v
    Workspace.CurrentCamera.FieldOfView = fovValue
end, "👁️")

local speedMultiSlider = createSlider("Speed Multiplier", 1, 10, 1, function(v)
    speedMultiplier = v
    if speedHack then
        local h = getHumanoid()
        if h then h.WalkSpeed = walkSpeed * speedMultiplier end
    end
end, "⚡")

local jumpMultiSlider = createSlider("Jump Multiplier", 1, 10, 1, function(v)
    jumpMultiplier = v
    if superJump then
        local h = getHumanoid()
        if h then h.JumpPower = jumpPower * jumpMultiplier end
    end
end, "⭐")

local farmSlider = createSlider("Farm Range", 10, 200, 50, function(v)
    farmRange = v
end, "🌾")

createCategory("🎯 ACTIONS")

createAction("Reset Character", function()
    local char = getChar()
    if char then
        char:BreakJoints()
        task.wait(0.5)
        local h = getHumanoid()
        if h then h.Health = h.MaxHealth end
    end
end, "🔄", Color3.fromRGB(255, 150, 0))

createAction("Kill All NPCs", function()
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= getChar() then
            local h = v:FindFirstChild("Humanoid")
            if h then h.Health = 0 end
        end
    end
end, "💀", Color3.fromRGB(255, 0, 0))

createAction("Kill All Players", function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c = p.Character
            if c and c:FindFirstChild("Humanoid") then
                local h = c:FindFirstChild("Humanoid")
                if h then h.Health = 0 end
            end
        end
    end
end, "🗡️", Color3.fromRGB(255, 50, 0))

createAction("Spawn Neon Part", function()
    local root = getRoot()
    if not root then return end
    for i = 1, 5 do
        local p = Instance.new("Part")
        p.Size = Vector3.new(5, 5, 5)
        p.Position = root.Position + root.CFrame.LookVector * (10 + i * 3) + Vector3.new(0, 2, 0)
        p.Anchored = true
        p.BrickColor = BrickColor.Random()
        p.Material = Enum.Material.Neon
        p.Transparency = 0.1
        p.Parent = Workspace
        Debris:AddItem(p, 30)
    end
end, "🪄", Color3.fromRGB(0, 255, 255))

createAction("Toggle Day/Night", function()
    if Lighting.Brightness > 0.5 then
        TweenService:Create(Lighting, TweenInfo.new(2), {Brightness = 0.1, ClockTime = 0}):Play()
        TweenService:Create(Lighting, TweenInfo.new(2), {Ambient = Color3.fromRGB(20, 0, 40)}):Play()
    else
        TweenService:Create(Lighting, TweenInfo.new(2), {Brightness = 1, ClockTime = 14}):Play()
        TweenService:Create(Lighting, TweenInfo.new(2), {Ambient = Color3.fromRGB(127, 127, 127)}):Play()
    end
end, "💡", Color3.fromRGB(255, 255, 0))

createAction("Clear All Parts", function()
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Part") and v.Name ~= "Baseplate" then
            v:Destroy()
        end
    end
end, "🧹", Color3.fromRGB(255, 100, 200))

createAction("Spawn Zombies", function()
    for i = 1, 10 do
        local root = getRoot()
        if not root then break end
        local zombie = Instance.new("Model")
        zombie.Name = "Zombie_" .. i
        zombie.Parent = Workspace
        
        local hr = Instance.new("Part")
        hr.Size = Vector3.new(2, 2, 1)
        hr.Position = root.Position + Vector3.new(math.random(-30, 30), 5, math.random(-30, 30))
        hr.Anchored = false
        hr.Parent = zombie
        
        local hum = Instance.new("Humanoid")
        hum.Parent = zombie
        
        local head = Instance.new("Part")
        head.Size = Vector3.new(1, 1, 1)
        head.Position = hr.Position + Vector3.new(0, 2, 0)
        head.Parent = zombie
        
        local weld = Instance.new("Weld")
        weld.Part0 = hr
        weld.Part1 = head
        weld.C0 = CFrame.new(0, 2, 0)
        weld.Parent = hr
        
        hum.WalkSpeed = math.random(10, 25)
        hum.JumpPower = 0
        hum.MaxHealth = 50
        hum.Health = 50
        
        hr.Name = "HumanoidRootPart"
        head.Name = "Head"
    end
end, "🧟", Color3.fromRGB(0, 255, 100))

createAction("Heal All Players", function()
    for _, p in pairs(Players:GetPlayers()) do
        local c = p.Character
        if c and c:FindFirstChild("Humanoid") then
            local h = c:FindFirstChild("Humanoid")
            if h then h.Health = h.MaxHealth end
        end
    end
end, "💚", Color3.fromRGB(0, 255, 0))

createAction("Teleport to Random", function()
    local root = getRoot()
    if not root then return end
    local pos = Vector3.new(math.random(-500, 500), 50, math.random(-500, 500))
    root.CFrame = CFrame.new(pos)
end, "🌀", Color3.fromRGB(0, 200, 255))

createAction("Rainbow Sky", function()
    local hue = 0
    spawn(function()
        for i = 1, 100 do
            hue = hue + 0.01
            if hue > 1 then hue = 0 end
            local color = Color3.fromHSV(hue, 0.8, 0.8)
            Lighting.Sky:SetAttribute("Color", color)
            Lighting.Ambient = color
            task.wait(0.05)
        end
    end)
end, "🌈", Color3.fromRGB(255, 100, 255))

createAction("Big Head Mode", function()
    for _, p in pairs(Players:GetPlayers()) do
        local c = p.Character
        if c and c:FindFirstChild("Head") then
            local head = c.Head
            head.Size = Vector3.new(4, 4, 4)
        end
    end
end, "📏", Color3.fromRGB(255, 200, 0))

-- ============================================================
-- FUNÇÕES DE MINIMIZAR/RESTAURAR
-- ============================================================
local function minimizePanel()
    isMinimized = true
    mainFrame.Visible = false
    miniButton.Visible = true
    TweenService:Create(miniButton, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
        Size = UDim2.new(0, 55, 0, 55)
    }):Play()
end

local function restorePanel()
    isMinimized = false
    mainFrame.Visible = true
    miniButton.Visible = false
    TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
        Size = UDim2.new(0, 450, 0, 700)
    }):Play()
end

-- ============================================================
-- DRAG DO BOTÃO MINI
-- ============================================================
miniButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = true
        dragStart = input.Position
        startPos = miniButton.Position
    end
end)

miniButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        local newX = startPos.X.Offset + delta.X
        local newY = startPos.Y.Offset + delta.Y
        
        newX = math.clamp(newX, 0, 1920 - 55)
        newY = math.clamp(newY, 0, 1080 - 55)
        
        miniButton.Position = UDim2.new(0, newX, 0, newY)
    end
end)

miniButton.MouseButton1Click:Connect(function()
    if not isDragging then
        restorePanel()
    end
end)

-- ============================================================
-- BOTÕES DE MINIMIZAR E FECHAR
-- ============================================================
MinBtn.MouseButton1Click:Connect(function()
    minimizePanel()
end)

CloseBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    miniButton.Visible = false
end)

-- ============================================================
-- DRAG DA JANELA PRINCIPAL
-- ============================================================
local dragFrame = false
local dragStartPos = nil
local startFramePos = nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragFrame = true
        dragStartPos = input.Position
        startFramePos = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragFrame and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStartPos
        mainFrame.Position = UDim2.new(startFramePos.X.Scale, startFramePos.X.Offset + delta.X, startFramePos.Y.Scale, startFramePos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragFrame = false
    end
end)

-- ============================================================
-- KEYBINDS
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F and input.UserInputType == Enum.UserInputType.Keyboard then
        toggleFly(not flying)
    end
    
    if input.KeyCode == Enum.KeyCode.G and input.UserInputType == Enum.UserInputType.Keyboard then
        toggleGod(not godMode)
    end
    
    if input.KeyCode == Enum.KeyCode.X and input.UserInputType == Enum.UserInputType.Keyboard then
        local root = getRoot()
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, 50, 0)
        end
    end
    
    if input.KeyCode == Enum.KeyCode.Z and input.UserInputType == Enum.UserInputType.Keyboard then
        local root = getRoot()
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, -50, 0)
        end
    end
    
    if input.KeyCode == Enum.KeyCode.M and input.UserInputType == Enum.UserInputType.Keyboard then
        if isMinimized then
            restorePanel()
        else
            minimizePanel()
        end
    end
end)

-- ============================================================
-- RESET ON DEATH
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function()
    cleanup()
    flying = false
    noclip = false
    aimbot = false
    speedHack = false
    superJump = false
    infiniteJump = false
    godMode = false
    espEnabled = false
    antiGravity = false
    invisible = false
    teleportOnClick = false
    freezePlayers = false
    ragdollPlayers = false
    explodePlayers = false
    blindPlayers = false
    loopKill = false
    autoFarm = false
    isFlyingActive = false
end)

-- ============================================================
-- PRINT STATUS
-- ============================================================
print("═══════════════════════════════════════════════")
print("⚡ DARK ADMIN PANEL v3.0 ⚡")
print("═══════════════════════════════════════════════")
print("🔒 For Private Testing Only")
print("📜 Scroll to see all options")
print("🎭 Troll options included!")
print("💀 Have fun!")
print("")
print("⌨️ KEYBINDS:")
print("  [F] - Toggle Fly (SEM QUEDAS!)")
print("  [G] - Toggle God Mode")
print("  [X] - Teleport Up")
print("  [Z] - Teleport Down")
print("  [M] - Minimize/Restore Panel")
print("  [CTRL] + Movimento - Sprint no fly")
print("")
print("🔘 Click the ⚡ button to restore the panel")
print("═══════════════════════════════════════════════")