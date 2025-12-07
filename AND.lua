-- 加载Rayfield UI库
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source.lua'))()

-- 创建主窗口
local Window = Rayfield:CreateWindow({
    Name = "枪械游戏辅助",
    LoadingTitle = "加载中...",
    LoadingSubtitle = "腾讯元宝制作",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "GunGameScript",
        FileName = "Settings"
    },
    Discord = {
        Enabled = true,
        Invite = "dQw4w9WgXcQ",
        RememberJoins = true
    },
    KeySystem = false
})

-- 玩家状态变量
local Player = game:GetService("Players").LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- 获取玩家阵营
local function getTeam()
    if Player.Team then
        return Player.Team.Name:lower()
    end
    return "none"
end

-- 获取敌方阵营
local function getEnemyTeam()
    local team = getTeam()
    if team == "red" then
        return "blue"
    elseif team == "blue" then
        return "red"
    end
    return "none"
end

-- 创建ESP高亮对象
local function createESP(player)
    if player.Character then
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESPHighlight"
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = player.Character
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NameTag"
        billboard.Adornee = player.Character:FindFirstChild("Head") or player.Character:FindFirstChildWhichIsA("BasePart")
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.AlwaysOnTop = true
        
        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.TextColor3 = Color3.new(1, 1, 1)
        textLabel.TextStrokeTransparency = 0
        textLabel.Font = Enum.Font.SourceSansBold
        textLabel.TextScaled = true
        textLabel.Text = player.Name
        textLabel.Parent = billboard
        
        billboard.Parent = player.Character
        return highlight, billboard
    end
    return nil, nil
end

-- 移除ESP
local function removeESP(character)
    if character then
        local highlight = character:FindFirstChild("ESPHighlight")
        if highlight then highlight:Destroy() end
        
        local nameTag = character:FindFirstChild("NameTag")
        if nameTag then nameTag:Destroy() end
    end
end

-- 标签栏1: 透视功能
local ESPTab = Window:CreateTab("透视", 4483362458) -- 图标ID

-- 主开关
local ESPToggle = ESPTab:CreateToggle({
    Name = "透视主开关",
    CurrentValue = false,
    Flag = "ESP_Main",
    Callback = function(Value)
        if Value then
            local enemyTeam = getEnemyTeam()
            for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
                if plr ~= Player and plr.Team and plr.Team.Name:lower() == enemyTeam then
                    createESP(plr)
                end
            end
        else
            for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
                if plr.Character then
                    removeESP(plr.Character)
                end
            end
        end
    end
})

-- 透视名称开关
local NameToggle = ESPTab:CreateToggle({
    Name = "显示名称",
    CurrentValue = true,
    Flag = "ESP_Names",
    Callback = function(Value)
        for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
            if plr.Character then
                local nameTag = plr.Character:FindFirstChild("NameTag")
                if nameTag then
                    nameTag.Enabled = Value
                end
            end
        end
    end
})

-- 标签栏2: 自瞄功能
local AimbotTab = Window:CreateTab("自瞄", 4483362458)

-- 自瞄开关
local AimbotToggle = AimbotTab:CreateToggle({
    Name = "自瞄开关",
    CurrentValue = false,
    Flag = "Aimbot_Main",
    Callback = function(Value)
        _G.AimbotEnabled = Value
    end
})
_G.AimbotEnabled = false

-- 圆圈大小调整
local CircleSizeSlider = AimbotTab:CreateSlider({
    Name = "自瞄圆圈大小",
    Range = {1, 50},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 15,
    Flag = "Aimbot_CircleSize",
    Callback = function(Value)
        _G.CircleSize = Value
    end
})
_G.CircleSize = 15

-- 自瞄圆圈绘制
local circle = Drawing.new("Circle")
circle.Visible = false
circle.Color = Color3.fromRGB(255, 0, 0)
circle.Thickness = 2
circle.Filled = false

-- 自瞄逻辑
spawn(function()
    while true do
        if _G.AimbotEnabled and UserInputService:GetMouseLocation().Y > 36 then
            circle.Visible = true
            circle.Radius = _G.CircleSize
            circle.Position = UserInputService:GetMouseLocation()
            
            local enemyTeam = getEnemyTeam()
            local closestPlayer = nil
            local shortestDistance = math.huge
            
            for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
                if plr ~= Player and plr.Team and plr.Team.Name:lower() == enemyTeam and plr.Character then
                    local head = plr.Character:FindFirstChild("Head")
                    if head then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                        if onScreen then
                            local mousePos = UserInputService:GetMouseLocation()
                            local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                            
                            if distance < shortestDistance then
                                shortestDistance = distance
                                closestPlayer = plr
                            end
                        end
                    end
                end
            end
            
            if closestPlayer and closestPlayer.Character then
                local head = closestPlayer.Character:FindFirstChild("Head")
                if head then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
                end
            end
        else
            circle.Visible = false
        end
        wait()
    end
end)

-- 标签栏3: 子弹追踪
local BulletTab = Window:CreateTab("子弹追踪", 4483362458)

-- 子弹追踪开关
local BulletTrackToggle = BulletTab:CreateToggle({
    Name = "子弹追踪",
    CurrentValue = false,
    Flag = "Bullet_Track",
    Callback = function(Value)
        _G.BulletTracking = Value
    end
})
_G.BulletTracking = false

-- 子弹穿墙开关
local WallbangToggle = BulletTab:CreateToggle({
    Name = "子弹穿墙",
    CurrentValue = false,
    Flag = "Wallbang",
    Callback = function(Value)
        _G.WallbangEnabled = Value
    end
})
_G.WallbangEnabled = false

-- 子弹追踪逻辑
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if _G.BulletTracking and (method == "FireServer" or method == "InvokeServer") then
        local remoteName = self.Name:lower()
        if remoteName:find("bullet") or remoteName:find("shoot") or remoteName:find("fire") then
            local enemyTeam = getEnemyTeam()
            for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
                if plr ~= Player and plr.Team and plr.Team.Name:lower() == enemyTeam and plr.Character then
                    local rootPart = plr.Character:FindFirstChild("HumanoidRootPart")
                    if rootPart then
                        args[1] = rootPart.Position
                        break
                    end
                end
            end
        end
    end
    
    return oldNamecall(self, unpack(args))
end)

-- 穿墙射线检测修改
local oldRaycast = RaycastParams.new().FilterDescendantsInstances
RaycastParams.new().FilterDescendantsInstances = function(...)
    if _G.WallbangEnabled then
        return {}
    end
    return oldRaycast(...)
end

-- 标签栏4: 主题设置
local ThemeTab = Window:CreateTab("主题", 4483362458)

-- 主题选择
local themes = {
    {Name = "默认", Theme = "Default"},
    {Name = "暗黑", Theme = "Dark"},
    {Name = "霓虹", Theme = "Neon"},
    {Name = "赛博朋克", Theme = "Cyberpunk"},
    {Name = "简约", Theme = "Light"}
}

local ThemeDropdown = ThemeTab:CreateDropdown({
    Name = "选择主题",
    Options = {"默认", "暗黑", "霓虹", "赛博朋克", "简约"},
    CurrentOption = "默认",
    Flag = "ThemeSelector",
    Callback = function(option)
        local themeMap = {
            ["默认"] = "Default",
            ["暗黑"] = "Dark",
            ["霓虹"] = "Neon",
            ["赛博朋克"] = "Cyberpunk",
            ["简约"] = "Light"
        }
        Rayfield:SetTheme(themeMap[option])
    end
})

-- 背景效果
local BackgroundToggle = ThemeTab:CreateToggle({
    Name = "背景模糊效果",
    CurrentValue = true,
    Flag = "BackgroundBlur",
    Callback = function(value)
        Rayfield:SetBlur(value)
    end
})

-- 透明度调节
local TransparencySlider = ThemeTab:CreateSlider({
    Name = "界面透明度",
    Range = {0, 100},
    Increment = 5,
    Suffix = "%",
    CurrentValue = 90,
    Flag = "UI_Transparency",
    Callback = function(value)
        Rayfield:SetTransparency(value / 100)
    end
})

-- 颜色选择器
local AccentColor = ThemeTab:CreateColorPicker({
    Name = "强调色",
    Color = Color3.fromRGB(0, 170, 255),
    Flag = "AccentColor",
    Callback = function(color)
        Rayfield:SetAccentColor(color)
    end
})

-- 通知
Rayfield:Notify({
    Title = "脚本已加载",
    Content = "腾讯元宝制作的枪械游戏辅助",
    Duration = 5,
    Image = "rbxassetid://4483362458"
})

-- 玩家加入/离开时更新ESP
game:GetService("Players").PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        if ESPToggle.Value and plr.Team and plr.Team.Name:lower() == getEnemyTeam() then
            createESP(plr)
        end
    end)
end)

game:GetService("Players").PlayerRemoving:Connect(function(plr)
    if plr.Character then
        removeESP(plr.Character)
    end
end)

-- 队伍变更时更新ESP
Player:GetPropertyChangedSignal("Team"):Connect(function()
    if ESPToggle.Value then
        ESPToggle:Callback(false)
        ESPToggle:Callback(true)
    end
end)
