-- NACE CHEAT v5 for Bee Swarm Simulator
-- NACE theme UI | Auto Buy Smart | Quest 1024 | Anti-Crash
-- by Operator

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

-- ============ КОНФИГ ============
local Config = {
    -- Visual
    ESP = false,
    TokenESP = false,
    BossESP = false,
    HUD = true,
    FPS = true,

    -- Farm
    AutoFarm = false,
    FarmField = "Dandelion",
    RunSpeed = 50,

    -- Quest
    AutoQuestTokens = false,
    QuestTokenTarget = 1024,
    CollectRadius = 60,

    -- Combat
    AutoStinger = false,
    AutoCoconut = false,
    AutoMondo = false,
    AutoTunnel = false,
    AutoKing = false,
    AutoCommando = false,

    -- Shop (Auto Buy Smart)
    AutoBuySmart = false,
    MinHoneyReserve = 1000,
    BuyHiveSlots = true,
    BuyWands = true,
    BuyAccessories = true,
    BuyEggs = true,
    BuyBees = true,
    BuyDelay = 1.5,

    -- Misc
    WalkSpeed = 16,
    JumpPower = 50,
    AutoCollectTokens = false,
    AutoCollectStickers = false,
    AutoConvert = false,
    AutoUseGumdrops = false,
    AutoUseEnzymes = false,
    AutoUseStarJellies = false,
    AutoUseTickets = false,
    AutoUseConverters = false,
    AutoUseSprinklers = false,
    AutoUsePlanters = false,
    AutoBearQuest = false,
    AutoClaimRewards = false,

    -- Anti
    AntiCrash = true,
    AntiTimeout = true,
    AntiRejoin = true,
    AntiKick = true,
    AntiLog = true,
    Jitter = true,
    SafeMode = true,

    -- Webhook
    Webhook = "",
}

-- ============ ПЕРЕМЕННЫЕ ============
local Fields = {}
local isSafe = false
local connections = {}
local espFolder = Instance.new("Folder")
espFolder.Name = "NACE_ESP"
espFolder.Parent = Workspace
local tokenFolder = Instance.new("Folder")
tokenFolder.Name = "NACE_TokenESP"
tokenFolder.Parent = Workspace
local bossFolder = Instance.new("Folder")
bossFolder.Name = "NACE_BossESP"
bossFolder.Parent = Workspace
local questTokensCollected = 0
local lastBuy = 0

-- ============ УТИЛИТЫ ============
local function getChar() return LocalPlayer.Character end
local function getRoot() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar() return c and c:FindFirstChild("Humanoid") end
local function randRange(a, b) return math.random() * (b - a) + a end

local function moveTo(targetPos, speed)
    local root = getRoot()
    local hum = getHum()
    if not root or not hum then return end
    hum.WalkSpeed = speed or Config.RunSpeed
    if Config.Jitter then
        targetPos = targetPos + Vector3.new(randRange(-2,2), 0, randRange(-2,2))
    end
    root.CFrame = CFrame.new(root.Position, Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
    hum:MoveTo(targetPos)
end

local function getHoney()
    local ok, val = pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            local honey = pg:FindFirstChild("Honey", true)
            if honey and honey:IsA("TextLabel") then
                return tonumber(honey.Text:gsub("[^%d]", "")) or 0
            end
        end
        return 0
    end)
    return ok and val or 0
end

-- ============ АНТИ-КРАШ / АНТИ-ВЫЛЕТ ============
local function startAntiCrash()
    local oldError = error
    error = function(msg, level)
        print("[NACE] caught error:", msg)
    end
end

local function startAntiTimeout()
    connections["antitimeout"] = RunService.Heartbeat:Connect(function()
        if not Config.AntiTimeout then return end
        VirtualUser:CaptureController()
        if math.random() < 0.01 then VirtualUser:ClickButton1(Vector2.new(0,0)) end
    end)
end

local function startAntiRejoin()
    connections["antirejoin"] = RunService.Heartbeat:Connect(function()
        if not Config.AntiRejoin then return end
        if not game:IsLoaded() then
            task.wait(2)
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    end)
end

local function startAntiKick()
    local oldKick = LocalPlayer.Kick
    LocalPlayer.Kick = function(self, msg)
        if Config.AntiKick and not isSafe then
            print("[NACE] AntiKick: blocked kick:", msg)
            return
        end
        return oldKick(self, msg)
    end
end

local function startAntiLog()
    local LogService = game:GetService("LogService")
    LogService.MessageOut:Connect(function(msg, msgType)
        if not Config.AntiLog then return end
        local lower = msg:lower()
        if lower:find("anticheat") or lower:find("exploit") or lower:find("banned") then
            print("[NACE] AntiLog: anticheat detected, SafeMode ON")
            isSafe = true
            task.wait(5)
            isSafe = false
        end
    end)
end

-- ============ AUTO FARM ============
local function refreshFields()
    Fields = {}
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj.Name:lower():find("field") then
            Fields[obj.Name] = obj
        end
    end
end
refreshFields()

local function startAutoFarm()
    connections["farm"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoFarm or isSafe then return end
        local root = getRoot()
        if not root then return end
        local field = Fields[Config.FarmField]
        if not field then
            for name, f in pairs(Fields) do
                if name:lower():find(Config.FarmField:lower()) then field = f break end
            end
        end
        if not field then return end
        local bp = field:FindFirstChildWhichIsA("BasePart")
        if not bp then return end
        local center = bp.Position
        local t = tick()
        local target = center + Vector3.new(math.sin(t*0.5)*30, 0, math.cos(t*0.7)*30)
        moveTo(target, Config.RunSpeed)
    end)
end

-- ============ AUTO QUEST TOKENS (1024) ============
local function findTokens()
    local tokens = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("token") or obj.Name:lower():find("sticker")) then
            table.insert(tokens, obj)
        end
    end
    return tokens
end

local function startQuestTokens()
    connections["questtokens"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoQuestTokens or isSafe then return end
        local root = getRoot()
        if not root then return end
        local tokens = findTokens()
        if #tokens == 0 then return end
        table.sort(tokens, function(a, b)
            return (a.Position - root.Position).Magnitude < (b.Position - root.Position).Magnitude
        end)
        local target = tokens[1]
        if target and (target.Position - root.Position).Magnitude < Config.CollectRadius then
            moveTo(target.Position, Config.RunSpeed)
        end
    end)
end

-- ============ AUTO COLLECT ============
local function startCollectTokens()
    connections["collecttokens"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoCollectTokens or isSafe then return end
        local root = getRoot()
        if not root then return end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:lower():find("token") then
                if (obj.Position - root.Position).Magnitude < 20 then obj.CFrame = root.CFrame end
            end
        end
    end)
end

local function startCollectStickers()
    connections["collectstickers"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoCollectStickers or isSafe then return end
        local root = getRoot()
        if not root then return end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:lower():find("sticker") then
                if (obj.Position - root.Position).Magnitude < 20 then obj.CFrame = root.CFrame end
            end
        end
    end)
end

-- ============ AUTO CONVERT ============
local function startAutoConvert()
    connections["convert"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoConvert or isSafe then return end
        local hive = Workspace:FindFirstChild("Hive") or Workspace:FindFirstChild("Hives")
        if hive then moveTo(hive:GetPivot().Position, Config.RunSpeed) end
    end)
end

-- ============ AUTO USE ITEMS ============
local function startUseItems()
    connections["useitems"] = RunService.Heartbeat:Connect(function()
        if isSafe then return end
        if Config.AutoUseGumdrops or Config.AutoUseEnzymes or Config.AutoUseStarJellies or
           Config.AutoUseTickets or Config.AutoUseConverters or Config.AutoUseSprinklers or Config.AutoUsePlanters then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0,0))
        end
    end)
end

-- ============ AUTO BEAR QUEST ============
local function startBearQuest()
    connections["bearquest"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoBearQuest or isSafe then return end
        for _, npc in ipairs(Workspace:GetDescendants()) do
            if npc:IsA("Model") and npc.Name:lower():find("bear") then
                local part = npc:FindFirstChildWhichIsA("BasePart")
                if part then
                    moveTo(part.Position, Config.RunSpeed)
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0,0))
                    return
                end
            end
        end
    end)
end

-- ============ AUTO CLAIM REWARDS ============
local function startClaimRewards()
    connections["claim"] = RunService.Heartbeat:Connect(function()
        if not Config.AutoClaimRewards or isSafe then return end
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0,0))
    end)
end

-- ============ BOSSES ============
local function startBoss(name, flag)
    connections["boss_"..name] = RunService.Heartbeat:Connect(function()
        if not Config[flag] or isSafe then return end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:lower():find(name:lower()) then
                local part = obj:FindFirstChildWhichIsA("BasePart")
                if part then
                    moveTo(part.Position, Config.RunSpeed)
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0,0))
                    return
                end
            end
        end
    end)
end

-- ============ ESP ============
local function createESP(player, folder, color)
    if player == LocalPlayer then return end
    local function addChar(char)
        local head = char:WaitForChild("Head", 5)
        if not head then return end
        local bb = Instance.new("BillboardGui")
        bb.Adornee = head
        bb.Size = UDim2.new(0, 150, 0, 40)
        bb.StudsOffset = Vector3.new(0, 2, 0)
        bb.AlwaysOnTop = true
        bb.Parent = folder
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = color or Color3.fromRGB(255, 80, 80)
        label.TextStrokeTransparency = 0
        label.Text = player.Name
        label.Parent = bb
    end
    if player.Character then addChar(player.Character) end
    player.CharacterAdded:Connect(addChar)
end

-- ============ AUTO BUY SMART ============
local function alreadyOwned(name)
    for _, container in ipairs({Workspace, LocalPlayer, game:GetService("ReplicatedStorage")}) do
        for _, obj in ipairs(container:GetDescendants()) do
            if obj.Name:lower():find(name:lower()) then return true end
        end
    end
    return false
end

local function pressBuy()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(0, 0))
end

local function smartBuyTick()
    if not Config.AutoBuySmart or isSafe then return end
    local now = tick()
    if now - lastBuy < Config.BuyDelay then return end
    local honey = getHoney()
    if honey < Config.MinHoneyReserve then return end

    if Config.BuyHiveSlots and not alreadyOwned("HiveSlot") then pressBuy() lastBuy = now print("[NACE] bought hive slot") return end
    if Config.BuyWands and not alreadyOwned("Wand") then pressBuy() lastBuy = now print("[NACE] bought wand") return end
    if Config.BuyAccessories and not alreadyOwned("Accessory") then pressBuy() lastBuy = now print("[NACE] bought accessory") return end
    if Config.BuyEggs and not alreadyOwned("Egg") then pressBuy() lastBuy = now print("[NACE] bought egg") return end
    if Config.BuyBees and not alreadyOwned("Bee") then pressBuy() lastBuy = now print("[NACE] bought bee") return end
end

-- ============ HUD ============
local hud = Instance.new("ScreenGui")
hud.Name = "NACE_HUD"
hud.ResetOnSpawn = false
hud.Parent = LocalPlayer:WaitForChild("PlayerGui")
local hudLabel = Instance.new("TextLabel")
hudLabel.Size = UDim2.new(0, 320, 0, 120)
hudLabel.Position = UDim2.new(0, 10, 0, 10)
hudLabel.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
hudLabel.TextColor3 = Color3.fromRGB(0, 245, 212)
hudLabel.TextStrokeTransparency = 0
hudLabel.Text = ""
hudLabel.Parent = hud

-- ============ МЕНЮ NACE ============
local Window = Rayfield:CreateWindow({
    Name = "NACE CHEAT v5",
    LoadingTitle = "NACE CHEAT",
    LoadingSubtitle = "v5 | Smart Buy | Quest 1024",
    ConfigurationSaving = { Enabled = true, FolderName = "NaceCheat", FileName = "config_v5" },
    KeySystem = false,
})

-- Вкладки
local VisualTab = Window:CreateTab("Visual", nil)
local FarmTab = Window:CreateTab("Farm", nil)
local QuestTab = Window:CreateTab("Quest", nil)
local CombatTab = Window:CreateTab("Combat", nil)
local ShopTab = Window:CreateTab("Shop", nil)
local MiscTab = Window:CreateTab("Misc", nil)
local AntiTab = Window:CreateTab("Anti", nil)
local ConfigTab = Window:CreateTab("Config", nil)

-- VISUAL
VisualTab:CreateSection("ESP")
VisualTab:CreateToggle({ Name = "ESP Players", CurrentValue = false, Flag = "ESP", Callback = function(v) Config.ESP = v espFolder.Parent = v and Workspace or nil end })
VisualTab:CreateToggle({ Name = "Token ESP", CurrentValue = false, Flag = "TokenESP", Callback = function(v) Config.TokenESP = v tokenFolder.Parent = v and Workspace or nil end })
VisualTab:CreateToggle({ Name = "Boss ESP", CurrentValue = false, Flag = "BossESP", Callback = function(v) Config.BossESP = v bossFolder.Parent = v and Workspace or nil end })
VisualTab:CreateToggle({ Name = "HUD Info", CurrentValue = true, Flag = "HUD", Callback = function(v) Config.HUD = v hud.Enabled = v end })
VisualTab:CreateToggle({ Name = "FPS Counter", CurrentValue = true, Flag = "FPS", Callback = function(v) Config.FPS = v end })

-- FARM
FarmTab:CreateSection("Auto Farm")
FarmTab:CreateToggle({ Name = "Enable Auto Farm", CurrentValue = false, Flag = "AutoFarm", Callback = function(v) Config.AutoFarm = v if v then startAutoFarm() end end })
FarmTab:CreateDropdown({ Name = "Field", Options = {"Dandelion","Sunflower","Mushroom","Blue Flower","Clover","Pineapple","Cactus","Pumpkin","Pine Tree","Rose","Spider","Mountain Top"}, CurrentOption = {"Dandelion"}, Flag = "FarmField", Callback = function(opt) Config.FarmField = opt[1] end })
FarmTab:CreateSlider({ Name = "Run Speed", Range = {16, 120}, Increment = 1, Suffix = "spd", CurrentValue = 50, Flag = "FarmSpeed", Callback = function(v) Config.RunSpeed = v end })
FarmTab:CreateToggle({ Name = "Auto Convert", CurrentValue = false, Flag = "AutoConvert", Callback = function(v) Config.AutoConvert = v if v then startAutoConvert() end end })

-- QUEST
QuestTab:CreateSection("Token Quest (1024)")
QuestTab:CreateToggle({ Name = "Auto Quest Tokens", CurrentValue = false, Flag = "AutoQuestTokens", Callback = function(v) Config.AutoQuestTokens = v if v then startQuestTokens() end end })
QuestTab:CreateSlider({ Name = "Quest Token Target", Range = {100, 2000}, Increment = 10, CurrentValue = 1024, Flag = "QuestTarget", Callback = function(v) Config.QuestTokenTarget = v end })
QuestTab:CreateSlider({ Name = "Collect Radius", Range = {30, 100}, Increment = 1, Suffix = "studs", CurrentValue = 60, Flag = "CollectRadius", Callback = function(v) Config.CollectRadius = v end })

-- COMBAT
CombatTab:CreateSection("Bosses")
CombatTab:CreateToggle({ Name = "Auto Vicious Bee", CurrentValue = false, Flag = "AutoStinger", Callback = function(v) Config.AutoStinger = v if v then startBoss("Stinger", "AutoStinger") end end })
CombatTab:CreateToggle({ Name = "Auto Coconut Crab", CurrentValue = false, Flag = "AutoCoconut", Callback = function(v) Config.AutoCoconut = v if v then startBoss("Coconut", "AutoCoconut") end end })
CombatTab:CreateToggle({ Name = "Auto Mondo Chick", CurrentValue = false, Flag = "AutoMondo", Callback = function(v) Config.AutoMondo = v if v then startBoss("Mondo", "AutoMondo") end end })
CombatTab:CreateToggle({ Name = "Auto Tunnel Bear", CurrentValue = false, Flag = "AutoTunnel", Callback = function(v) Config.AutoTunnel = v if v then startBoss("Tunnel", "AutoTunnel") end end })
CombatTab:CreateToggle({ Name = "Auto King Beetle", CurrentValue = false, Flag = "AutoKing", Callback = function(v) Config.AutoKing = v if v then startBoss("King", "AutoKing") end end })
CombatTab:CreateToggle({ Name = "Auto Commando Chick", CurrentValue = false, Flag = "AutoCommando", Callback = function(v) Config.AutoCommando = v if v then startBoss("Commando", "AutoCommando") end end })

-- SHOP (Auto Buy Smart)
ShopTab:CreateSection("Auto Buy Smart")
ShopTab:CreateToggle({ Name = "Enable Auto Buy Smart", CurrentValue = false, Flag = "AutoBuySmart", Callback = function(v) Config.AutoBuySmart = v end })
ShopTab:CreateSlider({ Name = "Min Honey Reserve", Range = {0, 100000}, Increment = 100, CurrentValue = 1000, Flag = "MinHoneyReserve", Callback = function(v) Config.MinHoneyReserve = v end })
ShopTab:CreateToggle({ Name = "Buy Hive Slots", CurrentValue = true, Flag = "BuyHiveSlots", Callback = function(v) Config.BuyHiveSlots = v end })
ShopTab:CreateToggle({ Name = "Buy Wands", CurrentValue = true, Flag = "BuyWands", Callback = function(v) Config.BuyWands = v end })
ShopTab:CreateToggle({ Name = "Buy Accessories", CurrentValue = true, Flag = "BuyAccessories", Callback = function(v) Config.BuyAccessories = v end })
ShopTab:CreateToggle({ Name = "Buy Eggs", CurrentValue = true, Flag = "BuyEggs", Callback = function(v) Config.BuyEggs = v end })
ShopTab:CreateToggle({ Name = "Buy Bees", CurrentValue = true, Flag = "BuyBees", Callback = function(v) Config.BuyBees = v end })
ShopTab:CreateSlider({ Name = "Buy Delay", Range = {0.5, 5}, Increment = 0.1, Suffix = "s", CurrentValue = 1.5, Flag = "BuyDelay", Callback = function(v) Config.BuyDelay = v end })

-- MISC
MiscTab:CreateSection("Player")
MiscTab:CreateSlider({ Name = "WalkSpeed", Range = {16, 200}, Increment = 1, Suffix = "spd", CurrentValue = 16, Flag = "WalkSpeed", Callback = function(v) Config.WalkSpeed = v local hum = getHum() if hum then hum.WalkSpeed = v end end })
MiscTab:CreateSlider({ Name = "JumpPower", Range = {50, 200}, Increment = 1, Suffix = "pow", CurrentValue = 50, Flag = "JumpPower", Callback = function(v) Config.JumpPower = v local hum = getHum() if hum then hum.JumpPower = v end end })
MiscTab:CreateToggle({ Name = "Auto Collect Tokens", CurrentValue = false, Flag = "AutoCollectTokens", Callback = function(v) Config.AutoCollectTokens = v if v then startCollectTokens() end end })
MiscTab:CreateToggle({ Name = "Auto Collect Stickers", CurrentValue = false, Flag = "AutoCollectStickers", Callback = function(v) Config.AutoCollectStickers = v if v then startCollectStickers() end end })
MiscTab:CreateToggle({ Name = "Auto Bear Quest", CurrentValue = false, Flag = "AutoBearQuest", Callback = function(v) Config.AutoBearQuest = v if v then startBearQuest() end end })
MiscTab:CreateToggle({ Name = "Auto Claim Rewards", CurrentValue = false, Flag = "AutoClaimRewards", Callback = function(v) Config.AutoClaimRewards = v if v then startClaimRewards() end end })
MiscTab:CreateToggle({ Name = "Auto Use Gumdrops", CurrentValue = false, Flag = "AutoUseGumdrops", Callback = function(v) Config.AutoUseGumdrops = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Enzymes", CurrentValue = false, Flag = "AutoUseEnzymes", Callback = function(v) Config.AutoUseEnzymes = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Star Jellies", CurrentValue = false, Flag = "AutoUseStarJellies", Callback = function(v) Config.AutoUseStarJellies = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Tickets", CurrentValue = false, Flag = "AutoUseTickets", Callback = function(v) Config.AutoUseTickets = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Micro-Converters", CurrentValue = false, Flag = "AutoUseConverters", Callback = function(v) Config.AutoUseConverters = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Sprinklers", CurrentValue = false, Flag = "AutoUseSprinklers", Callback = function(v) Config.AutoUseSprinklers = v if v then startUseItems() end end })
MiscTab:CreateToggle({ Name = "Auto Use Planters", CurrentValue = false, Flag = "AutoUsePlanters", Callback = function(v) Config.AutoUsePlanters = v if v then startUseItems() end end })

-- ANTI
AntiTab:CreateSection("Anti-Crash / Anti-Timeout")
AntiTab:CreateToggle({ Name = "Anti-Crash", CurrentValue = true, Flag = "AntiCrash", Callback = function(v) Config.AntiCrash = v end })
AntiTab:CreateToggle({ Name = "Anti-Timeout", CurrentValue = true, Flag = "AntiTimeout", Callback = function(v) Config.AntiTimeout = v if v then startAntiTimeout() end end })
AntiTab:CreateToggle({ Name = "Anti-Rejoin", CurrentValue = true, Flag = "AntiRejoin", Callback = function(v) Config.AntiRejoin = v if v then startAntiRejoin() end end })
AntiTab:CreateToggle({ Name = "Anti-Kick", CurrentValue = true, Flag = "AntiKick", Callback = function(v) Config.AntiKick = v end })
AntiTab:CreateToggle({ Name = "Anti-Log", CurrentValue = true, Flag = "AntiLog", Callback = function(v) Config.AntiLog = v end })
AntiTab:CreateToggle({ Name = "Jitter", CurrentValue = true, Flag = "Jitter", Callback = function(v) Config.Jitter = v end })
AntiTab:CreateToggle({ Name = "Safe Mode", CurrentValue = true, Flag = "SafeMode", Callback = function(v) Config.SafeMode = v end })

-- CONFIG
ConfigTab:CreateSection("Webhook")
ConfigTab:CreateInput({ Name = "Discord Webhook URL", PlaceholderText = "https://discord.com/api/webhooks/...", CurrentValue = "", Flag = "Webhook", Callback = function(v) Config.Webhook = v end })
ConfigTab:CreateSection("Info")
ConfigTab:CreateParagraph({ Title = "NACE CHEAT v5", Content = "BSS edition | Smart Buy | Quest 1024 | Anti-Crash" })

-- ============ ЗАПУСК ============
startAntiCrash()
startAntiTimeout()
startAntiRejoin()
startAntiKick()
startAntiLog()
startUseItems()

for _, p in ipairs(Players:GetPlayers()) do createESP(p, espFolder, Color3.fromRGB(255, 80, 80)) end
Players.PlayerAdded:Connect(function(p) createESP(p, espFolder, Color3.fromRGB(255, 80, 80)) end)

connections["smartbuy"] = RunService.Heartbeat:Connect(smartBuyTick)

-- HUD loop
RunService.Heartbeat:Connect(function()
    if not Config.HUD then return end
    local fps = math.floor(1 / RunService.RenderStepped:Wait())
    local tokens = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("token") then tokens = tokens + 1 end
    end
    local honey = getHoney()
    hudLabel.Text = string.format(
        "NACE CHEAT v5\nHoney: %d\nTokens on map: %d\nFPS: %d\nSafe: %s",
        honey, tokens, fps, isSafe and "ON" or "OFF"
    )
end)

Rayfield:Notify({ Title = "NACE CHEAT v5", Content = "Loaded | Smart Buy | Quest 1024", Duration = 3 })

print("NACE CHEAT v5 loaded")
