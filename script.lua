-- language: Lua, target: Roblox executor (Luau)
-- Казахи Боги v4.6 — ESP fix + Хади Такташ
-- Все фичи по умолчанию OFF

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")

local lp = Players.LocalPlayer
local PlayerGui = lp:WaitForChild("PlayerGui")

-- ===== CORE =====
local kazanClient = lp:WaitForChild("PlayerScripts"):WaitForChild("KazanClient")

local function try_require(c, n)
    if not c then return nil end
    local x = c:FindFirstChild(n) or c:WaitForChild(n, 3)
    if not x then return nil end
    local ok, m = pcall(require, x)
    if ok and type(m) == "table" then return m end
end
local function find_by_keys(keys)
    local ok, gc = pcall(getgc, true)
    if not ok or type(gc) ~= "table" then return end
    for _, o in pairs(gc) do
        if type(o) == "table" then
            local all = true
            for _, k in ipairs(keys) do
                if type(rawget(o, k)) ~= "function" then all = false; break end
            end
            if all then return o end
        end
    end
end
local StaminaMod = try_require(kazanClient, "Stamina") or find_by_keys({"use","has","setSprint","init"})

local function looks_like_state(t) return type(t) == "table" and type(rawget(t, "Stamina")) == "number" end
local function scan_state(fn)
    if type(fn) ~= "function" then return end
    for i = 1, 16 do
        local ok, name, v = pcall(debug.getupvalue, fn, i)
        if not ok or name == nil then break end
        if looks_like_state(v) then return v end
    end
end
local function resolve_state()
    if StaminaMod then
        for _, n in ipairs({"use","has","setSprint","init"}) do
            local h = scan_state(StaminaMod[n]); if h then return h end
        end
    end
    local ok, gc = pcall(getgc, true)
    if ok then for _, o in pairs(gc) do if looks_like_state(o) and rawget(o, "Notify") then return o end end end
end
local stamina_state = resolve_state()

-- ===== FLAGS =====
local FLAGS = { stamina = false, noclip = false, fly = false,
    esp = false, esp_hp = true, esp_name = true, esp_box = false, whitelist = false }

local AIM = { enabled = false, speed = 300, fov = 220, max_range = 1200,
    key = Enum.KeyCode.Q, menu_key = Enum.KeyCode.RightShift, aim_part = "Head",
    bullet_speed = 1200, vertical_bias = 0.0, lead = true, wall_check = true,
    target_mode = "Nearest", lock = false, lock_max_dist = 300, show_fov = false }

local HS = { enabled = false, max_range = 500, fov = 500, wall_check = false,
    silent_aim = true, aim_offset = 0.15, aim_offset_up = 0.0, team_check = true,
    show_fov = false, target_ring = false }

-- ===== ANTI-STUN =====
local ANTI_STUN = {
    enabled = true,
    _char = nil,
    _conns = {},
}

local function clear_stun_attrs(char)
    if not char then return end
    if ANTI_STUN.enabled then
        pcall(function() char:SetAttribute("StunUntil", 0) end)
    end
end

local function bind_anti_stun(char)
    for _, c in ipairs(ANTI_STUN._conns) do pcall(function() c:Disconnect() end) end
    ANTI_STUN._conns = {}
    ANTI_STUN._char = char
    if not char then return end

    table.insert(ANTI_STUN._conns, char:GetAttributeChangedSignal("StunUntil"):Connect(function()
        if ANTI_STUN.enabled and (char:GetAttribute("StunUntil") or 0) > 0 then
            char:SetAttribute("StunUntil", 0)
        end
    end))
    table.insert(ANTI_STUN._conns, char:GetAttributeChangedSignal("Blocking"):Connect(function()
        if ANTI_STUN.enabled and _G.KAZAN_BLOCK_REQUESTED then
            char:SetAttribute("Blocking", true)
        end
    end))

    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        table.insert(ANTI_STUN._conns, RunService.Heartbeat:Connect(function()
            if not ANTI_STUN.enabled or not hum.Parent then return end
            if hum:GetState() == Enum.HumanoidStateType.Physics
                and not (char:GetAttribute("Knocked") == true) then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end))
    end

    clear_stun_attrs(char)
end
lp.CharacterAdded:Connect(bind_anti_stun)
if lp.Character then bind_anti_stun(lp.Character) end

task.spawn(function()
    while task.wait(0.1) do
        if ANTI_STUN.enabled and lp.Character then
            clear_stun_attrs(lp.Character)
        end
    end
end)

-- ===== FATIGUE (жёсткий сброс) =====
local FATIGUE = {
    enabled = false,
}

local function clear_fatigue()
    if not FATIGUE.enabled then return end
    if lp:GetAttribute("Exhausted") then
        pcall(function() lp:SetAttribute("Exhausted", false) end)
    end
    if (lp:GetAttribute("Fatigue") or 0) ~= 0 then
        pcall(function() lp:SetAttribute("Fatigue", 0) end)
    end
end

task.spawn(function()
    while task.wait(0.1) do
        if FATIGUE.enabled then clear_fatigue() end
    end
end)

lp:GetAttributeChangedSignal("Exhausted"):Connect(function()
    if FATIGUE.enabled and lp:GetAttribute("Exhausted") then
        lp:SetAttribute("Exhausted", false)
    end
end)

lp:GetAttributeChangedSignal("Fatigue"):Connect(function()
    if FATIGUE.enabled and (lp:GetAttribute("Fatigue") or 0) ~= 0 then
        lp:SetAttribute("Fatigue", 0)
    end
end)

-- ===== ORIGINAL LOGIC =====
local WHITELIST, HS_WHITELIST, PROTECT_TEAMS = {}, {}, {}
local HS_WHITELIST_ON, PROTECT_TEAMS_ON = false, false
local aim_holding, menu_open = false, true

-- Добавлена команда "Хади Такташ"
local TEAM_LIST = { "Борисково", "Тяп-Ляп", "Дом-Быт", "Грязь", "БКД", "ОМОН", "Милиция", "Прохожий", "Хади Такташ" }
local TEAM_FILTER, TEAM_COLORS = {}, {}
TEAM_COLORS = {
    ["Борисково"] = Color3.fromRGB(100, 150, 220), 
    ["Тяп-Ляп"] = Color3.fromRGB(230, 170, 70),
    ["Дом-Быт"] = Color3.fromRGB(160, 120, 200), 
    ["Грязь"] = Color3.fromRGB(140, 100, 70),
    ["БКД"] = Color3.fromRGB(200, 200, 90), 
    ["ОМОН"] = Color3.fromRGB(220, 70, 70),
    ["Милиция"] = Color3.fromRGB(70, 140, 220), 
    ["Прохожий"] = Color3.fromRGB(180, 180, 180),
    ["Хади Такташ"] = Color3.fromRGB(120, 255, 120), -- Новый цвет (зелёный)
}
for _, t in ipairs(TEAM_LIST) do TEAM_FILTER[t] = true end
local ALL_TEAMS = true

local function team_name(plr) local t = plr.Team; return t and t.Name or nil end
local function team_color(n) if n and TEAM_COLORS[n] then return TEAM_COLORS[n] end; return Color3.fromRGB(180,180,180) end
local function team_protected(plr)
    if not PROTECT_TEAMS_ON then return false end
    local tn = team_name(plr)
    return tn ~= nil and PROTECT_TEAMS[tn] == true
end

local function set_sprint(held)
    if not stamina_state then stamina_state = resolve_state() end
    if stamina_state then pcall(function() stamina_state.SprintHeld = held end) end
end
UserInputService.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == Enum.KeyCode.LeftShift then set_sprint(true) end end)
UserInputService.InputEnded:Connect(function(i) if i.KeyCode == Enum.KeyCode.LeftShift then set_sprint(false) end end)

local function set_character_opts(char)
    local hum = char:WaitForChild("Humanoid", 5); if not hum then return end
    pcall(function() hum.BreakJointsOnDeath = false end)
    pcall(function() hum.RequiresNeck = false end)
end
if lp.Character then task.spawn(set_character_opts, lp.Character) end
lp.CharacterAdded:Connect(function(c) task.spawn(set_character_opts, c) end)

task.spawn(function()
    while task.wait(0.1) do
        if FLAGS.noclip and lp.Character then
            for _, p in ipairs(lp.Character:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
            end
        end
    end
end)

local fly_conn, fly_bv, fly_bg
local function stop_fly()
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.PlatformStand = false end) end
    if fly_bv then pcall(function() fly_bv:Destroy() end); fly_bv = nil end
    if fly_bg then pcall(function() fly_bg:Destroy() end); fly_bg = nil end
    if fly_conn then pcall(function() fly_conn:Disconnect() end); fly_conn = nil end
end
local function start_fly()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    hum.PlatformStand = true
    fly_bv = Instance.new("BodyVelocity"); fly_bv.MaxForce = Vector3.new(1e5,1e5,1e5); fly_bv.Velocity = Vector3.zero; fly_bv.Parent = hrp
    fly_bg = Instance.new("BodyGyro"); fly_bg.MaxTorque = Vector3.new(1e5,1e5,1e5); fly_bg.P = 1500; fly_bg.Parent = hrp
    local cam = workspace.CurrentCamera
    fly_conn = RunService.RenderStepped:Connect(function()
        if not FLAGS.fly or not char.Parent or not hrp.Parent then return end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
        fly_bv.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
        fly_bg.CFrame = cam.CFrame
    end)
end

local TARGET = { name = "", enabled = false, player = nil, offset_front = 3, offset_side = 0.8, offset_up = 0, teleport_rate = 0.05, _last_tp = 0 }
local function find_player_by_name(n)
    if not n or n == "" then return nil end
    n = n:lower()
    for _, p in ipairs(Players:GetPlayers()) do if p ~= lp and p.Name:lower():find(n, 1, true) then return p end end
end
local function target_root()
    local p = TARGET.player; if not p or not p.Parent then return nil end
    local c = p.Character; if not c then return nil end
    local hrp = c:FindFirstChild("HumanoidRootPart"); local hum = c:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return hrp, hum
end
RunService.RenderStepped:Connect(function()
    if not TARGET.enabled then return end
    if not TARGET.player then TARGET.player = find_player_by_name(TARGET.name); if not TARGET.player then return end end
    local th = target_root(); if not th then TARGET.player = find_player_by_name(TARGET.name); return end
    local my = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart"); if not my then return end
    local now = os.clock(); if now - TARGET._last_tp < TARGET.teleport_rate then return end; TARGET._last_tp = now
    local pos = th.Position; local lk = th.CFrame.LookVector; local rt = th.CFrame.RightVector
    local dest = pos + lk * TARGET.offset_front + rt * TARGET.offset_side + Vector3.new(0, TARGET.offset_up, 0)
    pcall(function() my.CFrame = CFrame.new(dest, pos); my.AssemblyLinearVelocity = Vector3.zero; my.AssemblyAngularVelocity = Vector3.zero end)
end)

local PIN = 100
local function tick_stamina()
    if not FLAGS.stamina then return end
    if not stamina_state then stamina_state = resolve_state() end
    if not stamina_state then return end
    stamina_state.Stamina = PIN
end
RunService.Stepped:Connect(function() pcall(tick_stamina) end)
RunService.Heartbeat:Connect(function() pcall(tick_stamina) end)

-- ===== ИСПРАВЛЕННЫЙ ESP ФИЛЬТР =====
local esp_data = {}
local function should_show(plr)
    if plr == lp then return false end
    if not FLAGS.esp then return false end
    
    local tn = team_name(plr)
    
    -- Если фильтр "Все команды" ВКЛ, показываем всех
    if ALL_TEAMS then return true end
    
    -- Если фильтр ВЫКЛ, показываем только тех, у кого тумблер команды ВКЛ
    if tn == nil or TEAM_FILTER[tn] == nil then 
        return false -- Если команда не найдена в списке, скрываем
    end
    return TEAM_FILTER[tn] == true
end

local function destroy_esp(plr)
    local d = esp_data[plr]; if not d then return end
    if d.conn then d.conn:Disconnect() end
    if d.highlight then d.highlight:Destroy() end
    if d.billboard then d.billboard:Destroy() end
    esp_data[plr] = nil
end
local function build_esp(plr)
    destroy_esp(plr)
    local char = plr.Character; if not char then return end
    local head = char:FindFirstChild("Head"); if not head then return end
    local tn = team_name(plr); local col = team_color(tn)
    if team_protected(plr) then col = Color3.fromRGB(230, 90, 100) end
    local label = tn and (plr.Name .. " [" .. tn .. "]") or plr.Name
    local hl = Instance.new("Highlight"); hl.FillColor = col; hl.FillTransparency = 0.7; hl.OutlineColor = col
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = char
    local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(120, 30); bb.StudsOffset = Vector3.new(0, 2.2, 0); bb.AlwaysOnTop = true; bb.Parent = head
    local nl = Instance.new("TextLabel"); nl.Size = UDim2.new(1, 0, 0, 12); nl.BackgroundTransparency = 1; nl.Text = label
    nl.TextColor3 = col; nl.TextStrokeTransparency = 0.3; nl.Font = Enum.Font.GothamBold; nl.TextSize = 10; nl.Parent = bb
    local hb = Instance.new("Frame"); hb.Size = UDim2.new(0.8, 0, 0, 3); hb.Position = UDim2.new(0.1, 0, 0, 15); hb.BackgroundColor3 = Color3.fromRGB(30,30,30); hb.BorderSizePixel = 0; hb.Parent = bb
    Instance.new("UICorner", hb).CornerRadius = UDim.new(1, 0)
    local hf = Instance.new("Frame"); hf.Size = UDim2.new(1, 0, 1, 0); hf.BackgroundColor3 = Color3.fromRGB(70,200,110); hf.BorderSizePixel = 0; hf.Parent = hb
    Instance.new("UICorner", hf).CornerRadius = UDim.new(1, 0)
    local hll = Instance.new("TextLabel"); hll.Size = UDim2.new(1, 0, 0, 10); hll.Position = UDim2.new(0, 0, 0, 19); hll.BackgroundTransparency = 1; hll.Text = "100"; hll.TextColor3 = Color3.fromRGB(255,255,255); hll.TextStrokeTransparency = 0.3; hll.Font = Enum.Font.GothamBold; hll.TextSize = 9; hll.Parent = bb
    esp_data[plr] = { highlight = hl, billboard = bb, name_lbl = nl, hp_fill = hf, hp_lbl = hll, hp_bar = hb }
    esp_data[plr].conn = plr.CharacterAdded:Connect(function() task.wait(0.3); if should_show(plr) then build_esp(plr) end end)
end
local function refresh_esp(plr)
    local d = esp_data[plr]; if not d then return end
    if not should_show(plr) then
        if d.highlight then d.highlight.Enabled = false end
        if d.billboard then d.billboard.Enabled = false end
        return
    end
    local char = plr.Character; if not char then destroy_esp(plr); return end
    local head = char:FindFirstChild("Head"); if not head then destroy_esp(plr); return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local tn = team_name(plr); local col = team_color(tn)
    if team_protected(plr) then col = Color3.fromRGB(230, 90, 100) end
    d.highlight.Enabled = true
    d.billboard.Enabled = FLAGS.esp_hp or FLAGS.esp_name
    d.highlight.FillColor = col; d.highlight.OutlineColor = col
    d.name_lbl.Text = tn and (plr.Name .. " [" .. tn .. "]") or plr.Name
    d.name_lbl.TextColor3 = col; d.name_lbl.Visible = FLAGS.esp_name
    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    d.hp_fill.Size = UDim2.new(pct, 0, 1, 0)
    d.hp_fill.BackgroundColor3 = pct > 0.5 and Color3.fromRGB(70,200,110) or (pct > 0.25 and Color3.fromRGB(230,190,70) or Color3.fromRGB(220,70,70))
    d.hp_lbl.Text = tostring(math.floor(hum.Health))
    d.hp_bar.Visible = FLAGS.esp_hp
    d.hp_lbl.Visible = FLAGS.esp_hp
end
task.spawn(function()
    while task.wait(0.25) do
        if FLAGS.esp then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= lp then
                    if not esp_data[plr] then 
                        if should_show(plr) then build_esp(plr) end
                    else 
                        refresh_esp(plr) 
                    end
                end
            end
        else
            for _, d in pairs(esp_data) do
                if d.highlight then d.highlight.Enabled = false end
                if d.billboard then d.billboard.Enabled = false end
            end
        end
    end
end)
Players.PlayerRemoving:Connect(destroy_esp)

local draw_boxes = {}
local function destroy_draw_box(plr)
    local d = draw_boxes[plr]; if not d then return end
    if d.conn then d.conn:Disconnect() end
    if d.box then pcall(function() d.box:Remove() end) end
    if d.name then pcall(function() d.name:Remove() end) end
    draw_boxes[plr] = nil
end
local function create_draw_box(plr)
    destroy_draw_box(plr)
    local box = Drawing.new("Square"); box.Visible = false; box.Color = team_color(team_name(plr)); box.Thickness = 1; box.Filled = false
    local name = Drawing.new("Text"); name.Visible = false; name.Center = true; name.Outline = true; name.OutlineColor = Color3.new(0,0,0); name.Size = 14; name.Font = 2; name.Color = team_color(team_name(plr)); name.Text = plr.Name
    draw_boxes[plr] = { box = box, name = name }
    draw_boxes[plr].conn = RunService.RenderStepped:Connect(function()
        if not FLAGS.esp or not FLAGS.esp_box then box.Visible = false; name.Visible = false; return end
        if not should_show(plr) then box.Visible = false; name.Visible = false; return end
        local char = plr.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local rp = char.HumanoidRootPart
            local position, onScreen = workspace.CurrentCamera:WorldToViewportPoint(rp.Position)
            if onScreen then
                local top = workspace.CurrentCamera:WorldToViewportPoint(rp.Position + Vector3.new(0, 3, 0))
                local bottom = workspace.CurrentCamera:WorldToViewportPoint(rp.Position - Vector3.new(0, 3.5, 0))
                local sy = math.abs(top.Y - bottom.Y); local sx = sy * 0.6
                local bx = position.X - sx / 2; local by = position.Y - sy / 2
                box.Size = Vector2.new(sx, sy); box.Position = Vector2.new(bx, by)
                local tn = team_name(plr)
                box.Color = team_protected(plr) and Color3.fromRGB(230, 90, 100) or team_color(tn)
                box.Visible = true
                if FLAGS.esp_name then
                    name.Visible = true; name.Color = box.Color
                    name.Text = tn and (plr.Name .. " [" .. tn .. "]") or plr.Name
                    name.Position = Vector2.new(position.X, by - 16)
                else name.Visible = false end
            else box.Visible = false; name.Visible = false end
        else box.Visible = false; name.Visible = false end
    end)
end
for _, player in ipairs(Players:GetPlayers()) do if player ~= lp then create_draw_box(player) end end
Players.PlayerAdded:Connect(create_draw_box); Players.PlayerRemoving:Connect(destroy_draw_box)

local function is_whitelisted(plr) return FLAGS.whitelist and WHITELIST[plr.Name] == true end
local function is_enemy(plr)
    if plr == lp then return false end
    local char = plr.Character; if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum or hum.Health <= 0 then return false end
    if lp.Team and plr.Team and lp.Team == plr.Team then return false end
    if team_protected(plr) then return false end
    return true
end
local function aim_part_of(char)
    if AIM.aim_part == "Head" then return char:FindFirstChild("Head") end
    if AIM.aim_part == "UpperTorso" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
end
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.IgnoreWater = true
local function is_visible(part)
    if not AIM.wall_check then return true end
    local cam = workspace.CurrentCamera; if not cam then return false end
    local filters = {lp.Character, cam}
    if part.Parent then for _, v in ipairs(part.Parent:GetDescendants()) do if v ~= part and v:IsA("BasePart") then table.insert(filters, v) end end end
    rp.FilterDescendantsInstances = filters
    local hit = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp)
    if not hit then return true end
    return hit.Instance and hit.Instance:IsDescendantOf(part.Parent)
end
local function aim_point_for(part, cpos)
    local pos = part.Position
    if AIM.lead and part.AssemblyLinearVelocity then
        local t = (pos - cpos).Magnitude / math.max(AIM.bullet_speed, 1)
        pos = pos + part.AssemblyLinearVelocity * t
    end
    if AIM.vertical_bias ~= 0 then pos = pos + Vector3.new(0, AIM.vertical_bias, 0) end
    return pos
end
local locked_plr = nil
local function clear_lock() locked_plr = nil end
local function lock_target()
    if not locked_plr then return nil end
    if not AIM.lock or not is_enemy(locked_plr) then clear_lock(); return nil end
    local char = locked_plr.Character; local part = char and aim_part_of(char)
    if not part then clear_lock(); return nil end
    local cam = workspace.CurrentCamera; if not cam then clear_lock(); return nil end
    if (part.Position - cam.CFrame.Position).Magnitude > AIM.lock_max_dist then clear_lock(); return nil end
    return part
end
local function pick_target()
    local cam = workspace.CurrentCamera; if not cam then return nil end
    local cpos = cam.CFrame.Position
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local bp, bpart, bs = nil, nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if is_enemy(plr) and not is_whitelisted(plr) then
            local part = aim_part_of(plr.Character)
            if part and is_visible(part) then
                local ap = aim_point_for(part, cpos)
                local wd = (ap - cpos).Magnitude
                if wd <= AIM.max_range then
                    local sp, onScreen = cam:WorldToViewportPoint(ap)
                    if onScreen and sp.Z > 0 then
                        local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if sd <= AIM.fov then
                            local score = AIM.target_mode == "Nearest" and wd or sd
                            if score < bs then bp, bpart, bs = plr, part, score end
                        end
                    end
                end
            end
        end
    end
    return bp, bpart
end
local function rotate_towards(cam, tpos, dt)
    local cur = cam.CFrame; local look = (tpos - cur.Position).Unit
    local dot = math.clamp(cur.LookVector:Dot(look), -1, 1); local angle = math.acos(dot)
    if angle <= 0.0001 then return cur end
    local ms = math.rad(AIM.speed) * dt
    if angle <= ms then return CFrame.lookAt(cur.Position, cur.Position + look) end
    local t = ms / angle
    return CFrame.lookAt(cur.Position, cur.Position + cur.LookVector:Lerp(look, t).Unit)
end
RunService.RenderStepped:Connect(function(dt)
    if not AIM.enabled or not aim_holding then return end
    local cam = workspace.CurrentCamera; if not cam then return end
    local part = lock_target()
    if not part then local plr, p = pick_target(); if AIM.lock and plr then locked_plr = plr end; part = p end
    if not part then return end
    cam.CFrame = rotate_towards(cam, aim_point_for(part, cam.CFrame.Position), dt)
end)
UserInputService.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == AIM.key then aim_holding = true end end)
UserInputService.InputEnded:Connect(function(i) if i.KeyCode == AIM.key then aim_holding = false; clear_lock() end end)

local fov_circle = Drawing.new("Circle")
fov_circle.Thickness = 1.5; fov_circle.Transparency = 0.7; fov_circle.Color = Color3.fromRGB(120, 210, 150)
fov_circle.Filled = false; fov_circle.NumSides = 64; fov_circle.Visible = false
RunService.RenderStepped:Connect(function()
    if not AIM.show_fov or not AIM.enabled then fov_circle.Visible = false; return end
    local cam = workspace.CurrentCamera; if not cam then fov_circle.Visible = false; return end
    fov_circle.Visible = true
    fov_circle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    fov_circle.Radius = AIM.fov
end)

local GUN_SIG = {"fire","reload","onFx","init","setAim","getAmmo"}
local function find_gun()
    local ok, gc = pcall(getgc, true)
    if not ok or type(gc) ~= "table" then return nil end
    for _, o in pairs(gc) do
        if type(o) == "table" then
            local all = true
            for _, k in ipairs(GUN_SIG) do
                if type(rawget(o, k)) ~= "function" then all = false; break end
            end
            if all then return o end
        end
    end
end
local GUN = find_gun()

local hs_ray = RaycastParams.new(); hs_ray.FilterType = Enum.RaycastFilterType.Exclude; hs_ray.IgnoreWater = true
local function hs_visible(part)
    if not HS.wall_check then return true end
    local cam = workspace.CurrentCamera; if not cam then return false end
    local filters = {lp.Character, cam}
    for _, v in ipairs(part.Parent:GetDescendants()) do
        if v ~= part and v:IsA("BasePart") then table.insert(filters, v) end
    end
    hs_ray.FilterDescendantsInstances = filters
    local hit = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, hs_ray)
    if not hit then return true end
    return hit.Instance and hit.Instance:IsDescendantOf(part.Parent)
end
local function hs_aim_point(head)
    return head.Position
        + Vector3.new(0, HS.aim_offset_up, 0)
        - Vector3.new(0, HS.aim_offset, 0)
end
local function hs_team_ok(plr)
    if plr == lp then return false end
    if HS_WHITELIST_ON and HS_WHITELIST[plr.Name] then return false end
    if team_protected(plr) then return false end
    if not HS.team_check then return true end
    if lp.Team and plr.Team and lp.Team == plr.Team then return false end
    return true
end
local function pick_head()
    local cam = workspace.CurrentCamera; if not cam then return nil end
    local cam_pos = cam.CFrame.Position
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local best, best_sd = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if hs_team_ok(plr) then
            local char = plr.Character
            local head = char and char:FindFirstChild("Head")
            if head then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and hs_visible(head) then
                    local aimp = hs_aim_point(head)
                    local d = (aimp - cam_pos).Magnitude
                    if d <= HS.max_range then
                        local sp, on_screen = cam:WorldToViewportPoint(aimp)
                        if on_screen and sp.Z > 0 then
                            local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if sd <= HS.fov and sd < best_sd then best, best_sd = head, sd end
                        end
                    end
                end
            end
        end
    end
    return best
end

local hooking = false
local function hook_fire()
    if not GUN or not GUN.fire or hooking then return end
    hooking = true
    local orig_fire = GUN.fire
    GUN.fire = function(...)
        if not HS.enabled then return orig_fire(...) end
        local head = pick_head()
        if not head then return orig_fire(...) end
        local cam = workspace.CurrentCamera
        if not cam then return orig_fire(...) end
        local saved_cf = cam.CFrame
        local origin = saved_cf.Position
        local dir = (hs_aim_point(head) - origin).Unit
        pcall(function() cam.CFrame = CFrame.lookAt(origin, origin + dir) end)
        local ok, err = pcall(orig_fire, ...)
        if HS.silent_aim then pcall(function() cam.CFrame = saved_cf end) end
        if not ok then warn("[казахи-боги-headshot] fire error:", err) end
    end
end
hook_fire()
task.spawn(function()
    while not GUN do
        GUN = find_gun()
        if GUN then hook_fire() end
        task.wait(1)
    end
end)

local hs_fov_circle = Drawing.new("Circle")
hs_fov_circle.Thickness = 1.5; hs_fov_circle.Transparency = 0.7
hs_fov_circle.Color = Color3.fromRGB(230, 90, 100)
hs_fov_circle.Filled = false; hs_fov_circle.NumSides = 64; hs_fov_circle.Visible = false
RunService.RenderStepped:Connect(function()
    if not HS.enabled or not HS.show_fov then hs_fov_circle.Visible = false; return end
    local cam = workspace.CurrentCamera; if not cam then hs_fov_circle.Visible = false; return end
    hs_fov_circle.Visible = true
    hs_fov_circle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    hs_fov_circle.Radius = HS.fov
end)

local target_ring = Drawing.new("Circle"); target_ring.Thickness = 2; target_ring.Transparency = 0.85
target_ring.NumSides = 48; target_ring.Filled = false; target_ring.Color = Color3.fromRGB(230, 90, 100); target_ring.Visible = false
local target_fill = Drawing.new("Circle"); target_fill.Thickness = 0; target_fill.Transparency = 0.18
target_fill.NumSides = 32; target_fill.Filled = true; target_fill.Color = Color3.fromRGB(230, 90, 100); target_fill.Visible = false
local target_label = Drawing.new("Text"); target_label.Visible = false; target_label.Center = true
target_label.Outline = true; target_label.OutlineColor = Color3.new(0,0,0); target_label.Size = 13
target_label.Font = 2; target_label.Color = Color3.fromRGB(230, 90, 100)

local ring_pulse = 0
RunService.RenderStepped:Connect(function(dt)
    ring_pulse = (ring_pulse + dt * 2.2) % (math.pi * 2)
    if not HS.enabled or not HS.target_ring then target_ring.Visible = false; target_fill.Visible = false; target_label.Visible = false; return end
    local head = pick_head()
    if not head then target_ring.Visible = false; target_fill.Visible = false; target_label.Visible = false; return end
    local cam = workspace.CurrentCamera
    if not cam then target_ring.Visible = false; target_fill.Visible = false; target_label.Visible = false; return end
    local aimp = hs_aim_point(head)
    local sp, on_screen = cam:WorldToViewportPoint(aimp)
    if not on_screen or sp.Z <= 0 then target_ring.Visible = false; target_fill.Visible = false; target_label.Visible = false; return end
    local dist = (aimp - cam.CFrame.Position).Magnitude
    local radius = math.clamp(1800 / math.max(dist, 1), 10, 60)
    target_ring.Position = Vector2.new(sp.X, sp.Y); target_ring.Radius = radius + math.sin(ring_pulse) * 2; target_ring.Visible = true
    target_fill.Position = Vector2.new(sp.X, sp.Y); target_fill.Radius = radius - 2; target_fill.Visible = true
    local plr = Players:GetPlayerFromCharacter(head.Parent)
    target_label.Text = plr and plr.Name or "TARGET"
    target_label.Position = Vector2.new(sp.X, sp.Y - radius - 18); target_label.Visible = true
end)

-- ============================================================
-- ===== UI =====
-- ============================================================
local C = {
    bg0   = Color3.fromRGB(15, 16, 20),
    bg1   = Color3.fromRGB(21, 23, 29),
    card  = Color3.fromRGB(28, 31, 39),
    cardH = Color3.fromRGB(36, 40, 50),
    brd   = Color3.fromRGB(46, 51, 64),
    brdH  = Color3.fromRGB(78, 86, 108),
    fg    = Color3.fromRGB(238, 240, 246),
    fgDim = Color3.fromRGB(172, 178, 194),
    fgMut = Color3.fromRGB(132, 139, 158),
    acc   = Color3.fromRGB(122, 214, 152),
    accD  = Color3.fromRGB(62, 132, 92),
    red   = Color3.fromRGB(236, 110, 122),
}

local SZ = { W = 660, H = 520, SB = 172, HH = 58, R = 10 }
local TT = {
    fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    med  = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) return mk("UICorner", {CornerRadius = UDim.new(0, r or SZ.R)}, o) end
local function stroked(o, col, th)
    return mk("UIStroke", {Color = col or C.brd, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end
local function padding(o, p)
    return mk("UIPadding", {
        PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
        PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p)
    }, o)
end

local gui = mk("ScreenGui", {
    Name = "KazakhBogiV46", ResetOnSpawn = false, DisplayOrder = 500,
    IgnoreGuiInset = true, Enabled = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local root = mk("Frame", {
    Name = "Root", Size = UDim2.fromOffset(SZ.W, SZ.H),
    Position = UDim2.new(0.5, -SZ.W/2, 0.5, -SZ.H/2),
    BackgroundTransparency = 1, BorderSizePixel = 0
}, gui)
mk("UIScale", {Scale = 1}, root)

local body = mk("Frame", {
    Name = "Body", Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.bg0, BorderSizePixel = 0,
    ClipsDescendants = true, Active = true
}, root)
corner(body, SZ.R)
stroked(body, C.brd, 1)

-- ===== header =====
local header = mk("Frame", {
    Name = "Header", Size = UDim2.new(1, 0, 0, SZ.HH),
    BackgroundColor3 = C.bg1, BorderSizePixel = 0, Active = true
}, body)
mk("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.brd, BorderSizePixel = 0
}, header)

local logo = mk("Frame", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(0, 18, 0.5, -15),
    BackgroundColor3 = C.acc, BorderSizePixel = 0
}, header)
corner(logo, 8)
mk("TextLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Text = "Б", Font = Enum.Font.GothamBold, TextSize = 16,
    TextColor3 = C.bg0
}, logo)

mk("TextLabel", {
    Size = UDim2.new(0, 260, 0, 20), Position = UDim2.new(0, 60, 0, 12),
    BackgroundTransparency = 1, Text = "КАЗАХИ БОГИ",
    Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.fg,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)
mk("TextLabel", {
    Size = UDim2.new(0, 320, 0, 16), Position = UDim2.new(0, 60, 0, 32),
    BackgroundTransparency = 1, Text = "v4.6 · ESP fix + Хади Такташ",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.fgMut,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local pill = mk("Frame", {
    Size = UDim2.fromOffset(96, 26), Position = UDim2.new(1, -166, 0.5, -13),
    BackgroundColor3 = C.card, BorderSizePixel = 0
}, header)
corner(pill, 13); stroked(pill, C.brd, 1)
local dot = mk("Frame", {
    Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 12, 0.5, -4),
    BackgroundColor3 = C.acc, BorderSizePixel = 0
}, pill); corner(dot, 4)
mk("TextLabel", {
    Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(0, 28, 0, 0),
    BackgroundTransparency = 1, Text = "READY",
    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.fgDim,
    TextXAlignment = Enum.TextXAlignment.Left
}, pill)

local closeBtn = mk("TextButton", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -42, 0.5, -15),
    BackgroundColor3 = C.card, Text = "×", Font = Enum.Font.GothamBold,
    TextSize = 20, TextColor3 = C.fgDim, BorderSizePixel = 0, AutoButtonColor = false
}, header)
corner(closeBtn, 8); stroked(closeBtn, C.brd, 1)
closeBtn.MouseEnter:Connect(function()
    TweenService:Create(closeBtn, TT.fast, {BackgroundColor3 = C.red, TextColor3 = C.fg}):Play()
end)
closeBtn.MouseLeave:Connect(function()
    TweenService:Create(closeBtn, TT.fast, {BackgroundColor3 = C.card, TextColor3 = C.fgDim}):Play()
end)

-- ===== sidebar =====
local sidebar = mk("Frame", {
    Name = "Sidebar", Size = UDim2.new(0, SZ.SB, 1, -SZ.HH - 16),
    Position = UDim2.new(0, 10, 0, SZ.HH + 8),
    BackgroundColor3 = C.bg1, BorderSizePixel = 0
}, body)
corner(sidebar, 10); stroked(sidebar, C.brd, 1)

mk("TextLabel", {
    Size = UDim2.new(1, -24, 0, 16), Position = UDim2.new(0, 14, 0, 14),
    BackgroundTransparency = 1, Text = "NAVIGATION",
    Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.fgMut,
    TextXAlignment = Enum.TextXAlignment.Left
}, sidebar)

local sbList = mk("Frame", {
    Size = UDim2.new(1, -16, 1, -48), Position = UDim2.new(0, 8, 0, 38),
    BackgroundTransparency = 1
}, sidebar)
mk("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, sbList)

-- ===== content =====
local content = mk("Frame", {
    Name = "Content", Size = UDim2.new(1, -SZ.SB - 32, 1, -SZ.HH - 16),
    Position = UDim2.new(0, SZ.SB + 22, 0, SZ.HH + 8),
    BackgroundTransparency = 1
}, body)

local pages, pageItems, navButtons, currentPage = {}, {}, {}, nil
local buildPage, buildPageName = nil, nil

local function get_page(name)
    if pages[name] then return pages[name] end
    local p = mk("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, ScrollBarImageColor3 = C.brdH, ScrollBarImageTransparency = 0.2,
        CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
        ClipsDescendants = true
    }, content)
    mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, p)
    padding(p, 2)
    pages[name] = p; pageItems[name] = {}
    buildPage, buildPageName = p, name
    return p
end

local function switch_page(name)
    if currentPage == name then return end
    for n, p in pairs(pages) do if n ~= name then p.Visible = false end end
    local p = get_page(name)
    p.Visible = true; p.CanvasPosition = Vector2.zero
    currentPage = name
end

local function add_nav(name, icon)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.bg1,
        Text = "", BorderSizePixel = 0, AutoButtonColor = false
    }, sbList)
    corner(btn, 8)
    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9),
        BackgroundColor3 = C.acc, BorderSizePixel = 0, BackgroundTransparency = 1
    }, btn)
    corner(bar, 2)
    local ic = mk("TextLabel", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 14, 0.5, -10),
        BackgroundTransparency = 1, Text = icon,
        Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.fgDim
    }, btn)
    local lb = mk("TextLabel", {
        Size = UDim2.new(1, -52, 1, 0), Position = UDim2.new(0, 40, 0, 0),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fgDim,
        TextXAlignment = Enum.TextXAlignment.Left
    }, btn)

    local function on()
        TweenService:Create(btn, TT.med, {BackgroundColor3 = C.card}):Play()
        TweenService:Create(bar, TT.fast, {BackgroundTransparency = 0, Size = UDim2.new(0, 3, 1, 0), Position = UDim2.new(0, 0, 0.5, -18)}):Play()
        TweenService:Create(lb, TT.fast, {TextColor3 = C.fg}):Play()
        TweenService:Create(ic, TT.fast, {TextColor3 = C.acc}):Play()
    end
    local function off()
        TweenService:Create(btn, TT.fast, {BackgroundColor3 = C.bg1}):Play()
        TweenService:Create(bar, TT.fast, {BackgroundTransparency = 1, Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9)}):Play()
        TweenService:Create(lb, TT.fast, {TextColor3 = C.fgDim}):Play()
        TweenService:Create(ic, TT.fast, {TextColor3 = C.fgDim}):Play()
    end

    btn.MouseEnter:Connect(function()
        if currentPage ~= name then
            TweenService:Create(btn, TT.fast, {BackgroundColor3 = C.cardH}):Play()
            TweenService:Create(lb, TT.fast, {TextColor3 = C.fg}):Play()
        end
    end)
    btn.MouseLeave:Connect(function() if currentPage ~= name then off() end end)
    btn.MouseButton1Click:Connect(function()
        for n, nb in pairs(navButtons) do if n ~= name then nb.off() end end
        on(); switch_page(name)
    end)
    navButtons[name] = {on = on, off = off}
end

-- ===== widgets =====
local function section(parent, text)
    local w = mk("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, parent)
    local d = mk("Frame", {
        Size = UDim2.fromOffset(4, 4), Position = UDim2.new(0, 2, 0.5, -2),
        BackgroundColor3 = C.acc, BorderSizePixel = 0
    }, w); corner(d, 2)
    mk("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0), Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1, Text = string.upper(text),
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.fgMut,
        TextXAlignment = Enum.TextXAlignment.Left
    }, w)
end

local function card(parent, height)
    local c = mk("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.card,
        BorderSizePixel = 0, ClipsDescendants = false
    }, parent)
    corner(c, 8); stroked(c, C.brd, 1)
    c.MouseEnter:Connect(function()
        TweenService:Create(c, TT.fast, {BackgroundColor3 = C.cardH}):Play()
        local st = c:FindFirstChildOfClass("UIStroke")
        if st then TweenService:Create(st, TT.fast, {Color = C.brdH}):Play() end
    end)
    c.MouseLeave:Connect(function()
        TweenService:Create(c, TT.fast, {BackgroundColor3 = C.card}):Play()
        local st = c:FindFirstChildOfClass("UIStroke")
        if st then TweenService:Create(st, TT.fast, {Color = C.brd}):Play() end
    end)
    if buildPage and buildPageName then table.insert(pageItems[buildPageName], c) end
    return c
end

local function switch_ui(tr, fill, kn, on)
    TweenService:Create(kn, TT.fast, {
        Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = on and C.fg or C.fgDim
    }):Play()
    TweenService:Create(fill, TT.fast, {
        Size = on and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 0, 1, 0)
    }):Play()
    TweenService:Create(tr, TT.fast, {BackgroundColor3 = on and C.accD or C.bg0}):Play()
end

local function toggle(parent, name, get, set, sub)
    local c = card(parent, sub and 48 or 42)
    mk("TextLabel", {
        Size = UDim2.new(1, -88, 0, sub and 18 or 42),
        Position = UDim2.new(0, 14, 0, sub and 6 or 0),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    if sub then
        mk("TextLabel", {
            Size = UDim2.new(1, -88, 0, 14), Position = UDim2.new(0, 14, 0, 25),
            BackgroundTransparency = 1, Text = sub,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.fgMut,
            TextXAlignment = Enum.TextXAlignment.Left
        }, c)
    end
    local tr = mk("Frame", {
        Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = get() and C.accD or C.bg0, BorderSizePixel = 0
    }, c); corner(tr, 12); stroked(tr, C.brd, 1)
    local fill = mk("Frame", {
        Size = get() and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.acc, BorderSizePixel = 0
    }, tr); corner(fill, 11)
    local kn = mk("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = get() and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = get() and C.fg or C.fgDim, BorderSizePixel = 0
    }, tr); corner(kn, 9)
    local hit = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""
    }, c)
    hit.MouseButton1Click:Connect(function()
        local v = not get(); set(v); switch_ui(tr, fill, kn, v)
    end)
end

local function slider(parent, name, min, max, get, set, dec)
    dec = dec or 0
    local c = card(parent, 56)
    mk("TextLabel", {
        Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 14, 0, 7),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local vl = mk("TextLabel", {
        Size = UDim2.new(0, 76, 0, 20), Position = UDim2.new(1, -90, 0, 7),
        BackgroundTransparency = 1, Text = tostring(get()),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.acc,
        TextXAlignment = Enum.TextXAlignment.Right
    }, c)
    local tr = mk("Frame", {
        Size = UDim2.new(1, -28, 0, 5), Position = UDim2.new(0, 14, 1, -18),
        BackgroundColor3 = C.bg0, BorderSizePixel = 0
    }, c); corner(tr, 2)
    local fl = mk("Frame", {
        Size = UDim2.new((get() - min) / math.max(1, max - min), 0, 1, 0),
        BackgroundColor3 = C.acc, BorderSizePixel = 0
    }, tr); corner(fl, 2)
    local kn = mk("Frame", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(fl.Size.X.Scale, 0, 0.5, 0),
        BackgroundColor3 = C.fg, BorderSizePixel = 0
    }, tr); corner(kn, 7)
    local drag = false
    local function setFrom(x)
        local rel = math.clamp((x - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
        local v = min + (max - min) * rel
        if dec == 0 then v = math.floor(v + 0.5) else v = math.floor(v * (10^dec) + 0.5) / (10^dec) end
        set(v); vl.Text = tostring(v)
        fl.Size = UDim2.new(rel, 0, 1, 0); kn.Position = UDim2.new(rel, 0, 0.5, 0)
    end
    local hit = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, -30), Position = UDim2.new(0, 0, 1, -30),
        BackgroundTransparency = 1, Text = ""
    }, c)
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; setFrom(i.Position.X) end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then setFrom(i.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
end

local function keybind(parent, name, get, set)
    local c = card(parent, 44)
    mk("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local b = mk("TextButton", {
        Size = UDim2.fromOffset(126, 28), Position = UDim2.new(1, -140, 0.5, -14),
        BackgroundColor3 = C.bg0, Text = get().Name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        BorderSizePixel = 0, AutoButtonColor = false
    }, c); corner(b, 7); stroked(b, C.brd, 1)
    local listening = false
    b.MouseButton1Click:Connect(function()
        listening = true; b.Text = "..."
        TweenService:Create(b, TT.fast, {BackgroundColor3 = C.accD}):Play()
    end)
    UserInputService.InputBegan:Connect(function(i, g)
        if listening and not g and i.UserInputType == Enum.UserInputType.Keyboard then
            set(i.KeyCode); b.Text = i.KeyCode.Name; listening = false
            TweenService:Create(b, TT.fast, {BackgroundColor3 = C.bg0}):Play()
        end
    end)
end

local function dropdown(parent, name, opts, get, set)
    local c = card(parent, 44)
    mk("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local b = mk("TextButton", {
        Size = UDim2.fromOffset(126, 28), Position = UDim2.new(1, -140, 0.5, -14),
        BackgroundColor3 = C.bg0, Text = get(),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        BorderSizePixel = 0, AutoButtonColor = false
    }, c); corner(b, 7); stroked(b, C.brd, 1)
    local open, list = false, nil
    local function close()
        if list then list:Destroy(); list = nil end
        open = false; c.ZIndex = 1
    end
    b.MouseButton1Click:Connect(function()
        if open then close(); return end
        open = true; c.ZIndex = 20
        list = mk("Frame", {
            Size = UDim2.new(0, 126, 0, #opts * 26 + 8), Position = UDim2.new(1, -140, 1, 6),
            BackgroundColor3 = C.bg1, BorderSizePixel = 0, ClipsDescendants = true
        }, c); corner(list, 7); stroked(list, C.brdH, 1)
        mk("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, list)
        padding(list, 4)
        for _, opt in ipairs(opts) do
            local o = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card,
                Text = opt, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = C.fg, BorderSizePixel = 0, AutoButtonColor = false
            }, list); corner(o, 5)
            o.MouseEnter:Connect(function() o.BackgroundColor3 = C.cardH end)
            o.MouseLeave:Connect(function() o.BackgroundColor3 = C.card end)
            o.MouseButton1Click:Connect(function()
                set(opt); b.Text = opt; close()
            end)
        end
    end)
end

local function input(parent, name, get, set, ph)
    local c = card(parent, 64)
    mk("TextLabel", {
        Size = UDim2.new(1, -24, 0, 16), Position = UDim2.new(0, 14, 0, 9),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local tb = mk("TextBox", {
        Size = UDim2.new(1, -28, 0, 28), Position = UDim2.new(0, 14, 0, 29),
        BackgroundColor3 = C.bg0, BorderSizePixel = 0,
        Text = get() or "", PlaceholderText = ph or "",
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.fg,
        PlaceholderColor3 = C.fgMut, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c); corner(tb, 6); stroked(tb, C.brd, 1)
    mk("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, tb)
    tb:GetPropertyChangedSignal("Text"):Connect(function() set(tb.Text) end)
end

local function action(parent, name, cb, accent)
    local c = card(parent, 42)
    local b = mk("TextButton", {
        Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
        BackgroundColor3 = accent and C.accD or C.bg0, Text = name,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        BorderSizePixel = 0, AutoButtonColor = false
    }, c); corner(b, 6)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TT.fast, {BackgroundColor3 = accent and C.acc or C.cardH, TextColor3 = accent and C.bg0 or C.fg}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TT.fast, {BackgroundColor3 = accent and C.accD or C.bg0, TextColor3 = C.fg}):Play()
    end)
    b.MouseButton1Click:Connect(function() cb() end)
end

-- ===== nav + pages =====
add_nav("Main", "◆")
add_nav("Visuals", "◉")
add_nav("Aimbot", "⌖")
add_nav("Target", "◎")
add_nav("Whitelist", "★")

local p = get_page("Main")
section(p, "General")
toggle(p, "Stamina", function() return FLAGS.stamina end, function(v) FLAGS.stamina = v end, "бесконечная выносливость")
toggle(p, "No Fatigue", function() return FATIGUE.enabled end, function(v) FATIGUE.enabled = v; clear_fatigue() end, "сброс Exhausted / Fatigue")
toggle(p, "Noclip", function() return FLAGS.noclip end, function(v) FLAGS.noclip = v end, "проход сквозь стены")
toggle(p, "Fly (E)", function() return FLAGS.fly end, function(v) FLAGS.fly = v end, "полёт по WASD")
section(p, "Anti-Stun")
toggle(p, "Anti-Stun", function() return ANTI_STUN.enabled end, function(v) ANTI_STUN.enabled = v; clear_stun_attrs(lp.Character) end, "снимает StunUntil")

p = get_page("Visuals")
section(p, "ESP")
toggle(p, "ESP вкл", function() return FLAGS.esp end, function(v) FLAGS.esp = v end)
toggle(p, "Drawing Box", function() return FLAGS.esp_box end, function(v) FLAGS.esp_box = v end)
toggle(p, "Показывать имя", function() return FLAGS.esp_name end, function(v) FLAGS.esp_name = v end)
toggle(p, "Показывать HP", function() return FLAGS.esp_hp end, function(v) FLAGS.esp_hp = v end)
section(p, "Team filter")
do
    local c = card(p, 44)
    mk("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = "Все команды",
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local b = mk("TextButton", {
        Size = UDim2.fromOffset(126, 28), Position = UDim2.new(1, -140, 0.5, -14),
        BackgroundColor3 = C.accD, Text = ALL_TEAMS and "ВКЛ" or "ВЫКЛ",
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        BorderSizePixel = 0, AutoButtonColor = false
    }, c); corner(b, 7); stroked(b, C.brd, 1)
    b.MouseButton1Click:Connect(function()
        ALL_TEAMS = not ALL_TEAMS
        b.Text = ALL_TEAMS and "ВКЛ" or "ВЫКЛ"
        b.BackgroundColor3 = ALL_TEAMS and C.accD or C.bg0
    end)
end
for _, tn in ipairs(TEAM_LIST) do
    local c = card(p, 40)
    local d = mk("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = team_color(tn), BorderSizePixel = 0
    }, c); corner(d, 4)
    mk("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 30, 0, 0),
        BackgroundTransparency = 1, Text = tn,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local tr = mk("Frame", {
        Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = TEAM_FILTER[tn] and C.accD or C.bg0, BorderSizePixel = 0
    }, c); corner(tr, 12); stroked(tr, C.brd, 1)
    local fl = mk("Frame", {
        Size = UDim2.new(TEAM_FILTER[tn] and 1 or 0, 0, 1, 0),
        BackgroundColor3 = C.acc, BorderSizePixel = 0
    }, tr); corner(fl, 11)
    local kn = mk("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = TEAM_FILTER[tn] and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = TEAM_FILTER[tn] and C.fg or C.fgDim, BorderSizePixel = 0
    }, tr); corner(kn, 9)
    local hit = mk("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, c)
    hit.MouseButton1Click:Connect(function()
        TEAM_FILTER[tn] = not TEAM_FILTER[tn]
        switch_ui(tr, fl, kn, TEAM_FILTER[tn])
    end)
end

p = get_page("Aimbot")
section(p, "Aimbot")
keybind(p, "Клавиша аима", function() return AIM.key end, function(v) AIM.key = v end)
toggle(p, "Enabled", function() return AIM.enabled end, function(v) AIM.enabled = v end)
toggle(p, "Wall Check", function() return AIM.wall_check end, function(v) AIM.wall_check = v end)
toggle(p, "Lead", function() return AIM.lead end, function(v) AIM.lead = v end)
toggle(p, "Target Lock", function() return AIM.lock end, function(v) AIM.lock = v; if not v then clear_lock() end end)
toggle(p, "FOV Circle", function() return AIM.show_fov end, function(v) AIM.show_fov = v end)
section(p, "Settings")
dropdown(p, "Target Mode", {"Nearest", "Crosshair"}, function() return AIM.target_mode end, function(v) AIM.target_mode = v end)
dropdown(p, "Aim Part", {"Head", "HumanoidRootPart", "UpperTorso"}, function() return AIM.aim_part end, function(v) AIM.aim_part = v end)
slider(p, "Speed", 5, 3000, function() return AIM.speed end, function(v) AIM.speed = v end, 0)
slider(p, "FOV", 20, 800, function() return AIM.fov end, function(v) AIM.fov = v end, 0)
slider(p, "Max Range", 10, 2000, function() return AIM.max_range end, function(v) AIM.max_range = v end, 0)
slider(p, "Lock Dist", 50, 1000, function() return AIM.lock_max_dist end, function(v) AIM.lock_max_dist = v end, 0)
slider(p, "Bullet Speed", 100, 3000, function() return AIM.bullet_speed end, function(v) AIM.bullet_speed = v end, 0)
slider(p, "Vertical Bias", -3, 3, function() return AIM.vertical_bias end, function(v) AIM.vertical_bias = v end, 2)
section(p, "Headshot")
toggle(p, "Always Headshot", function() return HS.enabled end, function(v) HS.enabled = v end, "хук fire → голова")
toggle(p, "Wall Check (HS)", function() return HS.wall_check end, function(v) HS.wall_check = v end)
toggle(p, "Silent Aim", function() return HS.silent_aim end, function(v) HS.silent_aim = v end, "камера не дёргается")
toggle(p, "Team Check (HS)", function() return HS.team_check end, function(v) HS.team_check = v end, "не стрелять в своих")
toggle(p, "FOV Circle (HS)", function() return HS.show_fov end, function(v) HS.show_fov = v end)
toggle(p, "Target Ring (HS)", function() return HS.target_ring end, function(v) HS.target_ring = v end, "кружок на голове цели")
slider(p, "Max Range (HS)", 50, 2000, function() return HS.max_range end, function(v) HS.max_range = v end, 0)
slider(p, "FOV (HS)", 20, 1000, function() return HS.fov end, function(v) HS.fov = v end, 0)
slider(p, "Aim Offset (down)", 0, 2, function() return HS.aim_offset end, function(v) HS.aim_offset = v end, 2)
slider(p, "Aim Offset (up)", 0, 5, function() return HS.aim_offset_up end, function(v) HS.aim_offset_up = v end, 2)

p = get_page("Target")
section(p, "Target Pull")
input(p, "Ник цели", function() return TARGET.name end, function(v) TARGET.name = v; TARGET.player = find_player_by_name(v) end, "ник игрока")
toggle(p, "Телепорт к цели", function() return TARGET.enabled end, function(v) TARGET.enabled = v end)
slider(p, "Дистанция", 1, 12, function() return TARGET.offset_front end, function(v) TARGET.offset_front = v end, 0)
slider(p, "Боковое смещение", 0, 4, function() return TARGET.offset_side end, function(v) TARGET.offset_side = v end, 1)

p = get_page("Whitelist")
section(p, "HS Whitelist — ники")
toggle(p, "HS Whitelist активен", function() return HS_WHITELIST_ON end, function(v) HS_WHITELIST_ON = v end, "исключает ники из сайлент-аима")
input(p, "HS ники через запятую", function() return "" end, function(v)
    HS_WHITELIST = {}
    for n in string.gmatch(v, "([^,%s]+)") do HS_WHITELIST[n] = true end
end, "ник1, ник2")
section(p, "Team Whitelist — команды")
toggle(p, "Team Whitelist активен", function() return PROTECT_TEAMS_ON end, function(v) PROTECT_TEAMS_ON = v end, "не аимить выбранные команды")
for _, tn in ipairs(TEAM_LIST) do
    local c = card(p, 40)
    local d = mk("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = team_color(tn), BorderSizePixel = 0
    }, c); corner(d, 4)
    mk("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 30, 0, 0),
        BackgroundTransparency = 1, Text = tn .. " (protect)",
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left
    }, c)
    local init = PROTECT_TEAMS[tn] == true
    local tr = mk("Frame", {
        Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = init and C.red or C.bg0, BorderSizePixel = 0
    }, c); corner(tr, 12); stroked(tr, C.brd, 1)
    local fl = mk("Frame", {
        Size = UDim2.new(init and 1 or 0, 0, 1, 0),
        BackgroundColor3 = C.red, BorderSizePixel = 0
    }, tr); corner(fl, 11)
    local kn = mk("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = init and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = init and C.fg or C.fgDim, BorderSizePixel = 0
    }, tr); corner(kn, 9)
    local hit = mk("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, c)
    hit.MouseButton1Click:Connect(function()
        PROTECT_TEAMS[tn] = not PROTECT_TEAMS[tn]
        local v = PROTECT_TEAMS[tn]
        TweenService:Create(kn, TT.fast, {
            Position = v and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
            BackgroundColor3 = v and C.fg or C.fgDim
        }):Play()
        TweenService:Create(fl, TT.fast, {Size = UDim2.new(v and 1 or 0, 0, 1, 0)}):Play()
        TweenService:Create(tr, TT.fast, {BackgroundColor3 = v and C.red or C.bg0}):Play()
    end)
end
section(p, "Aimbot Whitelist — ники")
toggle(p, "Aimbot Whitelist активен", function() return FLAGS.whitelist end, function(v) FLAGS.whitelist = v end, "исключает ники из обычного аимбота")
input(p, "Aimbot ники через запятую", function() return "" end, function(v)
    WHITELIST = {}
    for n in string.gmatch(v, "([^,%s]+)") do WHITELIST[n] = true end
end, "ник1, ник2")

-- ===== open/close =====
local function set_menu(open)
    menu_open = open
    if open then
        gui.Enabled = true
        root.Size = UDim2.fromOffset(SZ.W, SZ.H)
    else
        gui.Enabled = false
    end
end
closeBtn.MouseButton1Click:Connect(function() set_menu(false) end)

task.wait(0.05)
switch_page("Main")
if navButtons["Main"] then navButtons["Main"].on() end
set_menu(true)

-- ===== drag =====
local hdrag, hstart, hpos
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        hdrag = true; hstart = i.Position; hpos = root.Position
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then hdrag = false end
end)
UserInputService.InputChanged:Connect(function(i)
    if hdrag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - hstart
        root.Position = UDim2.new(hpos.X.Scale, hpos.X.Offset + d.X, hpos.Y.Scale, hpos.Y.Offset + d.Y)
    end
end)

-- ===== resize =====
local resize = mk("TextButton", {
    Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -24, 1, -24),
    BackgroundColor3 = C.card, BackgroundTransparency = 0.3,
    Text = "⋰", Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = C.fgDim, BorderSizePixel = 0, AutoButtonColor = false
}, body); corner(resize, 5)
local rs, rstart, rsize
resize.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        rs = true; rstart = i.Position; rsize = root.Size
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then rs = false end
end)
UserInputService.InputChanged:Connect(function(i)
    if rs and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - rstart
        root.Size = UDim2.fromOffset(
            math.clamp(rsize.X.Offset + d.X, 460, 900),
            math.clamp(rsize.Y.Offset + d.Y, 340, 760)
        )
    end
end)

-- ===== hotkeys =====
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == AIM.menu_key then set_menu(not menu_open) end
    if input.KeyCode == Enum.KeyCode.E then
        FLAGS.fly = not FLAGS.fly
        if FLAGS.fly then start_fly() else stop_fly() end
    elseif input.KeyCode == Enum.KeyCode.N then
        FLAGS.noclip = not FLAGS.noclip
        if not FLAGS.noclip and lp.Character then
            for _, pp in ipairs(lp.Character:GetDescendants()) do
                if pp:IsA("BasePart") then pcall(function() pp.CanCollide = true end) end
            end
        end
    end
end)

-- ===== FightFX =====
task.spawn(function()
    local FightFX
    for _ = 1, 40 do
        local ok, gc = pcall(getgc, true)
        if ok and type(gc) == "table" then
            for _, o in pairs(gc) do
                if type(o) == "table"
                    and type(rawget(o, "splatter")) == "function"
                    and type(rawget(o, "onHurt")) == "function"
                    and type(rawget(o, "knockout")) == "function"
                    and type(rawget(o, "groundBlood")) == "function" then
                    FightFX = o; break
                end
            end
        end
        if FightFX then break end
        task.wait(0.25)
    end
    if not FightFX then return end
    FightFX.splatter = function() end
    FightFX.knockout = function() end
    FightFX.onHurt = function(a1, a2, a3, a4)
        if a3 == "block" then FightFX.flash(Color3.fromRGB(230, 225, 210), 0.18, 0.18); return end
        if a3 == "parry" then FightFX.flash(Color3.fromRGB(240, 220, 160), 0.25, 0.3); return end
        FightFX.flash(Color3.fromRGB(120, 6, 4), 0.25, 0.3)
    end
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("BlurEffect") and c.Name == "KazanHitBlur" then c.Size = 0 end
        if c:IsA("BlurEffect") and c.Name == "KazanKoBlur" then c.Size = 0; c.Enabled = false end
        if c:IsA("ColorCorrectionEffect") and c.Name == "KazanHitCC" then c.Saturation = 0; c.Contrast = 0; c.Enabled = false end
        if c:IsA("ColorCorrectionEffect") and c.Name == "KazanKoCC" then c.Enabled = false end
    end
end)
