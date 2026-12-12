-- ============================================================
-- SCP: Retro Breach · Ouroboros Project 中文汉化加载器
--
-- 原脚本来自 ScriptBlox / GitHub，使用 WeAreDevs 混淆，源码无法直接改；
-- 这个加载器先运行原脚本，再把运行后出现的界面文字实时替换成中文。
-- 功能逻辑保持原版，只改 Text / PlaceholderText。
--
-- 用法：直接执行本文件。
-- 如果 game:HttpGet 被拦，把 original.lua 放到执行器工作区
-- SCP_Retro_Breach/original.lua，再执行本文件。
-- ============================================================

local SOURCE_URL = "https://raw.githubusercontent.com/Pansito1111/Ouroboros-Project-SCP-RB-Roblox-GUI-/refs/heads/main/Script%20GUI%20SCP%20Retro%20Breach"

local function GetSource()
    local ok, src = pcall(function() return game:HttpGet(SOURCE_URL) end)
    if ok and type(src) == "string" and #src > 100 then return src end
    if type(readfile) == "function" then
        local ok2, fileSrc = pcall(readfile, "SCP_Retro_Breach/original.lua")
        if ok2 and type(fileSrc) == "string" and #fileSrc > 100 then return fileSrc end
        local ok3, fileSrc2 = pcall(readfile, "original.lua")
        if ok3 and type(fileSrc2) == "string" and #fileSrc2 > 100 then return fileSrc2 end
    end
    return nil
end

local source = GetSource()
if not source then
    error("[SCP汉化] 下载原脚本失败，请检查网络或把 original.lua 放到工作区")
end

local loader = loadstring or load
local fn, err = loader(source)
if not fn then
    error("[SCP汉化] 原脚本编译失败: " .. tostring(err))
end
fn()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local MAP = {
    ["Project Ouroboros"] = "乌洛波洛斯计划",
    ["Configuration"] = "配置",
    ["Configuration >_<"] = "配置 >_<",
    ["Dialogue"] = "对话",
    ["Aim"] = "瞄准",
    ["Scramble"] = "干扰",
    ["Mobility"] = "移动",
    ["Access"] = "访问",
    ["Activate"] = "激活",
    ["Apply"] = "应用",
    ["Approach"] = "接近",
    ["Armory"] = "军械库",
    ["Containment Breach"] = "收容失效",
    ["Counter"] = "反击",
    ["Counter Forces"] = "反击部队",
    ["Current Scale:"] = "当前缩放：",
    ["Desactivate"] = "关闭",
    ["Destroy mask"] = "摧毁面具",
    ["Enter"] = "进入",
    ["Escape"] = "逃脱",
    ["Facility Exit"] = "设施出口",
    ["Foundation"] = "基金会",
    ["GOC Allies:"] = "GOC 盟友：",
    ["Goggles"] = "护目镜",
    ["Head"] = "头部",
    ["Hostile"] = "敌对",
    ["How quickly would you like to proceed?"] = "你希望多快推进？",
    ["Initialize"] = "初始化",
    ["Initialized"] = "已初始化",
    ["Interface Scale"] = "界面缩放",
    ["Localize Mask"] = "定位面具",
    ["Lock Interface"] = "锁定界面",
    ["Long conversations are often the most useful."] = "长对话往往最有用。",
    ["MTF Eta-10"] = "MTF Eta-10",
    ["Mask"] = "面具",
    ["Mobile Mode"] = "手机模式",
    ["Mobile Size"] = "手机尺寸",
    ["Movement"] = "移动",
    ["NVG Effect (Red effect)"] = "夜视效果（红色）",
    ["Night Vision Goggles"] = "夜视仪",
    ["Night Vision Goggles Effect"] = "夜视仪效果",
    ["Object class: Keter"] = "项目等级：Keter",
    ["Oh, thank God! Someone has actually found me; for a moment I thought I was finished. I can get us both out of here safely; just open the cell doors for me."] =
        "谢天谢地！终于有人发现我了；我一度以为自己完了。我能带我们俩安全离开这里，只要帮我打开牢门。",
    ["PC Mode"] = "电脑模式",
    ["PC Size"] = "电脑尺寸",
    ["Press Z to activate. Press X to deactivate."] = "按 Z 激活，按 X 关闭。",
    ["Priority focus:"] = "优先目标：",
    ["Restore"] = "恢复",
    ["Restore Interface"] = "恢复界面",
    ["Run [21]"] = "奔跑 [21]",
    ["SCP-035"] = "SCP-035",
    ["SCP-035:"] = "SCP-035：",
    ["SCP-914"] = "SCP-914",
    ["Spawn Waves"] = "生成波次",
    ["Sprint modifier doesn't work on mobile."] = "手机端不支持冲刺修改。",
    ["Subject's response: Stable"] = "对象反应：稳定",
    ["Take Off Mask: P | Wear Mask: N"] = "摘面具：P | 戴面具：N",
    ["Take off mask"] = "摘下面具",
    ["Target assistance:"] = "目标辅助：",
    ["The choice is yours"] = "选择权在你",
    ["Unlock Interface"] = "解锁界面",
    ["Vitals"] = "生命体征",
    ["Walk [14]"] = "行走 [14]",
    ["Wear mask"] = "戴上面具",
    ["Where would you like to go?"] = "你想去哪里？",
    ["You may find this useful."] = "你可能会觉得这个有用。",
    ["Zone: Heavy Containment"] = "区域：重收容区",
    ["Allow me to assist you"] = "让我来帮你",
    ["/See No Evil/"] = "/视而不见/",
    ["Enable"] = "开启",
    ["Disable"] = "关闭",
    ["Active"] = "激活",
    ["Inactive"] = "未激活",
    ["Chaos Insurgency"] = "混沌分裂者",
    ["Class-D"] = "D级人员",
    ["Foundation Personnel"] = "基金会人员",
    ["Global Occult Coalition"] = "全球超自然联盟",
    ["Mobile Task Forces"] = "机动特遣队",
    ["Security Department"] = "安保部",
    ["Serpents Hand"] = "蛇之手",
    ["Everyone thinks they are different."] = "每个人都觉得自己与众不同。",
    ["I assure you, I'm not your enemy."] = "我向你保证，我不是你的敌人。",
    ["I simply wish to leave this place."] = "我只想离开这里。",
    ["Most people stop listening before they understand."] = "大多数人在理解之前就停止倾听了。",
    ["Patience always works, trust me."] = "耐心总是有用的，相信我。",
    ["Some subjects take longer than others."] = "有些对象需要更长时间。",
    ["Tamper Detected!"] = "检测到篡改！",
    ["Trust is a slow process."] = "信任是一个缓慢的过程。",
    ["You are making this unnecessarily difficult."] = "你这是在让事情变得不必要地困难。",
    ["You know, the mobile task force will enter the facility any minute now, guess what they do to roaming Class-D like you..."] =
        "你知道的，机动特遣队随时会进入设施，猜猜他们会怎么处理像你这样乱跑的 D 级人员……",
    ["You only need to listen carefully."] = "你只需要仔细听。",
    ["You seem more reasonable than the others."] = "你看起来比其他人更讲道理。",
    ["You've been unusually quiet."] = "你今天异常安静。",
    ["The choice is yours."] = "选择权在你。",
    ["Long conversations are often the most useful."] = "长对话往往最有用。",
}

local PREFIX = {
    ["Current Scale:"] = "当前缩放：",
    ["Zone:"] = "区域：",
    ["Priority focus:"] = "优先目标：",
    ["Target assistance:"] = "目标辅助：",
    ["GOC Allies:"] = "GOC 盟友：",
    ["Subject's response:"] = "对象反应：",
    ["Object class:"] = "项目等级：",
    ["SCP-035:"] = "SCP-035：",
    ["Run ["] = "奔跑 [",
    ["Walk ["] = "行走 [",
}

local function TranslateText(obj)
    if not obj or not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
    if UserInputService and UserInputService.GetFocusedTextBox then
        local okF, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
        if okF and focused == obj then return end
    end

    local okText, text = pcall(function() return obj.Text end)
    if okText and type(text) == "string" and text ~= "" then
        local zh = MAP[text]
        if zh then
            pcall(function() obj.Text = zh end)
        else
            for prefix, replacement in pairs(PREFIX) do
                if text:sub(1, #prefix) == prefix then
                    pcall(function() obj.Text = replacement .. text:sub(#prefix + 1) end)
                    break
                end
            end
        end
    end

    if obj:IsA("TextBox") then
        local okPlace, placeholder = pcall(function() return obj.PlaceholderText end)
        if okPlace and type(placeholder) == "string" and placeholder ~= "" then
            local zh = MAP[placeholder]
            if zh then pcall(function() obj.PlaceholderText = zh end) end
        end
    end
end

local function ScanRoot(root)
    if not root then return end
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do TranslateText(obj) end
    end)
end

local roots = {}
pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
pcall(function() table.insert(roots, LocalPlayer:WaitForChild("PlayerGui")) end)
pcall(function() table.insert(roots, game:GetService("ReplicatedFirst")) end)

for _, root in ipairs(roots) do
    ScanRoot(root)
    pcall(function()
        root.DescendantAdded:Connect(function(obj)
            task.defer(function() TranslateText(obj) end)
        end)
    end)
end

task.spawn(function()
    for _ = 1, 240 do
        for _, root in ipairs(roots) do ScanRoot(root) end
        task.wait(0.5)
    end
end)

print("[SCP汉化] 已运行原脚本，界面文字开始替换为中文")
