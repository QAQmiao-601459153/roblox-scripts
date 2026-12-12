if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SCRIPT_VERSION = "2026-12-12 r8 · 犯罪模拟器"

local State = {
    ESPEnabled = false, ESPPlayers = true, ESPBox = true, ESPName = true, ESPDistance = true, ESPHealth = false,
    ESPTracer = false, ESPHighlight = false, ESPColorIdx = 1,
    ESPMaxDist = 1000,
    ESPTeammates = false,
    LootESPEnabled = false, LootESPBox = true, LootESPName = true, LootESPDistance = true,
    LootESPValue = true, LootESPHighlight = false, LootValueFilterEnabled = false, LootValueFilterMin = 0,
    LootSpecialBlackCard = true, LootSpecialHeliKeys = true, LootSpecialNames = "",
    LootSpecialFrozenStar = true, LootSpecialWorkshopKey = true, LootSpecialSnowGlobe = true,
    LootSpecialGoldenSleighBell = true, LootSpecialNorthPoleCompass = true,
    LootESPMaxDist = 500, LootESPLimit = 60,
    LootNameFilter = "",
    ShowFOV = false, AimStickyLock = false,
    AimEnabled = false, PlayerAimEnabled = true, NPCAimEnabled = true,
    NPCESPEnabled = true, NPCESPLimit = 60, NPCESPMaxDist = 200, NPCNameFilter = "",
    NPCAimFOV = 200, NPCAimMaxDist = 200, NpcAimMobileActive = false,
    MobileAimPosX = -1, MobileAimPosY = -1,
    MeleeAuraEnabled = false, MeleeAuraRange = 8, MeleeAuraIntervalMs = 800,
    MeleeAuraShowRange = false, MeleeAuraShowTarget = true,
    MeleeAuraTargetNPC = true, MeleeAuraTargetPlayer = false,
}

local Colors = {
    Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 255, 50),
    Color3.fromRGB(50, 255, 50), Color3.fromRGB(200, 50, 255),
    Color3.fromRGB(255, 255, 255)
}
local TEAMMATE_COLOR = Color3.fromRGB(80, 230, 120)

local ESPObjects = {}
local CONFIG_FOLDER = "CRIME_Configs"
local IsClosing = false
local Connections = {}
local Threads = {}
local UIControls = {}
local ClearAllESP
local ClearAllNPCESP
local ClearAllLootESP
local LootDiagnostic
local MeleeAuraSelfCheck
local ClearAllMeleeDraw
local ESPFolder

local function Track(conn)
    table.insert(Connections, conn)
    return conn
end

local function TrackThread(co)
    table.insert(Threads, co)
    return co
end

local function SetControl(key, value)
    local setter = UIControls[key]
    if setter then
        local ok, err = pcall(setter, value)
        if not ok then warn("[犯罪模拟器] 控件刷新失败: " .. tostring(key) .. " -> " .. tostring(err)) end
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

local function ResetState()
    for k, v in pairs(DefaultState) do
        State[k] = DeepCopy(v)
    end
end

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
    print("[犯罪模拟器] 当前执行器不支持 Drawing，绘制/ESP/FOV 圈已禁用，其余功能正常")
end

pcall(function()
    if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CRIME_UI"; ScreenGui.ResetOnSpawn = false; ScreenGui.DisplayOrder = 2147483647
CRIME_GuiRef = ScreenGui

do
    local TOP_ORDER = 2147483647
    local Top = {
        enabled = true, order = TOP_ORDER, container = nil, applies = 0,
        raised = 0, lastRaise = 0, menuOpen = false,
    }
    CRIME_TopMost = Top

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
        pcall(function() print("[犯罪模拟器] 悬浮窗置顶: " .. text) end)
    end

    function Top.LowerRivals()
        local gui = CRIME_GuiRef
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
        local gui = CRIME_GuiRef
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
        local gui = CRIME_GuiRef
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
        local gui = CRIME_GuiRef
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
        local gui = CRIME_GuiRef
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
        pcall(function() print("[犯罪模拟器] 置顶自检:\n" .. table.concat(lines, "\n")) end)
        return lines
    end

    pcall(function()
        Track(game:GetService("GuiService"):GetPropertyChangedSignal("MenuIsOpen"):Connect(Top.SyncMenu))
    end)

    Track(PlayerGui.ChildAdded:Connect(function(obj)
        if IsClosing or obj == CRIME_GuiRef then return end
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
            print("[犯罪模拟器] 悬浮窗置顶: 容器=" .. tostring(ScreenGui.Parent and ScreenGui.Parent.Name or "?")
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

    CRIME_UIMoved = false

    function CRIME_ApplyUIScale()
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
        if not CRIME_UIMoved then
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

    CRIME_ApplyUIScale()

    pcall(function()
        Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            pcall(CRIME_ApplyUIScale)
        end))
    end)
    TrackThread(task.spawn(function()
        while not IsClosing do
            pcall(CRIME_ApplyUIScale)
            task.wait(1)
        end
    end))
end

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36); TitleBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22); TitleBar.BorderSizePixel = 0; TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -80, 1, 0); TitleText.Position = UDim2.new(0, 12, 0, 0); TitleText.BackgroundTransparency = 1
TitleText.Text = "犯罪模拟器"; TitleText.TextColor3 = Color3.fromRGB(230, 230, 240); TitleText.Font = Enum.Font.GothamBold; TitleText.TextSize = 16
TitleText.TextXAlignment = Enum.TextXAlignment.Left; TitleText.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28); CloseBtn.Position = UDim2.new(1, -34, 0, 4); CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50); CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"; CloseBtn.TextColor3 = Color3.new(1, 1, 1); CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 18; CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local MiniBtn = Instance.new("TextButton")
MiniBtn.Size = UDim2.new(0, 28, 0, 28); MiniBtn.Position = UDim2.new(1, -66, 0, 4); MiniBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 120); MiniBtn.BorderSizePixel = 0
MiniBtn.Text = "－"; MiniBtn.TextColor3 = Color3.new(1, 1, 1); MiniBtn.Font = Enum.Font.GothamBold; MiniBtn.TextSize = 16; MiniBtn.Parent = TitleBar
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(0, 6)

local function CleanupAndClose()
    if IsClosing then return end
    IsClosing = true

    for _, key in ipairs({ "ESPEnabled", "NPCESPEnabled", "NPCAimEnabled", "PlayerAimEnabled", "AimEnabled", "LootESPEnabled", "MeleeAuraEnabled", "ShowFOV", "AimStickyLock" }) do
        SetControl(key, false)
    end

    if ClearAllESP then ClearAllESP() end
    if ClearAllNPCESP then ClearAllNPCESP() end
    if ClearAllLootESP then ClearAllLootESP() end
    if ClearAllMeleeDraw then ClearAllMeleeDraw() end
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
    print("[犯罪模拟器] 已卸载：连接 / 线程 / Drawing 已全部清理")
end
CloseBtn.MouseButton1Click:Connect(CleanupAndClose)

local MiniFrame = Instance.new("Frame")
MiniFrame.Size = UDim2.new(0, 118, 0, 32); MiniFrame.Position = UDim2.new(0.5, -59, 0, 24)
MiniFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40); MiniFrame.BorderSizePixel = 0
MiniFrame.Active = true; MiniFrame.Visible = false; MiniFrame.Parent = ScreenGui
Instance.new("UICorner", MiniFrame).CornerRadius = UDim.new(0, 16)

local MiniLabel = Instance.new("TextLabel")
MiniLabel.Size = UDim2.new(1, 0, 1, 0); MiniLabel.BackgroundTransparency = 1
MiniLabel.Text = "犯罪模拟器"; MiniLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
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

    local LONG_PRESS_SECONDS = 0.3
    local DRAG_TOLERANCE = 14
    local pressToken = 0
    local pressInfo = nil
    local dragArmed = false
    local dragging = false

    local function ViewportSize()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize
        if not vp or vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1280, 720) end
        return vp
    end

    local function ClampPosition(x, y)
        local vp = ViewportSize()
        local size = btn.AbsoluteSize
        local w = (size and size.X and size.X > 0) and size.X or 120
        local h = (size and size.Y and size.Y > 0) and size.Y or 44
        x = math.clamp(x, 0, math.max(vp.X - w, 0))
        y = math.clamp(y, 0, math.max(vp.Y - h, 0))
        return x, y
    end

    local function RefreshLabel()
        btn.Text = label .. (State[stateKey] and ": 开" or ": 关")
    end

    local function ApplySavedPosition()
        local x = tonumber(State.MobileAimPosX)
        local y = tonumber(State.MobileAimPosY)
        if not x or not y or x < 0 or y < 0 then return end
        x, y = ClampPosition(x, y)
        State.MobileAimPosX = x
        State.MobileAimPosY = y
        btn.Position = UDim2.new(0, x, 0, y)
    end

    local function SetDragVisual(active)
        btn.BackgroundTransparency = active and 0.35 or 0.1
        if active then
            btn.Text = label .. ": 拖动中…"
        else
            RefreshLabel()
        end
    end

    UIControls["MobileAimPosX"] = function(v)
        local n = tonumber(v)
        if not n then return end
        State.MobileAimPosX = n
        if tonumber(State.MobileAimPosY) then ApplySavedPosition() end
    end
    UIControls["MobileAimPosY"] = function(v)
        local n = tonumber(v)
        if not n then return end
        State.MobileAimPosY = n
        if tonumber(State.MobileAimPosX) then ApplySavedPosition() end
    end

    local function BeginPress(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        pressToken = pressToken + 1
        local token = pressToken
        pressInfo = {
            clock = os.clock(),
            pos = Vector2.new(input.Position.X, input.Position.Y),
            abs = btn.AbsolutePosition,
        }
        dragArmed = false
        dragging = false
        task.delay(LONG_PRESS_SECONDS, function()
            if pressToken ~= token or not pressInfo then return end
            if os.clock() - pressInfo.clock < LONG_PRESS_SECONDS * 0.7 then return end
            dragArmed = true
            if not dragging then
                btn.Text = label .. ": 可拖动"
                btn.BackgroundTransparency = 0.35
            end
        end)
    end

    local function MovePress(input)
        if not pressInfo then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local dx = input.Position.X - pressInfo.pos.X
        local dy = input.Position.Y - pressInfo.pos.Y
        if not dragging then
            if not dragArmed and math.abs(dx) <= DRAG_TOLERANCE and math.abs(dy) <= DRAG_TOLERANCE then return end
            dragging = true
            SetDragVisual(true)
        end
        local x, y = ClampPosition(pressInfo.abs.X + dx, pressInfo.abs.Y + dy)
        btn.Position = UDim2.new(0, x, 0, y)
    end

    local function EndPress(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local wasDragging = dragging
        local wasArmed = dragArmed
        pressToken = pressToken + 1
        pressInfo = nil
        dragging = false
        dragArmed = false
        SetDragVisual(false)
        if wasDragging then
            State.MobileAimPosX = btn.Position.X.Offset
            State.MobileAimPosY = btn.Position.Y.Offset
        elseif not wasArmed then
            State[stateKey] = not State[stateKey]
            RefreshLabel()
            btn.BackgroundColor3 = State[stateKey] and Color3.fromRGB(180, 60, 60) or Color3.fromRGB(45, 45, 55)
        end
    end

    btn.InputBegan:Connect(BeginPress)
    btn.InputChanged:Connect(MovePress)
    btn.InputEnded:Connect(EndPress)

    pcall(function()
        Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if IsClosing then return end
            ApplySavedPosition()
        end))
    end)

    ApplySavedPosition()
    return btn
end

local MobileNpcAimBtn = MakeMobileAimButton("自瞄", 40, "NpcAimMobileActive")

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
                pcall(CRIME_ApplyUIScale)
            end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 2 or math.abs(delta.Y) > 2 then CRIME_UIMoved = true end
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

CreateIntroLabel(IntroPage, "犯罪模拟器", Color3.fromRGB(235, 235, 245), true)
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
        print("[犯罪模拟器] QQ 交流群群号已复制: " .. QQ_GROUP)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "QQ 交流群",
                Text = "群号 " .. QQ_GROUP .. " 已复制到剪贴板",
                Duration = 3,
            })
        end)
    else
        copyBtn.Text = "执行器不支持剪贴板，群号：" .. QQ_GROUP
        print("[犯罪模拟器] 当前执行器没有剪贴板 API，群号: " .. QQ_GROUP)
    end
    task.delay(2, function()
        if copyBtn and copyBtn.Parent then copyBtn.Text = "点击复制QQ交流群群号" end
    end)
end)
end

local MainPage = CreatePage("主要")
CreateToggle(MainPage, "近战杀戮光环 (直调 AxeHit, 不转视角)", "MeleeAuraEnabled", State.MeleeAuraEnabled, function(v)
    State.MeleeAuraEnabled = v
    print(v and "[犯罪模拟器] 近战光环: 已开启（需要手持 Axe）" or "[犯罪模拟器] 近战光环: 已关闭")
end)
CreateToggle(MainPage, "近战光环打 NPC", "MeleeAuraTargetNPC", State.MeleeAuraTargetNPC, function(v) State.MeleeAuraTargetNPC = v end)
CreateToggle(MainPage, "近战光环打玩家", "MeleeAuraTargetPlayer", State.MeleeAuraTargetPlayer, function(v) State.MeleeAuraTargetPlayer = v end)
CreateSlider(MainPage, "近战光环范围 (studs, 最大 8)", "MeleeAuraRange", 3, 8, State.MeleeAuraRange, function(v) State.MeleeAuraRange = v end)
CreateToggle(MainPage, "绘制近战光环范围 (脚底圈)", "MeleeAuraShowRange", State.MeleeAuraShowRange, function(v) State.MeleeAuraShowRange = v end)
CreateToggle(MainPage, "绘制近战光环攻击目标 (点)", "MeleeAuraShowTarget", State.MeleeAuraShowTarget, function(v) State.MeleeAuraShowTarget = v end)
CreateSlider(MainPage, "近战光环间隔 (毫秒)", "MeleeAuraIntervalMs", 700, 2000, State.MeleeAuraIntervalMs, function(v) State.MeleeAuraIntervalMs = v end)
CreateButton(MainPage, "近战光环自检 (手持 / 远程 / 最近目标)", function()
    if MeleeAuraSelfCheck then MeleeAuraSelfCheck() else print("[犯罪模拟器] 近战光环模块还没就绪") end
end)

local DrawPage = CreatePage("绘制")
CreateToggle(DrawPage, "开启绘制", "ESPEnabled", State.ESPEnabled, function(v) State.ESPEnabled = v end)
CreateToggle(DrawPage, "绘制玩家", "ESPPlayers", State.ESPPlayers, function(v) State.ESPPlayers = v end)
CreateToggle(DrawPage, "绘制 NPC", "NPCESPEnabled", State.NPCESPEnabled, function(v) State.NPCESPEnabled = v end)
CreateToggle(DrawPage, "高亮透视", "ESPHighlight", State.ESPHighlight, function(v) State.ESPHighlight = v end)
CreateToggle(DrawPage, "方框", "ESPBox", State.ESPBox, function(v) State.ESPBox = v end)
CreateToggle(DrawPage, "名字", "ESPName", State.ESPName, function(v) State.ESPName = v end)
CreateToggle(DrawPage, "血量", "ESPHealth", State.ESPHealth, function(v) State.ESPHealth = v end)
CreateToggle(DrawPage, "距离", "ESPDistance", State.ESPDistance, function(v) State.ESPDistance = v end)
CreateToggle(DrawPage, "天线", "ESPTracer", State.ESPTracer, function(v) State.ESPTracer = v end)
CreateToggle(DrawPage, "绘制队友", "ESPTeammates", State.ESPTeammates, function(v) State.ESPTeammates = v end)
CreateButton(DrawPage, "切换颜色", function() State.ESPColorIdx = (State.ESPColorIdx % #Colors) + 1 end)
CreateSlider(DrawPage, "最远绘制距离 (studs)", "ESPMaxDist", 100, 5000, State.ESPMaxDist, function(v) State.ESPMaxDist = v end)
CreateSlider(DrawPage, "NPC 最远显示距离", "NPCESPMaxDist", 50, 3000, State.NPCESPMaxDist, function(v) State.NPCESPMaxDist = v end)
CreateSlider(DrawPage, "NPC 最多显示数量", "NPCESPLimit", 1, 200, State.NPCESPLimit, function(v) State.NPCESPLimit = v end)
CreateInput(DrawPage, "NPC 只看名字包含…(留空=全部，回车生效)", function(text)
    State.NPCNameFilter = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
end)

local LootPage = CreatePage("变卖物")
CreateToggle(LootPage, "绘制变卖物 (可出售战利品)", "LootESPEnabled", State.LootESPEnabled, function(v) State.LootESPEnabled = v end)
CreateToggle(LootPage, "变卖物方框", "LootESPBox", State.LootESPBox, function(v) State.LootESPBox = v end)
CreateToggle(LootPage, "变卖物名字", "LootESPName", State.LootESPName, function(v) State.LootESPName = v end)
CreateToggle(LootPage, "变卖物距离", "LootESPDistance", State.LootESPDistance, function(v) State.LootESPDistance = v end)
CreateToggle(LootPage, "变卖物价格", "LootESPValue", State.LootESPValue, function(v) State.LootESPValue = v end)
CreateToggle(LootPage, "变卖物价值过滤", "LootValueFilterEnabled", State.LootValueFilterEnabled, function(v) State.LootValueFilterEnabled = v end)
CreateSlider(LootPage, "变卖物最低价值 (0=不过滤)", "LootValueFilterMin", 0, 50000, State.LootValueFilterMin, function(v) State.LootValueFilterMin = v end)
CreateToggle(LootPage, "变卖物高亮绘制", "LootESPHighlight", State.LootESPHighlight, function(v) State.LootESPHighlight = v end)
CreateToggle(LootPage, "特别绘制·黑卡", "LootSpecialBlackCard", State.LootSpecialBlackCard, function(v) State.LootSpecialBlackCard = v end)
CreateToggle(LootPage, "特别绘制·直升机钥匙", "LootSpecialHeliKeys", State.LootSpecialHeliKeys, function(v) State.LootSpecialHeliKeys = v end)
CreateToggle(LootPage, "特别绘制·冰冻之星", "LootSpecialFrozenStar", State.LootSpecialFrozenStar, function(v) State.LootSpecialFrozenStar = v end)
CreateToggle(LootPage, "特别绘制·工作坊钥匙", "LootSpecialWorkshopKey", State.LootSpecialWorkshopKey, function(v) State.LootSpecialWorkshopKey = v end)
CreateToggle(LootPage, "特别绘制·雪景球", "LootSpecialSnowGlobe", State.LootSpecialSnowGlobe, function(v) State.LootSpecialSnowGlobe = v end)
CreateToggle(LootPage, "特别绘制·黄金雪橇铃铛", "LootSpecialGoldenSleighBell", State.LootSpecialGoldenSleighBell, function(v) State.LootSpecialGoldenSleighBell = v end)
CreateToggle(LootPage, "特别绘制·北极指南针", "LootSpecialNorthPoleCompass", State.LootSpecialNorthPoleCompass, function(v) State.LootSpecialNorthPoleCompass = v end)
CreateInput(LootPage, "特别绘制·自定义名字…(逗号分隔, 留空=不加)", function(text)
    State.LootSpecialNames = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
end)
CreateSlider(LootPage, "变卖物最远距离 (studs)", "LootESPMaxDist", 50, 3000, State.LootESPMaxDist, function(v) State.LootESPMaxDist = v end)
CreateSlider(LootPage, "变卖物最多显示数量", "LootESPLimit", 1, 200, State.LootESPLimit, function(v) State.LootESPLimit = v end)
CreateInput(LootPage, "只看变卖物名字包含…(留空=自动识别)", function(text)
    State.LootNameFilter = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
end)
CreateButton(LootPage, "变卖物诊断 (打印候选物品)", function()
    if LootDiagnostic then LootDiagnostic() else print("[犯罪模拟器] 变卖物模块还没就绪") end
end)

local AimPage = CreatePage("自瞄")
CreateToggle(AimPage, "开启自瞄 (按住右键 / 移动端悬浮按钮)", "AimEnabled", State.AimEnabled, function(v)
    State.AimEnabled = v
    if not v then
        State.NpcAimMobileActive = false
        MobileNpcAimBtn.Text = "自瞄: 关"
        MobileNpcAimBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    end
end)
CreateToggle(AimPage, "自瞄玩家", "PlayerAimEnabled", State.PlayerAimEnabled, function(v) State.PlayerAimEnabled = v end)
CreateToggle(AimPage, "自瞄 NPC", "NPCAimEnabled", State.NPCAimEnabled, function(v) State.NPCAimEnabled = v end)
CreateToggle(AimPage, "显示 FOV 圈", "ShowFOV", State.ShowFOV, function(v) State.ShowFOV = v end)
CreateToggle(AimPage, "自瞄锁 (锁定目标后不再换人)", "AimStickyLock", State.AimStickyLock, function(v) State.AimStickyLock = v end)
CreateSlider(AimPage, "自瞄范围 (同时是 FOV 圈大小)", "NPCAimFOV", 20, 800, State.NPCAimFOV, function(v) State.NPCAimFOV = v end)
CreateSlider(AimPage, "自瞄最远距离 (studs)", "NPCAimMaxDist", 50, 1000, State.NPCAimMaxDist, function(v) State.NPCAimMaxDist = v end)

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
    for k, v in pairs(data) do
        if UIControls[k] then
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
    print("[犯罪模拟器] 已选中配置: " .. configName .. "（点「加载选中配置」才会应用）")
end

CreateButton(ConfigPage, "刷新配置列表", function()
    local n = RefreshConfigList()
    print("[犯罪模拟器] 配置列表已刷新，共 " .. tostring(n) .. " 个")
end)

CreateButton(ConfigPage, "保存当前配置", function()
    local path = CONFIG_FOLDER .. "/" .. configName .. ".json"
    if not writefile then
        print("[犯罪模拟器] 配置保存失败：执行器不支持 writefile")
        return
    end
    if loadedName ~= configName then
        print("[犯罪模拟器] 提醒：当前界面状态来自「" .. tostring(loadedName or "未加载")
            .. "」，保存会用它覆盖「" .. configName .. "」")
    end
    local snapshot = {}
    for k, v in pairs(State) do snapshot[k] = v end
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
            print("[犯罪模拟器] 这份配置本来是自动加载项，已一并取消自动加载")
            UpdateAutoButton()
        end
        RefreshConfigList()
    end
end)

autoBtn = CreateButton(ConfigPage, "设为自动加载", function()
    if configName == "" then
        print("[犯罪模拟器] 先在列表里选中一个配置")
        return
    end
    if autoConfigName == configName then
        if WriteAutoName(nil) then
            print("[犯罪模拟器] 已取消自动加载: " .. configName)
            autoConfigName = nil
        else
            print("[犯罪模拟器] 取消自动加载失败：删不掉/清空不了 " .. AUTO_FILE)
        end
    else
        local path = CONFIG_FOLDER .. "/" .. configName .. ".json"
        if not (isfile and isfile(path)) then
            print("[犯罪模拟器] 这个配置还没保存过，先点「保存当前配置」再设自动加载")
            return
        end
        if WriteAutoName(configName) then
            print("[犯罪模拟器] 已设为自动加载: " .. configName)
            autoConfigName = configName
        else
            print("[犯罪模拟器] 设置自动加载失败：执行器不支持 writefile")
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

local function GetESPContainer()
    local ok, hui = pcall(function() return gethui() end)
    if ok and hui then return hui end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return PlayerGui
end

ESPFolder = Instance.new("Folder")
ESPFolder.Name = "CRIME_ESP"
pcall(function() ESPFolder.Parent = GetESPContainer() end)

local function HideESP(esp)
    if esp.Box then esp.Box.Visible = false end
    if esp.Name then esp.Name.Visible = false end
    if esp.Distance then esp.Distance.Visible = false end
    if esp.Health then esp.Health.Visible = false end
    if esp.Tracer then esp.Tracer.Visible = false end
    if esp.Highlight then esp.Highlight.Enabled = false end
end

local function RemoveESP(player)
    local esp = ESPObjects[player]
    if not esp then return end
    ESPObjects[player] = nil
    for _, key in ipairs({ "Box", "Name", "Distance", "Health", "Tracer" }) do
        local obj = esp[key]
        if obj then pcall(function() obj:Remove() end) end
    end
    if esp.Highlight then pcall(function() esp.Highlight:Destroy() end) end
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
        esp.Box = Box; esp.Name = NameText; esp.Distance = DistanceText; esp.Health = HealthText; esp.Tracer = Tracer
    end)
    pcall(function()
        local Highlight = Instance.new("Highlight")
        Highlight.Name = "CRIME_HL"; Highlight.FillTransparency = 0.5; Highlight.OutlineTransparency = 0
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
        if State.ESPEnabled and State.ESPDistance and LocalPlayer.Character then
            local lhrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if lhrp then
                for player, esp in pairs(ESPObjects) do
                    local char = player.Character
                    local prp = char and char:FindFirstChild("HumanoidRootPart")
                    if prp and esp.Distance then
                        esp.Distance.Text = math.floor((lhrp.Position - prp.Position).Magnitude) .. "m"
                    end
                end
            end
        end
    end
end))

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end
    if not (State.ESPEnabled and State.ESPPlayers) then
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


        local tooFar = false
        if char then
            local okPivot, pivot = pcall(function() return char:GetPivot() end)
            if okPivot and pivot then
                tooFar = (pivot.Position - myPos).Magnitude > maxDist
            end
        end

        local drawTeammate = isTeammate and State.ESPTeammates
        if (isTeammate and not State.ESPTeammates)
            or tooFar or not char or not hum or hum.Health <= 0 then
            HideESP(esp)
        else
            local rowColor = drawTeammate and TEAMMATE_COLOR or currentColor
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
CRIME_NPC_HL_LIMIT = 24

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

local function IsNPCAlive(model)
    local hum = GetHumanoid(model)
    if hum then return hum.Health > 0 end
    return false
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
    if esp.Tracer then esp.Tracer.Visible = false end
    if esp.Highlight then esp.Highlight.Enabled = false end
end

local function RemoveNPCESP(model)
    local esp = NPCESPObjects[model]
    if not esp then return end
    NPCESPObjects[model] = nil
    for _, key in ipairs({ "Box", "Name", "Health", "Distance", "Tracer" }) do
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
            esp.Tracer = Drawing.new("Line"); esp.Tracer.Thickness = 1; esp.Tracer.Transparency = 0.7; esp.Tracer.Visible = false
        end)
        if not ok then return nil end
    end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "CRIME_NPC_HL"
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
    pcall(function()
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
    if not (State.ESPEnabled and State.NPCESPEnabled) then
        for _, esp in pairs(NPCESPObjects) do HideNPCESP(esp) end
        return
    end
    local draw = HasDrawing
    local wantHL = State.ESPHighlight and true or false
    if not draw and not wantHL then
        for _, esp in pairs(NPCESPObjects) do HideNPCESP(esp) end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local limit = State.NPCESPLimit
    local maxDist = State.NPCESPMaxDist
    local hlLimit = tonumber(CRIME_NPC_HL_LIMIT) or 24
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
                        esp.Box.Position = Vector2.new(minX, minY); esp.Box.Visible = State.ESPBox
                        esp.Name.Text = model.Name; esp.Name.Color = NPC_COLOR
                        esp.Name.Position = Vector2.new((minX + maxX)/2, minY - 18); esp.Name.Visible = State.ESPName
                        if hum then
                            esp.Health.Text = "HP: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
                            esp.Health.Color = NPC_COLOR
                            esp.Health.Position = Vector2.new((minX + maxX)/2, minY - 34)
                            esp.Health.Visible = State.ESPHealth
                        else
                            esp.Health.Visible = false
                        end
                        esp.Distance.Text = math.floor(dist) .. "m"; esp.Distance.Color = NPC_COLOR
                        esp.Distance.Position = Vector2.new((minX + maxX)/2, maxY + 4); esp.Distance.Visible = State.ESPDistance
                        if State.ESPTracer and esp.Tracer then
                            esp.Tracer.From = Vector2.new(cam.ViewportSize.X / 2, 0); esp.Tracer.To = Vector2.new((minX + maxX)/2, minY); esp.Tracer.Color = NPC_COLOR; esp.Tracer.Visible = true
                        elseif esp.Tracer then
                            esp.Tracer.Visible = false
                        end
                    else
                        esp.Box.Visible = false; esp.Name.Visible = false
                        esp.Health.Visible = false; esp.Distance.Visible = false
                        if esp.Tracer then esp.Tracer.Visible = false end
                    end
                end)
            end
        end
    end
end))

local function GetClosestAimTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil, math.huge end
    local center = cam.ViewportSize / 2
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or cam.CFrame.Position
    local maxDist = tonumber(State.NPCAimMaxDist) or 1000
    local best, bestDist = nil, State.NPCAimFOV
    if State.NPCAimEnabled then
    for model in pairs(NPCCache) do
        local nameOk = NPCMatchesFilter(model)
        local hum = nameOk and model.Parent and GetHumanoid(model)
        local part = nameOk and model.Parent and GetNPCPart(model)
        if part and part.Parent and (hum == nil or hum.Health > 0)
            and (part.Position - myPos).Magnitude <= maxDist then
            local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
            if onScreen then
                local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = part
                end
            end
        end
    end
    end
    if State.PlayerAimEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local sameTeam = LocalPlayer.Team and player.Team and (LocalPlayer.Team == player.Team)
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not sameTeam and char and hum and hum.Health > 0 then
                    local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
                    if part and (part.Position - myPos).Magnitude <= maxDist then
                        local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if d < bestDist then
                                bestDist = d
                                best = part
                            end
                        end
                    end
                end
            end
        end
    end
    return best, bestDist
end

local AimLockPart = nil
local AimLockHeld = false

local function GetAimTargetModel(part)
    local node = part
    while node and not node:IsA("Model") do node = node.Parent end
    return node
end

local function IsAimLockValid(part)
    if not part or not part:IsDescendantOf(workspace) then return false end
    local model = GetAimTargetModel(part)
    if not model then return false end
    local player = Players:GetPlayerFromCharacter(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if player then
        if not State.PlayerAimEnabled then return false end
    else
        if not State.NPCAimEnabled then return false end
        if not NPCMatchesFilter(model) then return false end
    end
    if hum and hum.Health <= 0 then return false end
    local cam = workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or (cam and cam.CFrame.Position)
    if myPos and (part.Position - myPos).Magnitude > (tonumber(State.NPCAimMaxDist) or 1000) then
        return false
    end
    return true
end

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end
    local cam = workspace.CurrentCamera
    if not cam then return end

    if FOVCircle then
        FOVCircle.Position = cam.ViewportSize / 2
        FOVCircle.Radius = State.NPCAimFOV
        FOVCircle.Visible = State.ShowFOV
        FOVCircle.Thickness = 1.5
        FOVCircle.Color = Color3.fromRGB(0, 255, 150)
    end
    if MobileNpcAimBtn then MobileNpcAimBtn.Visible = State.AimEnabled and (State.NPCAimEnabled or State.PlayerAimEnabled) end

    local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    local aimActive = State.AimEnabled and (State.NPCAimEnabled or State.PlayerAimEnabled) and (rmb or State.NpcAimMobileActive)

    if not aimActive then
        AimLockPart = nil
        AimLockHeld = false
        if LockText then LockText.Visible = false end
        return
    end

    if State.AimStickyLock then
        if not AimLockHeld then
            AimLockHeld = true
            AimLockPart = GetClosestAimTarget()
        elseif not IsAimLockValid(AimLockPart) then
            AimLockPart = GetClosestAimTarget()
        end
    else
        AimLockHeld = true
        AimLockPart = GetClosestAimTarget()
    end

    local target = AimLockPart
    if target then
        cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position)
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

local CollectionService = game:GetService("CollectionService")

local LootCache = {}
local LootESPObjects = {}
local LOOT_COLOR = Color3.fromRGB(255, 205, 60)
CRIME_LOOT_HL_LIMIT = 12

local LOOT_RENDER_INTERVAL = 0.04
local LOOT_SCAN_NODE_SLICE = 3000
local LOOT_SCAN_EVAL_SLICE = 120
local LOOT_SCAN_COOLDOWN = 25
local LOOT_PENDING_SLICE = 12
local LOOT_SUBTREE_LIMIT = 60
local LOOT_PART_LIMIT = 80
local LOOT_PART_NODE_LIMIT = 300

local LOOT_STRONG_NAME = {
    "sell", "sale", "valuable", "loot", "pickup", "cash", "money",
    "coin", "gold", "diamond", "gem", "jewel", "necklace", "bracelet",
    "watch", "painting", "artifact", "treasure", "briefcase", "bullion",
    "ingot", "rolex", "contraband", "worlditem", "valuables",
    "变卖", "出售", "战利品", "赃物", "现金", "金币", "金条", "钻石",
    "宝石", "珠宝", "项链", "戒指", "手表", "名画", "古董", "文物",
}
local LOOT_WEAK_NAME = {
    "item", "drop", "reward", "prize", "crate", "safe", "vault", "box",
    "bag", "stash", "package", "parcel",
    "物品", "道具", "掉落", "箱子", "保险箱", "袋子", "包裹",
}
local LOOT_ATTR_WORDS = {
    "sell", "price", "value", "worth", "cash", "money", "loot",
    "item", "pickup", "reward", "rarity", "contraband",
}
local LOOT_TAG_WORDS = {
    "sell", "loot", "item", "pickup", "valuable", "cash", "money",
    "treasure", "drop", "reward",
}
local LOOT_PROMPT_WORDS = {
    "sell", "pick", "grab", "collect", "take", "steal", "loot",
    "search", "buy", "出售", "变卖", "拾取", "拿取", "收集", "偷",
}
local LOOT_FOLDER_WORDS = {
    "loot", "item", "pickup", "sell", "valuable", "drop", "reward",
    "战利品", "物品", "道具", "掉落",
}
local LOOT_VALUE_WORDS = { "sell", "price", "value", "worth", "cost", "$", "¥", "￥", "价值", "售价", "价格", "出售" }

local function LootFindWord(text, words)
    local lower = string.lower(tostring(text or ""))
    for i = 1, #words do
        if string.find(lower, words[i], 1, true) then return words[i] end
    end
    return nil
end

local function LootFullName(obj)
    local getFullName = obj and obj.GetFullName
    if type(getFullName) ~= "function" then return tostring(obj and obj.Name or "?") end
    local ok, name = pcall(getFullName, obj)
    if ok and type(name) == "string" then return name end
    return tostring(obj and obj.Name or "?")
end

local function LootMatchesFilter(entity)
    local f = State.LootNameFilter
    if f == nil or f == "" then return true end
    f = string.lower(f)
    local name = string.lower(tostring(entity.Name or ""))
    if string.find(name, f, 1, true) then return true end
    local parent = entity.Parent
    if parent then
        return string.find(string.lower(tostring(parent.Name or "")), f, 1, true) ~= nil
    end
    return false
end

local function LootOwner(part)
    local node = part
    while node and node ~= workspace do
        if node:IsA("Model") or node:IsA("Tool") then return node end
        node = node.Parent
    end
    return part
end

local function LootPrimaryPart(entity)
    if entity:IsA("BasePart") then return entity end
    local ok, part = pcall(function() return entity.PrimaryPart end)
    if ok and part then return part end
    local handle = entity:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then return handle end
    return entity:FindFirstChildWhichIsA("BasePart", true)
end

local function LootBounds(entity)
    if entity:IsA("BasePart") then return entity.CFrame, entity.Size end
    local ok, cf, sz = pcall(entity.GetBoundingBox, entity)
    if ok and cf and sz then return cf, sz end
    local part = LootPrimaryPart(entity)
    if part then return part.CFrame, part.Size end
    return nil, nil
end

local function LootAdornee(entity)
    if entity:IsA("Model") or entity:IsA("BasePart") then return entity end
    return LootPrimaryPart(entity) or entity
end

local function LootValueNumber(value)
    if type(value) == "number" then return value end
    if type(value) ~= "string" then return nil end
    local text = string.lower(value):gsub(",", ""):gsub("%s+", "")
    local number, suffix = string.match(text, "([%-+]?%d+%.?%d*)([kmb]?)")
    if not number then return nil end
    local n = tonumber(number)
    if not n then return nil end
    if suffix == "k" then
        n = n * 1000
    elseif suffix == "m" then
        n = n * 1000000
    elseif suffix == "b" then
        n = n * 1000000000
    end
    return n
end

local function LootFormatValue(value)
    local n = LootValueNumber(value)
    if n then
        if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
        if n >= 1000 then return string.format("%.1fK", n / 1000) end
        return tostring(math.floor(n + 0.5))
    end
    return tostring(value)
end

local LOOT_SPECIAL_GROUPS = {
    { group = "blackcard", label = "黑卡", stateKey = "LootSpecialBlackCard", words = {
        "black card", "blackcard", "black_card", "black-card",
        "黑卡", "黑金卡", "黑金级银行卡",
    } },
    { group = "helikeys", label = "直升机钥匙", stateKey = "LootSpecialHeliKeys", words = {
        "helicopter keys", "helicopter key", "helicopterkeys", "helicopter_keys",
        "heli keys", "heli key", "直升机钥匙",
    } },
    { group = "frozenstar", label = "冰冻之星", stateKey = "LootSpecialFrozenStar", words = {
        "frozen star", "frozenstar", "frozen_star", "冰冻之星",
    } },
    { group = "workshopkey", label = "工作坊钥匙", stateKey = "LootSpecialWorkshopKey", words = {
        "workshop key", "workshopkey", "workshop_key", "工作坊钥匙",
    } },
    { group = "snowglobe", label = "雪景球", stateKey = "LootSpecialSnowGlobe", words = {
        "snow globe", "snowglobe", "snow_globe", "雪景球",
    } },
    { group = "sleighbells", label = "黄金雪橇铃铛", stateKey = "LootSpecialGoldenSleighBell", words = {
        "golden sleigh bell", "goldensleighbell", "golden_sleigh_bell",
        "sleigh bell", "sleighbell", "sleigh_bell", "黄金雪橇铃铛", "雪橇铃铛",
    } },
    { group = "compass", label = "北极指南针", stateKey = "LootSpecialNorthPoleCompass", words = {
        "north pole compass", "northpolecompass", "north_pole_compass", "北极指南针",
    } },
}

local LootSpecialKey = nil
local LootSpecialList = nil

local function LootSpecialTerms()
    local key = tostring(State.LootSpecialNames or "")
    if LootSpecialList and LootSpecialKey == key then return LootSpecialList end
    local terms = {}
    for i = 1, #LOOT_SPECIAL_GROUPS do
        local group = LOOT_SPECIAL_GROUPS[i]
        for j = 1, #group.words do
            terms[#terms + 1] = { term = group.words[j], group = group.group, label = group.label, stateKey = group.stateKey }
        end
    end
    local custom = string.lower(key)
    for item in string.gmatch(custom, "[^,]+") do
        local term = item:gsub("^%s+", ""):gsub("%s+$", "")
        if term ~= "" then terms[#terms + 1] = { term = term, group = "custom" } end
    end
    LootSpecialKey = key
    LootSpecialList = terms
    return terms
end

local function LootSpecialOn(special)
    if not special then return false end
    if special.stateKey then return State[special.stateKey] == true end
    return true
end

local function LootIsSpecial(entity)
    local names = { string.lower(tostring(entity.Name or "")) }
    local getAttribute = entity.GetAttribute
    if type(getAttribute) == "function" then
        local ok, display = pcall(getAttribute, entity, "DisplayName")
        if ok and display ~= nil then names[#names + 1] = string.lower(tostring(display)) end
    end
    local parent = entity.Parent
    if parent then names[#names + 1] = string.lower(tostring(parent.Name or "")) end
    local terms = LootSpecialTerms()
    for i = 1, #terms do
        local entry = terms[i]
        for j = 1, #names do
            local name = names[j]
            if name ~= "" and string.find(name, entry.term, 1, true) then return entry end
        end
    end
    return nil
end

local function LootValuePasses(info)
    if info and LootSpecialOn(info.special) then return true end
    if not State.LootValueFilterEnabled then return true end
    local min = tonumber(State.LootValueFilterMin) or 0
    if min <= 0 then return true end
    local value = info and info.numValue
    return value ~= nil and value >= min
end

local function LootFindClass(root, className, limit)
    local ok, children = pcall(root.GetChildren, root)
    if not ok or type(children) ~= "table" then return nil end
    local queue = {}
    for i = 1, #children do queue[i] = children[i] end
    local head = 1
    local seen = 0
    while head <= #queue and seen < limit do
        local node = queue[head]
        head = head + 1
        seen = seen + 1
        local okA, hit = pcall(node.IsA, node, className)
        if okA and hit then return node end
        local okC, kids = pcall(node.GetChildren, node)
        if okC and type(kids) == "table" then
            for i = 1, #kids do queue[#queue + 1] = kids[i] end
        end
    end
    return nil
end

local function LootInteractionScan(entity, limit)
    local prompt, click, board = nil, nil, nil
    local ok, children = pcall(entity.GetChildren, entity)
    if not ok or type(children) ~= "table" then return nil, nil, nil end
    local queue = {}
    for i = 1, #children do queue[i] = children[i] end
    local head = 1
    local seen = 0
    while head <= #queue and seen < limit do
        local node = queue[head]
        head = head + 1
        seen = seen + 1
        local className = node.ClassName
        if className == "ProximityPrompt" then
            prompt = prompt or node
        elseif className == "ClickDetector" then
            click = click or node
        elseif className == "BillboardGui" then
            board = board or node
        end
        if prompt and click and board then break end
        local okC, kids = pcall(node.GetChildren, node)
        if okC and type(kids) == "table" then
            for i = 1, #kids do queue[#queue + 1] = kids[i] end
        end
    end
    return prompt, click, board
end

local function LootPartsOverLimit(entity, limit)
    local ok, children = pcall(entity.GetChildren, entity)
    if not ok or type(children) ~= "table" then return false end
    local queue = {}
    for i = 1, #children do queue[i] = children[i] end
    local head, parts, seen = 1, 0, 0
    while head <= #queue and seen < LOOT_PART_NODE_LIMIT do
        local node = queue[head]
        head = head + 1
        seen = seen + 1
        if node:IsA("BasePart") then
            parts = parts + 1
            if parts > limit then return true end
        end
        local okC, kids = pcall(node.GetChildren, node)
        if okC and type(kids) == "table" then
            for i = 1, #kids do queue[#queue + 1] = kids[i] end
        end
    end
    return false
end

local function LootGuiValue(entity, board)
    local gui = board
    if not gui then gui = LootFindClass(entity, "BillboardGui", LOOT_SUBTREE_LIMIT) end
    if not gui then gui = LootFindClass(entity, "SurfaceGui", LOOT_SUBTREE_LIMIT) end
    if not gui then return nil end
    local ok, descendants = pcall(gui.GetDescendants, gui)
    if not ok or type(descendants) ~= "table" then return nil end
    for i = 1, #descendants do
        local child = descendants[i]
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            local text = child.Text
            if type(text) == "string" and text ~= "" then
                local lower = string.lower(text)
                local hit = false
                for j = 1, #LOOT_VALUE_WORDS do
                    if string.find(lower, LOOT_VALUE_WORDS[j], 1, true) then hit = true; break end
                end
                if hit then
                    local value = LootValueNumber(text)
                    if value ~= nil then return value end
                end
            end
        end
    end
    return nil
end

local function LootAttributeInfo(entity)
    local score, value, reason = 0, nil, nil
    local getAttributes = entity.GetAttributes
    if type(getAttributes) == "function" then
        local ok, attrs = pcall(getAttributes, entity)
        if ok and type(attrs) == "table" then
            for key, val in pairs(attrs) do
                local lk = string.lower(tostring(key))
                local hit = LootFindWord(lk, LOOT_ATTR_WORDS)
                if hit then
                    score = 3
                    reason = "属性:" .. tostring(key) .. "=" .. tostring(val)
                    local valueKey = LootFindWord(lk, { "sell", "price", "value", "worth", "cash", "money", "reward" })
                    if valueKey and (type(val) == "number" or type(val) == "string") then value = val end
                end
            end
        end
    end
    local ok2, children = pcall(entity.GetChildren, entity)
    if ok2 and type(children) == "table" then
        for i = 1, #children do
            local child = children[i]
            local ok3, isValue = pcall(child.IsA, child, "ValueBase")
            if ok3 and isValue then
                local lk = string.lower(tostring(child.Name or ""))
                if LootFindWord(lk, { "sell", "price", "value", "worth", "cash", "money", "reward" }) then
                    score = 3
                    reason = "数值:" .. tostring(child.Name)
                    value = child.Value
                end
            end
        end
    end
    return score, value, reason
end

local function LootTagInfo(entity)
    if not CollectionService then return nil end
    local ok, tags = pcall(CollectionService.GetTags, CollectionService, entity)
    if not ok or type(tags) ~= "table" then return nil end
    for i = 1, #tags do
        if LootFindWord(tags[i], LOOT_TAG_WORDS) then return tostring(tags[i]) end
    end
    return nil
end

local function LootPromptInfo(prompt)
    if not prompt then return 0, nil end
    local okA, action = pcall(function() return prompt.ActionText end)
    local okO, object = pcall(function() return prompt.ObjectText end)
    local text = tostring(okA and action or "") .. " " .. tostring(okO and object or "")
    local hit = LootFindWord(text, LOOT_PROMPT_WORDS)
    if hit then return 3, "提示:" .. hit end
    return 1, "可交互"
end

local LootSeq = 0

local function LootEvaluate(entity)
    if not entity or not entity:IsDescendantOf(workspace) then return false, nil end
    if entity == LocalPlayer.Character then return false, nil end
    local okPlayer, player = pcall(Players.GetPlayerFromCharacter, Players, entity)
    if okPlayer and player then return false, nil end
    local okHum, hum = pcall(LootFindClass, entity, "Humanoid", LOOT_SUBTREE_LIMIT)
    if okHum and hum then return false, nil end

    local info = { score = 0, reasons = {}, value = nil, displayName = tostring(entity.Name or "?") }
    local function add(points, reason)
        info.score = info.score + points
        if reason then info.reasons[#info.reasons + 1] = reason end
    end

    local strong = LootFindWord(entity.Name, LOOT_STRONG_NAME)
    if strong then
        add(3, "名字:" .. strong)
    else
        local weak = LootFindWord(entity.Name, LOOT_WEAK_NAME)
        if weak then add(1, "名字:" .. weak) end
    end

    local parent = entity.Parent
    if parent and parent ~= workspace then
        local folder = LootFindWord(parent.Name, LOOT_FOLDER_WORDS)
        if folder then
            add(2, "父级:" .. folder)
        else
            local weakFolder = LootFindWord(parent.Name, LOOT_WEAK_NAME)
            if weakFolder then add(1, "父级:" .. weakFolder) end
        end
    end

    local attrScore, attrValue, attrReason = LootAttributeInfo(entity)
    if attrScore > 0 then
        add(attrScore, attrReason)
        if attrValue ~= nil then info.value = attrValue end
    end

    local tag = LootTagInfo(entity)
    if tag then add(3, "标签:" .. tag) end

    local prompt, click, board = nil, nil, nil
    if info.score < 3 then
        prompt, click, board = LootInteractionScan(entity, LOOT_SUBTREE_LIMIT)
        local promptScore, promptReason = LootPromptInfo(prompt)
        if promptScore > 0 then add(promptScore, promptReason) end
        if click then add(1, "点击") end
        if board then add(1, "名字板") end
    end

    if State.LootNameFilter ~= nil and State.LootNameFilter ~= "" and LootMatchesFilter(entity) then
        add(3, "过滤:" .. tostring(State.LootNameFilter))
    end

    local special = LootIsSpecial(entity)
    if special then
        local normalScore = info.score
        info.special = special
        info.specialOnly = normalScore < 3
        info.displayName = special.label or info.displayName
        add(3, "特别:" .. special.term)
    end

    if info.score < 3 then return false, info end

    if info.value == nil then info.value = LootGuiValue(entity, board) end

    local cf, sz = LootBounds(entity)
    if not cf or not sz then return false, info end
    if not info.special then
        if sz.X > 80 or sz.Y > 80 or sz.Z > 80 then return false, info end
        if LootPartsOverLimit(entity, LOOT_PART_LIMIT) then return false, info end
    end

    info.cf = cf
    info.sz = sz
    info.pos = cf.Position
    info.adornee = LootAdornee(entity)
    info.numValue = LootValueNumber(info.value)
    if info.value ~= nil then info.valueLabel = "价值: " .. LootFormatValue(info.value) end
    LootSeq = LootSeq + 1
    info.seq = LootSeq
    return true, info
end

local function RemoveLootESP(entity)
    local esp = LootESPObjects[entity]
    if not esp then return end
    LootESPObjects[entity] = nil
    for _, key in ipairs({ "Box", "Name", "Distance", "Value" }) do
        local obj = esp[key]
        if obj then pcall(obj.Remove, obj) end
    end
    if esp.Highlight then pcall(esp.Highlight.Destroy, esp.Highlight) end
end

local function DestroyLootESP()
    local list = {}
    for entity in pairs(LootESPObjects) do list[#list + 1] = entity end
    for i = 1, #list do RemoveLootESP(list[i]) end
end

ClearAllLootESP = function()
    DestroyLootESP()
    LootCache = {}
end

local function HideLootESP(esp)
    if not esp.Shown then return end
    esp.Shown = false
    if esp.Box then esp.Box.Visible = false end
    if esp.Name then esp.Name.Visible = false end
    if esp.Distance then esp.Distance.Visible = false end
    if esp.Value then esp.Value.Visible = false end
end

local function CreateLootHighlight(entity, info)
    local highlight = nil
    local adornee = (info and info.adornee) or LootAdornee(entity)
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "CRIME_LOOT_HL"
        hl.FillColor = LOOT_COLOR
        hl.OutlineColor = LOOT_COLOR
        hl.FillTransparency = 0.6
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = adornee
        hl.Enabled = false
        hl.Parent = ESPFolder or PlayerGui
        highlight = hl
    end)
    return highlight
end

local function CreateLootESP(entity, info, wantHL)
    local esp = { Shown = false, DistInt = -1 }
    if HasDrawing then
        local ok = pcall(function()
            esp.Box = Drawing.new("Square")
            esp.Box.Thickness = 1.5
            esp.Box.Filled = false
            esp.Box.Color = LOOT_COLOR
            esp.Box.Position = Vector2.new(0, 0)
            esp.Box.Size = Vector2.new(0, 0)
            esp.Box.Visible = false
            esp.Name = Drawing.new("Text")
            esp.Name.Size = 13
            esp.Name.Center = true
            esp.Name.Outline = true
            esp.Name.Color = LOOT_COLOR
            esp.Name.Text = ""
            esp.Name.Position = Vector2.new(0, 0)
            esp.Name.Visible = false
            esp.Distance = Drawing.new("Text")
            esp.Distance.Size = 11
            esp.Distance.Center = true
            esp.Distance.Outline = true
            esp.Distance.Color = LOOT_COLOR
            esp.Distance.Text = ""
            esp.Distance.Position = Vector2.new(0, 0)
            esp.Distance.Visible = false
            esp.Value = Drawing.new("Text")
            esp.Value.Size = 11
            esp.Value.Center = true
            esp.Value.Outline = true
            esp.Value.Color = LOOT_COLOR
            esp.Value.Text = ""
            esp.Value.Position = Vector2.new(0, 0)
            esp.Value.Visible = false
        end)
        if not ok then return nil end
    end
    if wantHL then esp.Highlight = CreateLootHighlight(entity, info) end
    if not esp.Box and not esp.Highlight then return nil end
    LootESPObjects[entity] = esp
    return esp
end

local LootCorner = {}

local function DrawLootESP(esp, entity, info, cam, dist)
    local box = esp.Box
    if not box then return end
    local cf, sz = info.cf, info.sz
    if not cf or not sz then HideLootESP(esp); return end

    local centerPos, centerOn = cam:WorldToViewportPoint(cf.Position)
    if not centerOn then HideLootESP(esp); return end
    local vp = cam.ViewportSize
    if centerPos.X < -300 or centerPos.Y < -300 or centerPos.X > vp.X + 300 or centerPos.Y > vp.Y + 300 then
        HideLootESP(esp)
        return
    end

    local halfX, halfY, halfZ = sz.X * 0.5, sz.Y * 0.5, sz.Z * 0.5
    LootCorner[1] = cf * CFrame.new(-halfX, -halfY, -halfZ)
    LootCorner[2] = cf * CFrame.new(halfX, -halfY, -halfZ)
    LootCorner[3] = cf * CFrame.new(halfX, halfY, -halfZ)
    LootCorner[4] = cf * CFrame.new(-halfX, halfY, -halfZ)
    LootCorner[5] = cf * CFrame.new(-halfX, -halfY, halfZ)
    LootCorner[6] = cf * CFrame.new(halfX, -halfY, halfZ)
    LootCorner[7] = cf * CFrame.new(halfX, halfY, halfZ)
    LootCorner[8] = cf * CFrame.new(-halfX, halfY, halfZ)

    local minX, minY, maxX, maxY, onScreen = math.huge, math.huge, -math.huge, -math.huge, false
    for i = 1, 8 do
        local pos, onScr = cam:WorldToViewportPoint(LootCorner[i].Position)
        if onScr then
            onScreen = true
            if pos.X < minX then minX = pos.X end
            if pos.Y < minY then minY = pos.Y end
            if pos.X > maxX then maxX = pos.X end
            if pos.Y > maxY then maxY = pos.Y end
        end
    end
    if not onScreen then HideLootESP(esp); return end

    local centerX = (minX + maxX) * 0.5
    box.Size = Vector2.new(maxX - minX, maxY - minY)
    box.Position = Vector2.new(minX, minY)
    box.Visible = State.LootESPBox

    local nameText = info.displayName or entity.Name
    if esp.Name.Text ~= nameText then esp.Name.Text = nameText end
    esp.Name.Position = Vector2.new(centerX, minY - 18)
    esp.Name.Visible = State.LootESPName

    local distInt = math.floor(dist)
    if esp.DistInt ~= distInt then
        esp.DistInt = distInt
        esp.Distance.Text = distInt .. "m"
    end
    esp.Distance.Position = Vector2.new(centerX, maxY + 4)
    esp.Distance.Visible = State.LootESPDistance

    if esp.Value then
        if info.valueLabel ~= nil and State.LootESPValue then
            if esp.Value.Text ~= info.valueLabel then esp.Value.Text = info.valueLabel end
            esp.Value.Position = Vector2.new(centerX, minY - 34)
            esp.Value.Visible = true
        else
            esp.Value.Visible = false
        end
    end
    esp.Shown = true
end

local LootPending = {}
local LootPendingSet = {}
local LootPendingHead = 1
local LootPendingCount = 0

local function LootQueue(entity)
    if not entity or LootPendingSet[entity] then return end
    LootPendingSet[entity] = true
    LootPendingCount = LootPendingCount + 1
    LootPending[LootPendingCount] = entity
end

local function LootDrainPending()
    local budget = LOOT_PENDING_SLICE
    while budget > 0 and LootPendingHead <= LootPendingCount do
        local entity = LootPending[LootPendingHead]
        LootPending[LootPendingHead] = nil
        LootPendingHead = LootPendingHead + 1
        budget = budget - 1
        LootPendingSet[entity] = nil
        local ok, info = LootEvaluate(entity)
        if ok then LootCache[entity] = info end
    end
    if LootPendingHead > LootPendingCount then
        LootPending = {}
        LootPendingHead = 1
        LootPendingCount = 0
    end
end

local LootScanState = { phase = "idle", stack = nil, owners = nil, list = nil, index = 0, found = nil, beginSeq = 0 }
local LootScanWait = 0
local LootTick = 0

local function LootScanBegin()
    LootScanState.phase = "walk"
    LootScanState.stack = { workspace }
    LootScanState.owners = {}
    LootScanState.list = nil
    LootScanState.index = 0
    LootScanState.found = {}
    LootScanState.beginSeq = LootSeq
end

local function LootScanApply()
    local found = LootScanState.found
    local stale = {}
    for entity, info in pairs(LootCache) do
        if not found[entity] and (info.seq or 0) <= LootScanState.beginSeq then
            stale[#stale + 1] = entity
        end
    end
    for i = 1, #stale do
        LootCache[stale[i]] = nil
        RemoveLootESP(stale[i])
    end
    for entity, info in pairs(found) do LootCache[entity] = info end
    LootScanState.phase = "idle"
    LootScanState.stack = nil
    LootScanState.owners = nil
    LootScanState.list = nil
    LootScanState.found = nil
    LootScanState.index = 0
end

local function LootScanStep()
    local state = LootScanState
    if state.phase == "walk" then
        local stack = state.stack
        local processed = 0
        while #stack > 0 and processed < LOOT_SCAN_NODE_SLICE do
            local node = stack[#stack]
            stack[#stack] = nil
            processed = processed + 1
            local ok, children = pcall(node.GetChildren, node)
            if ok and type(children) == "table" then
                for i = 1, #children do
                    local child = children[i]
                    stack[#stack + 1] = child
                    if child:IsA("BasePart") then
                        local owner = LootOwner(child)
                        if owner then state.owners[owner] = true end
                    end
                end
            end
        end
        if #stack > 0 then return end
        state.phase = "eval"
        state.list = {}
        for entity in pairs(state.owners) do state.list[#state.list + 1] = entity end
        state.owners = nil
        state.index = 0
    end
    if state.phase ~= "eval" then return end
    local list = state.list
    local limit = math.min(#list, state.index + LOOT_SCAN_EVAL_SLICE)
    for i = state.index + 1, limit do
        local ok, info = LootEvaluate(list[i])
        if ok then state.found[list[i]] = info end
    end
    state.index = limit
    if state.index >= #list then LootScanApply() end
end

local function LootPrune()
    for entity in pairs(LootCache) do
        local valid = entity:IsDescendantOf(workspace) and entity ~= LocalPlayer.Character
        if valid then
            local ok, player = pcall(Players.GetPlayerFromCharacter, Players, entity)
            if ok and player then valid = false end
        end
        if not valid then
            LootCache[entity] = nil
            RemoveLootESP(entity)
        end
    end
end

local function LootNeeded()
    return State.LootESPEnabled == true
end

local function LootRenderPass()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myPart and myPart.Position or cam.CFrame.Position
    local maxDist = tonumber(State.LootESPMaxDist) or 500
    local limit = tonumber(State.LootESPLimit) or 60
    local hlLimit = tonumber(CRIME_LOOT_HL_LIMIT) or 12
    local wantHL = State.LootESPHighlight and true or false
    local nameFilter = State.LootNameFilter

    local candidates = {}
    for entity, info in pairs(LootCache) do
        local specialOk = (not info.special) or LootSpecialOn(info.special)
        local nameOk = true
        if nameFilter ~= nil and nameFilter ~= "" and not LootSpecialOn(info.special) then
            if info.filterKey ~= nameFilter then
                info.filterKey = nameFilter
                info.filterMatch = LootMatchesFilter(entity)
            end
            nameOk = info.filterMatch
        end
        if specialOk and nameOk and info.pos and LootValuePasses(info) and entity:IsDescendantOf(workspace) then
            local dist = (info.pos - myPos).Magnitude
            if dist <= maxDist then
                candidates[#candidates + 1] = { entity, info, dist }
            end
        end
    end

    table.sort(candidates, function(a, b) return a[3] < b[3] end)

    local seen = {}
    local shown = 0
    local hlOn = 0
    local count = #candidates
    for i = 1, count do
        if shown >= limit then break end
        local row = candidates[i]
        local entity, info, dist = row[1], row[2], row[3]
        local esp = LootESPObjects[entity]
        if esp then
            shown = shown + 1
        else
            esp = CreateLootESP(entity, info, wantHL)
            if esp then shown = shown + 1 end
        end
        if esp then
            seen[entity] = true
            local hl = esp.Highlight
            if wantHL then
                if not hl then
                    hl = CreateLootHighlight(entity, info)
                    esp.Highlight = hl
                end
                if hl then
                    if hl.Enabled then
                        hlOn = hlOn + 1
                    elseif hlOn < hlLimit then
                        if hl.Adornee ~= info.adornee then hl.Adornee = info.adornee or entity end
                        hl.Enabled = true
                        hlOn = hlOn + 1
                    end
                end
            elseif hl and hl.Enabled then
                hl.Enabled = false
            end
            if HasDrawing then pcall(DrawLootESP, esp, entity, info, cam, dist) end
        end
    end

    local stale = {}
    for entity in pairs(LootESPObjects) do
        if not seen[entity] then stale[#stale + 1] = entity end
    end
    for i = 1, #stale do RemoveLootESP(stale[i]) end
end

TrackThread(task.spawn(function()
    while not IsClosing do
        task.wait(0.2)
        if IsClosing then break end
        LootTick = LootTick + 1
        if LootNeeded() then
            if LootTick % 5 == 0 then LootPrune() end
            if LootScanState.phase == "idle" then
                if LootScanWait <= 0 then
                    LootScanBegin()
                else
                    LootScanWait = LootScanWait - 1
                end
            else
                LootScanStep()
                if LootScanState.phase == "idle" then LootScanWait = LOOT_SCAN_COOLDOWN end
            end
        elseif next(LootCache) ~= nil then
            ClearAllLootESP()
        end
    end
end))

Track(workspace.DescendantAdded:Connect(function(obj)
    if IsClosing or not LootNeeded() then return end
    if obj:IsA("BasePart") then
        LootQueue(LootOwner(obj))
    elseif obj:IsA("Model") or obj:IsA("Tool") then
        LootQueue(obj)
    end
end))

LootDiagnostic = function()
    print("[犯罪模拟器] 变卖物诊断: 开始扫描 workspace…")
    local owners = {}
    local okAll, all = pcall(workspace.GetDescendants, workspace)
    if okAll and type(all) == "table" then
        for i = 1, #all do
            local obj = all[i]
            if obj:IsA("BasePart") then
                local owner = LootOwner(obj)
                if owner then owners[owner] = true end
            end
        end
    end
    local rows = {}
    local myChar = LocalPlayer.Character
    local myPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    local myPos = myPart and myPart.Position or (cam and cam.CFrame.Position)
    for entity in pairs(owners) do
        local _, info = LootEvaluate(entity)
        if info and info.score > 0 then
            local dist = -1
            if info.cf and myPos then dist = (info.cf.Position - myPos).Magnitude end
            rows[#rows + 1] = { entity = entity, info = info, dist = dist }
        end
    end
    table.sort(rows, function(a, b)
        if a.info.score ~= b.info.score then return a.info.score > b.info.score end
        return a.dist < b.dist
    end)
    local show = math.min(#rows, 50)
    print(string.format("[犯罪模拟器] 变卖物诊断: 候选 %d 个，显示前 %d 个", #rows, show))
    for i = 1, show do
        local row = rows[i]
        local valueText = row.info.value ~= nil and LootFormatValue(row.info.value) or "-"
        print(string.format("[犯罪模拟器] %d. %s | 分数=%d | 距离=%.0f | 价值=%s | %s",
            i, LootFullName(row.entity), row.info.score, row.dist, valueText, table.concat(row.info.reasons, " | ")))
    end
    local cached = 0
    for _ in pairs(LootCache) do cached = cached + 1 end
    print("[犯罪模拟器] 变卖物诊断: 当前已缓存 " .. tostring(cached) .. " 个")
end

local LootRenderAccum = 0
local LootRenderOn = false

Track(RunService.RenderStepped:Connect(function(dt)
    if IsClosing then return end
    if not State.LootESPEnabled then
        if LootRenderOn then
            LootRenderOn = false
            DestroyLootESP()
        end
        return
    end
    if not LootRenderOn then
        LootRenderOn = true
        LootRenderAccum = 1
    end
    if not HasDrawing and not State.LootESPHighlight then return end
    local step = tonumber(dt) or 0
    if step <= 0 then step = 0.016 end
    LootRenderAccum = LootRenderAccum + step
    if LootRenderAccum < LOOT_RENDER_INTERVAL then return end
    LootRenderAccum = 0
    LootDrainPending()
    LootRenderPass()
end))

local MeleeAuraLastAt = -math.huge
local MeleeAuraCount = 0
local MeleeAuraLastStatusAt = -math.huge

local function MeleeAuraSay(text)
    local now = os.clock()
    if now - MeleeAuraLastStatusAt < 2 then return end
    MeleeAuraLastStatusAt = now
    print("[犯罪模拟器] 近战光环: " .. tostring(text))
end

local function MeleeName(obj)
    local ok, name = pcall(function() return obj:GetFullName() end)
    if ok and type(name) == "string" then return name end
    return tostring(obj and obj.Name or "?")
end

local function GetMeleeTool()
    local char = LocalPlayer.Character
    if not char then return nil, nil end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            local shopId = ""
            local getAttribute = child.GetAttribute
            if type(getAttribute) == "function" then
                local ok, value = pcall(function() return getAttribute(child, "ShopId") end)
                if ok and value ~= nil then shopId = string.lower(tostring(value)) end
            end
            local name = string.lower(tostring(child.Name or ""))
            if shopId == "axe" or string.find(name, "axe", 1, true) then
                return child, "AxeHit"
            end
        end
    end
    return nil, nil
end

local function GetMeleeRemote(remoteName)
    if not ReplicatedStorage then return nil end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotes then return nil end
    local remote = remotes:FindFirstChild(remoteName)
    if remote and remote:IsA("RemoteEvent") then return remote end
    return nil
end

local function GetMeleeTargetPart(model)
    if not model then return nil end
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Hitbox")
        or model:FindFirstChild("Head")
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function GetMeleePlayerPos()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position or nil
end

local function GetMeleeNearestNPC(range)
    local myPos = GetMeleePlayerPos()
    if not myPos then return nil end
    local npcs = workspace:FindFirstChild("Npcs")
    if not npcs then return nil end
    local best = nil
    for _, hum in ipairs(npcs:GetDescendants()) do
        if hum:IsA("Humanoid") and hum.Health > 0 then
            local model = hum.Parent
            while model and not model:IsA("Model") do model = model.Parent end
            if model then
                local part = GetMeleeTargetPart(model)
                if part then
                    local dist = (part.Position - myPos).Magnitude
                    if dist <= range and (not best or dist < best.dist) then
                        best = { part = part, model = model, humanoid = hum, dist = dist, label = model.Name }
                    end
                end
            end
        end
    end
    return best
end

local function GetMeleeNearestPlayer(range)
    local myPos = GetMeleePlayerPos()
    if not myPos then return nil end
    local best = nil
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 then
                local part = GetMeleeTargetPart(char)
                if part then
                    local dist = (part.Position - myPos).Magnitude
                    if dist <= range and (not best or dist < best.dist) then
                        best = { part = part, model = char, humanoid = hum, dist = dist, label = player.Name }
                    end
                end
            end
        end
    end
    return best
end

local function GetMeleeAuraTarget()
    local range = math.clamp(tonumber(State.MeleeAuraRange) or 8, 3, 8)
    local best = nil
    if State.MeleeAuraTargetNPC then best = GetMeleeNearestNPC(range) end
    if State.MeleeAuraTargetPlayer then
        local playerTarget = GetMeleeNearestPlayer(range)
        if playerTarget and (not best or playerTarget.dist < best.dist) then best = playerTarget end
    end
    return best
end

local MELEE_RANGE_SEGMENTS = 48
local MELEE_RANGE_COLOR = Color3.fromRGB(255, 170, 60)
local MeleeRangeLines = nil

local function EnsureMeleeRangeLines()
    if MeleeRangeLines then return MeleeRangeLines end
    if not HasDrawing then return nil end
    local lines = {}
    local ok = pcall(function()
        for i = 1, MELEE_RANGE_SEGMENTS do
            local line = Drawing.new("Line")
            line.Thickness = 1.5
            line.Transparency = 0.8
            line.Color = MELEE_RANGE_COLOR
            line.Visible = false
            lines[i] = line
        end
    end)
    if not ok then return nil end
    MeleeRangeLines = lines
    return lines
end

local function HideMeleeRangeLines(lines)
    for i = 1, #lines do
        if lines[i].Visible then lines[i].Visible = false end
    end
end

local function GetMeleeFeetPos()
    local char = LocalPlayer.Character
    if not char then return nil end
    local ok, cf, sz = pcall(function() return char:GetBoundingBox() end)
    if ok and cf and sz then
        return Vector3.new(cf.Position.X, cf.Position.Y - sz.Y * 0.5, cf.Position.Z)
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    return hrp and (hrp.Position - Vector3.new(0, 3, 0)) or nil
end

local function DrawMeleeRange()
    local lines = EnsureMeleeRangeLines()
    if not lines then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not State.MeleeAuraShowRange or not char or (hum and hum.Health <= 0) then
        HideMeleeRangeLines(lines)
        return
    end
    local cam = workspace.CurrentCamera
    local center = GetMeleeFeetPos()
    if not cam or not center then
        HideMeleeRangeLines(lines)
        return
    end
    local radius = math.clamp(tonumber(State.MeleeAuraRange) or 8, 1, 200)
    local segmentCount = MELEE_RANGE_SEGMENTS
    local step = (math.pi * 2) / segmentCount
    local firstX, firstY, firstValid = 0, 0, false
    local prevX, prevY, prevValid = 0, 0, false
    for i = 0, segmentCount - 1 do
        local angle = i * step
        local pos, onScreen = cam:WorldToViewportPoint(Vector3.new(
            center.X + math.cos(angle) * radius,
            center.Y,
            center.Z + math.sin(angle) * radius))
        local valid = pos.Z > 0
        if i == 0 then
            firstX, firstY, firstValid = pos.X, pos.Y, valid
        else
            local line = lines[i]
            if valid and prevValid then
                line.From = Vector2.new(prevX, prevY)
                line.To = Vector2.new(pos.X, pos.Y)
                line.Visible = true
            elseif line.Visible then
                line.Visible = false
            end
        end
        prevX, prevY, prevValid = pos.X, pos.Y, valid
    end
    local line = lines[segmentCount]
    if firstValid and prevValid then
        line.From = Vector2.new(prevX, prevY)
        line.To = Vector2.new(firstX, firstY)
        line.Visible = true
    elseif line.Visible then
        line.Visible = false
    end
end

local MELEE_TARGET_COLOR = Color3.fromRGB(255, 70, 60)
local MeleeTargetDot = nil
local MeleeTargetPart = nil
local MeleeTargetLastAt = -math.huge

local function EnsureMeleeTargetDot()
    if MeleeTargetDot or not HasDrawing then return MeleeTargetDot end
    local ok, dot = pcall(function()
        local circle = Drawing.new("Circle")
        circle.Thickness = 1
        circle.Filled = true
        circle.Radius = 5
        circle.Color = MELEE_TARGET_COLOR
        circle.Visible = false
        return circle
    end)
    if ok then MeleeTargetDot = dot end
    return MeleeTargetDot
end

local function RefreshMeleeTarget(now)
    if not State.MeleeAuraEnabled or not State.MeleeAuraShowTarget then
        MeleeTargetPart = nil
        MeleeTargetLastAt = -math.huge
        return nil
    end
    if now - MeleeTargetLastAt < 0.2 then return MeleeTargetPart end
    MeleeTargetLastAt = now
    local target = GetMeleeAuraTarget()
    MeleeTargetPart = target and target.part or nil
    return MeleeTargetPart
end

local function DrawMeleeTarget()
    local dot = EnsureMeleeTargetDot()
    if not dot then return end
    if not State.MeleeAuraShowTarget or not State.MeleeAuraEnabled then
        if dot.Visible then dot.Visible = false end
        return
    end
    local part = RefreshMeleeTarget(os.clock())
    local cam = workspace.CurrentCamera
    if not part or not part.Parent or not cam then
        if dot.Visible then dot.Visible = false end
        return
    end
    local pos, onScreen = cam:WorldToViewportPoint(part.Position)
    if pos.Z > 0 then
        dot.Position = Vector2.new(pos.X, pos.Y)
        dot.Visible = true
    elseif dot.Visible then
        dot.Visible = false
    end
end

ClearAllMeleeDraw = function()
    if MeleeRangeLines then
        for i = 1, #MeleeRangeLines do
            pcall(function() MeleeRangeLines[i]:Remove() end)
        end
        MeleeRangeLines = nil
    end
    if MeleeTargetDot then
        pcall(function() MeleeTargetDot:Remove() end)
        MeleeTargetDot = nil
    end
    MeleeTargetPart = nil
end

MeleeAuraSelfCheck = function()
    local tool, remoteName = GetMeleeTool()
    local remote = remoteName and GetMeleeRemote(remoteName) or nil
    local target = GetMeleeAuraTarget()
    print(string.format("[犯罪模拟器] 近战光环自检: 开关=%s | 手持=%s | 远程=%s | 范围=%d | 目标=%s | 距离=%s | 已攻击=%d",
        tostring(State.MeleeAuraEnabled),
        tool and MeleeName(tool) or "无",
        remote and MeleeName(remote) or "无",
        math.floor(tonumber(State.MeleeAuraRange) or 8),
        target and target.label or "无",
        target and string.format("%.1f", target.dist) or "-",
        MeleeAuraCount))
end

local function MeleeAuraTick()
    if not State.MeleeAuraEnabled then
        MeleeAuraLastAt = -math.huge
        return
    end
    local now = os.clock()
    local interval = math.clamp((tonumber(State.MeleeAuraIntervalMs) or 800) / 1000, 0.5, 5)
    if now - MeleeAuraLastAt < interval then return end
    MeleeAuraLastAt = now

    local tool, remoteName = GetMeleeTool()
    if not tool then
        MeleeAuraSay("请先装备 Axe")
        return
    end
    local remote = GetMeleeRemote(remoteName or "AxeHit")
    if not remote then
        MeleeAuraSay("找不到 Remotes." .. tostring(remoteName or "AxeHit"))
        return
    end
    local target = GetMeleeAuraTarget()
    if not target then return end

    local ok, err = pcall(function() remote:FireServer(target.part) end)
    if ok then
        MeleeAuraCount = MeleeAuraCount + 1
        MeleeAuraSay(string.format("攻击 %s | %s | %.1f studs", target.label, remoteName, target.dist))
    else
        MeleeAuraSay("发送失败: " .. tostring(err))
    end
end

Track(RunService.RenderStepped:Connect(function()
    if IsClosing then return end
    MeleeAuraTick()
    DrawMeleeRange()
    DrawMeleeTarget()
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

print("[犯罪模拟器] 已加载 " .. SCRIPT_VERSION)
