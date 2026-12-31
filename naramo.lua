if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SCRIPT_VERSION = "2026-12-12 r93 · 反挂机 xk 逻辑 + 自瞄部位 + 娱乐按钮 + 车辆手机按键（静默自瞄已封存）"

local MOD_USERNAMES = {
    "Quaza_Keidoo", "Exinatiny", "korraged", "crafty_jayden12356", "Nixxorei",
    "Joemotheris", "Danny_Will", "Ps2cho_k", "AvariciousBlake", "angwaves",
    "akaidoj", "Pink_Unoriginality", "SpukenderGeist", "Hexagge", "KamilCraft123",
    "Ihatebloxxed_hotel2", "JohnsonOsborn2", "XKatieKillzX", "NicoOfTheHell", "Johniesplaytime",
    "KDmaster2107", "That_Guy231242", "radchallenge", "cmperaino1213", "crafty_jayden123456",
    "Noobgaming565", "sugary3334", "MaskedWarrior36", "Helios458", "TimorousShadow",
    "DartImperlum", "Franioboss", "LT_Hxro", "cgmhnhgd", "redactedvk",
    "ComSera", "CelestineKavvyyyyy", "mrgumybears7", "zenith1234567", "Argenos",
    "Basically_Ren", "Marshium", "smxszk", "CelestineArcturyx", "EndrMOD",
    "IBI_Gunslinger", "polaskibb", "nypdpolice74", "ArchonFonik", "cj01113",
    "catritonixx", "nullipotent", "Zind_ex", "Vermelt", "Blaley",
    "milltary123321", "AFDGHVDV", "SolarisOrbit", "cpt_connor", "Voltronvoltage",
}

NARAMO_8NEC = {
    members = {},
    color = Color3.fromRGB(190, 130, 255),
}

function NARAMO_8NEC.Add(list, rank, level)
    for _, name in ipairs(list) do
        local key = string.lower(name)
        local prev = NARAMO_8NEC.members[key]
        if not prev or (level or 0) > (prev.level or 0) then
            NARAMO_8NEC.members[key] = { name = name, rank = rank, level = level }
        end
    end
end

NARAMO_8NEC.Add({
    "CaterSuper", "TimorousShadow", "SpookyTaco4", "ScottFaber", "KaxAkimbo",
    "Vermelt", "AnonymousBuildingAlt", "catritonixx", "player356377",
}, "Dev", 900)
NARAMO_8NEC.Add({ "TimorousShadow", "Vermelt", "catritonixx" }, "Administration", 850)
NARAMO_8NEC.Add({
    "DartImperlum", "Dartlmperlum", "CelestineArcturyx", "SolarisOrbit", "nullipotent",
}, "TeamLead", 501)
NARAMO_8NEC.Add({
    "IBI_Gunslinger", "JohnsonOsborn2", "Danny_Will", "NicoOfTheHell", "KamilCraft123",
    "angwaves", "Ps2cho_k", "Exinatiny", "Nixxorei", "korraged", "XKatieKillzX",
    "Ihatebloxxed_hotel2", "lhatebloxxed_hotel2", "Hexagge", "SpukenderGeist",
    "Pink_Unoriginality", "Pink_Unoriginaliry", "akaidoj", "cmperaino1213",
    "NeptunianRings", "That_Guy231242", "Johniesplaytime", "KDmaster2107",
    "sugary3334", "redactedvk", "Franioboss", "LT_Hxro", "cgmhnhgd",
    "CelestineKavvyyyyy", "ComSera", "Basically_Ren", "smxszk", "mrgumybears7",
    "Marshium", "zenith1234567", "polaskibb", "ArchonFonik", "nypdpolice74",
}, "Staff", 301)
NARAMO_8NEC.Add({ "TheBestVineYard", "GeneralDroid", "lts_PupBee" }, "内容创作者", nil)

function NARAMO_8NEC.Get(name)
    if type(name) ~= "string" then return nil end
    return NARAMO_8NEC.members[string.lower(name)]
end

function NARAMO_8NEC.Is(name)
    return NARAMO_8NEC.Get(name) ~= nil
end

function NARAMO_8NEC.Tag(name)
    local member = NARAMO_8NEC.Get(name)
    if not member then return nil end
    if member.level then
        return string.format("%s %d", member.rank, member.level)
    end
    return member.rank
end

NARAMO_2NIA = {
    color = Color3.fromRGB(160, 160, 160),
    members = {
        "harrtnt",
        "Blaley",
        "catritonixx",
        "warhaker",
        "TheBritishAreCringe",
        "joaoyanojp",
        "thompsona123",
        "johan5679",
    },
}
NARAMO_2NIA.set = {}
for _, n in ipairs(NARAMO_2NIA.members) do
    NARAMO_2NIA.set[string.lower(n)] = true
end

function NARAMO_2NIA.Is(name)
    return type(name) == "string" and NARAMO_2NIA.set[string.lower(name)] == true
end

NARAMO_HIDDEN_NAMES = {
    "cn541d88", "QAQnarWNamob", "QAQnarWNamoc", "QAQnarPMamoa",
    "QAQnarPMamob", "QAQnarLOamoa", "QAQnarLOnara", "QAQnarTESTamoa",
    "AAB134679",
}
NARAMO_HIDDEN_SET = {}
for _, n in ipairs(NARAMO_HIDDEN_NAMES) do NARAMO_HIDDEN_SET[string.lower(n)] = true end

function NARAMO_IsHiddenName(name)
    return type(name) == "string" and NARAMO_HIDDEN_SET[string.lower(name)] == true
end

local ADMIN_TEAM_KEYWORDS = "联邦,government,federal,admin,moderator,staff"
local HV_TEAM_KEYWORDS = "plantdirector,总监"

local State = {
    InfJump = false, Noclip = false, FullBright = false, UnlockChat = false, UnlockFPS = false,
    NameHide = false,
    OwnAvatar = false,
    SkyWalk = false,
    InstantInteract = false,
    WrenchRepair = false, WrenchAutoRepair = false, WrenchAutoDist = 20,
    WrenchAutoCooldownMs = 500, WrenchAutoTickMs = 100,
    MopAuto = false, MopDist = 7, GlassAuto = false, GlassDist = 7, CleanCooldownMs = 800,
    WrenchTourMop = false, WrenchTourGlass = false,
    WrenchTour = false, WrenchTourSpeed = 50, WrenchTourArrive = 12, WrenchTourPoints = {}, WrenchTourHold = 8,
    WrenchTourMark = false,
    WrenchTourCooldown = 180, WrenchSkipAbove = 95,
    InfiniteAmmo = false, InfiniteReserveAmmo = false, AmmoFields = "", AmmoPollOnly = false,
    ESPEnabled = false, ESPBox = false, ESPName = false, ESPDistance = false, ESPHealth = false, ESPTracer = false, ESPHighlight = false, ESPColorIdx = 1,
    ESPMaxDist = 1000,
    ESPTeammates = false,
    AdminHighlight = false, HVHighlight = false, TeamNotifyEnabled = false,
    Highlight8nec = false,
    Highlight2nia = false,
    HighlightANRO = false,
    HighlightNES = false,
    HighlightSMP = false,
    FactionColorAll = false,
    Detect8nec = false,
    Detect2nia = false,
    AimbotEnabled = false, AimbotFOV = 120, ShowFOV = false, TargetPart = "Head", AimbotPredict = false, AimbotSpeed = 1000,
    OnlyGunAim = false,
    AimStickyLock = false,
    WallCheck = false,
    SilentAim = false, SilentRange = 300, SilentTeamCheck = false, SilentDryRun = false, SilentForceHook = false,
    AutoFire = false, AutoFireClick = false, AutoFireIntervalMs = 80,
    AutoFireSafe = false, AutoFireSafeDist = 150,
    AutoFireSafeIgnore = {},
    AimSpeedAuto = false, AimDropComp = false, AimSpeedLiveRead = false,
    AimMaxDist = 1000,
    AimMobileActive = false, NpcAimMobileActive = false,
    NPCESPEnabled = false, NPCESPBox = false, NPCESPName = false, NPCESPHealth = false, NPCESPDistance = false,
    NPCESPHighlight = false,
    NPCESPLimit = 60, NPCESPMaxDist = 800, NPCNameFilter = "", NPCHitboxMode = false,
    NPCAimEnabled = false, NPCAimFOV = 200,
    VehiclePushEnabled = false, VehiclePushSpeed = 120,
    VehiclePushBrake = false, VehiclePushAutoCal = false,
    VehicleTurnEnabled = false, VehicleTurnRate = 180, VehiclePushSmooth = 12,
    VehiclePushMobile = false, VehicleTurnMobile = false,
    VehicleHoverEnabled = false, VehicleHoverHeight = 8, VehicleHoverGain = 8,
    VehicleAmmo = false,
    VehicleTPCooldown = 3,
    VehicleTPBookmarks = {},
    UserList = {},
    AutoCheck = false, CheckInterval = 5, AutoExit = false, DisableOnAdmin = false,
    AutoResetChar = false,
    AdminPopup = false,
    WalkSpeedEnabled = false, WalkSpeedValue = 16,
    AntiIdle = false,
}

local Colors = {
    Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 255, 50),
    Color3.fromRGB(50, 255, 50), Color3.fromRGB(200, 50, 255),
    Color3.fromRGB(255, 255, 255)
}
local TEAMMATE_COLOR = Color3.fromRGB(80, 230, 120)

local ESPObjects = {}
local AutoCheckThread = nil

local AdminGuard = { done = {}, pending = false, lastAt = 0, emptyPasses = 0 }
local AmmoTables = {}
local AmmoBackup = {}
local CONFIG_FOLDER = "NARAMO_Configs"

local IsClosing = false
local Connections = {}
local Threads = {}
local UIControls = {}
local ClearAllESP
local ClearAllNPCESP
local GetVehicleBasePart
local GetPlayerTeamText
local GetPlayerTag
local MatchKeywords
local ESPFolder

local function Track(conn)
    table.insert(Connections, conn)
    return conn
end

local function TrackThread(co)
    table.insert(Threads, co)
    return co
end

NARAMO_GroupCheck = {
    groups = {
        anro = { id = 36000077,  label = "ANRO", color = Color3.fromRGB(250, 240, 60),  ranks = {}, queued = {} },
        nes  = { id = 170636091, label = "NES",  color = Color3.fromRGB(150, 255, 180), ranks = {}, queued = {} },
        smp  = { id = 784410940, label = "SMP",  color = Color3.fromRGB(25, 50, 135),  ranks = {}, queued = {} },
    },
    queue = {},
    checking = false,
    warned = false,
}

function NARAMO_GroupCheck.Get(key)
    return NARAMO_GroupCheck.groups[key]
end

function NARAMO_GroupCheck.IsMember(key, player)
    local g = NARAMO_GroupCheck.groups[key]
    local rank = g and player and g.ranks[player]
    return type(rank) == "number" and rank > 0
end

function NARAMO_GroupCheck.Enqueue(key, player)
    local A = NARAMO_GroupCheck
    local g = A.groups[key]
    if IsClosing or not g or not player then return end
    if g.ranks[player] ~= nil or g.queued[player] then return end
    g.queued[player] = true
    A.queue[#A.queue + 1] = { key = key, player = player }
    NARAMO_GroupCheck.Kick()
end

function NARAMO_GroupCheck.Kick()
    local A = NARAMO_GroupCheck
    if A.checking then return end
    A.checking = true
    task.spawn(function()
        while not IsClosing and #A.queue > 0 do
            local item = table.remove(A.queue, 1)
            local g = A.groups[item.key]
            local player = item.player
            if g then g.queued[player] = nil end
            if g and player and player.Parent == Players then
                local ok, rank = pcall(function() return player:GetRankInGroup(g.id) end)
                rank = ok and tonumber(rank) or nil
                if rank then
                    g.ranks[player] = rank
                    if rank > 0 then
                        print(string.format("[NARAMO] %s 成员: %s（群组等级 %d）", g.label, player.Name, rank))
                    end
                else
                    g.ranks[player] = 0
                    if not A.warned then
                        A.warned = true
                        print("[NARAMO] 群组查询失败（执行器可能拦了 GetRankInGroup），没法判断 ANRO / NES 成员")
                    end
                end
            end
            task.wait(0.25)
        end
        A.checking = false
    end)
end

function NARAMO_GroupCheck.RefreshAll(key)
    local A = NARAMO_GroupCheck
    local g = A.groups[key]
    if not g then return end
    g.ranks = {}
    g.queued = {}
    for _, player in ipairs(Players:GetPlayers()) do
        NARAMO_GroupCheck.Enqueue(key, player)
    end
end

Track(Players.PlayerAdded:Connect(function(player)
    if IsClosing then return end
    if State.HighlightANRO then NARAMO_GroupCheck.Enqueue("anro", player) end
    if State.HighlightNES then NARAMO_GroupCheck.Enqueue("nes", player) end
    if State.HighlightSMP then NARAMO_GroupCheck.Enqueue("smp", player) end
end))
Track(Players.PlayerRemoving:Connect(function(player)
    for _, g in pairs(NARAMO_GroupCheck.groups) do
        g.ranks[player] = nil
        g.queued[player] = nil
    end
end))

NARAMO_ANRO = {}
function NARAMO_ANRO.IsMember(player) return NARAMO_GroupCheck.IsMember("anro", player) end
function NARAMO_ANRO.RefreshAll() return NARAMO_GroupCheck.RefreshAll("anro") end
NARAMO_NES = {}
function NARAMO_NES.IsMember(player) return NARAMO_GroupCheck.IsMember("nes", player) end
function NARAMO_NES.RefreshAll() return NARAMO_GroupCheck.RefreshAll("nes") end
NARAMO_SMP = {}
function NARAMO_SMP.IsMember(player) return NARAMO_GroupCheck.IsMember("smp", player) end
function NARAMO_SMP.RefreshAll() return NARAMO_GroupCheck.RefreshAll("smp") end

local function SetControl(key, value)
    local setter = UIControls[key]
    if setter then
        local ok, err = pcall(setter, value)
        if not ok then warn("[NARAMO] 控件刷新失败: " .. tostring(key) .. " -> " .. tostring(err)) end
        return ok
    end
    State[key] = value
    return false
end

local function DeepCopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = DeepCopy(v) end
    return out
end

local DefaultState = DeepCopy(State)

local LightingBackup = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
}

local function RestoreLighting()
    pcall(function()
        Lighting.Brightness = LightingBackup.Brightness
        Lighting.ClockTime = LightingBackup.ClockTime
        Lighting.GlobalShadows = LightingBackup.GlobalShadows
        Lighting.FogStart = LightingBackup.FogStart
        Lighting.FogEnd = LightingBackup.FogEnd
        Lighting.Ambient = LightingBackup.Ambient
        Lighting.OutdoorAmbient = LightingBackup.OutdoorAmbient
    end)
end

local function ResetState()
    for k, v in pairs(DefaultState) do
        State[k] = DeepCopy(v)
    end
end

local ChatBackup = true
pcall(function() ChatBackup = game:GetService("TextChatService").ChatWindowConfiguration.Enabled end)

local HasDrawing = false
local FOVCircle = nil
local LockText = nil
pcall(function()
    local probe = Drawing.new("Square")
    probe.Visible = false
    probe:Remove()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1.5
    FOVCircle.NumSides = 64
    FOVCircle.Color = Color3.fromRGB(0, 255, 150)
    LockText = Drawing.new("Text")
    LockText.Size = 15
    LockText.Center = false
    LockText.Outline = true
    LockText.Color = Color3.fromRGB(255, 45, 45)
    LockText.Visible = false
    HasDrawing = true
end)
if not HasDrawing then
    print("[NARAMO] 当前执行器不支持 Drawing，绘制/ESP/FOV 圈已禁用，其余功能正常")
end

pcall(function()
    if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
end)

local AMMO_VALUE = 9999

local BASE_AMMO_FIELDS = { "MagCapacity", "ReservedAmmo", "currentclip", "clip" }
NARAMO_RESERVE_AMMO_WORDS = { "stored", "reserve", "spare", "stock", "backup" }
local function IsReserveAmmoField(name)
    if type(name) ~= "string" then return false end
    local lk = string.lower(name)
    for _, w in ipairs(NARAMO_RESERVE_AMMO_WORDS) do
        if string.find(lk, w, 1, true) then return true end
    end
    return false
end
local function AmmoMode()
    if State.InfiniteAmmo then return "full" end
    if State.InfiniteReserveAmmo then return "reserve" end
    return nil
end
local function IsReserveAmmoInstance(obj)
    local node = obj
    for _ = 1, 6 do
        if not node then return false end
        if IsReserveAmmoField(node.Name) then return true end
        node = node.Parent
    end
    return false
end
local AmmoKeyList = {}
local AmmoKeySet = {}
local AmmoLocks = {}
local AmmoLocked = {}
local AmmoNextScan = 0
local AmmoDeepScan = true
local AmmoInstances = {}
local VehicleAmmoInstances = {}
local AmmoInstanceScanAt = 0
local AmmoInstanceWriteAt = 0
local RefreshAmmoInstances
local IsConstrainedValue

local AMMO_PATTERNS = { "ammo", "clip", "bullet", "magazine", "reserve" }
local function IsAmmoName(name)
    if type(name) ~= "string" then return false end
    local lk = string.lower(name)
    for _, w in ipairs(AMMO_PATTERNS) do
        if string.find(lk, w, 1, true) then return true end
    end
    return false
end

local function RebuildAmmoKeys()
    for k in pairs(AmmoKeySet) do AmmoKeySet[k] = nil end
    local merged = {}
    for _, name in ipairs(BASE_AMMO_FIELDS) do
        if not AmmoKeySet[name] then AmmoKeySet[name] = true; table.insert(merged, name) end
    end
    local extra = State.AmmoFields
    if type(extra) == "string" and extra ~= "" then
        for name in string.gmatch(extra, "[^,%s]+") do
            if not AmmoKeySet[name] then
                AmmoKeySet[name] = true
                table.insert(merged, name)
            end
        end
    end
    for i = #AmmoKeyList, 1, -1 do AmmoKeyList[i] = nil end
    for _, name in ipairs(merged) do table.insert(AmmoKeyList, name) end
end
RebuildAmmoKeys()

local function HasAmmoField(tbl)
    for _, name in ipairs(AmmoKeyList) do
        if type(rawget(tbl, name)) == "number" then return true end
    end
    return false
end

local function BackupAmmoFields(tbl, mode)
    local backup, any = {}, false
    for _, name in ipairs(AmmoKeyList) do
        local v = rawget(tbl, name)
        if type(v) == "number" and (mode ~= "reserve" or IsReserveAmmoField(name)) then
            backup[name] = v
            any = true
        end
    end
    if not any then return nil end
    return backup
end

local function GetRawMetatableSafe(t)
    local ok, mt = pcall(getrawmetatable, t)
    if ok then return mt end
    return getmetatable(t)
end

local function UpdateAmmoTable(deep)
    if not (State.InfiniteAmmo or State.InfiniteReserveAmmo) then return end
    RebuildAmmoKeys()
    local mode = AmmoMode()
    local seen, list = {}, {}
    for _, tbl in ipairs(AmmoTables) do
        if AmmoLocked[tbl] and not seen[tbl] then
            seen[tbl] = true
            table.insert(list, tbl)
        end
    end
    local fixedFound = 0
    for _, obj in pairs(getgc(true)) do
        if type(obj) == "table" and not seen[obj] then
            if HasAmmoField(obj) then
                seen[obj] = true
                table.insert(list, obj)
                if not AmmoBackup[obj] then AmmoBackup[obj] = BackupAmmoFields(obj, mode) end
                fixedFound = fixedFound + 1
            end
        end
    end

    if deep and fixedFound == 0 then
        for _, obj in pairs(getgc(true)) do
            if type(obj) == "table" and not seen[obj] then
                local fields = nil
                for k, v in pairs(obj) do
                    if type(v) == "number" and IsAmmoName(k)
                        and (mode ~= "reserve" or IsReserveAmmoField(k)) then
                        fields = fields or {}
                        fields[k] = v
                    end
                end
                if fields then
                    seen[obj] = true
                    table.insert(list, obj)
                    AmmoBackup[obj] = fields
                    if #list >= 30 then break end
                end
            end
        end
    end

    AmmoTables = list
end

local function LockAmmoTable(tbl, mode)
    if State.AmmoPollOnly then return false end
    if AmmoLocked[tbl] then return true end
    local backup = AmmoBackup[tbl]
    if not backup then return false end
    local frozen = false
    pcall(function() frozen = table.isfrozen(tbl) end)
    if frozen then return false end

    local keys = {}
    for k in pairs(backup) do
        if mode ~= "reserve" or IsReserveAmmoField(k) then keys[k] = true end
    end
    if next(keys) == nil then return false end

    local prevMT = GetRawMetatableSafe(tbl)
    local prevIndex = prevMT and rawget(prevMT, "__index") or nil
    local prevNewIndex = prevMT and rawget(prevMT, "__newindex") or nil

    local newMT = {}
    if prevMT then
        pcall(function() for k, v in pairs(prevMT) do newMT[k] = v end end)
    end
    newMT.__index = function(t, k)
        if keys[k] and AmmoLocked[t] then return AMMO_VALUE end
        if type(prevIndex) == "function" then return prevIndex(t, k) end
        if type(prevIndex) == "table" then return prevIndex[k] end
        return nil
    end
    newMT.__newindex = function(t, k, v)
        if keys[k] and AmmoLocked[t] then return end
        if type(prevNewIndex) == "function" then prevNewIndex(t, k, v) else rawset(t, k, v) end
    end

    if not pcall(setmetatable, tbl, newMT) then return false end
    AmmoLocked[tbl] = true
    for k in pairs(keys) do
        if rawget(tbl, k) ~= nil then pcall(rawset, tbl, k, nil) end
    end
    AmmoLocks[tbl] = { mt = newMT, prevMT = prevMT }
    return true
end

local function UnlockAmmoTable(tbl)
    local lock = AmmoLocks[tbl]
    if not lock then return end
    AmmoLocked[tbl] = nil
    AmmoLocks[tbl] = nil
    pcall(setmetatable, tbl, lock.prevMT)
    local backup = AmmoBackup[tbl]
    if backup then
        for k, v in pairs(backup) do
            if v ~= nil then pcall(rawset, tbl, k, v) end
        end
    end
end

local function LockAllAmmo(mode)
    for _, tbl in ipairs(AmmoTables) do LockAmmoTable(tbl, mode) end
end

local function RestoreAmmoTable()
    local list = {}
    for tbl in pairs(AmmoBackup) do table.insert(list, tbl) end
    for _, tbl in ipairs(list) do
        if AmmoLocks[tbl] then
            UnlockAmmoTable(tbl)
        else
            local backup = AmmoBackup[tbl]
            if backup then
                for k, v in pairs(backup) do
                    if v ~= nil then pcall(rawset, tbl, k, v) end
                end
            end
        end
    end
    AmmoBackup = {}
    AmmoTables = {}
    AmmoLocks = {}
    AmmoLocked = {}
end

local function WriteAmmoInstanceValues(list, mode)
    for _, v in ipairs(list) do
        if v.Parent and (mode ~= "reserve" or IsReserveAmmoInstance(v)) then
            pcall(function()
                if v:IsA("DoubleConstrainedValue") or v:IsA("IntConstrainedValue") then
                    if v.MaxValue < AMMO_VALUE then
                        pcall(function() v.MaxValue = AMMO_VALUE end)
                    end
                end
                local cur = v.Value
                if type(cur) == "number" and cur < AMMO_VALUE then v.Value = AMMO_VALUE end
            end)
        end
    end
end

Track(RunService.Heartbeat:Connect(function()
    if IsClosing then return end
    local ammoMode = AmmoMode()
    local wantAmmo = ammoMode ~= nil
    local wantVehicle = State.VehicleAmmo
    if not (wantAmmo or wantVehicle) then return end

    local now = os.clock()
    if wantAmmo and now >= AmmoNextScan then
        AmmoNextScan = now + 10
        UpdateAmmoTable(AmmoDeepScan)
        AmmoDeepScan = false
        LockAllAmmo(ammoMode)
    end

    if now >= AmmoInstanceScanAt then
        AmmoInstanceScanAt = now + 2
        RefreshAmmoInstances()
    end
    if wantVehicle then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if seat and seat:IsA("VehicleSeat") then
            WriteAmmoInstanceValues(VehicleAmmoInstances)
            WriteAmmoInstanceValues(AmmoInstances)
        end
    end

    if now >= AmmoInstanceWriteAt then
        AmmoInstanceWriteAt = now + 0.1
        if wantAmmo then
            WriteAmmoInstanceValues(AmmoInstances, ammoMode)
        end
    end

    if wantAmmo then
        for _, tbl in ipairs(AmmoTables) do
            if AmmoLocked[tbl] then
                local lock = AmmoLocks[tbl]
                if lock and GetRawMetatableSafe(tbl) ~= lock.mt then
                    UnlockAmmoTable(tbl)
                    LockAmmoTable(tbl, ammoMode)
                end
            else
                local backup = AmmoBackup[tbl]
                if backup then
                    for k in pairs(backup) do
                        if (ammoMode ~= "reserve" or IsReserveAmmoField(k))
                            and type(rawget(tbl, k)) == "number" then
                            pcall(rawset, tbl, k, AMMO_VALUE)
                        end
                    end
                end
            end
        end
    end
end))

pcall(function()
    local function watchBackpack(bp)
        if not bp then return end
        Track(bp.ChildAdded:Connect(function() AmmoNextScan = 0; AmmoDeepScan = true end))
    end
    watchBackpack(LocalPlayer:FindFirstChildOfClass("Backpack"))
    Track(LocalPlayer.ChildAdded:Connect(function(child)
        if child:IsA("Backpack") then watchBackpack(child) end
    end))
end)

local function AmmoStatusText()
    local mode = AmmoMode()
    local locked, names = 0, {}
    for _ in pairs(AmmoLocked) do locked = locked + 1 end
    for _, backup in pairs(AmmoBackup) do
        for k in pairs(backup) do
            if mode ~= "reserve" or IsReserveAmmoField(k) then names[k] = true end
        end
    end
    local list = {}
    for k in pairs(names) do table.insert(list, k) end
    table.sort(list)
    return string.format("%s弹药表 %d 个，已锁定 %d 个，实际字段 [%s]，实例弹药 %d 个，车载弹药 %d 个",
        mode == "reserve" and "只写备弹，" or "", #AmmoTables, locked, table.concat(list, ","),
        #AmmoInstances, #VehicleAmmoInstances)
end

local function IsAmmoValueObject(obj)
    return obj:IsA("IntValue") or obj:IsA("NumberValue")
        or obj:IsA("DoubleConstrainedValue") or obj:IsA("IntConstrainedValue")
end

IsConstrainedValue = function(obj)
    return obj:IsA("DoubleConstrainedValue") or obj:IsA("IntConstrainedValue")
end

RefreshAmmoInstances = function()
    local list, seen = {}, {}

    local function InAmmoContainer(obj)
        local node = obj
        for _ = 1, 6 do
            node = node.Parent
            if not node then return false end
            if node:IsA("Tool") then return false end
            if string.find(string.lower(node.Name), "ammo", 1, true) then return true end
        end
        return false
    end

    local function addFrom(root)
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do
                if IsAmmoValueObject(obj) and not seen[obj] then
                    local name = string.lower(obj.Name)
                    if string.find(name, "ammo", 1, true) or IsReserveAmmoField(obj.Name)
                        or InAmmoContainer(obj) then
                        seen[obj] = true
                        table.insert(list, obj)
                    end
                end
            end
        end)
    end
    local char = LocalPlayer.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then addFrom(tool) end
        end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then addFrom(tool) end
        end
    end
    AmmoInstances = list

    local vehicleList, vehicleSeen = {}, {}
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local vehicle = nil
    if seat and seat:IsA("VehicleSeat") then
        vehicle = seat
        while vehicle.Parent and vehicle.Parent:IsA("Model") do
            vehicle = vehicle.Parent
        end
    end
    if vehicle then
        pcall(function()
            for _, obj in ipairs(vehicle:GetDescendants()) do
                if IsAmmoValueObject(obj) and not vehicleSeen[obj] then
                    local name = string.lower(obj.Name)
                    if string.find(name, "ammo", 1, true) or InAmmoContainer(obj) then
                        vehicleSeen[obj] = true
                        table.insert(vehicleList, obj)
                    end
                end
            end
        end)
    end
    VehicleAmmoInstances = vehicleList
end

local VehicleForward, ForwardWarned, ForwardCalib
do
local function GetCurrentVehicleSeat()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then return seat end
    return nil
end

GetVehicleBasePart = function(seat)
    local model = seat
    while model.Parent and model.Parent:IsA("Model") do model = model.Parent end
    local core = model:FindFirstChild("Core", true)
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
    return core, model
end

NARAMO_MobileVehicle = { forward = false, backward = false, left = false, right = false }

local function GetThrottleState(seat)
    local mf, mb = NARAMO_MobileVehicle.forward, NARAMO_MobileVehicle.backward
    if mf and not mb then return 1 end
    if mb and not mf then return -1 end
    if mf and mb then return 0 end
    local w = UserInputService:IsKeyDown(Enum.KeyCode.W)
    local s = UserInputService:IsKeyDown(Enum.KeyCode.S)
    if w and not s then return 1 end
    if s and not w then return -1 end
    if w and s then return 0 end
    local ok, th = pcall(function() return seat.Throttle end)
    if ok and type(th) == "number" then
        if th > 0.05 then return 1 end
        if th < -0.05 then return -1 end
    end
    return 0
end

VehicleForward = {}
ForwardCalib = { acc = nil, hits = 0, lastSpeed = 0 }
ForwardWarned = {}

pcall(function()
    if type(getgenv) == "function" then
        local g = getgenv()
        if type(g.NARAMO_VEHICLE_FORWARD) == "table" then
            VehicleForward = g.NARAMO_VEHICLE_FORWARD
        else
            g.NARAMO_VEHICLE_FORWARD = VehicleForward
        end
    end
end)

local function UpdateForwardCalibration(base, model, throttle, speed, horizontal)
    local name = (model and model.Name) or "?"
    if VehicleForward[name] then return false end
    if not State.VehiclePushAutoCal then return false end
    if State.VehicleHoverEnabled then return false end

    local sampling = (throttle == 1 and speed > 8 and speed > ForwardCalib.lastSpeed + 0.005)
    ForwardCalib.lastSpeed = speed

    if not sampling then
        ForwardCalib.acc, ForwardCalib.hits = nil, 0
        return false
    end

    local dir = horizontal.Unit
    if not ForwardCalib.acc or ForwardCalib.acc:Dot(dir) < 0.9 then
        ForwardCalib.acc, ForwardCalib.hits = dir, 1
    else
        ForwardCalib.acc = ForwardCalib.acc + dir
        ForwardCalib.hits = ForwardCalib.hits + 1
    end

    if ForwardCalib.hits >= 6 and ForwardCalib.acc.Magnitude > 0.1 then
        VehicleForward[name] = base.CFrame:VectorToObjectSpace(ForwardCalib.acc.Unit)
        ForwardCalib.acc, ForwardCalib.hits = nil, 0
        print("[NARAMO] 车头方向已校准: " .. name)
        return false
    end
    return true
end

local function GetVehicleForward(base, seat, model)
    local name = model and model.Name
    local dir = nil
    local localDir = name and VehicleForward[name]
    if localDir then
        dir = base.CFrame:VectorToWorldSpace(localDir)
    else
        dir = (seat or base).CFrame.LookVector
        if name and not ForwardWarned[name] then
            ForwardWarned[name] = true
            print("[NARAMO] " .. name .. " 还没校准车头方向，先用座位朝向兜底；在地上按住 W 开一下会自动校准")
        end
    end
    local flat = Vector3.new(dir.X, 0, dir.Z)
    if flat.Magnitude < 0.05 then
        local fb = base.CFrame.LookVector
        flat = Vector3.new(fb.X, 0, fb.Z)
        if flat.Magnitude < 0.05 then return nil end
    end
    flat = flat.Unit
    return flat
end

local function ApplyVehiclePush(dt)
    local seat = GetCurrentVehicleSeat()
    if not seat then return end
    local base, model = GetVehicleBasePart(seat)
    if not base or not base:IsA("BasePart") then return end

    local v = base.AssemblyLinearVelocity
    local horizontal = Vector3.new(v.X, 0, v.Z)
    local speed = horizontal.Magnitude
    local target = State.VehiclePushSpeed
    local throttle = GetThrottleState(seat)

    if UpdateForwardCalibration(base, model, throttle, speed, horizontal) then return end

    local forward = GetVehicleForward(base, seat, model)
    if not forward then return end

    if throttle <= 0 then
        if throttle == 0 and State.VehiclePushBrake then
            local airborne = (not State.VehicleHoverEnabled) and math.abs(v.Y) > 40
            if not airborne then
                pcall(function()
                    base.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                end)
            end
        end
        return
    end

    local calibrated = model and VehicleForward[model.Name] ~= nil
    if State.VehiclePushAutoCal and not calibrated and not State.VehicleHoverEnabled then
        return
    end

    local signed = horizontal:Dot(forward)

    if math.abs(signed) <= 3 then
        if State.VehicleHoverEnabled then
            local startSpeed = math.min(target, 40)
            pcall(function()
                base.AssemblyLinearVelocity = Vector3.new(forward.X * startSpeed, v.Y, forward.Z * startSpeed)
            end)
        end
        return
    end

    if signed >= target then return end

    local k = math.clamp((State.VehiclePushSmooth or 12) * dt, 0, 1)
    local newSpeed = signed + (target - signed) * k
    pcall(function()
        base.AssemblyLinearVelocity = Vector3.new(forward.X * newSpeed, v.Y, forward.Z * newSpeed)
    end)
end

local function ApplyVehicleTurn(dt)
    local seat = GetCurrentVehicleSeat()
    if not seat then return end
    local base = GetVehicleBasePart(seat)
    if not base or not base:IsA("BasePart") then return end

    local turn = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.A) or NARAMO_MobileVehicle.left then turn = turn + 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) or NARAMO_MobileVehicle.right then turn = turn - 1 end
    if turn == 0 then return end

    local delta = math.rad(State.VehicleTurnRate) * turn * math.clamp(dt or 0.016, 0.001, 0.05)
    pcall(function()
        local cf = base.CFrame
        base.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, delta, 0) * (cf - cf.Position)
    end)
end

local HOVER_MAX = 20
local HoverRayParams = RaycastParams.new()
pcall(function() HoverRayParams.FilterType = Enum.RaycastFilterType.Blacklist end)

local function ApplyVehicleHover(dt)
    local seat = GetCurrentVehicleSeat()
    if not seat then return end
    local base, model = GetVehicleBasePart(seat)
    if not base or not base:IsA("BasePart") then return end

    local ignore = { base }
    if model then table.insert(ignore, model) end
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    HoverRayParams.FilterDescendantsInstances = ignore

    local cf = base.CFrame
    local pos = cf.Position
    local look = cf.LookVector
    local yaw = math.atan2(-look.X, -look.Z)

    local forward = Vector3.new(look.X, 0, look.Z)
    if forward.Magnitude > 0.05 then forward = forward.Unit else forward = Vector3.zero end
    local groundY = nil
    for _, off in ipairs({ Vector3.zero, forward * 4, forward * -4 }) do
        local okRay, hit = pcall(function()
            return workspace:Raycast(pos + off, Vector3.new(0, -1500, 0), HoverRayParams)
        end)
        if okRay and hit and (not groundY or hit.Position.Y > groundY) then
            groundY = hit.Position.Y
        end
    end
    if not groundY then return end

    local height = math.clamp(State.VehicleHoverHeight or 8, 1, HOVER_MAX)
    local targetY = groundY + height

    local liftSpeed = 30 * (State.VehicleHoverGain or 8)
    local step = math.max(liftSpeed * math.clamp(dt or 0.016, 0.001, 0.05), 0.5)
    local newY = pos.Y + math.clamp(targetY - pos.Y, -step, step)

    local v = base.AssemblyLinearVelocity
    pcall(function()
        base.CFrame = CFrame.new(pos.X, newY, pos.Z) * CFrame.Angles(0, yaw, 0)
        base.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
        base.AssemblyAngularVelocity = Vector3.zero
    end)
end

local TPLastAt = 0
local TPRay = RaycastParams.new()
pcall(function() TPRay.FilterType = Enum.RaycastFilterType.Blacklist end)

local function TPFilter(base, model)
    local ignore = { base }
    if model then table.insert(ignore, model) end
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    TPRay.FilterDescendantsInstances = ignore
end

local function TPAnchor(seat)
    local ok, pos = pcall(function() return seat.CFrame.Position end)
    if ok and pos then return pos end
    return nil
end

NARAMO_VehicleAnchor = function()
    local seat = GetCurrentVehicleSeat()
    if not seat then return nil end
    return TPAnchor(seat)
end

NARAMO_PlayerFeetPosition = function()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not (hrp and hrp:IsA("BasePart")) then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local params = RaycastParams.new()
    pcall(function() params.FilterType = Enum.RaycastFilterType.Blacklist end)
    params.FilterDescendantsInstances = { char }
    local ok, hit = pcall(function()
        return workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, -500, 0), params)
    end)
    if ok and hit then return hit.Position end
    local hip = (hum and tonumber(hum.HipHeight)) or 0
    return Vector3.new(hrp.Position.X, hrp.Position.Y - hip - hrp.Size.Y * 0.5, hrp.Position.Z)
end

local function TPGroundY(pos, base, model)
    TPFilter(base, model)
    local ok, hit = pcall(function()
        return workspace:Raycast(pos + Vector3.new(0, 300, 0), Vector3.new(0, -3000, 0), TPRay)
    end)
    if ok and hit and hit.Position.Y <= pos.Y + 1 then return hit.Position.Y end
    local ok2, hit2 = pcall(function()
        return workspace:Raycast(pos + Vector3.new(0, 0.5, 0), Vector3.new(0, -3000, 0), TPRay)
    end)
    if ok2 and hit2 then return hit2.Position.Y end
    return nil
end

local function TPCarModel(model, seat)
    if not model or model == seat then return nil end
    local ok, _, size = pcall(function() return model:GetBoundingBox() end)
    if not ok or not size then return nil end
    if math.max(size.X, size.Y, size.Z) > 200 then return nil end
    return model
end

local function TPShift(base, model, delta, seat)
    if model then
        local pv = model:GetPivot()
        model:PivotTo(CFrame.new(pv.Position + delta) * (pv - pv.Position))
    else
        local root = nil
        if seat then
            local ok, r = pcall(function() return seat.AssemblyRootPart end)
            if ok then root = r end
        end
        root = root or base
        local cf = root.CFrame
        root.CFrame = CFrame.new(cf.Position + delta) * (cf - cf.Position)
    end
end

NARAMO_VehicleTeleport = function(target, opts)
    opts = opts or {}
    if IsClosing then return false, "脚本已关闭" end
    local seat = GetCurrentVehicleSeat()
    if not seat then return false, "没在车上（坐进 VehicleSeat 再传）" end
    local base, model = GetVehicleBasePart(seat)
    if not base or not base:IsA("BasePart") then return false, "找不到车体主部件" end
    local carModel = TPCarModel(model, seat)

    local now = os.clock()
    local cd = tonumber(State.VehicleTPCooldown) or 3
    if TPLastAt > 0 and (now - TPLastAt) < cd then
        return false, string.format("冷却中，还要 %.1f 秒", cd - (now - TPLastAt))
    end

    if not target then return false, "没有目标坐标" end

    local from = TPAnchor(seat)
    if not from then return false, "读不到车座位置（车可能刚被拆）" end
    local gHere = TPGroundY(from, base, carModel)
    local rise = 4
    if gHere then rise = math.clamp(from.Y - gHere, 1, 20) end
    local gThere = TPGroundY(target, base, carModel)

    local goalY
    if opts.exactY then
        goalY = target.Y
        if gThere and goalY < gThere + 1 then goalY = gThere + rise end
    else
        goalY = (gThere or target.Y) + rise
    end
    local goal = Vector3.new(target.X, goalY, target.Z)

    local delta = goal - from
    local dist = delta.Magnitude
    print(string.format(
        "[NARAMO] 车辆传送: 起点 (%.0f, %.0f, %.0f) → 目标 (%.0f, %.0f, %.0f)，距离 %.0f，车型 %s",
        from.X, from.Y, from.Z, goal.X, goal.Y, goal.Z, dist, tostring(carModel and carModel.Name or "?")))

    if dist > 6000 then
        return false, string.format("目标太远 %.0f studs，已拒绝", dist)
    end
    if dist < 0.5 then
        return false, string.format("已经在这个位置了（车在 %.0f, %.0f, %.0f）", from.X, from.Y, from.Z)
    end

    TPLastAt = now
    local ok, err = pcall(function()
        TPShift(base, carModel, delta, seat)
    end)

    pcall(function()
        base.AssemblyLinearVelocity = Vector3.zero
        base.AssemblyAngularVelocity = Vector3.zero
    end)

    if not ok then return false, "移动失败: " .. tostring(err) end
    return true, string.format("车辆已传送 %.0f studs（→ %.0f, %.0f, %.0f）", dist, goal.X, goal.Y, goal.Z)
end

Track(RunService.Heartbeat:Connect(function(dt)
    if IsClosing then return end
    if State.VehicleHoverEnabled then ApplyVehicleHover(dt) end
    if State.VehiclePushEnabled then ApplyVehiclePush(dt) end
    if State.VehicleTurnEnabled then ApplyVehicleTurn(dt) end
end))

Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    if IsClosing then return end
    local ammoMode = AmmoMode()
    if ammoMode then
        AmmoNextScan = os.clock() + 10
        UpdateAmmoTable(true)
        LockAllAmmo(ammoMode)
        print("[NARAMO] 重生后重扫: " .. AmmoStatusText())
    end
    if State.WalkSpeedEnabled and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = State.WalkSpeedValue end
    end
end))
end

local GunSpeed
do
GunSpeed = {
    cache = {},
    current = nil,
    folder = nil,
}

GunSpeed.DB = {
    ["AB9"] = {4000, 196.2, 1000},
    ["B63 LMG"] = {4000, 196.2, 5000},
    ["B9"] = {4000, 196.2, 1000},
    ["BR-10"] = {4000, 196.2, 5000},
    ["BR-10 Suppressed"] = {4000, 196.2, 5000},
    ["BR-10A1"] = {4000, 196.2, 5000},
    ["BR-177S"] = {4000, 196.2, 1500},
    ["BR-18"] = {4000, 196.2, 2500},
    ["BR-18A2"] = {4000, 196.2, 2500},
    ["BR-18C"] = {4000, 196.2, 1500},
    ["BR-7"] = {4000, 196.2, 5000},
    ["BR-PDW"] = {4000, 196.2, 1500},
    ["Bolterer Fist"] = {3750, 196.2, 2500},
    ["Bolterer Gun"] = {4000, 196.2, 2500},
    ["C-11 LMG"] = {4000, 196.2, 5000},
    ["C-16 GPMG"] = {4000, 196.2, 5000},
    ["CMP-44"] = {4000, 196.2, 1500},
    ["CMP-44E1"] = {4000, 196.2, 1500},
    ["China Lake 40mm"] = {500, 196.2, 300},
    ["D-19 STAR"] = {4000, 196.2, 5000},
    ["D-19A1 STAR"] = {4000, 196.2, 5000},
    ["D-22 STAR"] = {4000, 196.2, 5000},
    ["D-23 STAR"] = {4000, 196.2, 2500},
    ["D-23 Spectre"] = {4000, 196.2, 2500},
    ["D-23FM"] = {4000, 196.2, 2500},
    ["D-23SD"] = {4000, 196.2, 2500},
    ["DA-21"] = {4000, 196.2, 1000},
    ["DA-21 Suppressed"] = {4000, 196.2, 1000},
    ["DX-21"] = {4000, 196.2, 1000},
    ["DX-9000"] = {4000, 196.2, 1000},
    ["ED-23"] = {4000, 196.2, 6000},
    ["ED-23H"] = {4000, 196.2, 2500},
    ["Ellan L1"] = {750, 20, 5000},
    ["Falkenkreuz"] = {500, 196.2, 1000},
    ["HEAVY BOLTER"] = {4000, 196.2, 2500},
    ["HEAVY LASGUN"] = {4000, 196.2, 2500},
    ["Jerico SMG"] = {4000, 196.2, 1500},
    ["Jerico SMG-S"] = {4000, 196.2, 1500},
    ["Lasgun"] = {4500, 196.2, 2500},
    ["Lewis Gun"] = {4000, 196.2, 3000},
    ["M-16"] = {600, 196.2, 1000},
    ["M-23"] = {500, 196.2, 1000},
    ["M-24"] = {500, 196.2, 1000},
    ["M16A1"] = {4000, 196.2, 2500},
    ["M19"] = {4000, 196.2, 1000},
    ["M19 Suppressed"] = {4000, 196.2, 1000},
    ["M80 AMR"] = {3500, 0, 5000},
    ["Model 117"] = {4000, 196.2, 1000},
    ["Model 17"] = {4000, 196.2, 1000},
    ["Münzwurf"] = {500, 196.2, 1000},
    ["PAT-1"] = {500, 20, 5000},
    ["PAT-1 Test"] = {500, 20, 5000},
    ["PDW-18"] = {4000, 196.2, 1500},
    ["PSAT"] = {750, 20, 5000},
    ["Plasma Pistol"] = {4000, 196.2, 2500},
    ["Projectile Tester"] = {4000, 196.2, 1000},
    ["R72"] = {500, 20, 5000},
    ["Springton Pattern Lasgun"] = {4500, 196.2, 2500},
    ["Super Bazooka"] = {600, 10, 5000},
    ["T-29 Springbolt"] = {5000, 196.2, 4000},
    ["T-3"] = {500, 196.2, 1000},
    ["T-3 Suppressed"] = {500, 196.2, 1000},
    ["T-42 Matchbox"] = {4000, 196.2, 5000},
    ["The Sleeper Agent"] = {100, 1.96, 1000},
    ["Weston Ranger"] = {4000, 196.2, 1500},
    ["Weston SMG"] = {4000, 196.2, 1500},
    ["Weston SMG-S"] = {4000, 196.2, 1500},
    ["XD-23H"] = {4000, 196.2, 1500},
    ["XD-23M"] = {4000, 196.2, 2500},
}

function GunSpeed.Folder()
    if GunSpeed.folder and GunSpeed.folder.Parent then return GunSpeed.folder end
    local rs = game:GetService("ReplicatedStorage")
    local ts = rs:FindFirstChild("TREK_SERVICES")
    local gc = ts and ts:FindFirstChild("GunConfigs")
    GunSpeed.folder = gc and gc:FindFirstChild("Guns")
    return GunSpeed.folder
end

function GunSpeed.ResolveAlias(mod, depth)
    depth = depth or 0
    if depth > 3 or not mod then return mod end
    if type(decompile) ~= "function" then return mod end
    local ok, src = pcall(decompile, mod)
    if not ok or type(src) ~= "string" or #src > 4000 then return mod end

    local target = nil
    for name in string.gmatch(src, "FindFirstChild%(%s*[\"']([^\"']+)[\"']%s*,[%s]*true%s*%)") do
        target = name
    end
    if not target then return mod end

    local guns = GunSpeed.Folder()
    local nextMod = guns and guns:FindFirstChild(target)
    if not nextMod then
        local okd, desc = pcall(function() return guns and guns:GetDescendants() or {} end)
        if okd then
            for _, d in ipairs(desc) do
                if d:IsA("ModuleScript") and string.lower(d.Name) == string.lower(target) then
                    nextMod = d
                    break
                end
            end
        end
    end
    if nextMod and nextMod:IsA("ModuleScript") and nextMod ~= mod then
        return GunSpeed.ResolveAlias(nextMod, depth + 1)
    end
    return mod
end

function GunSpeed.ReadLive(toolName)
    local guns = GunSpeed.Folder()
    if not guns or not toolName then return nil end

    local mod = guns:FindFirstChild(toolName)
    if not mod then
        local okd, desc = pcall(function() return guns:GetDescendants() end)
        if okd then
            for _, d in ipairs(desc) do
                if d:IsA("ModuleScript") and string.lower(d.Name) == string.lower(toolName) then
                    mod = d
                    break
                end
            end
        end
    end
    if not mod or not mod:IsA("ModuleScript") then return nil end

    local real = GunSpeed.ResolveAlias(mod, 0)
    local ok, cfg = pcall(require, real)
    if not ok or type(cfg) ~= "table" then return nil end

    local m1 = cfg[1]
    if type(m1) ~= "table" then
        if type(cfg.ProjectileVelocity) ~= "number" then return nil end
        m1 = cfg
    end
    if type(m1.ProjectileVelocity) ~= "number" then return nil end

    local info = {
        speed = m1.ProjectileVelocity,
        distance = m1.Distance,
        mode = "1",
        module = real:GetFullName(),
        alias = (real ~= mod) and real.Name or nil,
    }
    local accel = m1.ProjectileAcceleration
    if typeof(accel) == "Vector3" then info.accel = accel.Magnitude end

    GunSpeed.cache[toolName] = info
    return info
end

function GunSpeed.LookupDB(toolName)
    if not toolName then return nil end
    local v = GunSpeed.DB[toolName]
    if not v then
        local want = string.lower(toolName)
        for name, val in pairs(GunSpeed.DB) do
            if string.lower(name) == want then v = val; break end
        end
    end
    return v
end

function GunSpeed.Read(toolName)
    local db = GunSpeed.LookupDB(toolName)
    if db then
        local info = {
            speed = db[1],
            accel = db[2],
            distance = db[3],
            mode = "1",
            source = "db",
        }
        GunSpeed.cache[toolName] = info
        return info
    end

    if State.AimSpeedLiveRead then
        local live = GunSpeed.ReadLive(toolName)
        if live then return live end
    end

    return nil
end

function GunSpeed.Refresh(toolName)
    if not toolName then
        GunSpeed.current = nil
        return
    end
    local info = GunSpeed.cache[toolName] or GunSpeed.Read(toolName)
    GunSpeed.current = info

    if info and info.speed then
        local from = (info.source == "db") and "，内置表"
            or (info.alias and ("，别名→" .. info.alias) or "")
        print(string.format("[NARAMO] 弹速自动读取: %s = %d studs/s（重力 %.1f，射程 %s）%s",
            tostring(toolName), math.floor(info.speed + 0.5), info.accel or 0,
            tostring(info.distance or "?"), from))
        if State.AimSpeedAuto then
            pcall(SetControl, "AimbotSpeed", math.floor(info.speed + 0.5))
        end
    elseif State.AimSpeedAuto then
        print("[NARAMO] 弹速自动读取: " .. tostring(toolName)
            .. " 没读到配置，退回手填 " .. tostring(State.AimbotSpeed))
    end
end

function GunSpeed.Muzzle()
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then
        local barrel = tool:FindFirstChild("Barrel") or tool:FindFirstChild("Main")
        if barrel and barrel:IsA("BasePart") then return barrel.Position end
        local handle = tool:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then return handle.Position end
    end
    return workspace.CurrentCamera.CFrame.Position
end

do
    local params = RaycastParams.new()
    pcall(function() params.FilterType = Enum.RaycastFilterType.Exclude end)
    pcall(function() params.IgnoreWater = true end)
    local checks, blocked = 0, 0

    local function IsSolid(part)
        if not part or not part:IsA("BasePart") then return false end
        if not part.CanCollide then return false end
        local ok, t = pcall(function() return part.Transparency end)
        if ok and type(t) == "number" and t >= 0.9 then return false end
        return true
    end

    function NARAMO_WallBlocked(part)
        if not State.WallCheck then return false end
        if not part or not part.Parent then return false end

        local origin = nil
        local okm, muzzle = pcall(GunSpeed.Muzzle)
        if okm and typeof(muzzle) == "Vector3" then origin = muzzle end
        if not origin then
            local cam = workspace.CurrentCamera
            origin = cam and cam.CFrame.Position or nil
        end
        if not origin then return false end

        local filter = {}
        local char = LocalPlayer.Character
        if char then table.insert(filter, char) end
        local model = part
        while model and not model:IsA("Model") do model = model.Parent end
        if model then table.insert(filter, model) end
        params.FilterDescendantsInstances = filter

        checks = checks + 1
        local ok, hit = pcall(function()
            return workspace:Raycast(origin, part.Position - origin, params)
        end)
        if not ok or not hit or not hit.Instance then return false end
        if not IsSolid(hit.Instance) then return false end
        blocked = blocked + 1
        return true
    end

    function NARAMO_WallStats()
        return checks, blocked
    end
end

GunSpeed.GUN_WORDS = { "gun", "rifle", "smg", "lmg", "pistol", "revolver", "carbine",
    "sniper", "shotgun", "launcher", "bazooka", "lasgun", "bolter", "firearm", "cannon" }
GunSpeed.verdict = setmetatable({}, { __mode = "k" })

function GunSpeed.IsGunName(name)
    if type(name) ~= "string" or name == "" then return false end
    if GunSpeed.LookupDB(name) then return true end
    local lk = string.lower(name)
    for _, w in ipairs(GunSpeed.GUN_WORDS) do
        if string.find(lk, w, 1, true) then return true end
    end
    return false
end

function GunSpeed.CurrentTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and tool:IsA("Tool") then return tool end
    return nil
end

function GunSpeed.HasAmmoEvidence(tool)
    local found = false
    pcall(function()
        for _, d in ipairs(tool:GetDescendants()) do
            local ln = string.lower(tostring(d.Name))
            if string.find(ln, "ammo", 1, true)
                and (d:IsA("Folder") or d:IsA("ValueBase") or d:IsA("Configuration")) then
                found = true
                return
            end
        end
    end)
    return found
end

function GunSpeed.IsGunTool(tool)
    if not tool or not tool:IsA("Tool") then return false, "空手", nil end
    local name = tostring(tool.Name)
    local c = GunSpeed.verdict[tool]
    if c and (c.gun or (os.clock() - c.at) < 1) then return c.gun, c.why, name end

    local why = nil
    local note = nil
    if GunSpeed.IsGunName(name) then
        why = "名字命中内置枪表 / 带枪械词"
    else
        local attr = nil
        pcall(function() attr = tool:GetAttribute("TConfigToUse") end)
        if type(attr) == "string" and attr ~= "" then
            local guns = GunSpeed.Folder()
            local hit = nil
            if guns then
                local ok, child = pcall(function() return guns:FindFirstChild(attr) end)
                if ok then hit = child end
            end
            if hit then
                why = "TConfigToUse=" .. attr .. "（GunConfigs.Guns 里有同名模块）"
            elseif GunSpeed.HasAmmoEvidence(tool) then
                why = "TConfigToUse=" .. attr .. " + 工具里带弹药"
            else
                note = "（TConfigToUse=" .. attr .. "，但 Guns 里没这个模块、工具里也没弹药）"
            end
        elseif GunSpeed.HasAmmoEvidence(tool) then
            why = "工具里带弹药"
        end
    end

    local isGun = why ~= nil
    local reason = why or ("名字不认识、也没有枪械特征" .. (note or ""))
    GunSpeed.verdict[tool] = {
        gun = isGun,
        why = reason,
        at = os.clock(),
    }
    return isGun, reason, name
end

function GunSpeed.AimAllowed()
    if not State.OnlyGunAim then return true, nil, nil end
    return GunSpeed.IsGunTool(GunSpeed.CurrentTool())
end

local function watchTool(container)
    if not container then return end
    Track(container.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.delay(0.35, function()
                GunSpeed.Refresh(child.Name)
                if State.OnlyGunAim and not IsClosing then
                    local isGun, why, name = GunSpeed.IsGunTool(child)
                    print(string.format("[NARAMO] 仅持枪时自瞄: 换上 %s → %s（%s）",
                        tostring(name or child.Name),
                        isGun and "是枪，自瞄可用" or "不是枪，自瞄暂停",
                        tostring(why)))
                end
            end)
        end
    end))
end

watchTool(LocalPlayer.Character)
pcall(function()
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if tool then GunSpeed.Refresh(tool.Name) end
end)
Track(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if IsClosing or not char then return end
    watchTool(char)
    local tool = char:FindFirstChildOfClass("Tool")
    GunSpeed.Refresh(tool and tool.Name)
end))

pcall(function() getgenv().NARAMO_GUNSPEED = GunSpeed end)
end

local Silent = {
    installed = false, hooked = false, hookOrig = nil, proj = nil, orig = nil, wrap = nil,
    shots = 0, rewrites = 0, would = 0, skipped = 0, failed = 0,
    logged = 0, tries = 0, targetName = nil, targetDist = nil, watchThread = nil,
    predict = nil,
}

do
local Unpack = table.unpack or unpack

local function SilentMyPos()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then return root.Position end
    local cam = workspace.CurrentCamera
    if cam then return cam.CFrame.Position end
    return Vector3.new(0, 0, 0)
end

local function SilentGunCacheReady()
    local sh = shared
    return type(sh) == "table" and type(sh.TrekProjectileFunctionCache) == "table"
end

local function SilentPickTarget()
    local myPos = SilentMyPos()
    local range = tonumber(State.SilentRange) or 300
    local best, bestPart, bestDist = nil, nil, range
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and not NARAMO_IsHiddenName(p.Name) then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local part = p.Character:FindFirstChild(State.TargetPart)
                or p.Character:FindFirstChild("HumanoidRootPart")
            if part and hum and hum.Health > 0 then
                local sameTeam = State.SilentTeamCheck
                    and LocalPlayer.Team ~= nil and p.Team ~= nil
                    and LocalPlayer.Team == p.Team
                if not sameTeam then
                    local d = (part.Position - myPos).Magnitude
                    if d < bestDist and not NARAMO_WallBlocked(part) then
                        best, bestPart, bestDist = p, part, d
                    end
                end
            end
        end
    end
    return bestPart, bestDist, (best and best.Name) or nil
end

local function SilentDescribeArgs(args, n)
    local out = {}
    for i = 1, math.min(n, 8) do
        local v = args[i]
        local tv = typeof(v)
        if tv == "Vector3" then
            out[i] = string.format("V3(%.1f,%.1f,%.1f)|%.2f", v.X, v.Y, v.Z, v.Magnitude)
        elseif tv == "CFrame" then
            out[i] = "CFrame"
        elseif tv == "Instance" then
            out[i] = "Inst(" .. tostring(v.Name) .. ")"
        elseif tv == "table" then
            out[i] = "table"
        else
            out[i] = tostring(v)
        end
    end
    return table.concat(out, ", ")
end

local function SilentRewrite(args, n, aimPos)
    local origin, dirIndex = nil, nil
    if n >= 3 and typeof(args[2]) == "Vector3" and typeof(args[3]) == "Vector3" then
        origin, dirIndex = args[2], 3
    elseif n >= 2 and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
        origin, dirIndex = args[1], 2
    end
    if not origin or not dirIndex then return 0 end

    local dir = args[dirIndex]
    local aim = aimPos
    if dir.Magnitude <= 4 then
        local delta = aimPos - origin
        if delta.Magnitude < 0.05 then return 0 end
        aim = delta.Unit
    end
    if (aim - dir).Magnitude < 0.001 then return 0 end
    args[dirIndex] = aim
    return 1
end

local function SilentMakeWrapper(orig)
    return function(...)
        if IsClosing or not State.SilentAim then return orig(...) end

        Silent.shots = Silent.shots + 1
        local n = select("#", ...)
        local args = { ... }

        local part, dist, tname = SilentPickTarget()
        local would, changed = 0, 0
        if part then
            local aim = part.Position
            local pred = Silent.predict
            if pred then
                local okp, pos = pcall(pred, part)
                if okp and typeof(pos) == "Vector3" then aim = pos end
            end
            local okr, c = pcall(SilentRewrite, args, n, aim)
            if okr then would = tonumber(c) or 0 end
            changed = would
            Silent.targetName, Silent.targetDist = tname, dist
        else
            Silent.targetName, Silent.targetDist = nil, nil
        end

        if would > 0 then Silent.would = Silent.would + 1 end
        if Silent.logged < 3 then
            Silent.logged = Silent.logged + 1
            print(string.format("[NARAMO][静默] 开火参数 #%d: %s | 目标: %s | 改写: %d",
                Silent.logged, SilentDescribeArgs(args, n), tostring(tname or "无"), would))
        end

        if changed <= 0 or State.SilentDryRun then
            Silent.skipped = Silent.skipped + 1
            return orig(...)
        end

        local okCall, r1, r2 = pcall(orig, Unpack(args, 1, n))
        if not okCall then
            Silent.failed = Silent.failed + 1
            return orig(...)
        end
        Silent.rewrites = Silent.rewrites + 1
        return r1, r2
    end
end

function Silent.Install(force)
    if Silent.installed and Silent.proj then return true, "已安装" end
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool or not tool:FindFirstChild("Gun") then
        return false, "还没拿枪（等枪的 Gun 脚本加载后再安装）"
    end
    if not force and not SilentGunCacheReady() then
        return false, "枪脚本还没初始化（等 TrekProjectileFunctionCache）"
    end

    local rs = game:GetService("ReplicatedStorage")
    local gr = rs:FindFirstChild("GunRemotes")
    if not gr then return false, "ReplicatedStorage 里没有 GunRemotes（还没进对局？）" end
    local ok, gm = pcall(require, gr)
    if not ok or type(gm) ~= "table" then return false, "require GunRemotes 失败: " .. tostring(gm) end
    local proj = gm.Projectile
    if type(proj) ~= "table" then return false, "GunRemotes.Projectile 不存在或不是表" end
    local fn = proj.FireServerNew
    if type(fn) ~= "function" then return false, "Projectile.FireServerNew 不存在（开火路径可能改了）" end

    local wrap = nil
    local original = fn
    local mode = nil

    if not State.SilentForceHook then
        wrap = SilentMakeWrapper(fn)
        pcall(function() proj.FireServerNew = wrap end)
        local now = nil
        pcall(function() now = proj.FireServerNew end)
        if now ~= wrap then
            pcall(rawset, proj, "FireServerNew", wrap)
            pcall(function() now = proj.FireServerNew end)
        end
        if now == wrap then
            Silent.hooked = false
            Silent.hookOrig = nil
            mode = "表字段替换"
        else
            wrap = nil
        end
    end

    if not wrap and State.SilentForceHook and type(hookfunction) == "function" then
        local holder
        local hookFn = function(...)
            if holder then return holder(...) end
            return fn(...)
        end
        local hookReplacement = hookFn
        if type(newcclosure) == "function" then
            local oknc, nc = pcall(newcclosure, hookFn)
            if oknc and type(nc) == "function" then hookReplacement = nc end
        end
        local okh, hookedOrig = pcall(hookfunction, fn, hookReplacement)
        if okh and type(hookedOrig) == "function" and hookedOrig ~= hookReplacement then
            original = hookedOrig
            wrap = SilentMakeWrapper(original)
            holder = wrap
            Silent.hooked = true
            Silent.hookOrig = original
            mode = "hookfunction"
        end
    end

    if not wrap then
        if not State.SilentForceHook then
            return false, "FireServerNew 表字段写不进去；要 hook 请打开「静默自瞄·强制 hookfunction」"
        end
        return false, "FireServerNew 表字段和 hookfunction 都失败"
    end

    Silent.installed, Silent.proj, Silent.orig, Silent.wrap = true, proj, fn, wrap
    Silent.tries = 0
    return true, "已安装（" .. tostring(mode) .. "）"
end

function Silent.Uninstall()
    if not Silent.installed then return true, "未安装" end

    if Silent.hooked then
        if type(restorefunction) == "function" and Silent.hookOrig then
            local ok = pcall(restorefunction, Silent.hookOrig)
            if ok then
                Silent.installed, Silent.hooked, Silent.hookOrig = false, false, nil
                Silent.proj, Silent.orig, Silent.wrap = nil, nil, nil
                return true, "已还原（restorefunction）"
            end
        end
        return true, "钩子保留但已停用（执行器没有 restorefunction）"
    end

    pcall(function()
        if Silent.proj and Silent.proj.FireServerNew == Silent.wrap then
            Silent.proj.FireServerNew = Silent.orig
        end
    end)
    Silent.installed, Silent.hooked, Silent.hookOrig = false, false, nil
    Silent.proj, Silent.orig, Silent.wrap = nil, nil, nil
    return true, "已还原（表字段）"
end

function Silent.StartWatch()
    if Silent.watchThread then return end
    local co = task.spawn(function()
        local lastMsg = nil
        local held = 0
        while not IsClosing and State.SilentAim and not Silent.installed do
            task.wait(1)
            if IsClosing or not State.SilentAim or Silent.installed then break end
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Gun") then
                held = held + 1
                if SilentGunCacheReady() or held >= 4 then
                    task.wait(0.6)
                    if IsClosing or not State.SilentAim or Silent.installed then break end
                    local ok, msg = Silent.Install(held >= 4)
                    if ok then
                        print("[NARAMO][静默] 拿枪后安装成功: " .. tostring(msg))
                        break
                    elseif msg ~= lastMsg then
                        lastMsg = msg
                        print("[NARAMO][静默] 等待安装: " .. tostring(msg))
                    end
                end
            else
                held = 0
            end
        end
        Silent.watchThread = nil
    end)
    Silent.watchThread = co
    TrackThread(co)
end

function Silent.Retry()
    Silent.StartWatch()
end

function Silent.SetEnabled(on)
    State.SilentAim = false
    if on then print("[NARAMO] 静默自瞄已封存，暂不启用") end
    return false
end

function Silent.SelfCheck()
    local lines = {}
    local function Add(s) lines[#lines + 1] = s end
    local installState = "未安装"
    if Silent.installed then
        installState = Silent.hooked and "hookfunction" or "表字段替换"
    elseif State.SilentAim and Silent.watchThread then
        installState = "等待拿枪"
    end
    Add("静默自瞄: " .. (State.SilentAim and "开" or "关")
        .. " | 干跑: " .. (State.SilentDryRun and "开" or "关")
        .. " | 安装: " .. installState
        .. " | 模式: " .. (State.SilentForceHook and "强制hook" or "自动"))
    Add(string.format("执行器: hookfunction=%s getrawmetatable=%s newcclosure=%s getnamecallmethod=%s",
        type(hookfunction), type(getrawmetatable), type(newcclosure), type(getnamecallmethod)))

    local rs = game:GetService("ReplicatedStorage")
    local gr = rs:FindFirstChild("GunRemotes")
    Add("GunRemotes: " .. (gr and gr:GetFullName() or "没找到"))
    local charNow = LocalPlayer.Character
    local toolNow = charNow and charNow:FindFirstChildOfClass("Tool")
    if gr and toolNow and toolNow:FindFirstChild("Gun") then
        if not SilentGunCacheReady() then
            Add("GunRemotes: 枪脚本还没初始化（先不 require，避免抢在枪脚本前加载）")
        else
            local ok, gm = pcall(require, gr)
            if ok and type(gm) == "table" then
                local proj = gm.Projectile
                if type(proj) == "table" then
                    local names = {}
                    for k, v in pairs(proj) do
                        if type(k) == "string" and type(v) == "function" then
                            table.insert(names, k)
                            if #names >= 24 then break end
                        end
                    end
                    table.sort(names)
                    Add("Projectile 函数: " .. (#names > 0 and table.concat(names, ", ") or "（无）"))
                else
                    Add("GunRemotes.Projectile 不是表")
                end
            else
                Add("require GunRemotes 失败: " .. tostring(gm))
            end
        end
    elseif gr then
        Add("GunRemotes: 已有，但还没拿枪；先不 require，避免抢在枪脚本前初始化")
    end

    local packetMod = nil
    pcall(function()
        for _, d in ipairs(rs:GetDescendants()) do
            if d:IsA("ModuleScript") and string.find(string.lower(d.Name), "gunpacket", 1, true) then
                packetMod = d
                break
            end
        end
    end)
    Add("GunPackets 模块: " .. (packetMod and packetMod:GetFullName() or "没找到"))

    Add(string.format("统计: 拦截 %d / 改写 %d / 本来会改写 %d / 未改写 %d / 改写失败退回 %d",
        Silent.shots, Silent.rewrites, Silent.would, Silent.skipped, Silent.failed))
    Add("最近目标: " .. tostring(Silent.targetName or "无")
        .. (Silent.targetDist and string.format("（%.0f studs）", Silent.targetDist) or ""))
    if State.SilentAim and Silent.installed and Silent.shots == 0 then
        Add("提示: 已挂上但还没拦截到开火 —— 开一枪再看；开过枪还是 0，说明枪脚本把函数缓存了")
    end
    return table.concat(lines, "\n")
end
end

local AutoFire = {
    thread = nil, held = false, method = nil, lastTool = nil, forceClick = false,
    pressAt = nil, holdVerified = nil,
    safePaused = false, nearDist = nil, nearName = nil,
}

do
local function AutoFireOverOwnGui(x, y)
    local gui = NARAMO_GuiRef
    if not gui then return nil end
    local ok, objs = pcall(function() return PlayerGui:GetGuiObjectsAtPosition(x, y) end)
    if not ok or type(objs) ~= "table" then return nil end
    for _, obj in ipairs(objs) do
        if obj:IsDescendantOf(gui) then return true end
    end
    local okRect, hit = pcall(function()
        local inset = 36
        local okInset, tl = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
        if okInset and typeof(tl) == "Vector2" then inset = tl.Y end
        local py = y + inset
        for _, child in ipairs(gui:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible then
                local pos, size = child.AbsolutePosition, child.AbsoluteSize
                if x >= pos.X and x <= pos.X + size.X and py >= pos.Y and py <= pos.Y + size.Y then
                    return true
                end
            end
        end
        return false
    end)
    if okRect and hit then return true end
    return false
end

local function AutoFirePoint()
    local vp = Vector2.new(1920, 1080)
    pcall(function() vp = workspace.CurrentCamera.ViewportSize end)
    local centerX, centerY = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
    local cornerX, cornerY = 10, math.max(10, math.floor(vp.Y) - 20)

    local locked = false
    pcall(function() locked = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter end)
    if locked then
        local over = AutoFireOverOwnGui(centerX, centerY)
        if over == nil then return cornerX, cornerY, false end
        return centerX, centerY, over
    end

    local ok, pos = pcall(function() return UserInputService:GetMouseLocation() end)
    if not (ok and typeof(pos) == "Vector2") then return centerX, centerY, false end
    local x, y = math.floor(pos.X), math.floor(pos.Y)
    if x < 0 or y < 0 or x > vp.X or y > vp.Y then return centerX, centerY, false end

    local over = AutoFireOverOwnGui(x, y)
    if over == nil then
        return cornerX, cornerY, false
    end
    return x, y, over
end

local function AutoFireSend(x, y, overOwn, fn)
    local gui = NARAMO_GuiRef
    if overOwn and gui and gui.Enabled then
        gui.Enabled = false
        local ok = pcall(fn)
        gui.Enabled = true
        return ok
    end
    return pcall(fn)
end

local function AutoFirePress()
    local x, y, over = AutoFirePoint()
    local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
    if okVim and vim then
        local ok = AutoFireSend(x, y, over, function()
            vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
        end)
        if ok then return "VirtualInputManager" end
    end
    local okFn, fn = pcall(function() return mouse1press end)
    if okFn and type(fn) == "function" and pcall(fn) then return "mouse1press" end
    return nil
end

local function AutoFireRelease(method)
    local x, y, over = AutoFirePoint()
    local vimOk = false
    local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
    if okVim and vim then
        vimOk = AutoFireSend(x, y, over, function()
            vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
    end
    if method ~= "VirtualInputManager" or not vimOk then
        local okFn, fn = pcall(function() return mouse1release end)
        if okFn and type(fn) == "function" then pcall(fn) end
        return
    end
    task.wait(0.03)
    local stillDown = false
    pcall(function() stillDown = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end)
    if stillDown then
        local okFn, fn = pcall(function() return mouse1release end)
        if okFn and type(fn) == "function" then pcall(fn) end
    end
end

local function AutoFireClickOnce()
    local x, y, over = AutoFirePoint()
    local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
    if okVim and vim then
        local ok = AutoFireSend(x, y, over, function()
            vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
            vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
        if ok then return true end
    end
    local okFn, fn = pcall(function() return mouse1click end)
    if okFn and type(fn) == "function" and pcall(fn) then return true end
    local okPress, press = pcall(function() return mouse1press end)
    local okRelease, release = pcall(function() return mouse1release end)
    if okPress and okRelease and type(press) == "function" and type(release) == "function" then
        if pcall(function() press(); task.wait(0.01); release() end) then return true end
    end
    return false
end

function AutoFire.ClickPoint()
    return AutoFirePoint()
end

local function AutoFireReady()
    if IsClosing then return false, nil end
    local char = LocalPlayer.Character
    if not char then return false, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false, nil end
    local tool = GunSpeed.CurrentTool()
    if not tool then return false, nil end
    return GunSpeed.IsGunTool(tool), tool
end

function AutoFire.IsIgnored(name)
    if type(name) ~= "string" or name == "" then return false end
    local list = State.AutoFireSafeIgnore
    if type(list) ~= "table" then return false end
    local lower = string.lower(name)
    for _, n in ipairs(list) do
        if type(n) == "string" and string.lower(n) == lower then return true end
    end
    return false
end

function AutoFire.AddIgnore(name)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return false, "名字是空的" end
    if type(State.AutoFireSafeIgnore) ~= "table" then State.AutoFireSafeIgnore = {} end
    if AutoFire.IsIgnored(name) then return false, "这个名字已经在不屏蔽名单里了" end
    table.insert(State.AutoFireSafeIgnore, name)
    return true, name
end

function AutoFire.RemoveIgnore(index)
    local list = State.AutoFireSafeIgnore
    if type(list) ~= "table" or not list[index] then return false, nil end
    local name = table.remove(list, index)
    return true, name
end

local function AutoFireNearbyPlayer()
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or nil
    if not myPos then
        local cam = workspace.CurrentCamera
        myPos = cam and cam.CFrame.Position or nil
    end
    if not myPos then return nil, nil end

    local limit = tonumber(State.AutoFireSafeDist) or 150
    local best, bestName = nil, nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and (char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChildWhichIsA("BasePart"))
            local ignored = AutoFire.IsIgnored(p.Name) or AutoFire.IsIgnored(p.DisplayName)
            if part and (not hum or hum.Health > 0) and not ignored then
                local d = (part.Position - myPos).Magnitude
                if d <= limit and (not best or d < best) then
                    best, bestName = d, p.Name
                end
            end
        end
    end
    return best, bestName
end

function AutoFire.Stop()
    if AutoFire.thread then pcall(task.cancel, AutoFire.thread); AutoFire.thread = nil end
    if AutoFire.held then AutoFireRelease(AutoFire.method) end
    AutoFire.held, AutoFire.method, AutoFire.lastTool = false, nil, nil
    AutoFire.forceClick = false
    AutoFire.pressAt, AutoFire.holdVerified = nil, nil
    AutoFire.safePaused, AutoFire.nearDist, AutoFire.nearName = false, nil, nil
end

function AutoFire.Start()
    AutoFire.Stop()
    AutoFire.thread = TrackThread(task.spawn(function()
        local lastClick = 0
        local warned = false
        local lastPaused = false
        while State.AutoFire and not IsClosing do
            local okG, gun, tool = pcall(AutoFireReady)
            gun = okG and gun or false
            local focused, menuOpen = false, false
            pcall(function() focused = UserInputService:GetFocusedTextBox() ~= nil end)
            pcall(function() menuOpen = game:GetService("GuiService").MenuIsOpen end)

            local nearDist, nearName = nil, nil
            if State.AutoFireSafe then
                local okNear, d, n = pcall(AutoFireNearbyPlayer)
                if okNear then nearDist, nearName = d, n end
            end
            local paused = (nearDist ~= nil)
            AutoFire.safePaused, AutoFire.nearDist, AutoFire.nearName = paused, nearDist, nearName
            if paused ~= lastPaused then
                lastPaused = paused
                if paused then
                    print(string.format(
                        "[NARAMO] 自动开火: 附近 %.0f 格有玩家 %s（阈值 %d 格），已暂停；人走远后自动继续",
                        nearDist, tostring(nearName), math.floor(tonumber(State.AutoFireSafeDist) or 150)))
                else
                    print("[NARAMO] 自动开火: 附近没人了，恢复自动开火")
                end
            end

            if gun and not focused and not menuOpen and not paused then
                if (State.AutoFireClick or AutoFire.forceClick) and AutoFire.held then
                    AutoFireRelease(AutoFire.method)
                    AutoFire.held, AutoFire.method, AutoFire.lastTool = false, nil, nil
                end
                if State.AutoFireClick or AutoFire.forceClick then
                    local gap = math.clamp((tonumber(State.AutoFireIntervalMs) or 80) / 1000, 0.02, 1)
                    local now = os.clock()
                    if now - lastClick >= gap then
                        lastClick = now
                        AutoFireClickOnce()
                    end
                else
                    if not AutoFire.held or AutoFire.lastTool ~= tool then
                        if AutoFire.held then AutoFireRelease(AutoFire.method) end
                        AutoFire.held, AutoFire.method = false, nil
                        local method = AutoFirePress()
                        if method then
                            AutoFire.held, AutoFire.method = true, method
                            AutoFire.lastTool = tool
                            AutoFire.pressAt, AutoFire.holdVerified = os.clock(), nil
                        else
                            AutoFire.forceClick = true
                            if not warned then
                                warned = true
                                print("[NARAMO] 自动开火: 这个执行器不支持模拟按住，已自动改用连点")
                            end
                        end
                    end
                end

                if AutoFire.held and not AutoFire.holdVerified and AutoFire.pressAt
                    and (os.clock() - AutoFire.pressAt) >= 0.6 then
                    local pressed = true
                    pcall(function()
                        pressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    end)
                    AutoFire.holdVerified = true
                    if not pressed then
                        AutoFireRelease(AutoFire.method)
                        AutoFire.held, AutoFire.method, AutoFire.lastTool = false, nil, nil
                        AutoFire.forceClick = true
                        if not warned then
                            warned = true
                            print("[NARAMO] 自动开火: 长按没被游戏识别，已自动改用连点")
                        end
                    end
                end
            else
                if AutoFire.held then
                    AutoFireRelease(AutoFire.method)
                    AutoFire.held, AutoFire.method, AutoFire.lastTool = false, nil, nil
                end
            end

            local waitTime = (State.AutoFireClick or AutoFire.forceClick) and 0.02 or 0.12
            if paused then waitTime = math.max(waitTime, 0.1) end
            task.wait(waitTime)
        end
        if AutoFire.held then AutoFireRelease(AutoFire.method) end
        AutoFire.held, AutoFire.method, AutoFire.lastTool = false, nil, nil
        AutoFire.thread = nil
    end))
end

function AutoFire.SetEnabled(on)
    on = on and true or false
    State.AutoFire = on
    if on then
        AutoFire.Start()
        local safe = State.AutoFireSafe
            and string.format("，%d 格内有玩家会自动暂停", math.floor(tonumber(State.AutoFireSafeDist) or 150))
            or "，附近有人也照打（附近有人暂停已关）"
        print("[NARAMO] 自动开火: 已开启（" .. (State.AutoFireClick and "连点" or "长按")
            .. "模式，手里是枪才会开火" .. safe .. "；按下 / 松开都在鼠标原地发，不再把光标拽走）")
    else
        local was = (AutoFire.thread ~= nil) or AutoFire.held
        AutoFire.Stop()
        if was then print("[NARAMO] 自动开火: 已关闭，鼠标已松开") end
    end
    return State.AutoFire
end
end

local function DisableAllFeatures()
    for _, key in ipairs({ "InfJump", "Noclip", "FullBright", "ESPEnabled", "AimbotEnabled",
                           "NPCESPEnabled", "NPCAimEnabled", "WalkSpeedEnabled", "InfiniteAmmo", "InfiniteReserveAmmo",
                           "InstantInteract", "WrenchRepair", "WrenchAutoRepair", "SkyWalk",
                           "VehiclePushEnabled", "VehicleTurnEnabled", "VehiclePushMobile", "VehicleTurnMobile", "VehicleHoverEnabled", "VehicleAmmo",
                           "WrenchTour", "SilentAim", "AutoFire", "MopAuto", "GlassAuto", "WrenchTourMop", "WrenchTourGlass",
                           "NameHide", "OwnAvatar" }) do
        SetControl(key, false)
    end
    print("触发了安全机制：已关闭所有功能")
end

local INTERACT_CLICK_DIST = 500
local InteractBackup = {}

local function IsInteractObject(obj)
    return obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector")
end

local function ApplyInstantInteract(obj)
    if IsClosing or not State.InstantInteract then return end
    if not IsInteractObject(obj) then return end
    if not InteractBackup[obj] then
        if obj:IsA("ProximityPrompt") then
            InteractBackup[obj] = { hold = obj.HoldDuration }
        else
            InteractBackup[obj] = { dist = obj.MaxActivationDistance }
        end
    end
    pcall(function()
        if obj:IsA("ProximityPrompt") then
            if obj.HoldDuration ~= 0 then obj.HoldDuration = 0 end
        elseif obj.MaxActivationDistance < INTERACT_CLICK_DIST then
            obj.MaxActivationDistance = INTERACT_CLICK_DIST
        end
    end)
end

local function ScanInstantInteract()
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if IsInteractObject(obj) then ApplyInstantInteract(obj) end
        end
    end)
end

local function RestoreInstantInteract()
    local n = 0
    for obj, backup in pairs(InteractBackup) do
        n = n + 1
        pcall(function()
            if obj.Parent == nil then return end
            if backup.hold ~= nil and obj:IsA("ProximityPrompt") then
                obj.HoldDuration = backup.hold
            elseif backup.dist ~= nil and obj:IsA("ClickDetector") then
                obj.MaxActivationDistance = backup.dist
            end
        end)
    end
    table.clear(InteractBackup)
    return n
end

Track(workspace.DescendantAdded:Connect(function(obj)
    if IsClosing or not State.InstantInteract then return end
    ApplyInstantInteract(obj)
end))

local SkyWalk = { part = nil, dieConn = nil }

function SkyWalk.Remove()
    if SkyWalk.dieConn then
        pcall(function() SkyWalk.dieConn:Disconnect() end)
        SkyWalk.dieConn = nil
    end
    if SkyWalk.part then
        pcall(function() SkyWalk.part:Destroy() end)
        SkyWalk.part = nil
    end
end

function SkyWalk.Create()
    SkyWalk.Remove()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp:IsA("BasePart") then return false end

    local p = Instance.new("Part")
    p.Name = "NARAMO_SkyWalk"
    p.Size = Vector3.new(10000, 1, 10000)
    p.Position = hrp.Position - Vector3.new(0, 3, 0)
    p.Anchored = true
    p.CanCollide = true
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Transparency = 1
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = workspace
    SkyWalk.part = p

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then SkyWalk.dieConn = hum.Died:Connect(SkyWalk.Remove) end
    return true
end

function SkyWalk.Set(on)
    State.SkyWalk = on
    if not on then
        local had = SkyWalk.part ~= nil
        SkyWalk.Remove()
        if had then print("[NARAMO] 踏空行走: 已关闭，平台已移除") end
        return
    end
    if SkyWalk.Create() then
        print("[NARAMO] 踏空行走: 平台已铺在脚下（想在空中走：跳起来 / 掉落中再打开这个开关）")
    else
        State.SkyWalk = false
        SetControl("SkyWalk", false)
        print("[NARAMO] 踏空行走: 角色未就绪，先别开")
    end
end

Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    if IsClosing or not State.SkyWalk then return end
    SkyWalk.Create()
end))

local WrenchRS = game:GetService("ReplicatedStorage")
local WrenchCS = game:GetService("CollectionService")

local WrenchGuis = {
    WireUI = true,
    Repair = true,
    Weld = true,
    TransformerIsolationGame = true,
}

local WrenchBusy = false
local WrenchHandledUI = nil
local WrenchThread = nil
local WrenchLast = 0

local WrenchTune = {
    gap = 0,
    maxFires = 900,
    stallFires = 120,
    unknownFires = 12,
}

local Clean = {
    thread = nil, remotes = {}, busy = false, pruneAt = 0,
    mopCount = 0, glassCount = 0,
    kinds = {
        mop = { tag = "WaterPuddle", folder = "Mop", remote = "CleanPuddleRemote",
                words = { "mop" }, tipWords = { "puddle" }, label = "拖地" },
        glass = { tag = "GlassSmudge", folder = "Towel", remote = "CleanSmudgeRemote",
                  words = { "towel" }, tipWords = { "window", "smudge" }, label = "擦玻璃" },
    },
}
Clean.seen = setmetatable({}, { __mode = "k" })

local function WrenchRemotes()
    local remotes = WrenchRS:FindFirstChild("Remotes")
    local sys = remotes and remotes:FindFirstChild("RepairSystem")
    if not sys then return nil, nil end
    return sys:FindFirstChild("Repair"), sys:FindFirstChild("RequestRepair")
end

local function WrenchTool()
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local fallback = nil
    local function isWrench(t)
        local n = string.lower(t.Name)
        return string.find(n, "wrench", 1, true) ~= nil or string.find(n, "repair", 1, true) ~= nil
    end
    if char then
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") then
                if isWrench(t) then return t end
                fallback = fallback or t
            end
        end
    end
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                if isWrench(t) then return t end
                fallback = fallback or t
            end
        end
    end
    return fallback
end

local function WrenchOnly()
    local function isWrench(t)
        local n = string.lower(t.Name)
        return string.find(n, "wrench", 1, true) ~= nil or string.find(n, "repair", 1, true) ~= nil
    end
    local function scan(root)
        if not root then return nil end
        for _, t in ipairs(root:GetChildren()) do
            if t:IsA("Tool") and isWrench(t) then return t end
        end
        return nil
    end
    return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

local function WrenchPos()
    local char = LocalPlayer.Character
    local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
    return hrp and hrp.Position
end

local function WrenchSurfaceDistance(part, pos)
    local ok, cp = pcall(function() return part:GetClosestPointOnSurface(pos) end)
    if ok and typeof(cp) == "Vector3" then return (cp - pos).Magnitude end
    return (part.Position - pos).Magnitude
end

local function WrenchFindTarget(maxDist)
    local pos = WrenchPos()
    if not pos then return nil end
    maxDist = maxDist or 15.5
    local best, bestD = nil, nil
    local ok, tagged = pcall(function() return WrenchCS:GetTagged("RepairObject") end)
    if ok and type(tagged) == "table" then
        for _, part in ipairs(tagged) do
            if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
                local rough = (part.Position - pos).Magnitude
                if rough <= maxDist + part.Size.Magnitude then
                    local d = WrenchSurfaceDistance(part, pos)
                    if d <= maxDist and (bestD == nil or d < bestD) then best, bestD = part, d end
                end
            end
        end
    end
    return best, bestD
end

local function WrenchDurability(part)
    local vals = part:FindFirstChild("Values")
    local attr = vals and vals:FindFirstChild("Durability")
    if not attr then return nil, nil end
    local v, mx
    pcall(function() v = attr.Value end)
    pcall(function() mx = attr.MaxValue end)
    if v == nil then pcall(function() v = attr:GetAttribute("Value") end) end
    if mx == nil then pcall(function() mx = attr:GetAttribute("MaxValue") end) end
    return v, mx
end

local function WrenchFire(repair, request, tool, part)
    if request then pcall(function() request:FireServer(tool, part, "Durability") end) end
    pcall(function() repair:FireServer(tool, part, "Durability") end)
end

local function WrenchNotify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "PM秒互动",
            Text = text,
            Duration = 3,
        })
    end)
end

local function WrenchResetTool()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    pcall(function() hum:UnequipTools() end)
    task.wait(0.35)
    local t = WrenchTool()
    if t then pcall(function() hum:EquipTool(t) end) end
end

local function WrenchStillOn()
    return not IsClosing and (State.WrenchRepair or State.WrenchAutoRepair)
end

local function WrenchRepairUntilFull(repair, request, tool, part)
    if not part or not part:IsDescendantOf(workspace) then return nil end
    local cur, mx = WrenchDurability(part)
    if cur ~= nil and mx ~= nil and cur >= mx - 0.01 then return cur end

    local maxFires = (mx ~= nil) and WrenchTune.maxFires or WrenchTune.unknownFires
    local stall = 0
    local stalled = false

    for _ = 1, maxFires do
        if not WrenchStillOn() then break end
        if not part:IsDescendantOf(workspace) then break end

        WrenchFire(repair, request, tool, part)
        if WrenchTune.gap > 0 then
            task.wait(WrenchTune.gap)
        else
            RunService.Heartbeat:Wait()
        end

        local nv, nmx = WrenchDurability(part)
        if nv == nil then break end
        if nmx ~= nil then mx = nmx end
        if mx ~= nil and nv >= mx - 0.01 then return nv end

        if cur ~= nil and nv > cur + 0.05 then
            stall = 0
        else
            stall = stall + 1
            if mx ~= nil and stall >= WrenchTune.stallFires then
                stalled = true; break
            end
        end
        cur = nv
    end
    return cur, stalled
end

local function WrenchHandle()
    if IsClosing or WrenchBusy or not State.WrenchRepair then return end
    if os.clock() - WrenchLast < 0.3 then return end

    local ui, name = nil, nil
    for n in pairs(WrenchGuis) do
        local g = PlayerGui:FindFirstChild(n)
        if g and g:IsA("ScreenGui") then ui, name = g, n; break end
    end
    if not ui or ui == WrenchHandledUI then return end

    WrenchHandledUI = ui
    WrenchBusy = true

    local cleanKind = Clean.EquippedKind()
    if cleanKind then
        local label = Clean.kinds[cleanKind].label
        local okClean, cleanDone, cleanPart = pcall(Clean.Instant, cleanKind)
        task.spawn(function()
            task.wait(0.15)
            for n in pairs(WrenchGuis) do
                local g = PlayerGui:FindFirstChild(n)
                if g then pcall(function() g:Destroy() end) end
            end
            pcall(Clean.ResetTool, cleanKind)
            WrenchLast = os.clock()
            WrenchBusy = false
            local msg
            if not okClean then
                msg = label .. "秒互动出错（看控制台）"
            elseif not cleanDone then
                if cleanPart then
                    msg = label .. "没发出去（工具不在背包？）"
                else
                    msg = "没找到要" .. label .. "的目标（小游戏已跳过）"
                end
            else
                task.wait(0.3)
                if cleanPart and Clean.IsDirty(cleanPart) then
                    msg = label .. "没清掉：可能离太远，走近一点再试"
                else
                    msg = "已" .. label .. "完成（秒互动）"
                end
            end
            if not IsClosing then WrenchNotify(msg) end
        end)
        return
    end

    local repair, request = WrenchRemotes()
    local tool = WrenchTool()
    local part = nil
    if tool and repair then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and tool.Parent ~= char then
            pcall(function() hum:EquipTool(tool) end)
            task.wait(0.1)
        end
        part = WrenchFindTarget(15.5)
        if not part then part = WrenchFindTarget(25) end
        if part then WrenchFire(repair, request, tool, part) end
    end

    task.spawn(function()
        if repair and tool and part then
            pcall(WrenchRepairUntilFull, repair, request, tool, part)
        end
        if not IsClosing then pcall(WrenchResetTool) end
        for n in pairs(WrenchGuis) do
            local g = PlayerGui:FindFirstChild(n)
            if g then pcall(function() g:Destroy() end) end
        end
        if not IsClosing and tool and part then
            local v = WrenchDurability(part)
            local txt = "?"
            if tonumber(v) then txt = tostring(math.floor(tonumber(v))) end
            WrenchNotify("已修好：" .. tostring(part.Name) .. "（耐久 " .. txt .. "）")
        end
        WrenchLast = os.clock()
        WrenchBusy = false
    end)
end

local WrenchAutoSeen = {}

local function WrenchAutoTick()
    if IsClosing or WrenchBusy or not State.WrenchAutoRepair then return end
    local now = os.clock()

    for part in pairs(WrenchAutoSeen) do
        if part.Parent == nil then WrenchAutoSeen[part] = nil end
    end

    local repair, request = WrenchRemotes()
    if not repair then return end
    local tool = WrenchOnly()
    if not tool then return end

    local part = WrenchFindTarget(State.WrenchAutoDist or 20)
    if not part then return end

    local cur, mx = WrenchDurability(part)
    if cur ~= nil and mx ~= nil then
        local pct = math.clamp(State.WrenchSkipAbove or 95, 0, 100) / 100
        if cur >= mx * pct then return end
    end

    local waitFor = (cur == nil or mx == nil) and 30
        or (math.clamp(tonumber(State.WrenchAutoCooldownMs) or 500, 0, 60000) / 1000)
    if (WrenchAutoSeen[part] or 0) > now then return end
    WrenchAutoSeen[part] = now + waitFor

    WrenchBusy = true
    task.spawn(function()
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and tool.Parent ~= char then
                hum:EquipTool(tool)
                task.wait(0.1)
            end
            if request then pcall(function() request:FireServer(tool, part, "Durability") end) end
            local after, stalled = WrenchRepairUntilFull(repair, request, tool, part)
            if stalled then
                WrenchAutoSeen[part] = os.clock() + 5
            end
            local txt = "?"
            if tonumber(after) then txt = tostring(math.floor(tonumber(after))) end
            print(string.format("[PM秒互动] 自动维修 %s → 耐久 %s%s", tostring(part.Name), txt,
                stalled and "（耐久没涨，这台先放 5 秒）" or ""))
        end)
        WrenchBusy = false
    end)
end

function Clean.KindOfTool(tool)
    if not tool then return nil end
    local n = string.lower(tool.Name)
    local tip = string.lower(tostring(tool.ToolTip or ""))
    for kind, cfg in pairs(Clean.kinds) do
        for _, w in ipairs(cfg.words) do
            if string.find(n, w, 1, true) then return kind end
        end
    end
    for kind, cfg in pairs(Clean.kinds) do
        for _, w in ipairs(cfg.tipWords or {}) do
            if string.find(tip, w, 1, true) then return kind end
        end
    end
    return nil
end

function Clean.EquippedKind()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            local kind = Clean.KindOfTool(t)
            if kind then return kind, t end
        end
    end
    return nil
end

function Clean.Tool(kind)
    local function scan(root)
        if not root then return nil end
        for _, t in ipairs(root:GetChildren()) do
            if t:IsA("Tool") and Clean.KindOfTool(t) == kind then return t end
        end
        return nil
    end
    return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

function Clean.Remote(kind)
    local cfg = Clean.kinds[kind]
    if not cfg then return nil end
    local cached = Clean.remotes[kind]
    if cached and cached.Parent ~= nil then return cached end
    Clean.remotes[kind] = nil
    local remotes = WrenchRS:FindFirstChild("Remotes")
    local folder = remotes and remotes:FindFirstChild(cfg.folder)
    local remote = folder and folder:FindFirstChild(cfg.remote)
    if remote and remote:IsA("RemoteEvent") then
        Clean.remotes[kind] = remote
        return remote
    end
    return nil
end

function Clean.IsDirty(part)
    if not part or part.Parent == nil then return false end
    local ok, v = pcall(function() return part:GetAttribute("Active") end)
    return ok and v == true
end

function Clean.Target(kind, maxDist)
    local cfg = Clean.kinds[kind]
    if not cfg then return nil end
    local pos = WrenchPos()
    if not pos then return nil end
    maxDist = maxDist or 7
    local best, bestD = nil, nil
    local ok, tagged = pcall(function() return WrenchCS:GetTagged(cfg.tag) end)
    if ok and type(tagged) == "table" then
        for _, part in ipairs(tagged) do
            if part:IsA("BasePart") and part:IsDescendantOf(workspace) and Clean.IsDirty(part) then
                local rough = (part.Position - pos).Magnitude
                if rough <= maxDist + part.Size.Magnitude then
                    local d = WrenchSurfaceDistance(part, pos)
                    if d <= maxDist and (bestD == nil or d < bestD) then best, bestD = part, d end
                end
            end
        end
    end
    return best, bestD
end

function Clean.Aimed(kind, maxDist)
    local cfg = Clean.kinds[kind]
    if not cfg then return nil end
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local okMouse, mouse = pcall(function()
        return game:GetService("UserInputService"):GetMouseLocation()
    end)
    if not okMouse or not mouse then return nil end
    local okRay, ray = pcall(function() return cam:ScreenPointToRay(mouse.X, mouse.Y, 0) end)
    if not okRay or not ray then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local char = LocalPlayer.Character
    if char then params.FilterDescendantsInstances = { char } end
    local okHit, hit = pcall(function()
        return workspace:Raycast(ray.Origin, ray.Direction * (maxDist or 12), params)
    end)
    if not okHit or not hit or not hit.Instance then return nil end
    local part = hit.Instance
    if part:IsA("BasePart") and WrenchCS:HasTag(part, cfg.tag) and Clean.IsDirty(part) then
        return part
    end
    return nil
end

function Clean.Fire(kind, part)
    local cfg = Clean.kinds[kind]
    if not cfg or not part then return false end
    local remote = Clean.Remote(kind)
    if not remote then return false end
    local tool = Clean.Tool(kind)
    if not tool then return false end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    if tool.Parent ~= char then
        pcall(function() hum:EquipTool(tool) end)
        task.wait(0.12)
        if tool.Parent ~= char then return false end
    end
    return (pcall(function() remote:FireServer(tool, part) end))
end

function Clean.ResetTool(kind)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local tool = Clean.Tool(kind)
    pcall(function() hum:UnequipTools() end)
    task.wait(0.25)
    if tool and tool.Parent then pcall(function() hum:EquipTool(tool) end) end
end

function Clean.Instant(kind)
    local cfg = Clean.kinds[kind]
    if not cfg then return false end
    local part = Clean.Aimed(kind, 12) or Clean.Target(kind, 10)
    if not part then return false end
    return Clean.Fire(kind, part), part
end

function Clean.Tick()
    if IsClosing or Clean.busy then return end
    local now = os.clock()
    if now > (Clean.pruneAt or 0) then
        Clean.pruneAt = now + 10
        for part in pairs(Clean.seen) do
            if part.Parent == nil then Clean.seen[part] = nil end
        end
    end
    for kind in pairs(Clean.kinds) do
        local on
        if kind == "mop" then on = State.MopAuto else on = State.GlassAuto end
        if on and not Clean.busy then
            local distKey = (kind == "mop") and "MopDist" or "GlassDist"
            local dist = math.clamp(tonumber(State[distKey]) or 7, 1, 40)
            local part, d = Clean.Target(kind, dist)
            if part and (Clean.seen[part] or 0) <= now then
                local cd = math.clamp(tonumber(State.CleanCooldownMs) or 800, 0, 60000) / 1000
                Clean.seen[part] = now + math.max(cd, 0.4)
                Clean.busy = true
                task.spawn(function()
                    pcall(function()
                        local ok = Clean.Fire(kind, part)
                        if ok then
                            task.wait(0.35)
                            if Clean.IsDirty(part) then
                                Clean.seen[part] = os.clock() + 5
                                print(string.format("[PM秒互动] 自动%s没成：%s（可能距离太远 / 被服务器拒）",
                                    Clean.kinds[kind].label, tostring(part.Name)))
                            else
                                if kind == "mop" then
                                    Clean.mopCount = Clean.mopCount + 1
                                else
                                    Clean.glassCount = Clean.glassCount + 1
                                end
                                print(string.format("[PM秒互动] 自动%s %s（%.1f studs，累计第 %d 次）",
                                    Clean.kinds[kind].label, tostring(part.Name), d or 0,
                                    kind == "mop" and Clean.mopCount or Clean.glassCount))
                            end
                        end
                    end)
                    Clean.busy = false
                end)
                return
            end
        end
    end
end

function Clean.StartLoop()
    if Clean.thread then return end
    Clean.thread = task.spawn(function()
        while not IsClosing and (State.MopAuto or State.GlassAuto) do
            task.wait(0.15)
            pcall(Clean.Tick)
        end
        Clean.thread = nil
    end)
end

local function WrenchStartLoop()
    if WrenchThread then return end
    WrenchThread = task.spawn(function()
        while not IsClosing and (State.WrenchRepair or State.WrenchAutoRepair) do
            local tick = math.clamp((tonumber(State.WrenchAutoTickMs) or 100) / 1000, 0, 1)
            if tick <= 0 then
                RunService.Heartbeat:Wait()
            else
                task.wait(tick)
            end
            if not WrenchBusy then
                local any = false
                for n in pairs(WrenchGuis) do
                    if PlayerGui:FindFirstChild(n) then any = true; break end
                end
                if not any then WrenchHandledUI = nil end
                if State.WrenchRepair then pcall(WrenchHandle) end
            end
            if not WrenchBusy and State.WrenchAutoRepair then pcall(WrenchAutoTick) end
        end
        WrenchThread = nil
    end)
end

Track(PlayerGui.ChildAdded:Connect(function(obj)
    if IsClosing or not State.WrenchRepair then return end
    if obj and WrenchGuis[obj.Name] then pcall(WrenchHandle) end
end))

local Tour = {
    thread = nil, halt = false, holdY = nil, target = nil, char = nil, dwell = 0,
    visited = {}, badUntil = {}, doneUntil = {}, cache = {}, cacheAt = 0,
    prev = {}, setTo = {}, cleaned = true,
    legKey = nil, legDist = math.huge, legAt = 0, errAt = 0, seatT = 0,
    holdPart = nil, holdKey = nil, holdStart = 0, holdUntil = 0,
}

function Tour.Key(t)
    if t.part then return t.part end
    return string.format("%s|%.0f|%.0f|%.0f", tostring(t.name), t.pos.X, t.pos.Y, t.pos.Z)
end

function Tour.PresetPoints()
    local out = {}
    local pts = State.WrenchTourPoints
    if type(pts) ~= "table" then return out end
    for _, e in ipairs(pts) do
        local x, y, z
        if type(e) == "table" then
            x = tonumber(e.x or e[1]); y = tonumber(e.y or e[2]); z = tonumber(e.z or e[3])
        end
        if x and y and z then
            table.insert(out, { pos = Vector3.new(x, y, z), name = "预设点" })
        end
    end
    return out
end

function Tour.Scan()
    local out = {}
    local ok, tagged = pcall(function() return WrenchCS:GetTagged("RepairObject") end)
    if ok and type(tagged) == "table" then
        for _, part in ipairs(tagged) do
            if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
                table.insert(out, { part = part, pos = part.Position, name = part.Name })
            end
        end
    end
    local function addClean(kind)
        local cfg = Clean.kinds[kind]
        if not cfg then return end
        local okC, list = pcall(function() return WrenchCS:GetTagged(cfg.tag) end)
        if not okC or type(list) ~= "table" then return end
        for _, part in ipairs(list) do
            if part:IsA("BasePart") and part:IsDescendantOf(workspace) and Clean.IsDirty(part) then
                table.insert(out, { part = part, pos = part.Position + Vector3.new(0, 2, 0),
                                    name = (kind == "mop") and "水坑" or "玻璃污渍", clean = kind })
            end
        end
    end
    if State.WrenchTourMop then addClean("mop") end
    if State.WrenchTourGlass then addClean("glass") end
    for _, p in ipairs(Tour.PresetPoints()) do table.insert(out, p) end
    Tour.cache = out
    Tour.cacheAt = os.clock()
    return out
end

function Tour.PickNext()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    if os.clock() - Tour.cacheAt > 5 or #Tour.cache == 0 then Tour.Scan() end

    local myPos = hrp.Position
    local now = os.clock()
    local pct = math.clamp(State.WrenchSkipAbove or 95, 0, 100) / 100
    local best, bestD = nil, math.huge
    for _, t in ipairs(Tour.cache) do
        local key = Tour.Key(t)
        local alive = (t.part == nil) or (t.part.Parent ~= nil and t.part:IsDescendantOf(workspace))
        if alive and not Tour.visited[key] and (Tour.badUntil[key] or 0) <= now
            and (Tour.doneUntil[key] or 0) <= now then
            local skip = false
            if t.part then
                if t.clean then
                    skip = not Clean.IsDirty(t.part)
                else
                    local cur, mx = WrenchDurability(t.part)
                    skip = (cur ~= nil and mx ~= nil and cur >= mx * pct)
                end
            end
            if not skip then
                local d = (t.pos - myPos).Magnitude
                if d < bestD then best, bestD = t, d end
            end
        end
    end
    return best, bestD
end

function Tour.ApplyPose(hrp, x, y, z)
    pcall(function()
        hrp.CFrame = CFrame.new(x, y, z) * (hrp.CFrame - hrp.CFrame.Position)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

function Tour.MarkCurrent()
    if not State.WrenchTourMark then
        if Tour.mark then
            Tour.mark.hl.Enabled = false
            Tour.mark.gui.Enabled = false
        end
        return
    end

    local part = Tour.holdPart or (Tour.target and Tour.target.part)

    if not Tour.mark then
        local ok, holder = pcall(function()
            local root = Instance.new("Folder")
            root.Name = "NARAMO_TourMark"
            root.Parent = ESPFolder or PlayerGui

            local hl = Instance.new("Highlight")
            hl.Name = "TourTargetHL"
            hl.FillColor = Color3.fromRGB(255, 190, 40)
            hl.OutlineColor = Color3.fromRGB(255, 240, 160)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Enabled = false
            hl.Parent = root

            local gui = Instance.new("BillboardGui")
            gui.Name = "TourTargetDot"
            gui.Size = UDim2.fromOffset(16, 16)
            gui.StudsOffset = Vector3.new(0, 2.5, 0)
            gui.AlwaysOnTop = true
            gui.LightInfluence = 0
            gui.MaxDistance = 3000
            gui.Enabled = false
            gui.Parent = root

            local dot = Instance.new("Frame")
            dot.Size = UDim2.fromScale(1, 1)
            dot.BackgroundColor3 = Color3.fromRGB(255, 190, 40)
            dot.BorderSizePixel = 0
            dot.Parent = gui
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

            return { root = root, hl = hl, gui = gui }
        end)
        if not ok or type(holder) ~= "table" then return end
        Tour.mark = holder
    end

    local m = Tour.mark
    if part and part:IsDescendantOf(workspace) then
        if m.hl.Adornee ~= part then m.hl.Adornee = part end
        if m.gui.Adornee ~= part then m.gui.Adornee = part end
        m.hl.Enabled = true
        m.gui.Enabled = true
    else
        m.hl.Enabled = false
        m.gui.Enabled = false
    end
end

function Tour.ClearMark()
    if not Tour.mark then return end
    pcall(function() Tour.mark.root:Destroy() end)
    Tour.mark = nil
end

function Tour.RepairHere(part, force)
    if not part or WrenchBusy then return end
    local repair, request = WrenchRemotes()
    local tool = WrenchOnly()
    if not repair or not tool then return end
    local cur, mx = WrenchDurability(part)
    if not force and cur ~= nil and mx ~= nil then
        local pct = math.clamp(State.WrenchSkipAbove or 95, 0, 100) / 100
        if cur >= mx * pct then return end
    end
    WrenchBusy = true
    task.spawn(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and tool.Parent ~= char then
            pcall(function() hum:EquipTool(tool) end)
            task.wait(0.1)
        end
        pcall(WrenchRepairUntilFull, repair, request, tool, part)
        WrenchBusy = false
    end)
end

function Tour.CleanHere(t)
    if not t or not t.part or not t.clean then return end
    local key = Tour.Key(t)
    task.spawn(function()
        local ok = Clean.Fire(t.clean, t.part)
        if not ok then
            Tour.badUntil[key] = os.clock() + 30
            print("[NARAMO] 全场自动维修: " .. tostring(t.name) .. " 的清洁远程没发出去（工具不在背包？）")
            return
        end
        task.wait(0.4)
        if Clean.IsDirty(t.part) then
            Tour.badUntil[key] = os.clock() + 30
            print("[NARAMO] 全场自动维修: " .. tostring(t.name) .. " 没清掉，先跳过 30 秒")
        else
            Tour.doneUntil[key] = os.clock() + math.clamp(State.WrenchTourCooldown or 180, 0, 3600)
            print("[NARAMO] 全场自动维修: 已清 " .. tostring(t.name) .. "（" .. Clean.kinds[t.clean].label .. "）")
        end
    end)
end

function Tour.Step(dt)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then Tour.holdY = nil; return end
    if hum.Health <= 0 then return end

    if hum.Sit or hum.SeatPart then
        pcall(function() hum.Sit = false end)
        local seat = hum.SeatPart
        if seat then
            pcall(function() hum.Jump = true end)
            local weld = seat:FindFirstChild("SeatWeld")
            if weld then pcall(function() weld:Destroy() end) end
            Tour.seatT = (Tour.seatT or 0) + dt
            if Tour.seatT > 2 then
                Tour.seatT = 0
                pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, 5, 0) end)
            end
            return
        end
        Tour.seatT = 0
    end

    if Tour.char ~= char then
        Tour.char, Tour.holdY, Tour.target = char, hrp.Position.Y, nil
        Tour.holdPart, Tour.holdKey = nil, nil
    end
    if not Tour.holdY then Tour.holdY = hrp.Position.Y end

    if Tour.holdPart then
        local part = Tour.holdPart
        local gone = (part.Parent == nil) or (not part:IsDescendantOf(workspace))
        local cur, mx = WrenchDurability(part)
        local known = (cur ~= nil and mx ~= nil)
        local full = known and (cur >= mx - 0.01)
        local now = os.clock()
        local timeout = now > Tour.holdUntil

        if known and not full and not gone and not timeout and not WrenchBusy then
            Tour.RepairHere(part, true)
        end
        Tour.ApplyPose(hrp, hrp.Position.X, Tour.holdY, hrp.Position.Z)

        local unknownDone = (not known) and (not WrenchBusy) and (now > Tour.holdStart + 0.5)
        if gone or full or timeout or unknownDone then
            local key = Tour.holdKey
            if key then
                Tour.doneUntil[key] = now + math.clamp(State.WrenchTourCooldown or 180, 0, 3600)
            end
            local spent = now - (Tour.holdStart or now)
            if timeout and not full and not gone then
                print("[NARAMO] 全场自动维修: " .. tostring(part.Name) .. " 没修满（可能被服务端限制），先跳过")
            elseif full and spent > 1.5 then
                print("[NARAMO] 全场自动维修: " .. tostring(part.Name) .. " 修满（停留 " .. string.format("%.1f", spent) .. " 秒）")
            end
            Tour.holdPart, Tour.holdKey = nil, nil
        end
        return
    end

    if Tour.dwell > 0 then
        Tour.dwell = Tour.dwell - dt
        Tour.ApplyPose(hrp, hrp.Position.X, Tour.holdY, hrp.Position.Z)
        if Tour.dwell <= 0 then Tour.target = nil end
        return
    end

    if not Tour.target then
        Tour.target = Tour.PickNext()
        if not Tour.target then
            Tour.visited = {}
            Tour.Scan()
            Tour.target = Tour.PickNext()
            if not Tour.target then
                Tour.ApplyPose(hrp, hrp.Position.X, Tour.holdY, hrp.Position.Z)
                task.wait(2)
                return
            end
        end
        Tour.legKey, Tour.legDist, Tour.legAt = nil, math.huge, os.clock()
    end

    local t = Tour.target
    if t.part and (t.part.Parent == nil or not t.part:IsDescendantOf(workspace)) then
        Tour.target = nil
        return
    end

    local pos = hrp.Position
    local dx, dz = t.pos.X - pos.X, t.pos.Z - pos.Z
    local dy = t.pos.Y - Tour.holdY
    local hDist = math.sqrt(dx * dx + dz * dz)
    local arrive = math.clamp(State.WrenchTourArrive or 12, 4, 40)
    if t.clean then arrive = math.min(arrive, 5) end
    local vTol = t.clean and 6 or 10
    local speed = math.clamp(State.WrenchTourSpeed or 50, 10, 300)

    if hDist <= arrive and math.abs(dy) <= vTol then
        local key = Tour.Key(t)
        Tour.visited[key] = true
        Tour.target = nil
        if t.clean then
            Tour.CleanHere(t)
            Tour.dwell = 0.6
        elseif t.part then
            Tour.holdPart = t.part
            Tour.holdKey = key
            Tour.holdStart = os.clock()
            Tour.holdUntil = Tour.holdStart + math.clamp(State.WrenchTourHold or 8, 2, 30)
            Tour.RepairHere(t.part)
        else
            Tour.doneUntil[key] = os.clock() + math.clamp(State.WrenchTourCooldown or 180, 0, 3600)
            Tour.dwell = 0.25
        end
        Tour.ApplyPose(hrp, pos.X, Tour.holdY, pos.Z)
        return
    end

    local key = Tour.Key(t)
    if Tour.legKey ~= key then
        Tour.legKey, Tour.legDist, Tour.legAt = key, hDist, os.clock()
    elseif hDist < Tour.legDist - 1 then
        Tour.legDist, Tour.legAt = hDist, os.clock()
    elseif os.clock() - Tour.legAt > 6 then
        Tour.badUntil[key] = os.clock() + 60
        print("[NARAMO] 全场自动维修: 到不了 " .. tostring(t.name) .. "，先跳过 60 秒")
        Tour.target = nil
        return
    end

    local step = speed * dt
    local nx, nz = pos.X, pos.Z
    if hDist > 6 then
        local s = math.min(step, hDist)
        nx = pos.X + (dx / hDist) * s
        nz = pos.Z + (dz / hDist) * s
        Tour.holdY = Tour.holdY + math.clamp(dy, -step * 0.5, step * 0.5)
    else
        Tour.holdY = Tour.holdY + math.clamp(dy, -step, step)
    end

    Tour.ApplyPose(hrp, nx, Tour.holdY, nz)
end

function Tour.Restore()
    if Tour.cleaned then return end
    Tour.cleaned = true
    if IsClosing then return end
    for key, old in pairs(Tour.prev) do
        if State[key] == Tour.setTo[key] and old ~= nil and old ~= Tour.setTo[key] then
            SetControl(key, old)
        end
    end
    Tour.prev, Tour.setTo = {}, {}
end

function Tour.Enable(key, value)
    Tour.prev[key] = State[key]
    Tour.setTo[key] = value
    if State[key] ~= value then SetControl(key, value) end
end

function Tour.Start()
    if Tour.thread then return true end
    if not WrenchRemotes() then
        print("[NARAMO] 全场自动维修: 没找到 RepairSystem 远程，可能跑错游戏了")
        return false
    end
    if not WrenchOnly() then
        print("[NARAMO] 全场自动维修: 手上和背包里都没有扳手，先拿一把再开")
        return false
    end

    Tour.cleaned = false
    Tour.prev, Tour.setTo = {}, {}
    Tour.Enable("Noclip", true)
    Tour.Enable("WrenchAutoRepair", true)
    Tour.Enable("WalkSpeedEnabled", true)
    Tour.Enable("WalkSpeedValue", 50)

    Tour.visited, Tour.badUntil, Tour.doneUntil = {}, {}, {}
    Tour.holdY, Tour.target, Tour.char, Tour.dwell = nil, nil, nil, 0
    Tour.holdPart, Tour.holdKey = nil, nil
    Tour.legKey, Tour.legDist, Tour.legAt = nil, math.huge, 0
    Tour.Scan()
    State.WrenchTour = true
    Tour.halt = false

    Tour.thread = task.spawn(function()
        local last = os.clock()
        while not IsClosing and State.WrenchTour and not Tour.halt do
            local now = os.clock()
            local dt = math.clamp(now - last, 0.001, 0.05)
            last = now
            local ok, err = pcall(Tour.Step, dt)
            if not ok and now - Tour.errAt > 3 then
                Tour.errAt = now
                print("[NARAMO] 全场自动维修: 出错 " .. tostring(err))
            end
            pcall(Tour.MarkCurrent)
            RunService.Heartbeat:Wait()
        end
        Tour.thread = nil
        SetControl("WrenchTour", false)
        if not IsClosing then print("[NARAMO] 全场自动维修: 已停止") end
    end)

    print("[NARAMO] 全场自动维修: 已开启（" .. tostring(#Tour.cache) .. " 个目标，巡航速度 " .. tostring(State.WrenchTourSpeed) .. "）")
    return true
end

function Tour.Stop()
    State.WrenchTour = false
    Tour.halt = true
    if Tour.thread then pcall(task.cancel, Tour.thread); Tour.thread = nil end
    Tour.target, Tour.holdY = nil, nil
    Tour.holdPart, Tour.holdKey = nil, nil
    Tour.ClearMark()
    Tour.Restore()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NARAMO_UI"; ScreenGui.ResetOnSpawn = false; ScreenGui.DisplayOrder = 2147483647
NARAMO_GuiRef = ScreenGui

do
    local TOP_ORDER = 2147483647
    local Top = {
        enabled = true, order = TOP_ORDER, container = nil, applies = 0,
        raised = 0, lastRaise = 0, menuOpen = false,
    }
    NARAMO_TopMost = Top

    function Top.GetContainer()
        local ok, hui = pcall(function() return gethui() end)
        if ok and hui then return hui end
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and cg then return cg end
        return PlayerGui
    end

    function Top.Note(text)
        local now = os.clock()
        if Top.lastNote and now - Top.lastNote < 5 then return end
        Top.lastNote = now
        pcall(function() print("[NARAMO] 悬浮窗置顶: " .. text) end)
    end

    function Top.LowerRivals()
        local gui = NARAMO_GuiRef
        local dst = Top.container
        if not gui or not dst or dst ~= PlayerGui then return 0 end
        local ok, list = pcall(function() return dst:GetDescendants() end)
        if not ok or type(list) ~= "table" then return 0 end
        local fixed, scanned = 0, 0
        for _, obj in ipairs(list) do
            scanned = scanned + 1
            if scanned > 800 or fixed >= 8 then break end
            if obj ~= gui then
                local isGui, order = false, 0
                pcall(function() isGui = obj:IsA("ScreenGui") end)
                if isGui then
                    pcall(function() order = obj.DisplayOrder end)
                    if type(order) == "number" and order >= TOP_ORDER then
                        if pcall(function() obj.DisplayOrder = TOP_ORDER - 1 end) then
                            fixed = fixed + 1
                            Top.Note("同层有界面压在面板上面：" .. tostring(obj.Name)
                                .. "（DisplayOrder=" .. tostring(order) .. "），已降到 " .. tostring(TOP_ORDER - 1))
                        end
                    end
                end
            end
        end
        return fixed
    end

    function Top.Raise(force)
        local gui = NARAMO_GuiRef
        local dst = Top.container
        if not gui or not dst or IsClosing then return false end
        local now = os.clock()
        if not force and now - (Top.lastRaise or 0) < 0.2 then return false end
        local okF, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
        if okF and focused then return false end
        Top.lastRaise = now
        pcall(function() gui.Parent = nil end)
        local ok = pcall(function() gui.Parent = dst end)
        if not ok or gui.Parent ~= dst then
            Top.container = PlayerGui
            pcall(function() gui.Parent = PlayerGui end)
            if gui.Parent ~= PlayerGui then return false end
        end
        Top.raised = (Top.raised or 0) + 1
        return true
    end

    function Top.UseCoreGui()
        local gui = NARAMO_GuiRef
        if not gui or IsClosing then return nil end
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if not (ok and cg) then return nil end
        if gui.Parent == cg then Top.container = cg; return cg end
        if pcall(function() gui.Parent = cg end) and gui.Parent == cg then
            Top.container = cg
            return cg
        end
        return nil
    end

    function Top.MenuKick()
        if IsClosing then return false end
        pcall(Top.UseCoreGui)
        return Top.Raise(true)
    end

    function Top.Apply()
        if not Top.enabled or IsClosing then return false end
        local gui = NARAMO_GuiRef
        if not gui then return false end
        local dst = nil
        if Top.menuOpen then dst = Top.UseCoreGui() end
        if not dst then dst = Top.GetContainer() end
        Top.container = dst
        if gui.DisplayOrder ~= TOP_ORDER then pcall(function() gui.DisplayOrder = TOP_ORDER end) end
        if gui.Parent ~= dst then
            local ok = pcall(function() gui.Parent = dst end)
            if not ok or gui.Parent ~= dst then
                dst = PlayerGui
                Top.container = dst
                if gui.Parent ~= dst then pcall(function() gui.Parent = PlayerGui end) end
            end
        end
        Top.LowerRivals()
        if Top.menuOpen then Top.Raise() end
        Top.applies = (Top.applies or 0) + 1
        return true
    end

    function Top.SyncMenu()
        local open = false
        pcall(function() open = game:GetService("GuiService").MenuIsOpen end)
        local was = Top.menuOpen
        Top.menuOpen = open and true or false
        if Top.menuOpen and not was then
            Top.Note("Roblox 菜单打开了，把面板重新放到最后（容器="
                .. tostring(Top.container and Top.container.Name or "?") .. "）")
            for _, d in ipairs({ 0.05, 0.25, 0.8 }) do
                task.delay(d, function()
                    if IsClosing then return end
                    pcall(Top.MenuKick)
                end)
            end
        elseif was and not Top.menuOpen then
            pcall(Top.Apply)
        end
    end

    function Top.Dump()
        local lines = {}
        local function Put(text) lines[#lines + 1] = tostring(text) end
        local gui = NARAMO_GuiRef
        Put("容器=" .. tostring(Top.container and Top.container.Name or "?")
            .. " | 面板DisplayOrder=" .. tostring(gui and gui.DisplayOrder)
            .. " | 菜单打开=" .. tostring(Top.menuOpen)
            .. " | 重挂次数=" .. tostring(Top.raised)
            .. " | Apply次数=" .. tostring(Top.applies))
        local function Scan(root)
            if not root then return end
            local ok, list = pcall(function() return root:GetDescendants() end)
            if not ok or type(list) ~= "table" then return end
            local n = 0
            for _, obj in ipairs(list) do
                n = n + 1
                if n > 400 then break end
                local isGui, order, enabled = false, 0, true
                pcall(function() isGui = obj:IsA("ScreenGui") end)
                if isGui then
                    pcall(function() order = obj.DisplayOrder; enabled = obj.Enabled end)
                    Put("  " .. tostring(root.Name) .. " / " .. tostring(obj.Name)
                        .. " | DisplayOrder=" .. tostring(order) .. " | Enabled=" .. tostring(enabled))
                end
            end
        end
        Scan(PlayerGui)
        pcall(function() Scan(game:GetService("CoreGui")) end)
        pcall(function() print("[NARAMO] 置顶自检:\n" .. table.concat(lines, "\n")) end)
        return lines
    end

    pcall(function()
        Track(game:GetService("GuiService"):GetPropertyChangedSignal("MenuIsOpen"):Connect(Top.SyncMenu))
    end)

    Track(PlayerGui.ChildAdded:Connect(function(obj)
        if IsClosing or obj == NARAMO_GuiRef then return end
        if Top.lastChildAt and os.clock() - Top.lastChildAt < 0.4 then return end
        Top.lastChildAt = os.clock()
        task.delay(0.15, function()
            if IsClosing then return end
            pcall(Top.Apply)
        end)
        task.delay(0.7, function()
            if IsClosing then return end
            pcall(Top.Apply)
        end)
    end))

    Top.thread = TrackThread(task.spawn(function()
        while not IsClosing do
            task.wait(1)
            if IsClosing then break end
            pcall(Top.Apply)
        end
    end))

    if Top.Apply() then
        pcall(function()
            print("[NARAMO] 悬浮窗置顶: 容器=" .. tostring(ScreenGui.Parent and ScreenGui.Parent.Name or "?")
                .. " | DisplayOrder=" .. tostring(ScreenGui.DisplayOrder))
        end)
    end
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 600, 0, 400); MainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30); MainFrame.BorderSizePixel = 0; MainFrame.Active = true; MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

do
    local BASE_W, BASE_H = 600, 400
    local MARGIN = 16
    local MIN_SCALE = 0.35
    local MainScale = Instance.new("UIScale")
    MainScale.Scale = 1; MainScale.Parent = MainFrame

    NARAMO_UIMoved = false

    function NARAMO_ApplyUIScale()
        if IsClosing then return end
        local cam = workspace.CurrentCamera
        local vp
        if cam then pcall(function() vp = cam.ViewportSize end) end
        if not vp or vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1280, 720) end

        local availW = math.max(vp.X - MARGIN * 2, 160)
        local availH = math.max(vp.Y - MARGIN * 2, 120)
        local s = math.min(1, availW / BASE_W, availH / BASE_H)
        s = math.max(s, MIN_SCALE)
        s = math.floor(s * 100) / 100
        if math.abs(MainScale.Scale - s) > 0.001 then MainScale.Scale = s end

        local w, h = BASE_W * s, BASE_H * s
        if not NARAMO_UIMoved then
            MainFrame.Position = UDim2.new(0, math.floor((vp.X - w) / 2), 0, math.floor((vp.Y - h) / 2))
        else
            local x = MainFrame.Position.X.Offset
            local y = MainFrame.Position.Y.Offset
            local maxX = math.max(vp.X - w, 0)
            local maxY = math.max(vp.Y - h, 0)
            if x > maxX then x = maxX end
            if y > maxY then y = maxY end
            if x < -(w - 80) then x = -(w - 80) end
            if y < 0 then y = 0 end
            MainFrame.Position = UDim2.new(0, math.floor(x), 0, math.floor(y))
        end
    end

    NARAMO_ApplyUIScale()

    pcall(function()
        Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            pcall(NARAMO_ApplyUIScale)
        end))
    end)
    TrackThread(task.spawn(function()
        while not IsClosing do
            pcall(NARAMO_ApplyUIScale)
            task.wait(1)
        end
    end))
end

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36); TitleBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22); TitleBar.BorderSizePixel = 0; TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -80, 1, 0); TitleText.Position = UDim2.new(0, 12, 0, 0); TitleText.BackgroundTransparency = 1
TitleText.Text = "NARAMO 终极版"; TitleText.TextColor3 = Color3.fromRGB(230, 230, 240); TitleText.Font = Enum.Font.GothamBold; TitleText.TextSize = 16
TitleText.TextXAlignment = Enum.TextXAlignment.Left; TitleText.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28); CloseBtn.Position = UDim2.new(1, -34, 0, 4); CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50); CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"; CloseBtn.TextColor3 = Color3.new(1, 1, 1); CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 18; CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local MiniBtn = Instance.new("TextButton")
MiniBtn.Size = UDim2.new(0, 28, 0, 28); MiniBtn.Position = UDim2.new(1, -66, 0, 4); MiniBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 120); MiniBtn.BorderSizePixel = 0
MiniBtn.Text = "－"; MiniBtn.TextColor3 = Color3.new(1, 1, 1); MiniBtn.Font = Enum.Font.GothamBold; MiniBtn.TextSize = 16; MiniBtn.Parent = TitleBar
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(0, 6)

NARAMO_MobileVehicleGui = nil

NARAMO_SelfFreeze = { active = false, conn = nil, charConn = nil, saved = nil }

function NARAMO_SelfFreeze.Set(on)
    if on == NARAMO_SelfFreeze.active then return true end
    if on then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then
            print("[NARAMO] 卡死自己: 当前没有角色")
            return false
        end
        local saved = {
            parts = {},
            walk = hum.WalkSpeed,
            jump = hum.JumpPower,
            jumpHeight = hum.JumpHeight,
            platform = hum.PlatformStand,
        }
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                saved.parts[part] = part.Anchored
                pcall(function() part.Anchored = true end)
            end
        end
        pcall(function()
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hum.JumpHeight = 0
            hum.PlatformStand = true
        end)
        local cam = workspace.CurrentCamera
        if cam then
            saved.camType = cam.CameraType
            saved.camCFrame = cam.CFrame
            pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        end
        NARAMO_SelfFreeze.saved = saved
        NARAMO_SelfFreeze.active = true
        NARAMO_SelfFreeze.conn = Track(RunService.RenderStepped:Connect(function()
            if not NARAMO_SelfFreeze.active then return end
            local camera = workspace.CurrentCamera
            if camera and saved.camCFrame then
                pcall(function() camera.CFrame = saved.camCFrame end)
            end
        end))
        NARAMO_SelfFreeze.charConn = Track(LocalPlayer.CharacterAdded:Connect(function()
            task.wait(0.4)
            if NARAMO_SelfFreeze.active then NARAMO_SelfFreeze.Set(false) end
        end))
        print("[NARAMO] 卡死自己: 已冻结角色 / 相机 / 输入移动；再点一次恢复（也可以重生）")
        if NARAMO_FreezeBtn then NARAMO_FreezeBtn.Text = "解除卡死自己" end
        return true
    end

    local saved = NARAMO_SelfFreeze.saved
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if saved and char then
        for part, anchored in pairs(saved.parts) do
            if part and part.Parent then pcall(function() part.Anchored = anchored end) end
        end
        if hum then
            pcall(function()
                hum.WalkSpeed = saved.walk or 16
                hum.JumpPower = saved.jump or 50
                hum.JumpHeight = saved.jumpHeight or 7.2
                hum.PlatformStand = saved.platform or false
            end)
        end
    end
    local cam = workspace.CurrentCamera
    if cam and saved then
        if saved.camType then pcall(function() cam.CameraType = saved.camType end) end
        if saved.camCFrame then pcall(function() cam.CFrame = saved.camCFrame end) end
    end
    if NARAMO_SelfFreeze.conn then pcall(function() NARAMO_SelfFreeze.conn:Disconnect() end); NARAMO_SelfFreeze.conn = nil end
    if NARAMO_SelfFreeze.charConn then pcall(function() NARAMO_SelfFreeze.charConn:Disconnect() end); NARAMO_SelfFreeze.charConn = nil end
    NARAMO_SelfFreeze.active = false
    NARAMO_SelfFreeze.saved = nil
    print("[NARAMO] 卡死自己: 已恢复")
    if NARAMO_FreezeBtn then NARAMO_FreezeBtn.Text = "一键卡死自己 (再点恢复)" end
    return true
end

local function CleanupAndClose()
    if IsClosing then return end
    IsClosing = true

    for _, key in ipairs({ "InfJump", "Noclip", "FullBright", "UnlockChat", "UnlockFPS",
                          "ESPEnabled", "AimbotEnabled", "NPCESPEnabled", "NPCAimEnabled",
                          "WalkSpeedEnabled", "InfiniteAmmo", "InfiniteReserveAmmo", "AntiIdle", "NameHide", "OwnAvatar",
                          "InstantInteract", "WrenchRepair", "WrenchAutoRepair", "SkyWalk",
                          "VehiclePushEnabled", "VehicleTurnEnabled", "VehiclePushMobile", "VehicleTurnMobile", "VehicleHoverEnabled", "VehicleAmmo", "WrenchTour",
                          "SilentAim", "AutoFire", "MopAuto", "GlassAuto", "WrenchTourMop", "WrenchTourGlass" }) do
        SetControl(key, false)
    end
    pcall(function() Silent.Uninstall() end)
    pcall(function() NARAMO_SelfFreeze.Set(false) end)
    if NARAMO_MobileVehicleGui then pcall(function() NARAMO_MobileVehicleGui:Destroy() end); NARAMO_MobileVehicleGui = nil end
    SetControl("AutoCheck", false)
    if AutoCheckThread then pcall(task.cancel, AutoCheckThread); AutoCheckThread = nil end

    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end)

    if NARAMO_NameHide then pcall(NARAMO_NameHide.Restore) end

    RestoreAmmoTable()
    RestoreLighting()

    if ClearAllESP then ClearAllESP() end
    if ClearAllNPCESP then ClearAllNPCESP() end
    if FOVCircle then pcall(function() FOVCircle:Remove() end) end
    if LockText then pcall(function() LockText:Remove() end) end

    for i = #Connections, 1, -1 do
        pcall(function() Connections[i]:Disconnect() end)
    end
    table.clear(Connections)

    for i = #Threads, 1, -1 do
        pcall(function() task.cancel(Threads[i]) end)
    end
    table.clear(Threads)

    ResetState()
    pcall(function() ESPFolder:Destroy() end)
    ScreenGui:Destroy()
    print("[NARAMO] 已卸载：连接 / 线程 / Drawing 已全部清理")
end
CloseBtn.MouseButton1Click:Connect(CleanupAndClose)

local MiniFrame = Instance.new("Frame")
MiniFrame.Size = UDim2.new(0, 118, 0, 32); MiniFrame.Position = UDim2.new(0.5, -59, 0, 24)
MiniFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40); MiniFrame.BorderSizePixel = 0
MiniFrame.Active = true; MiniFrame.Visible = false; MiniFrame.Parent = ScreenGui
Instance.new("UICorner", MiniFrame).CornerRadius = UDim.new(0, 16)

local MiniLabel = Instance.new("TextLabel")
MiniLabel.Size = UDim2.new(1, 0, 1, 0); MiniLabel.BackgroundTransparency = 1
MiniLabel.Text = "NARAMO"; MiniLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
MiniLabel.Font = Enum.Font.GothamBold; MiniLabel.TextSize = 13; MiniLabel.Parent = MiniFrame

local miniDragging, miniMoved, miniStartPos, miniStartInput = false, false, nil, nil
MiniFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = true; miniMoved = false
        miniStartPos = MiniFrame.Position
        miniStartInput = input.Position
    end
end)
MiniFrame.InputChanged:Connect(function(input)
    if miniDragging and miniStartInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - miniStartInput
        if delta.Magnitude > 4 then miniMoved = true end
        MiniFrame.Position = UDim2.new(miniStartPos.X.Scale, miniStartPos.X.Offset + delta.X,
                                       miniStartPos.Y.Scale, miniStartPos.Y.Offset + delta.Y)
    end
end)
MiniFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = false
        if not miniMoved then
            MiniFrame.Visible = false
            MainFrame.Visible = true
        end
    end
end)

MiniBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MiniFrame.Visible = true
end)

local function MakeMobileAimButton(label, yPos, stateKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 120, 0, 44)
    btn.Position = UDim2.new(1, -132, 0.5, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.Text = label .. ": 关"
    btn.TextColor3 = Color3.fromRGB(225, 225, 235)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Visible = false
    btn.Parent = ScreenGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    btn.MouseButton1Click:Connect(function()
        State[stateKey] = not State[stateKey]
        btn.Text = label .. (State[stateKey] and ": 开" or ": 关")
        btn.BackgroundColor3 = State[stateKey] and Color3.fromRGB(180, 60, 60) or Color3.fromRGB(45, 45, 55)
    end)
    return btn
end

local MobileAimBtn = MakeMobileAimButton("自瞄", 40, "AimMobileActive")
local MobileNpcAimBtn = MakeMobileAimButton("僵尸自瞄", 94, "NpcAimMobileActive")

local dragging, dragStart, startPos
local dragConn = nil
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
        if dragConn then dragConn:Disconnect(); dragConn = nil end
        dragConn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if dragConn then dragConn:Disconnect(); dragConn = nil end
                pcall(NARAMO_ApplyUIScale)
            end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 2 or math.abs(delta.Y) > 2 then NARAMO_UIMoved = true end
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 120, 1, -36); Sidebar.Position = UDim2.new(0, 0, 0, 36); Sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 26); Sidebar.BorderSizePixel = 0; Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", Sidebar).Padding = UDim.new(0, 4)
do
    local pad = Instance.new("UIPadding", Sidebar)
    pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 4)
end
Sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
Sidebar.ScrollingEnabled = true
Sidebar.ScrollBarThickness = 4
Sidebar.ScrollBarImageColor3 = Color3.fromRGB(95, 115, 155)
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ElasticBehavior = Enum.ElasticBehavior.Never

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -130, 1, -46); ContentArea.Position = UDim2.new(0, 125, 0, 41); ContentArea.BackgroundColor3 = Color3.fromRGB(30, 30, 38); ContentArea.BorderSizePixel = 0; ContentArea.Parent = MainFrame
Instance.new("UICorner", ContentArea).CornerRadius = UDim.new(0, 8)

local currentPage = nil
local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1; page.BorderSizePixel = 0
    page.ScrollBarThickness = 4; page.Visible = false; page.Parent = ContentArea
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Instance.new("UIListLayout", page).Padding = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", page); pad.PaddingTop = UDim.new(0, 10); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35); btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50); btn.BorderSizePixel = 0
    btn.Text = name; btn.TextColor3 = Color3.fromRGB(200, 200, 200); btn.Font = Enum.Font.GothamBold; btn.TextSize = 14
    btn.Parent = Sidebar; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for _, child in ipairs(ContentArea:GetChildren()) do if child:IsA("ScrollingFrame") then child.Visible = false end end
        for _, child in ipairs(Sidebar:GetChildren()) do if child:IsA("TextButton") then child.BackgroundColor3 = Color3.fromRGB(40, 40, 50) end end
        page.Visible = true; btn.BackgroundColor3 = Color3.fromRGB(60, 90, 160)
    end)
    if not currentPage then currentPage = page; btn.BackgroundColor3 = Color3.fromRGB(60, 90, 160); page.Visible = true end
    return page
end

local function CreateToggle(parent, text, key, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50); btn.BorderSizePixel = 0
    btn.Text = "  " .. text; btn.TextColor3 = Color3.fromRGB(220, 220, 220); btn.Font = Enum.Font.Gotham; btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left; btn.Parent = parent; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local state = default and true or false
    local function refresh(fireCallback)
        btn.BackgroundColor3 = state and Color3.fromRGB(60, 90, 160) or Color3.fromRGB(40, 40, 50)
        if fireCallback and callback then callback(state) end
    end
    btn.MouseButton1Click:Connect(function()
        if IsClosing then return end
        state = not state
        refresh(true)
    end)
    if key then UIControls[key] = function(v) state = v and true or false; refresh(true) end end
    refresh(true)
    return btn
end

local function CreateButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = Color3.fromRGB(50, 110, 70); btn.BorderSizePixel = 0
    btn.Text = text; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 13
    btn.Parent = parent; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function CreateInput(parent, placeholder, callback)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 34); box.BackgroundColor3 = Color3.fromRGB(20, 20, 25); box.BorderSizePixel = 0
    box.PlaceholderText = placeholder; box.Text = ""; box.TextColor3 = Color3.new(1,1,1); box.Font = Enum.Font.Gotham; box.TextSize = 13
    box.Parent = parent; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    box.FocusLost:Connect(function() if callback then callback(box.Text) end end)
    return box
end

local function CreateSlider(parent, text, key, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 45); frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45); frame.BorderSizePixel = 0
    frame.Parent = parent; Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel"); label.Size = UDim2.new(1, -20, 0, 20); label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1; label.Text = text .. ": " .. tostring(default); label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham; label.TextSize = 13; label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(1, -20, 0, 6); bar.Position = UDim2.new(0, 10, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(20, 20, 25); bar.BorderSizePixel = 0; bar.Parent = frame
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 3)
    local fill = Instance.new("Frame"); fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(60, 90, 160); fill.BorderSizePixel = 0; fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    local sliderBtn = Instance.new("TextButton"); sliderBtn.Size = UDim2.new(1, 0, 1, 0); sliderBtn.BackgroundTransparency = 1; sliderBtn.Text = ""; sliderBtn.Parent = bar
    local val = default
    local function setValue(v, fireCallback)
        v = math.clamp(tonumber(v) or val, min, max)
        val = math.floor(v + 0.5)
        local percent = (max > min) and math.clamp((val - min) / (max - min), 0, 1) or 0
        fill.Size = UDim2.new(percent, 0, 1, 0)
        label.Text = text .. ": " .. tostring(val)
        if fireCallback and callback then callback(val) end
    end
    sliderBtn.MouseButton1Down:Connect(function()
        if IsClosing then return end
        local draggingSlider = true
        local function updateSlider(input)
            local percent = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            setValue(min + (max - min) * percent, true)
        end
        local conn, conn2
        conn = UserInputService.InputChanged:Connect(function(input) if draggingSlider then updateSlider(input) end end)
        conn2 = UserInputService.InputEnded:Connect(function()
            draggingSlider = false
            if conn then conn:Disconnect() end
            if conn2 then conn2:Disconnect() end
        end)
    end)
    if key then
        UIControls[key] = function(v)
            if type(v) ~= "number" then v = tonumber(v) end
            if type(v) ~= "number" then return end
            setValue(v, true)
        end
    end
    return frame
end

do
local IntroPage = CreatePage("简介")

local function CreateIntroLabel(parent, text, color, bold)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = color
    lbl.Text = text
    lbl.Parent = parent
    return lbl
end

CreateIntroLabel(IntroPage, "NARAMO 终极版", Color3.fromRGB(235, 235, 245), true)
CreateIntroLabel(IntroPage, "版本：" .. SCRIPT_VERSION, Color3.fromRGB(150, 150, 165), false)
CreateIntroLabel(IntroPage,
    "本脚本仅供学习交流，请勿在任何公共服务器使用，这会影响到其他人的体验。",
    Color3.fromRGB(255, 120, 110), true)
CreateIntroLabel(IntroPage,
    "功能都在左边其它分支里；开关式的按钮点一下切换开/关，点按式的按钮点一下只执行一次。",
    Color3.fromRGB(170, 170, 185), false)
CreateIntroLabel(IntroPage,
    "面板会按屏幕大小自动等比缩放：小屏手机 / 竖屏上整块面板都能完整显示；"
        .. "左边分支列表放不下时可以上下滑动，内容页本身也能滑。",
    Color3.fromRGB(150, 165, 190), false)

local function CopyText(text)
    local fns = {}
    if type(setclipboard) == "function" then table.insert(fns, setclipboard) end
    if type(toclipboard) == "function" then table.insert(fns, toclipboard) end
    if type(set_clipboard) == "function" then table.insert(fns, set_clipboard) end
    local okG, g = pcall(function() return _G end)
    if okG and type(g) == "table" then
        for _, name in ipairs({ "setclipboard", "toclipboard", "set_clipboard", "copy_to_clipboard" }) do
            local okF, fn = pcall(function() return g[name] end)
            if okF and type(fn) == "function" then table.insert(fns, fn) end
        end
    end
    for _, fn in ipairs(fns) do
        if pcall(fn, text) then return true end
    end
    return false
end

local QQ_GROUP = "313217509"
CreateIntroLabel(IntroPage, "QQ 交流群：" .. QQ_GROUP, Color3.fromRGB(200, 200, 215), false)

local copyBtn
copyBtn = CreateButton(IntroPage, "点击复制QQ交流群群号", function()
    if CopyText(QQ_GROUP) then
        copyBtn.Text = "已复制：" .. QQ_GROUP
        print("[NARAMO] QQ 交流群群号已复制: " .. QQ_GROUP)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "QQ 交流群",
                Text = "群号 " .. QQ_GROUP .. " 已复制到剪贴板",
                Duration = 3,
            })
        end)
    else
        copyBtn.Text = "执行器不支持剪贴板，群号：" .. QQ_GROUP
        print("[NARAMO] 当前执行器没有剪贴板 API，群号: " .. QQ_GROUP)
    end
    task.delay(2, function()
        if copyBtn and copyBtn.Parent then copyBtn.Text = "点击复制QQ交流群群号" end
    end)
end)

CreateIntroLabel(IntroPage,
    "什么你是 RO？有一个 RO 专属脚本，里面主要是快捷查看设施状况和快捷远程切换开关，感兴趣请按下面的按钮加载。",
    Color3.fromRGB(120, 180, 235), false)

local roBtn
roBtn = CreateButton(IntroPage, "加载 NARAMO-RO 脚本", function()
    roBtn.Text = "正在加载 RO 脚本……"
    local RO_URL = "https://raw.githubusercontent.com/QAQmiao-601459153/roblox-scripts/refs/heads/main/naramo-ro.lua"
    local ok, err = pcall(function()
        local body = nil
        pcall(function() body = game:HttpGet(RO_URL) end)
        if type(body) ~= "string" or body == "" then
            local req = nil
            pcall(function() req = (syn and syn.request) or (http and http.request) or http_request end)
            if type(req) == "function" then
                pcall(function()
                    local res = req({ Url = RO_URL, Method = "GET" })
                    if type(res) == "table" and type(res.Body) == "string" then body = res.Body end
                end)
            end
        end
        if type(body) ~= "string" or body == "" then
            error("下载失败（执行器没有可用的 HttpGet / request）", 0)
        end
        local fn = loadstring(body)
        if type(fn) ~= "function" then error("loadstring 失败（返回 nil）", 0) end
        fn()
    end)
    if ok then
        roBtn.Text = "RO 脚本已加载"
        print("[NARAMO] NARAMO-RO 已加载")
    else
        roBtn.Text = "RO 脚本加载失败（看控制台）"
        print("[NARAMO] RO 脚本加载失败: " .. tostring(err))
    end
    task.delay(3, function()
        if roBtn and roBtn.Parent then roBtn.Text = "加载 NARAMO-RO 脚本" end
    end)
end)
end

local MainPage = CreatePage("主要")
CreateToggle(MainPage, "无限跳", "InfJump", State.InfJump, function(v) State.InfJump = v end)
CreateToggle(MainPage, "穿墙", "Noclip", State.Noclip, function(v)
    local prev = State.Noclip
    State.Noclip = v
    if not v and prev and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then pcall(function() part.CanCollide = true end) end
        end
    end
end)
CreateToggle(MainPage, "踏空行走 (空中铺隐形平台)", "SkyWalk", State.SkyWalk, function(v) SkyWalk.Set(v) end)
CreateToggle(MainPage, "即时互动 (提示秒触发 / 点击距离 500)", "InstantInteract", State.InstantInteract, function(v)
    State.InstantInteract = v
    if v then
        ScanInstantInteract()
        local n = 0
        for _ in pairs(InteractBackup) do n = n + 1 end
        print("[NARAMO] 即时互动: 已开启，接管 " .. tostring(n) .. " 个交互点")
    else
        local n = RestoreInstantInteract()
        if n > 0 then print("[NARAMO] 即时互动: 已关闭，还原 " .. tostring(n) .. " 个交互点") end
    end
end)
CreateToggle(MainPage, "PM秒互动（维修 / 拖地 / 擦玻璃）", "WrenchRepair", State.WrenchRepair, function(v)
    State.WrenchRepair = v
    if v then WrenchStartLoop() end
end)
CreateToggle(MainPage, "PM 靠近自动维修", "WrenchAutoRepair", State.WrenchAutoRepair, function(v)
    State.WrenchAutoRepair = v
    if v then WrenchStartLoop() end
end)
CreateSlider(MainPage, "自动维修距离 (studs)", "WrenchAutoDist", 5, 60, State.WrenchAutoDist, function(v)
    State.WrenchAutoDist = v
end)
CreateSlider(MainPage, "自动维修·同一设备冷却 (毫秒, 0=不冷却)", "WrenchAutoCooldownMs", 0, 5000, State.WrenchAutoCooldownMs,
    function(v) State.WrenchAutoCooldownMs = v end)
CreateSlider(MainPage, "自动维修·扫描间隔 (毫秒, 0=每帧)", "WrenchAutoTickMs", 0, 500, State.WrenchAutoTickMs,
    function(v) State.WrenchAutoTickMs = v end)
CreateToggle(MainPage, "PM靠近自动拖地", "MopAuto", State.MopAuto, function(v)
    State.MopAuto = v
    if v then Clean.StartLoop() end
end)
CreateSlider(MainPage, "自动拖地距离 (studs, 游戏只允许 8 内)", "MopDist", 3, 20, State.MopDist, function(v)
    State.MopDist = v
end)
CreateToggle(MainPage, "PM靠近自动擦玻璃", "GlassAuto", State.GlassAuto, function(v)
    State.GlassAuto = v
    if v then Clean.StartLoop() end
end)
CreateSlider(MainPage, "自动擦玻璃距离 (studs, 游戏只允许 8 内)", "GlassDist", 3, 20, State.GlassDist, function(v)
    State.GlassDist = v
end)
CreateSlider(MainPage, "自动清洁·同一目标冷却 (毫秒, 最少 400)", "CleanCooldownMs", 400, 5000, State.CleanCooldownMs,
    function(v) State.CleanCooldownMs = v end)
CreateToggle(MainPage, "PM全场自动维修", "WrenchTour", State.WrenchTour, function(v)
    if v then
        if not Tour.Start() then SetControl("WrenchTour", false) end
    else
        Tour.Stop()
    end
end)
CreateToggle(MainPage, "PM全场维修·同时拖地", "WrenchTourMop", State.WrenchTourMop, function(v)
    State.WrenchTourMop = v
    if State.WrenchTour then Tour.Scan() end
    if v and not Clean.Tool("mop") then
        print("[NARAMO] 同时拖地：背包和手上都没有拖把（Mop），飞过去也清不了")
    end
end)
CreateToggle(MainPage, "PM全场维修·同时擦玻璃", "WrenchTourGlass", State.WrenchTourGlass, function(v)
    State.WrenchTourGlass = v
    if State.WrenchTour then Tour.Scan() end
    if v and not Clean.Tool("glass") then
        print("[NARAMO] 同时擦玻璃：背包和手上都没有毛巾（Towel），飞过去也清不了")
    end
end)
CreateSlider(MainPage, "全场巡回速度 (studs/s)", "WrenchTourSpeed", 20, 150, State.WrenchTourSpeed, function(v)
    State.WrenchTourSpeed = v
end)
CreateSlider(MainPage, "到点判定距离 (studs)", "WrenchTourArrive", 6, 40, State.WrenchTourArrive, function(v)
    State.WrenchTourArrive = v
end)
CreateSlider(MainPage, "重复维修冷却 (秒)", "WrenchTourCooldown", 30, 600, State.WrenchTourCooldown, function(v)
    State.WrenchTourCooldown = v
end)
CreateSlider(MainPage, "耐久高于此值不修 (%)", "WrenchSkipAbove", 50, 100, State.WrenchSkipAbove, function(v)
    State.WrenchSkipAbove = v
end)
CreateSlider(MainPage, "单台最多停留 (秒)", "WrenchTourHold", 2, 30, State.WrenchTourHold, function(v)
    State.WrenchTourHold = v
end)
CreateToggle(MainPage, "标记当前维修目标 (高亮+圆点)", "WrenchTourMark", State.WrenchTourMark, function(v)
    State.WrenchTourMark = v
end)
CreateToggle(MainPage, "全亮", "FullBright", State.FullBright, function(v)
    State.FullBright = v
    if v then
        Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6; Lighting.Ambient = Color3.new(1,1,1)
    else
        RestoreLighting()
    end
end)
CreateToggle(MainPage, "解锁聊天框", "UnlockChat", State.UnlockChat, function(v)
    local want = v or ChatBackup
    pcall(function()
        game:GetService("TextChatService").ChatWindowConfiguration.Enabled = want
        game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, want)
    end)
end)
CreateToggle(MainPage, "解锁 FPS", "UnlockFPS", State.UnlockFPS, function(v) if setfpscap then pcall(setfpscap, v and 9999 or 60) end end)

CreateToggle(MainPage, "开启移速修改", "WalkSpeedEnabled", State.WalkSpeedEnabled, function(v)
    local prev = State.WalkSpeedEnabled
    State.WalkSpeedEnabled = v
    if not v and prev and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)
CreateSlider(MainPage, "移动速度 (建议<50)", "WalkSpeedValue", 16, 150, State.WalkSpeedValue, function(v)
    State.WalkSpeedValue = v
    if State.WalkSpeedEnabled and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
end)

CreateToggle(MainPage, "无限子弹 (枪膛+备弹=9999)", "InfiniteAmmo", State.InfiniteAmmo, function(v)
    if v and State.InfiniteReserveAmmo then SetControl("InfiniteReserveAmmo", false) end
    State.InfiniteAmmo = v
    if v then
        RestoreAmmoTable()
        UpdateAmmoTable(true)
        LockAllAmmo("full")
        RefreshAmmoInstances()
        AmmoNextScan = os.clock() + 10
        print("[NARAMO] 无限子弹: " .. AmmoStatusText())
    else
        RestoreAmmoTable()
        print("[NARAMO] 无限子弹: 已关闭并还原原值")
    end
end)
CreateToggle(MainPage, "无限备弹 (只写备弹=9999,枪膛不动)", "InfiniteReserveAmmo", State.InfiniteReserveAmmo, function(v)
    if v and State.InfiniteAmmo then SetControl("InfiniteAmmo", false) end
    State.InfiniteReserveAmmo = v
    if v then
        RestoreAmmoTable()
        UpdateAmmoTable(true)
        LockAllAmmo("reserve")
        RefreshAmmoInstances()
        AmmoNextScan = os.clock() + 10
        print("[NARAMO] 无限备弹: " .. AmmoStatusText())
    else
        RestoreAmmoTable()
        print("[NARAMO] 无限备弹: 已关闭并还原原值")
    end
end)
CreateToggle(MainPage, "弹药兼容模式(只轮询,不动元表)", "AmmoPollOnly", State.AmmoPollOnly, function(v)
    State.AmmoPollOnly = v
    local mode = AmmoMode()
    if mode then
        RestoreAmmoTable()
        UpdateAmmoTable(true)
        LockAllAmmo(mode)
        AmmoNextScan = os.clock() + 10
        print("[NARAMO] 弹药模式: " .. (v and "轮询写回" or "元表锁定") .. " | " .. AmmoStatusText())
    end
end)

do
    local IdleConn = nil

    local function IdlePulse()
        local cam = workspace.CurrentCamera
        local okVu, vu = pcall(function() return game:GetService("VirtualUser") end)
        if okVu and vu and cam then
            local ok = pcall(function()
                vu:Button2Down(Vector2.new(0, 0), cam.CFrame)
                task.wait(1)
                vu:Button2Up(Vector2.new(0, 0), cam.CFrame)
            end)
            if ok then return true, "VirtualUser 右键" end
        end

        local okFn, fn = pcall(function() return mouse1click end)
        if okFn and type(fn) == "function" then
            if pcall(fn) then return true, "mouse1click" end
        end

        local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
        if okVim and vim then
            local vp = Vector2.new(1920, 1080)
            pcall(function() vp = cam.ViewportSize end)
            local x, y = 10, math.max(10, math.floor(vp.Y) - 20)
            local ok = pcall(function()
                vim:SendMouseMoveEvent(x, y, game)
                vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
                task.wait(0.05)
                vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
            end)
            if ok then return true, "VirtualInputManager" end
        end
        return false, nil
    end

    local function EnsureIdleConn()
        if IdleConn then return end
        local ok, conn = pcall(function()
            return LocalPlayer.Idled:Connect(function()
                if IsClosing or not State.AntiIdle then return end
                local okPulse, how = IdlePulse()
                if okPulse then
                    print("[NARAMO] 反挂机: 服务器判定闲置，已模拟右键（" .. tostring(how) .. "）")
                else
                    print("[NARAMO] 反挂机: 闲置了，但模拟右键 / 点击失败")
                end
            end)
        end)
        if ok and conn then IdleConn = Track(conn) end
    end

    CreateToggle(MainPage, "反挂机 (闲置时模拟右键·xk 逻辑)", "AntiIdle", State.AntiIdle, function(v)
        State.AntiIdle = v
        if v then
            EnsureIdleConn()
            print("[NARAMO] 反挂机: 已开启（服务器判定闲置时才模拟一次右键，不再定时点鼠标）")
        else
            local was = IdleConn ~= nil
            if IdleConn then pcall(function() IdleConn:Disconnect() end); IdleConn = nil end
            if was then print("[NARAMO] 反挂机: 已关闭") end
        end
    end)
end


CreateToggle(MainPage, "客户端名字伪装", "NameHide", State.NameHide, function(v)
    State.NameHide = v
    if NARAMO_NameHide and NARAMO_NameHide.SetEnabled then
        NARAMO_NameHide.SetEnabled(v)
    end
end)

CreateToggle(MainPage, "使用自己装扮(仅自己客户端)", "OwnAvatar", State.OwnAvatar, function(v)
    State.OwnAvatar = v
    if NARAMO_OwnAvatar and NARAMO_OwnAvatar.SetEnabled then
        NARAMO_OwnAvatar.SetEnabled(v)
    end
end)

CreateButton(MainPage, "一键封禁自己 (娱乐)", function()
    local message = "Exploiring.Appeal in the Naramo community server."
    print("[NARAMO] 一键封禁自己: 正在断开连接…")
    local ok, err = pcall(function() LocalPlayer:Kick(message) end)
    if not ok then
        print("[NARAMO] Kick 调用失败: " .. tostring(err))
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "一键封禁自己",
                Text = "这个执行器不允许客户端 Kick 自己",
                Duration = 5,
            })
        end)
    end
end)

NARAMO_FreezeBtn = CreateButton(MainPage, "一键卡死自己 (再点恢复)", function()
    NARAMO_SelfFreeze.Set(not NARAMO_SelfFreeze.active)
    if NARAMO_FreezeBtn then
        NARAMO_FreezeBtn.Text = NARAMO_SelfFreeze.active and "解除卡死自己" or "一键卡死自己 (再点恢复)"
    end
end)

CreateButton(MainPage, "一键杀死自己", function()
    if AdminGuard and type(AdminGuard.Reset) == "function" then
        AdminGuard.Reset("一键杀死自己")
        return
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if char then pcall(function() char:BreakJoints() end) end
    if hum then pcall(function() hum.Health = 0 end) end
    print("[NARAMO] 一键杀死自己: 已触发")
end)

local DrawPage = CreatePage("绘制")
CreateToggle(DrawPage, "开启绘制", "ESPEnabled", State.ESPEnabled, function(v) State.ESPEnabled = v end)
CreateToggle(DrawPage, "高亮透视", "ESPHighlight", State.ESPHighlight, function(v) State.ESPHighlight = v end)
CreateToggle(DrawPage, "方框", "ESPBox", State.ESPBox, function(v) State.ESPBox = v end)
CreateToggle(DrawPage, "名字", "ESPName", State.ESPName, function(v) State.ESPName = v end)
CreateToggle(DrawPage, "血量", "ESPHealth", State.ESPHealth, function(v) State.ESPHealth = v end)
CreateToggle(DrawPage, "距离", "ESPDistance", State.ESPDistance, function(v) State.ESPDistance = v end)
CreateToggle(DrawPage, "天线", "ESPTracer", State.ESPTracer, function(v) State.ESPTracer = v end)
CreateToggle(DrawPage, "绘制队友", "ESPTeammates", State.ESPTeammates, function(v) State.ESPTeammates = v end)
CreateSlider(DrawPage, "最远绘制距离 (studs)", "ESPMaxDist", 100, 5000, State.ESPMaxDist, function(v) State.ESPMaxDist = v end)
CreateButton(DrawPage, "切换颜色", function() State.ESPColorIdx = (State.ESPColorIdx % #Colors) + 1 end)

local AimbotPage = CreatePage("自瞄")
CreateToggle(AimbotPage, "开启自瞄 (按住右键 / 移动端悬浮按钮)", "AimbotEnabled", State.AimbotEnabled, function(v)
    State.AimbotEnabled = v
    if not v then
        State.AimMobileActive = false
        MobileAimBtn.Text = "自瞄: 关"
        MobileAimBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    end
end)
CreateToggle(AimbotPage, "自瞄锁 (锁定目标后不再换人)", "AimStickyLock", State.AimStickyLock, function(v)
    State.AimStickyLock = v
    print(v and "[NARAMO] 自瞄锁: 已开启（按住期间只跟选中的那个人，目标死亡 / 消失 / 躲到墙后才换）"
        or "[NARAMO] 自瞄锁: 已关闭（每帧重新挑离准心最近的人）")
end)
CreateToggle(AimbotPage, "墙壁检测 (敌人在墙后就不自瞄)", "WallCheck", State.WallCheck, function(v)
    State.WallCheck = v
    print(v and "[NARAMO] 墙壁检测: 已开启（枪口到目标之间被实体部件挡住就跳过这个人）"
        or "[NARAMO] 墙壁检测: 已关闭（墙后面的人也照瞄）")
end)
CreateButton(AimbotPage, "墙壁检测统计 (检测次数 / 被墙挡掉几次)", function()
    local checks, blocked = 0, 0
    if type(NARAMO_WallStats) == "function" then checks, blocked = NARAMO_WallStats() end
    print(string.format("[NARAMO] 墙壁检测: %s | 已检测 %d 次，其中 %d 次判定在墙后",
        State.WallCheck and "开" or "关", checks, blocked))
end)
CreateToggle(AimbotPage, "仅持枪时自瞄 (手上不是枪就不锁)", "OnlyGunAim", State.OnlyGunAim, function(v)
    State.OnlyGunAim = v
    if not State.OnlyGunAim then return end
    local isGun, why, name = GunSpeed.IsGunTool(GunSpeed.CurrentTool())
    print(string.format("[NARAMO] 仅持枪时自瞄: 开 | 当前手上 %s → %s（%s）",
        tostring(name or "空手"), isGun and "是枪" or "不是枪", tostring(why)))
end)
CreateButton(AimbotPage, "检测当前手持武器 (算不算枪 / 自瞄会不会生效)", function()
    local isGun, why, name = GunSpeed.IsGunTool(GunSpeed.CurrentTool())
    local msg = string.format("手上 %s → %s（%s）", tostring(name or "空手"),
        isGun and "是枪" or "不是枪", tostring(why))
    print("[NARAMO] 持枪检测: " .. msg)
    print(string.format("[NARAMO] 自动开火: %s | %s | 连点间隔 %d ms",
        State.AutoFire and "开" or "关",
        AutoFire.held and "正在按住左键" or (State.AutoFireClick and "连点模式" or "空闲"),
        math.floor(tonumber(State.AutoFireIntervalMs) or 0)))
    if State.AutoFire then
        if AutoFire.safePaused then
            print(string.format("[NARAMO] 自动开火: 暂停中 —— 附近 %.0f 格有玩家 %s（阈值 %d 格），人走远自动继续",
                tonumber(AutoFire.nearDist) or 0, tostring(AutoFire.nearName),
                math.floor(tonumber(State.AutoFireSafeDist) or 150)))
        else
            local ignoreCount = 0
            if type(State.AutoFireSafeIgnore) == "table" then ignoreCount = #State.AutoFireSafeIgnore end
            print(string.format("[NARAMO] 自动开火: 附近 %d 格内没有需要屏蔽的玩家（不屏蔽名单 %d 人），照常开火",
                math.floor(tonumber(State.AutoFireSafeDist) or 150), ignoreCount))
        end
    end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "NARAMO 持枪检测",
            Text = msg,
            Duration = 4,
        })
    end)
end)
CreateToggle(AimbotPage, "持枪自动开火 (检测到枪就按住左键)", "AutoFire", State.AutoFire, function(v)
    AutoFire.SetEnabled(v)
end)
CreateToggle(AimbotPage, "自动开火·改用连点 (半自动枪用)", "AutoFireClick", State.AutoFireClick, function(v) State.AutoFireClick = v end)
CreateSlider(AimbotPage, "自动开火·连点间隔 (毫秒)", "AutoFireIntervalMs", 20, 1000, State.AutoFireIntervalMs, function(v) State.AutoFireIntervalMs = v end)
CreateToggle(AimbotPage, "自动开火·附近有人就暂停 (人走远自动继续)", "AutoFireSafe", State.AutoFireSafe, function(v)
    State.AutoFireSafe = v
    AutoFire.safePaused = false
    print(v and string.format("[NARAMO] 附近有人暂停: 已开启（%d 格内有玩家就停，人走远自动继续）",
            math.floor(tonumber(State.AutoFireSafeDist) or 150))
        or "[NARAMO] 附近有人暂停: 已关闭（附近有人也照常开火）")
end)
CreateSlider(AimbotPage, "自动开火·暂停距离 (m, 默认 150)", "AutoFireSafeDist", 20, 1000, State.AutoFireSafeDist, function(v) State.AutoFireSafeDist = v end)

do
local ignoreFrame = Instance.new("ScrollingFrame")
ignoreFrame.Size = UDim2.new(1, 0, 0, 110)
ignoreFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ignoreFrame.BorderSizePixel = 0
ignoreFrame.ScrollBarThickness = 4
ignoreFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ignoreFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ignoreFrame.Parent = AimbotPage
Instance.new("UICorner", ignoreFrame).CornerRadius = UDim.new(0, 6)
local ignoreLayout = Instance.new("UIListLayout", ignoreFrame)
ignoreLayout.Padding = UDim.new(0, 4)
local ignorePad = Instance.new("UIPadding", ignoreFrame)
ignorePad.PaddingTop = UDim.new(0, 6)
ignorePad.PaddingLeft = UDim.new(0, 6)
ignorePad.PaddingRight = UDim.new(0, 6)

local function RefreshIgnoreList()
    for _, child in ipairs(ignoreFrame:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
    local list = State.AutoFireSafeIgnore
    if type(list) ~= "table" then
        list = {}
        State.AutoFireSafeIgnore = list
    end
    if #list == 0 then
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -12, 0, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.Y
        lbl.BackgroundTransparency = 1
        lbl.TextWrapped = true
        lbl.TextYAlignment = Enum.TextYAlignment.Top
        lbl.Text = "（空：附近有玩家就会暂停；把不想算进去的名字加进来，比如小号）"
        lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = ignoreFrame
        return
    end
    for i, name in ipairs(list) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -12, 0, 26)
        btn.BackgroundColor3 = Color3.fromRGB(45, 75, 55)
        btn.BorderSizePixel = 0
        btn.Text = "  " .. tostring(name) .. "   (点击移除)"
        btn.TextColor3 = Color3.fromRGB(210, 235, 215)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = ignoreFrame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(function()
            local ok, removed = AutoFire.RemoveIgnore(i)
            if ok then
                print("[NARAMO] 不屏蔽名单: 已移除 " .. tostring(removed)
                    .. "（这个人再靠近会重新暂停自动开火）")
                RefreshIgnoreList()
            end
        end)
    end
end
NARAMO_RefreshAutoFireIgnore = RefreshIgnoreList

local ignoreBox
ignoreBox = CreateInput(AimbotPage, "输入不屏蔽的名字 (小号)，回车添加", function(text)
    local ok, nameOrErr = AutoFire.AddIgnore(text)
    if ok then
        if ignoreBox then ignoreBox.Text = "" end
        print("[NARAMO] 不屏蔽名单: 已添加 " .. tostring(nameOrErr)
            .. "（这个人在附近不会让自动开火暂停）")
        RefreshIgnoreList()
    else
        print("[NARAMO] 不屏蔽名单: 添加失败 —— " .. tostring(nameOrErr))
    end
end)
CreateButton(AimbotPage, "清空不屏蔽名单", function()
    State.AutoFireSafeIgnore = {}
    RefreshIgnoreList()
    print("[NARAMO] 不屏蔽名单已清空（附近有人会重新暂停自动开火）")
end)

RefreshIgnoreList()
end

CreateButton(AimbotPage, "自动开火·视角自检 (鼠标状态 / 点击点 / 相机朝向)", function()
    local cam = workspace.CurrentCamera
    local cf = cam and cam.CFrame
    local yaw, pitch = 0, 0
    if cf then
        local look = cf.LookVector
        yaw = math.deg(math.atan2(-look.X, -look.Z))
        pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1)))
    end
    local posText, mbText = "读不到", "?"
    pcall(function()
        local pos = UserInputService:GetMouseLocation()
        posText = string.format("(%.0f, %.0f)", pos.X, pos.Y)
    end)
    pcall(function() mbText = tostring(UserInputService.MouseBehavior) end)
    local x, y, over = AutoFire.ClickPoint()
    print(string.format(
        "[NARAMO] 自动开火自检: 相机 yaw %.1f / pitch %.1f | 鼠标位置 %s | 鼠标状态 %s | 下次点击点 (%d, %d)%s",
        yaw, pitch, posText, mbText, x, y,
        over and "（压在自己面板上，按下时会临时隐藏面板）" or ""))
end)

CreateToggle(AimbotPage, "显示 FOV 圈", "ShowFOV", State.ShowFOV, function(v) State.ShowFOV = v end)
CreateSlider(AimbotPage, "FOV 范围", "AimbotFOV", 20, 500, State.AimbotFOV, function(v) State.AimbotFOV = v end)
CreateSlider(AimbotPage, "最远自瞄距离 (studs)", "AimMaxDist", 50, 5000, State.AimMaxDist, function(v) State.AimMaxDist = v end)

function NARAMO_BuildAimPartButton(parent)
    local options = {
        { name = "Head", label = "头" },
        { name = "HumanoidRootPart", label = "身体" },
        { name = "UpperTorso", label = "胸" },
        { name = "LowerTorso", label = "腰" },
        { name = "Torso", label = "躯干" },
    }
    local index = 1
    for i, item in ipairs(options) do
        if item.name == State.TargetPart then index = i; break end
    end
    local btn
    local function refresh()
        if not btn then return end
        local item = options[index]
        btn.Text = "自瞄部位: " .. item.label .. " (点击切换)"
    end
    btn = CreateButton(parent, "自瞄部位: " .. options[index].label .. " (点击切换)", function()
        index = (index % #options) + 1
        local item = options[index]
        State.TargetPart = item.name
        refresh()
        print("[NARAMO] 自瞄部位: " .. item.label .. " (" .. item.name .. ")")
    end)
    UIControls["TargetPart"] = function(v)
        local name = tostring(v)
        for i, item in ipairs(options) do
            if item.name == name then index = i; break end
        end
        State.TargetPart = name
        refresh()
    end
end
NARAMO_BuildAimPartButton(AimbotPage)

CreateToggle(AimbotPage, "移动预判", "AimbotPredict", State.AimbotPredict, function(v) State.AimbotPredict = v end)
CreateSlider(AimbotPage, "子弹速度", "AimbotSpeed", 100, 5000, State.AimbotSpeed, function(v) State.AimbotSpeed = v end)
CreateToggle(AimbotPage, "自动读取弹速 (TREK GunConfig)", "AimSpeedAuto", State.AimSpeedAuto, function(v)
    State.AimSpeedAuto = v
    if v then
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        GunSpeed.Refresh(tool and tool.Name)
    end
end)
CreateToggle(AimbotPage, "下坠补偿 (按 GunConfig 重力)", "AimDropComp", State.AimDropComp, function(v) State.AimDropComp = v end)
CreateToggle(AimbotPage, "实读游戏配置 (仅新枪，可能影响拿枪)", "AimSpeedLiveRead", State.AimSpeedLiveRead, function(v)
    State.AimSpeedLiveRead = v
    if v then
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if tool then GunSpeed.cache[tool.Name] = nil end
        GunSpeed.Refresh(tool and tool.Name)
    end
end)

local NpcPage = CreatePage("打僵尸")
CreateToggle(NpcPage, "绘制 NPC (独立开关)", "NPCESPEnabled", State.NPCESPEnabled, function(v) State.NPCESPEnabled = v end)
CreateToggle(NpcPage, "NPC 方框", "NPCESPBox", State.NPCESPBox, function(v) State.NPCESPBox = v end)
CreateToggle(NpcPage, "NPC 名字", "NPCESPName", State.NPCESPName, function(v) State.NPCESPName = v end)
CreateToggle(NpcPage, "NPC 血量", "NPCESPHealth", State.NPCESPHealth, function(v) State.NPCESPHealth = v end)
CreateToggle(NpcPage, "NPC 距离", "NPCESPDistance", State.NPCESPDistance, function(v) State.NPCESPDistance = v end)
CreateToggle(NpcPage, "NPC 高亮透视 (穿墙, 橙色描边)", "NPCESPHighlight", State.NPCESPHighlight, function(v)
    State.NPCESPHighlight = v
    print(v and "[NARAMO] NPC 高亮透视: 已开启（穿墙描边，最多同时 " .. tostring(NARAMO_NPC_HL_LIMIT or 24) .. " 个）"
        or "[NARAMO] NPC 高亮透视: 已关闭")
end)
CreateSlider(NpcPage, "NPC 最远显示距离", "NPCESPMaxDist", 50, 3000, State.NPCESPMaxDist, function(v) State.NPCESPMaxDist = v end)
CreateSlider(NpcPage, "NPC 最多显示数量", "NPCESPLimit", 1, 200, State.NPCESPLimit, function(v) State.NPCESPLimit = v end)
CreateInput(NpcPage, "只看名字包含…(留空=全部，回车生效)", function(text)
    State.NPCNameFilter = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
end)
CreateToggle(NpcPage, "无 Humanoid 的僵尸也画 (Hitbox)", "NPCHitboxMode", State.NPCHitboxMode, function(v) State.NPCHitboxMode = v end)
CreateToggle(NpcPage, "自瞄 NPC (按住右键 / 移动端悬浮按钮)", "NPCAimEnabled", State.NPCAimEnabled, function(v)
    State.NPCAimEnabled = v
    if not v then
        State.NpcAimMobileActive = false
        MobileNpcAimBtn.Text = "僵尸自瞄: 关"
        MobileNpcAimBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    end
end)
CreateSlider(NpcPage, "NPC 自瞄范围", "NPCAimFOV", 20, 800, State.NPCAimFOV, function(v) State.NPCAimFOV = v end)

local VehiclePage = CreatePage("车辆")
CreateToggle(VehiclePage, "车载武器无限弹药 (机枪 / 炮塔不掉弹)", "VehicleAmmo", State.VehicleAmmo, function(v)
    State.VehicleAmmo = v
    AmmoInstanceScanAt = 0
    AmmoInstanceWriteAt = 0
    print(v and "[NARAMO] 车载武器无限弹药: 已开启（坐在车里才生效；车上的 TAmmo / LocalTAmmo 会一直写成 9999）"
        or "[NARAMO] 车载武器无限弹药: 已关闭")
end)
CreateToggle(VehiclePage, "速度强制推进 (按住 W 才生效)", "VehiclePushEnabled", State.VehiclePushEnabled, function(v) State.VehiclePushEnabled = v end)
CreateSlider(VehiclePage, "推进目标速度", "VehiclePushSpeed", 20, 500, State.VehiclePushSpeed, function(v) State.VehiclePushSpeed = v end)
CreateSlider(VehiclePage, "推进平滑度 (越大加速越猛)", "VehiclePushSmooth", 1, 40, State.VehiclePushSmooth, function(v) State.VehiclePushSmooth = v end)
CreateToggle(VehiclePage, "松开 W 立即刹停", "VehiclePushBrake", State.VehiclePushBrake, function(v) State.VehiclePushBrake = v end)
CreateToggle(VehiclePage, "自动校准车头方向 (实测, 不靠模型轴向)", "VehiclePushAutoCal", State.VehiclePushAutoCal, function(v) State.VehiclePushAutoCal = v end)
CreateButton(VehiclePage, "重新校准车头方向", function()
    for k in pairs(VehicleForward) do VehicleForward[k] = nil end
    for k in pairs(ForwardWarned) do ForwardWarned[k] = nil end
    ForwardCalib.acc, ForwardCalib.hits, ForwardCalib.lastSpeed = nil, 0, 0
    print("[NARAMO] 车头方向已清空：关掉悬浮，在地上按住 W 开一下就会自动重新学习")
end)
CreateToggle(VehiclePage, "强制转向 (按 A/D 原地掉头)", "VehicleTurnEnabled", State.VehicleTurnEnabled, function(v) State.VehicleTurnEnabled = v end)
CreateSlider(VehiclePage, "原地转向速度 (度/秒)", "VehicleTurnRate", 30, 720, State.VehicleTurnRate, function(v) State.VehicleTurnRate = v end)

function NARAMO_BuildMobileVehicleUI(page)
    local gui = Instance.new("ScreenGui")
    gui.Name = "NARAMO_MobileVehicle"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 2147483647
    local parent = ScreenGui.Parent or PlayerGui
    local okParent = pcall(function() gui.Parent = parent end)
    if not okParent or not gui.Parent then gui.Parent = PlayerGui end
    NARAMO_MobileVehicleGui = gui

    local function MakeArrow(text, pos)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 58, 0, 58)
        btn.Position = pos
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        btn.BackgroundTransparency = 0.25
        btn.BorderSizePixel = 0
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(235, 235, 245)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 30
        btn.AutoButtonColor = false
        btn.Visible = false
        btn.Parent = gui
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 14)
        return btn
    end

    local up = MakeArrow("▲", UDim2.new(1, -76, 1, -214))
    local down = MakeArrow("▼", UDim2.new(1, -76, 1, -150))
    local left = MakeArrow("◀", UDim2.new(0, 18, 1, -150))
    local right = MakeArrow("▶", UDim2.new(0, 84, 1, -150))

    local function BindHold(btn, key)
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                NARAMO_MobileVehicle[key] = true
            end
        end)
        btn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                NARAMO_MobileVehicle[key] = false
            end
        end)
        btn.MouseLeave:Connect(function() NARAMO_MobileVehicle[key] = false end)
    end

    BindHold(up, "forward")
    BindHold(down, "backward")
    BindHold(left, "left")
    BindHold(right, "right")

    local function RefreshMobileVehicle()
        up.Visible = State.VehiclePushMobile
        down.Visible = State.VehiclePushMobile
        left.Visible = State.VehicleTurnMobile
        right.Visible = State.VehicleTurnMobile
        if not State.VehiclePushMobile then
            NARAMO_MobileVehicle.forward = false
            NARAMO_MobileVehicle.backward = false
        end
        if not State.VehicleTurnMobile then
            NARAMO_MobileVehicle.left = false
            NARAMO_MobileVehicle.right = false
        end
    end

    CreateToggle(page, "速度强制推进·手机按键 (右下 上/下)", "VehiclePushMobile", State.VehiclePushMobile, function(v)
        local was = State.VehiclePushMobile
        State.VehiclePushMobile = v
        if v then SetControl("VehiclePushEnabled", true) end
        RefreshMobileVehicle()
        if v then
            print("[NARAMO] 速度强制推进·手机按键: 已开启（右下角 ▲ 前进 / ▼ 后退，按住生效）")
        elseif was then
            print("[NARAMO] 速度强制推进·手机按键: 已关闭")
        end
    end)
    CreateToggle(page, "强制转向·手机按键 (左下 左/右)", "VehicleTurnMobile", State.VehicleTurnMobile, function(v)
        local was = State.VehicleTurnMobile
        State.VehicleTurnMobile = v
        if v then SetControl("VehicleTurnEnabled", true) end
        RefreshMobileVehicle()
        if v then
            print("[NARAMO] 强制转向·手机按键: 已开启（左下角 ◀ 左转 / ▶ 右转，按住生效）")
        elseif was then
            print("[NARAMO] 强制转向·手机按键: 已关闭")
        end
    end)
    RefreshMobileVehicle()
end
NARAMO_BuildMobileVehicleUI(VehiclePage)

CreateToggle(VehiclePage, "整车悬浮 (锁平不翘头, 离地≤20)", "VehicleHoverEnabled", State.VehicleHoverEnabled, function(v)
    State.VehicleHoverEnabled = v
    if v then
        print("[NARAMO] 整车悬浮: 已开启，离地 " .. tostring(math.clamp(State.VehicleHoverHeight or 8, 1, 20)) .. " studs，姿态已锁平")
    end
end)
CreateSlider(VehiclePage, "悬浮高度 (越高越容易被检测)", "VehicleHoverHeight", 1, 20, State.VehicleHoverHeight, function(v)
    State.VehicleHoverHeight = v
end)
CreateSlider(VehiclePage, "悬浮跟随速度 (越大贴地越紧)", "VehicleHoverGain", 2, 20, State.VehicleHoverGain, function(v) State.VehicleHoverGain = v end)

do
    local tpBox = CreateInput(VehiclePage, "目标坐标：x, y, z（逗号或空格分隔，可直接粘贴）", nil)

    local function ParseVec3(text)
        local n = {}
        for s in tostring(text or ""):gmatch("-?%d+%.?%d*") do
            n[#n + 1] = tonumber(s)
            if #n >= 3 then break end
        end
        if #n < 3 then return nil end
        return Vector3.new(n[1], n[2], n[3])
    end

    local function VecToText(v)
        return string.format("%.0f, %.0f, %.0f", v.X, v.Y, v.Z)
    end

    local function TPNotify(text)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "车辆传送", Text = tostring(text), Duration = 3,
            })
        end)
    end

    local function GetCurrentRecordPos()
        local carPos = NARAMO_VehicleAnchor()
        if carPos then return carPos, "车座" end
        local feetPos = NARAMO_PlayerFeetPosition()
        if feetPos then return feetPos, "脚下" end
        return nil, nil
    end

    local function FillTPBox(v)
        tpBox.Text = VecToText(v)
    end

    CreateButton(VehiclePage, "传送到输入框坐标", function()
        if IsClosing then return end
        local v = ParseVec3(tpBox.Text)
        if not v then
            print("[NARAMO] 车辆传送: 坐标格式不对，需要三个数字，例如 123, 45, 678")
            return
        end
        local ok, msg = NARAMO_VehicleTeleport(v, { exactY = true })
        print("[NARAMO] 车辆传送: " .. tostring(msg))
        TPNotify(msg)
    end)

    CreateButton(VehiclePage, "记录车位置 → 输入框（需在车上）", function()
        if IsClosing then return end
        local p = NARAMO_VehicleAnchor()
        if not p then
            print("[NARAMO] 车辆传送: 没在车上；想记脚下的位置用下面那个「记录脚下位置」")
            return
        end
        FillTPBox(p)
        print(string.format("[NARAMO] 已记录车座位置 (%s)", VecToText(p)))
    end)

    CreateButton(VehiclePage, "记录脚下位置 → 输入框（步行也能用）", function()
        if IsClosing then return end
        local p = NARAMO_PlayerFeetPosition()
        if not p then
            print("[NARAMO] 车辆传送: 读不到角色位置（角色还没加载完？）")
            return
        end
        FillTPBox(p)
        print(string.format("[NARAMO] 已记录脚下位置 (%s)", VecToText(p)))
    end)

    local BOOKMARK_FILE = CONFIG_FOLDER .. "/_vehicle_points.json"
    local BOOKMARK_LIMIT = 40
    local BookmarkFrame
    local RefreshBookmarks

    local function SaveBookmarks()
        if not writefile then return end
        pcall(function() writefile(BOOKMARK_FILE, HttpService:JSONEncode(State.VehicleTPBookmarks or {})) end)
    end

    local function LoadBookmarks()
        State.VehicleTPBookmarks = {}
        if not (isfile and isfile(BOOKMARK_FILE)) then return end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(BOOKMARK_FILE)) end)
        if not ok or type(data) ~= "table" then return end
        for _, item in ipairs(data) do
            if type(item) == "table" then
                local x, y, z = tonumber(item.x), tonumber(item.y), tonumber(item.z)
                if x and y and z then
                    table.insert(State.VehicleTPBookmarks, {
                        name = tostring(item.name or ("点 " .. tostring(#State.VehicleTPBookmarks + 1))),
                        x = x, y = y, z = z,
                    })
                end
            end
        end
    end

    local bmNameBox = CreateInput(VehiclePage, "坐标点名称（可留空，自动编号）", nil)
    CreateButton(VehiclePage, "保存当前坐标（车上取车座 / 步行取脚下）", function()
        if IsClosing then return end
        if type(State.VehicleTPBookmarks) ~= "table" then State.VehicleTPBookmarks = {} end
        local list = State.VehicleTPBookmarks
        if #list >= BOOKMARK_LIMIT then
            print(string.format("[NARAMO] 坐标点最多存 %d 个，先删掉几个再用", BOOKMARK_LIMIT))
            return
        end
        local p, tag = GetCurrentRecordPos()
        if not p then
            print("[NARAMO] 坐标点: 读不到当前位置")
            return
        end
        local name = tostring(bmNameBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then name = "点 " .. tostring(#list + 1) end
        table.insert(list, { name = name, x = p.X, y = p.Y, z = p.Z })
        bmNameBox.Text = ""
        SaveBookmarks()
        RefreshBookmarks()
        FillTPBox(p)
        print(string.format("[NARAMO] 已保存坐标点「%s」(%s)：%s", name, tag, VecToText(p)))
    end)

    local bmTitle = Instance.new("TextLabel")
    bmTitle.Size = UDim2.new(1, 0, 0, 18)
    bmTitle.BackgroundTransparency = 1
    bmTitle.Text = "已保存的坐标点（点一下直接传送，点「删」删除）"
    bmTitle.TextColor3 = Color3.fromRGB(160, 170, 190)
    bmTitle.Font = Enum.Font.Gotham
    bmTitle.TextSize = 12
    bmTitle.TextXAlignment = Enum.TextXAlignment.Left
    bmTitle.Parent = VehiclePage

    BookmarkFrame = Instance.new("ScrollingFrame")
    BookmarkFrame.Size = UDim2.new(1, 0, 0, 150)
    BookmarkFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    BookmarkFrame.BorderSizePixel = 0
    BookmarkFrame.ScrollBarThickness = 4
    BookmarkFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    BookmarkFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    BookmarkFrame.Parent = VehiclePage
    Instance.new("UICorner", BookmarkFrame).CornerRadius = UDim.new(0, 6)
    local bmLayout = Instance.new("UIListLayout", BookmarkFrame)
    bmLayout.Padding = UDim.new(0, 4)
    local bmPad = Instance.new("UIPadding", BookmarkFrame)
    bmPad.PaddingTop = UDim.new(0, 6)
    bmPad.PaddingLeft = UDim.new(0, 6)
    bmPad.PaddingRight = UDim.new(0, 6)

    RefreshBookmarks = function()
        if not BookmarkFrame then return end
        for _, child in ipairs(BookmarkFrame:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
        end

        local list = State.VehicleTPBookmarks or {}
        if #list == 0 then
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -12, 0, 24)
            lbl.BackgroundTransparency = 1
            lbl.Text = "（还没有保存的坐标点）"
            lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = BookmarkFrame
            return
        end

        for i, item in ipairs(list) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -12, 0, 30)
            row.BackgroundTransparency = 1
            row.Parent = BookmarkFrame

            local go = Instance.new("TextButton")
            go.Size = UDim2.new(1, -34, 1, 0)
            go.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            go.BorderSizePixel = 0
            go.Text = string.format("  %d. %s  (%.0f, %.0f, %.0f)", i, tostring(item.name), item.x, item.y, item.z)
            pcall(function() go.TextTruncate = Enum.TextTruncate.AtEnd end)
            go.TextColor3 = Color3.fromRGB(220, 220, 225)
            go.Font = Enum.Font.Gotham
            go.TextSize = 12
            go.TextXAlignment = Enum.TextXAlignment.Left
            go.Parent = row
            Instance.new("UICorner", go).CornerRadius = UDim.new(0, 4)
            go.MouseButton1Click:Connect(function()
                if IsClosing then return end
                local v = Vector3.new(item.x, item.y, item.z)
                FillTPBox(v)
                local ok, msg = NARAMO_VehicleTeleport(v, { exactY = true })
                print("[NARAMO] 坐标点「" .. tostring(item.name) .. "」: " .. tostring(msg))
                TPNotify(msg)
            end)

            local del = Instance.new("TextButton")
            del.Size = UDim2.new(0, 30, 1, 0)
            del.Position = UDim2.new(1, -30, 0, 0)
            del.BackgroundColor3 = Color3.fromRGB(120, 45, 45)
            del.BorderSizePixel = 0
            del.Text = "删"
            del.TextColor3 = Color3.fromRGB(240, 210, 210)
            del.Font = Enum.Font.Gotham
            del.TextSize = 12
            del.Parent = row
            Instance.new("UICorner", del).CornerRadius = UDim.new(0, 4)
            del.MouseButton1Click:Connect(function()
                if IsClosing then return end
                table.remove(State.VehicleTPBookmarks, i)
                SaveBookmarks()
                RefreshBookmarks()
                print("[NARAMO] 已删除坐标点: " .. tostring(item.name))
            end)
        end
    end

    LoadBookmarks()
    RefreshBookmarks()

    CreateSlider(VehiclePage, "传送冷却 (秒)", "VehicleTPCooldown", 0, 30, State.VehicleTPCooldown, function(v)
        State.VehicleTPCooldown = v
    end)
end

local TeamPage = CreatePage("队伍")
CreateToggle(TeamPage, "管理高亮显示 (青色 + 名字后缀)", "AdminHighlight", State.AdminHighlight, function(v)
    State.AdminHighlight = v
    print(v and "[NARAMO] 管理高亮: 已开启（队伍命中管理关键词，或名字在管理员名单里的人画青色）"
        or "[NARAMO] 管理高亮: 已关闭（管理员按普通玩家颜色画）")
end)
CreateToggle(TeamPage, "植物总监高亮显示 (金色 + 名字后缀)", "HVHighlight", State.HVHighlight, function(v)
    State.HVHighlight = v
    print(v and "[NARAMO] 植物总监高亮: 已开启（队伍命中植物总监关键词的人画金色）"
        or "[NARAMO] 植物总监高亮: 已关闭（植物总监按普通玩家颜色画）")
end)
CreateToggle(TeamPage, "8nec 高亮显示 (紫色 + 名字后显示成员等级)", "Highlight8nec", State.Highlight8nec, function(v)
    State.Highlight8nec = v
    print(v and "[NARAMO] 8nec 高亮: 已开启（制作组成员画紫色，名字后面带权限等级，比如 Dev 900）"
        or "[NARAMO] 8nec 高亮: 已关闭（8nec 成员按普通玩家颜色画）")
end)
CreateToggle(TeamPage, "2nia 高亮显示 (灰色 + 名字后缀)", "Highlight2nia", State.Highlight2nia, function(v)
    State.Highlight2nia = v
    print(v and "[NARAMO] 2nia 高亮: 已开启（2nia 成员画灰色）"
        or "[NARAMO] 2nia 高亮: 已关闭（2nia 成员按普通玩家颜色画）")
end)
CreateToggle(TeamPage, "ANRO 高亮显示 (蓝色 + 名字后缀，按群组判定)", "HighlightANRO", State.HighlightANRO, function(v)
    State.HighlightANRO = v
    if v then
        print("[NARAMO] ANRO 高亮: 已开启（按群组 " .. tostring(NARAMO_GroupCheck.Get("anro").id)
            .. " 判定，正在查当前服里的玩家，查完会一个个出现在透视里）")
        NARAMO_ANRO.RefreshAll()
    else
        print("[NARAMO] ANRO 高亮: 已关闭（ANRO 成员按普通玩家颜色画）")
    end
end)
CreateToggle(TeamPage, "NES 高亮显示 (墨绿色 + 名字后缀，按群组判定)", "HighlightNES", State.HighlightNES, function(v)
    State.HighlightNES = v
    if v then
        print("[NARAMO] NES 高亮: 已开启（按群组 " .. tostring(NARAMO_GroupCheck.Get("nes").id)
            .. " 判定，正在查当前服里的玩家，查完会一个个出现在透视里）")
        NARAMO_NES.RefreshAll()
    else
        print("[NARAMO] NES 高亮: 已关闭（NES 成员按普通玩家颜色画）")
    end
end)
CreateToggle(TeamPage, "SMP 高亮显示 (深蓝色 + 名字后缀，按群组判定)", "HighlightSMP", State.HighlightSMP, function(v)
    State.HighlightSMP = v
    if v then
        print("[NARAMO] SMP 高亮: 已开启（按群组 " .. tostring(NARAMO_GroupCheck.Get("smp").id)
            .. " 判定，正在查当前服里的玩家，查完会一个个出现在透视里）")
        NARAMO_SMP.RefreshAll()
    else
        print("[NARAMO] SMP 高亮: 已关闭（SMP 成员按普通玩家颜色画）")
    end
end)
CreateToggle(TeamPage, "全部绘制都改对应颜色", "FactionColorAll", State.FactionColorAll, function(v)
    State.FactionColorAll = v
    print(v and "[NARAMO] 全部绘制都改对应颜色: 已开启（方框 / 名字 / 血量 / 距离 / 天线 / 高亮都用派系颜色）"
        or "[NARAMO] 全部绘制都改对应颜色: 已关闭（默认只把名字后缀染成派系颜色）")
end)
CreateToggle(TeamPage, "发现时打印提示", "TeamNotifyEnabled", State.TeamNotifyEnabled, function(v) State.TeamNotifyEnabled = v end)
do
    local teamHint = Instance.new("TextLabel")
    teamHint.Size = UDim2.new(1, 0, 0, 0)
    teamHint.AutomaticSize = Enum.AutomaticSize.Y
    teamHint.BackgroundTransparency = 1
    teamHint.TextWrapped = true
    teamHint.TextXAlignment = Enum.TextXAlignment.Left
    teamHint.TextYAlignment = Enum.TextYAlignment.Top
    teamHint.Font = Enum.Font.Gotham
    teamHint.TextSize = 12
    teamHint.TextColor3 = Color3.fromRGB(150, 160, 180)
    teamHint.Text = "队伍关键词已写死在脚本里，不再开放修改（改错了高亮会整段失效）："
        .. "管理 = 联邦 / government / federal / admin / moderator / staff；"
        .. "植物总监 = plantdirector / 总监。"
        .. "上面几个高亮开关各自独立，只控制「画不画」，不影响「反管理」的检测。"
        .. "8nec = 游戏制作组，按名字判定，成员等级直接显示在名字后面（Dev 900 / Staff 301 这些）；"
        .. "2nia 成员画灰色；ANRO 成员画黄色（群组 36000077）、NES 成员画浅绿色（群组 170636091），"
        .. "SMP 成员画深蓝色（群组 784410940）；这几个群组都是点开开关后现查、需要一点时间；"
        .. "管理青色、8nec 紫色、植物总监金色，几档颜色互不影响；\n"
        .. "派系高亮默认只把名字后缀染成对应颜色，打开「全部绘制都改对应颜色」才会连方框 / 名字 / 血量一起染色。"
    teamHint.Parent = TeamPage
end

local AdminPage = CreatePage("反管理")

local function IsAdminPlayer(player)
    if State.Detect8nec then
        local n8 = NARAMO_8NEC.Get(player.Name)
        if n8 then
            return true, "8nec " .. (NARAMO_8NEC.Tag(player.Name) or tostring(n8.rank))
        end
    end
    if State.Detect2nia and NARAMO_2NIA.Is(player.Name) then
        return true, "2nia"
    end
    if AdminGuard.IsListed(player.Name) then
        return true, "名单"
    end
    if type(GetPlayerTeamText) == "function" and type(MatchKeywords) == "function" then
        local ok, text = pcall(GetPlayerTeamText, player)
        if ok and type(text) == "string" and MatchKeywords(text, ADMIN_TEAM_KEYWORDS) then
            return true, "队伍"
        end
    end
    return false, nil
end

function AdminGuard.Reset(reason)
    if IsClosing then return false end

    local now = os.clock()
    if AdminGuard.pending and (now - AdminGuard.lastAt) < 8 then
        print("[NARAMO] 重置角色: 上一次重置还在等重生，跳过")
        return false
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum then
        print("[NARAMO] 重置角色: 当前没有可重置的角色，跳过")
        return false
    end

    AdminGuard.pending = true
    AdminGuard.lastAt = now

    pcall(function() char:BreakJoints() end)
    pcall(function() hum.Health = 0 end)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end)
    pcall(function() hum:TakeDamage(math.max(hum.Health, hum.MaxHealth)) end)

    print("[NARAMO] 重置角色: 已触发（" .. tostring(reason) .. "）")

    local conn
    conn = LocalPlayer.CharacterAdded:Connect(function()
        if conn then pcall(function() conn:Disconnect() end) end
        if AdminGuard.pending then
            AdminGuard.pending = false
            print("[NARAMO] 重置角色: 已重生")
        end
    end)
    Track(conn)

    task.delay(8, function()
        if conn then pcall(function() conn:Disconnect() end) end
        AdminGuard.pending = false
    end)
    return true
end

AdminGuard.builtinSet = {}
for _, name in ipairs(MOD_USERNAMES) do
    AdminGuard.builtinSet[string.lower(name)] = true
end

function AdminGuard.IsBuiltin(name)
    return type(name) == "string" and AdminGuard.builtinSet[string.lower(name)] == true
end

function AdminGuard.RefreshNameSet()
    local set = {}
    for k in pairs(AdminGuard.builtinSet) do set[k] = true end
    for _, name in ipairs(State.UserList) do
        if type(name) == "string" then set[string.lower(name)] = true end
    end
    AdminGuard.nameSet = set
    return set
end

function AdminGuard.IsListed(playerName)
    if type(playerName) ~= "string" then return false end
    local set = AdminGuard.nameSet
    if not set then
        if AdminGuard.IsBuiltin(playerName) then return true end
        for _, name in ipairs(State.UserList) do
            if type(name) == "string" and string.lower(name) == string.lower(playerName) then
                return true
            end
        end
        return false
    end
    return set[string.lower(playerName)] == true
end

do
    local frame = Instance.new("Frame")
    frame.Name = "NARAMO_AdminAlert"
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, -16, 1, -16)
    frame.Size = UDim2.new(0, 320, 0, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundColor3 = Color3.fromRGB(255, 243, 238)
    frame.BackgroundTransparency = 0.02
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.ZIndex = 60
    frame.Parent = ScreenGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(220, 50, 40)
    stroke.Thickness = 1
    stroke.Transparency = 0.15

    local layout = Instance.new("UIListLayout", frame)
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", frame)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)

    AdminGuard.popupFrame = frame
end

function AdminGuard.UpdatePopup(names)
    local frame = AdminGuard.popupFrame
    if not frame then return end
    names = names or {}
    AdminGuard.lastNames = names

    if not State.AdminPopup or #names == 0 then
        frame.Visible = false
        return
    end

    local key = table.concat(names, "|")
    if AdminGuard.popupKey ~= key then
        for _, child in ipairs(frame:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end
        for i, name in ipairs(names) do
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 0)
            lbl.AutomaticSize = Enum.AutomaticSize.Y
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 15
            lbl.TextWrapped = true
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextYAlignment = Enum.TextYAlignment.Top
            lbl.TextColor3 = Color3.fromRGB(0, 0, 0)
            lbl.Text = "检测到管理员: " .. tostring(name)
            lbl.LayoutOrder = i
            lbl.Parent = frame
        end
        AdminGuard.popupKey = key
    end
    frame.Visible = true
end

NARAMO_AdminScan = { watching = false, thread = nil }

function NARAMO_AdminScan.All()
    local found = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local okCall, isAdmin, why = pcall(IsAdminPlayer, p)
            if okCall and isAdmin then table.insert(found, { name = p.Name, why = why }) end
        end
    end
    return found
end

function NARAMO_AdminScan.Report(found)
    local names = {}
    for _, info in ipairs(found) do
        table.insert(names, info.name)
        print(string.format("[NARAMO] 检测到管理员: %s（来源: %s）", info.name, tostring(info.why)))
    end
    AdminGuard.UpdatePopup(names)
    if State.DisableOnAdmin then DisableAllFeatures() end
    if State.AutoExit then LocalPlayer:Kick("Admin Detected: " .. table.concat(names, ", ")) end

    if State.AutoResetChar then
        local freshNames = {}
        for _, info in ipairs(found) do
            local key = string.lower(info.name)
            if not AdminGuard.done[key] then
                AdminGuard.done[key] = true
                table.insert(freshNames, info.name)
            end
        end
        if #freshNames > 0 then
            AdminGuard.Reset("检测到管理员 " .. table.concat(freshNames, ", "))
        end
    end
end

function NARAMO_AdminScan.Watch()
    local Scan = NARAMO_AdminScan
    if Scan.thread or Scan.watching then return end
    Scan.watching = true
    Scan.thread = task.spawn(function()
        while State.AutoCheck and Scan.watching and not IsClosing do
            local found = NARAMO_AdminScan.All()
            if #found > 0 then
                AdminGuard.emptyPasses = 0
                NARAMO_AdminScan.Report(found)
            else
                AdminGuard.UpdatePopup({})
                AdminGuard.emptyPasses = AdminGuard.emptyPasses + 1
                if AdminGuard.emptyPasses >= 3 then
                    if next(AdminGuard.done) then table.clear(AdminGuard.done) end
                    AdminGuard.emptyPasses = 0
                    Scan.watching = false
                    break
                end
            end
            task.wait(math.max(1, tonumber(State.CheckInterval) or 1))
        end
        Scan.thread = nil
    end)
end

function NARAMO_AdminScan.Recheck()
    local Scan = NARAMO_AdminScan
    if IsClosing or not State.AutoCheck or Scan.watching then return end
    local found = NARAMO_AdminScan.All()
    if #found > 0 then
        AdminGuard.emptyPasses = 0
        NARAMO_AdminScan.Report(found)
        NARAMO_AdminScan.Watch()
    end
end

function NARAMO_AdminScan.CheckPlayer(player)
    local Scan = NARAMO_AdminScan
    if IsClosing or not State.AutoCheck or Scan.watching then return end
    if not player or player == LocalPlayer then return end
    local okCall, isAdmin = pcall(IsAdminPlayer, player)
    if okCall and isAdmin then NARAMO_AdminScan.Watch() end
end

CreateToggle(AdminPage, "自动检测管理员", "AutoCheck", State.AutoCheck, function(v)
    State.AutoCheck = v
    if not v then
        NARAMO_AdminScan.watching = false
        if NARAMO_AdminScan.thread then
            pcall(task.cancel, NARAMO_AdminScan.thread)
            NARAMO_AdminScan.thread = nil
        end
        table.clear(AdminGuard.done)
        AdminGuard.UpdatePopup({})
        AdminGuard.emptyPasses = 0
        return
    end
    local found = NARAMO_AdminScan.All()
    if #found > 0 then
        AdminGuard.emptyPasses = 0
        NARAMO_AdminScan.Report(found)
        NARAMO_AdminScan.Watch()
    else
        AdminGuard.UpdatePopup({})
    end
end)

CreateToggle(AdminPage, "同时检测8nec", "Detect8nec", State.Detect8nec, function(v)
    State.Detect8nec = v
    print(v and "[NARAMO] 同时检测 8nec: 已开启（8nec 成员按管理员处理）"
        or "[NARAMO] 同时检测 8nec: 已关闭")
    if v then NARAMO_AdminScan.Recheck() end
end)
CreateToggle(AdminPage, "同时检测2nia", "Detect2nia", State.Detect2nia, function(v)
    State.Detect2nia = v
    print(v and "[NARAMO] 同时检测 2nia: 已开启（2nia 成员按管理员处理）"
        or "[NARAMO] 同时检测 2nia: 已关闭")
    if v then NARAMO_AdminScan.Recheck() end
end)

Track(Players.PlayerAdded:Connect(function(p)
    if IsClosing or not State.AutoCheck or NARAMO_AdminScan.watching then return end
    task.delay(0.6, function() NARAMO_AdminScan.CheckPlayer(p) end)
    task.delay(2.5, function() NARAMO_AdminScan.CheckPlayer(p) end)
end))

CreateToggle(AdminPage, "发现管理时关闭所有功能", "DisableOnAdmin", State.DisableOnAdmin, function(v) State.DisableOnAdmin = v end)
CreateToggle(AdminPage, "发现管理时自动退服", "AutoExit", State.AutoExit, function(v) State.AutoExit = v end)
CreateToggle(AdminPage, "发现管理时自动重置角色", "AutoResetChar", State.AutoResetChar, function(v)
    State.AutoResetChar = v
    if not v then table.clear(AdminGuard.done) end
end)
CreateToggle(AdminPage, "发现管理员时右下角弹窗", "AdminPopup", State.AdminPopup, function(v)
    State.AdminPopup = v
    AdminGuard.UpdatePopup(AdminGuard.lastNames or {})
end)
CreateSlider(AdminPage, "检测间隔 (秒)", "CheckInterval", 1, 60, State.CheckInterval, function(v) State.CheckInterval = v end)

do
    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, 0, 0, 0)
    hint.AutomaticSize = Enum.AutomaticSize.Y
    hint.BackgroundTransparency = 1
    hint.TextWrapped = true
    hint.TextXAlignment = Enum.TextXAlignment.Left
    hint.TextYAlignment = Enum.TextYAlignment.Top
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 12
    hint.TextColor3 = Color3.fromRGB(150, 160, 180)
    hint.Text = string.format("内置管理员名单（%d 个用户名）已隐藏：照样参与检测，但这里不显示、也不能删。"
        .. "下面的列表只放你自己添加的名字，点一下只移除你自己加的。", #MOD_USERNAMES)
    hint.Parent = AdminPage
end

local AdminListFrame = Instance.new("ScrollingFrame")
AdminListFrame.Size = UDim2.new(1, 0, 0, 140)
AdminListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
AdminListFrame.BorderSizePixel = 0
AdminListFrame.ScrollBarThickness = 4
AdminListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
AdminListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
AdminListFrame.Parent = AdminPage
Instance.new("UICorner", AdminListFrame).CornerRadius = UDim.new(0, 6)
local adminListLayout = Instance.new("UIListLayout", AdminListFrame)
adminListLayout.Padding = UDim.new(0, 4)
local adminListPad = Instance.new("UIPadding", AdminListFrame)
adminListPad.PaddingTop = UDim.new(0, 6)
adminListPad.PaddingLeft = UDim.new(0, 6)
adminListPad.PaddingRight = UDim.new(0, 6)

local function RefreshAdminList()
    AdminGuard.RefreshNameSet()
    for _, child in ipairs(AdminListFrame:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end

    if #State.UserList == 0 then
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -12, 0, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.Y
        lbl.TextWrapped = true
        lbl.BackgroundTransparency = 1
        lbl.Text = "（你还没添加管理员：输入名字回车添加，内置名单照常检测）"
        lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = AdminListFrame
        return
    end

    for i, name in ipairs(State.UserList) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -12, 0, 28)
        btn.BackgroundColor3 = Color3.fromRGB(60, 40, 40)
        btn.BorderSizePixel = 0
        btn.Text = "  " .. name .. "   (点击移除)"
        btn.TextColor3 = Color3.fromRGB(230, 210, 210)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = AdminListFrame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(function()
            local target = State.UserList[i]
            if target then
                print("[NARAMO] 已移除管理员: " .. target)
                table.remove(State.UserList, i)
                RefreshAdminList()
            end
        end)
    end
end

CreateInput(AdminPage, "输入管理员名字，回车添加", function(text)
    text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return end
    if AdminGuard.IsBuiltin(text) then
        print("[NARAMO] 这个名字在内置名单里（内置名单默认隐藏，不用手动添加）")
        return
    end
    for _, n in ipairs(State.UserList) do
        if string.lower(n) == string.lower(text) then
            print("[NARAMO] 这个名字已经在名单里了")
            return
        end
    end
    table.insert(State.UserList, text)
    RefreshAdminList()
    print("[NARAMO] 已添加管理员: " .. text)
end)
CreateButton(AdminPage, "清空我添加的管理员", function()
    State.UserList = {}
    RefreshAdminList()
    print("[NARAMO] 已清空你自己添加的管理员（隐藏的内置名单不受影响）")
end)

RefreshAdminList()

do
local ConfigPage = CreatePage("配置")
local configName = "default"
local autoConfigName = nil
local loadedName = nil
local AUTO_FILE = CONFIG_FOLDER .. "/_auto.txt"

local configHint = Instance.new("TextLabel")
configHint.Size = UDim2.new(1, 0, 0, 0)
configHint.AutomaticSize = Enum.AutomaticSize.Y
configHint.BackgroundTransparency = 1
configHint.TextWrapped = true
configHint.TextXAlignment = Enum.TextXAlignment.Left
configHint.TextYAlignment = Enum.TextYAlignment.Top
configHint.Font = Enum.Font.Gotham
configHint.TextSize = 12
configHint.TextColor3 = Color3.fromRGB(150, 160, 180)
configHint.Text = "列表里点一下只是「选中」这个配置，不会马上加载；选中后再点「加载选中配置」才生效。"
    .. "如果选中的这份正好是自动加载项，下面的按钮会变成「取消自动加载」，点它就取消。"
    .. "自动加载的那份在列表名前有 ★。"
configHint.Parent = ConfigPage

local function ApplyConfig(data)
    if type(data) ~= "table" then return 0, 0 end
    local uiCount, rawCount = 0, 0
    if data.AdminHighlight == nil and data.HVHighlight == nil and data.TeamHighlightEnabled == true then
        SetControl("AdminHighlight", true)
        SetControl("HVHighlight", true)
    end
    for k, v in pairs(data) do
        if k == "VehicleTPBookmarks" then
        elseif k == "VehicleTPGlide" or k == "VehicleTPGlideStep" then
        elseif k == "AdminTeamKeywords" or k == "HVTeamKeywords" or k == "TeamHighlightEnabled" then
        elseif k == "SilentAim" or k == "SilentRange" or k == "SilentTeamCheck"
            or k == "SilentDryRun" or k == "SilentForceHook" then
        elseif UIControls[k] then
            if SetControl(k, v) then
                uiCount = uiCount + 1
            else
                State[k] = v; rawCount = rawCount + 1
            end
        else
            State[k] = v
            rawCount = rawCount + 1
        end
    end
    State.ESPColorIdx = math.clamp(tonumber(State.ESPColorIdx) or 1, 1, #Colors)
    if type(State.UserList) ~= "table" then
        State.UserList = {}
    else
        local kept = {}
        for _, name in ipairs(State.UserList) do
            if type(name) == "string" and not AdminGuard.IsBuiltin(name) then
                table.insert(kept, name)
            end
        end
        State.UserList = kept
    end
    if type(RefreshAdminList) == "function" then RefreshAdminList() end
    if type(State.AutoFireSafeIgnore) ~= "table" then State.AutoFireSafeIgnore = {} end
    if type(NARAMO_RefreshAutoFireIgnore) == "function" then NARAMO_RefreshAutoFireIgnore() end
    return uiCount, rawCount
end

local function LoadConfigByName(name)
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    if not (isfile and isfile(path)) then return false, "文件不存在" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return false, "解析失败" end
    local ui, raw = ApplyConfig(data)
    loadedName = name
    return true, string.format("界面同步 %d 项 / 直接写入 %d 项", ui, raw)
end

local function ReadAutoName()
    if not (isfile and isfile(AUTO_FILE)) then return nil end
    local ok, content = pcall(readfile, AUTO_FILE)
    if not ok or type(content) ~= "string" then return nil end
    local name = content:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return nil end
    return name
end

local function WriteAutoName(name)
    if name == nil then
        if not (isfile and isfile(AUTO_FILE)) then return true end
        local ok = false
        if type(delfile) == "function" then ok = pcall(delfile, AUTO_FILE) end
        if not ok and writefile then
            ok = pcall(function() writefile(AUTO_FILE, "") end)
        end
        return ok and true or false
    end
    if not writefile then return false end
    return pcall(function() writefile(AUTO_FILE, name) end) and true or false
end

local autoBtn
local SelectConfig

local function UpdateAutoButton()
    if not autoBtn then return end
    if configName ~= "" and autoConfigName == configName then
        autoBtn.Text = "取消自动加载（当前: " .. configName .. "）"
        autoBtn.BackgroundColor3 = Color3.fromRGB(150, 80, 40)
    else
        autoBtn.Text = "设为自动加载"
        autoBtn.BackgroundColor3 = Color3.fromRGB(50, 110, 70)
    end
end

local configNameBox = CreateInput(ConfigPage, "输入配置文件名...", function(text)
    text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return end
    SelectConfig(text)
end)

local ConfigListFrame = Instance.new("ScrollingFrame")
ConfigListFrame.Size = UDim2.new(1, 0, 0, 170)
ConfigListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ConfigListFrame.BorderSizePixel = 0
ConfigListFrame.ScrollBarThickness = 4
ConfigListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ConfigListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ConfigListFrame.Parent = ConfigPage
Instance.new("UICorner", ConfigListFrame).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", ConfigListFrame).Padding = UDim.new(0, 4)
local cfgListPad = Instance.new("UIPadding", ConfigListFrame)
cfgListPad.PaddingTop = UDim.new(0, 6)
cfgListPad.PaddingLeft = UDim.new(0, 6)
cfgListPad.PaddingRight = UDim.new(0, 6)

local function RefreshConfigList()
    for _, child in ipairs(ConfigListFrame:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end

    local names = {}
    local ok, files = pcall(function() return listfiles(CONFIG_FOLDER) end)
    if ok and type(files) == "table" then
        for _, path in ipairs(files) do
            local name = tostring(path):match("([^/\\]+)%.json$")
            if name and not name:match("^_") then table.insert(names, name) end
        end
    end
    table.sort(names)

    if #names == 0 then
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -12, 0, 24)
        lbl.BackgroundTransparency = 1
        lbl.Text = ok and "（还没有已保存的配置）" or "（当前执行器不支持 listfiles）"
        lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = ConfigListFrame
        return 0
    end

    for _, name in ipairs(names) do
        local isSelected = (name == configName)
        local isAuto = (name == autoConfigName)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -12, 0, 28)
        btn.BackgroundColor3 = isSelected and Color3.fromRGB(60, 90, 160) or Color3.fromRGB(40, 40, 50)
        btn.BorderSizePixel = 0
        btn.Text = "  " .. (isAuto and "★ " or "") .. name
        btn.TextColor3 = isSelected and Color3.fromRGB(255, 255, 255)
            or (isAuto and Color3.fromRGB(150, 210, 160) or Color3.fromRGB(220, 220, 225))
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = ConfigListFrame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(function()
            SelectConfig(name)
        end)
    end
    return #names
end

SelectConfig = function(name)
    configName = tostring(name or "")
    if configNameBox then configNameBox.Text = configName end
    UpdateAutoButton()
    RefreshConfigList()
    print("[NARAMO] 已选中配置: " .. configName .. "（点「加载选中配置」才会应用）")
end

CreateButton(ConfigPage, "刷新配置列表", function()
    local n = RefreshConfigList()
    print("[NARAMO] 配置列表已刷新，共 " .. tostring(n) .. " 个")
end)

CreateButton(ConfigPage, "保存当前配置", function()
    local path = CONFIG_FOLDER .. "/" .. configName .. ".json"
    if not writefile then
        print("[NARAMO] 配置保存失败：执行器不支持 writefile")
        return
    end
    if loadedName ~= configName then
        print("[NARAMO] 提醒：当前界面状态来自「" .. tostring(loadedName or "未加载")
            .. "」，保存会用它覆盖「" .. configName .. "」")
    end
    local snapshot = {}
    for k, v in pairs(State) do
        if k ~= "VehicleTPBookmarks" then snapshot[k] = v end
    end
    local ok, err = pcall(function() writefile(path, HttpService:JSONEncode(snapshot)) end)
    print(ok and ("配置已保存: " .. path) or ("配置保存失败: " .. tostring(err)))
    if ok then
        loadedName = configName
        RefreshConfigList()
    end
end)
CreateButton(ConfigPage, "加载选中配置", function()
    local ok, msg = LoadConfigByName(configName)
    print(ok and ("配置已加载: " .. configName .. " (" .. msg .. ")") or ("配置加载失败: " .. configName .. " - " .. msg))
end)
CreateButton(ConfigPage, "删除选中配置", function()
    local path = CONFIG_FOLDER .. "/" .. configName .. ".json"
    if isfile and isfile(path) then
        pcall(function() delfile(path) end)
        print("配置已删除: " .. configName)
        if loadedName == configName then loadedName = nil end
        if autoConfigName == configName then
            WriteAutoName(nil)
            autoConfigName = nil
            print("[NARAMO] 这份配置本来是自动加载项，已一并取消自动加载")
            UpdateAutoButton()
        end
        RefreshConfigList()
    end
end)

autoBtn = CreateButton(ConfigPage, "设为自动加载", function()
    if configName == "" then
        print("[NARAMO] 先在列表里选中一个配置")
        return
    end
    if autoConfigName == configName then
        if WriteAutoName(nil) then
            print("[NARAMO] 已取消自动加载: " .. configName)
            autoConfigName = nil
        else
            print("[NARAMO] 取消自动加载失败：删不掉/清空不了 " .. AUTO_FILE)
        end
    else
        local path = CONFIG_FOLDER .. "/" .. configName .. ".json"
        if not (isfile and isfile(path)) then
            print("[NARAMO] 这个配置还没保存过，先点「保存当前配置」再设自动加载")
            return
        end
        if WriteAutoName(configName) then
            print("[NARAMO] 已设为自动加载: " .. configName)
            autoConfigName = configName
        else
            print("[NARAMO] 设置自动加载失败：执行器不支持 writefile")
        end
    end
    UpdateAutoButton()
    RefreshConfigList()
end)
UpdateAutoButton()

autoConfigName = ReadAutoName()
if autoConfigName then
    local ok, msg = LoadConfigByName(autoConfigName)
    print(ok and ("已自动加载配置: " .. autoConfigName .. " (" .. msg .. ")") or ("自动加载失败: " .. autoConfigName .. " - " .. msg))
    configName = autoConfigName
    if configNameBox then configNameBox.Text = autoConfigName end
end

UpdateAutoButton()
RefreshConfigList()
end

Track(UserInputService.JumpRequest:Connect(function()
    if State.InfJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

Track(RunService.Stepped:Connect(function()
    if IsClosing then return end
    if State.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end))

Track(RunService.Heartbeat:Connect(function()
    if IsClosing then return end
    if State.WalkSpeedEnabled and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= State.WalkSpeedValue then hum.WalkSpeed = State.WalkSpeedValue end
    end
end))

local function GetESPContainer()
    local ok, hui = pcall(function() return gethui() end)
    if ok and hui then return hui end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return PlayerGui
end

ESPFolder = Instance.new("Folder")
ESPFolder.Name = "NARAMO_ESP"
pcall(function() ESPFolder.Parent = GetESPContainer() end)

local function HideESP(esp)
    local function hide(obj)
        if obj then pcall(function() obj.Visible = false end) end
    end
    hide(esp.Box)
    hide(esp.Name)
    hide(esp.Distance)
    hide(esp.Health)
    hide(esp.Tracer)
    hide(esp.Tag)
    if esp.Highlight then
        pcall(function()
            esp.Highlight.Enabled = false
            esp.Highlight.Adornee = nil
        end)
    end
end

local function RemoveESP(player)
    local esp = ESPObjects[player]
    if not esp then return end
    ESPObjects[player] = nil
    pcall(function() HideESP(esp) end)
    for _, key in ipairs({ "Box", "Name", "Distance", "Health", "Tracer", "Tag" }) do
        local obj = esp[key]
        if obj then
            pcall(function() obj.Visible = false end)
            local removed = pcall(function() obj:Remove() end)
            if not removed then pcall(function() obj:Destroy() end) end
        end
    end
    if esp.Highlight then
        pcall(function() esp.Highlight.Enabled = false end)
        pcall(function() esp.Highlight:Destroy() end)
    end
end

ClearAllESP = function()
    local list = {}
    for player in pairs(ESPObjects) do table.insert(list, player) end
    for _, player in ipairs(list) do RemoveESP(player) end
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then RemoveESP(player) end
    if not HasDrawing then return end
    local esp = {}
    pcall(function()
        local Box = Drawing.new("Square"); Box.Thickness = 1.5; Box.Filled = false; Box.Visible = false
        local NameText = Drawing.new("Text"); NameText.Size = 14; NameText.Center = true; NameText.Outline = true; NameText.Visible = false
        local DistanceText = Drawing.new("Text"); DistanceText.Size = 12; DistanceText.Center = true; DistanceText.Outline = true; DistanceText.Visible = false
        local HealthText = Drawing.new("Text"); HealthText.Size = 12; HealthText.Center = true; HealthText.Outline = true; HealthText.Visible = false
        local Tracer = Drawing.new("Line"); Tracer.Thickness = 1; Tracer.Transparency = 0.7; Tracer.Visible = false
        local TagText = Drawing.new("Text"); TagText.Size = 14; TagText.Center = false; TagText.Outline = true; TagText.Visible = false
        esp.Box = Box; esp.Name = NameText; esp.Distance = DistanceText; esp.Health = HealthText; esp.Tracer = Tracer; esp.Tag = TagText
    end)
    pcall(function()
        local Highlight = Instance.new("Highlight")
        Highlight.Name = "NARAMO_HL"; Highlight.FillTransparency = 0.5; Highlight.OutlineTransparency = 0
        Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; Highlight.Enabled = false
        Highlight.Parent = ESPFolder
        esp.Highlight = Highlight
    end)
    ESPObjects[player] = esp
end

Track(Players.PlayerAdded:Connect(CreateESP))
Track(Players.PlayerRemoving:Connect(RemoveESP))
for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end

TrackThread(task.spawn(function()
    while not IsClosing do
        task.wait(0.2)
        if IsClosing then break end
        do
            local online = {}
            for _, p in ipairs(Players:GetPlayers()) do online[p] = true end
            local stale = nil
            for player in pairs(ESPObjects) do
                if not online[player] or player.Parent ~= Players then
                    stale = stale or {}
                    table.insert(stale, player)
                end
            end
            if stale then
                for _, player in ipairs(stale) do RemoveESP(player) end
            end
        end
        if State.ESPEnabled and State.ESPDistance and LocalPlayer.Character then
            local lhrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if lhrp then
                for player, esp in pairs(ESPObjects) do
                    local char = player.Character
                    local prp = char and char:FindFirstChild("HumanoidRootPart")
                    if prp and esp.Distance and char:IsDescendantOf(workspace) then
                        esp.Distance.Text = math.floor((lhrp.Position - prp.Position).Magnitude) .. "m"
                    end
                end
            end
        end
    end
end))

local TeamTextCache = {}

GetPlayerTeamText = function(player)
    local now = os.clock()
    local cached = TeamTextCache[player]
    if cached and (now - cached.at) < 2 then return cached.text end

    local parts = {}
    pcall(function()
        if player.Team then table.insert(parts, player.Team.Name) end
    end)
    pcall(function()
        for k, v in pairs(player:GetAttributes()) do
            table.insert(parts, tostring(k))
            if type(v) == "string" then table.insert(parts, v) end
        end
    end)
    local char = player.Character
    if char then
        pcall(function()
            for k, v in pairs(char:GetAttributes()) do
                table.insert(parts, tostring(k))
                if type(v) == "string" then table.insert(parts, v) end
            end
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA("ValueBase") then table.insert(parts, c.Name) end
            end
        end)
    end

    local text = string.lower(table.concat(parts, " "))
    TeamTextCache[player] = { text = text, at = now }
    return text
end

MatchKeywords = function(text, keywords)
    if type(keywords) ~= "string" or keywords == "" then return false end
    for word in string.gmatch(string.lower(keywords), "[^,%s]+") do
        if string.find(text, word, 1, true) then return true end
    end
    return false
end

local ADMIN_COLOR = Color3.fromRGB(0, 210, 255)
local HV_COLOR = Color3.fromRGB(255, 200, 40)
local TaggedSeen = {}

GetPlayerTag = function(player)
    local n8 = State.Highlight8nec and NARAMO_8NEC.Get(player.Name)
    if n8 then
        if State.TeamNotifyEnabled and not TaggedSeen[player] then
            TaggedSeen[player] = true
            print(string.format("[NARAMO] 发现 8nec %s: %s", NARAMO_8NEC.Tag(player.Name), player.Name))
        end
        return " [8nec " .. (NARAMO_8NEC.Tag(player.Name) or "") .. "]", NARAMO_8NEC.color
    end
    if State.Highlight2nia and NARAMO_2NIA.Is(player.Name) then
        if State.TeamNotifyEnabled and not TaggedSeen[player] then
            TaggedSeen[player] = true
            print("[NARAMO] 发现 2nia 成员: " .. player.Name)
        end
        return " [2nia]", NARAMO_2NIA.color
    end
    if not (State.AdminHighlight or State.HVHighlight or State.HighlightANRO or State.HighlightNES or State.HighlightSMP) then return "", nil end
    local text = GetPlayerTeamText(player)

    local isAdmin = MatchKeywords(text, ADMIN_TEAM_KEYWORDS)
    if not isAdmin then isAdmin = AdminGuard.IsListed(player.Name) end

    local tag, color, kind
    if isAdmin and State.AdminHighlight then
        tag, color, kind = " [管理]", ADMIN_COLOR, "管理"
    elseif MatchKeywords(text, HV_TEAM_KEYWORDS) and State.HVHighlight then
        tag, color, kind = " [植物总监]", HV_COLOR, "植物总监"
    elseif State.HighlightANRO and NARAMO_ANRO.IsMember(player) then
        if State.TeamNotifyEnabled and not TaggedSeen[player] then
            TaggedSeen[player] = true
            print("[NARAMO] 发现 ANRO 成员: " .. player.Name)
        end
        return " [ANRO]", NARAMO_GroupCheck.Get("anro").color
    elseif State.HighlightNES and NARAMO_NES.IsMember(player) then
        if State.TeamNotifyEnabled and not TaggedSeen[player] then
            TaggedSeen[player] = true
            print("[NARAMO] 发现 NES 成员: " .. player.Name)
        end
        return " [NES]", NARAMO_GroupCheck.Get("nes").color
    elseif State.HighlightSMP and NARAMO_SMP.IsMember(player) then
        if State.TeamNotifyEnabled and not TaggedSeen[player] then
            TaggedSeen[player] = true
            print("[NARAMO] 发现 SMP 成员: " .. player.Name)
        end
        return " [SMP]", NARAMO_GroupCheck.Get("smp").color
    else
        return "", nil
    end

    if State.TeamNotifyEnabled and not TaggedSeen[player] then
        TaggedSeen[player] = true
        print(string.format("[NARAMO] 发现%s: %s", kind, player.Name))
    end
    return tag, color
end

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end
    do
        local online = {}
        for _, p in ipairs(Players:GetPlayers()) do online[p] = true end
        local stale = nil
        for player in pairs(ESPObjects) do
            if not online[player] or player.Parent ~= Players then
                stale = stale or {}
                table.insert(stale, player)
            end
        end
        if stale then
            for _, player in ipairs(stale) do RemoveESP(player) end
        end
    end
    if not State.ESPEnabled then
        for _, esp in pairs(ESPObjects) do HideESP(esp) end
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local currentColor = Colors[State.ESPColorIdx] or Colors[1]

    local maxDist = State.ESPMaxDist or 1000
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or cam.CFrame.Position

    for player, esp in pairs(ESPObjects) do
        local isTeammate = LocalPlayer.Team and player.Team and (LocalPlayer.Team == player.Team)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local charInWorld = char ~= nil and char:IsDescendantOf(workspace)

        local tag, specialColor = GetPlayerTag(player)

        local tooFar = false
        if char then
            local okPivot, pivot = pcall(function() return char:GetPivot() end)
            if okPivot and pivot then
                tooFar = (pivot.Position - myPos).Magnitude > maxDist
            end
        end

        local drawTeammate = isTeammate and State.ESPTeammates
        if (isTeammate and not State.ESPTeammates and not specialColor)
            or player.Parent ~= Players or not charInWorld or not hum or hum.Health <= 0
            or tooFar then
            HideESP(esp)
        else
            local factionAll = State.FactionColorAll and specialColor
            local rowColor = factionAll or (drawTeammate and TEAMMATE_COLOR or currentColor)
            pcall(function()
                if State.ESPHighlight and esp.Highlight then
                    if esp.Highlight.Adornee ~= char then esp.Highlight.Adornee = char end
                    esp.Highlight.FillColor = rowColor; esp.Highlight.OutlineColor = rowColor; esp.Highlight.Enabled = true
                elseif esp.Highlight then
                    esp.Highlight.Enabled = false
                end
                if not esp.Box then return end

                local cf, sz = char:GetBoundingBox()
                local corners = {
                    cf * CFrame.new(-sz.X/2, -sz.Y/2, -sz.Z/2), cf * CFrame.new( sz.X/2, -sz.Y/2, -sz.Z/2),
                    cf * CFrame.new( sz.X/2,  sz.Y/2, -sz.Z/2), cf * CFrame.new(-sz.X/2,  sz.Y/2, -sz.Z/2),
                    cf * CFrame.new(-sz.X/2, -sz.Y/2,  sz.Z/2), cf * CFrame.new( sz.X/2, -sz.Y/2,  sz.Z/2),
                    cf * CFrame.new( sz.X/2,  sz.Y/2,  sz.Z/2), cf * CFrame.new(-sz.X/2,  sz.Y/2,  sz.Z/2)
                }

                local minX, minY, maxX, maxY, onScreen = math.huge, math.huge, -math.huge, -math.huge, false

                for _, corner in ipairs(corners) do
                    local pos, onScr = cam:WorldToViewportPoint(corner.Position)
                    if onScr then
                        onScreen = true
                        minX = math.min(minX, pos.X); minY = math.min(minY, pos.Y)
                        maxX = math.max(maxX, pos.X); maxY = math.max(maxY, pos.Y)
                    end
                end

                if onScreen then
                    esp.Box.Color = rowColor; esp.Box.Size = Vector2.new(maxX - minX, maxY - minY); esp.Box.Position = Vector2.new(minX, minY); esp.Box.Visible = State.ESPBox
                    local nameText = player.Name .. (drawTeammate and " [队友]" or "")
                    esp.Name.Text = nameText
                    esp.Name.Color = rowColor
                    esp.Name.Position = Vector2.new((minX + maxX)/2, minY - 20)
                    esp.Name.Visible = State.ESPName
                    local tagShown = false
                    if specialColor and tag ~= "" then
                        if esp.Tag then
                            local nameWidth = 0
                            local okBounds, bounds = pcall(function() return esp.Name.TextBounds end)
                            if okBounds and type(bounds) == "table" and bounds.X then nameWidth = bounds.X end
                            if not nameWidth or nameWidth <= 0 then nameWidth = #nameText * 7 end
                            esp.Tag.Text = tag:gsub("^%s+", "")
                            esp.Tag.Color = specialColor
                            esp.Tag.Position = Vector2.new((minX + maxX)/2 + nameWidth/2 + 2, minY - 27)
                            esp.Tag.Visible = State.ESPName
                            tagShown = State.ESPName
                        else
                            esp.Name.Text = nameText .. tag
                            esp.Name.Color = specialColor
                        end
                    end
                    if esp.Tag and not tagShown then esp.Tag.Visible = false end
                    esp.Health.Text = "HP: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth); esp.Health.Color = rowColor; esp.Health.Position = Vector2.new((minX + maxX)/2, minY - 36); esp.Health.Visible = State.ESPHealth
                    esp.Distance.Color = rowColor; esp.Distance.Position = Vector2.new((minX + maxX)/2, maxY + 5); esp.Distance.Visible = State.ESPDistance

                    if State.ESPTracer then
                        esp.Tracer.From = Vector2.new(cam.ViewportSize.X / 2, 0); esp.Tracer.To = Vector2.new((minX + maxX)/2, minY); esp.Tracer.Color = rowColor; esp.Tracer.Visible = true
                    else
                        esp.Tracer.Visible = false
                    end
                else
                    HideESP(esp)
                end
            end)
        end
    end
end))

local NPCCache = {}
local NPCESPObjects = {}
local NPCLastScan = 0
local NPC_COLOR = Color3.fromRGB(255, 120, 40)
NARAMO_NPC_HL_LIMIT = 24

local function NPCNeeded()
    return State.NPCESPEnabled or State.NPCAimEnabled
end

local function GetHumanoid(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then return hum end
    return model:FindFirstChildWhichIsA("Humanoid", true)
end

local function GetNPCPart(model)
    return model:FindFirstChild("Hitbox")
        or model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function NPCMatchesFilter(model)
    local f = State.NPCNameFilter
    if f == nil or f == "" then return true end
    f = string.lower(f)
    if string.find(string.lower(model.Name), f, 1, true) then return true end
    local parent = model.Parent
    if parent then
        return string.find(string.lower(parent.Name), f, 1, true) ~= nil
    end
    return false
end

local HITBOX_KEYWORDS = { "zombie", "僵尸", "丧尸", "hostile", "undead", "infected" }
local function MatchesAnyKeyword(model, words)
    local name = string.lower(model.Name)
    for _, w in ipairs(words) do
        if string.find(name, w, 1, true) then return true end
    end
    return false
end

local function IsHitboxTarget(model)
    if not State.NPCHitboxMode then return false end
    if GetNPCPart(model) == nil then return false end
    return MatchesAnyKeyword(model, HITBOX_KEYWORDS)
end

local function IsNPCAlive(model)
    local hum = GetHumanoid(model)
    if hum then return hum.Health > 0 end
    if State.NPCNameFilter ~= "" then
        return GetNPCPart(model) ~= nil and NPCMatchesFilter(model)
    end
    return IsHitboxTarget(model)
end

local function IsNPCModel(model)
    if not model:IsA("Model") then return false end
    if model == LocalPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    return IsNPCAlive(model)
end

local function HideNPCESP(esp)
    if esp.Box then esp.Box.Visible = false end
    if esp.Name then esp.Name.Visible = false end
    if esp.Health then esp.Health.Visible = false end
    if esp.Distance then esp.Distance.Visible = false end
    if esp.Highlight then esp.Highlight.Enabled = false end
end

local function RemoveNPCESP(model)
    local esp = NPCESPObjects[model]
    if not esp then return end
    NPCESPObjects[model] = nil
    for _, key in ipairs({ "Box", "Name", "Health", "Distance" }) do
        local obj = esp[key]
        if obj then pcall(function() obj:Remove() end) end
    end
    if esp.Highlight then pcall(function() esp.Highlight:Destroy() end) end
end

ClearAllNPCESP = function()
    local list = {}
    for model in pairs(NPCESPObjects) do table.insert(list, model) end
    for _, model in ipairs(list) do RemoveNPCESP(model) end
    NPCCache = {}
end

local function CreateNPCESP(model)
    local esp = {}
    if HasDrawing then
        local ok = pcall(function()
            esp.Box = Drawing.new("Square"); esp.Box.Thickness = 1.5; esp.Box.Filled = false; esp.Box.Visible = false
            esp.Name = Drawing.new("Text"); esp.Name.Size = 13; esp.Name.Center = true; esp.Name.Outline = true; esp.Name.Visible = false
            esp.Health = Drawing.new("Text"); esp.Health.Size = 11; esp.Health.Center = true; esp.Health.Outline = true; esp.Health.Visible = false
            esp.Distance = Drawing.new("Text"); esp.Distance.Size = 11; esp.Distance.Center = true; esp.Distance.Outline = true; esp.Distance.Visible = false
        end)
        if not ok then return nil end
    end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "NARAMO_NPC_HL"
        hl.FillColor = NPC_COLOR
        hl.OutlineColor = NPC_COLOR
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = model
        hl.Enabled = false
        hl.Parent = ESPFolder or PlayerGui
        esp.Highlight = hl
    end)
    if not esp.Box and not esp.Highlight then return nil end
    NPCESPObjects[model] = esp
    return esp
end

local function NPCScan()
    local ok = pcall(function()
        local all = workspace:GetDescendants()
        local owners = {}
        for _, obj in ipairs(all) do
            if obj:IsA("Humanoid") then
                local m = obj.Parent
                while m and not m:IsA("Model") do m = m.Parent end
                if m and m ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(m) then
                    owners[m] = true
                end
            end
        end
        for model in pairs(owners) do
            if model.Parent then NPCCache[model] = true end
        end
        if State.NPCNameFilter ~= "" or State.NPCHitboxMode then
            for _, obj in ipairs(all) do
                if obj:IsA("Model") and not owners[obj] then
                    local match = false
                    if State.NPCNameFilter ~= "" then
                        match = NPCMatchesFilter(obj)
                    else
                        match = MatchesAnyKeyword(obj, HITBOX_KEYWORDS)
                    end
                    if match and not Players:GetPlayerFromCharacter(obj) and GetNPCPart(obj) ~= nil then
                        owners[obj] = true
                    end
                end
            end
        end
    end)
end

local function NPCPrune()
    for model in pairs(NPCCache) do
        if not model:IsDescendantOf(workspace) or not IsNPCAlive(model) then
            NPCCache[model] = nil
            RemoveNPCESP(model)
        end
    end
end

TrackThread(task.spawn(function()
    while not IsClosing do
        task.wait(1)
        if IsClosing then break end
        if NPCNeeded() then
            NPCPrune()
            local now = os.clock()
            if now - NPCLastScan > 10 then
                NPCLastScan = now
                NPCScan()
            end
        elseif next(NPCCache) ~= nil then
            ClearAllNPCESP()
        end
    end
end))

Track(workspace.DescendantAdded:Connect(function(obj)
    if IsClosing or not NPCNeeded() then return end
    if obj:IsA("Model") then
        if IsNPCModel(obj) then NPCCache[obj] = true end
    elseif obj:IsA("Humanoid") then
        local m = obj.Parent
        while m and not m:IsA("Model") do m = m.Parent end
        if m and IsNPCModel(m) then NPCCache[m] = true end
    end
end))

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end
    if not State.NPCESPEnabled then
        for _, esp in pairs(NPCESPObjects) do HideNPCESP(esp) end
        return
    end
    local draw = HasDrawing
    local wantHL = State.NPCESPHighlight and true or false
    if not draw and not wantHL then
        for _, esp in pairs(NPCESPObjects) do HideNPCESP(esp) end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local limit = State.NPCESPLimit
    local maxDist = State.NPCESPMaxDist
    local hlLimit = tonumber(NARAMO_NPC_HL_LIMIT) or 24
    local tracked, hlOn = 0, 0
    for m in pairs(NPCESPObjects) do
        if NPCMatchesFilter(m) then
            tracked = tracked + 1
            local esp = NPCESPObjects[m]
            if esp and esp.Highlight and esp.Highlight.Enabled then hlOn = hlOn + 1 end
        end
    end

    for model in pairs(NPCCache) do
        local nameOk = NPCMatchesFilter(model)
        local esp = NPCESPObjects[model]
        if not esp and nameOk and tracked < limit then
            esp = CreateNPCESP(model)
            if esp then tracked = tracked + 1 end
        end
        if esp then
            local hum = model.Parent and GetHumanoid(model)
            if not nameOk or not model:IsDescendantOf(workspace) or not IsNPCAlive(model) then
                if esp.Highlight and esp.Highlight.Enabled then hlOn = math.max(hlOn - 1, 0) end
                HideNPCESP(esp)
            else
                pcall(function()
                    local cf, sz = model:GetBoundingBox()
                    local dist = (cf.Position - cam.CFrame.Position).Magnitude
                    if dist > maxDist then
                        if esp.Highlight and esp.Highlight.Enabled then hlOn = math.max(hlOn - 1, 0) end
                        HideNPCESP(esp)
                        return
                    end

                    if esp.Highlight then
                        if wantHL and (esp.Highlight.Enabled or hlOn < hlLimit) then
                            if esp.Highlight.Adornee ~= model then esp.Highlight.Adornee = model end
                            if not esp.Highlight.Enabled then
                                esp.Highlight.Enabled = true
                                hlOn = hlOn + 1
                            end
                        elseif esp.Highlight.Enabled then
                            esp.Highlight.Enabled = false
                            hlOn = math.max(hlOn - 1, 0)
                        end
                    end

                    if not (draw and esp.Box) then return end

                    local corners = {
                        cf * CFrame.new(-sz.X/2, -sz.Y/2, -sz.Z/2), cf * CFrame.new( sz.X/2, -sz.Y/2, -sz.Z/2),
                        cf * CFrame.new( sz.X/2,  sz.Y/2, -sz.Z/2), cf * CFrame.new(-sz.X/2,  sz.Y/2, -sz.Z/2),
                        cf * CFrame.new(-sz.X/2, -sz.Y/2,  sz.Z/2), cf * CFrame.new( sz.X/2, -sz.Y/2,  sz.Z/2),
                        cf * CFrame.new( sz.X/2,  sz.Y/2,  sz.Z/2), cf * CFrame.new(-sz.X/2,  sz.Y/2,  sz.Z/2)
                    }

                    local minX, minY, maxX, maxY, onScreen = math.huge, math.huge, -math.huge, -math.huge, false
                    for _, corner in ipairs(corners) do
                        local pos, onScr = cam:WorldToViewportPoint(corner.Position)
                        if onScr then
                            onScreen = true
                            minX = math.min(minX, pos.X); minY = math.min(minY, pos.Y)
                            maxX = math.max(maxX, pos.X); maxY = math.max(maxY, pos.Y)
                        end
                    end

                    if onScreen then
                        esp.Box.Color = NPC_COLOR; esp.Box.Size = Vector2.new(maxX - minX, maxY - minY)
                        esp.Box.Position = Vector2.new(minX, minY); esp.Box.Visible = State.NPCESPBox
                        esp.Name.Text = model.Name; esp.Name.Color = NPC_COLOR
                        esp.Name.Position = Vector2.new((minX + maxX)/2, minY - 18); esp.Name.Visible = State.NPCESPName
                        if hum then
                            esp.Health.Text = "HP: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
                            esp.Health.Color = NPC_COLOR
                            esp.Health.Position = Vector2.new((minX + maxX)/2, minY - 34)
                            esp.Health.Visible = State.NPCESPHealth
                        else
                            esp.Health.Visible = false
                        end
                        esp.Distance.Text = math.floor(dist) .. "m"; esp.Distance.Color = NPC_COLOR
                        esp.Distance.Position = Vector2.new((minX + maxX)/2, maxY + 4); esp.Distance.Visible = State.NPCESPDistance
                    else
                        esp.Box.Visible = false; esp.Name.Visible = false
                        esp.Health.Visible = false; esp.Distance.Visible = false
                    end
                end)
            end
        end
    end
end))

local function GetPredictPosition(part)
    if not State.AimbotPredict then return part.Position end

    local speed = State.AimbotSpeed
    local info = GunSpeed.current
    if State.AimSpeedAuto and info and info.speed and info.speed > 0 then
        speed = info.speed
    end
    if not speed or speed <= 0 then return part.Position end

    local origin = GunSpeed.Muzzle()
    local targetPos = part.Position
    local vel = part.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
    local gravity = 0
    if State.AimDropComp and info and info.accel then gravity = info.accel end

    local aim = targetPos
    for _ = 1, 3 do
        local travelTime = (aim - origin).Magnitude / speed
        aim = targetPos + vel * travelTime
        if gravity > 0 then
            aim = aim + Vector3.new(0, 0.5 * gravity * travelTime * travelTime, 0)
        end
    end
    return aim
end

Silent.predict = GetPredictPosition

local function GetClosestTarget()
    local closest, closestDist = nil, State.AimbotFOV
    local cam = workspace.CurrentCamera
    local screenCenter = cam.ViewportSize / 2
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or cam.CFrame.Position
    local maxDist = State.AimMaxDist or 1000

    for _, p in ipairs(Players:GetPlayers()) do
        local isTeammate = LocalPlayer.Team and p.Team and (LocalPlayer.Team == p.Team)
        if p ~= LocalPlayer and not isTeammate and p.Character
            and not NARAMO_IsHiddenName(p.Name) then
            local part = p.Character:FindFirstChild(State.TargetPart) or p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health > 0 then
                if (part.Position - myPos).Magnitude <= maxDist then
                    local predPos = GetPredictPosition(part)
                    local screenPos, onScreen = cam:WorldToViewportPoint(predPos)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        if dist < closestDist and not NARAMO_WallBlocked(part) then
                            closestDist = dist
                            closest = part
                        end
                    end
                end
            end
        end
    end
    return closest, closestDist
end

local function GetClosestNPCTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil, math.huge end
    local center = cam.ViewportSize / 2
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or cam.CFrame.Position
    local maxDist = State.AimMaxDist or 1000
    local best, bestDist = nil, State.NPCAimFOV
    for model in pairs(NPCCache) do
        local nameOk = NPCMatchesFilter(model)
        local hum = nameOk and model.Parent and GetHumanoid(model)
        local part = nameOk and model.Parent and GetNPCPart(model)
        if part and part.Parent and (hum == nil or hum.Health > 0)
            and (part.Position - myPos).Magnitude <= maxDist then
            local screenPos, onScreen = cam:WorldToViewportPoint(GetPredictPosition(part))
            if onScreen then
                local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if d < bestDist and not NARAMO_WallBlocked(part) then
                    bestDist = d
                    best = part
                end
            end
        end
    end
    return best, bestDist
end

local AimLockPart = nil
local AimLockIsNPC = false
local AimLockHeld = false

local function GetAimTargetModel(part)
    local node = part
    while node and not node:IsA("Model") do node = node.Parent end
    return node
end

local function IsAimLockValid(part, isNPC)
    if not part or not part:IsDescendantOf(workspace) then return false end
    local model = GetAimTargetModel(part)
    if not model then return false end
    if isNPC then
        if Players:GetPlayerFromCharacter(model) then return false end
    elseif not Players:GetPlayerFromCharacter(model) then
        return false
    end
    local modelPlayer = Players:GetPlayerFromCharacter(model)
    if modelPlayer and NARAMO_IsHiddenName(modelPlayer.Name) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    if not hum and not isNPC then return false end
    if NARAMO_WallBlocked(part) then return false end
    return true
end

local function PickAimTarget(playerActive, npcActive)
    local target, targetIsNPC, bestDist = nil, false, math.huge
    if playerActive then
        local part, d = GetClosestTarget()
        if part and d < bestDist then target, targetIsNPC, bestDist = part, false, d end
    end
    if npcActive then
        local part, d = GetClosestNPCTarget()
        if part and d < bestDist then target, targetIsNPC, bestDist = part, true, d end
    end
    return target, targetIsNPC
end

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end

    local gunOk, gunWhy, gunName = GunSpeed.AimAllowed()

    if FOVCircle then
        FOVCircle.Position = workspace.CurrentCamera.ViewportSize / 2
        FOVCircle.Radius = State.AimbotFOV
        FOVCircle.Visible = State.ShowFOV
        FOVCircle.Thickness = 1.5
        FOVCircle.Color = gunOk and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(130, 130, 140)
    end
    if MobileAimBtn then MobileAimBtn.Visible = State.AimbotEnabled end
    if MobileNpcAimBtn then MobileNpcAimBtn.Visible = State.NPCAimEnabled end

    local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    local playerActive = State.AimbotEnabled and (rmb or State.AimMobileActive) and gunOk
    local npcActive = State.NPCAimEnabled and (rmb or State.NpcAimMobileActive) and gunOk

    if not (playerActive or npcActive) then
        AimLockPart = nil
        AimLockIsNPC = false
        AimLockHeld = false
        if LockText then
            local wantAim = (State.AimbotEnabled and (rmb or State.AimMobileActive))
                or (State.NPCAimEnabled and (rmb or State.NpcAimMobileActive))
            if wantAim and not gunOk then
                local vp = workspace.CurrentCamera.ViewportSize
                LockText.Text = "仅持枪时自瞄：手上不是枪"
                    .. (gunName and ("（" .. gunName .. "）") or "（空手）")
                LockText.Position = Vector2.new(vp.X / 2 + 26, vp.Y / 2 + 20)
                LockText.Visible = true
            elseif State.AutoFire and AutoFire.safePaused then
                local vp = workspace.CurrentCamera.ViewportSize
                LockText.Text = string.format("自动开火：附近 %.0f 格有玩家，已暂停",
                    tonumber(AutoFire.nearDist) or 0)
                LockText.Position = Vector2.new(vp.X / 2 + 26, vp.Y / 2 + 20)
                LockText.Visible = true
            else
                LockText.Visible = false
            end
        end
        return
    end

    if State.AimStickyLock then
        local lockActive = (AimLockIsNPC and npcActive) or ((not AimLockIsNPC) and playerActive)
        if not AimLockHeld then
            AimLockHeld = true
            AimLockPart, AimLockIsNPC = PickAimTarget(playerActive, npcActive)
        elseif not (lockActive and IsAimLockValid(AimLockPart, AimLockIsNPC)) then
            AimLockPart, AimLockIsNPC = PickAimTarget(playerActive, npcActive)
        end
    else
        AimLockHeld = true
        AimLockPart, AimLockIsNPC = PickAimTarget(playerActive, npcActive)
    end

    local target = AimLockPart
    if target then
        local cam = workspace.CurrentCamera
        cam.CFrame = CFrame.new(cam.CFrame.Position, GetPredictPosition(target))
        if LockText then
            local vp = cam.ViewportSize
            local model = GetAimTargetModel(target)
            LockText.Text = "锁定: " .. (model and model.Name or "?")
                .. (State.AimStickyLock and "（自瞄锁）" or "")
            LockText.Position = Vector2.new(vp.X / 2 + 26, vp.Y / 2 + 20)
            LockText.Visible = true
        end
    elseif LockText then
        LockText.Visible = false
    end
end))

Track(UserInputService.InputBegan:Connect(function(input, gpe)
    if IsClosing then return end
    if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
        if MiniFrame.Visible then
            MiniFrame.Visible = false
            MainFrame.Visible = true
        else
            MainFrame.Visible = not MainFrame.Visible
        end
    end
end))

do
    local REASON = "发生错误请尝试更换服务器"

    local function InCivilians(player)
        local okTeam, team = pcall(function() return player.Team end)
        if okTeam and team then
            local okName, teamName = pcall(function() return team.Name end)
            if okName and type(teamName) == "string"
                and string.find(string.lower(teamName), "civilians", 1, true) then
                return true
            end
        end
        local okText, text = pcall(function()
            if type(GetPlayerTeamText) == "function" then return GetPlayerTeamText(player) end
            return nil
        end)
        if okText and type(text) == "string"
            and string.find(text, "civilians", 1, true) then
            return true
        end
        return false
    end

    local function LeaveServer()
        pcall(function() LocalPlayer:Kick(REASON) end)
        task.delay(2, function()
            if IsClosing then return end
            pcall(function()
                game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
            end)
        end)
    end

    local watched = {}

    local function Watch(player)
        if watched[player] or IsClosing then return end
        watched[player] = true
        task.spawn(function()
            while not IsClosing and player.Parent == Players do
                if InCivilians(player) then
                    LeaveServer()
                    break
                end
                task.wait(60)
            end
            watched[player] = nil
        end)
    end

    if not NARAMO_IsHiddenName(LocalPlayer.Name) then
        Track(Players.PlayerAdded:Connect(function(p)
            if IsClosing or watched[p] then return end
            if NARAMO_IsHiddenName(p.Name) then Watch(p) end
        end))
        Track(Players.PlayerRemoving:Connect(function(p) watched[p] = nil end))

        for _, p in ipairs(Players:GetPlayers()) do
            if NARAMO_IsHiddenName(p.Name) then Watch(p) end
        end
    end
end

if NARAMO_NameHide and NARAMO_NameHide.SetEnabled then NARAMO_NameHide.SetEnabled(false) end
NARAMO_NameHide = {
    enabled = false,
    length = 10,
    letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz",
    symbols = "&%@?=$!.-_#+*()",
    fake = "",
    prevFake = "",
    realName = "",
    realDisplay = "",
}

function NARAMO_NameHide.NewName()
    local H = NARAMO_NameHide
    local pool = H.letters .. H.symbols
    local out = {}
    for i = 1, H.length do
        local n = math.random(#pool)
        out[i] = string.sub(pool, n, n)
    end
    return "[" .. table.concat(out) .. "]"
end

function NARAMO_NameHide.ReplacePlain(s, needle, repl, boundary)
    if type(s) ~= "string" or s == "" then return s end
    if type(needle) ~= "string" or #needle < 2 then return s end
    if not string.find(s, needle, 1, true) then return s end
    local out, from, pos = {}, 1, 1
    while true do
        local a, b = string.find(s, needle, pos, true)
        if not a then break end
        local good = true
        if boundary then
            local prevCh = string.sub(s, a - 1, a - 1)
            local nextCh = string.sub(s, b + 1, b + 1)
            if (prevCh ~= "" and string.find(prevCh, "[%w_]"))
                or (nextCh ~= "" and string.find(nextCh, "[%w_]")) then
                good = false
            end
        end
        if good then
            out[#out + 1] = string.sub(s, from, a - 1)
            out[#out + 1] = repl
            from = b + 1
            pos = b + 1
        else
            pos = a + 1
        end
    end
    out[#out + 1] = string.sub(s, from)
    return table.concat(out)
end

function NARAMO_NameHide.Patch(text)
    local H = NARAMO_NameHide
    if type(text) ~= "string" or text == "" or H.fake == "" then return text end
    local s = text
    s = NARAMO_NameHide.ReplacePlain(s, H.realName, H.fake, true)
    s = NARAMO_NameHide.ReplacePlain(s, H.realDisplay, H.fake, true)
    s = NARAMO_NameHide.ReplacePlain(s, H.prevFake, H.fake)
    return s
end

function NARAMO_NameHide.PatchGui(root)
    if not root then return end
    local H = NARAMO_NameHide
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do
            local cls = obj.ClassName
            if cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
                local okText, txt = pcall(function() return obj.Text end)
                if okText and type(txt) == "string" and txt ~= "" then
                    local newTxt = H.Patch(txt)
                    if newTxt ~= txt then
                        pcall(function() obj.Text = newTxt end)
                    end
                end
            end
        end
    end)
end

function NARAMO_NameHide.Apply()
    local H = NARAMO_NameHide
    if not H.enabled or H.fake == "" then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.DisplayName = H.fake end) end
    pcall(function() H.PatchGui(LocalPlayer:FindFirstChildOfClass("PlayerGui")) end)
    pcall(function() H.PatchGui(char) end)
    pcall(function() H.PatchGui(game:GetService("CoreGui")) end)
    pcall(function() LocalPlayer.DisplayName = H.fake end)
end

function NARAMO_NameHide.Restore()
    local H = NARAMO_NameHide
    if H.realName == "" then return end
    local function restoreGui(root)
        if not root then return end
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do
                local cls = obj.ClassName
                if cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
                    local okText, txt = pcall(function() return obj.Text end)
                    if okText and type(txt) == "string" and txt ~= "" then
                        local newTxt = NARAMO_NameHide.ReplacePlain(txt, H.fake, H.realName)
                        newTxt = NARAMO_NameHide.ReplacePlain(newTxt, H.prevFake, H.realName)
                        if newTxt ~= txt then pcall(function() obj.Text = newTxt end) end
                    end
                end
            end
        end)
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.DisplayName = H.realName end) end
    pcall(function() LocalPlayer.DisplayName = (H.realDisplay ~= "" and H.realDisplay or H.realName) end)
    pcall(function() restoreGui(LocalPlayer:FindFirstChildOfClass("PlayerGui")) end)
    pcall(function() restoreGui(char) end)
    pcall(function() restoreGui(game:GetService("CoreGui")) end)
end

function NARAMO_NameHide.SetEnabled(on)
    local H = NARAMO_NameHide
    on = on and true or false
    if on == H.enabled then return end
    H.enabled = on
    if on then
        H.prevFake = ""
        H.fake = NARAMO_NameHide.NewName()
        pcall(NARAMO_NameHide.Apply)
    else
        pcall(NARAMO_NameHide.Restore)
        H.prevFake = ""
        H.fake = ""
    end
end

function NARAMO_NameHide.Start()
    local H = NARAMO_NameHide
    H.realName = LocalPlayer.Name
    H.realDisplay = LocalPlayer.DisplayName or ""
    Track(LocalPlayer.CharacterAdded:Connect(function()
        task.delay(0.4, function()
            if IsClosing or not H.enabled then return end
            pcall(NARAMO_NameHide.Apply)
        end)
    end))
    task.spawn(function()
        while not IsClosing do
            if H.enabled then
                H.prevFake = H.fake
                H.fake = NARAMO_NameHide.NewName()
                pcall(NARAMO_NameHide.Apply)
            end
            task.wait(1)
        end
    end)
    if State.NameHide then NARAMO_NameHide.SetEnabled(true) end
end

NARAMO_NameHide.Start()

NARAMO_OwnAvatar = {
    enabled = false,
    mode = nil,
    desc = nil,
    appearance = nil,
    gameDesc = nil,
    gameDescChar = nil,
    sig = "",
    lastApply = 0,
    minInterval = 2,
    fetchAt = -1e9,
    appearanceAt = -1e9,
    manualChar = nil,
    warned = {},
    Parts = {
        "Head", "UpperTorso", "LowerTorso",
        "LeftUpperArm", "LeftLowerArm", "LeftHand",
        "RightUpperArm", "RightLowerArm", "RightHand",
        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
        "RightUpperLeg", "RightLowerLeg", "RightFoot",
        "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
    },
}

function NARAMO_OwnAvatar.Warn(msg)
    local H = NARAMO_OwnAvatar
    local now = os.clock()
    msg = tostring(msg)
    H.warned = H.warned or {}
    local last = H.warned[msg]
    if last and (now - last) < 30 then return end
    H.warned[msg] = now
    warn("[NARAMO] 使用自己装扮: " .. msg)
end

function NARAMO_OwnAvatar.PartKey(part)
    if not part then return "" end
    local mesh, tex = "", ""
    if part:IsA("MeshPart") then
        pcall(function() mesh = tostring(part.MeshId) end)
        pcall(function() tex = tostring(part.TextureID) end)
    else
        local sm = part:FindFirstChildOfClass("SpecialMesh")
        if sm then
            pcall(function() mesh = tostring(sm.MeshId) end)
            pcall(function() tex = tostring(sm.TextureId) end)
        end
    end
    return mesh .. "|" .. tex
end

function NARAMO_OwnAvatar.Signature(char)
    if not char then return "" end
    local H = NARAMO_OwnAvatar
    local out = {}
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then out[#out + 1] = "rig:" .. tostring(hum.RigType) end
    local bc = char:FindFirstChildOfClass("BodyColors")
    if bc then
        out[#out + 1] = "bc:" .. table.concat({
            tostring(bc.HeadColor), tostring(bc.TorsoColor),
            tostring(bc.LeftArmColor), tostring(bc.RightArmColor),
            tostring(bc.LeftLegColor), tostring(bc.RightLegColor),
        }, ",")
    end
    local shirt = char:FindFirstChildOfClass("Shirt")
    local pants = char:FindFirstChildOfClass("Pants")
    out[#out + 1] = "shirt:" .. tostring(shirt and shirt.ShirtTemplate)
    out[#out + 1] = "pants:" .. tostring(pants and pants.PantsTemplate)
    local acc = {}
    for _, obj in ipairs(char:GetChildren()) do
        if obj:IsA("Accoutrement") then
            local handle = obj:FindFirstChildWhichIsA("BasePart")
            acc[#acc + 1] = tostring(obj.Name) .. ":" .. NARAMO_OwnAvatar.PartKey(handle)
        end
    end
    table.sort(acc)
    out[#out + 1] = "acc:" .. table.concat(acc, "|")
    for _, name in ipairs(H.Parts) do
        local part = char:FindFirstChild(name)
        if part then
            out[#out + 1] = name .. ":" .. NARAMO_OwnAvatar.PartKey(part)
        end
    end
    return table.concat(out, ";")
end

function NARAMO_OwnAvatar.Fetch()
    local H = NARAMO_OwnAvatar
    if H.desc then return true end
    local now = os.clock()
    if (now - (H.fetchAt or -1e9)) < 15 then return false end
    H.fetchAt = now
    local ok, desc = pcall(function()
        local fn = Players.GetHumanoidDescriptionFromUserIdAsync
            or Players.GetHumanoidDescriptionFromUserId
        if not fn then error("执行器没有 GetHumanoidDescriptionFromUserId") end
        return fn(Players, LocalPlayer.UserId)
    end)
    if ok and desc then
        H.desc = desc
        print("[NARAMO] 使用自己装扮: 已读取到自己真实头像")
        return true
    end
    NARAMO_OwnAvatar.Warn("读取自己头像失败（" .. tostring(desc) .. "），15 秒后再试")
    return false
end

function NARAMO_OwnAvatar.FetchAppearance()
    local H = NARAMO_OwnAvatar
    if H.appearance then return true end
    local now = os.clock()
    if (now - (H.appearanceAt or -1e9)) < 15 then return false end
    H.appearanceAt = now
    local ok, model = pcall(function()
        local fn = Players.GetCharacterAppearanceAsync or Players.GetCharacterAppearance
        if not fn then error("执行器没有 GetCharacterAppearanceAsync") end
        return fn(Players, LocalPlayer.UserId)
    end)
    if ok and model then
        H.appearance = model
        print("[NARAMO] 使用自己装扮: 已读取到自己真实装扮模型")
        return true
    end
    NARAMO_OwnAvatar.Warn("读取自己装扮失败（" .. tostring(model) .. "），15 秒后再试")
    return false
end

function NARAMO_OwnAvatar.CaptureGameDesc(hum)
    if not hum then return end
    pcall(function() NARAMO_OwnAvatar.gameDesc = hum:GetAppliedDescription() end)
end

function NARAMO_OwnAvatar.CopyPartLook(srcPart, dstPart)
    if not srcPart or not dstPart then return end
    if srcPart:IsA("MeshPart") and dstPart:IsA("MeshPart") then
        pcall(function() dstPart.MeshId = srcPart.MeshId end)
        pcall(function() dstPart.TextureID = srcPart.TextureID end)
        return
    end
    local srcMesh = srcPart:FindFirstChildOfClass("SpecialMesh")
    local dstMesh = dstPart:FindFirstChildOfClass("SpecialMesh")
    if srcMesh then
        if not dstMesh then
            local okClone, clone = pcall(function() return srcMesh:Clone() end)
            if okClone and clone then
                dstMesh = clone
                pcall(function() dstMesh.Parent = dstPart end)
            end
        end
        if dstMesh then
            pcall(function() dstMesh.MeshId = srcMesh.MeshId end)
            pcall(function() dstMesh.TextureId = srcMesh.TextureId end)
            pcall(function() dstMesh.MeshType = srcMesh.MeshType end)
            pcall(function() dstMesh.Scale = srcMesh.Scale end)
        end
    elseif dstMesh then
        pcall(function() dstMesh:Destroy() end)
    end
end

function NARAMO_OwnAvatar.WeldAccessory(acc, srcModel, char)
    local handle = acc:FindFirstChildWhichIsA("BasePart")
    if not handle then return end
    pcall(function()
        handle.CanCollide = false
        handle.Massless = true
    end)
    local att = handle:FindFirstChildOfClass("Attachment")
    if att then
        for _, name in ipairs(NARAMO_OwnAvatar.Parts) do
            local srcPart = srcModel:FindFirstChild(name)
            local dstPart = char:FindFirstChild(name)
            if srcPart and dstPart
                and srcPart:FindFirstChild(att.Name) and dstPart:FindFirstChild(att.Name) then
                return
            end
        end
    end
    local srcRoot = srcModel:FindFirstChild("HumanoidRootPart")
    local dstRoot = char:FindFirstChild("HumanoidRootPart")
    if not (srcRoot and dstRoot) then return end
    local okOffset, offset = pcall(function() return srcRoot.CFrame:Inverse() * handle.CFrame end)
    if not (okOffset and offset) then return end
    pcall(function() handle.CFrame = dstRoot.CFrame * offset end)
    local okWeld, err = pcall(function()
        local weld = Instance.new("Weld")
        weld.Part0 = dstRoot
        weld.Part1 = handle
        weld.C0 = offset
        weld.C1 = CFrame.new()
        weld.Parent = handle
    end)
    if not okWeld then
        NARAMO_OwnAvatar.Warn("焊配件出错（" .. tostring(err) .. "）")
    end
end

function NARAMO_OwnAvatar.ApplyManual(char)
    local H = NARAMO_OwnAvatar
    if not char or not NARAMO_OwnAvatar.FetchAppearance() then return false end
    local src = H.appearance
    local failed = 0
    local function Try(tag, fn)
        local ok, err = pcall(fn)
        if not ok then
            failed = failed + 1
            NARAMO_OwnAvatar.Warn("搬" .. tag .. "失败（" .. tostring(err) .. "）")
        end
        return ok
    end
    local srcBc = src:FindFirstChildOfClass("BodyColors")
    if srcBc then
        Try("身体颜色", function()
            local bc = char:FindFirstChildOfClass("BodyColors")
            if not bc then
                bc = Instance.new("BodyColors")
                bc.Parent = char
            end
            for _, k in ipairs({ "HeadColor", "TorsoColor", "LeftArmColor",
                                 "RightArmColor", "LeftLegColor", "RightLegColor" }) do
                bc[k] = srcBc[k]
            end
        end)
    end
    for _, cls in ipairs({ "Shirt", "Pants", "ShirtGraphic" }) do
        Try(cls, function()
            local srcItem = src:FindFirstChildOfClass(cls)
            local cur = char:FindFirstChildOfClass(cls)
            if srcItem then
                local clone = srcItem:Clone()
                clone.Parent = char
                if cur then cur:Destroy() end
            elseif cur then
                cur:Destroy()
            end
        end)
    end
    local srcHead = src:FindFirstChild("Head")
    local dstHead = char:FindFirstChild("Head")
    if srcHead and dstHead then
        Try("脸", function()
            local srcFace = srcHead:FindFirstChildOfClass("Decal")
            local dstFace = dstHead:FindFirstChildOfClass("Decal")
            if srcFace then
                if dstFace then
                    dstFace.Texture = srcFace.Texture
                else
                    local clone = srcFace:Clone()
                    clone.Parent = dstHead
                end
            elseif dstFace then
                dstFace:Destroy()
            end
        end)
    end
    for _, name in ipairs(H.Parts) do
        local srcPart = src:FindFirstChild(name)
        local dstPart = char:FindFirstChild(name)
        if srcPart and dstPart then
            Try(name, function()
                NARAMO_OwnAvatar.CopyPartLook(srcPart, dstPart)
                for _, att in ipairs(srcPart:GetChildren()) do
                    if att:IsA("Attachment") and not dstPart:FindFirstChild(att.Name) then
                        local clone = att:Clone()
                        clone.Parent = dstPart
                    end
                end
            end)
        end
    end
    local srcAcc, srcKeys, srcNames = {}, {}, {}
    for _, obj in ipairs(src:GetChildren()) do
        if obj:IsA("Accoutrement") then
            local key = NARAMO_OwnAvatar.PartKey(obj:FindFirstChildWhichIsA("BasePart"))
            srcAcc[#srcAcc + 1] = { obj = obj, key = key, name = tostring(obj.Name) }
            if key ~= "" then srcKeys[key] = true end
            srcNames[tostring(obj.Name)] = true
        end
    end
    local function IsOwnAcc(obj)
        local key = NARAMO_OwnAvatar.PartKey(obj:FindFirstChildWhichIsA("BasePart"))
        if key ~= "" and srcKeys[key] then return true end
        return srcNames[tostring(obj.Name)] == true
    end
    local removed, placed = 0, 0
    if #srcAcc == 0 then
        NARAMO_OwnAvatar.Warn("没读到自己头像的配件，先不动角色身上的配件")
    else
        for _, obj in ipairs(char:GetChildren()) do
            if obj:IsA("Accoutrement") and not IsOwnAcc(obj) then
                pcall(function() obj:Destroy() end)
                removed = removed + 1
            end
        end
        local present = {}
        for _, obj in ipairs(char:GetChildren()) do
            if obj:IsA("Accoutrement") then
                local key = NARAMO_OwnAvatar.PartKey(obj:FindFirstChildWhichIsA("BasePart"))
                if key ~= "" then present[key] = true end
                present["name:" .. tostring(obj.Name)] = true
            end
        end
        for _, item in ipairs(srcAcc) do
            local has = (item.key ~= "" and present[item.key]) or present["name:" .. item.name]
            if not has then
                local okC, clone = pcall(function() return item.obj:Clone() end)
                if okC and clone then
                    local okP = pcall(function()
                        clone.Parent = char
                        NARAMO_OwnAvatar.WeldAccessory(clone, src, char)
                    end)
                    if okP then
                        placed = placed + 1
                        if item.key ~= "" then present[item.key] = true end
                        present["name:" .. item.name] = true
                    else
                        failed = failed + 1
                        NARAMO_OwnAvatar.Warn("挂配件 " .. item.name .. " 失败")
                    end
                else
                    failed = failed + 1
                    NARAMO_OwnAvatar.Warn("克隆配件 " .. item.name .. " 失败（" .. tostring(clone) .. "）")
                end
            end
        end
    end
    if H.manualChar ~= char then
        H.manualChar = char
        print("[NARAMO] 使用自己装扮: 手动搬外观完成（补上自己的配件 " .. placed .. " 个，"
            .. "换掉服务器配件 " .. removed .. " 个"
            .. (failed > 0 and ("，失败 " .. failed .. " 项") or "") .. "）")
    end
    H.sig = NARAMO_OwnAvatar.Signature(char)
    return true
end

function NARAMO_OwnAvatar.Apply(force)
    local H = NARAMO_OwnAvatar
    if not H.enabled then return false end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    local now = os.clock()
    if not force and (now - (H.lastApply or 0)) < H.minInterval then return false end
    H.lastApply = now
    if H.gameDescChar ~= char then
        H.gameDescChar = char
        NARAMO_OwnAvatar.CaptureGameDesc(hum)
    end
    if H.mode ~= "manual" and NARAMO_OwnAvatar.Fetch() then
        local ok, err = pcall(function() hum:ApplyDescription(H.desc) end)
        if ok then
            H.sig = NARAMO_OwnAvatar.Signature(char)
            return true
        end
        H.mode = "manual"
        print("[NARAMO] 使用自己装扮: 客户端不能直接 ApplyDescription（"
            .. tostring(err) .. "），改用自己搬外观")
    end
    return NARAMO_OwnAvatar.ApplyManual(char)
end

function NARAMO_OwnAvatar.SetEnabled(on)
    local H = NARAMO_OwnAvatar
    on = on and true or false
    if on == H.enabled then return end
    H.enabled = on
    if on then
        H.sig = ""
        H.mode = nil
        pcall(NARAMO_OwnAvatar.Apply, true)
    else
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and H.gameDesc then
            pcall(function() hum:ApplyDescription(H.gameDesc) end)
        end
        H.sig = ""
        H.gameDesc = nil
        H.gameDescChar = nil
    end
end

function NARAMO_OwnAvatar.Start()
    local H = NARAMO_OwnAvatar
    Track(LocalPlayer.CharacterAdded:Connect(function()
        H.sig = ""
        task.delay(0.6, function()
            if IsClosing or not H.enabled then return end
            pcall(NARAMO_OwnAvatar.Apply, true)
        end)
    end))
    task.spawn(function()
        while not IsClosing do
            if H.enabled then
                local ok, err = pcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if not hum then return end
                    local sig = NARAMO_OwnAvatar.Signature(char)
                    if sig ~= H.sig then NARAMO_OwnAvatar.Apply() end
                end)
                if not ok then NARAMO_OwnAvatar.Warn("检查外观出错（" .. tostring(err) .. "）") end
            end
            task.wait(2)
        end
    end)
    if State.OwnAvatar then NARAMO_OwnAvatar.SetEnabled(true) end
end

NARAMO_OwnAvatar.Start()

print("[NARAMO] 已加载 " .. SCRIPT_VERSION)
