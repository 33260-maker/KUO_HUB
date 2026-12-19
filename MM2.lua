local KuoHub = loadstring(game:HttpGet("https://raw.githubusercontent.com/33260-maker/ITKuo/refs/heads/main/KuoHub-GUI.lua"))()

local Window = KuoHub:MakeWindow({
    Title = "Kuo Hub | MM2 [Beta]",
})

Window:AddMinimizeButton({
    Button = {
        Image = "rbxassetid://126460540157931",
        BackgroundTransparency = 0
    },
    Position = UDim2.new(0,20,0.5,-25)
})
  
local Home = Window:Tab("Home")  
  
local Combat = Window:MakeTab({"Combat","sword"})  

local Info = Window:MakeTab({"System","history"})

local Fling =Window:MakeTab({"Fling","apple"})

local Setting = Window:MakeTab({"Setting", "Settings"})
  
Home:Section("Main")  
  
repeat task.wait() until game:IsLoaded()  
  
--// SERVICES  
local Players = game:GetService("Players")  
local UIS = game:GetService("UserInputService")  
local RunService = game:GetService("RunService")  
  
local player = Players.LocalPlayer  
  
--// CHARACTER  
local character = player.Character or player.CharacterAdded:Wait()  
local humanoid = character:WaitForChild("Humanoid")  
local root = character:WaitForChild("HumanoidRootPart")  
  
--// SETTINGS    
local speed = 60
local walkSpeed = 16
local ESP_ENABLED = false  
local AUTO_WARP_GUN = false  
local INFINITE_JUMP = false  
local AIMLOCK = false  
local LOCK_TARGET = nil  
local NOCLIP = false  
local AUTO_SHOOT = false  
local AUTO_KNIFE = false  
local KILL_AURA = false    
local AUTO_COIN_COLLECT = false  
local CHAT_ANNOUNCE = false  
local Anti_Pling = false  
local AUTO_PUSH = false  
local AUTO_LEECH_MURDER = false  
local LOOP_DELAY = 0.1  
local lastKnifeEquip = 0  
local lastGunEquip = 0  
local gotGunThisRound = false  
local wasInvisibleBeforeWarp = false
local invisible = false -- shared state for Auto Warp Gun and Invisible Mode
local SAFE_DISTANCE_GUN = 2  
local GunESP = false  
local Shot_AURA = false  
local Custom = false
local R, G, B = 190, 70, 255
  
-- =========================  
-- FLY  
-- =========================  
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

--==================================================
-- SETTINGS
--==================================================

local speed = 60
local TOGGLE_KEY = Enum.KeyCode.F

--==================================================
-- VARIABLES
--==================================================

local Character
local Humanoid
local Root
local Animator
local AnimateScript

local Flying = false

local BodyVelocity
local BodyGyro
local IdleTrack

local PCKeys = {
	W = false,
	A = false,
	S = false,
	D = false,
	Up = false,
	Down = false
}

--==================================================
-- CHARACTER SETUP
--==================================================

local function SetupCharacter()
	Character = Player.Character or Player.CharacterAdded:Wait()

	Humanoid = Character:WaitForChild("Humanoid")
	Root = Character:WaitForChild("HumanoidRootPart")

	Animator = Humanoid:FindFirstChildOfClass("Animator")

	if not Animator then
		Animator = Instance.new("Animator")
		Animator.Parent = Humanoid
	end

	AnimateScript = Character:FindFirstChild("Animate")
end

SetupCharacter()

Player.CharacterAdded:Connect(function()
	Flying = false

	if BodyVelocity then
		BodyVelocity:Destroy()
		BodyVelocity = nil
	end

	if BodyGyro then
		BodyGyro:Destroy()
		BodyGyro = nil
	end

	if IdleTrack then
		IdleTrack:Stop()
		IdleTrack:Destroy()
		IdleTrack = nil
	end

	task.wait(0.2)
	SetupCharacter()
end)

--==================================================
-- STOP NORMAL ANIMATIONS
--==================================================

local function StopNormalAnimations()
	if not Animator then
		return
	end

	for _, Track in ipairs(Animator:GetPlayingAnimationTracks()) do
		Track:Stop(0.1)
	end
end

--==================================================
-- IDLE ANIMATION
--==================================================

local function StartIdleAnimation()
	if not Animator then
		return
	end

	StopNormalAnimations()

	local Animation = Instance.new("Animation")

	if Humanoid.RigType == Enum.HumanoidRigType.R15 then
		Animation.AnimationId = "rbxassetid://507766666"
	else
		Animation.AnimationId = "rbxassetid://180435571"
	end

	IdleTrack = Animator:LoadAnimation(Animation)
	IdleTrack.Priority = Enum.AnimationPriority.Idle
	IdleTrack.Looped = true
	IdleTrack:Play(0.15)

	Animation:Destroy()
end

local function StopIdleAnimation()
	if IdleTrack then
		IdleTrack:Stop(0.15)
		IdleTrack:Destroy()
		IdleTrack = nil
	end
end

--==================================================
-- START FLY
--==================================================

local function StartFly()
	if Flying then
		return
	end

	if not Character or not Humanoid or not Root then
		return
	end

	Flying = true

	StopNormalAnimations()

	if AnimateScript then
		AnimateScript.Enabled = false
	end

	Humanoid.AutoRotate = false

	BodyVelocity = Instance.new("BodyVelocity")
	BodyVelocity.Name = "FlyVelocity"
	BodyVelocity.MaxForce = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)
	BodyVelocity.P = 50000
	BodyVelocity.Velocity = Vector3.zero
	BodyVelocity.Parent = Root

	BodyGyro = Instance.new("BodyGyro")
	BodyGyro.Name = "FlyGyro"
	BodyGyro.MaxTorque = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)
	BodyGyro.P = 50000
	BodyGyro.D = 1000
	BodyGyro.CFrame = Root.CFrame
	BodyGyro.Parent = Root

	StartIdleAnimation()
end

--==================================================
-- STOP FLY
--==================================================

local function StopFly()
	if not Flying then
		return
	end

	Flying = false

	if BodyVelocity then
		BodyVelocity:Destroy()
		BodyVelocity = nil
	end

	if BodyGyro then
		BodyGyro:Destroy()
		BodyGyro = nil
	end

	StopIdleAnimation()

	if AnimateScript then
		AnimateScript.Enabled = true
	end

	Humanoid.AutoRotate = true

	Humanoid:ChangeState(
		Enum.HumanoidStateType.GettingUp
	)
end

--==================================================
-- SET FLY
--==================================================

function setFly(v)
	if v then
		StartFly()
	else
		StopFly()
	end
end

--==================================================
-- PC KEYBOARD
--==================================================

UserInputService.InputBegan:Connect(function(Input, Processed)
	if Processed then
		return
	end

	if Input.KeyCode == TOGGLE_KEY then
		setFly(not Flying)
		return
	end

	if Input.KeyCode == Enum.KeyCode.W then
		PCKeys.W = true

	elseif Input.KeyCode == Enum.KeyCode.A then
		PCKeys.A = true

	elseif Input.KeyCode == Enum.KeyCode.S then
		PCKeys.S = true

	elseif Input.KeyCode == Enum.KeyCode.D then
		PCKeys.D = true

	elseif Input.KeyCode == Enum.KeyCode.Space then
		PCKeys.Up = true

	elseif Input.KeyCode == Enum.KeyCode.LeftControl then
		PCKeys.Down = true
	end
end)

UserInputService.InputEnded:Connect(function(Input)
	if Input.KeyCode == Enum.KeyCode.W then
		PCKeys.W = false

	elseif Input.KeyCode == Enum.KeyCode.A then
		PCKeys.A = false

	elseif Input.KeyCode == Enum.KeyCode.S then
		PCKeys.S = false

	elseif Input.KeyCode == Enum.KeyCode.D then
		PCKeys.D = false

	elseif Input.KeyCode == Enum.KeyCode.Space then
		PCKeys.Up = false

	elseif Input.KeyCode == Enum.KeyCode.LeftControl then
		PCKeys.Down = false
	end
end)

--==================================================
-- PC DIRECTION
--==================================================

local function GetPCDirection(Camera)
	local Direction = Vector3.zero

	local Forward = Camera.CFrame.LookVector
	local Right = Camera.CFrame.RightVector

	if PCKeys.W then
		Direction += Forward
	end

	if PCKeys.S then
		Direction -= Forward
	end

	if PCKeys.D then
		Direction += Right
	end

	if PCKeys.A then
		Direction -= Right
	end

	if PCKeys.Up then
		Direction += Vector3.new(0, 1, 0)
	end

	if PCKeys.Down then
		Direction -= Vector3.new(0, 1, 0)
	end

	if Direction.Magnitude > 1 then
		Direction = Direction.Unit
	end

	return Direction
end

--==================================================
-- MOBILE DIRECTION
--==================================================

local function GetMobileDirection(Camera)
	local Move = Humanoid.MoveDirection

	if Move.Magnitude <= 0.01 then
		return Vector3.zero
	end

	local Look = Camera.CFrame.LookVector
	local Right = Camera.CFrame.RightVector

	local FlatForward = Vector3.new(
		Look.X,
		0,
		Look.Z
	)

	local FlatRight = Vector3.new(
		Right.X,
		0,
		Right.Z
	)

	if FlatForward.Magnitude > 0 then
		FlatForward = FlatForward.Unit
	end

	if FlatRight.Magnitude > 0 then
		FlatRight = FlatRight.Unit
	end

	local ForwardAmount = Move:Dot(FlatForward)
	local RightAmount = Move:Dot(FlatRight)

	local Direction =
		Look * ForwardAmount
		+
		FlatRight * RightAmount

	if Direction.Magnitude > 1 then
		Direction = Direction.Unit
	end

	return Direction
end

--==================================================
-- MAIN FLY LOOP
--==================================================

RunService.RenderStepped:Connect(function()
	if not Flying then
		return
	end

	if not Character
		or not Humanoid
		or not Root
		or not BodyVelocity
		or not BodyGyro then
		return
	end

	local Camera = workspace.CurrentCamera

	local Direction

	-- PC
	if UserInputService.KeyboardEnabled then
		Direction = GetPCDirection(Camera)

	-- Mobile
	else
		Direction = GetMobileDirection(Camera)
	end

	--================================================
	-- SPEED
	--================================================

	BodyVelocity.Velocity = Direction * speed

	--================================================
	-- ROTATION
	--================================================

	if Direction.Magnitude > 0.01 then

		BodyGyro.CFrame = CFrame.lookAt(
			Root.Position,
			Root.Position + Direction.Unit
		)

	else

		local Look = Camera.CFrame.LookVector

		BodyGyro.CFrame = CFrame.lookAt(
			Root.Position,
			Root.Position + Look
		)
	end

	--================================================
	-- KEEP IDLE
	--================================================

	if IdleTrack and not IdleTrack.IsPlaying then
		IdleTrack:Play(0.1)
	end
end)
  
--==================================================
-- CLEANUP PREVIOUS INSTANCE (ESP)
--==================================================

local Env = getgenv()

Env.KuoESPRunning = false

if Env.KuoESPConnections then
    for _, connection in ipairs(Env.KuoESPConnections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
end

if Env.KuoESPPlayerConnections then
    for _, connections in pairs(Env.KuoESPPlayerConnections) do
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
end

Env.KuoESPConnections = {}
Env.KuoESPPlayerConnections = {}
Env.KuoESPRunning = true

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

--==================================================
-- CONFIGURATION
--==================================================

ESP_ENABLED = ESP_ENABLED or false

local ESP_CONFIG = {
    MaxDistance = math.huge,

    ShowNames = true,
    ShowDistance = true,
    ShowTracer = true,
    ShowHealth = true,

    Highlight = true,

    FillTransparency = 0.55,
    OutlineTransparency = 0,

    RoleUpdateInterval = 0.5,
}

--==================================================
-- ROLE COLORS
--==================================================

local ROLE_COLORS = {
    Murderer = Color3.fromRGB(255, 0, 0),
    Sheriff = Color3.fromRGB(0, 170, 255),
    Hero = Color3.fromRGB(255, 200, 0),
    Innocent = Color3.fromRGB(0, 255, 120),
}

--==================================================
-- ROLE CACHE
--==================================================

local RoleCache = {}

local function GetPlayerRole(plr)
    if not plr then
        return "Innocent"
    end

    return RoleCache[plr.Name] or "Innocent"
end

function getRole(plr)
    if not plr then return "Innocent" end
    return GetPlayerRole(plr)
end

--==================================================
-- GET ROLE DATA
--==================================================

local function GetPlayerData()
    local remote = ReplicatedStorage:FindFirstChild(
        "GetPlayerData",
        true
    )

    if not remote or not remote:IsA("RemoteFunction") then
        return nil
    end

    local success, data = pcall(function()
        return remote:InvokeServer()
    end)

    if success and type(data) == "table" then
        return data
    end

    return nil
end

--==================================================
-- ROLE UPDATE LOOP
--==================================================

task.spawn(function()

    while Env.KuoESPRunning do

        task.wait(ESP_CONFIG.RoleUpdateInterval)

        if not Env.KuoESPRunning then
            break
        end

        local data = GetPlayerData()

        if data then

            local newCache = {}

            for plrName, plrData in pairs(data) do

                if type(plrData) == "table"
                and not plrData.Dead then

                    local role = plrData.Role

                    if type(role) == "string"
                    and ROLE_COLORS[role] then

                        newCache[plrName] = role

                    end
                end
            end

            RoleCache = newCache
        end
    end
end)

--==================================================
-- GET ROLE COLORS
--==================================================

local function GetRoleColor(plr)

    local role = GetPlayerRole(plr)

    return ROLE_COLORS[role]
        or ROLE_COLORS.Innocent

end

--==================================================
-- ESP CACHE
--==================================================

local ESPCache = {}

--==================================================
-- CREATE DRAWINGS
--==================================================

local function CreateDrawings(plr)

    if ESPCache[plr] then
        return ESPCache[plr]
    end

    local cache = {}

    cache.Name = Drawing.new("Text")
    cache.Name.Center = true
    cache.Name.Size = 16
    cache.Name.Outline = true
    cache.Name.Font = 2

    cache.Distance = Drawing.new("Text")
    cache.Distance.Center = true
    cache.Distance.Size = 13
    cache.Distance.Outline = true
    cache.Distance.Font = 2

    cache.Health = Drawing.new("Text")
    cache.Health.Center = true
    cache.Health.Size = 13
    cache.Health.Outline = true
    cache.Health.Font = 2

    cache.Tracer = Drawing.new("Line")
    cache.Tracer.Thickness = 1.2

    ESPCache[plr] = cache

    return cache
end

--==================================================
-- HIDE DRAWINGS
--==================================================

local function HideDrawings(cache)

    if not cache then
        return
    end

    for _, obj in pairs(cache) do
        obj.Visible = false
    end
end

--==================================================
-- REMOVE HIGHLIGHT
--==================================================

local function RemoveHighlight(char)

    if not char then
        return
    end

    local highlight = char:FindFirstChild("KuoHL")

    if highlight then
        highlight:Destroy()
    end
end

--==================================================
-- CREATE HIGHLIGHT
--==================================================

local function CreateHighlight(char, color)

    if not ESP_CONFIG.Highlight then
        RemoveHighlight(char)
        return
    end

    local highlight = char:FindFirstChild("KuoHL")

    if not highlight then

        highlight = Instance.new("Highlight")

        highlight.Name = "KuoHL"

        highlight.DepthMode =
            Enum.HighlightDepthMode.AlwaysOnTop

        highlight.Parent = char
    end

    highlight.FillTransparency =
        ESP_CONFIG.FillTransparency

    highlight.OutlineTransparency =
        ESP_CONFIG.OutlineTransparency

    highlight.FillColor = color
    highlight.OutlineColor = color

end

--==================================================
-- REMOVE ESP
--==================================================

local function RemoveESP(plr)

    local cache = ESPCache[plr]

    if cache then

        HideDrawings(cache)

        for _, obj in pairs(cache) do

            pcall(function()
                obj:Remove()
            end)

        end
    end

    ESPCache[plr] = nil

    if plr.Character then
        RemoveHighlight(plr.Character)
    end

end

--==================================================
-- UPDATE ESP
--==================================================

local function UpdateESP(plr)

    if plr == LocalPlayer then
        return
    end

    local char = plr.Character

    if not char then
        RemoveESP(plr)
        return
    end

    local root = char:FindFirstChild(
        "HumanoidRootPart"
    )

    local humanoid = char:FindFirstChildOfClass(
        "Humanoid"
    )

    if not root or not humanoid
    or humanoid.Health <= 0 then

        RemoveESP(plr)
        return
    end

    -- ESP DISABLED

    if not ESP_ENABLED then

        local cache = ESPCache[plr]

        if cache then
            HideDrawings(cache)
        end

        RemoveHighlight(char)

        return
    end

    -- CAMERA

    local Camera = workspace.CurrentCamera

    if not Camera then
        return
    end

    local distance = (
        root.Position - Camera.CFrame.Position
    ).Magnitude

    if distance > ESP_CONFIG.MaxDistance then

        local cache = ESPCache[plr]

        if cache then
            HideDrawings(cache)
        end

        RemoveHighlight(char)

        return
    end

    local pos, visible =
        Camera:WorldToViewportPoint(root.Position)

    local cache = CreateDrawings(plr)

    if not visible then

        HideDrawings(cache)
        RemoveHighlight(char)

        return
    end

    -- ROLE

    local role = GetPlayerRole(plr)

    local color = GetRoleColor(plr)

    -- HIGHLIGHT

    CreateHighlight(char, color)

    --==================================================
    -- NAME
    --==================================================

    cache.Name.Visible = ESP_CONFIG.ShowNames

    cache.Name.Text =
        "[" .. role .. "] " .. plr.Name

    cache.Name.Position = Vector2.new(
        pos.X,
        pos.Y - 35
    )

    cache.Name.Color = color

    --==================================================
    -- DISTANCE
    --==================================================

    cache.Distance.Visible =
        ESP_CONFIG.ShowDistance

    cache.Distance.Text =
        math.floor(distance) .. "m"

    cache.Distance.Position = Vector2.new(
        pos.X,
        pos.Y + 18
    )

    cache.Distance.Color = color

    --==================================================
    -- HEALTH
    --==================================================

    cache.Health.Visible =
        ESP_CONFIG.ShowHealth

    cache.Health.Text =
        math.floor(humanoid.Health) .. " HP"

    cache.Health.Position = Vector2.new(
        pos.X,
        pos.Y + 34
    )

    cache.Health.Color =
        Color3.fromRGB(0, 255, 0)

    --==================================================
    -- TRACER
    --==================================================

    cache.Tracer.Visible =
        ESP_CONFIG.ShowTracer

    cache.Tracer.From = Vector2.new(
        Camera.ViewportSize.X / 2,
        Camera.ViewportSize.Y
    )

    cache.Tracer.To = Vector2.new(
        pos.X,
        pos.Y
    )

    cache.Tracer.Color = color

end

--==================================================
-- PLAYER CONNECTIONS
--==================================================

local function DisconnectPlayer(plr)

    local connections =
        Env.KuoESPPlayerConnections[plr]

    if connections then

        for _, connection in ipairs(connections) do

            pcall(function()
                connection:Disconnect()
            end)

        end

    end

    Env.KuoESPPlayerConnections[plr] = nil

end

--==================================================
-- SETUP PLAYER
--==================================================

local function SetupPlayer(plr)

    if plr == LocalPlayer then
        return
    end

    if Env.KuoESPPlayerConnections[plr] then
        return
    end

    local connections = {}

    Env.KuoESPPlayerConnections[plr] =
        connections

    -- CHARACTER ADDED

    table.insert(
        connections,

        plr.CharacterAdded:Connect(function()

            if not Env.KuoESPRunning then
                return
            end

            task.wait(0.2)

            if ESP_ENABLED then
                pcall(function()
                    UpdateESP(plr)
                end)
            end

        end)
    )

    -- CHARACTER REMOVING

    table.insert(
        connections,

        plr.CharacterRemoving:Connect(function()

            RemoveESP(plr)

        end)
    )

end

--==================================================
-- INITIALIZE PLAYERS
--==================================================

for _, plr in ipairs(Players:GetPlayers()) do
    SetupPlayer(plr)
end

--==================================================
-- PLAYER ADDED
--==================================================

table.insert(
    Env.KuoESPConnections,

    Players.PlayerAdded:Connect(function(plr)

        SetupPlayer(plr)

    end)
)

--==================================================
-- PLAYER REMOVING
--==================================================

table.insert(
    Env.KuoESPConnections,

    Players.PlayerRemoving:Connect(function(plr)

        RemoveESP(plr)

        DisconnectPlayer(plr)

        RoleCache[plr.Name] = nil

    end)
)

--==================================================
-- MAIN RENDER LOOP
--==================================================

table.insert(
    Env.KuoESPConnections,

    RunService.RenderStepped:Connect(function()

        if not Env.KuoESPRunning then
            return
        end

        for _, plr in ipairs(Players:GetPlayers()) do

            if plr ~= LocalPlayer then

                pcall(function()

                    UpdateESP(plr)

                end)

            end

        end

    end)
)
   
-- =========================  
-- 🔫 GUN ESP  
-- =========================  
  
local GunHL = nil  
  
local function removeGunESP()  
if GunHL then  
GunHL:Destroy()  
GunHL = nil  
end  
end  
  
local function createGunESP(gun)  
  
removeGunESP()    
  
local part =    
    gun:IsA("BasePart") and gun    
    or gun:FindFirstChildWhichIsA("BasePart", true)    
  
if not part then    
    return    
end    
  
GunHL = Instance.new("Highlight")    
GunHL.Name = "KuoGunESP"    
  
GunHL.FillColor = Color3.fromRGB(0,170,255)    
GunHL.OutlineColor = Color3.fromRGB(255,255,255)    
  
GunHL.FillTransparency = 0.2    
GunHL.OutlineTransparency = 0    
  
GunHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop    
GunHL.Adornee = gun    
GunHL.Parent = game.CoreGui  
  
end  
  
-- =========================  
-- 🔁 LOOP  
-- =========================  
task.spawn(function()  
  
while task.wait(0.2) do    
  
    if not GunESP then    
        removeGunESP()    
        continue    
    end    
  
    local gun =    
        workspace:FindFirstChild("GunDrop", true)    
        or workspace:FindFirstChild("Gun", true)    
  
    if gun then    
        createGunESP(gun)    
    else    
        removeGunESP()    
    end    
end  
  
end)  
  
-- =========================  
-- 🚀 AUTO WARP GUN  
-- =========================  
  
-- 🔍 หา Murderer  
local function getMurderer()  
for _, plr in ipairs(game.Players:GetPlayers()) do  
if plr ~= game.Players.LocalPlayer and plr.Character then  
if getRole(plr) == "Murderer" then  
return plr  
end  
end  
end  
end  
  
-- 🔍 เช็คปืนร่วงจริง  
local function isDroppedGun(gun)  
if not gun then return false end  
  
local parent = gun.Parent  
if not parent then return false end  
  
if parent:FindFirstChild("Humanoid") then return false end  
if parent:IsA("Backpack") then return false end  
  
return gun:IsDescendantOf(workspace)  
  
end  
  
-- 🧠 เช็คว่าปลอดภัยไหม  
local function isSafeToWarp(gunPart)  
local murderer = getMurderer()  
if not murderer or not murderer.Character then return true end  
  
local mRoot = murderer.Character:FindFirstChild("HumanoidRootPart")  
if not mRoot then return true end  
  
local dist = (mRoot.Position - gunPart.Position).Magnitude  
  
-- ❌ ใกล้เกิน = อันตราย  
if dist < SAFE_DISTANCE_GUN then  
return false  
end  
  
return true  
  
end  
  
-- 🔁 LOOP  
task.spawn(function()  
while task.wait(0.2) do  
if not AUTO_WARP_GUN then continue end  
  
local player = game.Players.LocalPlayer  
local char = player.Character  
local hrp = char and char:FindFirstChild("HumanoidRootPart")  
if not hrp then continue end  
  
local gun = workspace:FindFirstChild("GunDrop", true)  
or workspace:FindFirstChild("Gun", true)  
  
if not isDroppedGun(gun) then  
gotGunThisRound = false  
continue  
end  
  
if gotGunThisRound then continue end  
  
local targetPart = gun:IsA("BasePart") and gun  
or gun:FindFirstChildWhichIsA("BasePart", true)  
  
if not targetPart then continue end  
  
-- 🧠 เช็คความปลอดภัย  
if not isSafeToWarp(targetPart) then  
continue -- ❌ ไม่วาร์ป  
end  
  
gotGunThisRound = true  
  
local oldPos = hrp.CFrame  
  
-- 👻 ปิด Invisible  
wasInvisibleBeforeWarp = invisible  
if wasInvisibleBeforeWarp then  
applyInvisible(false)  
task.wait(0.05)  
end  
  
-- 🚀 วาร์ป  
hrp.CFrame = targetPart.CFrame  
task.wait(0.15)  
  
-- 🔙 กลับ  
hrp.CFrame = oldPos  
  
-- 👻 เปิดกลับ  
if wasInvisibleBeforeWarp then  
task.wait(0.05)  
applyInvisible(true)  
end  
  
end  
  
end)  
  
-- =========================  
-- 🔫 AUTO GUN SYSTEM (FULL + 50/50 AIM)  
-- =========================  
  
-- 🔍 หา Murderer  
local function findMurderer()  
for _, plr in ipairs(Players:GetPlayers()) do  
if plr ~= player and plr.Character and getRole(plr) == "Murderer" then  
return plr  
end  
end  
end  
  
-- =========================  
-- 🎲 RANDOM PART (50% HEAD / 50% BODY)  
-- =========================  
local function getRandomPart50(targetChar)  
local head = targetChar:FindFirstChild("Head")  
  
-- 50% ยิงหัว  
if head and math.random() < 0.5 then  
return head  
end  
  
-- 50% ยิงส่วนอื่น  
local parts = {}  
for _, v in ipairs(targetChar:GetDescendants()) do  
if v:IsA("BasePart") and v.Name ~= "Head" then  
table.insert(parts, v)  
end  
end  
  
if #parts > 0 then  
return parts[math.random(1, #parts)]  
end  
  
return head  
  
end  
  
-- =========================  
-- 🎯 PREDICT AIM (50/50)  
-- =========================  
local function getLeadCFrame(targetChar, originPos)  
local part = getRandomPart50(targetChar)  
local root = targetChar:FindFirstChild("HumanoidRootPart")  
if not part or not root then return end  
  
local velocity = root.AssemblyLinearVelocity  
  
local distance = (part.Position - originPos).Magnitude  
local predictTime = math.clamp(distance / 200, 0.15, 0.35)  
  
local predictedPos = part.Position + (velocity * predictTime)  
  
-- ชดเชยแกน Y  
predictedPos = predictedPos + Vector3.new(0, math.clamp(velocity.Y * 0.1, -2, 2), 0)  
  
return CFrame.new(predictedPos)  
  
end  
  
-- =========================  
-- 🔫 AUTO EQUIP GUN  
-- =========================  
local lastGunEquip = 0  
  
local function equipGun()  
if tick() - lastGunEquip < 0.3 then return end  
lastGunEquip = tick()  
  
local char = player.Character  
local backpack = player:FindFirstChild("Backpack")  
  
if not char or not backpack then return end  
  
local gun = backpack:FindFirstChild("Gun")  
if gun then  
gun.Parent = char  
end  
  
end  
  
-- =========================  
-- 🔫 AUTO SHOOT LOOP  
-- =========================  
task.spawn(function()  
while task.wait(0.01) do  
if not AUTO_SHOOT then continue end  
  
local target = findMurderer()  
if not target or not target.Character then continue end  
  
-- 🔥 ถือปืนอัตโนมัติ  
equipGun()  
  
local char = player.Character  
local gun = char and char:FindFirstChild("Gun")  
  
-- ❗ ยังไม่ถือ = ไม่ยิง  
if not gun then continue end  
  
local shootEvent = gun:FindFirstChild("Shoot")  
local originPart = gun:FindFirstChild("Handle")  
  
if not shootEvent or not originPart then continue end  
  
local originCF = originPart.CFrame  
local targetCF = getLeadCFrame(target.Character, originPart.Position)  
  
if targetCF then  
pcall(function()  
shootEvent:FireServer(originCF, targetCF)  
end)  
end  
  
end  
  
end)  
  
-- =========================  
-- INFINITE JUMP  
-- =========================  
UIS.JumpRequest:Connect(function()  
if INFINITE_JUMP then  
local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")  
if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end  
end  
end)  
  
-- =========================  
-- NOCLIP  
-- =========================  
RunService.Stepped:Connect(function()  
if NOCLIP then  
local char = player.Character  
if char then  
for _, v in ipairs(char:GetDescendants()) do  
if v:IsA("BasePart") then v.CanCollide = false end  
end  
end  
end  
end)  
  
--==================================================
-- KUO AIMLOCK + FOV (FIXED - ล็อคตามแบบที่ได้ผลจริง)
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Env = getgenv()

AIMLOCK = AIMLOCK or false
LOCK_TARGET = LOCK_TARGET or nil

local FOV_CONFIG = {
    Enabled = true,
    Scale = 0.18,
    MinRadius = 45,
    MaxRadius = 180,
    Thickness = 2,
    Color = Color3.fromRGB(170, 0, 255),
    Transparency = 1,
    Filled = false,
    NumSides = 64,

    -- false = ล็อคฆาตกรได้ทุกตำแหน่ง (แบบโค้ดที่คุณลองแล้วล็อคติด)
    -- true  = ล็อคเฉพาะฆาตกรที่อยู่ในวง FOV เท่านั้น
    LockInsideFOVOnly = false,

    -- ล็อคส่วนไหน: "Head" (เล็งหัว) หรือ "HumanoidRootPart"
    AimPart = "Head",
}

--==================================================
-- CLEANUP รอบเก่า กันวาดซ้ำ/ล็อคซ้อน
--==================================================

if Env.KuoFOVCleanup then
    pcall(function() Env.KuoFOVCleanup() end)
end

--==================================================
-- FOV CIRCLE
--==================================================

local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Radius = FOV_CONFIG.MinRadius
FOVCircle.Thickness = FOV_CONFIG.Thickness
FOVCircle.NumSides = FOV_CONFIG.NumSides
FOVCircle.Color = FOV_CONFIG.Color
FOVCircle.Transparency = FOV_CONFIG.Transparency
FOVCircle.Filled = FOV_CONFIG.Filled

local function CalculateFOVRadius()
    local cam = workspace.CurrentCamera
    if not cam then return FOV_CONFIG.MinRadius end

    local viewport = cam.ViewportSize
    local shortestSide = math.min(viewport.X, viewport.Y)
    return math.clamp(shortestSide * FOV_CONFIG.Scale, FOV_CONFIG.MinRadius, FOV_CONFIG.MaxRadius)
end

local function IsInsideFOV(worldPosition)
    local cam = workspace.CurrentCamera
    if not cam then return false end

    local screenPos, visible = cam:WorldToViewportPoint(worldPosition)
    if not visible then return false end

    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    return (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude <= CalculateFOVRadius()
end

--==================================================
-- หาเป้าหมายฆาตกร (ใช้ getRole ตัวเดียวกับที่คุณล็อคติด)
--==================================================

local function getMurdererRoot()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local root = plr.Character:FindFirstChild("HumanoidRootPart")

            if root and hum and hum.Health > 0 and getRole(plr) == "Murderer" then
                -- ถ้าเปิดโหมดล็อคเฉพาะในวง FOV ค่อยเช็คตรงนี้
                if not FOV_CONFIG.LockInsideFOVOnly or IsInsideFOV(root.Position) then
                    return root
                end
            end
        end
    end
    return nil
end

--==================================================
-- MAIN LOOP (ล็อคกล้อง + วาดวง FOV ใน RenderStepped เดียว)
--==================================================

local aimlockConnection
aimlockConnection = RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera

    -- วาดวง FOV
    if cam then
        local viewport = cam.ViewportSize
        FOVCircle.Position = Vector2.new(viewport.X / 2, viewport.Y / 2)
        FOVCircle.Radius = CalculateFOVRadius()
        FOVCircle.Visible = (AIMLOCK == true) and FOV_CONFIG.Enabled
    else
        FOVCircle.Visible = false
    end

    -- ล็อคกล้อง (ตรรกะเดิมของคุณที่ล็อคติด)
    if AIMLOCK then
        if not LOCK_TARGET or not LOCK_TARGET.Parent then
            LOCK_TARGET = getMurdererRoot()
        end

        -- เช็คเพิ่มว่าเป้าหมายยังไม่ตาย
        if LOCK_TARGET and LOCK_TARGET.Parent then
            local hum = LOCK_TARGET.Parent:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then
                LOCK_TARGET = getMurdererRoot()
            end
        end

        if LOCK_TARGET and LOCK_TARGET.Parent and cam then
            local char = LOCK_TARGET.Parent
            local aimPart = char:FindFirstChild(FOV_CONFIG.AimPart) or LOCK_TARGET
            cam.CFrame = CFrame.new(cam.CFrame.Position, aimPart.Position)
        end
    else
        LOCK_TARGET = nil
    end
end)

--==================================================
-- CLEANUP
--==================================================

Env.KuoFOVCleanup = function()
    if aimlockConnection then
        aimlockConnection:Disconnect()
        aimlockConnection = nil
    end
    if FOVCircle then
        FOVCircle.Visible = false
        pcall(function() FOVCircle:Remove() end)
    end
end
-- =========================  
-- 🔪 AUTO KNIFE + AUTO EQUIP (FINAL FIX)  
-- =========================  
  
local Players = game:GetService("Players")  
local player = Players.LocalPlayer -- 🔥 แก้จาก LocalPlayers  
  
-- =========================  
-- 📦 GET CHARACTER  
-- =========================  
local function getChar()  
return player.Character or player.CharacterAdded:Wait()  
end  
  
local function getHRP()  
local char = getChar()  
return char and char:FindFirstChild("HumanoidRootPart")  
end  
  
-- =========================  
-- 🔥 AUTO EQUIP KNIFE  
-- =========================  
local function equipKnife()  
if tick() - lastKnifeEquip < 0.3 then return end  
lastKnifeEquip = tick()  
  
local char = getChar()  
local backpack = player:FindFirstChild("Backpack")  
  
if not char or not backpack then return end  
  
local knife = backpack:FindFirstChild("Knife")  
if knife then  
knife.Parent = char  
end  
  
end  
  
local function getKnife()  
local char = getChar()  
return char and char:FindFirstChild("Knife")  
end  
  
-- =========================  
-- 🔪 THROW KNIFE  
-- =========================  
local function throwKnife(enemyRoot)  
local knife = getKnife()  
if not knife or not enemyRoot then return end  
  
local events = knife:FindFirstChild("Events")  
local throw = events and events:FindFirstChild("KnifeThrown")  
if not throw then return end  
  
local myRoot = getHRP()  
if not myRoot then return end  
  
local distance = (myRoot.Position - enemyRoot.Position).Magnitude  
local prediction = math.clamp(distance / 200, 0.1, 0.3)  
  
local velocity = enemyRoot.AssemblyLinearVelocity  
local predictedPos = enemyRoot.Position + (velocity * prediction)  
  
throw:FireServer(  
CFrame.new(myRoot.Position),  
CFrame.new(predictedPos)  
)  
  
end  
  
-- =========================  
-- 🔪 STAB KNIFE  
-- =========================  
local function stabKnife(enemyRoot)  
local knife = getKnife()  
if not knife or not enemyRoot then return end  
  
local events = knife:FindFirstChild("Events")  
if not events then return end  
  
local handleTouched = events:FindFirstChild("HandleTouched")  
local stabbed = events:FindFirstChild("KnifeStabbed")  
  
if handleTouched then  
handleTouched:FireServer(enemyRoot)  
end  
  
if stabbed then  
stabbed:FireServer()  
end  
  
end  
  

--==================================================
-- FIND NEAREST ENEMY
-- NO DISTANCE LIMIT
--==================================================

local function getNearestEnemy()

    local hrp = getHRP()

    if not hrp then
        return nil
    end

    local closest = nil
    local distMin = math.huge

    for _, plr in ipairs(Players:GetPlayers()) do

        if plr ~= player and plr.Character then

            local root =
                plr.Character:FindFirstChild(
                    "HumanoidRootPart"
                )

            local humanoid =
                plr.Character:FindFirstChildOfClass(
                    "Humanoid"
                )

            if root and humanoid
            and humanoid.Health > 0 then

                local dist = (
                    hrp.Position - root.Position
                ).Magnitude

                if dist < distMin then

                    distMin = dist
                    closest = plr

                end

            end

        end

    end

    return closest

end

-- =========================  
-- 🔁 AUTO KNIFE LOOP (FIX)  
-- =========================  
task.spawn(function()  
while task.wait(0.01) do  
if not AUTO_KNIFE then continue end  
  
local target = getNearestEnemy()  
if not target or not target.Character then continue end  
  
local root = target.Character:FindFirstChild("HumanoidRootPart")  
if not root then continue end  
  
equipKnife()  
  
local knife = getKnife()  
if not knife then continue end -- ✅ กันยิงตอนยังไม่ถือ  
  
throwKnife(root)  
  
end  
  
end)  
  
-- =========================  
-- 💀 ATTACK (NO THROW)  
-- =========================  
local function attack(plr)  
  
    equipKnife()  
  
    local knife = getKnife()  
    if not knife then  
        return  
    end  
  
    if not plr.Character then  
        return  
    end  
  
    local enemyRoot =  
        plr.Character:FindFirstChild(  
            "HumanoidRootPart"  
        )  
  
    if not enemyRoot then  
        return  
    end  
  
    -- 🔥 แทงระยะไกล  
    for i = 1, 4 do  
  
        pcall(function()  
  
            stabKnife(enemyRoot)  
  
        end)  
  
        task.wait(0.02)  
    end  
end  
  
-- =========================  
-- 🔁 KILL AURA LOOP  
-- =========================  
task.spawn(function()  
  
    while task.wait(LOOP_DELAY) do  
  
        if not KILL_AURA then  
            continue  
        end  
  
        local target =  
            getNearestEnemy()  
  
        if not target then  
            continue  
        end  
  
        equipKnife()  
  
        local knife = getKnife()  
  
        if not knife then  
            continue  
        end  
  
        attack(target)  
  
    end  
end)

--==================================================
-- AUTO COIN COLLECT: TWEEN + ROUTE PLANNER
--==================================================

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local Env = getgenv()

local COIN_SPEED = 30        -- slider ด้านล่างปรับค่านี้
local SAFE_DISTANCE = 15     -- ระยะหลบคนใกล้เหรียญ
local HOVER_ABOVE_COIN = 2.8 -- ความสูงที่จะไปจอดเหนือเหรียญ (2.5 ~ 3.5)
local MIN_HEIGHT_ABOVE_FLOOR = 4 -- ความสูงขั้นต่ำเหนือพื้นระหว่างทาง
local PICKUP_WAIT = 0.15     -- เวลารอเหรียญดูดเข้าตัวต่อจุด
local FLOOR_CHECK_DEPTH = 15 -- ระยะเช็คว่ามีพื้นใต้เหรียญ

local ROUTE_SIZE = 8         -- จำนวนเหรียญที่วางแผนล่วงหน้าในคิว
local REPLAN_INTERVAL = 4    -- วางแผนคิวใหม่เมื่อคิวใกล้หมดหลังผ่านไปกี่วินาที

-- กัน Loop เก่าซ้อนเวลากดสลับหรือ Execute ซ้ำ
Env.KuoCoinSession = (Env.KuoCoinSession or 0) + 1
local session = Env.KuoCoinSession

local route = {}
local lastPlanTime = 0
local currentTween = nil
local runningNow = false
local trackedChar = nil

--==================================================
-- UTILITIES
--==================================================

local function getCoinPart(obj)
    if obj.Name ~= "Coin_Server" then return nil end
    if obj:IsA("BasePart") then return obj end
    return obj:FindFirstChild("Coin") or obj:FindFirstChildWhichIsA("BasePart", true)
end

local function raycastFloor(pos, depth)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character }

    return workspace:Raycast(
        pos + Vector3.new(0, 3, 0),
        Vector3.new(0, -(depth or 60), 0),
        params
    )
end

local function setSelfCollision(char, state)
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = state
        end
    end
end

local function getDangerScore(pos)
    local danger = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local otherRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            if otherRoot then
                local d = (otherRoot.Position - pos).Magnitude
                if d < SAFE_DISTANCE then
                    danger = danger + (SAFE_DISTANCE - d)
                end
            end
        end
    end
    return danger
end

--==================================================
-- 1. ROUTE PLANNER (วางแผนลำดับเหรียญล่วงหน้า)
--==================================================

local function planRoute(root)
    local candidates = {}

    -- ดึงเฉพาะเหรียญที่ยังอยู่จริงและมีพื้นรอง (ไม่ลอยฟ้า/ไม่หลุดแมป)
    for _, obj in ipairs(workspace:GetDescendants()) do
        local part = getCoinPart(obj)
        if part and part.Parent then
            local pos = part.Position
            -- ไม่เอาเหรียญที่ต่ำกว่าตัวเรามากเกินไป (กันไล่ลงเหว/ใต้แมป)
            if pos.Y >= root.Position.Y - 20 and raycastFloor(pos, FLOOR_CHECK_DEPTH) then
                table.insert(candidates, part)
            end
        end
    end

    local planned = {}
    local cursor = root.Position -- เริ่มเดินทางจากตำแหน่งปัจจุบันของเรา

    -- หาเส้นทางสั้นที่สุดแบบ Nearest-Neighbor ทีละจุดลงคิว
    for _ = 1, ROUTE_SIZE do
        local bestIdx = nil
        local bestCost = math.huge

        for i, coin in ipairs(candidates) do
            local pos = coin.Position
            local dist = (pos - cursor).Magnitude
            local cost = dist + (getDangerScore(pos) * 2)

            if cost < bestCost then
                bestCost = cost
                bestIdx = i
            end
        end

        if not bestIdx then break end

        local chosen = table.remove(candidates, bestIdx)
        table.insert(planned, chosen)
        cursor = chosen.Position -- จุดถัดไปของแผนจะอ้างอิงจากเหรียญตัวนี้
    end

    return planned
end

--==================================================
-- 2. TWEEN CONTROLLER (พร้อม Timeout + กันต่ำกว่าพื้น)
--==================================================

local function cancelCurrentTween()
    if currentTween then
        pcall(function() currentTween:Cancel() end)
        currentTween = nil
    end
end

local function moveTo(root, targetPos)
    cancelCurrentTween()

    local dist = (targetPos - root.Position).Magnitude
    local duration = math.max(0.05, dist / math.max(COIN_SPEED, 5))

    -- หันหน้าไปตามทิศทางการบินแนวราบ ไม่พลิกตัว
    local dir = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z)
    if dir.Magnitude < 0.05 then
        local look = root.CFrame.LookVector
        dir = Vector3.new(look.X, 0, look.Z)
    end
    if dir.Magnitude < 0.05 then dir = Vector3.new(0, 0, -1) end
    dir = dir.Unit

    local goalCF = CFrame.lookAt(targetPos, targetPos + dir)
    local tween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = goalCF }
    )
    currentTween = tween
    tween:Play()

    local deadline = tick() + duration + 1.5
    while tween.PlaybackState == Enum.PlaybackState.Playing do
        task.wait(0.03)

        if not AUTO_COIN_COLLECT or session ~= Env.KuoCoinSession then
            tween:Cancel()
            return false
        end

        if not (root and root.Parent) then
            tween:Cancel()
            return false
        end

        -- ชั้นนิรภัย: ห้ามจมต่ำกว่าระดับพื้นตลอดเวลาที่ Tween เล่น
        local floorHit = raycastFloor(root.Position, 60)
        if floorHit then
            local minY = floorHit.Position.Y + MIN_HEIGHT_ABOVE_FLOOR
            if root.Position.Y < minY then
                tween:Cancel()
                local p = root.Position
                root.CFrame = root.CFrame - p + Vector3.new(p.X, minY, p.Z)
                return false
            end
        end

        if tick() > deadline then
            tween:Cancel()
            return false
        end
    end

    return tween.PlaybackState == Enum.PlaybackState.Completed
end

--==================================================
-- 3. PHYSICS HOLD (คอยถือร่างให้ไม่ตก/ไม่ชนระหว่าง Tween)
--==================================================

local holdConn
holdConn = RunService.Heartbeat:Connect(function()
    if session ~= Env.KuoCoinSession then
        holdConn:Disconnect()
        return
    end
    if not (AUTO_COIN_COLLECT and runningNow) then return end

    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (root and hum) then return end

    if not hum.PlatformStand then hum.PlatformStand = true end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    setSelfCollision(char, false)
end)

local function stopAndCleanup()
    runningNow = false
    cancelCurrentTween()
    route = {}

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    if char and NOCLIP ~= true then
        setSelfCollision(char, true)
    end
end

player.CharacterAdded:Connect(function()
    trackedChar = nil
    route = {}
end)

--==================================================
-- 4. MAIN ROUTE EXECUTION LOOP
--==================================================

task.spawn(function()
    while session == Env.KuoCoinSession do
        task.wait(0.05)

        if not AUTO_COIN_COLLECT then
            if runningNow then
                stopAndCleanup()
            end
        else
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if char and root and hum then
                -- เริ่มรอบใหม่ หรือตายเกิดใหม่ -> ตั้งค่าตัวละครและวางแผนใหม่
                if not runningNow or trackedChar ~= char then
                    runningNow = true
                    trackedChar = char

                    if Flying then pcall(function() setFly(false) end) end
                    hum.PlatformStand = true
                    hum.AutoRotate = false
                    setSelfCollision(char, false)

                    route = planRoute(root)
                    lastPlanTime = tick()
                end

                -- เอาเหรียญที่ถูกเก็บไปแล้ว/หายไป ออกจากคิวล่วงหน้า
                for i = #route, 1, -1 do
                    local p = route[i]
                    if not (p and p.Parent) then
                        table.remove(route, i)
                    end
                end

                -- วางแผนใหม่เมื่อคิวหมด หรือคิวเหลือน้อยแล้วครบเวลา
                if #route == 0 or (#route <= 2 and tick() - lastPlanTime >= REPLAN_INTERVAL) then
                    route = planRoute(root)
                    lastPlanTime = tick()
                end

                local target = route[1]
                if target and target.Parent then
                    local coinPos = target.Position
                    local hoverPos = Vector3.new(coinPos.X, coinPos.Y + HOVER_ABOVE_COIN, coinPos.Z)

                    local fl = raycastFloor(hoverPos, FLOOR_CHECK_DEPTH)
                    if fl then
                        hoverPos = Vector3.new(hoverPos.X, math.max(hoverPos.Y, fl.Position.Y + MIN_HEIGHT_ABOVE_FLOOR), hoverPos.Z)
                    end

                    -- เฟส 1: บินแนวราบไปเหนือเหรียญก่อน (ไม่ตัดเฉียงมุดพื้น)
                    local abovePos = Vector3.new(hoverPos.X, math.max(root.Position.Y, hoverPos.Y), hoverPos.Z)
                    local horizDist = (Vector2.new(abovePos.X, abovePos.Z) - Vector2.new(root.Position.X, root.Position.Z)).Magnitude
                    if horizDist > 4 then
                        moveTo(root, abovePos)
                    end

                    -- เฟส 2: ลงแนวดิ่งไปเหนือเหรียญเพื่อให้ touch ติด
                    if AUTO_COIN_COLLECT and target.Parent and session == Env.KuoCoinSession then
                        moveTo(root, hoverPos)

                        -- รอให้ระบบเหรียญเก็บเข้า backpack
                        local waitStart = tick()
                        while tick() - waitStart < PICKUP_WAIT do
                            if not AUTO_COIN_COLLECT or session ~= Env.KuoCoinSession then break end
                            task.wait(0.03)
                        end
                    end

                    -- เก็บเสร็จ (หรือพยายามแล้ว) -> ตัดออกจากคิว ไปคิวถัดไป
                    if route[1] == target then
                        table.remove(route, 1)
                    end
                else
                    task.wait(0.2)
                end
            else
                task.wait(0.2)
            end
        end
    end

    -- ถ้า session เปลี่ยน (Execute ใหม่) ให้หยุดและคืนค่าให้เรียบร้อย
    if runningNow then
        stopAndCleanup()
    end
end)

-- =========================  
-- 📢 CHAT ANNOUNCE (FIXED)  
-- =========================  
  
local TextChatService = game:GetService("TextChatService")  
local ReplicatedStorage = game:GetService("ReplicatedStorage")  
  
-- 🔥 ส่งแชท (โคตรเสถียร)  
local function sendChat(msg)  
pcall(function()  
if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then  
  
local channels = TextChatService:WaitForChild("TextChannels", 2)  
local channel = channels and channels:FindFirstChild("RBXGeneral")  
  
if channel then  
channel:SendAsync(msg)  
else  
warn("No RBXGeneral channel")  
end  
  
else  
ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")  
:WaitForChild("SayMessageRequest")  
:FireServer(msg, "All")  
end  
  
end)  
  
end  
  
-- 🔪 หา Murderer  
local function getMurderer()  
for _, plr in ipairs(Players:GetPlayers()) do  
if plr ~= player and getRole(plr) == "Murderer" then  
return plr  
end  
end  
end  
  
-- 👮 หา Sheriff  
local function getSheriffPlayer()  
for _, plr in ipairs(Players:GetPlayers()) do  
if plr ~= player and getRole(plr) == "Sheriff" then  
return plr  
end  
end  
end  
  
-- 🔁 Loop ประกาศ  
task.spawn(function()  
local announced = false  
  
while task.wait(0.1) do  
if not CHAT_ANNOUNCE then  
announced = false  
continue  
end  
  
if not announced then  
local murderer = getMurderer()  
local sheriff = getSheriffPlayer()  
  
if murderer and sheriff then  
local msg = "Murderer: "..murderer.Name..  
" | Sheriff: "..sheriff.Name..  
" | Kuo Hub"  
  
sendChat(msg)  
announced = true  
  
task.wait(0.01) -- ✅ ต้อง 1-2 วิ ถึงจะเสถียร  
  
end  
  
end  
  
-- 🔄 รีรอบใหม่  
if not getMurderer() and not getSheriffPlayer() then  
announced = false  
end  
  
end  
  
end)  
  
-- =========================  
-- SYSTEM: ANTI PLING (NO COLLIDE)  
-- =========================  
  
local function setCollision(character, state)  
for _, part in ipairs(character:GetDescendants()) do  
if part:IsA("BasePart") then  
part.CanCollide = state  
end  
end  
end  
  
local function applyNoCollide(player)  
if not player.Character then return end  
  
setCollision(player.Character, false)  
  
player.Character.DescendantAdded:Connect(function(part)  
if part:IsA("BasePart") then  
part.CanCollide = false  
end  
end)  
  
end  
  
-- =========================  
-- MAIN LOOP (TOGGLE CONTROL)  
-- =========================  
task.spawn(function()  
while task.wait(0.5) do  
if Anti_Pling then  
for _, plr in ipairs(Players:GetPlayers()) do  
if plr.Character then  
applyNoCollide(plr)  
end  
end  
else  
for _, plr in ipairs(Players:GetPlayers()) do  
if plr.Character then  
setCollision(plr.Character, true)  
end  
end  
end  
end  
end)  
  
-- =========================  
-- INVISIBLE (MM2 FIX)  
-- =========================  
  
local Players = game:GetService("Players")  
local RunService = game:GetService("RunService")  
  
local player = Players.LocalPlayer  
  
local bodyParts = {}
local character, humanoid, rootPart  
  
local function setupCharacter()  
character = player.Character or player.CharacterAdded:Wait()  
humanoid = character:WaitForChild("Humanoid")  
rootPart = character:WaitForChild("HumanoidRootPart")  
  
bodyParts = {}  
  
for _, v in pairs(character:GetDescendants()) do  
if v:IsA("BasePart") and v.Transparency == 0 then  
table.insert(bodyParts, v)  
end  
end  
  
end  
  
local function setInvisible(state)  
invisible = state  
  
for _, v in pairs(bodyParts) do  
v.Transparency = invisible and 0.5 or 0  
end  
  
end  
  
-- 🔥 ตัวนี้เอาไปใช้กับ Toggle  
function applyInvisible(state)  
setInvisible(state)  
end  
  
-- setup ครั้งแรก  
setupCharacter()  
  
-- ระบบล่องหน (ของเดิม 100%)  
RunService.Heartbeat:Connect(function()  
if invisible and rootPart and humanoid then  
local cf = rootPart.CFrame  
local camOff = humanoid.CameraOffset  
  
rootPart.CFrame = cf * CFrame.new(0, -200000, 0)  
humanoid.CameraOffset = Vector3.new(  
camOff.X,  
camOff.Y + 200000,  
camOff.Z  
)  
  
RunService.RenderStepped:Wait()  
  
rootPart.CFrame = cf  
humanoid.CameraOffset = camOff  
  
end  
  
end)  
  
-- Respawn Fix: ตั้งค่าระบบล่องหนใหม่เมื่อเกิดใหม่
player.CharacterAdded:Connect(function(newCharacter)
    -- ปิดสถานะล่องหนก่อนเริ่มตั้งค่าตัวละครใหม่
    invisible = false

    -- อัปเดตการอ้างอิงไปยังตัวละครใหม่
    character = newCharacter
    humanoid = newCharacter:WaitForChild("Humanoid")
    rootPart = newCharacter:WaitForChild("HumanoidRootPart")

    -- รอให้ชิ้นส่วนของตัวละครโหลดให้ครบ
    task.wait(0.5)

    -- ป้องกัน callback เก่าทำงานทับตัวละครที่เกิดใหม่กว่า
    if player.Character ~= newCharacter then
        return
    end

    -- สร้างรายการชิ้นส่วนใหม่สำหรับระบบล่องหน
    bodyParts = {}

    for _, v in ipairs(newCharacter:GetDescendants()) do
        if v:IsA("BasePart") and v.Transparency == 0 then
            table.insert(bodyParts, v)
        end
    end
end)
  
-- =========================  
-- GET GUN  
-- =========================  
  
local Players = game:GetService("Players")  
local LocalPlayer = Players.LocalPlayer  
  
-- =========================  
-- AIM SETTINGS  
-- =========================  
local AIMBOT_CONFIG = {  
  
-- ⚡ Predict ยิงไกล    
Prediction = 0.07,    
  
-- 🌍 ชดเชยแรงโน้มถ่วง    
GravityCompensation = 0.012,    
  
-- 🎲 Randomization    
Randomness = 0.008,    
  
-- ⚡ ความเร็วลูป    
ShootDelay = 0.003,  
  
}  
  
-- =========================  
-- GET GUN  
-- =========================  
local function getGun()  
  
local char = LocalPlayer.Character    
  
if not char then    
    return nil    
end    
  
return char:FindFirstChild("Gun")  
  
end  
  
-- =========================  
-- AUTO EQUIP GUN  
-- =========================  
local lastGunEquip = 0  
  
local function equipGun()  
  
if tick() - lastGunEquip < 0.25 then    
    return    
end    
  
lastGunEquip = tick()    
  
local char = LocalPlayer.Character    
local backpack =    
    LocalPlayer:FindFirstChild("Backpack")    
  
if not char or not backpack then    
    return    
end    
  
if not char:FindFirstChild("Gun") then    
  
    local gun =    
        backpack:FindFirstChild("Gun")    
  
    if gun then    
        gun.Parent = char    
    end    
end  
  
end  
  
-- =========================  
-- CHECK MURDERER  
-- =========================  
local function isMurderer(model)  
  
local plr =    
    Players:GetPlayerFromCharacter(model)    
  
if not plr then    
    return false    
end    
  
local bp = plr:FindFirstChild("Backpack")    
local char = plr.Character    
  
if (bp and bp:FindFirstChild("Knife")) or    
   (char and char:FindFirstChild("Knife")) then    
  
    return true    
end    
  
return false  
  
end  
  
-- =========================  
-- BODY AIM 100%  
-- =========================  
local function getSmartPart(targetChar)  
  
local hrp =    
    targetChar:FindFirstChild(    
        "HumanoidRootPart"    
    )    
  
if hrp then    
    return hrp    
end    
  
return targetChar:FindFirstChild("Head")  
  
end  
  
-- =========================  
-- ULTRA PREDICTION  
-- =========================  
local function getUltraPrediction(  
targetChar,  
originPos  
)  
  
local targetPart =    
    getSmartPart(targetChar)    
  
local root =    
    targetChar:FindFirstChild(    
        "HumanoidRootPart"    
    )    
  
if not targetPart or not root then    
    return nil    
end    
  
local velocity =    
    root.AssemblyLinearVelocity    
  
local distance =    
    (targetPart.Position    
    - originPos).Magnitude    
  
-- ⚡ Predict    
local travelTime =    
    distance    
    * AIMBOT_CONFIG.Prediction    
    / 100    
  
local predictedPos =    
    targetPart.Position    
    + (velocity * travelTime)    
  
-- 🌍 Gravity Compensation    
predictedPos =    
    predictedPos    
    + Vector3.new(    
        0,    
        distance    
        * AIMBOT_CONFIG.GravityCompensation,    
        0    
    )    
  
-- 🎲 Randomization    
predictedPos =    
    predictedPos    
    + Vector3.new(    
        math.random(-100,100)    
        * AIMBOT_CONFIG.Randomness,    
  
        math.random(-100,100)    
        * AIMBOT_CONFIG.Randomness,    
  
        math.random(-100,100)    
        * AIMBOT_CONFIG.Randomness    
    )    
  
-- 🔥 ยิงกลางตัว    
predictedPos =    
    predictedPos    
    + Vector3.new(0, -0.2, 0)    
  
return CFrame.new(predictedPos)  
  
end  
  
-- =========================  
-- WALL ORIGIN  
-- =========================  
local function getWallOrigin(targetChar)  
  
local char = LocalPlayer.Character    
  
if not char then    
    return nil    
end    
  
local root =    
    char:FindFirstChild(    
        "HumanoidRootPart"    
    )    
  
local targetRoot =    
    targetChar:FindFirstChild(    
        "HumanoidRootPart"    
    )    
  
if not root or not targetRoot then    
    return nil    
end    
  
local direction =    
    (targetRoot.Position    
    - root.Position).Unit    
  
-- 🔥 จุดยิงทะลุกำแพง    
local pos =    
    targetRoot.Position    
    - (direction * 3)    
  
return CFrame.new(pos)  
  
end  
  
-- =========================  
-- FIRE WALL  
-- =========================  
local function fireWall()  
  
equipGun()    
  
local gun = getGun()    
  
if not gun then    
    return    
end    
  
local shootEvent =    
    gun:FindFirstChild("Shoot")    
  
if not shootEvent then    
    return    
end    
  
-- 🔥 หา Murderer    
for _,plr in ipairs(    
    Players:GetPlayers()    
) do    
  
    if plr ~= LocalPlayer    
    and plr.Character then    
  
        local char = plr.Character    
  
        local humanoid =    
            char:FindFirstChild(    
                "Humanoid"    
            )    
  
        if humanoid    
        and humanoid.Health > 0    
        and isMurderer(char) then    
  
            -- 🔥 จุดยิงทะลุกำแพง    
            local originCF =    
                getWallOrigin(char)    
  
            if not originCF then    
                continue    
            end    
  
            local targetCF =    
                getUltraPrediction(    
                    char,    
                    originCF.Position    
                )    
  
            if targetCF then    
  
                pcall(function()    
  
                    shootEvent:FireServer(    
                        originCF,    
                        targetCF    
                    )    
  
                end)    
  
                break    
            end    
        end    
    end    
end  
  
end  
  
-- =========================  
-- LOOP  
-- =========================  
task.spawn(function()  
  
while task.wait(    
    AIMBOT_CONFIG.ShootDelay    
) do    
  
    if not Shot_AURA then    
        continue    
    end    
  
    pcall(function()    
        fireWall()    
    end)    
  
end  
  
end)  

-- =========================  
-- Info  
-- =========================  

Info:Section("📌 KuoHub Information | ข้อมูลสคริปต์")

Info:Button({
Title = "📅 Last Update | อัปเดตล่าสุด :20/12/2026",
Callback = function()
end
})

Info:Button({
Title = "🇹🇭 Developed By Thai | พัฒนาโดยคนไทย",
Callback = function()
end
})

Info:Button({
Title = "⚡ Script Version | เวอร์ชันสคริปต์ : v11.2 ultra+",
Callback = function()
end
})

Info:Button({
Title = "🛠 Status : ✔️| สถานะ : Stable✔️",
Callback = function()
end
})

-- =========================  
-- Fling  
-- =========================  

local Players = game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local p = Players.LocalPlayer
local GetPlayerData = ReplicatedStorage:FindFirstChild('GetPlayerData', true)

local FlingActive = false
local FlingAllActive = false
local flingSession = 0 -- ตัวนับเซสชัน ใช้ยกเลิกการฟลิงระหว่างทาง

getgenv().OldPos = nil
getgenv().FPDH = workspace.FallenPartsDestroyHeight

local function SkidFling(g, sessionId)
    local h = p.Character
    local i = h and h:FindFirstChildOfClass('Humanoid')
    local j = i and i.RootPart
    local k = g.Character

    --// ตรวจสอบทุกอย่างก่อน ถ้าไม่ผ่านให้ออกทันที (ยังไม่แตะกล้อง)
    if not (h and i and j and k) then return end

    local l = k:FindFirstChildOfClass('Humanoid')
    local m = l and l.RootPart
    local n = k:FindFirstChild('Head')

    if not l or l.Health <= 0 then return end
    if not m or not m.Parent then return end
    if l.Sit then return end
    if not k:FindFirstChildWhichIsA('BasePart') then return end

    local o = k:FindFirstChildOfClass('Accessory')
    local q = o and o:FindFirstChild('Handle')

    --// ผ่านการตรวจสอบแล้ว ค่อยเปลี่ยนกล้อง
    if j.Velocity.Magnitude < 50 then
        getgenv().OldPos = j.CFrame
    end

    if n then
        workspace.CurrentCamera.CameraSubject = n
    elseif q then
        workspace.CurrentCamera.CameraSubject = q
    else
        workspace.CurrentCamera.CameraSubject = l
    end

    local function r(part, offset, rot)
        j.CFrame = CFrame.new(part.Position) * offset * rot
        h:SetPrimaryPartCFrame(CFrame.new(part.Position) * offset * rot)
        j.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
        j.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
    end

    local function spin(part)
        local duration, startTime, rot = 2, tick(), 0

        repeat
            -- หยุดทันทีถ้า: กด Stop / เซสชันเปลี่ยน / เป้าหมายตาย / ตัวเราไม่พร้อม
            if not FlingActive or flingSession ~= sessionId then break end
            if not (part and part.Parent and l and l.Health > 0 and j and j.Parent) then break end

            if part.Velocity.Magnitude < 50 then
                rot = rot + 100

                r(part, CFrame.new(0, 1.5, 0) + l.MoveDirection * part.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0) + l.MoveDirection * part.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
                r(part, CFrame.new(0, 1.5, 0) + l.MoveDirection * part.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0) + l.MoveDirection * part.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
                r(part, CFrame.new(0, 1.5, 0) + l.MoveDirection, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0) + l.MoveDirection, CFrame.Angles(math.rad(rot), 0, 0))
                task.wait()
            else
                r(part, CFrame.new(0, 1.5, l.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, -l.WalkSpeed), CFrame.Angles(0, 0, 0))
                task.wait()
                r(part, CFrame.new(0, 1.5, l.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                r(part, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                task.wait()
            end
        until tick() > startTime + duration
    end

    workspace.FallenPartsDestroyHeight = 0 / 0

    local bv = Instance.new('BodyVelocity')
    bv.Parent = j
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)

    i:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

    if m then
        spin(m)
    elseif n then
        spin(n)
    elseif q then
        spin(q)
    end

    bv:Destroy()
    i:SetStateEnabled(Enum.HumanoidStateType.Seated, true)

    workspace.CurrentCamera.CameraSubject = i

    -- คืนตำแหน่งเฉพาะตอนยังอยู่ในเซสชันเดิม (กันการวนลูปคืนตำแหน่งซ้ำ)
    if getgenv().OldPos and flingSession == sessionId then
        local restoreStart = tick()

        repeat
            j.CFrame = getgenv().OldPos * CFrame.new(0, 0.5, 0)
            h:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, 0.5, 0))
            i:ChangeState('GettingUp')

            for _, v in pairs(h:GetChildren())do
                if v:IsA('BasePart') then
                    v.Velocity, v.RotVelocity = Vector3.new(), Vector3.new()
                end
            end

            task.wait()
        until (j.Position - getgenv().OldPos.p).Magnitude < 25 or tick() > restoreStart + 3

        workspace.FallenPartsDestroyHeight = getgenv().FPDH
    end
end

local function setStatus() end
local function idleLater() end

local function FlingByRole(role)
    if FlingActive then
        return
    end

    local target
    local success, data = pcall(function()
        return GetPlayerData:InvokeServer()
    end)

    if success and data then
        for _, plr in pairs(Players:GetPlayers())do
            if plr ~= p and plr:GetAttribute('Alive') == true then
                local info = data[plr.Name]
                if info and info.Role == role then
                    target = plr
                    break
                end
            end
        end
    end

    if not target then
        return
    end

    flingSession = flingSession + 1
    local sid = flingSession
    FlingActive = true

    task.spawn(function()
        pcall(SkidFling, target, sid)
        FlingActive = false

        if workspace.CurrentCamera and p.Character then
            workspace.CurrentCamera.CameraSubject = p.Character:FindFirstChildOfClass('Humanoid')
        end
    end)
end

local function FlingAll()
    if FlingActive then
        return
    end

    --// เก็บรายชื่อเหยื่อล่วงหน้า ตรวจสอบความพร้อมตั้งแต่ตอนนี้
    local victims = {}
    for _, plr in pairs(Players:GetPlayers())do
        if plr ~= p and plr:GetAttribute('Alive') == true and plr.Character
            and plr.Character:FindFirstChildOfClass('Humanoid')
            and plr.Character:FindFirstChildOfClass('Humanoid').Health > 0
            and plr.Character:FindFirstChild('HumanoidRootPart') then
            table.insert(victims, plr)
        end
    end

    if #victims == 0 then
        return
    end

    flingSession = flingSession + 1
    local sid = flingSession
    FlingActive = true
    FlingAllActive = true

    task.spawn(function()
        for index, plr in ipairs(victims)do
            -- หยุดทันทีถ้ากด Stop
            if not FlingAllActive or flingSession ~= sid then break end

            -- ตรวจว่าตัวเองยังพร้อมฟลิง
            if not (p.Character and p.Character:FindFirstChildOfClass('Humanoid')
                and p.Character:FindFirstChildOfClass('Humanoid').RootPart) then
                break
            end

            pcall(SkidFling, plr, sid)

            task.wait(0.6)
        end

        FlingActive = false
        FlingAllActive = false

        if workspace.CurrentCamera and p.Character then
            workspace.CurrentCamera.CameraSubject = p.Character:FindFirstChildOfClass('Humanoid')
        end
    end)
end

local function StopFling()
    flingSession = flingSession + 1 -- ยกเลิกลูปทุกเซสชันที่กำลังทำงาน
    FlingActive = false
    FlingAllActive = false
end

-- =========================  
-- UI  
-- =========================  
Home:AddDiscordInvite({  
Name = "Kuo Hub",  
Description = "Join server",  
Logo = "rbxassetid://126460540157931",  
Invite = "https://discord.gg/Apn2j9Fez",  
})
Home:Toggle({Title="ESP",Desc="ไฮไลต์ผู้เล่น",Callback=function(v) ESP_ENABLED=v end})  
Home:Toggle({Title ="Gun ESP",Desc ="ไฮไลต์ปืนตก",Callback =function(v) GunESP =v end})  
Home:Toggle({
	Title = "Fly",
	Desc = "บิน",
	Callback = function(v)
		setFly(v)
	end
})
	
Home:Toggle({Title="Auto Warp Gun",Desc="วาร์ปเก็บปืน",Callback=function(v) AUTO_WARP_GUN=v end})  
Home:Toggle({Title="Infinite Jump",Desc="กระโดดไม่จำกัด",Callback=function(v) INFINITE_JUMP=v end})  
Home:Toggle({Title="NoClip",Desc="ทะลุกำแพง",Callback=function(v) NOCLIP=v end})    
Combat:Toggle({
    Title = "Aim Lock",
    Desc = "ล็อคฆาตกร+FOV",
    Callback = function(v)
        AIMLOCK = v
        LOCK_TARGET = nil
    end
})
Combat:Toggle({Title="Auto Shoot",Desc="ยิงออโต้",Callback=function(v) AUTO_SHOOT=v end})  
Combat:Toggle({  
Title="Auto Knife",  
Desc="ปามีดอัตโนมัติ",  
Callback=function(v)  
AUTO_KNIFE=v  
end  
})  
Combat:Toggle({  
Title="Kill Aura",  
Desc="ฆ่าทุกคนอัตโนมัติ",  
Callback=function(v)  
KILL_AURA=v  
end  
})  
  
Home:Toggle({  
Title = "Auto Coin Collect",  
Desc = "ออโต้เก็บเหรียญ",  
Callback = function(v)  
AUTO_COIN_COLLECT = v  
end  
})  
  
Home:Toggle({  
Title="Reveal Role",  
Desc="เปิดเผยวายร้าย",  
Callback=function(v)  
CHAT_ANNOUNCE = v  
end  
})  
  
Home:Toggle({  
Title="Anti-Fling",  
Desc="กันปลิง",  
Callback=function(v)  
Anti_Pling = v  
end  
})  
  
Combat:Toggle({  
Title = "Shoot through the wall",  
Desc = "ยิงทะลุกำแพง",  
Callback = function(v)  
Shot_AURA = v  
end  
})  
  
Combat:Toggle({  
Title = "Invisible Mode",  
Desc = "ร่องหน",  
Callback = function(v)  
applyInvisible(v)  
end  
})  

Fling:Toggle({
    Title = "Fling Murderer",
    Desc = "ปลิงผู้เล่นที่เป็นฆาตกร",
    Callback = function(v)
        if v then
            FlingByRole("Murderer")
        else
            StopFling()
        end
    end
})

Fling:Toggle({
    Title = "Fling Sheriff",
    Desc = "ปลิงผู้เล่นที่เป็นนายอำเภอ",
    Callback = function(v)
        if v then
            FlingByRole("Sheriff")
        else
            StopFling()
        end
    end
})

Fling:Toggle({
    Title = "Fling All Players",
    Desc = "ปลิงผู้เล่นทั้งหมด",
    Callback = function(v)
        if v then
            FlingAll()
        else
            StopFling()
        end
    end
})

-- Toggle แยกต่างหากใน Tab Setting
Setting:Toggle({
    Title = "off/on Custom RGB",
    Desc = "เปลื่ยนสีธีม",
    Callback = function(v)
        Custom = v
        Window:SetCustomThemeEnabled(v)

        if v then
            Window:SetCustomRGB(R, G, B)
        end
    end
})

-- Slider สีแดง
Setting:AddSlider({
    Name = "Red (R)",
    Min = 0,
    Max = 255,
    Default = R,
    Callback = function(v)
        R = v
        Window:SetCustomRGB(R, G, B)
    end
})

-- Slider สีเขียว
Setting:AddSlider({
    Name = "Green (G)",
    Min = 0,
    Max = 255,
    Default = G,
    Callback = function(v)
        G = v
        Window:SetCustomRGB(R, G, B)
    end
})

-- Slider สีน้ำเงิน
Setting:AddSlider({
    Name = "Blue (B)",
    Min = 0,
    Max = 255,
    Default = B,
    Callback = function(v)
        B = v
        Window:SetCustomRGB(R, G, B)
    end
})


Home:AddSlider({
	Name = "Adjust walk speed",
	Min = 16,
	Max = 200,
	Default = 16,
	Callback = function(v)
		walkSpeed = v
	end
})

game:GetService("RunService").Heartbeat:Connect(function()
	local character = game.Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.WalkSpeed = walkSpeed
	end
end)

--========================
-- RESPAWN FIX
--========================

player.CharacterAdded:Connect(function(char)
    task.wait(0.5)

    -- ตรวจสอบว่าตัวละครนี้ยังเป็นตัวละครปัจจุบัน
    if player.Character ~= char then
        return
    end

    local humanoid = char:WaitForChild("Humanoid")
    humanoid.WalkSpeed = walkSpeed
end)
  
Home:AddSlider({
	Name = "Adjust flight speed",
	Min = 1,
	Max = 200,
	Default = 60,
	Callback = function(v)
		speed = v
	end
})
  
Home:AddSlider({  
Name = "Coin Collect Speed",  
Min = 16,  
Max = 200,  
Default = 30,  
Callback = function(v)  
COIN_SPEED = v  
end  
})  
  
-- KEY  
UIS.InputBegan:Connect(function(i,g)  
if not g and i.KeyCode == Enum.KeyCode.F then  
setFly(not Flying)  
end  
end)
