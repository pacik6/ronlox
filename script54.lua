 -- ===== SESSION PREFLIGHT =====
do
    local ok, err = pcall(function() return game:GetService("Players") end)
    if not ok then
        local recovered = false
        pcall(function()
            local gv
            if type(getgenv) == "function" then
                local gok, genv = pcall(getgenv)
                if gok then gv = genv end
            end
            local guard = type(gv) == "table" and gv.__quoin_nc_guard or nil
            local saved = type(guard) == "table" and guard[game] or nil
            local mt = type(getrawmetatable) == "function" and getrawmetatable(game) or nil
            if type(saved) == "function" and type(mt) == "table" then
                if type(setreadonly) == "function" then pcall(setreadonly, mt, false) end
                local aok = pcall(function() mt.__namecall = saved end)
                if type(setreadonly) == "function" then pcall(setreadonly, mt, true) end
                if aok then
                    recovered = pcall(function() return game:GetService("Players") end)
                end
            end
        end)
        if not recovered then
            warn("[quoin] namecall is broken in this session: " .. tostring(err))
            warn("[quoin] fully close Roblox, reopen it, disable autoexec of the old build, then run this file once.")
            return
        end
        print("[quoin] restored original namecall from guard")
    end
end
print("[quoin] build nc3")
local a=game:GetService("Players")
local b=game:GetService("RunService")
local c=game:GetService("UserInputService")
local d=game:GetService("TweenService")
local e=game:GetService("ReplicatedStorage")
local f=game:GetService("Lighting")
local g=a.LocalPlayer
local h=g:WaitForChild("PlayerGui")
local i=g:WaitForChild("PlayerScripts"):WaitForChild("KazanClient")

local function j(k,l)if not k then return nil end local m=k:FindFirstChild(l)or k:WaitForChild(l,3)if not m then return nil end local n,o=pcall(require,m)if n and type(o)=="table"then return o end end
local function p(q)local r,s=pcall(getgc,true)if not r or type(s)~="table"then return end for _,t in pairs(s)do if type(t)=="table"then local u=true for _,v in ipairs(q)do if type(rawget(t,v))~="function"then u=false break end end if u then return t end end end end
local w=j(i,"Stamina")or p({"use","has","setSprint","init"})
local function x(y)return type(y)=="table"and type(rawget(y,"Stamina"))=="number"end
local function z(a1)if type(a1)~="function"then return end for a2=1,16 do local a3,a4,a5=pcall(debug.getupvalue,a1,a2)if not a3 or a4==nil then break end if x(a5)then return a5 end end end
local function a6()if w then for _,a7 in ipairs({"use","has","setSprint","init"})do local a8=z(w[a7])if a8 then return a8 end end end local a9,a10=pcall(getgc,true)if a9 then for _,a11 in pairs(a10)do if x(a11)and rawget(a11,"Notify")then return a11 end end end end
local a12=a6()

-- ===== UNLOAD SYSTEM =====
local CLEANUP = { conns = {}, guis = {}, draws = {}, fx = {} }
local function track(conn) table.insert(CLEANUP.conns, conn) return conn end
local function track_gui(gui) table.insert(CLEANUP.guis, gui) return gui end
local function track_draw(draw) table.insert(CLEANUP.draws, draw) return draw end
local function track_fx(inst) table.insert(CLEANUP.fx, inst) return inst end

local function unload()
    for _, cn in ipairs(CLEANUP.conns) do pcall(function() cn:Disconnect() end) end
    for _, gu in ipairs(CLEANUP.guis) do pcall(function() gu:Destroy() end) end
    for _, dr in ipairs(CLEANUP.draws) do pcall(function() dr:Remove() end) end
    for _, fx in ipairs(CLEANUP.fx) do pcall(function() fx:Destroy() end) end
    CLEANUP.conns, CLEANUP.guis, CLEANUP.draws, CLEANUP.fx = {}, {}, {}, {}

    for _, plr in ipairs(a:GetPlayers()) do
        local esp = a129 and a129[plr]
        if esp then
            if esp.highlight then pcall(function() esp.highlight:Destroy() end) end
            if esp.billboard then pcall(function() esp.billboard:Destroy() end) end
            a129[plr] = nil
        end
        local box = a160 and a160[plr]
        if box then
            if box.conn then pcall(function() box.conn:Disconnect() end) end
            if box.box then pcall(function() box.box:Remove() end) end
            if box.name then pcall(function() box.name:Remove() end) end
            a160[plr] = nil
        end
    end

    if a95 then pcall(a95) end
    if g.Character then
        local hum = g.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
        for _, p in ipairs(g.Character:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
        end
    end
    print("[Kazakh] Unloaded")
end

-- ===== СТАРЫЙ КОД =====
local a13={a14=false,a15=false,a16=false,a17=false,a18=true,a19=true,a20=false,a21=false}
local a22={a23=false,a24=300,a25=220,a26=1200,a27=Enum.KeyCode.Q,a28=Enum.KeyCode.RightShift,a29="Head",a30=1200,a31=0.0,a32=false,a33=true,a34="Nearest",a35=false,a36=300,a37=false}
local a38={a39=false,a40=2000,a41=500,a42=false,a43=false,a44=0.0,a45=0.0,a46=true,a47=false,a48=false,a49=false,a50=0,a51="ring"}
local a49={a50=true,_a51=nil,_a52={}}
local function a53(a54)if not a54 then return end if a49.a50 then pcall(function()a54:SetAttribute("StunUntil",0)end)end end
local function a55(a56)for _,a57 in ipairs(a49._a52)do pcall(function()a57:Disconnect()end)end a49._a52={}a49._a51=a56 if not a56 then return end table.insert(a49._a52,a56:GetAttributeChangedSignal("StunUntil"):Connect(function()if a49.a50 and(a56:GetAttribute("StunUntil")or 0)>0 then a56:SetAttribute("StunUntil",0)end end))table.insert(a49._a52,track(a56:GetAttributeChangedSignal("Blocking"):Connect(function()if a49.a50 and _G.KAZAN_BLOCK_REQUESTED then a56:SetAttribute("Blocking",true)end end)))local a58=a56:WaitForChild("Humanoid",5)if a58 then table.insert(a49._a52,track(b.Heartbeat:Connect(function()if not a49.a50 or not a58.Parent then return end if a58:GetState()==Enum.HumanoidStateType.Physics and not(a56:GetAttribute("Knocked")==true)then pcall(function()a58:ChangeState(Enum.HumanoidStateType.Running)end)end end)))end a53(a56)end
track(g.CharacterAdded:Connect(a55))if g.Character then a55(g.Character)end
task.spawn(function()while task.wait(.1)do if a49.a50 and g.Character then a53(g.Character)end end end)
local a59={a60=false}
local function a61()if not a59.a60 then return end if g:GetAttribute("Exhausted")then pcall(function()g:SetAttribute("Exhausted",false)end)end if(g:GetAttribute("Fatigue")or 0)~=0 then pcall(function()g:SetAttribute("Fatigue",0)end)end end
task.spawn(function()while task.wait(.1)do if a59.a60 then a61()end end end)
track(g:GetAttributeChangedSignal("Exhausted"):Connect(function()if a59.a60 and g:GetAttribute("Exhausted")then g:SetAttribute("Exhausted",false)end end))
track(g:GetAttributeChangedSignal("Fatigue"):Connect(function()if a59.a60 and(g:GetAttribute("Fatigue")or 0)~=0 then g:SetAttribute("Fatigue",0)end end))
local a62,a63,a64={},{},{}local a65,a66=false,false local a67,a68=false,true
local a69={"Борисково","Тяп-Ляп","Дом-Быт","Грязь","БКД","ОМОН","Милиция","Прохожий","Хади Такташ"}
local a70,a71={},{}
a71={["Борисково"]=Color3.fromRGB(100,150,220),["Тяп-Ляп"]=Color3.fromRGB(230,170,70),["Дом-Быт"]=Color3.fromRGB(160,120,200),["Грязь"]=Color3.fromRGB(140,100,70),["БКД"]=Color3.fromRGB(200,200,90),["ОМОН"]=Color3.fromRGB(220,70,70),["Милиция"]=Color3.fromRGB(70,140,220),["Прохожий"]=Color3.fromRGB(180,180,180),["Хади Такташ"]=Color3.fromRGB(120,255,120)}
for _,a72 in ipairs(a69)do a70[a72]=true end
local a73=true
local function a74(a75)local a76=a75.Team return a76 and a76.Name or nil end
local function a77(a78)if a78 and a71[a78]then return a71[a78]end return Color3.fromRGB(180,180,180)end
local function a79(a80)if not a66 then return false end local a81=a74(a80)return a81~=nil and a64[a81]==true end
local function a82(a83)if not a12 then a12=a6()end if a12 then pcall(function()a12.SprintHeld=a83 end)end end
track(c.InputBegan:Connect(function(a84,a85)if a85 then return end if a84.KeyCode==Enum.KeyCode.LeftShift then a82(true)end end))
track(c.InputEnded:Connect(function(a86)if a86.KeyCode==Enum.KeyCode.LeftShift then a82(false)end end))
local function a87(a88)local a89=a88:WaitForChild("Humanoid",5)if not a89 then return end pcall(function()a89.BreakJointsOnDeath=false end)pcall(function()a89.RequiresNeck=false end)end
if g.Character then task.spawn(a87,g.Character)end
track(g.CharacterAdded:Connect(function(a90)task.spawn(a87,a90)end))
task.spawn(function()while task.wait(.1)do if a13.a15 and g.Character then for _,a91 in ipairs(g.Character:GetDescendants())do if a91:IsA("BasePart")and a91.CanCollide then pcall(function()a91.CanCollide=false end)end end end end end)
local a92,a93,a94
local function a95()local a96=g.Character and g.Character:FindFirstChildOfClass("Humanoid")if a96 then pcall(function()a96.PlatformStand=false end)end if a93 then pcall(function()a93:Destroy()end)a93=nil end if a94 then pcall(function()a94:Destroy()end)a94=nil end if a92 then pcall(function()a92:Disconnect()end)a92=nil end end
local function a97()local a98=g.Character local a99=a98 and a98:FindFirstChild("HumanoidRootPart")local a100=a98 and a98:FindFirstChildOfClass("Humanoid")if not a99 or not a100 then return end a100.PlatformStand=true a93=Instance.new("BodyVelocity")a93.MaxForce=Vector3.new(1e5,1e5,1e5)a93.Velocity=Vector3.zero a93.Parent=a99 a94=Instance.new("BodyGyro")a94.MaxTorque=Vector3.new(1e5,1e5,1e5)a94.P=1500 a94.Parent=a99 local a101=workspace.CurrentCamera a92=b.RenderStepped:Connect(function()if not a13.a16 or not a98.Parent or not a99.Parent then return end local a102=Vector3.zero if c:IsKeyDown(Enum.KeyCode.W)then a102+=a101.CFrame.LookVector end if c:IsKeyDown(Enum.KeyCode.S)then a102-=a101.CFrame.LookVector end if c:IsKeyDown(Enum.KeyCode.A)then a102-=a101.CFrame.RightVector end if c:IsKeyDown(Enum.KeyCode.D)then a102+=a101.CFrame.RightVector end if c:IsKeyDown(Enum.KeyCode.Space)then a102+=Vector3.new(0,1,0)end if c:IsKeyDown(Enum.KeyCode.LeftControl)then a102-=Vector3.new(0,1,0)end a93.Velocity=a102.Magnitude>0 and a102.Unit*60 or Vector3.zero a94.CFrame=a101.CFrame end)end
local a103={a104="",a105=false,a106=nil,a107=3,a108=.8,a109=0,a110=.05,_a111=0}
local function a112(a113)if not a113 or a113==""then return nil end a113=a113:lower()for _,a114 in ipairs(a:GetPlayers())do if a114~=g and a114.Name:lower():find(a113,1,true)then return a114 end end end
local function a115()local a116=a103.a106 if not a116 or not a116.Parent then return nil end local a117=a116.Character if not a117 then return nil end local a118=a117:FindFirstChild("HumanoidRootPart")local a119=a117:FindFirstChildOfClass("Humanoid")if not a118 or not a119 or a119.Health<=0 then return nil end return a118,a119 end
track(b.RenderStepped:Connect(function()if not a103.a105 then return end if not a103.a106 then a103.a106=a112(a103.a104)if not a103.a106 then return end end local a120=a115()if not a120 then a103.a106=a112(a103.a104)return end local a121=g.Character and g.Character:FindFirstChild("HumanoidRootPart")if not a121 then return end local a122=os.clock()if a122-a103._a111<a103.a110 then return end a103._a111=a122 local a123=a120.Position local a124=a120.CFrame.LookVector local a125=a120.CFrame.RightVector local a126=a123+a124*a103.a107+a125*a103.a108+Vector3.new(0,a103.a109,0)pcall(function()a121.CFrame=CFrame.new(a126,a123)a121.AssemblyLinearVelocity=Vector3.zero a121.AssemblyAngularVelocity=Vector3.zero end)end))
local a127=100
local function a128()if not a13.a14 then return end if not a12 then a12=a6()end if not a12 then return end a12.Stamina=a127 end
track(b.Stepped:Connect(function()pcall(a128)end))
track(b.Heartbeat:Connect(function()pcall(a128)end))
-- ===== MODERATORS =====
local MODLIST = {
    "Sosika_nyb", "civilian_fight", "CHYCHELO_LM", "oeface", "hhghknfth",
    "AsliBigsmokee", "asdasfdgsdfsef", "Nikita7077071", "Corne_17364",
    "meewwmoorr", "Artemon13372", "hydroponed",
}
local MODSET = {}
for _, mn in ipairs(MODLIST) do MODSET[string.lower(mn)] = true end
local function modPlayer(plr)
    return plr ~= nil and MODSET[string.lower(plr.Name)] == true
end

-- ===== ESP TAGS =====
local a129 = {}

local function a130(plr)
    if plr == g then return false end
    if not a13.a17 then return false end
    if modPlayer(plr) then return true end
    local team = a74(plr)
    if a73 then return true end
    if team == nil or a70[team] == nil then return false end
    return a70[team] == true
end

local ESPC = {
    safe = Color3.fromRGB(176, 230, 245),
    hurt = Color3.fromRGB(238, 112, 132),
    mod = Color3.fromRGB(202, 146, 255),
}
local function espColor(plr)
    if modPlayer(plr) then return ESPC.mod end
    return a79(plr) and ESPC.hurt or a77(a74(plr))
end
local PERF = { on = false, espStep = 1 / 30 }

local function a133(plr)
    local e = a129[plr]
    if not e then return end
    if e.conn then e.conn:Disconnect() end
    if e.highlight then e.highlight:Destroy() end
    if e.billboard then e.billboard:Destroy() end
    a129[plr] = nil
end

local function a136(plr)
    a133(plr)
    if plr == g then return end
    local char = plr.Character
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local col = espColor(plr)
    local hl = Instance.new("Highlight")
    hl.FillColor = col
    hl.FillTransparency = 0.92
    hl.OutlineColor = col
    hl.OutlineTransparency = 0.25
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char
    track_fx(hl)
    local bb = Instance.new("BillboardGui")
    bb.Name = "QuoinTag"
    bb.Size = UDim2.fromOffset(210, 44)
    bb.StudsOffset = Vector3.new(0, 2.6, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 400
    bb.LightInfluence = 0
    bb.Parent = head
    track_fx(bb)
    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(1, 0, 0, 20)
    tag.BackgroundTransparency = 1
    tag.RichText = true
    tag.Font = Enum.Font.Gotham
    tag.TextSize = 14
    tag.TextColor3 = col
    tag.TextStrokeColor3 = Color3.new(0, 0, 0)
    tag.TextStrokeTransparency = 0.4
    tag.Parent = bb
    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(0, 116, 0, 3)
    hpBg.Position = UDim2.new(0.5, -58, 0, 23)
    hpBg.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = bb
    Instance.new("UICorner", hpBg).CornerRadius = UDim.new(1, 0)
    local hp = Instance.new("Frame")
    hp.Size = UDim2.fromScale(1, 1)
    hp.BackgroundColor3 = col
    hp.BorderSizePixel = 0
    hp.Parent = hpBg
    Instance.new("UICorner", hp).CornerRadius = UDim.new(1, 0)
    a129[plr] = { highlight = hl, billboard = bb, tag = tag, hp = hp, hpBg = hpBg }
    a129[plr].conn = track(plr.CharacterAdded:Connect(function()
        task.wait(0.35)
        if a129[plr] and a130(plr) then a136(plr) end
    end))
end

local function a149(plr)
    local e = a129[plr]
    if not e then return end
    if not a130(plr) then
        e.highlight.Enabled = false
        e.billboard.Enabled = false
        return
    end
    local char = plr.Character
    local head = char and char:FindFirstChild("Head")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not head or not hum then a133(plr) return end
    local col = espColor(plr)
    e.highlight.Enabled = true
    e.highlight.FillColor = col
    e.highlight.OutlineColor = col
    e.billboard.Enabled = a13.a18 or a13.a19 or modPlayer(plr)
    e.tag.Visible = a13.a19 or modPlayer(plr)
    e.tag.TextColor3 = col
    local lp = g.Character and g.Character:FindFirstChild("HumanoidRootPart")
    local rp = char:FindFirstChild("HumanoidRootPart")
    local m = (lp and rp) and math.floor((rp.Position - lp.Position).Magnitude + 0.5) or nil
    local isMod = modPlayer(plr)
    local shownName = isMod and ('<b><i>[МОД] ' .. plr.Name .. '</i></b>') or plr.Name
    e.tag.Font = isMod and Enum.Font.GothamBold or Enum.Font.Gotham
    e.tag.TextSize = isMod and 15 or 14
    e.tag.Text = shownName .. (m and ('  <font color="#8a8e96" size="12">' .. m .. 'm</font>') or "")
    local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    e.hpBg.Visible = a13.a18
    e.hp.Size = UDim2.new(ratio, 0, 1, 0)
    e.hp.BackgroundColor3 = ratio > 0.55 and ESPC.safe or (ratio > 0.25 and Color3.fromRGB(226, 190, 110) or ESPC.hurt)
end

task.spawn(function()
    while task.wait(PERF.on and 0.5 or 0.25) do
        if a13.a17 then
            for _, plr in ipairs(a:GetPlayers()) do
                if plr ~= g then
                    if a129[plr] then a149(plr) elseif a130(plr) then a136(plr) end
                end
            end
        else
            for _, e in pairs(a129) do
                if e.highlight then e.highlight.Enabled = false end
                if e.billboard then e.billboard.Enabled = false end
            end
        end
    end
end)

track(a.PlayerRemoving:Connect(a133))

-- ===== ESP BOXES =====
local a160 = {}

local function a161(plr)
    local e = a160[plr]
    if not e then return end
    if e.conn then e.conn:Disconnect() end
    for _, d in ipairs(e.parts) do pcall(function() d:Remove() end) end
    a160[plr] = nil
end

local function a164(plr)
    a161(plr)
    if plr == g then return end
    local parts = {}
    for i = 1, 8 do
        local l = track_draw(Drawing.new("Line"))
        l.Thickness = 1.5
        l.Transparency = 0.15
        l.Color = Color3.fromRGB(230, 232, 238)
        l.Visible = false
        parts[i] = l
    end
    local tag = track_draw(Drawing.new("Text"))
    tag.Visible = false
    tag.Center = true
    tag.Outline = true
    tag.OutlineColor = Color3.new(0, 0, 0)
    tag.Size = 16
    tag.Font = 2
    tag.Color = Color3.fromRGB(232, 234, 238)
    local hpBg = track_draw(Drawing.new("Line"))
    hpBg.Thickness = 3
    hpBg.Transparency = 0.5
    hpBg.Color = Color3.fromRGB(15, 15, 18)
    hpBg.Visible = false
    local hp = track_draw(Drawing.new("Line"))
    hp.Thickness = 3
    hp.Transparency = 0.1
    hp.Color = ESPC.safe
    hp.Visible = false
    parts[#parts + 1] = tag
    parts[#parts + 1] = hpBg
    parts[#parts + 1] = hp
    a160[plr] = { parts = parts, tag = tag, hpBg = hpBg, hp = hp }

    local drawn = false
    local function hide()
        if not drawn then return end
        drawn = false
        for i = 1, 8 do parts[i].Visible = false end
        tag.Visible = false
        hpBg.Visible = false
        hp.Visible = false
    end

    local boxAcc = 0
    a160[plr].conn = track(b.RenderStepped:Connect(function(dt)
        if not a13.a17 or not a13.a20 then hide() return end
        boxAcc = boxAcc + dt
        if boxAcc < PERF.espStep then return end
        boxAcc = 0
        if not a130(plr) then hide() return end
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then hide() return end
        local cam = workspace.CurrentCamera
        if not cam then hide() return end
        local tp = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
        local bt = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
        if tp.Z <= 0 or bt.Z <= 0 then hide() return end
        local h = math.max(math.abs(bt.Y - tp.Y), 1)
        local w = math.max(h * 0.62, 1)
        local x = tp.X - w / 2
        local y = math.min(tp.Y, bt.Y)
        local col = espColor(plr)
        local t = math.clamp(h * 0.16, 5, 12)
        local function put(i, x1, y1, x2, y2)
            local l = parts[i]
            l.From = Vector2.new(x1, y1)
            l.To = Vector2.new(x2, y2)
            l.Color = col
            l.Visible = true
        end
        put(1, x, y, x + t, y)
        put(2, x, y, x, y + t)
        put(3, x + w - t, y, x + w, y)
        put(4, x + w, y, x + w, y + t)
        put(5, x, y + h, x + t, y + h)
        put(6, x, y + h - t, x, y + h)
        put(7, x + w - t, y + h, x + w, y + h)
        put(8, x + w, y + h - t, x + w, y + h)
        hpBg.Visible = a13.a18
        hp.Visible = a13.a18
        if a13.a18 then
            local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            hpBg.From = Vector2.new(x, y + h + 3)
            hpBg.To = Vector2.new(x + w, y + h + 3)
            hp.From = Vector2.new(x, y + h + 3)
            hp.To = Vector2.new(x + w * r, y + h + 3)
            hp.Color = r > 0.55 and ESPC.safe or (r > 0.25 and Color3.fromRGB(226, 190, 110) or ESPC.hurt)
        end
        local isMod = modPlayer(plr)
        -- Drawing.Text не умеет bold/italic: модератора подписывает RichText-билборд.
        tag.Visible = a13.a19 and not isMod
        if tag.Visible then
            local lp = g.Character and g.Character:FindFirstChild("HumanoidRootPart")
            local m = lp and math.floor((hrp.Position - lp.Position).Magnitude + 0.5) or nil
            tag.Text = plr.Name .. (m and ("  " .. m .. "m") or "")
            tag.Color = col
            tag.Size = math.clamp(math.floor(h * 0.28), 13, 19)
            tag.Position = Vector2.new(x + w / 2, y - tag.Size - 3)
        end
        drawn = true
    end))
end

for _, plr in ipairs(a:GetPlayers()) do
    if plr ~= g then a164(plr) end
end
track(a.PlayerAdded:Connect(a164))
track(a.PlayerRemoving:Connect(a161))
local function a180(a181)return a13.a21 and a62[a181.Name]==true end
local function a182(a183)if a183==g then return false end local a184=a183.Character if not a184 then return false end local a185=a184:FindFirstChildOfClass("Humanoid")if not a185 or a185.Health<=0 then return false end if g.Team and a183.Team and g.Team==a183.Team then return false end if a79(a183)then return false end return true end
local function a186(a187)if a22.a29=="Head"then return a187:FindFirstChild("Head")end if a22.a29=="UpperTorso"then return a187:FindFirstChild("UpperTorso")or a187:FindFirstChild("Torso")end return a187:FindFirstChild("HumanoidRootPart")or a187:FindFirstChild("UpperTorso")or a187:FindFirstChild("Torso")end
local a188=RaycastParams.new()a188.FilterType=Enum.RaycastFilterType.Exclude a188.IgnoreWater=true
local function a189(a190)if not a22.a33 then return true end local a191=workspace.CurrentCamera if not a191 then return false end local a192={g.Character,a191}if a190.Parent then for _,a193 in ipairs(a190.Parent:GetDescendants())do if a193~=a190 and a193:IsA("BasePart")then table.insert(a192,a193)end end end a188.FilterDescendantsInstances=a192 local a194=workspace:Raycast(a191.CFrame.Position,a190.Position-a191.CFrame.Position,a188)if not a194 then return true end return a194.Instance and a194.Instance:IsDescendantOf(a190.Parent)end
local function a195(a196,a197)local a198=a196.Position if a22.a32 and a196.AssemblyLinearVelocity then local a199=(a198-a197).Magnitude/math.max(a22.a30,1)a198=a198+a196.AssemblyLinearVelocity*a199 end if a22.a31~=0 then a198=a198+Vector3.new(0,a22.a31,0)end return a198 end
local a200=nil
local function a201()a200=nil end
local function a202()if not a200 then return nil end if not a22.a35 or not a182(a200)then a201()return nil end local a203=a200.Character local a204=a203 and a186(a203)if not a204 then a201()return nil end local a205=workspace.CurrentCamera if not a205 then a201()return nil end if(a204.Position-a205.CFrame.Position).Magnitude>a22.a36 then a201()return nil end return a204 end
local function a206()local a207=workspace.CurrentCamera if not a207 then return nil end local a208=a207.CFrame.Position local a209=Vector2.new(a207.ViewportSize.X/2,a207.ViewportSize.Y/2)local a210,a211,a212=nil,nil,math.huge for _,a213 in ipairs(a:GetPlayers())do if a182(a213)and not a180(a213)then local a214=a186(a213.Character)if a214 and a189(a214)then local a215=a195(a214,a208)local a216=(a215-a208).Magnitude if a216<=a22.a26 then local a217,a218=a207:WorldToViewportPoint(a215)if a218 and a217.Z>0 then local a219=(Vector2.new(a217.X,a217.Y)-a209).Magnitude if a219<=a22.a25 then local a220=a22.a34=="Nearest"and a216 or a219 if a220<a212 then a210,a211,a212=a213,a214,a220 end end end end end end end return a210,a211 end
local function a221(a222,a223,a224)local a225=a222.CFrame local a226=(a223-a225.Position).Unit local a227=math.clamp(a225.LookVector:Dot(a226),-1,1)local a228=math.acos(a227)if a228<=.0001 then return a225 end local a229=math.rad(a22.a24)*a224 if a228<=a229 then return CFrame.lookAt(a225.Position,a225.Position+a226)end local a230=a229/a228 return CFrame.lookAt(a225.Position,a225.Position+a225.LookVector:Lerp(a226,a230).Unit)end
track(b.RenderStepped:Connect(function(a231)if not a22.a23 or not a67 then return end local a232=workspace.CurrentCamera if not a232 then return end local a233=a202()if not a233 then local a234,a235=a206()if a22.a35 and a234 then a200=a234 end a233=a235 end if not a233 then return end a232.CFrame=a221(a232,a195(a233,a232.CFrame.Position),a231)end))
track(c.InputBegan:Connect(function(a236,a237)if a237 or c:GetFocusedTextBox()then return end if a236.KeyCode==a22.a27 then a67=true end end))
track(c.InputEnded:Connect(function(a238)if a238.KeyCode==a22.a27 then a67=false a201()end end))
local a239=track_draw(Drawing.new("Circle"))a239.Thickness=1.5 a239.Transparency=.45 a239.Color=Color3.fromRGB(150,190,255)a239.Filled=false a239.NumSides=64 a239.Visible=false
track(b.RenderStepped:Connect(function()if not a22.a37 then a239.Visible=false return end local a240=workspace.CurrentCamera if not a240 then a239.Visible=false return end a239.Visible=true a239.Position=Vector2.new(a240.ViewportSize.X/2,a240.ViewportSize.Y/2)a239.Radius=a22.a25 end))
local a241={"fire","reload","onFx","init","setAim","getAmmo"}
local function a242()
    local ok,all=pcall(getgc,true)
    if not ok or type(all)~="table" then return {} end
    local found={}
    for _,tbl in pairs(all) do
        if type(tbl)=="table" then
            local hit=true
            for _,key in ipairs(a241) do
                if type(rawget(tbl,key))~="function" then hit=false break end
            end
            if hit then found[#found+1]=tbl end
        end
    end
    return found
end
local a248=a242()
local a249=RaycastParams.new()a249.FilterType=Enum.RaycastFilterType.Exclude a249.IgnoreWater=true a249.RespectCanCollide=true
local function a250(a251)
    if not a38.a42 then return true end
    local a252=workspace.CurrentCamera
    if not a252 then return false end
    local targetChar=a251.Parent
    if not targetChar then return false end
    local origin=a252.CFrame.Position
    local me=g.Character
    local myHead=me and me:FindFirstChild("Head")
    if myHead then origin=myHead.Position end
    local a253={a252}
    for _,plr in ipairs(a:GetPlayers()) do
        local char=plr.Character
        if char and char~=targetChar then table.insert(a253,char) end
    end
    a249.FilterDescendantsInstances=a253
    local a255=workspace:Raycast(origin,a251.Position-origin,a249)
    if not a255 or not a255.Instance then return true end
    if a255.Instance:IsDescendantOf(targetChar) then return true end
    local node=a255.Instance
    while node and node~=workspace do
        if node:FindFirstChildOfClass("Humanoid") then return true end
        node=node.Parent
    end
    return false
end
local function a256(a257)return a257.Position+Vector3.new(0,a38.a45-a38.a44,0)end
local function a298()local a299=0 local a300Ok,a301V=pcall(function()return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()end)if a300Ok and type(a301V)=="number" and a301V>0 then a299=a301V end if a299<=0 then local a302Ok,a303V=pcall(function()return g:GetNetworkPing()end)if a302Ok and type(a303V)=="number" and a303V>0 then a299=a303V*1000 end end if a38.a50 and a38.a50>0 then a299=a38.a50 end return math.clamp(a299,0,500)/1000 end
local function a302(travel)
    local ping = 0
    pcall(function() ping = a298() end)
    return math.clamp(ping * 0.5 + (travel or 0) + 0.01, 0, 0.6)
end
local function a305(head)
    local point = a256(head) + Vector3.new(0, a22.a31 or 0, 0)
    if not a38.a49 then return point end
    local char = head.Parent
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local vel = (root and root.AssemblyLinearVelocity) or head.AssemblyLinearVelocity
    if not vel or vel.Magnitude < 0.5 then return point end
    local lead = vel * a302(0)
    if lead.Magnitude > 0.6 then lead = lead.Unit * 0.6 end
    return point + lead
end
local function a258(a259)if a259==g then return false end if a65 and a63[a259.Name]then return false end if a79(a259)then return false end if not a38.a46 then return true end if g.Team and a259.Team and g.Team==a259.Team then return false end return true end
local function a260()local a261=workspace.CurrentCamera if not a261 then return nil end local a262=a261.CFrame.Position local a263=Vector2.new(a261.ViewportSize.X/2,a261.ViewportSize.Y/2)local a264,a265=nil,math.huge for _,a266 in ipairs(a:GetPlayers())do if a258(a266)then local a267=a266.Character local a268=a267 and a267:FindFirstChild("Head")if a268 then local a269=a267:FindFirstChildOfClass("Humanoid")if a269 and a269.Health>0 and a250(a268)then local a270=a256(a268)local a271=(a270-a262).Magnitude if a271<=a38.a40 then local a272,a273=a261:WorldToViewportPoint(a270)if a273 and a272.Z>0 then local a274=(Vector2.new(a272.X,a272.Y)-a263).Magnitude if a274<=a38.a41 and a274<a265 then a264,a265=a268,a274 end end end end end end end return a264 end
local aimLock, aimLockAt = nil, 0

local function aimTarget()
    local now = os.clock()
    if aimLock then
        local char = aimLock.Parent
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if char and hum and hum.Health > 0 and cam
            and now - aimLockAt < 0.2
            and (a256(aimLock) - cam.CFrame.Position).Magnitude <= a38.a40
            and a250(aimLock) then
            return aimLock
        end
    end
    aimLock = a260()
    aimLockAt = now
    return aimLock
end

-- ===== SHOTFX: трассеры и звуки попаданий =====
local SHOTFX = {
    tracers = true, hits = true,
    color = "красный",
    width = 0.14,
    linger = 0.9,
    hitSound = "7171761940",
    hitVolume = 60,
    active = {}, hitAt = 0,
    gate = 0, muted = setmetatable({}, { __mode = "k" }),
    ammoDrop = setmetatable({}, { __mode = "k" }),
    muteHit = true,
    speeds = { pistol = 420, shotgun = 480, rifle = 780 },
}
do
    local folder = Instance.new("Folder")
    folder.Name = "QuoinShotFX"
    folder.Parent = workspace
    track_fx(folder)
    SHOTFX.folder = folder
    SHOTFX.palette = {
        ["красный"] = Color3.fromRGB(255, 74, 58),
        ["оранжевый"] = Color3.fromRGB(255, 146, 52),
        ["жёлтый"] = Color3.fromRGB(255, 214, 92),
        ["зелёный"] = Color3.fromRGB(124, 255, 148),
        ["голубой"] = Color3.fromRGB(120, 222, 255),
        ["фиолетовый"] = Color3.fromRGB(196, 146, 255),
        ["белый"] = Color3.fromRGB(255, 250, 242),
    }

    local function makeBeam(parent, a0, a1, color, transparency, texture)
        local beam = Instance.new("Beam")
        beam.Attachment0 = a0
        beam.Attachment1 = a1
        beam.FaceCamera = true
        beam.LightInfluence = 0
        beam.LightEmission = 1
        beam.Segments = 1
        beam.Width0 = 0
        beam.Width1 = 0
        if texture then
            beam.Texture = texture
            beam.TextureMode = Enum.TextureMode.Wrap
            beam.TextureLength = 6
            beam.TextureSpeed = 3
        end
        beam.Color = ColorSequence.new(color)
        beam.Transparency = NumberSequence.new(transparency)
        beam.Parent = parent
        return beam
    end

    local function makeTracer()
        local part = Instance.new("Part")
        part.Name = "Tracer"
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Transparency = 1
        part.Size = Vector3.new(0.06, 0.06, 0.06)
        part.Parent = folder
        local a0 = Instance.new("Attachment")
        a0.Name = "Head"
        a0.Parent = part
        local a1 = Instance.new("Attachment")
        a1.Name = "Tail"
        a1.Parent = part
        local core = makeBeam(part, a0, a1, Color3.fromRGB(255, 74, 58), 0.02, nil)
        local glow = makeBeam(part, a0, a1, Color3.fromRGB(255, 150, 150), 0.62, "rbxassetid://446111271")
        glow.TextureSpeed = 2
        return {
            part = part, a0 = a0, a1 = a1, core = core, glow = glow,
            dist = 0, head = 0, phase = 1, hold = 0, fade = 0,
            speed = 420, width = 0.14, glowW = 0.56,
        }
    end

    local flash = Instance.new("Part")
    flash.Name = "MuzzleFlash"
    flash.Shape = Enum.PartType.Ball
    flash.Material = Enum.Material.Neon
    flash.Color = Color3.fromRGB(255, 233, 178)
    flash.Anchored = true
    flash.CanCollide = false
    flash.CanQuery = false
    flash.CanTouch = false
    flash.CastShadow = false
    flash.Transparency = 1
    flash.Size = Vector3.new(0.1, 0.1, 0.1)
    flash.CFrame = CFrame.new(0, -600, 0)
    flash.Parent = folder
    local flashLight = Instance.new("PointLight")
    flashLight.Color = Color3.fromRGB(255, 205, 138)
    flashLight.Range = 11
    flashLight.Brightness = 0
    flashLight.Shadows = false
    flashLight.Parent = flash

    local hitSounds = {}
    local hitSet = {}
    SHOTFX.hitSet = hitSet
    local soundService = game:GetService("SoundService")
    for i = 1, 8 do
        local s = Instance.new("Sound")
        s.Name = "QuoinHit" .. i
        s.Volume = 0.6
        s.Parent = soundService
        track_fx(s)
        hitSounds[i] = s
        hitSet[s] = true
    end

    local function playHit()
        if not SHOTFX.hits then return end
        local volume = math.clamp((SHOTFX.hitVolume or 60) / 100, 0, 1)
        if volume <= 0 then return end
        local s = hitSounds[(SHOTFX.hitAt % #hitSounds) + 1]
        SHOTFX.hitAt = SHOTFX.hitAt + 1
        s.SoundId = "rbxassetid://" .. tostring(SHOTFX.hitSound)
        s.Volume = volume
        s.PlaybackSpeed = 0.98 + math.random() * 0.04
        s.TimePosition = 0
        s:Play()
    end

    function SHOTFX.hush(snd, dur)
        if not snd or hitSet[snd] then return end
        local ok, cls = pcall(function() return snd.ClassName end)
        if not ok or cls ~= "Sound" then return end
        local rec = SHOTFX.muted[snd]
        if not rec then
            rec = { vol = 0.6, untilAt = 0 }
            SHOTFX.muted[snd] = rec
        end
        pcall(function()
            if snd.Volume > 0.001 then rec.vol = snd.Volume end
            snd.Volume = 0
        end)
        rec.untilAt = os.clock() + (dur or 0.8)
    end

    function SHOTFX.sweepMute()
        local now = os.clock()
        for s, rec in pairs(SHOTFX.muted) do
            if now >= rec.untilAt then
                pcall(function()
                    if s.Parent and s.Volume <= 0.001 then s.Volume = rec.vol end
                end)
                SHOTFX.muted[s] = nil
            else
                pcall(function()
                    if s.Volume > 0.001 then rec.vol = s.Volume end
                    s.Volume = 0
                end)
            end
        end
    end

    function SHOTFX.flushMute()
        SHOTFX.gate = 0
        SHOTFX.hushUntil = 0
        for s, rec in pairs(SHOTFX.muted) do
            pcall(function()
                if s.Parent and s.Volume <= 0.001 then s.Volume = rec.vol end
            end)
            SHOTFX.muted[s] = nil
        end
    end

    function SHOTFX.scanShot()
        local function quiet(d)
            local ok, playing = pcall(function() return d.IsPlaying end)
            if not ok or not playing then return end
            local ok2, pos = pcall(function() return d.TimePosition end)
            if ok2 and pos < 0.5 then SHOTFX.hush(d) end
        end
        local char = g.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            for _, d in ipairs(tool:GetDescendants()) do
                if d.ClassName == "Sound" then quiet(d) end
            end
        end
        for _, d in ipairs(soundService:GetChildren()) do
            if d.ClassName == "Sound" then quiet(d) end
        end
        local cam = workspace.CurrentCamera
        if cam then
            for _, d in ipairs(cam:GetChildren()) do
                if d.ClassName == "Sound" then quiet(d) end
            end
        end
        for _, d in ipairs(workspace:GetChildren()) do
            if d.ClassName == "Sound" then quiet(d) end
        end
    end

    do
        function SHOTFX.diagAdd(line)
            local d = SHOTFX.diag
            if not d then d = {} SHOTFX.diag = d end
            d[#d + 1] = tostring(line)
            if #d > 40 then table.remove(d, 1) end
        end
        local camState = { before = nil, cam = nil }
        local function restoreCamNow()
            if not camState.before then return end
            local before, cam = camState.before, camState.cam
            camState.before, camState.cam = nil, nil
            if cam and cam.Parent and cam == workspace.CurrentCamera then
                pcall(function() cam.CFrame = before end)
            end
        end
        local function autoCam(self, call, ...)
            if not (a38.a43 or a38.a39) then return nil end
            local okName, nm = pcall(function() return self.Name end)
            if not okName or not nm then return nil end
            if nm ~= "KazanSPHControl" and not string.find(string.lower(nm), "sph", 1, true) then return nil end
            local targs = table.pack(...)
            if not SHOTFX.camSeen then
                SHOTFX.camSeen = true
                SHOTFX.diagAdd("cam " .. tostring(nm) .. " " .. tostring(targs[1]))
            end
            local a1 = targs[1]
            local trig = a1 == "trigger" or a1 == "shoot" or a1 == "fire" or a1 == "attack"
            if not trig and typeof(a1) == "Instance" then
                local okTool, isTool = pcall(function() return a1:IsA("Tool") end)
                trig = okTool and isTool
            end
            if not trig then return nil end
            local target = a260()
            local cam = workspace.CurrentCamera
            if not target or not cam then return nil end
            local before = cam.CFrame
            local point = a305(target)
            if (point - before.Position).Magnitude <= 0.05 then return nil end
            if not SHOTFX.triggerOnce then
                SHOTFX.triggerOnce = true
                pcall(function() print("[quoin] trigger cam:", target:GetFullName()) end)
                SHOTFX.diagAdd("trigger " .. target:GetFullName())
            end
            if not camState.before then
                camState.before = before
                camState.cam = cam
            end
            pcall(function() cam.CFrame = CFrame.lookAt(before.Position, point) end)
            local shotsBefore = SHOTFX.remoteShots or 0
            local res = table.pack(pcall(call, self, ...))
            if (SHOTFX.remoteShots or 0) > shotsBefore then
                restoreCamNow()
            else
                task.delay(0.03, restoreCamNow)
            end
            if not res[1] then error(res[2], 0) end
            return table.pack(table.unpack(res, 2, res.n))
        end
        local slot = { fn = nil, wrapper = false }
        local function callOld(self, ...)
            local fn = slot.fn
            if type(fn) ~= "function" or fn == slot.wrapper then
                error("namecall recursion blocked", 0)
            end
            return fn(self, ...)
        end
        local ok, mode = pcall(function()
            local gm = getrawmetatable
            local nc = newcclosure
            local hm = hookmetamethod
            local sr = setreadonly
            if type(nc) ~= "function" or type(gm) ~= "function" or type(hm) ~= "function" then
                local eok, env = pcall(function() return getgenv and getgenv() end)
                if eok and type(env) == "table" then
                    if type(nc) ~= "function" then nc = env.newcclosure end
                    if type(gm) ~= "function" then gm = env.getrawmetatable end
                    if type(hm) ~= "function" then hm = env.hookmetamethod end
                    if type(sr) ~= "function" then sr = env.setreadonly end
                end
            end
            if type(nc) ~= "function" then nc = function(f) return f end end
            local function shotRemote(obj)
                local okc, cls = pcall(function() return obj.ClassName end)
                if not okc or (cls ~= "RemoteEvent" and cls ~= "UnreliableRemoteEvent" and cls ~= "RemoteFunction") then
                    return false
                end
                if obj.Name == "Combat" then return true end
                local low = string.lower(obj.Name)
                if low:find("combat", 1, true) or low:find("fire", 1, true)
                    or low:find("shoot", 1, true) or low:find("shot", 1, true)
                    or low:find("weapon", 1, true)
                    or low:find("sph", 1, true) or low:find("gun", 1, true) then
                    return true
                end
                local node = obj.Parent
                for _ = 1, 4 do
                    if not node then break end
                    if node.Name == "Remotes" or node.Name == "Kazan" or node.Name == "SPH" then return true end
                    node = node.Parent
                end
                return false
            end
            local function isGunTool(tool)
                if not tool then return false end
                local n = string.lower(tool.Name)
                if n:find("gun", 1, true) or n:find("sph", 1, true) or n:find("weapon", 1, true)
                    or n:find("pistol", 1, true) or n:find("rifle", 1, true)
                    or n:find("макар", 1, true) or n:find("обрез", 1, true)
                    or n:find("акс", 1, true) or n:find("ak", 1, true) then
                    return true
                end
                local ok1, v1 = pcall(function() return tool:GetAttribute("SPH_Weapon") end)
                if ok1 and v1 ~= nil and v1 ~= false then return true end
                local ok2, v2 = pcall(function() return tool:GetAttribute("WeaponType") end)
                return ok2 and v2 ~= nil and v2 ~= false
            end
            local function strongShot(obj)
                local n = string.lower(obj.Name)
                if n:find("combat", 1, true) or n:find("sph", 1, true)
                    or n:find("gun", 1, true) or n:find("weapon", 1, true)
                    or n:find("shoot", 1, true) or n:find("shot", 1, true) then
                    return true
                end
                local node = obj.Parent
                for _ = 1, 4 do
                    if not node then break end
                    local pn = string.lower(node.Name)
                    if pn == "remotes" or pn == "kazan" or pn == "sph" then return true end
                    node = node.Parent
                end
                return false
            end
            local function shotInfo(obj, args)
                local toolIdx
                for i = 1, math.min(args.n, 5) do
                    local v = args[i]
                    if typeof(v) == "Instance" and v:IsA("Tool") then toolIdx = i break end
                end
                local hasVec, hasPart = false, false
                for i = 1, args.n do
                    if i ~= toolIdx then
                        local t = typeof(args[i])
                        if t == "Vector3" or t == "CFrame" then hasVec = true end
                        if t == "Instance" and args[i]:IsA("BasePart") then hasPart = true end
                    end
                end
                local action = args[1]
                local low = type(action) == "string" and string.lower(action) or nil
                if low then
                    if low:find("reload", 1, true) or low:find("equip", 1, true)
                        or low:find("aim", 1, true) or low:find("inspect", 1, true) then
                        return nil
                    end
                    if low:find("fire", 1, true) or low:find("shoot", 1, true)
                        or low:find("attack", 1, true) or low:find("shot", 1, true) then
                        if hasVec or hasPart then return toolIdx or 0 end
                        return nil
                    end
                    if toolIdx and hasPart and (low == "hit" or low == "damage" or low:find("damage", 1, true)) then
                        return toolIdx
                    end
                end
                if toolIdx and hasVec and not low then
                    local n = string.lower(obj.Name)
                    if obj.Name == "Combat" or n:find("combat", 1, true)
                        or n:find("sph", 1, true) or n:find("gun", 1, true)
                        or n:find("fire", 1, true) or n:find("shoot", 1, true)
                        or n:find("weapon", 1, true) then
                        return toolIdx
                    end
                end
                return nil
            end
            local function shortVal(v)
                local t = typeof(v)
                if t == "Vector3" then
                    return string.format("V%.1f/%.1f/%.1f|m%.1f", v.X, v.Y, v.Z, v.Magnitude)
                elseif t == "CFrame" then
                    local p, l = v.Position, v.LookVector
                    return string.format("CF%.1f/%.1f/%.1f>%.2f/%.2f/%.2f", p.X, p.Y, p.Z, l.X, l.Y, l.Z)
                elseif t == "Instance" then
                    local ok, cls = pcall(function() return v.ClassName end)
                    return (ok and cls or "Inst") .. ":" .. tostring(v.Name)
                elseif t == "string" then
                    return string.sub(v, 1, 20)
                end
                return tostring(v)
            end
            local function rewriteShot(args, toolIdx, tool)
                local target = a260()
                if not target then return nil, nil, false end
                local cam = workspace.CurrentCamera
                if not cam then return nil, nil, false end
                local camPos = cam.CFrame.Position
                local vecs, insts, cfs = {}, {}, {}
                for i = toolIdx + 1, args.n do
                    local v = args[i]
                    local t = typeof(v)
                    if t == "Vector3" then
                        vecs[#vecs + 1] = i
                    elseif t == "Instance" and i ~= toolIdx then
                        insts[#insts + 1] = i
                    elseif t == "CFrame" then
                        cfs[#cfs + 1] = i
                    end
                end
                local cframeIdx = cfs[1]
                local oi
                if not cframeIdx then
                    for _, i in ipairs(vecs) do
                        local v = args[i]
                        if (v - camPos).Magnitude < 8 then oi = i break end
                    end
                    if not oi and #vecs > 0 then oi = vecs[1] end
                end
                local origin = (cframeIdx and args[cframeIdx].Position)
                    or (oi and args[oi]) or camPos
                local dirs, hi, normals = {}, nil, {}
                for k = 1, #vecs do
                    local i = vecs[k]
                    if i ~= oi then
                        local v = args[i]
                        if hi then
                            if v.Magnitude <= 2 then normals[#normals + 1] = i end
                        elseif v.Magnitude > 2 then
                            hi = i
                        else
                            dirs[#dirs + 1] = i
                        end
                    end
                end
                local point = a305(target)
                local delta = point - origin
                if delta.Magnitude < 0.05 then return nil, nil, false end
                local dir = delta.Unit
                local changed = false
                for _, i in ipairs(dirs) do args[i] = dir changed = true end
                if hi then
                    args[hi] = point changed = true
                    for _, i in ipairs(normals) do args[i] = -dir end
                end
                if #cfs > 0 then
                    args[cfs[1]] = CFrame.lookAt(origin, point)
                    changed = true
                end
                local changedHit = false
                for _, i in ipairs(insts) do
                    local v = args[i]
                    if v ~= tool and not v:IsDescendantOf(tool) and v:IsA("BasePart") then
                        args[i] = target
                        changed = true
                        changedHit = true
                        if i + 1 <= args.n then
                            local nv = args[i + 1]
                            if nv == nil or nv == false or typeof(nv) == "Vector3" then
                                args[i + 1] = point
                            end
                        end
                    end
                end
                if not changedHit and args.n >= toolIdx + 4 then
                    local hp = toolIdx + 3
                    local hv, hpv = args[hp], args[hp + 1]
                    if (hv == nil or hv == false) and (hpv == nil or hpv == false) then
                        args[hp] = target
                        args[hp + 1] = point
                        changed = true
                    end
                end
                local dirSet = {}
                for _, i in ipairs(dirs) do dirSet[i] = true end
                if #vecs >= 1 then
                    local last = vecs[#vecs]
                    local lv = args[last]
                    if last ~= oi and last ~= hi and not dirSet[last] and typeof(lv) == "Vector3"
                        and lv.Magnitude > 8 and (lv - origin).Magnitude > 5 then
                        args[last] = point
                        changed = true
                    end
                end
                return target, dir, changed
            end
            local function handleShot(self, call, ...)
                local args = table.pack(...)
                local toolIdx = shotInfo(self, args)
                if not toolIdx then
                    local eq = g.Character and g.Character:FindFirstChildOfClass("Tool")
                    if strongShot(self) and isGunTool(eq) then
                        for i = 1, args.n do
                            local t = typeof(args[i])
                            if t == "Vector3" or t == "CFrame"
                                or (t == "Instance" and args[i]:IsA("BasePart")) then
                                toolIdx = 0
                                break
                            end
                        end
                    end
                end
                pcall(function()
                    SHOTFX.seen = SHOTFX.seen or setmetatable({}, { __mode = "k" })
                    if not SHOTFX.seen[self] then
                        SHOTFX.seen[self] = true
                        local ts = {}
                        for i = 1, math.min(args.n, 8) do ts[i] = typeof(args[i]) end
                        print("[quoin] remote:", self:GetFullName(), table.concat(ts, ", "), "shot=" .. tostring(toolIdx))
                        SHOTFX.diagAdd("seen " .. self:GetFullName() .. " | " .. table.concat(ts, ",") .. " | shot=" .. tostring(toolIdx))
                    end
                end)
                if toolIdx ~= nil and (SHOTFX.payloadDiag or 0) < 4 then
                    SHOTFX.payloadDiag = (SHOTFX.payloadDiag or 0) + 1
                    local ps = {}
                    for i = 1, math.min(args.n, 9) do
                        ps[#ps + 1] = i .. "=" .. shortVal(args[i])
                    end
                    SHOTFX.diagAdd("payload " .. self:GetFullName() .. " {" .. table.concat(ps, " ") .. "}")
                end
                if toolIdx then
                    local tool = toolIdx > 0 and args[toolIdx] or (g.Character and g.Character:FindFirstChildOfClass("Tool"))
                    if tool and tool.Parent == g.Character then
                        local target, dir, changed
                        if a38.a43 or a38.a39 then
                            target, dir, changed = rewriteShot(args, toolIdx, tool)
                        end
                        local hitPart, hitPos
                        for i = (toolIdx > 0 and toolIdx or 0) + 1, args.n do
                            local v = args[i]
                            if typeof(v) == "Instance" and v ~= tool and not v:IsDescendantOf(tool) and v:IsA("BasePart") then
                                hitPart = v
                                if i + 1 <= args.n and typeof(args[i + 1]) == "Vector3" then
                                    hitPos = args[i + 1]
                                end
                                break
                            end
                        end
                        if changed and target then
                            SHOTFX.rewrites = (SHOTFX.rewrites or 0) + 1
                            if not SHOTFX.rewroteOnce then
                                SHOTFX.rewroteOnce = true
                                pcall(function() print("[quoin] silent rewrite:", target:GetFullName()) end)
                            end
                            local who = (target.Parent and target.Parent.Name) or target.Name
                            local hum = target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
                            if hum then
                                local hp0 = hum.Health
                                task.delay(0.8, function()
                                    local okH, alive = pcall(function() return hum.Parent ~= nil end)
                                    if not okH or not alive then
                                        SHOTFX.confirmed = (SHOTFX.confirmed or 0) + 1
                                        SHOTFX.diagAdd("confirm " .. tostring(who) .. " dead")
                                    else
                                        local hp = hum.Health
                                        if hp < hp0 - 0.01 then
                                            SHOTFX.confirmed = (SHOTFX.confirmed or 0) + 1
                                            SHOTFX.diagAdd(string.format("confirm %s -%.1f", tostring(who), hp0 - hp))
                                        else
                                            SHOTFX.missed = (SHOTFX.missed or 0) + 1
                                            SHOTFX.diagAdd("no-damage " .. tostring(who))
                                        end
                                    end
                                end)
                            end
                        end
                        local res
                        if changed then
                            res = table.pack(call(self, table.unpack(args, 1, args.n)))
                        else
                            res = table.pack(call(self, ...))
                        end
                        if (SHOTFX.retDiag or 0) < 4 then
                            SHOTFX.retDiag = (SHOTFX.retDiag or 0) + 1
                            local ps = {}
                            for i = 1, math.min(res.n, 5) do ps[#ps + 1] = shortVal(res[i]) end
                            SHOTFX.diagAdd("ret " .. self.Name .. " {" .. table.concat(ps, " ") .. "}")
                        end
                        SHOTFX.remoteShots = (SHOTFX.remoteShots or 0) + 1
                        local cam = workspace.CurrentCamera
                        local fxDir = dir or (cam and cam.CFrame.LookVector) or Vector3.new(0, 0, -1)
                        pcall(SHOTFX.fire, changed and target or nil, fxDir, hitPos, hitPart)
                        return true, res
                    end
                end
                return false
            end
            local wrappedHits = 0
            local wrapper = nc(function(self, ...)
                wrappedHits += 1
                local m = getnamecallmethod and getnamecallmethod() or ""
                if m == "Fire" or m == "Invoke" then
                    local fargs = table.pack(...)
                    pcall(function()
                        local a1 = fargs[1]
                        if type(a1) == "string" then
                            local low = string.lower(a1)
                            if low == "trigger" or low == "shoot" or low == "fire" or low == "attack" then
                                SHOTFX.fireNames = SHOTFX.fireNames or {}
                                local okn, nm = pcall(function() return self.Name end)
                                local key = (okn and tostring(nm) or "?") .. ":" .. low
                                if not SHOTFX.fireNames[key] then
                                    SHOTFX.fireNames[key] = true
                                    SHOTFX.diagAdd("fire " .. key)
                                end
                            end
                        end
                    end)
                    local out = autoCam(self, callOld, ...)
                    if out then return table.unpack(out, 1, out.n) end
                end
                if (m == "FireServer" or m == "InvokeServer") and shotRemote(self) then
                    local handled, res = handleShot(self, callOld, ...)
                    if handled then return table.unpack(res, 1, res.n) end
                end
                if (m == "FireServer" or m == "InvokeServer") and not shotRemote(self) then
                    local args = table.pack(...)
                    local look = false
                    for i = 1, math.min(args.n, 8) do
                        local t = typeof(args[i])
                        if t == "Vector3" or t == "CFrame" then look = true break end
                    end
                    if look then
                        pcall(function()
                            SHOTFX.skipSeen = SHOTFX.skipSeen or setmetatable({}, { __mode = "k" })
                            if not SHOTFX.skipSeen[self] then
                                SHOTFX.skipSeen[self] = true
                                local ts = {}
                                for i = 1, math.min(args.n, 8) do ts[i] = typeof(args[i]) end
                                print("[quoin] skip remote:", self:GetFullName(), table.concat(ts, ", "))
                                SHOTFX.diagAdd("skip " .. self:GetFullName() .. " | " .. table.concat(ts, ","))
                            end
                        end)
                    end
                end
                if os.clock() < (SHOTFX.gate or 0) then
                    if m == "Play" then
                        SHOTFX.hush(self)
                    elseif m == "PlayLocalSound" then
                        SHOTFX.hush((...))
                    end
                end
                return callOld(self, ...)
            end)
            slot.wrapper = wrapper
            local function installNamecall()
            local mt = type(gm) == "function" and gm(game) or nil
            if type(mt) ~= "table" then error("no game metatable") end
            local gv = nil
            if type(getgenv) == "function" then
                local gok, genv = pcall(getgenv)
                if gok and type(genv) == "table" then gv = genv end
            end
            local guard = nil
            if gv then
                guard = gv.__quoin_nc_guard
                if type(guard) ~= "table" then
                    guard = setmetatable({}, { __mode = "k" })
                    gv.__quoin_nc_guard = guard
                end
            end
            if type(sr) == "function" then pcall(sr, mt, false) end
            local cur = rawget(mt, "__namecall")
            local saved = guard and guard[game]
            if type(saved) == "function" and type(cur) == "function" and not rawequal(cur, saved) then
                pcall(function() mt.__namecall = saved end)
                cur = rawget(mt, "__namecall")
            end
            if type(cur) ~= "function" then
                if type(sr) == "function" then pcall(sr, mt, true) end
                error("no __namecall")
            end
            local sane = pcall(function() return workspace:GetChildren() end)
            if not sane then
                if type(sr) == "function" then pcall(sr, mt, true) end
                error("old hook is broken, rejoin")
            end
            slot.fn = cur
            if guard then guard[game] = cur end
            local function active()
                local before = wrappedHits
                pcall(function() return workspace:GetChildren() end)
                return wrappedHits > before
            end
            if pcall(function() mt.__namecall = wrapper end) then
                if type(sr) == "function" then pcall(sr, mt, true) end
                if active() then return "meta" end
                if type(sr) == "function" then pcall(sr, mt, false) end
            end
            pcall(function() mt.__namecall = cur end)
            if type(sr) == "function" then pcall(sr, mt, false) end
            if type(hm) == "function" then
                local prev = hm(game, "__namecall", wrapper)
                if type(sr) == "function" then pcall(sr, mt, true) end
                if type(prev) ~= "function" or rawequal(prev, wrapper) then
                    if type(sr) == "function" then pcall(sr, mt, false) end
                    pcall(function() mt.__namecall = cur end)
                    if type(sr) == "function" then pcall(sr, mt, true) end
                    slot.fn = cur
                    error("hookmetamethod returned no original")
                end
                slot.fn = prev
                if active() then return "hm" end
                if type(sr) == "function" then pcall(sr, mt, false) end
                pcall(function() mt.__namecall = cur end)
                if type(sr) == "function" then pcall(sr, mt, true) end
                slot.fn = cur
                error("hookmetamethod inactive")
            end
            if type(sr) == "function" then pcall(sr, mt, true) end
            error("no __namecall hook api")
            end
            local function tryMethodHook()
                local hf = hookfunction
                local cf = clonefunction
                if type(hf) ~= "function" or type(cf) ~= "function" then
                    local eok, env = pcall(function() return getgenv and getgenv() end)
                    if eok and type(env) == "table" then
                        if type(hf) ~= "function" then hf = env.hookfunction end
                        if type(cf) ~= "function" then cf = env.clonefunction end
                    end
                end
                local probe = Instance.new("RemoteEvent")
                local fireOrig, invokeOrig
                pcall(function()
                    fireOrig = probe.FireServer
                    invokeOrig = probe.InvokeServer
                end)
                pcall(function()
                    local gmt = type(gm) == "function" and gm(game) or nil
                    local rmt = type(gm) == "function" and gm(probe) or nil
                    SHOTFX.mtSame = rawequal(gmt, rmt)
                end)
                local function make(orig, label)
                    local cok, backup = pcall(cf, orig)
                    if not cok or type(backup) ~= "function" or rawequal(backup, orig) then
                        return nil, "clone " .. label
                    end
                    local original = backup
                    local function hooked(self, ...)
                        local margs = table.pack(...)
                        if (SHOTFX.methodLog or 0) < 24 then
                            local interesting = false
                            for i = 1, math.min(margs.n, 8) do
                                local t = typeof(margs[i])
                                if t == "Vector3" or t == "CFrame" then
                                    interesting = true
                                elseif t == "Instance" then
                                    local okA, isA = pcall(function()
                                        local v = margs[i]
                                        return v:IsA("Tool") or v:IsA("BasePart")
                                    end)
                                    if okA and isA then interesting = true end
                                end
                            end
                            if interesting then
                                SHOTFX.methodLog = (SHOTFX.methodLog or 0) + 1
                                pcall(function()
                                    local nm = self:GetFullName()
                                    local ts = {}
                                    for i = 1, math.min(margs.n, 8) do ts[i] = typeof(margs[i]) end
                                    print("[quoin] method:", nm, table.concat(ts, ", "))
                                    SHOTFX.diagAdd("method " .. nm .. " | " .. table.concat(ts, ","))
                                end)
                            end
                        end
                        if (a38.a43 or a38.a39) and shotRemote(self) then
                            local handled, res = handleShot(self, original, table.unpack(margs, 1, margs.n))
                            if handled then return table.unpack(res, 1, res.n) end
                        end
                        return original(self, ...)
                    end
                    local hok, ret = pcall(hf, orig, hooked)
                    if not hok then return nil, tostring(ret) end
                    pcall(function() print("[quoin] method hook:", label) end)
                    if type(ret) == "function" and not rawequal(ret, orig) and not rawequal(ret, hooked) then
                        original = ret
                    end
                    return hooked
                end
                local got = false
                local errs = {}
                if type(hf) ~= "function" or type(cf) ~= "function" then
                    errs[#errs + 1] = "no hookfunction/clonefunction"
                else
                    if type(fireOrig) == "function" then
                        local h, e = make(fireOrig, "FireServer")
                        if h then
                            got = true
                            SHOTFX.methodMode = "FireServer"
                        else
                            errs[#errs + 1] = tostring(e)
                        end
                    end
                    if type(invokeOrig) == "function" and not rawequal(invokeOrig, fireOrig) then
                        local h, e = make(invokeOrig, "InvokeServer")
                        if h then
                            got = true
                            SHOTFX.methodMode = "InvokeServer"
                        else
                            errs[#errs + 1] = tostring(e)
                        end
                    end
                end
                if got then
                    pcall(function() probe:Destroy() end)
                    return "method"
                end
                local gmt, rmt
                pcall(function()
                    if type(gm) == "function" then
                        gmt = gm(game)
                        rmt = gm(probe)
                    end
                end)
                if type(rmt) == "table" and not rawequal(rmt, gmt) then
                    local gv2 = nil
                    if type(getgenv) == "function" then
                        local gok2, genv2 = pcall(getgenv)
                        if gok2 and type(genv2) == "table" then gv2 = genv2 end
                    end
                    local guard2 = nil
                    if gv2 then
                        guard2 = gv2.__quoin_nc_guard
                        if type(guard2) ~= "table" then
                            guard2 = setmetatable({}, { __mode = "k" })
                            gv2.__quoin_nc_guard = guard2
                        end
                    end
                    local rcur = rawget(rmt, "__namecall")
                    local rsaved = guard2 and guard2[rmt]
                    if type(rsaved) == "function" and type(rcur) == "function" and not rawequal(rcur, rsaved) then
                        if type(sr) == "function" then pcall(sr, rmt, false) end
                        pcall(function() rmt.__namecall = rsaved end)
                        if type(sr) == "function" then pcall(sr, rmt, true) end
                        rcur = rawget(rmt, "__namecall")
                    end
                    if type(rcur) == "function" then
                        local prevSlot = slot.fn
                        slot.fn = rcur
                        if guard2 then guard2[rmt] = rcur end
                        if type(sr) == "function" then pcall(sr, rmt, false) end
                        local assigned = pcall(function() rmt.__namecall = wrapper end)
                        if assigned then
                            local before = wrappedHits
                            local cok, kids = pcall(function() return probe:GetChildren() end)
                            if wrappedHits > before and cok and type(kids) == "table" then
                                if type(sr) == "function" then pcall(sr, rmt, true) end
                                SHOTFX.rmtProbe = probe
                                SHOTFX.methodMode = "remoteMeta"
                                return "rmeta"
                            end
                        end
                        pcall(function() rmt.__namecall = rcur end)
                        if type(sr) == "function" then pcall(sr, rmt, true) end
                        slot.fn = prevSlot
                        errs[#errs + 1] = "rmeta inactive"
                    else
                        errs[#errs + 1] = "rmeta no namecall"
                    end
                else
                    errs[#errs + 1] = "rmeta same"
                end
                pcall(function() probe:Destroy() end)
                if #errs == 0 then errs[1] = "no method hook" end
                error(table.concat(errs, " / "))
            end
            local nok, nmode = pcall(installNamecall)
            if nok then return nmode end
            local mok, mmode = pcall(tryMethodHook)
            if mok then return mmode end
            error("namecall: " .. tostring(nmode) .. " | method: " .. tostring(mmode))
        end)
        SHOTFX.hookMode = ok and mode or nil
        SHOTFX.hookErr = ok and nil or tostring(mode)
        SHOTFX.gateHook = ok
        SHOTFX.aimHook = ok
        pcall(function()
            print("[quoin] hook mode: " .. tostring(SHOTFX.hookMode) .. " err: " .. tostring(SHOTFX.hookErr))
        end)
        if not ok then
            pcall(function() warn("[quoin] namecall hook failed: " .. tostring(mode)) end)
        end
        task.delay(1.5, function()
            pcall(function()
                local modeText
                if SHOTFX.aimHook then
                    modeText = tostring(SHOTFX.hookMode or "on")
                elseif SHOTFX.triggerHook then
                    modeText = "cam"
                elseif SHOTFX.hookErr then
                    modeText = "off: " .. tostring(SHOTFX.hookErr)
                else
                    modeText = "off"
                end
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "Quoin",
                    Text = "silent hook: " .. modeText,
                    Duration = 6,
                })
            end)
        end)
    end

    local function has(s, ...)
        for i = 1, select("#", ...) do
            if s:find((select(i, ...)), 1, true) then return true end
        end
        return false
    end

    local function weaponClass()
        local char = g.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        local n = tool and tool.Name or ""
        local low = string.lower(n)
        if has(n, "обрез", "Обрез", "ОБРЕЗ", "дроб", "Дроб", "ДРОБ")
            or has(low, "shot", "saw") then
            return "shotgun"
        end
        if has(n, "макар", "Макар", "МАКАР", "пистол", "Пистол", "ПИСТОЛ", "пм", "ПМ")
            or has(low, "makar", "pistol", "glock") then
            return "pistol"
        end
        if has(n, "ак", "Ак", "АК", "авто", "Авто", "АВТО")
            or has(low, "ak", "rifle") then
            return "rifle"
        end
        return "pistol"
    end

    local function muzzle()
        local cam = workspace.CurrentCamera
        local vm = cam and cam:FindFirstChild("KazanViewmodel")
        local vmHandle = vm and vm:FindFirstChild("Handle")
        local vmMuzzle = vmHandle and vmHandle:FindFirstChild("Muzzle", true)
        if vmMuzzle and vmMuzzle:IsA("Attachment") then
            return vmMuzzle.WorldPosition
        end
        local char = g.Character
        if char then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                local spot = tool:FindFirstChild("Muzzle", true) or tool:FindFirstChild("FirePoint", true)
                if spot and spot:IsA("Attachment") then
                    return spot.WorldPosition
                elseif spot and spot:IsA("BasePart") then
                    return spot.Position
                end
                local handle = tool:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then return handle.Position end
                local any = tool:FindFirstChildWhichIsA("BasePart")
                if any then return any.Position end
            end
            local head = char:FindFirstChild("Head")
            if head and cam then
                return head.Position + cam.CFrame.RightVector * 0.55 - cam.CFrame.UpVector * 0.22
            end
        end
        if cam then return cam.CFrame.Position + cam.CFrame.LookVector * 1.5 end
    end

    local ray = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Exclude
    ray.IgnoreWater = true

    function SHOTFX.fire(target, dir, hitPoint, hitPart)
        if not folder.Parent then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local char = g.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not tool then return end
        local start = muzzle()
        if not start then return end
        local finish, hitHum
        if target then
            local ok, point = pcall(a305, target)
            if ok and point then finish = point end
            local char = target.Parent
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then hitHum = hum end
        end
        if not finish and hitPoint then
            finish = hitPoint
            local node = hitPart
            while node and node ~= workspace do
                local hum = node:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and hum.Parent ~= g.Character then hitHum = hum break end
                node = node.Parent
            end
        end
        if not finish then
            local aim = dir or cam.CFrame.LookVector
            ray.FilterDescendantsInstances = g.Character and { g.Character, folder } or { folder }
            local hit = workspace:Raycast(cam.CFrame.Position, aim * 800, ray)
            finish = hit and hit.Position or (cam.CFrame.Position + aim * 800)
            if hit and hit.Instance then
                local node = hit.Instance
                while node and node ~= workspace do
                    local hum = node:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then hitHum = hum break end
                    node = node.Parent
                end
            end
        end
        local edge = finish - start
        if edge.Magnitude < 0.3 then return end
        local dist = edge.Magnitude
        local speed = SHOTFX.speeds[weaponClass()] or 420

        if SHOTFX.tracers then
            local it
            if #SHOTFX.active < 20 then
                it = makeTracer()
            else
                it = table.remove(SHOTFX.active, 1)
            end
            local col = SHOTFX.palette[SHOTFX.color] or SHOTFX.palette["красный"]
            it.dist = dist
            it.head = 0
            it.phase = 1
            it.hold = 0
            it.fade = 0
            it.speed = speed
            it.width = SHOTFX.width
            it.glowW = math.max(SHOTFX.width * 6, 0.24)
            it.part.CFrame = CFrame.lookAt(start, finish)
            it.a0.Position = Vector3.zero
            it.a1.Position = Vector3.zero
            it.core.Color = ColorSequence.new(col)
            it.glow.Color = ColorSequence.new(col:Lerp(Color3.new(1, 1, 1), 0.55))
            it.core.Width0, it.core.Width1 = it.width, it.width
            it.glow.Width0, it.glow.Width1 = it.glowW, it.glowW
            it.core.Enabled = true
            it.glow.Enabled = true
            table.insert(SHOTFX.active, it)
            flash.CFrame = CFrame.new(start)
            flash.Size = Vector3.new(0.55, 0.55, 0.55)
            flash.Transparency = 0.05
            flashLight.Brightness = 3.5
            d:Create(flash, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(0.06, 0.06, 0.06), Transparency = 1,
            }):Play()
            d:Create(flashLight, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Brightness = 0,
            }):Play()
        end

        if hitHum and SHOTFX.hits then
            if SHOTFX.muteHit then
                SHOTFX.gate = math.max(SHOTFX.gate or 0, os.clock() + 0.12)
                SHOTFX.hushUntil = os.clock() + 0.3
                SHOTFX.scanShot()
            end
            task.delay(dist / speed + 0.02, function()
                if not folder.Parent then return end
                if SHOTFX.muteHit then
                    SHOTFX.gate = math.max(SHOTFX.gate or 0, os.clock() + 0.12)
                    SHOTFX.hushUntil = os.clock() + 0.2
                    SHOTFX.scanShot()
                end
                playHit()
            end)
        end
    end

    track(b.RenderStepped:Connect(function(dt)
        local now = os.clock()
        if next(SHOTFX.muted) then SHOTFX.sweepMute() end
        if now < (SHOTFX.hushUntil or 0) and now >= (SHOTFX.scanAt or 0) then
            SHOTFX.scanAt = now + 0.05
            SHOTFX.scanShot()
        end
        local list = SHOTFX.active
        if #list == 0 then return end
        for i = #list, 1, -1 do
            local it = list[i]
            if it.phase == 1 then
                it.head = it.head + it.speed * dt
                if it.head >= it.dist then
                    it.head = it.dist
                    it.phase = 2
                    it.hold = SHOTFX.linger
                end
                it.a0.Position = Vector3.new(0, 0, -it.head)
                it.a1.Position = Vector3.zero
            elseif it.phase == 2 then
                it.hold = it.hold - dt
                if it.hold <= 0 then
                    it.phase = 3
                    it.fade = 0
                end
            else
                it.fade = it.fade + dt
                local k = 1 - it.fade / 0.22
                if k <= 0 then
                    it.core.Enabled = false
                    it.glow.Enabled = false
                    table.remove(list, i)
                else
                    it.core.Width0 = it.width * k
                    it.core.Width1 = it.width * k
                    it.glow.Width0 = it.glowW * k
                    it.glow.Width1 = it.glowW * k
                end
            end
        end
    end))
end

local function readAmmo(tbl)
    if type(tbl) ~= "table" then return nil end
    local fn = rawget(tbl, "getAmmo")
    if type(fn) ~= "function" then return nil end
    local char = g.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    local packs = { { tbl }, {}, tool and { tool } or nil }
    for i = 1, #packs do
        local args = packs[i]
        local ok, v = pcall(fn, table.unpack(args))
        if ok then
            local tv = type(v)
            if tv == "number" then return v end
            if tv == "string" then
                local n = tonumber(v)
                if n then return n end
            elseif tv == "table" then
                local keys = { "ammo", "Ammo", "count", "Count", "value", "Value" }
                for j = 1, #keys do
                    local n = v[keys[j]]
                    if type(n) == "number" then return n end
                end
                local n = rawget(v, 1)
                if type(n) == "number" then return n end
            end
        end
    end
    return nil
end

local a275=nil
local a500=setmetatable({},{__mode="k"})
local a501=0
local function a276()
    if type(a248)~="table" then a248=a242() end
    local hooker=hookfunction
    local replacer=replaceclosure
    local cloner=clonefunction
    if type(hooker)~="function" or type(replacer)~="function" or type(cloner)~="function" then
        local eok,env=pcall(function() return getgenv and getgenv() end)
        if eok and type(env)=="table" then
            if type(hooker)~="function" then hooker=env.hookfunction end
            if type(replacer)~="function" then replacer=env.replaceclosure end
            if type(cloner)~="function" then cloner=env.clonefunction end
        end
    end
    for _,tbl in ipairs(a248) do
        local cur=rawget(tbl,"fire")
        if type(cur)=="function" then
            local known=a500[cur]
            if known then
                if not rawequal(cur,known) then pcall(rawset,tbl,"fire",known) end
            else
                local original=cur
                local busy=false
                local function hooked(...)
                    if busy then return end
                    busy=true
                    if (SHOTFX.fireArgDiag or 0) < 3 then
                        SHOTFX.fireArgDiag = (SHOTFX.fireArgDiag or 0) + 1
                        local p = table.pack(...)
                        pcall(function()
                            local ts = {}
                            for i = 1, math.min(p.n, 8) do ts[i] = typeof(p[i]) end
                            print("[quoin] modfire:", table.concat(ts, ", "))
                            SHOTFX.diagAdd("modfire {" .. table.concat(ts, ",") .. "}")
                        end)
                    end
                    local owner=tbl
                    local target,dir,cam,before
                    if (a38.a39 or a38.a43) and not SHOTFX.aimHook then
                        target=a260()
                        if target then
                            cam=workspace.CurrentCamera
                            if cam then
                                before=cam.CFrame
                                local origin=before.Position
                                local delta=a305(target)-origin
                                if delta.Magnitude>=0.05 then
                                    dir=delta.Unit
                                    pcall(function() cam.CFrame=CFrame.lookAt(origin,origin+dir) end)
                                end
                            end
                        end
                    end
                    local ammoBefore=readAmmo(owner)
                    local remoteBefore=SHOTFX.remoteShots or 0
                    if SHOTFX.hits and SHOTFX.muteHit and target then
                        SHOTFX.gate=os.clock()+0.2
                    end
                    local packed=table.pack(pcall(original,...))
                    if before and a38.a43 and cam then
                        task.defer(function()
                            if cam.Parent and cam==workspace.CurrentCamera then
                                pcall(function() cam.CFrame=before end)
                            end
                        end)
                    end
                    local fx=SHOTFX.tracers or SHOTFX.hits
                    local fired=packed[1] and packed[2]~=false
                    if fired and ammoBefore~=nil then
                        local ammoAfter=readAmmo(owner)
                        if ammoAfter~=nil and ammoAfter<ammoBefore then
                            SHOTFX.ammoDrop[owner]=true
                            fired=true
                        elseif SHOTFX.ammoDrop[owner] then
                            fired=false
                        else
                            fired=ammoBefore>0
                        end
                    end
                    if fired and fx and not SHOTFX.aimHook and (SHOTFX.remoteShots or 0)==remoteBefore then pcall(SHOTFX.fire,target,dir) end
                    busy=false
                    if packed[1] then return table.unpack(packed,2,packed.n) end
                    warn("[казахи-боги-headshot] fire error:",packed[2])
                end
                local backup=nil
                if type(cloner)=="function" then
                    local cok,clone=pcall(cloner,cur)
                    if cok and type(clone)=="function" and not rawequal(clone,cur) then backup=clone end
                end
                local installed=false
                if type(hooker)=="function" then
                    local ok,ret=pcall(hooker,cur,hooked)
                    if ok then
                        installed=true
                        if type(ret)=="function" and not rawequal(ret,cur) and not rawequal(ret,hooked) then
                            original=ret
                        elseif backup then
                            original=backup
                        end
                    end
                end
                if not installed and type(replacer)=="function" and backup then
                    if pcall(replacer,cur,hooked) then
                        original=backup
                        installed=true
                    end
                end
                a500[cur]=hooked
                a500[hooked]=hooked
                if rawget(tbl,"fire")==cur then pcall(rawset,tbl,"fire",hooked) end
                a275=hooked
                if not SHOTFX.triggerHook then
                    SHOTFX.triggerHook = true
                    pcall(function() print("[quoin] module fire hook: on") end)
                    pcall(function() SHOTFX.diagAdd("module fire on") end)
                end
            end
        end
    end
end
local function a502()
    if os.clock()-a501<3 then a276() return end
    a501=os.clock()
    local found=a242()
    if #found>0 then a248=found end
    a276()
end
a276()
task.spawn(function()
    local tries=0
    while #a248==0 and tries<120 do
        task.wait(1)
        a248=a242()
        a276()
        tries=tries+1
    end
end)
if g.Character then
    track(g.Character.ChildAdded:Connect(function(ch)
        if ch:IsA("Tool") then task.delay(0.3,a502) end
    end))
end
track(g.CharacterAdded:Connect(function(char)
    track(char.ChildAdded:Connect(function(ch)
        if ch:IsA("Tool") then task.delay(0.3,a502) end
    end))
    task.delay(1.5,a502)
end))
local a285=track_draw(Drawing.new("Circle"))a285.Thickness=1.5 a285.Transparency=.5 a285.Color=Color3.fromRGB(230,90,100)a285.Filled=false a285.NumSides=64 a285.Visible=false
track(b.RenderStepped:Connect(function()if not a38.a47 then a285.Visible=false return end local a286=workspace.CurrentCamera if not a286 then a285.Visible=false return end a285.Visible=true a285.Position=Vector2.new(a286.ViewportSize.X/2,a286.ViewportSize.Y/2)a285.Radius=a38.a41 end))
-- ===== TARGET RING (billboard) =====
local RING = {
    mint = Color3.fromRGB(176, 230, 245),
    hot = Color3.fromRGB(238, 112, 132),
    amber = Color3.fromRGB(226, 190, 110),
    white = Color3.fromRGB(238, 246, 255),
    dim = Color3.fromRGB(134, 152, 170),
}

local function ringScan(allowDead)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local best, bestD = nil, math.huge
    for _, plr in ipairs(a:GetPlayers()) do
        if a258(plr) then
            local char = plr.Character
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if head and hum and (allowDead or hum.Health > 0) and a250(head) then
                local vp, vis = cam:WorldToViewportPoint(head.Position)
                if vis and vp.Z > 0 then
                    local d = (Vector2.new(vp.X, vp.Y) - center).Magnitude
                    if d < bestD then
                        best, bestD = head, d
                    end
                end
            end
        end
    end
    return best
end

local ringGui = Instance.new("BillboardGui")
ringGui.Name = "KazakhRing"
ringGui.Size = UDim2.fromOffset(240, 180)
ringGui.AlwaysOnTop = true
ringGui.MaxDistance = 2000
ringGui.LightInfluence = 0
ringGui.Enabled = false
pcall(function() ringGui.ResetOnSpawn = false end)
ringGui.Parent = h
track_fx(ringGui)

local ringRoot = Instance.new("Frame")
ringRoot.Size = UDim2.fromScale(1, 1)
ringRoot.BackgroundTransparency = 1
ringRoot.BorderSizePixel = 0
ringRoot.Parent = ringGui

local function ringCircle(parent, size, color, thickness, alpha)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromScale(0.5, 0.5)
    f.Size = UDim2.fromOffset(size, size)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = f
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.Transparency = alpha
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = f
    return f, stroke
end

local ringGlow, ringGlowStroke = ringCircle(ringRoot, 72, RING.mint, 6, 0.84)
local ringOuter, ringOuterStroke = ringCircle(ringRoot, 84, RING.white, 1, 0.55)
local ringInner, ringInnerStroke = ringCircle(ringRoot, 54, RING.white, 1, 0.35)
local ringPulse, ringPulseStroke = ringCircle(ringRoot, 84, RING.mint, 1, 0.4)

local ringTicks = Instance.new("Frame")
ringTicks.AnchorPoint = Vector2.new(0.5, 0.5)
ringTicks.Position = UDim2.fromScale(0.5, 0.5)
ringTicks.Size = UDim2.fromOffset(94, 94)
ringTicks.BackgroundTransparency = 1
ringTicks.BorderSizePixel = 0
ringTicks.Parent = ringRoot

for i = 1, 14 do
    local ang = (i - 1) / 14 * math.pi * 2
    local long = i % 4 == 1
    local tick = Instance.new("Frame")
    tick.AnchorPoint = Vector2.new(0.5, 0.5)
    tick.Position = UDim2.fromScale(0.5 + math.cos(ang) * 0.5, 0.5 + math.sin(ang) * 0.5)
    tick.Size = UDim2.fromOffset(1, long and 7 or 4)
    tick.Rotation = math.deg(ang) + 90
    tick.BackgroundColor3 = long and RING.white or RING.dim
    tick.BackgroundTransparency = long and 0.25 or 0.55
    tick.BorderSizePixel = 0
    tick.Parent = ringTicks
end

local ringCore = { ringGlow, ringOuter, ringInner, ringPulse, ringTicks }
local ringTint = {}
local function tintPart(obj, prop)
    ringTint[#ringTint + 1] = { o = obj, p = prop or "BackgroundColor3" }
end

local ringBrackets = Instance.new("Frame")
ringBrackets.AnchorPoint = Vector2.new(0.5, 0.5)
ringBrackets.Position = UDim2.fromScale(0.5, 0.5)
ringBrackets.Size = UDim2.fromOffset(112, 112)
ringBrackets.BackgroundTransparency = 1
ringBrackets.BorderSizePixel = 0
ringBrackets.Visible = false
ringBrackets.Parent = ringRoot
local function ringBar(w, h, x, y, parent)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(w, h)
    f.Position = UDim2.fromOffset(x, y)
    f.BackgroundColor3 = RING.mint
    f.BorderSizePixel = 0
    f.Parent = parent
    return f
end
local brLen, brTh = 26, 2
for _, spec in ipairs({
    { brLen, brTh, 0, 0 },
    { brTh, brLen, 0, 0 },
    { brLen, brTh, 112 - brLen, 0 },
    { brTh, brLen, 112 - brTh, 0 },
    { brLen, brTh, 0, 112 - brTh },
    { brTh, brLen, 0, 112 - brLen },
    { brLen, brTh, 112 - brLen, 112 - brTh },
    { brTh, brLen, 112 - brTh, 112 - brLen },
}) do
    tintPart(ringBar(spec[1], spec[2], spec[3], spec[4], ringBrackets))
end

local ringCross = Instance.new("Frame")
ringCross.AnchorPoint = Vector2.new(0.5, 0.5)
ringCross.Position = UDim2.fromScale(0.5, 0.5)
ringCross.Size = UDim2.fromOffset(132, 132)
ringCross.BackgroundTransparency = 1
ringCross.BorderSizePixel = 0
ringCross.Visible = false
ringCross.Parent = ringRoot
tintPart(ringBar(132, 1, 0, 65.5, ringCross))
tintPart(ringBar(1, 132, 65.5, 0, ringCross))
local crossRing, crossRingStroke = ringCircle(ringCross, 18, RING.mint, 1, 0.25)
tintPart(crossRingStroke, "Color")
local crossDot = Instance.new("Frame")
crossDot.AnchorPoint = Vector2.new(0.5, 0.5)
crossDot.Position = UDim2.fromScale(0.5, 0.5)
crossDot.Size = UDim2.fromOffset(3, 3)
crossDot.BackgroundColor3 = RING.mint
crossDot.BorderSizePixel = 0
crossDot.Parent = ringCross
tintPart(crossDot)

local ringDiamond = Instance.new("Frame")
ringDiamond.AnchorPoint = Vector2.new(0.5, 0.5)
ringDiamond.Position = UDim2.fromScale(0.5, 0.5)
ringDiamond.Size = UDim2.fromOffset(104, 104)
ringDiamond.BackgroundTransparency = 1
ringDiamond.BorderSizePixel = 0
ringDiamond.Visible = false
ringDiamond.Parent = ringRoot
local diaOuter = Instance.new("Frame")
diaOuter.AnchorPoint = Vector2.new(0.5, 0.5)
diaOuter.Position = UDim2.fromScale(0.5, 0.5)
diaOuter.Size = UDim2.fromOffset(72, 72)
diaOuter.BackgroundTransparency = 1
diaOuter.BorderSizePixel = 0
diaOuter.Rotation = 45
diaOuter.Parent = ringDiamond
local diaCorner = Instance.new("UICorner")
diaCorner.CornerRadius = UDim.new(0, 5)
diaCorner.Parent = diaOuter
local diaOuterStroke = Instance.new("UIStroke")
diaOuterStroke.Color = RING.mint
diaOuterStroke.Thickness = 1.5
diaOuterStroke.Transparency = 0.2
diaOuterStroke.Parent = diaOuter
tintPart(diaOuterStroke, "Color")
local diaInner = Instance.new("Frame")
diaInner.AnchorPoint = Vector2.new(0.5, 0.5)
diaInner.Position = UDim2.fromScale(0.5, 0.5)
diaInner.Size = UDim2.fromOffset(44, 44)
diaInner.BackgroundTransparency = 1
diaInner.BorderSizePixel = 0
diaInner.Rotation = 45
diaInner.Parent = ringDiamond
local diaInnerCorner = Instance.new("UICorner")
diaInnerCorner.CornerRadius = UDim.new(0, 4)
diaInnerCorner.Parent = diaInner
local diaInnerStroke = Instance.new("UIStroke")
diaInnerStroke.Color = RING.white
diaInnerStroke.Thickness = 1
diaInnerStroke.Transparency = 0.55
diaInnerStroke.Parent = diaInner
tintPart(diaInnerStroke, "Color")

local ringStyle = a38.a51 or "ring"
local function paintRingStyle(style)
    if style ~= "ring" and style ~= "brackets" and style ~= "cross" and style ~= "diamond" then
        style = "ring"
    end
    ringStyle = style
    a38.a51 = style
    for _, obj in ipairs(ringCore) do
        obj.Visible = style == "ring"
    end
    ringBrackets.Visible = style == "brackets"
    ringCross.Visible = style == "cross"
    ringDiamond.Visible = style == "diamond"
end
paintRingStyle(ringStyle)
local function tintRing(col)
    for _, t in ipairs(ringTint) do
        t.o[t.p] = col
    end
end

local ringName = Instance.new("TextLabel")
ringName.BackgroundTransparency = 1
ringName.AnchorPoint = Vector2.new(0.5, 0.5)
ringName.Position = UDim2.new(0.5, 0, 0.5, -74)
ringName.Size = UDim2.fromOffset(240, 20)
ringName.Font = Enum.Font.Gotham
ringName.TextSize = 15
ringName.TextColor3 = RING.white
ringName.TextStrokeColor3 = Color3.new(0, 0, 0)
ringName.TextStrokeTransparency = 0.25
ringName.Text = ""
ringName.Parent = ringRoot

local ringDist = Instance.new("TextLabel")
ringDist.BackgroundTransparency = 1
ringDist.AnchorPoint = Vector2.new(0.5, 0.5)
ringDist.Position = UDim2.new(0.5, 0, 0.5, -56)
ringDist.Size = UDim2.fromOffset(160, 14)
ringDist.Font = Enum.Font.Gotham
ringDist.TextSize = 12
ringDist.TextColor3 = RING.dim
ringDist.TextStrokeColor3 = Color3.new(0, 0, 0)
ringDist.TextStrokeTransparency = 0.4
ringDist.Text = ""
ringDist.Parent = ringRoot

local ringHpBg = Instance.new("Frame")
ringHpBg.AnchorPoint = Vector2.new(0.5, 0.5)
ringHpBg.Position = UDim2.new(0.5, 0, 0.5, 50)
ringHpBg.Size = UDim2.fromOffset(78, 4)
ringHpBg.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
ringHpBg.BorderSizePixel = 0
ringHpBg.Parent = ringRoot
local ringHpCorner = Instance.new("UICorner")
ringHpCorner.CornerRadius = UDim.new(1, 0)
ringHpCorner.Parent = ringHpBg

local ringHp = Instance.new("Frame")
ringHp.Size = UDim2.fromScale(1, 1)
ringHp.BackgroundColor3 = RING.mint
ringHp.BorderSizePixel = 0
ringHp.Parent = ringHpBg
local ringHpFill = Instance.new("UICorner")
ringHpFill.CornerRadius = UDim.new(1, 0)
ringHpFill.Parent = ringHp

local ringScale = Instance.new("UIScale")
ringScale.Parent = ringRoot

local ringSpin = d:Create(ringTicks, TweenInfo.new(9, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 })
local ringPulseTw = d:Create(ringPulse, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(100, 100) })
local function ringAnim(on)
    if on then
        ringSpin:Play()
        ringPulseTw:Play()
    else
        ringSpin:Pause()
        ringPulseTw:Pause()
    end
end

local ringTarget = nil
local ringShown = false
local ringClock = 0

track(g.CharacterAdded:Connect(function()
    ringTarget = nil
    ringShown = false
    ringGui.Enabled = false
end))

track(b.RenderStepped:Connect(function(dt)
    if not a38.a48 then
        if ringShown then
            ringGui.Enabled = false
            ringShown = false
            ringAnim(false)
        end
        ringTarget = nil
        return
    end

    ringClock = ringClock + dt
    if ringClock < 0.1 then return end
    ringClock = 0

    local head = aimTarget() or ringScan(false) or ringScan(true)
    if not head then
        if ringShown then
            ringGui.Enabled = false
            ringShown = false
            ringAnim(false)
        end
        ringTarget = nil
        return
    end

    if head ~= ringTarget then
        ringTarget = head
        ringGui.Adornee = head
        if not ringShown then
            ringShown = true
            ringGui.Enabled = true
            ringAnim(true)
            ringScale.Scale = 0.84
            d:Create(ringScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end
    end

    local char = head.Parent
    local plr = char and a:GetPlayerFromCharacter(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local ratio = 1
    if hum then
        ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    end
    local col = ratio > 0.55 and RING.mint or (ratio > 0.25 and RING.amber or RING.hot)
    if plr and a79(plr) then col = RING.hot end
    ringGlowStroke.Color = col
    ringPulseStroke.Color = col
    tintRing(col)
    ringHp.BackgroundColor3 = col
    ringHp.Size = UDim2.new(ratio, 0, 1, 0)
    local lp = g.Character and g.Character:FindFirstChild("HumanoidRootPart")
    local m = lp and math.floor((head.Position - lp.Position).Magnitude + 0.5) or nil
    ringName.Text = plr and (plr.DisplayName ~= "" and plr.DisplayName or plr.Name) or "TARGET"
    ringName.TextColor3 = col
    ringDist.Text = m and (m .. " m") or ""
end))

-- ===== UI — winter =====
local C = {
    bg = Color3.fromRGB(13, 14, 16),
    bg2 = Color3.fromRGB(18, 19, 22),
    row = Color3.fromRGB(23, 24, 28),
    line = Color3.fromRGB(42, 44, 50),
    fg = Color3.fromRGB(232, 233, 236),
    mut = Color3.fromRGB(154, 157, 164),
    faint = Color3.fromRGB(101, 104, 112),
    accent = Color3.fromRGB(122, 162, 247),
    accent2 = Color3.fromRGB(95, 135, 215),
    hurt = Color3.fromRGB(224, 108, 117),
}
local M = { W = 648, H = 492, SIDE = 156, HEAD = 52, R = 8 }
local TW = {
    fast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    med = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}
local UIBIND = {}
local function bindUI(fn)
    UIBIND[#UIBIND + 1] = fn
end

local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function round(o, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o)
end
local function edge(o, col, th, trans)
    return new("UIStroke", {
        Color = col or C.line,
        Thickness = th or 1,
        Transparency = trans or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
end
local function tween(o, info, props)
    local t = d:Create(o, info, props)
    t:Play()
    return t
end
local function pad(o, p)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
        PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p),
    }, o)
end

-- ===== UI POLISH =====
local FX
local UIX = {
    open = true, pulses = {}, motes = {}, toasts = {},
    ambient = nil, panel = nil, sweepBusy = false, sweepClock = 0,
    sessionStart = os.clock(),
    stats = { acc = 0, frames = 0, fps = 0, ping = 0, clock = 0 },
}
do
    local TextService = game:GetService("TextService")
    local layer = track_gui(new("ScreenGui", {
        Name = "QuoinEffects", ResetOnSpawn = false, DisplayOrder = 700,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, h))
    UIX.layer = layer

    local function colorSeq(keys)
        local out = {}
        for _, k in ipairs(keys) do
            out[#out + 1] = ColorSequenceKeypoint.new(k[1], k[2])
        end
        return ColorSequence.new(out)
    end
    local function numberSeq(keys)
        local out = {}
        for _, k in ipairs(keys) do
            out[#out + 1] = NumberSequenceKeypoint.new(k[1], k[2])
        end
        return NumberSequence.new(out)
    end

    function UIX.gradient(parent, keys, rot, trans)
        return new("UIGradient", {
            Color = ColorSequence.new(C.line),
            Rotation = rot or 0,
            Transparency = NumberSequence.new(1),
        }, parent)
    end

    function UIX.hline(parent, pos, size, color, trans, z)
        return new("Frame", {
            Size = size or UDim2.new(1, 0, 0, 1),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = color or C.line,
            BackgroundTransparency = trans or 0,
            BorderSizePixel = 0, ZIndex = z or 3,
        }, parent)
    end

    function UIX.vline(parent, pos, size, color, trans, z)
        return UIX.hline(parent, pos, size or UDim2.new(0, 1, 1, 0), color, trans, z)
    end

    function UIX.dot(parent, size, color, pos, trans, z)
        local f = new("Frame", {
            Size = UDim2.fromOffset(size or 4, size or 4),
            Position = pos or UDim2.fromScale(0, 0),
            BackgroundColor3 = color or C.accent,
            BackgroundTransparency = trans or 0,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, 999)
        return f
    end

    function UIX.ring(parent, size, color, pos, thickness, trans, z)
        local f = new("Frame", {
            Size = UDim2.fromOffset(size, size),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, 999)
        local st = edge(f, color or C.accent, thickness or 1, trans or 0)
        return f, st
    end

    function UIX.glow(parent, size, color, pos, power, z)
        return new("Frame", {
            Size = UDim2.fromOffset(size or 1, size or 1),
            Position = pos or UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 1,
        }, parent)
    end

    function UIX.corners(parent, inset, len, color, trans, z)
    end

    function UIX.scanlines(parent, count, trans, color, z)
    end

    function UIX.moteField(parent, count, color, z)
    end

    function UIX.sheen(parent, width, height, color, rot, trans, z)
        return new("Frame", {
            Size = UDim2.fromOffset(width or 1, height or 1),
            Position = UDim2.fromOffset(-(width or 1), -20),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 3,
        }, parent)
    end

    function UIX.icon(kind, parent, size, color, z)
        size = size or 18
        local s = size / 18
        local col = color or C.mut
        local holder = new("Frame", {
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        local function px(n) return n * s end
        local function box(x, y, w, h, r, tr)
            local f = new("Frame", {
                Size = UDim2.fromOffset(px(w), px(h)),
                Position = UDim2.fromOffset(px(x), px(y)),
                BackgroundColor3 = col, BackgroundTransparency = tr or 0,
                BorderSizePixel = 0, ZIndex = (z or 6) + 1,
            }, holder)
            round(f, px(r or 1))
            return f
        end
        local function outline(x, y, w, h, r, th, tr)
            local f = new("Frame", {
                Size = UDim2.fromOffset(px(w), px(h)),
                Position = UDim2.fromOffset(px(x), px(y)),
                BackgroundTransparency = 1, BorderSizePixel = 0,
                ZIndex = (z or 6) + 1,
            }, holder)
            round(f, px(r or 2))
            edge(f, col, th or 1, tr or 0)
            return f
        end
        if kind == "main" then
            box(3, 3, 5, 5, 1.4)
            box(10, 3, 5, 5, 1.4)
            box(3, 10, 5, 5, 1.4)
            box(10, 10, 5, 5, 1.4)
        elseif kind == "visuals" then
            outline(1, 4, 16, 10, 5, 1.1, 0)
            box(7, 7, 4, 4, 2)
        elseif kind == "aimbot" then
            outline(3, 3, 12, 12, 6, 1.2, 0)
            box(8, 8, 2, 2, 1)
            box(8, 0, 2, 4, 0.6)
            box(8, 14, 2, 4, 0.6)
            box(0, 8, 4, 2, 0.6)
            box(14, 8, 4, 2, 0.6)
        elseif kind == "target" then
            local d = new("Frame", {
                Size = UDim2.fromOffset(px(10), px(10)),
                Position = UDim2.fromOffset(px(4), px(4)),
                Rotation = 45, BackgroundTransparency = 1,
                BorderSizePixel = 0, ZIndex = (z or 6) + 1,
            }, holder)
            round(d, px(2))
            edge(d, col, 1.2, 0)
            box(8, 8, 2, 2, 1)
        elseif kind == "whitelist" then
            outline(2, 2, 14, 14, 7, 1.2, 0)
            local a = box(4.5, 8.5, 5, 1.6, 0.8)
            a.Rotation = -45
            local b = box(7.5, 7.2, 7, 1.6, 0.8)
            b.Rotation = 45
        else
            for i = 0, 2 do
                box(2, 3 + i * 5, 14, 1.2, 0.6)
                box(3 + i * 4, 1.5 + i * 5, 3, 4.2, 1)
            end
        end
        return holder
    end

    function UIX.snowflake(parent, size, color, z)
        return new("Frame", {
            Size = UDim2.fromOffset(size or 16, size or 16),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
    end

    function UIX.badge(parent, text, color, width, pos, z)
        color = color or C.accent
        local f = new("Frame", {
            Size = UDim2.fromOffset(width or 54, 20),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        local l = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = color, ZIndex = (z or 6) + 1,
        }, f)
        return f, l
    end

    function UIX.press(btn, color)
    end

    function UIX.hoverSweep(row, color)
    end

    function UIX.stateBar(row, height, color)
        local f = new("Frame", {
            Size = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 6,
        }, row)
        return f
    end

    function UIX.tint(parent, color)
        if not parent then return end
        for _, o in ipairs(parent:GetDescendants()) do
            if o:IsA("Frame") then
                o.BackgroundColor3 = color
            elseif o:IsA("UIStroke") then
                o.Color = color
            end
        end
    end

    function UIX.pill(parent, text, color, width, height, pos, z)
        color = color or C.accent
        height = height or 18
        local f = new("Frame", {
            Size = UDim2.fromOffset(width or 78, height),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = color, BackgroundTransparency = 0.9,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, height / 2)
        edge(f, color, 1, 0.58)
        local d = UIX.dot(f, 4, color, UDim2.new(0, 7, 0.5, -2), 0.12, (z or 6) + 1)
        local l = new("TextLabel", {
            Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1, Text = text or "",
            Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = color,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = (z or 6) + 1,
        }, f)
        return f, l, d
    end

    function UIX.statTile(parent, label, value, color, pos, size, z)
        color = color or C.accent
        local f = new("Frame", {
            Size = size or UDim2.fromOffset(100, 50),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = C.bg, BackgroundTransparency = 0.15,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, 6)
        edge(f, C.line, 1, 0.55)
        new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 12), Position = UDim2.new(0, 10, 0, 7),
            BackgroundTransparency = 1, Text = string.upper(label or ""),
            Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = (z or 6) + 1,
        }, f)
        local l = new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 0, 20),
            BackgroundTransparency = 1, Text = tostring(value or "—"),
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = color,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = (z or 6) + 1,
        }, f)
        return f, l
    end

    function UIX.diamond(parent, size, color, pos, trans, z)
    end

    function UIX.bars(parent, count, area, color, pos, z)
        local holder = new("Frame", {
            Size = area or UDim2.fromOffset(120, 30),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        local items = {}
        for i = 1, count do
            local h = 0.18 + math.abs(math.sin(i * 1.63 + 0.4)) * 0.82
            local f = new("Frame", {
                Size = UDim2.new(1 / count, -2, h, 0),
                Position = UDim2.new((i - 1) / count, 1, 1, 0),
                AnchorPoint = Vector2.new(0, 1),
                BackgroundColor3 = color or C.accent,
                BackgroundTransparency = 0.3 + (i % 3) * 0.13,
                BorderSizePixel = 0, ZIndex = z or 6,
            }, holder)
            round(f, 1)
            items[i] = f
        end
        return holder, items
    end

    function UIX.ticks(parent, count, length, color, pos, vertical, trans, z)
        local items = {}
        for i = 1, count do
            local f = new("Frame", {
                Size = vertical and UDim2.new(0, length or 4, 0, 1)
                    or UDim2.new(0, 1, 0, length or 4),
                Position = pos or UDim2.new(0, 0, 0, 0),
                BackgroundColor3 = color or C.faint,
                BackgroundTransparency = trans or 0.4,
                BorderSizePixel = 0, ZIndex = z or 6,
            }, parent)
            if vertical then
                f.Position = UDim2.new((i - 1) / math.max(1, count - 1), 0, 0, 0)
            else
                f.Position = UDim2.new(0, 0, (i - 1) / math.max(1, count - 1), 0)
            end
            items[i] = f
        end
        return items
    end

    function UIX.orbit(parent, size, color, pos, z)
        local ring, stroke = UIX.ring(parent, size, color, pos, 1, 0.62, z)
        local a = UIX.dot(ring, 3, color, UDim2.new(0.5, -1.5, 0, -1.5), 0.1, (z or 6) + 1)
        local b = UIX.dot(ring, 2, color, UDim2.new(0.5, -1, 1, -3), 0.35, (z or 6) + 1)
        return ring, stroke, a, b
    end

    function UIX.keycap(parent, text, color, pos, z)
        color = color or C.mut
        text = tostring(text or "")
        local w = 16 + math.max(1, #text) * 6
        local f = new("Frame", {
            Size = UDim2.fromOffset(w, 20), Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = C.bg, BackgroundTransparency = 0.1,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, 5)
        edge(f, color, 1, 0.55)
        UIX.gradient(f, { { 0, color }, { 1, C.bg } }, 0,
            { { 0, 0.87 }, { 0.55, 0.94 }, { 1, 1 } })
        local l = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 9,
            TextColor3 = color, ZIndex = (z or 6) + 1,
        }, f)
        return f, l
    end

    function UIX.avatar(parent, name, size, color, pos, z)
        size = size or 30
        color = color or C.accent
        local ring, stroke = UIX.ring(parent, size, color,
            pos or UDim2.new(0, 0, 0, 0), 1, 0.5, z)
        UIX.glow(ring, size * 1.65, color, UDim2.fromScale(0.5, 0.5),
            0.25, z or 6)
        local face = new("Frame", {
            Size = UDim2.fromOffset(size - 6, size - 6),
            Position = UDim2.fromOffset(3, 3),
            BackgroundColor3 = C.bg, BackgroundTransparency = 0.06,
            BorderSizePixel = 0, ZIndex = (z or 6) + 1,
        }, ring)
        round(face, 999)
        UIX.gradient(face, { { 0, color }, { 1, C.bg } }, 45,
            { { 0, 0.8 }, { 0.55, 0.94 }, { 1, 1 } })
        local letter = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = string.upper(string.sub(tostring(name or "?"), 1, 1)),
            Font = Enum.Font.GothamBold, TextSize = math.floor(size * 0.4),
            TextColor3 = color, ZIndex = (z or 6) + 2,
        }, face)
        return ring, letter, stroke
    end

    function UIX.crosshair(parent, size, color, pos, z)
        size = size or 48
        color = color or C.accent
        local holder = new("Frame", {
            Size = UDim2.fromOffset(size, size),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        local ring, stroke = UIX.ring(holder, size, color,
            UDim2.new(0, 0, 0, 0), 1, 0.55, z)
        local innerSize = math.floor(size * 0.56)
        local inner, innerStroke = UIX.ring(holder, innerSize, color,
            UDim2.new(0.5, -innerSize / 2, 0.5, -innerSize / 2), 1, 0.74, (z or 6) + 1)
        local len = math.max(4, math.floor(size * 0.17))
        local off = math.max(3, math.floor(size * 0.08))
        local specs = {
            { UDim2.fromOffset(1, len), UDim2.new(0.5, 0, 0, off), Vector2.new(0.5, 0) },
            { UDim2.fromOffset(1, len), UDim2.new(0.5, 0, 1, -off), Vector2.new(0.5, 1) },
            { UDim2.fromOffset(len, 1), UDim2.new(0, off, 0.5, 0), Vector2.new(0, 0.5) },
            { UDim2.fromOffset(len, 1), UDim2.new(1, -off, 0.5, 0), Vector2.new(1, 0.5) },
        }
        local ticks = {}
        for i, spec in ipairs(specs) do
            local tick = new("Frame", {
                Size = spec[1], Position = spec[2], AnchorPoint = spec[3],
                BackgroundColor3 = color, BackgroundTransparency = 0.22,
                BorderSizePixel = 0, ZIndex = (z or 6) + 2,
            }, holder)
            round(tick, 1)
            ticks[i] = tick
        end
        UIX.dot(holder, 3, color, UDim2.new(0.5, -1.5, 0.5, -1.5), 0.05, (z or 6) + 3)
        return holder, stroke, innerStroke, ticks
    end

    function UIX.fileStack(parent, width, color, pos, z)
        width = width or 30
        color = color or C.accent
        local holder = new("Frame", {
            Size = UDim2.fromOffset(width + 10, width),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        for i = 1, 3 do
            local card = new("Frame", {
                Size = UDim2.fromOffset(width - (3 - i) * 4, width * 0.62),
                Position = UDim2.fromOffset((3 - i) * 4, (i - 1) * 6),
                BackgroundColor3 = C.bg, BackgroundTransparency = 0.06,
                BorderSizePixel = 0, ZIndex = (z or 6) + i,
            }, holder)
            round(card, 4)
            edge(card, color, 1, 0.4 + i * 0.08)
            if i == 3 then
                UIX.gradient(card, { { 0, color }, { 1, C.bg } }, 0,
                    { { 0, 0.82 }, { 0.55, 0.93 }, { 1, 1 } })
                UIX.hline(card, UDim2.new(0, 6, 0, 6), UDim2.new(0, width * 0.42, 0, 1),
                    color, 0.35, (z or 6) + 5)
                UIX.hline(card, UDim2.new(0, 6, 0, 10), UDim2.new(0, width * 0.28, 0, 1),
                    color, 0.55, (z or 6) + 5)
            end
        end
        return holder
    end

    function UIX.stateChip(parent, label, color, pos, size, z)
        color = color or C.accent
        local f = new("Frame", {
            Size = size or UDim2.fromOffset(100, 28),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = C.bg, BackgroundTransparency = 0.2,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        round(f, 5)
        local st = edge(f, C.line, 1, 0.6)
        local dot = UIX.dot(f, 4, color, UDim2.new(0, 9, 0.5, -2), 0.4, (z or 6) + 1)
        local name = new("TextLabel", {
            Size = UDim2.new(1, -52, 1, 0), Position = UDim2.new(0, 18, 0, 0),
            BackgroundTransparency = 1, Text = label,
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.mut,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = (z or 6) + 1,
        }, f)
        local value = new("TextLabel", {
            Size = UDim2.fromOffset(32, 12), Position = UDim2.new(1, -36, 0.5, -6),
            BackgroundTransparency = 1, Text = "off",
            Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = (z or 6) + 1,
        }, f)
        return f, dot, name, value, st
    end

    function UIX.meter(parent, label, rel, color, pos, width, z)
        color = color or C.accent
        local holder = new("Frame", {
            Size = UDim2.fromOffset(width or 180, 26),
            Position = pos or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        local name = new("TextLabel", {
            Size = UDim2.new(1, -44, 0, 11), BackgroundTransparency = 1,
            Text = string.upper(label or ""), Font = Enum.Font.GothamBold,
            TextSize = 8, TextColor3 = C.faint,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = z or 6,
        }, holder)
        local value = new("TextLabel", {
            Size = UDim2.fromOffset(44, 11), Position = UDim2.new(1, -44, 0, 0),
            BackgroundTransparency = 1, Text = tostring(math.floor((rel or 0) * 100)) .. "%",
            Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = color,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = z or 6,
        }, holder)
        local track = new("Frame", {
            Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0, 17),
            BackgroundColor3 = C.line, BackgroundTransparency = 0.35,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, holder)
        round(track, 2)
        local fill = new("Frame", {
            Size = UDim2.new(math.clamp(rel or 0, 0, 1), 0, 1, 0),
            BackgroundColor3 = color, BorderSizePixel = 0,
            ZIndex = (z or 6) + 1,
        }, track)
        round(fill, 2)
        UIX.gradient(fill, { { 0, color }, { 1, C.accent2 } }, 0)
        return holder, fill, value, name
    end

    function UIX.heroArt(row, id)
        local holder = new("Frame", {
            Size = UDim2.fromOffset(96, 52), Position = UDim2.new(1, -266, 0, 10),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4,
        }, row)
        local tag = "CORE"
        if id == "Main" then
            local ring, stroke = UIX.ring(holder, 36, C.accent2,
                UDim2.new(1, -48, 0, 4), 1, 0.66, 5)
            local inner = UIX.ring(holder, 22, C.accent,
                UDim2.new(1, -41, 0, 11), 1, 0.76, 5)
            UIX.dot(holder, 5, C.accent, UDim2.new(1, -32, 0, 21), 0.05, 6)
            for i = 1, 3 do
                local ang = (i - 1) * 2.1 + 0.4
                UIX.dot(holder, i == 1 and 4 or 2, C.accent2,
                    UDim2.new(1, -48 + math.cos(ang) * 30, 0, 4 + 18 + math.sin(ang) * 18),
                    0.15, 6)
            end
            UIX.hline(holder, UDim2.new(1, -58, 0, 46), UDim2.new(0, 22, 0, 1),
                C.accent, 0.55, 5)
            tag = "CORE"
        elseif id == "Visuals" then
            local sky = new("Frame", {
                Size = UDim2.fromOffset(74, 40), Position = UDim2.new(1, -82, 0, 3),
                BackgroundColor3 = Color3.fromRGB(12, 28, 48), BackgroundTransparency = 0.35,
                BorderSizePixel = 0, ZIndex = 5,
            }, holder)
            round(sky, 7)
            UIX.gradient(sky, {
                { 0, Color3.fromRGB(18, 40, 68) },
                { 0.6, Color3.fromRGB(8, 16, 28) },
                { 1, Color3.fromRGB(5, 9, 16) },
            }, 90, { { 0, 0.2 }, { 0.6, 0.35 }, { 1, 0.1 } })
            UIX.ring(sky, 12, C.accent2, UDim2.new(1, -19, 0, 5), 1, 0.55, 6)
            UIX.dot(sky, 8, Color3.fromRGB(232, 244, 255),
                UDim2.new(1, -17, 0, 7), 0.12, 7)
            for i = 1, 6 do
                UIX.dot(sky, 1 + (i % 2), Color3.fromRGB(238, 247, 255),
                    UDim2.fromScale(0.08 + (i * 0.14) % 0.82, 0.12 + (i * 0.23) % 0.42),
                    0.3 + (i % 3) * 0.15, 7)
            end
            local h1 = new("Frame", {
                Size = UDim2.new(0.58, 0, 0, 20), Position = UDim2.new(-0.08, 0, 0.72, 0),
                Rotation = -9, BackgroundColor3 = Color3.fromRGB(16, 32, 52),
                BorderSizePixel = 0, ZIndex = 7,
            }, sky)
            round(h1, 999)
            local h2 = new("Frame", {
                Size = UDim2.new(0.62, 0, 0, 18), Position = UDim2.new(0.46, 0, 0.78, 0),
                Rotation = 8, BackgroundColor3 = Color3.fromRGB(11, 24, 40),
                BorderSizePixel = 0, ZIndex = 7,
            }, sky)
            round(h2, 999)
            UIX.hline(sky, UDim2.new(0, 4, 0.72, 0), UDim2.new(1, -8, 0, 1),
                C.accent, 0.5, 8)
            tag = "SNOW"
        elseif id == "Aimbot" then
            local _, stroke = UIX.crosshair(holder, 40, C.accent,
                UDim2.new(1, -56, 0, 4), 5)
            table.insert(UIX.pulses, {
                obj = stroke, prop = "Transparency",
                base = 0.55, amp = 0.18, speed = 1.4, phase = 0.6,
            })
            UIX.ring(holder, 50, C.accent2, UDim2.new(1, -61, 0, -1), 1, 0.88, 4)
            UIX.hline(holder, UDim2.new(1, -86, 0, 24), UDim2.new(0, 14, 0, 1),
                C.line, 0.45, 5)
            UIX.hline(holder, UDim2.new(1, -42, 0, 24), UDim2.new(0, 14, 0, 1),
                C.line, 0.45, 5)
            tag = "AIM / HEAD"
        elseif id == "Target" then
            UIX.avatar(holder, "T", 34, C.hurt, UDim2.new(1, -52, 0, 4), 5)
            for i = 1, 3 do
                local w = 34 - i * 5
                local bar = UIX.hline(holder, UDim2.new(1, -118, 0, 10 + i * 9),
                    UDim2.new(0, w, 0, 2), i == 1 and C.hurt or C.line,
                    i == 1 and 0.45 or 0.5, 5)
                round(bar, 1)
            end
            UIX.dot(holder, 3, C.hurt, UDim2.new(1, -38, 0, 20), 0.15, 6)
            tag = "PULL"
        elseif id == "Whitelist" then
            local ring, stroke = UIX.ring(holder, 34, C.accent,
                UDim2.new(1, -50, 0, 3), 1, 0.5, 5)
            UIX.glow(holder, 54, C.accent, UDim2.new(1, -33, 0, 20), 0.22, 4)
            local checkA = new("Frame", {
                Size = UDim2.fromOffset(10, 2), Position = UDim2.new(0.5, -7, 0.5, 3),
                Rotation = 45, BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 7,
            }, ring)
            round(checkA, 1)
            local checkB = new("Frame", {
                Size = UDim2.fromOffset(18, 2), Position = UDim2.new(0.5, -7, 0.5, 1),
                Rotation = -45, BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 7,
            }, ring)
            round(checkB, 1)
            UIX.vline(holder, UDim2.new(1, -92, 0, 14), UDim2.new(0, 1, 0, 24),
                C.line, 0.35, 5)
            tag = "TRUST"
        elseif id == "Configs" then
            UIX.fileStack(holder, 34, C.accent2, UDim2.new(1, -58, 0, 3), 5)
            for i = 1, 2 do
                UIX.hline(holder, UDim2.new(1, -112, 0, 16 + i * 9),
                    UDim2.new(0, 22 - i * 5, 0, 1), C.faint, 0.55, 5)
            end
            tag = "FILES"
        end
        local label = new("TextLabel", {
            Size = UDim2.fromOffset(92, 10), Position = UDim2.new(1, -94, 0, 42),
            BackgroundTransparency = 1, Text = tag,
            Font = Enum.Font.GothamBold, TextSize = 7, TextColor3 = C.faint,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
        }, holder)
        return holder
    end

    local tip = new("Frame", {
        Size = UDim2.fromOffset(160, 26), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.06, BorderSizePixel = 0,
        Visible = false, ZIndex = 30,
    }, layer)
    round(tip, 6)
    local tipStroke = edge(tip, C.accent, 1, 0.55)
    local tipBar = new("Frame", {
        Size = UDim2.fromOffset(2, 12), Position = UDim2.new(0, 7, 0.5, -6),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 31,
    }, tip)
    round(tipBar, 1)
    local tipLabel = new("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = C.fg, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 31,
    }, tip)
    local tipOwner = nil

    function UIX.hideTip()
        tipOwner = nil
        tip.Visible = false
    end

    function UIX.attach(gui, text)
        if not gui or not text or text == "" then return end
        track(gui.MouseEnter:Connect(function()
            if not UIX.open then return end
            tipOwner = gui
            tipLabel.Text = text
            local ok, size = pcall(function()
                return TextService:GetTextSize(text, 11, Enum.Font.Gotham, Vector2.new(400, 40))
            end)
            local w = ok and (size.X + 26) or (#text * 6 + 26)
            w = math.clamp(w, 70, 280)
            tip.Size = UDim2.fromOffset(w, 26)
            local ax = gui.AbsolutePosition.X + gui.AbsoluteSize.X / 2 - w / 2
            local ay = gui.AbsolutePosition.Y - 34
            local cam = workspace.CurrentCamera
            local vw = cam and cam.ViewportSize.X or 1280
            if ay < 30 then ay = gui.AbsolutePosition.Y + gui.AbsoluteSize.Y + 6 end
            ax = math.clamp(ax, 8, vw - w - 8)
            tip.Position = UDim2.fromOffset(ax, ay)
            tip.Visible = true
        end))
        track(gui.MouseLeave:Connect(function()
            if tipOwner == gui then UIX.hideTip() end
        end))
    end

    local function layoutToasts()
        for i, card in ipairs(UIX.toasts) do
            if card.Parent then
                tween(card, TW.med, {
                    Position = UDim2.new(0.5, 0, 0, 76 + (i - 1) * 64),
                })
            end
        end
    end

    function UIX.notify(title, body, tone)
        if not UIX.open then return end
        local color = tone == "bad" and C.hurt
            or tone == "warn" and Color3.fromRGB(226, 190, 110)
            or tone == "info" and C.accent2
            or C.accent
        while #UIX.toasts >= 3 do
            local old = table.remove(UIX.toasts, 1)
            if old and old.Parent then pcall(function() old:Destroy() end) end
        end
        local card = new("CanvasGroup", {
            Size = UDim2.fromOffset(330, 56),
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 68),
            BackgroundColor3 = C.bg, BackgroundTransparency = 0.04,
            BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 40,
        }, layer)
        round(card, 10)
        edge(card, color, 1, 0.55)
        local bar = new("Frame", {
            Size = UDim2.fromOffset(3, 34), Position = UDim2.new(0, 10, 0.5, -17),
            BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 41,
        }, card)
        round(bar, 2)
        local dot = UIX.dot(card, 6, color, UDim2.new(0, 22, 0.5, -3), 0, 42)
        new("TextLabel", {
            Size = UDim2.new(1, -50, 0, 16), Position = UDim2.new(0, 34, 0, 10),
            BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold,
            TextSize = 12, TextColor3 = C.fg, TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 42,
        }, card)
        new("TextLabel", {
            Size = UDim2.new(1, -50, 0, 14), Position = UDim2.new(0, 34, 0, 28),
            BackgroundTransparency = 1, Text = body or "", Font = Enum.Font.Gotham,
            TextSize = 10, TextColor3 = C.mut, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42,
        }, card)
        UIX.toasts[#UIX.toasts + 1] = card
        layoutToasts()
        tween(card, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            GroupTransparency = 0,
            Position = UDim2.new(0.5, 0, 0, 76 + (#UIX.toasts - 1) * 64),
        })
        task.delay(3.8, function()
            if not card.Parent then return end
            local idx
            for i, c in ipairs(UIX.toasts) do
                if c == card then idx = i break end
            end
            if idx then table.remove(UIX.toasts, idx) end
            tween(card, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                GroupTransparency = 1,
                Position = card.Position - UDim2.fromOffset(0, 10),
            })
            task.delay(0.28, function()
                if card.Parent then pcall(function() card:Destroy() end) end
            end)
            layoutToasts()
        end)
    end

    function UIX.sweepPanel()
        local panel = UIX.panel
        if not panel or UIX.sweepBusy or not UIX.open then return end
        UIX.sweepBusy = true
        local w = panel.AbsoluteSize.X
        local h = panel.AbsoluteSize.Y
        local s = UIX.sheen(panel, 150, h + 80, C.fg, 16, 0.94, 3)
        s.Position = UDim2.fromOffset(-190, -40)
        tween(s, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.fromOffset(w + 80, -40),
        })
        task.delay(0.95, function()
            if s.Parent then pcall(function() s:Destroy() end) end
            UIX.sweepBusy = false
        end)
    end

    function UIX.setOpen(v)
        UIX.open = v and true or false
        if not UIX.open then
            UIX.hideTip()
        else
            task.delay(0.18, function() UIX.sweepPanel() end)
        end
    end

    function UIX.buildAmbient(parent)
        local ambient = new("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 2,
        }, parent)
        UIX.ambient = { frame = ambient, orbs = {} }
        return ambient
    end

    function UIX.hero(parent, id)
        local meta = UIX.meta[id] or { title = string.lower(id), sub = "" }
        local row = new("Frame", {
            Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1,
            LayoutOrder = 0, ZIndex = 5,
        }, parent)
        new("Frame", {
            Size = UDim2.fromOffset(2, 16), Position = UDim2.new(0, 0, 0, 8),
            BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 6,
        }, row)
        new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 12, 0, 4),
            BackgroundTransparency = 1, Text = meta.title, Font = Enum.Font.GothamBold,
            TextSize = 20, TextColor3 = C.fg, TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)
        new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 13, 0, 28),
            BackgroundTransparency = 1, Text = meta.sub, Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = C.faint, TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)
        UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.45, 5)
        return row
    end

    function UIX.fades(content, bottomOn)
        local top = new("Frame", {
            Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 20,
        }, content)
        UIX.gradient(top, { { 0, C.bg }, { 1, C.bg } }, 90,
            { { 0, 0.25 }, { 1, 1 } })
        if bottomOn then
            local bottom = new("Frame", {
                Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16),
                BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 20,
            }, content)
            UIX.gradient(bottom, { { 0, C.bg }, { 1, C.bg } }, 90,
                { { 0, 1 }, { 1, 0.25 } })
        end
    end

    UIX.meta = {
        Main = { num = "01", title = "main", sub = "быстрый доступ · сессия · барыга" },
        Visuals = { num = "02", title = "visuals", sub = "esp · winter · combat fx" },
        Aimbot = { num = "03", title = "aimbot", sub = "наведение · упреждение · fov" },
        Target = { num = "04", title = "target", sub = "телепорт · дистанция · сторона" },
        Whitelist = { num = "05", title = "whitelist", sub = "исключения · команды · nicks" },
        Configs = { num = "06", title = "configs", sub = "профили · файлы · состояние" },
    }

    function UIX.step(now, dt)
        UIX.sweepClock = UIX.sweepClock + dt
        if UIX.sweepClock >= 8.5 then
            UIX.sweepClock = 0
            UIX.sweepPanel()
        end
        local eco = FX and FX.level == 0
        if UIX.ambient and not eco then
            for _, o in ipairs(UIX.ambient.orbs) do
                if o.obj.Parent then
                    o.obj.Position = UDim2.fromScale(
                        o.bx + math.sin(now * o.sx + o.ph) * o.ax,
                        o.by + math.cos(now * o.sy + o.ph) * o.ay
                    )
                    o.obj.Rotation = math.sin(now * 0.12 + o.ph) * 14
                end
            end
        end
        if not eco then
            for _, group in ipairs(UIX.motes) do
                for _, p in ipairs(group.items) do
                    if p.f.Parent then
                        p.y = p.y + p.sp * dt
                        p.x = p.x + p.drift * dt + math.sin(now * 0.5 + p.ph) * 0.0004
                        if p.y > 1.02 then
                            p.y = -0.02
                            p.x = math.random()
                        end
                        if p.x < -0.02 then p.x = 1.02 elseif p.x > 1.02 then p.x = -0.02 end
                        p.f.Position = UDim2.fromScale(p.x, p.y)
                        p.f.BackgroundTransparency = math.clamp(
                            p.base + math.sin(now * 1.6 + p.ph) * 0.12, 0, 1
                        )
                    end
                end
            end
        end
        for i = #UIX.pulses, 1, -1 do
            local p = UIX.pulses[i]
            if not p.obj.Parent then
                table.remove(UIX.pulses, i)
            else
                p.obj[p.prop] = p.base + math.sin(now * p.speed + p.phase) * p.amp
            end
        end
    end

    task.spawn(function()
        local acc, frames = 0, 0
        while true do
            local dt = task.wait()
            acc, frames = acc + dt, frames + 1
            if acc >= 0.5 then
                local fps = frames / acc
                local ping = 0
                pcall(function() ping = g:GetNetworkPing() * 1000 end)
                UIX.stats.fps = fps
                UIX.stats.ping = ping
                if FX.fpsLbl then
                    FX.fpsLbl.Text = tostring(math.floor(fps + 0.5)) .. " fps"
                    FX.fpsLbl.TextColor3 = fps >= 50 and C.accent
                        or (fps >= 30 and Color3.fromRGB(226, 190, 110) or C.hurt)
                end
                if FX.pingLbl then
                    FX.pingLbl.Text = ping > 0 and (tostring(math.floor(ping + 0.5)) .. " ms") or "— ms"
                    FX.pingLbl.TextColor3 = ping <= 0 and C.faint
                        or (ping <= 80 and C.accent2
                        or (ping <= 160 and Color3.fromRGB(226, 190, 110) or C.hurt))
                end
                if FX.clockLbl then
                    local elapsed = math.max(0, os.clock() - UIX.sessionStart)
                    FX.clockLbl.Text = string.format("%02d:%02d",
                        math.floor(elapsed / 60) % 100, math.floor(elapsed) % 60)
                end
                if FX.session then
                    local players = #a:GetPlayers()
                    local mods = 0
                    for _, plr in ipairs(a:GetPlayers()) do
                        if modPlayer(plr) then mods = mods + 1 end
                    end
                    if FX.session.players then
                        FX.session.players.Text = tostring(players)
                    end
                    if FX.session.mods then
                        FX.session.mods.Text = tostring(mods)
                        FX.session.mods.TextColor3 = mods > 0 and C.hurt or C.accent
                    end
                    if FX.session.fps then
                        FX.session.fps.Text = tostring(math.floor(fps + 0.5))
                    end
                    if FX.session.ping then
                        FX.session.ping.Text = ping > 0 and tostring(math.floor(ping + 0.5)) or "—"
                    end
                end
                if FX.syncQuickChips then FX.syncQuickChips() end
                if FX.syncAccess then FX.syncAccess() end
                if FX.syncAimPreview then FX.syncAimPreview() end
                if FX.syncTargetCard then FX.syncTargetCard() end
                if FX.syncQuality then FX.syncQuality() end
                acc, frames = 0, 0
            end
        end
    end)
end

local uiGui = track_gui(new("ScreenGui", {
    Name = "QuoinUI", ResetOnSpawn = false, DisplayOrder = 500,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, h))

local shade = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(3, 8, 14),
    BackgroundTransparency = 0.34, BorderSizePixel = 0, ZIndex = 1,
}, uiGui)

FX = {
    snowOn = true, frostOn = true, auroraOn = true, acc = 0, animClock = 0,
    perfTimer = 0, perfSum = 0, perfN = 0, perfWarm = 0, good = 0, tickN = 0,
}
FX.paintRingStyle = paintRingStyle
FX.gui = track_gui(new("ScreenGui", {
    Name = "QuoinWinter", ResetOnSpawn = false, DisplayOrder = 100,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, h))
FX.snow = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 1,
}, FX.gui)

FX.frost = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 2,
}, FX.gui)
do
    local frostCol = Color3.fromRGB(178, 218, 245)
    local function band(size, pos, rot, keys)
        local b = new("Frame", {
            Size = size, Position = pos, BackgroundColor3 = frostCol,
            BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 2,
        }, FX.frost)
        new("UIGradient", {
            Rotation = rot,
            Transparency = NumberSequence.new(keys),
        }, b)
    end
    band(UDim2.new(1, 0, 0, 190), UDim2.new(0, 0, 0, 0), 90, {
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.55, 0.82),
        NumberSequenceKeypoint.new(1, 1),
    })
    band(UDim2.new(1, 0, 0, 190), UDim2.new(0, 0, 1, -190), 90, {
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.45, 0.82),
        NumberSequenceKeypoint.new(1, 0.3),
    })
    band(UDim2.new(0, 190, 1, 0), UDim2.new(0, 0, 0, 0), 0, {
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.55, 0.82),
        NumberSequenceKeypoint.new(1, 1),
    })
    band(UDim2.new(0, 190, 1, 0), UDim2.new(1, -190, 0, 0), 0, {
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.45, 0.82),
        NumberSequenceKeypoint.new(1, 0.3),
    })
    for i = 1, 5 do
        local s = 2 + i % 3
        local glint = new("Frame", {
            Size = UDim2.fromOffset(s, s),
            Position = UDim2.new(0.12 + i * 0.17, 0, 0.06 + (i % 2) * 0.04, 0),
            Rotation = 45, BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3,
        }, FX.frost)
        round(glint, 1)
    end
end

local DUST = { on = true, count = 40, limit = 40, items = {}, acc = 0, step = 1 / 30 }
local function seedDust(initial)
    local px = (math.random() < 0.14) and math.random(5, 6) or math.random(2, 4)
    local x = math.random()
    local y = initial and math.random() or -0.02
    local dot = new("Frame", {
        Size = UDim2.fromOffset(px, px),
        Position = UDim2.fromScale(x, y),
        BackgroundColor3 = (math.random() < 0.3) and C.accent or Color3.fromRGB(242, 248, 255),
        BackgroundTransparency = 0.25 + math.random() * 0.35,
        BorderSizePixel = 0, ZIndex = 1,
    }, FX.snow)
    round(dot, 999)
    DUST.items[#DUST.items + 1] = {
        dot = dot, x = x, y = y,
        speed = math.random(12, 30) / 1000,
        drift = (math.random() - 0.5) * 0.008,
        sway = math.random(20, 55) / 1000,
        phase = math.random() * math.pi * 2,
    }
end
for _ = 1, DUST.count do seedDust(true) end

FX.level = 2
FX.tick = 1 / 30
FX.auroraEvery = 5
FX.auto = true
-- adaptive quality: 2 = full, 1 = light, 0 = eco
function FX.applyQuality(level)
    level = math.clamp(level or 2, 0, 2)
    FX.level = level
    local tick, dustN, snowN, auroraEvery
    if level == 2 then
        tick, dustN, snowN, auroraEvery = 1 / 30, 40, 34, 5
    elseif level == 1 then
        tick, dustN, snowN, auroraEvery = 1 / 24, 24, 20, 10
    else
        tick, dustN, snowN, auroraEvery = 1 / 18, 14, 10, 20
    end
    FX.tick = tick
    FX.auroraEvery = auroraEvery
    DUST.step = tick
    DUST.limit = math.min(dustN, DUST.count)
    for i = 1, #DUST.items do
        DUST.items[i].dot.Visible = i <= DUST.limit
    end
    local ss = FX.santaSnow
    if ss then
        ss.step = tick
        ss.limit = math.min(snowN, ss.count)
        for i = 1, #ss.items do
            ss.items[i].f.Visible = i <= ss.limit
        end
    end
    if FX.glowA and FX.glowA:IsA("GuiObject") then FX.glowA.Visible = level > 0 end
    if FX.glowB and FX.glowB:IsA("GuiObject") then FX.glowB.Visible = level > 0 end
    if FX.sheen then FX.sheen.Visible = level > 0 end
    if FX.santa and level == 0 then
        FX.santa.Rotation = 0
        FX.santa.Position = UDim2.new(0.5, 0, 0, 6)
    end
    if FX.footerSub and not PERF.on then
        FX.footerSub.Text = level == 2 and "winter air"
            or (level == 1 and "auto · 24 hz" or "auto · 18 hz")
    end
    if FX.syncQuality then FX.syncQuality() end
end

FX.setSnow = function(v)
    DUST.on = v
    FX.snow.Visible = v
    if FX.santaSnow and FX.santaSnow.layer then FX.santaSnow.layer.Visible = v end
    if FX.snowLabel then FX.snowLabel.TextColor3 = v and C.fg or C.mut end
    if FX.uiSnow then FX.uiSnow.set(v) end
    if FX.footSwitch then FX.footSwitch.set(v) end
    if UIX.preview and UIX.preview.snow then UIX.preview.snow.Visible = v end
    if FX.paintPreviewTag and FX.previewTags and FX.previewTags[1] then
        FX.paintPreviewTag(FX.previewTags[1], v)
    end
end
FX.setFrost = function(v)
    FX.frostOn = v
    FX.frost.Visible = v
    if UIX.preview and UIX.preview.frost then UIX.preview.frost.Visible = v end
    if FX.paintPreviewTag and FX.previewTags and FX.previewTags[2] then
        FX.paintPreviewTag(FX.previewTags[2], v)
    end
end
FX.setAurora = function(v)
    FX.auroraOn = v
    if FX.aurora then FX.aurora.Visible = v end
    if UIX.preview and UIX.preview.aurora then UIX.preview.aurora.Visible = v end
    if FX.paintPreviewTag and FX.previewTags and FX.previewTags[3] then
        FX.paintPreviewTag(FX.previewTags[3], v)
    end
end
FX.setPerf = function(v)
    PERF.on = v
    PERF.espStep = v and 1 / 15 or 1 / 30
    FX.auto = not v
    FX.applyQuality(v and 0 or 2)
    if FX.subLabel then FX.subLabel.Text = v and "v8 · winter · eco" or "v8 · winter" end
    if FX.footerSub then FX.footerSub.Text = v and "eco · 18 hz" or "winter air" end
end

local root = new("Frame", {
    Size = UDim2.fromOffset(M.W, M.H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10,
}, uiGui)
local scale = new("UIScale", { Scale = 1 }, root)

round(new("Frame", {
    Size = UDim2.new(1, 10, 1, 10), Position = UDim2.new(0, -5, 0, -5),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.72,
    BorderSizePixel = 0, ZIndex = 1,
}, root), M.R + 4)

local panel = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg,
    BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2,
}, root)
round(panel, M.R)
edge(panel, C.line, 1, 0.2)
FX.glowA = new("Frame", {
    Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 1,
}, panel)
FX.glowB = new("Frame", {
    Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 1,
}, panel)
FX.sheen = new("Frame", {
    Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, Visible = false, ZIndex = 1,
}, panel)
FX.aurora = new("Frame", {
    Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.965,
    BorderSizePixel = 0, ZIndex = 2,
}, panel)
UIX.panel = panel
UIX.buildAmbient(panel)
UIX.hline(panel, UDim2.new(0, 0, 0, M.HEAD), UDim2.new(1, 0, 0, 1), C.line, 0.4, 3)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, M.HEAD), BackgroundColor3 = C.bg2,
    BorderSizePixel = 0, ZIndex = 3,
}, panel)

new("Frame", {
    Size = UDim2.fromOffset(2, 16), Position = UDim2.new(0, 16, 0.5, -8),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
}, header)
local brand = new("TextLabel", {
    Size = UDim2.new(0, 320, 0, 20), Position = UDim2.new(0, 28, 0, 7),
    BackgroundTransparency = 1, Text = "КАЗАХИ БОГИ",
    Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.fg,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, header)
local subBrand = new("TextLabel", {
    Size = UDim2.new(0, 320, 0, 14), Position = UDim2.new(0, 29, 0, 29),
    BackgroundTransparency = 1, Text = "v8 · winter",
    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, header)
FX.subLabel = subBrand
local clockChip, clockLbl = UIX.badge(header, "00:00", C.faint, 62,
    UDim2.new(0, 376, 0, 16), 5)
local fpsChip, fpsLbl = UIX.badge(header, "— fps", C.mut, 60,
    UDim2.new(0, 442, 0, 16), 5)
local pingChip, pingLbl = UIX.badge(header, "— ms", C.mut, 62,
    UDim2.new(0, 506, 0, 16), 5)
FX.clockLbl, FX.fpsLbl, FX.pingLbl = clockLbl, fpsLbl, pingLbl
UIX.attach(clockChip, "время сессии")
UIX.attach(fpsChip, "кадры в секунду")
UIX.attach(pingChip, "сетевой пинг")
local close = new("TextButton", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -42, 0.5, -14),
    BackgroundColor3 = C.row, BackgroundTransparency = 1, Text = "×",
    Font = Enum.Font.Gotham, TextSize = 18, TextColor3 = C.mut,
    AutoButtonColor = false, ZIndex = 5,
}, header)
round(close, 8)
UIX.press(close, C.hurt)
UIX.attach(close, "закрыть · insert")
track(close.MouseEnter:Connect(function()
    tween(close, TW.fast, { BackgroundTransparency = 0.35, TextColor3 = C.fg })
end))
track(close.MouseLeave:Connect(function()
    tween(close, TW.fast, { BackgroundTransparency = 1, TextColor3 = C.mut })
end))

local side = new("Frame", {
    Size = UDim2.new(0, M.SIDE, 1, -M.HEAD), Position = UDim2.new(0, 0, 0, M.HEAD),
    BackgroundColor3 = C.bg2, BackgroundTransparency = 0,
    BorderSizePixel = 0, ZIndex = 3,
}, panel)
new("TextLabel", {
    Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 13, 0, 10),
    BackgroundTransparency = 1, Text = "РАЗДЕЛЫ",
    Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, side)
new("TextLabel", {
    Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 13, 1, -30),
    BackgroundTransparency = 1, Text = "v8 · winter",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, side)

local nav = new("Frame", {
    Size = UDim2.new(1, -20, 1, -110), Position = UDim2.new(0, 10, 0, 26),
    BackgroundTransparency = 1, ZIndex = 4,
}, side)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, nav)

local tabs, pages, current = {}, {}, nil
local selectPage

local function addTab(id, label, order)
    if id == "Configs" then
        local sep = new("Frame", {
            Size = UDim2.new(1, -20, 0, 1), Position = UDim2.new(0, 10, 0, 0),
            BackgroundColor3 = C.line, BackgroundTransparency = 0.6,
            BorderSizePixel = 0, LayoutOrder = order - 0.5, ZIndex = 4,
        }, nav)
    end
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.row,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, ZIndex = 5,
    }, nav)
    round(b, 6)
    local st = edge(b, C.line, 1, 1)
    local dot = new("Frame", {
        Size = UDim2.fromOffset(2, 16), Position = UDim2.new(0, 5, 0.5, -8),
        BackgroundColor3 = C.accent, BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 6,
    }, b)
    round(dot, 1)
    local t = new("TextLabel", {
        Size = UDim2.new(1, -18, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.mut,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, b)
    local meta = UIX.meta[id]
    UIX.attach(b, meta and meta.sub or label)
    tabs[id] = {
        button = b, dot = dot, text = t, stroke = st,
    }
    track(b.MouseEnter:Connect(function()
        if current ~= id then
            tween(t, TW.fast, { TextColor3 = C.fg })
            tween(b, TW.fast, { BackgroundTransparency = 0.7 })
        end
    end))
    track(b.MouseLeave:Connect(function()
        if current ~= id then
            tween(t, TW.fast, { TextColor3 = C.mut })
            tween(b, TW.fast, { BackgroundTransparency = 1 })
        end
    end))
    track(b.MouseButton1Click:Connect(function() selectPage(id) end))
end

local function buildSwitch(parent, initial, accent, changed)
    accent = accent or C.accent
    local bg = new("Frame", {
        Size = UDim2.fromOffset(34, 18),
        BackgroundColor3 = initial and accent or C.line,
        BackgroundTransparency = initial and 0 or 0.35,
        BorderSizePixel = 0, ZIndex = 6,
    }, parent)
    round(bg, 9)
    local grad = UIX.gradient(bg,
        { { 0, initial and accent or C.line }, { 1, initial and C.accent2 or C.row } },
        0, { { 0, initial and 0.1 or 0.5 }, { 1, initial and 0.55 or 0.8 } })
    local st = edge(bg, initial and accent or C.line, 1, initial and 0.3 or 0.62)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = initial and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = initial and C.bg or C.mut,
        BorderSizePixel = 0, ZIndex = 7,
    }, bg)
    round(knob, 7)
    local knobDot = UIX.dot(knob, 3, initial and C.accent or C.bg,
        UDim2.new(0.5, -1.5, 0.5, -1.5), 0.25, 8)
    local hit = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9,
    }, bg)
    UIX.press(hit, accent)
    local state = initial
    local function paint(v, anim)
        state = v
        local pos = v and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        grad.Color = ColorSequence.new(
            v and accent or C.line,
            v and C.accent2 or C.row
        )
        if anim then
            tween(bg, TW.fast, {
                BackgroundColor3 = v and accent or C.line,
                BackgroundTransparency = v and 0 or 0.35,
            })
            tween(st, TW.fast, {
                Color = v and accent or C.line,
                Transparency = v and 0.3 or 0.62,
            })
            tween(knob, TW.fast, {
                Position = pos,
                BackgroundColor3 = v and C.bg or C.mut,
            })
        else
            bg.BackgroundColor3 = v and accent or C.line
            bg.BackgroundTransparency = v and 0 or 0.35
            st.Color = v and accent or C.line
            st.Transparency = v and 0.3 or 0.62
            knob.Position = pos
            knob.BackgroundColor3 = v and C.bg or C.mut
        end
        knobDot.BackgroundColor3 = v and C.accent or C.bg
    end
    track(hit.MouseButton1Click:Connect(function()
        paint(not state, true)
        if changed then changed(state) end
    end))
    return {
        set = function(v) paint(v, true) end,
        get = function() return state end,
        bg = bg,
        knob = knob,
        stroke = st,
    }
end

local foot = new("Frame", {
    Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 1, -52),
    BackgroundColor3 = C.row, BackgroundTransparency = 0.55,
    BorderSizePixel = 0, ZIndex = 4,
}, side)
round(foot, 7)
local footLbl = new("TextLabel", {
    Size = UDim2.new(1, -62, 0, 15), Position = UDim2.new(0, 12, 0, 6),
    BackgroundTransparency = 1, Text = "снег",
    Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.fg,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
}, foot)
FX.snowLabel = footLbl
FX.footerSub = new("TextLabel", {
    Size = UDim2.new(1, -62, 0, 12), Position = UDim2.new(0, 12, 0, 22),
    BackgroundTransparency = 1, Text = "частицы",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
}, foot)
FX.footSwitch = buildSwitch(foot, DUST.on, C.accent, function(v)
    FX.setSnow(v)
end)
FX.footSwitch.bg.Position = UDim2.new(1, -46, 0.5, -9)
UIX.attach(footLbl, "частицы снега на экране")
UIX.attach(FX.footerSub, "качество зимних эффектов")

local content = new("Frame", {
    Size = UDim2.new(1, -M.SIDE, 1, -M.HEAD), Position = UDim2.new(0, M.SIDE, 0, M.HEAD),
    BackgroundTransparency = 1, ZIndex = 3,
}, panel)
local contentFoot = new("Frame", {
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 1, -34),
    BackgroundTransparency = 1, ZIndex = 8,
}, content)
UIX.hline(contentFoot, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 1), C.line, 0.55, 8)
local pageLbl = new("TextLabel", {
    Size = UDim2.new(0.55, -8, 0, 14), Position = UDim2.new(0, 0, 0, 7),
    BackgroundTransparency = 1, Text = "раздел · main",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 9,
}, contentFoot)
FX.pageLbl = pageLbl
local hintPill, hintLbl = UIX.pill(contentFoot, "insert · скрыть", C.faint, 96, 16,
    UDim2.new(1, -96, 0, 4), 9)
UIX.attach(hintPill, "меню открывается и закрывается клавишей insert")

local order = 0
local function nextOrder()
    order = order + 1
    return order
end

local function page(id)
    if pages[id] then return pages[id] end
    local sc = new("ScrollingFrame", {
        Size = UDim2.new(1, -20, 1, -48), Position = UDim2.new(0, 10, 0, 8),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.faint,
        ScrollBarImageTransparency = 0.3,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false, ClipsDescendants = true, ZIndex = 4,
    }, content)
    new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
    pad(sc, 2)
    pages[id] = sc
    UIX.hero(sc, id)
    return sc
end

selectPage = function(id)
    if current == id then return end
    if not pages[id] then page(id) end
    for pid, pg in pairs(pages) do pg.Visible = (pid == id) end
    local p = pages[id]
    p.CanvasPosition = Vector2.zero
    p.Position = UDim2.new(0, 10, 0, 8)
    current = id
    if FX.pageLbl then
        FX.pageLbl.Text = "раздел · " .. string.lower(id)
    end
    for tid, tab in pairs(tabs) do
        local on = tid == id
        tween(tab.button, TW.fast, { BackgroundTransparency = on and 0.7 or 1 })
        tween(tab.text, TW.fast, { TextColor3 = on and C.fg or C.mut })
        tween(tab.dot, TW.fast, {
            BackgroundColor3 = C.accent,
            BackgroundTransparency = on and 0 or 1,
        })
        tween(tab.stroke, TW.fast, { Transparency = 1 })
    end
end

local function addSection(parent, text)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    new("TextLabel", {
        Size = UDim2.new(1, -16, 0, 15), Position = UDim2.new(0, 2, 0, 6),
        BackgroundTransparency = 1, Text = string.upper(text),
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.55, 5)
end

local function addToggle(parent, label, sub, get, set, accent)
    accent = accent or C.accent
    local h = sub and 44 or 32
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.row,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -70, 0, sub and 17 or h),
        Position = UDim2.new(0, 2, 0, sub and 3 or 0),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    if sub then
        new("TextLabel", {
            Size = UDim2.new(1, -70, 0, 14), Position = UDim2.new(0, 2, 0, 21),
            BackgroundTransparency = 1, Text = sub, Font = Enum.Font.Gotham,
            TextSize = 10, TextColor3 = C.faint,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
        }, row)
    end
    local sw = buildSwitch(row, get(), accent, set)
    sw.bg.Position = UDim2.new(1, -46, 0.5, -9)
    UIX.attach(row, sub and (label .. " · " .. sub) or label)
    UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.65, 4)
    track(row.MouseEnter:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 0.86 })
    end))
    track(row.MouseLeave:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 1 })
    end))
    local function refresh()
        sw.set(get())
    end
    bindUI(refresh)
    return sw, refresh
end

local function addSlider(parent, label, min, max, get, set, dec)
    dec = dec or 0
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = C.row,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 16), Position = UDim2.new(0, 2, 0, 2),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    local valBox = new("Frame", {
        Size = UDim2.fromOffset(64, 18), Position = UDim2.new(1, -64, 0, 2),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0, ZIndex = 6,
    }, row)
    round(valBox, 4)
    edge(valBox, C.line, 1, 0.4)
    local val = new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = tostring(get()), Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = C.mut, ZIndex = 7,
    }, valBox)
    local trackBar = new("Frame", {
        Size = UDim2.new(1, -4, 0, 3), Position = UDim2.new(0, 2, 0, 33),
        BackgroundColor3 = C.line, BorderSizePixel = 0, ZIndex = 6,
    }, row)
    round(trackBar, 2)
    local rel = math.clamp((get() - min) / math.max(1, max - min), 0, 1)
    local fill = new("Frame", {
        Size = UDim2.new(rel, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 7,
    }, trackBar)
    round(fill, 2)
    local knobRing = new("Frame", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(rel, 0, 0.5, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 8,
    }, trackBar)
    round(knobRing, 8)
    local knobRingStroke = edge(knobRing, C.accent, 1, 0.5)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(rel, 0, 0.5, 0), BackgroundColor3 = C.fg,
        BorderSizePixel = 0, ZIndex = 9,
    }, trackBar)
    round(knob, 4)
    local function place(r)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, 0, 0.5, 0)
        knobRing.Position = UDim2.new(r, 0, 0.5, 0)
    end
    local drag = false
    local function apply(x, commit)
        local r = math.clamp((x - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
        local v = min + (max - min) * r
        if dec == 0 then
            v = math.floor(v + 0.5)
        else
            v = math.floor(v * 10 ^ dec + 0.5) / (10 ^ dec)
        end
        place(r)
        val.Text = tostring(v)
        if commit then set(v) end
    end
    local hit = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, 25),
        BackgroundTransparency = 1, Text = "", ZIndex = 10,
    }, row)
    track(hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
            apply(inp.Position.X, true)
            tween(knob, TW.fast, { Size = UDim2.fromOffset(8, 8) })
            tween(knobRing, TW.fast, { Size = UDim2.fromOffset(18, 18) })
            tween(knobRingStroke, TW.fast, { Transparency = 0.2 })
        end
    end))
    track(c.InputChanged:Connect(function(inp)
        if drag and inp.UserInputType == Enum.UserInputType.MouseMovement then
            apply(inp.Position.X, true)
        end
    end))
    track(c.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 and drag then
            drag = false
            tween(knob, TW.fast, { Size = UDim2.fromOffset(6, 6) })
            tween(knobRing, TW.fast, { Size = UDim2.fromOffset(14, 14) })
        end
    end))
    UIX.attach(row, label .. " · от " .. tostring(min) .. " до " .. tostring(max))
    UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.65, 4)
    track(row.MouseEnter:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 0.86 })
        tween(knobRingStroke, TW.fast, { Transparency = 0.2 })
    end))
    track(row.MouseLeave:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 1 })
        if not drag then
            tween(knobRingStroke, TW.fast, { Transparency = 0.5 })
        end
    end))
    local function refresh()
        local cur = math.clamp(get(), min, max)
        local r = math.clamp((cur - min) / math.max(1, max - min), 0, 1)
        place(r)
        val.Text = tostring(cur)
    end
    bindUI(refresh)
    return refresh
end

local function addCycle(parent, label, opts, get, set)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.row,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -170, 1, 0), Position = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    local b = new("TextButton", {
        Size = UDim2.new(0, 146, 0, 22), Position = UDim2.new(1, -146, 0.5, -11),
        BackgroundColor3 = C.bg2, Text = tostring(get()) .. "  ›",
        Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = C.mut, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 6,
    }, row)
    round(b, 4)
    local st = edge(b, C.line, 1, 0.5)
    UIX.attach(b, label .. " · " .. tostring(#opts) .. " вариантов")
    local function cycle(dir)
        local idx = 1
        for i, o in ipairs(opts) do
            if o == get() then idx = i end
        end
        idx = ((idx - 1 + dir) % #opts) + 1
        set(opts[idx])
        b.Text = tostring(opts[idx]) .. "  ›"
    end
    track(b.MouseButton1Click:Connect(function() cycle(1) end))
    track(b.MouseButton2Click:Connect(function() cycle(-1) end))
    track(b.MouseEnter:Connect(function()
        tween(b, TW.fast, { TextColor3 = C.fg })
        tween(st, TW.fast, { Transparency = 0.2 })
    end))
    track(b.MouseLeave:Connect(function()
        tween(b, TW.fast, { TextColor3 = C.mut })
        tween(st, TW.fast, { Transparency = 0.5 })
    end))
    track(row.MouseEnter:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 0.86 })
    end))
    track(row.MouseLeave:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 1 })
    end))
    UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.65, 4)
    local function refresh()
        b.Text = tostring(get()) .. "  ›"
    end
    bindUI(refresh)
    return refresh
end

local capturing = false
local function addKeybind(parent, label, get, set)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.row,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    local b = new("TextButton", {
        Size = UDim2.new(0, 126, 0, 22), Position = UDim2.new(1, -126, 0.5, -11),
        BackgroundColor3 = C.bg2, Text = get().Name, Font = Enum.Font.Gotham,
        TextSize = 10, TextColor3 = C.mut, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 6,
    }, row)
    round(b, 4)
    local st = edge(b, C.line, 1, 0.5)
    UIX.attach(b, "нажми и введи клавишу · esc отменяет")
    local listening = false
    track(b.MouseEnter:Connect(function()
        if not listening then
            tween(b, TW.fast, { TextColor3 = C.fg })
            tween(st, TW.fast, { Transparency = 0.2 })
        end
    end))
    track(b.MouseLeave:Connect(function()
        if not listening then
            tween(b, TW.fast, { TextColor3 = C.mut })
            tween(st, TW.fast, { Transparency = 0.5 })
        end
    end))
    track(b.MouseButton1Click:Connect(function()
        listening = true
        capturing = true
        b.Text = "нажми..."
        b.TextColor3 = C.accent
        st.Transparency = 0.1
    end))
    track(c.InputBegan:Connect(function(inp, gp)
        if not listening or gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        listening = false
        capturing = false
        if inp.KeyCode == Enum.KeyCode.Escape then
            b.Text = get().Name
        else
            set(inp.KeyCode)
            b.Text = inp.KeyCode.Name
        end
        b.TextColor3 = C.mut
        st.Transparency = 0.5
    end))
    track(row.MouseEnter:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 0.86 })
    end))
    track(row.MouseLeave:Connect(function()
        tween(row, TW.fast, { BackgroundTransparency = 1 })
    end))
    UIX.hline(row, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1), C.line, 0.65, 4)
    local function refresh()
        local key = get()
        if key then b.Text = key.Name end
    end
    bindUI(refresh)
    return refresh
end

local function addText(parent, label, initial, placeholder, changed)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -60, 0, 14), Position = UDim2.new(0, 2, 0, 2),
        BackgroundTransparency = 1, Text = label, Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.mut,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    local count = new("TextLabel", {
        Size = UDim2.fromOffset(40, 14), Position = UDim2.new(1, -42, 0, 2),
        BackgroundTransparency = 1, Text = "0", Font = Enum.Font.Gotham,
        TextSize = 9, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6,
    }, row)
    local box = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 0, 22),
        BackgroundColor3 = C.bg2, BackgroundTransparency = 0,
        BorderSizePixel = 0, Text = initial or "",
        PlaceholderText = placeholder or "", Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.fg, PlaceholderColor3 = C.faint,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, row)
    round(box, 5)
    local st = edge(box, C.line, 1, 0.4)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 24),
    }, box)
    local clear = new("TextButton", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -22, 0.5, -9),
        BackgroundTransparency = 1, Text = "×", Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.faint, BorderSizePixel = 0,
        AutoButtonColor = false, Visible = false, ZIndex = 8,
    }, box)
    UIX.attach(row, label)
    local function sync()
        count.Text = tostring(#box.Text)
        clear.Visible = #box.Text > 0
        if changed then changed(box.Text) end
    end
    track(box:GetPropertyChangedSignal("Text"):Connect(sync))
    track(box.Focused:Connect(function()
        tween(st, TW.fast, { Transparency = 0.15 })
    end))
    track(box.FocusLost:Connect(function()
        tween(st, TW.fast, { Transparency = 0.4 })
    end))
    track(clear.MouseEnter:Connect(function()
        tween(clear, TW.fast, { TextColor3 = C.fg })
    end))
    track(clear.MouseLeave:Connect(function()
        tween(clear, TW.fast, { TextColor3 = C.faint })
    end))
    track(clear.MouseButton1Click:Connect(function()
        box.Text = ""
        box:CaptureFocus()
    end))
    local function refresh(text)
        text = text or ""
        if box.Text ~= text then box.Text = text end
        count.Text = tostring(#box.Text)
        clear.Visible = #box.Text > 0
    end
    count.Text = tostring(#(initial or ""))
    clear.Visible = #(initial or "") > 0
    return box, refresh
end

local function addAction(parent, label, cb, danger, primary)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    local base = primary and C.accent or C.bg2
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 0, 5),
        BackgroundColor3 = base, BackgroundTransparency = 0,
        Text = label, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = primary and C.bg or (danger and C.hurt or C.fg),
        BorderSizePixel = 0, AutoButtonColor = false,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, row)
    round(b, 5)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    }, b)
    local st = edge(b, primary and C.accent or (danger and C.hurt or C.line), 1,
        primary and 0.2 or (danger and 0.5 or 0.35))
    UIX.attach(b, label)
    track(b.MouseEnter:Connect(function()
        if primary then
            tween(b, TW.fast, { BackgroundColor3 = C.accent2 })
        elseif danger then
            tween(b, TW.fast, { BackgroundColor3 = C.row })
            tween(st, TW.fast, { Transparency = 0.25 })
        else
            tween(b, TW.fast, { BackgroundColor3 = C.row })
            tween(st, TW.fast, { Transparency = 0.2 })
        end
    end))
    track(b.MouseLeave:Connect(function()
        tween(b, TW.fast, { BackgroundColor3 = base })
        tween(st, TW.fast, {
            Transparency = primary and 0.2 or (danger and 0.5 or 0.35),
        })
    end))
    track(b.MouseButton1Click:Connect(cb))
    return b
end

local function addSegmented(parent, options, get, set)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.bg2,
        BackgroundTransparency = 0, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    round(row, 6)
    edge(row, C.line, 1, 0.5)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3),
        PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
    }, row)
    local n = #options
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 3),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)
    local segs = {}
    local activeId = get()
    local function paint(id, anim)
        activeId = id
        for sid, s in pairs(segs) do
            local on = sid == id
            if anim then
                tween(s.btn, TW.fast, {
                    BackgroundTransparency = on and 0 or 1,
                })
                tween(s.text, TW.fast, {
                    TextColor3 = on and C.bg or C.mut,
                })
            else
                s.btn.BackgroundTransparency = on and 0 or 1
                s.text.TextColor3 = on and C.bg or C.mut
            end
        end
    end
    for i, opt in ipairs(options) do
        local b = new("TextButton", {
            Size = UDim2.new(1 / n, -(3 + 3 / n), 1, 0),
            BackgroundColor3 = C.accent, BackgroundTransparency = 1,
            Text = "", BorderSizePixel = 0, AutoButtonColor = false,
            LayoutOrder = i, ZIndex = 6,
        }, row)
        round(b, 4)
        local t = new("TextLabel", {
            Size = UDim2.new(1, -8, 1, 0), Position = UDim2.new(0, 4, 0, 0),
            BackgroundTransparency = 1, Text = opt.short,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextColor3 = C.mut, TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        }, b)
        segs[opt.id] = { btn = b, text = t }
        UIX.attach(b, opt.full or opt.short)
        track(b.MouseEnter:Connect(function()
            if activeId ~= opt.id then
                tween(t, TW.fast, { TextColor3 = C.fg })
            end
        end))
        track(b.MouseLeave:Connect(function()
            if activeId ~= opt.id then
                tween(t, TW.fast, { TextColor3 = C.mut })
            end
        end))
        track(b.MouseButton1Click:Connect(function()
            if activeId == opt.id then return end
            set(opt.id)
            paint(opt.id, true)
        end))
    end
    paint(get(), false)
    local function refresh()
        paint(get(), false)
    end
    bindUI(refresh)
    return paint
end

local function addCard(parent, title, sub, height)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.bg2,
        BackgroundTransparency = 0, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, parent)
    round(card, 7)
    edge(card, C.line, 1, 0.45)
    local titleLbl = new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 17), Position = UDim2.new(0, 12, 0, 7),
        BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 13), Position = UDim2.new(0, 12, 0, 24),
        BackgroundTransparency = 1, Text = sub, Font = Enum.Font.Gotham,
        TextSize = 10, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, card)
    local body = new("Frame", {
        Size = UDim2.new(1, -16, 1, -48), Position = UDim2.new(0, 8, 0, 44),
        BackgroundTransparency = 1, ZIndex = 6,
    }, card)
    new("UIListLayout", {
        Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)
    return card, body
end

-- ===== DEALER: тп → патроны → тп назад =====
local buyAmmoBusy = false
local ammoPick, ammoPickAt = nil, 0
local dealerCache, dealerCacheAt = {}, 0
local DEALER_PING_MS = 145

local AMMO = {
    pick = "makarov",
    status = "выбери патроны и жми купить",
    cachedKind = nil,
    lastKind = nil,
    fallback = false,
    kinds = {
        {
            id = "makarov", short = "Макаров", full = "Патроны к Макарову",
            needles = {"Макаров", "макаров", "МАКАРОВ", "Makarov", "makarov", "MAKAROV"},
        },
        {
            id = "obrez", short = "Обрез", full = "Патроны к обрезу",
            needles = {"Обрез", "обрез", "ОБРЕЗ", "Obrez", "obrez", "OBREZ"},
        },
        {
            id = "aks", short = "АКС", full = "Патроны к АКСу",
            needles = {"АКС", "Акс", "акс", "AKS", "Aks", "aks"},
        },
        {
            id = "nagan", short = "Наган", full = "Патроны для нагана",
            needles = {
                "Наган", "наган", "НАГАН",
                "Nagan", "nagan", "NAGAN",
                "Nagant", "nagant", "NAGANT",
            },
        },
    },
}

local function setAmmoStatus(text, tone)
    AMMO.status = text
    if not AMMO.lbl then return end
    AMMO.lbl.Text = text
    AMMO.lbl.TextColor3 = tone == "good" and C.accent
        or tone == "bad" and C.hurt
        or tone == "warn" and Color3.fromRGB(226, 190, 110)
        or C.mut
end

local function ammoKind()
    for _, kind in ipairs(AMMO.kinds) do
        if kind.id == AMMO.pick then return kind end
    end
    return AMMO.kinds[1]
end

local function dealerRemote()
    local kazan = e:FindFirstChild("Kazan") or e:WaitForChild("Kazan", 5)
    if not kazan then return nil end
    local remotes = kazan:FindFirstChild("Remotes") or kazan:WaitForChild("Remotes", 5)
    if not remotes then return nil end
    local remote = remotes:FindFirstChild("Dealer") or remotes:WaitForChild("Dealer", 5)
    if remote and remote:IsA("RemoteFunction") then
        return remote
    end
end

local function dealerPosition(prompt)
    local parent = prompt.Parent
    local model = parent and (parent:IsA("Model") and parent or parent:FindFirstAncestorOfClass("Model"))
    local hrp = model and model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then return hrp.Position end
    if parent and parent:IsA("Attachment") then return parent.WorldPosition end
    if parent and parent:IsA("BasePart") then return parent.Position end
    if model and model:IsA("Model") then return model:GetPivot().Position end
end

local function dealerList()
    if os.clock() - dealerCacheAt < 10 and #dealerCache > 0 then
        return dealerCache
    end
    local out = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj:GetAttribute("Dealer") then
            local pos = dealerPosition(obj)
            if pos then
                out[#out + 1] = { pos = pos }
            end
        end
    end
    dealerCache, dealerCacheAt = out, os.clock()
    return out
end

local function nearestDealer(from)
    local best, bestDist = nil, math.huge
    for _, d in ipairs(dealerList()) do
        local dist = (d.pos - from).Magnitude
        if dist < bestDist then
            best, bestDist = d.pos, dist
        end
    end
    return best, bestDist
end

local function fetchAmmo(remote)
    local kind = ammoKind()
    if ammoPick and AMMO.cachedKind == kind.id and os.clock() - ammoPickAt < 20 then
        return ammoPick, AMMO.fallback
    end
    local ok, list = pcall(function()
        return remote:InvokeServer("List")
    end)
    if not ok or type(list) ~= "table" then
        return nil
    end
    local function ammoText(item)
        local out = {}
        for _, key in ipairs({"Item", "Name", "Title", "Label", "Display", "Text", "Id", "ID"}) do
            local v = item[key]
            if type(v) == "string" then out[#out + 1] = v end
        end
        return table.concat(out, " ")
    end
    local function ammoMatch(item)
        local text = ammoText(item)
        for _, needle in ipairs(kind.needles) do
            if string.find(text, needle, 1, true) then return true end
        end
        return false
    end
    local ammo = {}
    for _, item in ipairs(list) do
        if type(item) == "table" and item.Item then
            local section = string.lower(tostring(item.Section or "weapons"))
            if section == "ammo" or section == "ammunition" then
                ammo[#ammo + 1] = item
            end
        end
    end
    if #ammo == 0 then return nil end
    local chosen, fallback, bestPrice
    for _, item in ipairs(ammo) do
        if ammoMatch(item) then
            local price = tonumber(item.Price) or math.huge
            if not chosen or price < bestPrice then
                chosen, bestPrice = item, price
            end
        end
    end
    if not chosen then
        fallback = true
        table.sort(ammo, function(a1, a2)
            return (tonumber(a1.Price) or math.huge) < (tonumber(a2.Price) or math.huge)
        end)
        chosen = ammo[1]
    end
    ammoPick, ammoPickAt = chosen, os.clock()
    AMMO.cachedKind, AMMO.lastKind = kind.id, kind.id
    AMMO.fallback = fallback and true or false
    return chosen, AMMO.fallback
end

local function pingWait()
    local ms = math.clamp(DEALER_PING_MS, 20, 500)
    return ms / 2000 + 0.1
end

local function buyAmmo()
    if buyAmmoBusy then
        setAmmoStatus("уже покупаю · подожди", "warn")
        return
    end
    local kind = ammoKind()
    local remote = dealerRemote()
    if not remote then
        setAmmoStatus("дилер не найден", "bad")
        warn("[Kazakh] Dealer не найден")
        return
    end
    local char = g.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        setAmmoStatus("персонаж не готов", "bad")
        return
    end

    buyAmmoBusy = true
    setAmmoStatus("ищу барыгу · " .. kind.short, nil)
    local pick, fellBack = fetchAmmo(remote)
    if not pick then
        buyAmmoBusy = false
        setAmmoStatus("патроны не найдены в списке", "bad")
        return
    end

    char = g.Character
    hrp = char and char:FindFirstChild("HumanoidRootPart")
    hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        buyAmmoBusy = false
        setAmmoStatus("персонаж сменился", "bad")
        return
    end
    local dpos = nearestDealer(hrp.Position)
    if not dpos then
        buyAmmoBusy = false
        setAmmoStatus("барыга не найден", "bad")
        warn("[Kazakh] барыга не найден")
        return
    end

    local origin = hrp.CFrame
    local vel, ang = hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity
    local moved, restored = false, false

    local function back()
        if moved and not restored then
            restored = true
            if hrp.Parent and g.Character == char then
                hrp.CFrame = origin
                hrp.AssemblyLinearVelocity = vel
                hrp.AssemblyAngularVelocity = ang
            end
        end
    end

    local ok, res = pcall(function()
        local delta = origin.Position - dpos
        delta = Vector3.new(delta.X, 0, delta.Z)
        if delta.Magnitude < 0.5 then
            delta = Vector3.new(0, 0, 1)
        else
            delta = delta.Unit
        end
        local spot = Vector3.new(dpos.X + delta.X * 4, dpos.Y, dpos.Z + delta.Z * 4)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.lookAt(spot, Vector3.new(dpos.X, dpos.Y, dpos.Z))
        moved = true
        local lead = pingWait()
        print(string.format("[Kazakh] пинг %d мс: Buy +%.0f мс, назад +%.0f мс",
            math.floor(DEALER_PING_MS + 0.5), lead * 1000, (lead + 0.02) * 1000))
        task.wait(lead)

        if not hrp.Parent or g.Character ~= char or hum.Health <= 0 then
            error("character changed")
        end
        if not pick then
            pick, fellBack = fetchAmmo(remote)
        end
        if not pick then
            error("no ammo")
        end
        if fellBack then
            setAmmoStatus("нет в продаже · беру дешёвые", "warn")
        else
            setAmmoStatus("покупаю · " .. kind.full, nil)
        end

        task.spawn(function()
            local okBuy, bres, bmsg = pcall(function()
                return remote:InvokeServer("Buy", pick.Item)
            end)
            buyAmmoBusy = false
            if not okBuy then
                ammoPick = nil
                AMMO.cachedKind = nil
                setAmmoStatus("покупка не прошла", "bad")
                warn("[Kazakh] покупка не прошла:", bres)
                return
            end
            local answer = (type(bres) == "string" and bres ~= "" and bres)
                or (type(bmsg) == "string" and bmsg ~= "" and bmsg)
            if answer then
                ammoPick = nil
                AMMO.cachedKind = nil
                setAmmoStatus("ответ: " .. answer, "warn")
                print("[Kazakh] барыга:", answer)
            elseif bres == false then
                ammoPick = nil
                AMMO.cachedKind = nil
                setAmmoStatus("барыга отказал", "bad")
                print("[Kazakh] барыга отказал")
            else
                setAmmoStatus("куплено · " .. (fellBack and "дешёвые" or kind.short), "good")
                print("[Kazakh] патроны куплены")
            end
        end)

        task.wait(0.02)
        back()
    end)

    back()

    if not ok then
        buyAmmoBusy = false
        ammoPick = nil
        AMMO.cachedKind = nil
        setAmmoStatus("покупка не прошла", "bad")
        warn("[Kazakh] покупка не прошла:", res)
        return
    end
    task.delay(2, function()
        buyAmmoBusy = false
    end)
end

local function fullUnload()
    if a95 then pcall(a95) end
    for plr in pairs(a129) do a133(plr) end
    for plr in pairs(a160) do a161(plr) end
    unload()
end

local isOpen = true
FX.openSeq = 0
local function setOpen(v)
    v = v and true or false
    isOpen = v
    UIX.setOpen(v)
    FX.openSeq = FX.openSeq + 1
    local seq = FX.openSeq
    if v then
        uiGui.Enabled = true
        FX.gui.Enabled = true
        root.Visible = true
        FX.acc = 0
        FX.animClock = 0
        FX.perfWarm = 0.8
        FX.perfTimer, FX.perfSum, FX.perfN, FX.good = 0, 0, 0, 0
        shade.BackgroundTransparency = 1
        tween(shade, TW.med, { BackgroundTransparency = 0.34 })
        scale.Scale = 0.93
        tween(scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
        if FX.santa then
            FX.santa.Rotation = 0
        end
        if current and pages[current] then
            local p = pages[current]
            p.Position = UDim2.new(0, 26, 0, 8)
            tween(p, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 10, 0, 8),
            })
        end
    else
        FX.gui.Enabled = false
        tween(scale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.93 })
        tween(shade, TW.fast, { BackgroundTransparency = 1 })
        task.delay(0.2, function()
            if FX.openSeq ~= seq or isOpen then return end
            root.Visible = false
            uiGui.Enabled = false
            FX.gui.Enabled = false
            scale.Scale = 1
        end)
    end
end

track(close.MouseButton1Click:Connect(function() setOpen(false) end))

FX.buildSanta = function()
    local cam = workspace.CurrentCamera
    local sh = cam and cam.ViewportSize.Y or 1080
    local k = math.clamp((((sh - M.H) / 2) + 2) / 352, 0.28, 1)
    local red = Color3.fromRGB(214, 44, 58)
    local redSoft = Color3.fromRGB(238, 68, 80)
    local redDeep = Color3.fromRGB(156, 24, 40)
    local fur = Color3.fromRGB(252, 250, 246)
    local furShade = Color3.fromRGB(228, 222, 212)
    local skin = Color3.fromRGB(249, 203, 177)
    local skinDeep = Color3.fromRGB(240, 176, 151)
    local blush = Color3.fromRGB(242, 148, 133)
    local noseCol = Color3.fromRGB(238, 118, 103)
    local dark = Color3.fromRGB(40, 30, 34)
    local mouthCol = Color3.fromRGB(126, 30, 44)
    local tongueCol = Color3.fromRGB(193, 82, 91)
    local beltCol = Color3.fromRGB(61, 34, 42)
    local gold = Color3.fromRGB(245, 195, 103)
    local rig = new("Frame", {
        Size = UDim2.fromOffset(300, 2), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 40,
    }, root)
    local function part(w, h, dx, dy, col, r, z)
        local f = new("Frame", {
            Size = UDim2.fromOffset(w * k, h * k), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, dx * k, 0, dy * k), BackgroundColor3 = col,
            BorderSizePixel = 0, ZIndex = z,
        }, rig)
        round(f, math.max(1, (r or 3) * k))
        return f
    end
    local function grad(f, a, b)
        new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = 90 }, f)
    end
    local function wisp(w, h, dx, dy, rot, alpha, z)
        local f = part(w, h, dx, dy, furShade, 1, z or 47)
        f.Rotation = rot or 0
        f.BackgroundTransparency = alpha or 0.32
        return f
    end

    local body = part(240, 118, 0, -54, red, 60, 41)
    grad(body, redSoft, redDeep)
    edge(body, redDeep, 1, 0.5)
    local armL = part(64, 94, -110, -56, red, 32, 41)
    local armR = part(64, 94, 110, -56, red, 32, 41)
    grad(armL, redSoft, redDeep)
    grad(armR, redSoft, redDeep)
    part(246, 18, 0, -4, beltCol, 5, 42)
    part(36, 26, 0, -4, gold, 5, 43)
    part(19, 13, 0, -4, beltCol, 3, 44)

    local beard = part(208, 154, 0, -122, fur, 82, 43)
    grad(beard, fur, furShade)
    local sideL = part(62, 108, -84, -126, fur, 31, 43)
    sideL.Rotation = 12
    grad(sideL, fur, furShade)
    local sideR = part(62, 108, 84, -126, fur, 31, 43)
    sideR.Rotation = -12
    grad(sideR, fur, furShade)
    local low = part(168, 92, 0, -74, fur, 46, 44)
    grad(low, fur, furShade)
    local tipBeard = part(96, 44, 0, -42, fur, 23, 44)
    grad(tipBeard, fur, furShade)

    local earL = part(26, 40, -81, -198, skin, 999, 44)
    grad(earL, skin, skinDeep)
    local earR = part(26, 40, 81, -198, skin, 999, 44)
    grad(earR, skin, skinDeep)
    local head = part(156, 142, 0, -202, skin, 58, 45)
    grad(head, Color3.fromRGB(252, 212, 187), skinDeep)

    local cL = part(42, 27, -48, -172, blush, 999, 47)
    cL.BackgroundTransparency = 0.3
    local cR = part(42, 27, 48, -172, blush, 999, 47)
    cR.BackgroundTransparency = 0.3

    local fL = part(46, 78, -68, -154, fur, 22, 46)
    fL.Rotation = 14
    grad(fL, fur, furShade)
    local fR = part(46, 78, 68, -154, fur, 22, 46)
    fR.Rotation = -14
    grad(fR, fur, furShade)
    local chin = part(76, 30, 0, -130, fur, 16, 48)
    grad(chin, fur, furShade)

    local browL = part(46, 14, -30, -227, fur, 7, 49)
    browL.Rotation = 8
    local browR = part(46, 14, 30, -227, fur, 7, 49)
    browR.Rotation = -8

    part(18, 25, -30, -203, dark, 999, 50)
    part(18, 25, 30, -203, dark, 999, 50)
    part(5, 7, -33, -207, Color3.new(1, 1, 1), 999, 51)
    part(5, 7, 27, -207, Color3.new(1, 1, 1), 999, 51)
    part(2, 3, -25, -197, Color3.fromRGB(235, 235, 238), 999, 51)
    part(2, 3, 35, -197, Color3.fromRGB(235, 235, 238), 999, 51)

    local nose = part(39, 31, 0, -177, noseCol, 999, 51)
    grad(nose, Color3.fromRGB(247, 143, 126), Color3.fromRGB(222, 96, 86))
    local noseHi = part(12, 8, -7, -184, Color3.fromRGB(255, 196, 184), 999, 52)
    noseHi.BackgroundTransparency = 0.12

    for i = 1, 5 do
        local yy = -170 + ((i % 2 == 0) and 6 or 0)
        local dx = 30 + i * 4
        local dL = part(2.4, 2.4, -dx, yy, Color3.fromRGB(206, 121, 101), 999, 48)
        local dR = part(2.4, 2.4, dx, yy, Color3.fromRGB(206, 121, 101), 999, 48)
        dL.BackgroundTransparency = 0.18
        dR.BackgroundTransparency = 0.18
    end

    part(38, 20, 0, -148, mouthCol, 10, 49)
    local tongue = part(20, 8, 0, -143, tongueCol, 999, 50)
    tongue.BackgroundTransparency = 0.05
    part(24, 4, 0, -154, fur, 2, 50)

    local mL = part(58, 24, -29, -160, fur, 12, 52)
    mL.Rotation = 12
    local mR = part(58, 24, 29, -160, fur, 12, 52)
    mR.Rotation = -12
    part(32, 18, 0, -158, fur, 9, 52)
    local curlL = part(25, 28, -58, -167, fur, 999, 52)
    curlL.Rotation = 18
    local curlR = part(25, 28, 58, -167, fur, 999, 52)
    curlR.Rotation = -18

    for _, w in ipairs({
        { -58, -142, 18, -16 }, { -38, -122, 22, -8 }, { -18, -108, 20, 6 },
        { 6, -112, 24, -5 }, { 30, -126, 18, 10 }, { 54, -146, 20, 16 },
        { -50, -94, 16, -6 }, { -26, -82, 22, 4 }, { 0, -76, 18, -3 },
        { 27, -88, 20, 8 }, { 51, -102, 16, -10 },
        { -66, -162, 14, -22 }, { 66, -164, 14, 22 },
        { -42, -54, 16, -4 }, { -14, -48, 20, 3 }, { 16, -52, 16, -7 },
        { 40, -60, 18, 6 },
    }) do
        wisp(2, w[3], w[1], w[2], w[4], 0.34, 47)
    end

    local dome = part(172, 88, 0, -292, red, 48, 46)
    grad(dome, redSoft, redDeep)
    local crown = part(132, 58, -2, -316, red, 34, 46)
    grad(crown, redSoft, redDeep)
    local tip1 = part(96, 56, 42, -310, red, 27, 47)
    tip1.Rotation = 18
    grad(tip1, redSoft, redDeep)
    local tip2 = part(50, 90, 94, -272, red, 27, 47)
    tip2.Rotation = 14
    grad(tip2, redSoft, redDeep)
    local brim = part(196, 40, 0, -254, fur, 20, 48)
    brim.Rotation = -3
    grad(brim, fur, furShade)
    edge(brim, furShade, 1, 0.5)
    for i = 1, 9 do
        wisp(2, 5 + (i % 3) * 3, -76 + i * 19, -252, -10 + i * 5, 0.4, 49)
    end
    local pom = part(48, 44, 100, -232, fur, 999, 48)
    local pom2 = part(30, 28, 90, -244, fur, 999, 48)
    local pom3 = part(26, 26, 114, -222, fur, 999, 48)
    pom2.BackgroundTransparency = 0.05
    pom3.BackgroundTransparency = 0.08
    for i = 1, 6 do
        local ang = i / 6 * math.pi * 2
        wisp(2, 9, 100 + math.cos(ang) * 18, -232 + math.sin(ang) * 16,
            math.deg(ang) + 90, 0.36, 49)
    end

    FX.santa = rig
end
FX.buildSanta()
FX.buildSanta = nil

FX.santaSnow = { items = {}, count = 34, limit = 34, acc = 0, step = 1 / 30 }
do
    local ss = FX.santaSnow
    local cam = workspace.CurrentCamera
    local vw = cam and cam.ViewportSize.X or 1920
    local vh = cam and cam.ViewportSize.Y or 1080
    local layer = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 39,
    }, root)
    ss.layer = layer
    ss.xMin = -(((vw - M.W) / 2) / M.W) - 0.04
    ss.xMax = 1 + (((vw - M.W) / 2) / M.W) + 0.04
    ss.yMax = 1 + (((vh - M.H) / 2) / M.H) + 0.04
    local function spawn(p, initial)
        local near = math.random() < 0.6
        local x = near and (0.5 + (math.random() - 0.5) * 0.18) or math.random()
        local y = -0.06 - math.random() * 0.16
        if initial then
            local t = math.random()
            x = 0.5 + (math.random() < 0.5 and -1 or 1) * t * 0.75
            y = t * 0.42 + math.random() * 0.08
        end
        local dir = x < 0.5 and -1 or 1
        if math.abs(x - 0.5) < 0.015 then dir = math.random() < 0.5 and -1 or 1 end
        p.x = x
        p.y = y
        p.vx = dir * ((near and 0.2 or 0.05) + math.random() * (near and 0.35 or 0.18))
        p.vy = 0.03 + math.random() * 0.08
        p.g = 0.018 + math.random() * 0.026
        p.sway = 0.006 + math.random() * 0.014
        p.phase = math.random() * math.pi * 2
        p.age = initial and (math.random() * 2.5) or 0
        p.life = 6 + math.random() * 6
        p.base = 0.22 + math.random() * 0.42
        p.ta = 1
        p.f.BackgroundTransparency = 1
    end
    ss.spawn = spawn
    for i = 1, ss.count do
        local roll = math.random()
        local px = roll < 0.68 and math.random(2, 4) or (roll < 0.92 and math.random(4, 6) or math.random(7, 9))
        local f = new("Frame", {
            Size = UDim2.fromOffset(px, px),
            BackgroundColor3 = (math.random() < 0.2) and C.accent or Color3.fromRGB(247, 251, 255),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 39,
        }, layer)
        round(f, 999)
        local p = { f = f, px = px }
        spawn(p, true)
        p.f.Position = UDim2.fromScale(p.x, p.y)
        ss.items[i] = p
    end
    FX.applyQuality(PERF.on and 0 or 2)
end

addTab("Main", "main", 1)
addTab("Visuals", "visuals", 2)
addTab("Aimbot", "aimbot", 3)
addTab("Target", "target", 4)
addTab("Whitelist", "whitelist", 5)

local pg = page("Main")
do
local quickGrid = new("Frame", {
    Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
    LayoutOrder = nextOrder(), ZIndex = 6,
}, pg)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    VerticalAlignment = Enum.VerticalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, quickGrid)
FX.quickChips = {}
local function quickChip(order, label, get, color)
    local chip, dot, _, value, stroke = UIX.stateChip(quickGrid, label, color,
        UDim2.new(0, 0, 0, 0), UDim2.new(0.25, -4, 0, 26), 7)
    chip.LayoutOrder = order
    local item = {
        get = get, dot = dot, value = value, color = color, stroke = stroke,
    }
    FX.quickChips[#FX.quickChips + 1] = item
    return item
end
quickChip(1, "stamina", function() return a13.a14 end, C.accent)
quickChip(2, "noclip", function() return a13.a15 end, C.accent2)
quickChip(3, "fly", function() return a13.a16 end, Color3.fromRGB(226, 190, 110))
quickChip(4, "anti-stun", function() return a49.a50 end, C.hurt)
local function syncQuickChips()
    for _, item in ipairs(FX.quickChips) do
        local on = item.get() and true or false
        item.dot.BackgroundColor3 = on and item.color or C.faint
        item.dot.BackgroundTransparency = on and 0.05 or 0.6
        item.value.Text = on and "on" or "off"
        item.value.TextColor3 = on and item.color or C.faint
        if item.stroke then
            item.stroke.Color = on and item.color or C.line
            item.stroke.Transparency = on and 0.55 or 0.8
        end
    end
end
syncQuickChips()
FX.syncQuickChips = syncQuickChips
UIBIND[#UIBIND + 1] = syncQuickChips
end
addSection(pg, "general")
addToggle(pg, "stamina", nil, function() return a13.a14 end, function(v) a13.a14 = v end)
addToggle(pg, "no fatigue", nil, function() return a59.a60 end, function(v) a59.a60 = v; a61() end)
local noclipSw = addToggle(pg, "noclip", nil, function() return a13.a15 end, function(v)
    a13.a15 = v
    if not v and g.Character then
        for _, p in ipairs(g.Character:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
        end
    end
end)
local flySw = addToggle(pg, "fly", "E", function() return a13.a16 end, function(v)
    a13.a16 = v
    if v then a97() else a95() end
end)
addSection(pg, "anti-stun")
addToggle(pg, "anti-stun", nil, function() return a49.a50 end, function(v) a49.a50 = v; a53(g.Character) end)
addSection(pg, "dealer")
local buyBtn
local function refreshBuyLabel()
    if not buyBtn then return end
    buyBtn.Text = "купить · " .. ammoKind().full
end
local dealerBody = select(2, addCard(pg, "барыга", "телепорт · покупка · возврат", 190))
addSegmented(dealerBody, AMMO.kinds, function() return AMMO.pick end, function(id)
    AMMO.pick = id
    ammoPick, ammoPickAt = nil, 0
    AMMO.cachedKind, AMMO.fallback = nil, false
    setAmmoStatus("выбрано · " .. ammoKind().full, nil)
    refreshBuyLabel()
end)
addSlider(dealerBody, "ping ms", 20, 500, function() return DEALER_PING_MS end, function(v)
    DEALER_PING_MS = v
end)
AMMO.lbl = new("TextLabel", {
    Size = UDim2.new(1, -4, 0, 16), BackgroundTransparency = 1,
    Text = AMMO.status, Font = Enum.Font.Gotham, TextSize = 12,
    TextColor3 = C.mut, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 100, ZIndex = 7,
}, dealerBody)
buyBtn = addAction(pg, "купить патроны", buyAmmo, false, true)
refreshBuyLabel()
addSection(pg, "session")
do
local sessionCard, sessionBody = addCard(pg, "сессия", "живые метрики · сервер · отклик", 176)
UIX.badge(sessionCard, "live", C.accent, 36, UDim2.new(1, -46, 0, 8), 7)
local sessionGrid = new("Frame", {
    Size = UDim2.new(1, -4, 0, 110), BackgroundTransparency = 1,
    LayoutOrder = 1, ZIndex = 6,
}, sessionBody)
new("UIGridLayout", {
    CellSize = UDim2.new(0.5, -4, 0, 52), CellPadding = UDim2.new(0, 6, 0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sessionGrid)
FX.session = {}
local function sessionTile(order, label, value, color)
    local tile, valueLbl = UIX.statTile(sessionGrid, label, value, color,
        UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -4, 0, 52), 7)
    tile.LayoutOrder = order
    return valueLbl
end
FX.session.players = sessionTile(1, "игроки", "—", C.accent2)
FX.session.mods = sessionTile(2, "модераторы", "—", C.hurt)
FX.session.fps = sessionTile(3, "fps", "—", C.accent)
FX.session.ping = sessionTile(4, "ping", "—", Color3.fromRGB(226, 190, 110))
end
addAction(pg, "unload", fullUnload, true)

pg = page("Visuals")
addSection(pg, "esp")
addToggle(pg, "esp", nil, function() return a13.a17 end, function(v) a13.a17 = v end)
addToggle(pg, "box", nil, function() return a13.a20 end, function(v) a13.a20 = v end)
addToggle(pg, "name", nil, function() return a13.a19 end, function(v) a13.a19 = v end)
addToggle(pg, "health", nil, function() return a13.a18 end, function(v) a13.a18 = v end)
addSection(pg, "winter")
FX.uiSnow = addToggle(pg, "snowfall", "мягкий снег · весь экран", function() return DUST.on end, function(v) FX.setSnow(v) end)
addToggle(pg, "frost", "иней по краям", function() return FX.frostOn end, function(v) FX.setFrost(v) end)
addToggle(pg, "aurora", "полярное свечение", function() return FX.auroraOn end, function(v) FX.setAurora(v) end)
addSection(pg, "combat fx")
addToggle(pg, "tracers", "линия пули · вспышка у ствола", function() return SHOTFX.tracers end, function(v) SHOTFX.tracers = v end)
addToggle(pg, "hit sounds", "только попадания", function() return SHOTFX.hits end, function(v) SHOTFX.hits = v end)
addToggle(pg, "mute shot", "оригинал молчит при попадании", function() return SHOTFX.muteHit end, function(v) SHOTFX.muteHit = v; if not v then pcall(SHOTFX.flushMute) end end)
addCycle(pg, "hit sound", {
    "7171761940", "4678745096", "9118617342",
    "3417831369", "8595977193", "4681189562",
}, function() return SHOTFX.hitSound end, function(v) SHOTFX.hitSound = v end)
addSlider(pg, "hit volume", 0, 100, function() return SHOTFX.hitVolume end, function(v) SHOTFX.hitVolume = v end)
addCycle(pg, "tracer color", {
    "красный", "оранжевый", "жёлтый", "зелёный",
    "голубой", "фиолетовый", "белый",
}, function() return SHOTFX.color end, function(v) SHOTFX.color = v end)
addSlider(pg, "tracer width", 0.04, 0.6, function() return SHOTFX.width end, function(v) SHOTFX.width = v end, 2)
addSlider(pg, "tracer linger", 0.1, 5, function() return SHOTFX.linger end, function(v) SHOTFX.linger = v end, 1)
addSection(pg, "performance")
addToggle(pg, "optimize", "eco 18 hz · иначе авто", function() return PERF.on end, function(v) FX.setPerf(v) end)
do
local qualityCard, qualityBody = addCard(pg, "качество", "адаптивные эффекты · eco / air / max", 150)
local qualityBadge, qualityBadgeLbl = UIX.badge(qualityCard, "auto", C.accent2, 40,
    UDim2.new(1, -50, 0, 8), 7)
local qualityRow = new("Frame", {
    Size = UDim2.new(1, -4, 0, 66), BackgroundTransparency = 1,
    LayoutOrder = 1, ZIndex = 6,
}, qualityBody)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, qualityRow)
local qualityItems = {}
local qualitySpecs = {
    { level = 0, label = "eco", sub = "18 hz", color = C.mut },
    { level = 1, label = "air", sub = "24 hz", color = C.accent2 },
    { level = 2, label = "max", sub = "30 hz", color = C.accent },
}
for i, spec in ipairs(qualitySpecs) do
    local f = new("Frame", {
        Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.25, BorderSizePixel = 0,
        LayoutOrder = i, ZIndex = 7,
    }, qualityRow)
    round(f, 7)
    local st = edge(f, spec.color, 1, 0.8)
    UIX.gradient(f, { { 0, spec.color }, { 1, C.bg } }, 90,
        { { 0, 0.93 }, { 0.6, 0.98 }, { 1, 1 } })
    local num = new("TextLabel", {
        Size = UDim2.new(1, -14, 0, 22), Position = UDim2.new(0, 7, 0, 5),
        BackgroundTransparency = 1, Text = "0" .. tostring(spec.level),
        Font = Enum.Font.GothamBold, TextSize = 19, TextColor3 = spec.color,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, f)
    new("TextLabel", {
        Size = UDim2.new(1, -14, 0, 11), Position = UDim2.new(0, 8, 0, 29),
        BackgroundTransparency = 1, Text = spec.label,
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, f)
    new("TextLabel", {
        Size = UDim2.new(1, -14, 0, 10), Position = UDim2.new(0, 8, 0, 40),
        BackgroundTransparency = 1, Text = spec.sub,
        Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, f)
    local track = new("Frame", {
        Size = UDim2.new(1, -16, 0, 3), Position = UDim2.new(0, 8, 1, -9),
        BackgroundColor3 = C.line, BackgroundTransparency = 0.35,
        BorderSizePixel = 0, ZIndex = 8,
    }, f)
    round(track, 1)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = spec.color,
        BorderSizePixel = 0, ZIndex = 9,
    }, track)
    round(fill, 1)
    UIX.gradient(fill, { { 0, spec.color }, { 1, C.accent2 } }, 0)
    qualityItems[#qualityItems + 1] = {
        level = spec.level, color = spec.color, frame = f, stroke = st,
        num = num, fill = fill,
    }
end
local qualityNote = new("TextLabel", {
    Size = UDim2.new(1, -4, 0, 12), BackgroundTransparency = 1,
    Text = "авто · держит 45+ fps",
    Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 2, ZIndex = 7,
}, qualityBody)
local function syncQuality()
    for _, item in ipairs(qualityItems) do
        local on = FX.level == item.level
        item.frame.BackgroundTransparency = on and 0.08 or 0.35
        item.stroke.Color = on and item.color or C.line
        item.stroke.Transparency = on and 0.35 or 0.8
        item.num.TextColor3 = on and item.color or C.faint
        item.fill.Size = UDim2.new(on and 1 or (0.18 + item.level * 0.08), 0, 1, 0)
    end
    qualityNote.Text = PERF.on and "оптимизация включена · eco 18 hz"
        or (FX.auto and "авто · держит 45+ fps" or "фиксированное качество · без авто")
    qualityBadgeLbl.Text = PERF.on and "eco" or (FX.auto and "auto" or "lock")
    qualityBadgeLbl.TextColor3 = PERF.on and C.mut or C.accent2
    local qbStroke = qualityBadge:FindFirstChildOfClass("UIStroke")
    if qbStroke then qbStroke.Color = PERF.on and C.mut or C.accent2 end
end
syncQuality()
FX.syncQuality = syncQuality
UIBIND[#UIBIND + 1] = syncQuality
end
addSection(pg, "teams")
addToggle(pg, "all teams", nil, function() return a73 end, function(v) a73 = v end)
for _, tn in ipairs(a69) do
    local team = tn
    addToggle(pg, team, nil, function() return a70[team] == true end, function(v) a70[team] = v end, a77(team))
end
addSection(pg, "moderators")
do
local rosterCard, rosterBody = addCard(pg, "модераторы", "состав · онлайн статус", 238)
local rosterBadge, rosterBadgeLbl = UIX.badge(rosterCard, "0 / 12", C.accent2, 58,
    UDim2.new(1, -68, 0, 8), 7)
local rosterGrid = new("Frame", {
    Size = UDim2.new(1, -4, 0, 164), BackgroundTransparency = 1,
    LayoutOrder = 1, ZIndex = 6,
}, rosterBody)
new("UIGridLayout", {
    CellSize = UDim2.new(0.5, -3, 0, 24),
    CellPadding = UDim2.new(0, 6, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, rosterGrid)
local rosterItems = {}
for i, name in ipairs(MODLIST) do
    local row = new("Frame", {
        Size = UDim2.new(0.5, -3, 0, 24), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.28, BorderSizePixel = 0,
        LayoutOrder = i, ZIndex = 7,
    }, rosterGrid)
    round(row, 6)
    local st = edge(row, C.line, 1, 0.82)
    local dot = UIX.dot(row, 4, C.faint, UDim2.new(0, 7, 0.5, -2), 0.55, 8)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.mut,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, row)
    local tag = new("TextLabel", {
        Size = UDim2.fromOffset(24, 10), Position = UDim2.new(1, -27, 0.5, -5),
        BackgroundTransparency = 1, Text = "MOD",
        Font = Enum.Font.GothamBold, TextSize = 7, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8,
    }, row)
    UIX.attach(row, name .. " · модератор")
    rosterItems[name] = { row = row, dot = dot, lbl = lbl, tag = tag, stroke = st }
end
local rosterNote = new("TextLabel", {
    Size = UDim2.new(1, -4, 0, 12), BackgroundTransparency = 1,
    Text = "violet tag on esp · alert при входе",
    Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 2, ZIndex = 7,
}, rosterBody)
local function refreshModList()
    local online, count = {}, 0
    for _, plr in ipairs(a:GetPlayers()) do online[string.lower(plr.Name)] = true end
    for _, name in ipairs(MODLIST) do
        local item = rosterItems[name]
        local live = online[string.lower(name)] == true
        if live then count = count + 1 end
        if item then
            item.dot.BackgroundColor3 = live and Color3.fromRGB(202, 146, 255) or C.faint
            item.dot.BackgroundTransparency = live and 0.02 or 0.55
            item.lbl.TextColor3 = live and C.fg or C.mut
            item.tag.TextColor3 = live and Color3.fromRGB(202, 146, 255) or C.faint
            item.row.BackgroundTransparency = live and 0.08 or 0.28
            item.stroke.Color = live and Color3.fromRGB(202, 146, 255) or C.line
            item.stroke.Transparency = live and 0.55 or 0.82
        end
    end
    rosterBadgeLbl.Text = tostring(count) .. " / " .. tostring(#MODLIST)
    rosterBadgeLbl.TextColor3 = count > 0 and C.hurt or C.faint
    local rbStroke = rosterBadge:FindFirstChildOfClass("UIStroke")
    if rbStroke then rbStroke.Color = count > 0 and C.hurt or C.line end
    rosterNote.Text = count > 0
        and (tostring(count) .. " модератор(ов) онлайн · будь осторожен")
        or "модераторов нет · сервер чист"
end
refreshModList()
track(a.PlayerAdded:Connect(refreshModList))
track(a.PlayerRemoving:Connect(refreshModList))
end

pg = page("Aimbot")
do
local aimCard, aimBody = addCard(pg, "наведение", "silent · exact head · any range", 146)
local aimInfo = new("Frame", {
    Size = UDim2.new(1, 0, 0, 94), BackgroundTransparency = 1,
    LayoutOrder = 1, ZIndex = 6,
}, aimBody)
new("UIListLayout", {
    Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder,
}, aimInfo)
local aimInfoVals = {}
local function aimInfoRow(order, label, value, color)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 17), BackgroundTransparency = 1,
        LayoutOrder = order, ZIndex = 7,
    }, aimInfo)
    new("TextLabel", {
        Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1, Text = label,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, row)
    local v = new("TextLabel", {
        Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(1, -90, 0, 0),
        BackgroundTransparency = 1, Text = value,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, row)
    aimInfoVals[#aimInfoVals + 1] = { label = label, obj = v, color = color }
    return v
end
local aimModeVal = aimInfoRow(1, "режим", tostring(a22.a34), C.mut)
local aimPartVal = aimInfoRow(2, "часть", tostring(a22.a29), C.mut)
local aimFovVal = aimInfoRow(3, "fov", tostring(a22.a25), C.mut)
local aimRangeVal = aimInfoRow(4, "range", tostring(a22.a26), C.mut)
local aimHookVal = aimInfoRow(5, "hook", "…", C.mut)
local function syncAimPreview()
    aimModeVal.Text = tostring(a22.a34)
    aimPartVal.Text = tostring(a22.a29)
    aimFovVal.Text = tostring(a22.a25) .. "°"
    aimRangeVal.Text = tostring(a22.a26)
    aimFovVal.TextColor3 = a22.a37 and C.accent or C.mut
    aimRangeVal.TextColor3 = a22.a32 and C.accent2 or C.mut
    local mode
    if SHOTFX.aimHook then
        mode = tostring(SHOTFX.hookMode or "on")
        if SHOTFX.hookMode == "method" and SHOTFX.methodMode then
            mode = "method:" .. tostring(SHOTFX.methodMode)
        elseif SHOTFX.hookMode == "rmeta" then
            mode = "rmeta"
        end
    elseif SHOTFX.triggerHook then
        mode = "cam"
    else
        mode = "off"
    end
    aimHookVal.Text = mode .. " " .. tostring(SHOTFX.remoteShots or 0) .. "/" .. tostring(SHOTFX.rewrites or 0)
        .. "/" .. tostring(SHOTFX.confirmed or 0)
    aimHookVal.TextColor3 = SHOTFX.aimHook and C.accent or (SHOTFX.triggerHook and C.accent2 or C.hurt)
end
syncAimPreview()
FX.syncAimPreview = syncAimPreview
UIBIND[#UIBIND + 1] = syncAimPreview
end
addSection(pg, "aim")
addKeybind(pg, "key", function() return a22.a27 end, function(v) a22.a27 = v end)
addToggle(pg, "enabled", nil, function() return a22.a23 end, function(v) a22.a23 = v end)
addToggle(pg, "wall check", nil, function() return a22.a33 end, function(v) a22.a33 = v end)
addToggle(pg, "lead", nil, function() return a22.a32 end, function(v) a22.a32 = v end)
addToggle(pg, "target lock", nil, function() return a22.a35 end, function(v) a22.a35 = v; if not v then a201() end end)
addToggle(pg, "fov circle", nil, function() return a22.a37 end, function(v) a22.a37 = v end)
addSection(pg, "settings")
addCycle(pg, "mode", {"Nearest", "Crosshair"}, function() return a22.a34 end, function(v) a22.a34 = v end)
addCycle(pg, "part", {"Head", "HumanoidRootPart", "UpperTorso"}, function() return a22.a29 end, function(v) a22.a29 = v end)
addSlider(pg, "speed", 5, 3000, function() return a22.a24 end, function(v) a22.a24 = v end)
addSlider(pg, "fov", 20, 800, function() return a22.a25 end, function(v) a22.a25 = v end)
addSlider(pg, "range", 10, 2000, function() return a22.a26 end, function(v) a22.a26 = v end)
addSlider(pg, "lock dist", 50, 1000, function() return a22.a36 end, function(v) a22.a36 = v end)
addSlider(pg, "bullet speed", 100, 3000, function() return a22.a30 end, function(v) a22.a30 = v end)
addSlider(pg, "vertical", -3, 3, function() return a22.a31 end, function(v) a22.a31 = v end, 2)
addSection(pg, "headshot")
addToggle(pg, "always", nil, function() return a38.a39 end, function(v) a38.a39 = v end)
addToggle(pg, "wall check", nil, function() return a38.a42 end, function(v) a38.a42 = v end)
addToggle(pg, "silent", nil, function() return a38.a43 end, function(v) a38.a43 = v end)
addToggle(pg, "team check", nil, function() return a38.a46 end, function(v) a38.a46 = v end)
addToggle(pg, "fov ring", nil, function() return a38.a47 end, function(v) a38.a47 = v end)
addToggle(pg, "target ring", nil, function() return a38.a48 end, function(v) a38.a48 = v end)
addCycle(pg, "ring style", {"ring", "brackets", "cross", "diamond"},
    function() return a38.a51 end,
    function(v)
        a38.a51 = v
        if FX.paintRingStyle then FX.paintRingStyle(v) end
    end)
addSlider(pg, "hs range", 50, 2000, function() return a38.a40 end, function(v) a38.a40 = v end)
addSlider(pg, "hs fov", 20, 1000, function() return a38.a41 end, function(v) a38.a41 = v end)
addSlider(pg, "down", 0, 2, function() return a38.a44 end, function(v) a38.a44 = v end, 2)
addSlider(pg, "up", 0, 5, function() return a38.a45 end, function(v) a38.a45 = v end, 2)
addToggle(pg, "ping predict", nil, function() return a38.a49 end, function(v) a38.a49 = v end)
addSlider(pg, "aim ping 0=auto", 0, 400, function() return a38.a50 end, function(v) a38.a50 = v end)
addSection(pg, "diag")
addAction(pg, "copy diag", function()
    local lines = {
        "quoin silent diag",
        "hook=" .. tostring(SHOTFX.aimHook) .. " mode=" .. tostring(SHOTFX.hookMode)
            .. " method=" .. tostring(SHOTFX.methodMode) .. " mtsame=" .. tostring(SHOTFX.mtSame)
            .. " err=" .. tostring(SHOTFX.hookErr),
        "trigger=" .. tostring(SHOTFX.triggerHook) .. " shots=" .. tostring(SHOTFX.remoteShots or 0)
            .. " rewrites=" .. tostring(SHOTFX.rewrites or 0)
            .. " confirmed=" .. tostring(SHOTFX.confirmed or 0)
            .. " missed=" .. tostring(SHOTFX.missed or 0),
    }
    for _, s in ipairs(SHOTFX.diag or {}) do lines[#lines + 1] = s end
    local txt = table.concat(lines, "\n")
    local cb = setclipboard
    if type(cb) ~= "function" then
        local eok, env = pcall(function() return getgenv and getgenv() end)
        if eok and type(env) == "table" then cb = env.setclipboard end
    end
    if type(cb) == "function" then
        pcall(cb, txt)
        pcall(UIX.notify, "diag", "скопировано в буфер обмена", "info")
    else
        pcall(function() print(txt) end)
        pcall(UIX.notify, "diag", "нет setclipboard · смотри консоль", "warn")
    end
end)

pg = page("Target")
do
local targetCard, targetBody = addCard(pg, "захват", "цель · дистанция · сторона", 156)
UIX.badge(targetCard, "pull", C.hurt, 36, UDim2.new(1, -46, 0, 8), 7)
local targetPanel = new("Frame", {
    Size = UDim2.new(1, -4, 0, 102), BackgroundTransparency = 1,
    LayoutOrder = 1, ZIndex = 6,
}, targetBody)
local targetRing, targetLetter, targetStroke = UIX.avatar(targetPanel, "?",
    48, C.hurt, UDim2.new(0, 4, 0, 8), 7)
local targetName = new("TextLabel", {
    Size = UDim2.new(1, -150, 0, 20), Position = UDim2.new(0, 62, 0, 7),
    BackgroundTransparency = 1, Text = "цель не выбрана",
    Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.fg,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
}, targetPanel)
local targetSub = new("TextLabel", {
    Size = UDim2.new(1, -150, 0, 12), Position = UDim2.new(0, 62, 0, 28),
    BackgroundTransparency = 1, Text = "введи ник ниже · pull",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
}, targetPanel)
local function targetMetric(x, w, label, value, color)
    local f = new("Frame", {
        Size = UDim2.fromOffset(w, 32), Position = UDim2.new(0, x, 0, 50),
        BackgroundColor3 = C.bg, BackgroundTransparency = 0.16,
        BorderSizePixel = 0, ZIndex = 7,
    }, targetPanel)
    round(f, 6)
    edge(f, color, 1, 0.7)
    UIX.gradient(f, { { 0, color }, { 1, C.bg } }, 0,
        { { 0, 0.9 }, { 0.55, 0.96 }, { 1, 1 } })
    new("TextLabel", {
        Size = UDim2.new(1, -10, 0, 10), Position = UDim2.new(0, 7, 0, 4),
        BackgroundTransparency = 1, Text = string.upper(label),
        Font = Enum.Font.GothamBold, TextSize = 7, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, f)
    local v = new("TextLabel", {
        Size = UDim2.new(1, -14, 0, 14), Position = UDim2.new(0, 7, 0, 15),
        BackgroundTransparency = 1, Text = value,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, f)
    return v
end
local targetDist = targetMetric(62, 80, "дистанция", tostring(a103.a107), C.accent)
local targetSide = targetMetric(148, 74, "сторона", tostring(a103.a108), C.accent2)
local teleChip, teleDot, _, teleValue, teleStroke = UIX.stateChip(targetPanel,
    "teleport", C.hurt, UDim2.new(0, 228, 0, 50), UDim2.fromOffset(104, 32), 7)
local pullKey = UIX.keycap(targetPanel, "PULL", C.hurt, UDim2.new(1, -56, 0, 84), 8)
new("TextLabel", {
    Size = UDim2.new(1, -72, 0, 14), Position = UDim2.new(0, 62, 0, 78),
    BackgroundTransparency = 1, Text = "захват из списка · без упреждения",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
}, targetPanel)
local function syncTargetCard()
    local nick = tostring(a103.a104 or "")
    nick = nick:gsub("^%s+", ""):gsub("%s+$", "")
    if nick == "" then
        targetName.Text = "цель не выбрана"
        targetName.TextColor3 = C.mut
        targetSub.Text = "введи ник ниже · pull"
        targetLetter.Text = "?"
        targetStroke.Color = C.faint
    else
        targetName.Text = nick
        targetName.TextColor3 = C.fg
        targetSub.Text = "захват цели · pull активен"
        targetLetter.Text = string.upper(string.sub(nick, 1, 1))
        targetStroke.Color = C.hurt
    end
    targetDist.Text = tostring(a103.a107)
    targetSide.Text = tostring(a103.a108)
    local tp = a103.a105 and true or false
    teleDot.BackgroundColor3 = tp and C.hurt or C.faint
    teleDot.BackgroundTransparency = tp and 0.05 or 0.6
    teleValue.Text = tp and "on" or "off"
    teleValue.TextColor3 = tp and C.hurt or C.faint
    teleStroke.Color = tp and C.hurt or C.line
    teleStroke.Transparency = tp and 0.45 or 0.75
end
syncTargetCard()
FX.syncTargetCard = syncTargetCard
UIBIND[#UIBIND + 1] = syncTargetCard
end
addSection(pg, "pull")
do
    local _, refresh = addText(pg, "target nick", a103.a104 or "", "nick", function(v)
        a103.a104 = v
        a103.a106 = a112(v)
    end)
    UIBIND[#UIBIND + 1] = function()
        refresh(a103.a104 or "")
    end
end
addToggle(pg, "teleport", nil, function() return a103.a105 end, function(v) a103.a105 = v end)
addSlider(pg, "distance", 1, 12, function() return a103.a107 end, function(v) a103.a107 = v end)
addSlider(pg, "side", 0, 4, function() return a103.a108 end, function(v) a103.a108 = v end, 1)

pg = page("Whitelist")
do
local accessCard, accessBody = addCard(pg, "доступ", "trusted lists · команды · исключения", 196)
UIX.badge(accessCard, "trust", C.accent2, 40, UDim2.new(1, -50, 0, 8), 7)
local accessNote = new("TextLabel", {
    Size = UDim2.new(1, -4, 0, 14), BackgroundTransparency = 1,
    Text = "правила действуют только на выбранные цели",
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 1, ZIndex = 7,
}, accessBody)
local accessRows = {}
local function accessRow(order, label, desc, color)
    local row = new("Frame", {
        Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.2, BorderSizePixel = 0,
        LayoutOrder = order, ZIndex = 6,
    }, accessBody)
    round(row, 7)
    edge(row, color, 1, 0.75)
    UIX.gradient(row, { { 0, color }, { 1, C.bg } }, 0,
        { { 0, 0.92 }, { 0.5, 0.97 }, { 1, 1 } })
    local dot = UIX.dot(row, 5, color, UDim2.new(0, 9, 0.5, -2.5), 0.4, 7)
    new("TextLabel", {
        Size = UDim2.new(1, -130, 0, 12), Position = UDim2.new(0, 20, 0, 4),
        BackgroundTransparency = 1, Text = label,
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, row)
    local sub = new("TextLabel", {
        Size = UDim2.new(1, -130, 0, 10), Position = UDim2.new(0, 20, 0, 16),
        BackgroundTransparency = 1, Text = desc,
        Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, row)
    local count = new("TextLabel", {
        Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -84, 0.5, -8),
        BackgroundTransparency = 1, Text = "0",
        Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8,
    }, row)
    local pill, pillLbl, pillDot = UIX.pill(row, "off", C.faint, 44, 16,
        UDim2.new(1, -48, 0.5, -8), 8)
    local rec = {
        color = color, dot = dot, count = count, pill = pill,
        pillLbl = pillLbl, pillDot = pillDot, sub = sub,
    }
    accessRows[#accessRows + 1] = rec
    return rec
end
local headRow = accessRow(2, "headshot · nicks", "список исключений", C.accent)
local teamRow = accessRow(3, "teams · active", "командный фильтр", C.accent2)
local aimListRow = accessRow(4, "aimbot · nicks", "запрещённые цели", C.hurt)
local accessFoot = new("TextLabel", {
    Size = UDim2.new(1, -4, 0, 11), BackgroundTransparency = 1,
    Text = "0 · список пуст   /   on · правило включено",
    Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.faint,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 5, ZIndex = 7,
}, accessBody)
local function countKeys(tbl)
    local n = 0
    for _ in pairs(tbl or {}) do n = n + 1 end
    return n
end
local function countActiveTeams()
    local n = 0
    for _, team in ipairs(a69) do
        if a64[team] == true then n = n + 1 end
    end
    return n
end
local function paintAccess(rec, on, value)
    rec.count.Text = value
    rec.dot.BackgroundColor3 = on and rec.color or C.faint
    rec.dot.BackgroundTransparency = on and 0.05 or 0.6
    rec.pillLbl.Text = on and "on" or "off"
    rec.pillLbl.TextColor3 = on and rec.color or C.faint
    rec.pillDot.BackgroundColor3 = on and rec.color or C.faint
    rec.pillDot.BackgroundTransparency = on and 0.1 or 0.6
    rec.sub.TextColor3 = on and C.mut or C.faint
end
local function syncAccess()
    paintAccess(headRow, a65, tostring(countKeys(a63)))
    paintAccess(teamRow, a66, tostring(countActiveTeams()) .. "/" .. tostring(#a69))
    paintAccess(aimListRow, a13.a21, tostring(countKeys(a62)))
    accessNote.Text = (a65 or a66 or a13.a21)
        and "правила активны · выбранные цели под наблюдением"
        or "правила выключены · списки сохранены"
end
syncAccess()
FX.syncAccess = syncAccess
UIBIND[#UIBIND + 1] = syncAccess
end
addSection(pg, "headshot")
addToggle(pg, "active", nil, function() return a65 end, function(v) a65 = v end)
do
    local _, refresh = addText(pg, "nicks", "", "nick1, nick2", function(v)
        a63 = {}
        for n in string.gmatch(v, "([^,%s]+)") do a63[n] = true end
    end)
    UIBIND[#UIBIND + 1] = function()
        local list = {}
        for n in pairs(a63) do list[#list + 1] = n end
        table.sort(list)
        refresh(table.concat(list, ", "))
    end
end
addSection(pg, "teams")
addToggle(pg, "active", nil, function() return a66 end, function(v) a66 = v end)
for _, tn in ipairs(a69) do
    local team = tn
    addToggle(pg, team, nil, function() return a64[team] == true end, function(v) a64[team] = v end, C.hurt)
end
addSection(pg, "aimbot")
addToggle(pg, "active", nil, function() return a13.a21 end, function(v) a13.a21 = v end)
do
    local _, refresh = addText(pg, "nicks", "", "nick1, nick2", function(v)
        a62 = {}
        for n in string.gmatch(v, "([^,%s]+)") do a62[n] = true end
    end)
    UIBIND[#UIBIND + 1] = function()
        local list = {}
        for n in pairs(a62) do list[#list + 1] = n end
        table.sort(list)
        refresh(table.concat(list, ", "))
    end
end

-- ===== CONFIGS =====
local function buildConfigs()
    local HttpService = game:GetService("HttpService")
    local env
    pcall(function() env = getgenv() end)
    if type(env) ~= "table" then env = _G end
    local function ef(name)
        local f
        if type(env) == "table" then
            local ok, v = pcall(function() return env[name] end)
            if ok then f = v end
        end
        if type(f) ~= "function" and type(_G) == "table" then
            local ok, v = pcall(function() return _G[name] end)
            if ok then f = v end
        end
        return type(f) == "function" and f or nil
    end
    local writefile, readfile, isfile = ef("writefile"), ef("readfile"), ef("isfile")
    local delfile, listfiles = ef("delfile"), ef("listfiles")
    local makefolder, isfolder = ef("makefolder"), ef("isfolder")
    local FS = writefile and readfile and isfile and listfiles or nil
    local DIR = "Quoin/configs"
    local CONFIG = { current = "default", mem = {}, rows = {} }
    local statusLbl, statusDot, statusStroke, statusCard, nameBox, refreshFiles

    local function cleanName(raw)
        local name = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
        name = name:gsub("[\\/:*?\"<>|]", "")
        if #name > 28 then name = name:sub(1, 28) end
        return name
    end
    local function pathOf(name)
        return DIR .. "/" .. name .. ".json"
    end
    local function ensureDir()
        if not FS or not makefolder then return end
        pcall(function()
            if isfolder then
                if not isfolder("Quoin") then makefolder("Quoin") end
                if not isfolder(DIR) then makefolder(DIR) end
            else
                pcall(makefolder, "Quoin")
                pcall(makefolder, DIR)
            end
        end)
    end
    local function setStatus(text, tone)
        if not statusLbl then return end
        local col = tone == "good" and C.accent
            or tone == "bad" and C.hurt
            or tone == "warn" and Color3.fromRGB(226, 190, 110)
            or C.mut
        statusLbl.Text = text or ""
        statusLbl.TextColor3 = col
        if statusDot then
            tween(statusDot, TW.fast, {
                BackgroundColor3 = col,
                BackgroundTransparency = tone and 0.05 or 0.5,
            })
        end
        if statusStroke then
            tween(statusStroke, TW.fast, {
                Color = col,
                Transparency = tone and 0.4 or 0.72,
            })
        end
    end

    local SPEC = {}
    local function spec(key, kind, get, set, min, max, opts)
        SPEC[#SPEC + 1] = {
            key = key, kind = kind, get = get, set = set,
            min = min, max = max, opts = opts,
        }
    end
    local function bool(key, tbl, field)
        spec(key, "bool", function() return tbl[field] end, function(v) tbl[field] = v end)
    end
    local function num(key, tbl, field, min, max)
        spec(key, "num", function() return tbl[field] end, function(v) tbl[field] = v end, min, max)
    end
    local function enum(key, opts, get, set)
        spec(key, "enum", get, set, nil, nil, opts)
    end

    bool("stamina", a13, "a14")
    spec("nofatigue", "bool", function() return a59.a60 end, function(v)
        a59.a60 = v
        a61()
    end)
    spec("noclip", "bool", function() return a13.a15 end, function(v)
        a13.a15 = v
        if not v and g.Character then
            for _, p in ipairs(g.Character:GetDescendants()) do
                if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
            end
        end
    end)
    spec("fly", "bool", function() return a13.a16 end, function(v)
        local was = a13.a16
        a13.a16 = v
        if v then
            if not was then a97() end
        else
            a95()
        end
    end)
    spec("antistun", "bool", function() return a49.a50 end, function(v)
        a49.a50 = v
        a53(g.Character)
    end)
    enum("ammo", { "makarov", "obrez", "aks", "nagan" }, function() return AMMO.pick end, function(v)
        AMMO.pick = v
        ammoPick, ammoPickAt = nil, 0
        AMMO.cachedKind, AMMO.fallback = nil, false
        setAmmoStatus("выбрано · " .. ammoKind().full, nil)
        refreshBuyLabel()
    end)
    spec("dealer_ping", "num", function() return DEALER_PING_MS end,
        function(v) DEALER_PING_MS = v end, 20, 500)

    bool("esp", a13, "a17")
    bool("esp_box", a13, "a20")
    bool("esp_name", a13, "a19")
    bool("esp_health", a13, "a18")
    spec("snowfall", "bool", function() return DUST.on end,
        function(v) FX.setSnow(v) end)
    spec("frost", "bool", function() return FX.frostOn end,
        function(v) FX.setFrost(v) end)
    spec("aurora", "bool", function() return FX.auroraOn end,
        function(v) FX.setAurora(v) end)
    bool("tracers", SHOTFX, "tracers")
    bool("hit_sounds", SHOTFX, "hits")
    spec("mute_shot", "bool", function() return SHOTFX.muteHit end, function(v)
        SHOTFX.muteHit = v
        if not v then pcall(SHOTFX.flushMute) end
    end)
    enum("hit_sound", {
        "7171761940", "4678745096", "9118617342",
        "3417831369", "8595977193", "4681189562",
    }, function() return SHOTFX.hitSound end, function(v) SHOTFX.hitSound = v end)
    num("hit_volume", SHOTFX, "hitVolume", 0, 100)
    enum("tracer_color", {
        "красный", "оранжевый", "жёлтый", "зелёный",
        "голубой", "фиолетовый", "белый",
    }, function() return SHOTFX.color end, function(v) SHOTFX.color = v end)
    num("tracer_width", SHOTFX, "width", 0.04, 0.6)
    num("tracer_linger", SHOTFX, "linger", 0.1, 5)
    spec("optimize", "bool", function() return PERF.on end, function(v) FX.setPerf(v) end)
    spec("all_teams", "bool", function() return a73 end, function(v) a73 = v end)
    for _, tn in ipairs(a69) do
        local team = tn
        spec("team_" .. team, "bool",
            function() return a70[team] == true end,
            function(v) a70[team] = v end)
    end

    spec("aim_key", "key", function() return a22.a27 end, function(v) a22.a27 = v end)
    bool("aim_enabled", a22, "a23")
    bool("aim_wall", a22, "a33")
    bool("aim_lead", a22, "a32")
    spec("aim_lock", "bool", function() return a22.a35 end, function(v)
        a22.a35 = v
        if not v then a201() end
    end)
    bool("aim_fov_circle", a22, "a37")
    enum("aim_mode", { "Nearest", "Crosshair" },
        function() return a22.a34 end, function(v) a22.a34 = v end)
    enum("aim_part", { "Head", "HumanoidRootPart", "UpperTorso" },
        function() return a22.a29 end, function(v) a22.a29 = v end)
    num("aim_speed", a22, "a24", 5, 3000)
    num("aim_fov", a22, "a25", 20, 800)
    num("aim_range", a22, "a26", 10, 2000)
    num("aim_lock_dist", a22, "a36", 50, 1000)
    num("bullet_speed", a22, "a30", 100, 3000)
    num("aim_vertical", a22, "a31", -3, 3)
    bool("hs_always", a38, "a39")
    bool("hs_wall", a38, "a42")
    bool("silent", a38, "a43")
    bool("hs_team", a38, "a46")
    bool("hs_fov_ring", a38, "a47")
    bool("hs_target_ring", a38, "a48")
    enum("hs_ring_style", { "ring", "brackets", "cross", "diamond" },
        function() return a38.a51 end,
        function(v)
            a38.a51 = v
            if FX.paintRingStyle then FX.paintRingStyle(v) end
        end)
    num("hs_range", a38, "a40", 50, 2000)
    num("hs_fov", a38, "a41", 20, 1000)
    num("hs_down", a38, "a44", 0, 2)
    num("hs_up", a38, "a45", 0, 5)
    bool("ping_predict", a38, "a49")
    num("aim_ping", a38, "a50", 0, 400)

    spec("target_nick", "str", function() return a103.a104 or "" end, function(v)
        a103.a104 = v
        a103.a106 = a112(v)
    end)
    bool("target_tp", a103, "a105")
    num("target_dist", a103, "a107", 1, 12)
    num("target_side", a103, "a108", 0, 4)

    spec("whs_active", "bool", function() return a65 end, function(v) a65 = v end)
    spec("whs_nicks", "set", function() return a63 end, function(v) a63 = v end)
    spec("wh_teams", "bool", function() return a66 end, function(v) a66 = v end)
    for _, tn in ipairs(a69) do
        local team = tn
        spec("wh_team_" .. team, "bool",
            function() return a64[team] == true end,
            function(v) a64[team] = v end)
    end
    bool("wh_aim_active", a13, "a21")
    spec("wh_aim_nicks", "set", function() return a62 end, function(v) a62 = v end)

    local function snapshot()
        local data = { version = 1 }
        for _, e in ipairs(SPEC) do
            local ok, v = pcall(e.get)
            if ok then
                if e.kind == "key" then
                    local ok2, keyName = pcall(function() return v.Name end)
                    v = ok2 and keyName or nil
                elseif e.kind == "set" then
                    local arr, seen = {}, {}
                    if type(v) == "table" then
                        for n in pairs(v) do
                            if type(n) == "string" and not seen[n] then
                                seen[n] = true
                                arr[#arr + 1] = n
                            end
                        end
                    end
                    table.sort(arr)
                    v = arr
                end
                data[e.key] = v
            end
        end
        return data
    end

    local function applyValue(e, v)
        local kind = e.kind
        if kind == "bool" then
            if type(v) ~= "boolean" then return false end
        elseif kind == "num" then
            if type(v) ~= "number" or v ~= v then return false end
            if e.min ~= nil then v = math.max(e.min, v) end
            if e.max ~= nil then v = math.min(e.max, v) end
        elseif kind == "str" then
            if type(v) ~= "string" then return false end
            v = v:gsub("[\r\n]", "")
            if #v > 80 then v = v:sub(1, 80) end
        elseif kind == "enum" then
            if type(v) ~= "string" then return false end
            local allowed = false
            for _, o in ipairs(e.opts or {}) do
                if o == v then allowed = true break end
            end
            if not allowed then return false end
        elseif kind == "key" then
            if type(v) ~= "string" then return false end
            local ok, key = pcall(function() return Enum.KeyCode[v] end)
            if not ok or not key then return false end
            v = key
        elseif kind == "set" then
            if type(v) ~= "table" then return false end
            local out, count = {}, 0
            for _, n in ipairs(v) do
                if type(n) == "string" and #n > 0 and #n <= 64 and count < 200 then
                    out[n] = true
                    count = count + 1
                end
            end
            v = out
        else
            return false
        end
        return pcall(e.set, v)
    end

    local function configNames()
        local names, seen = {}, {}
        if FS then
            ensureDir()
            local ok, files = pcall(listfiles, DIR)
            if ok and type(files) == "table" then
                for _, p in ipairs(files) do
                    local base = tostring(p):match("([^/\\]+)$")
                    if base and base:lower():sub(-5) == ".json" then
                        local n = base:sub(1, -6)
                        if n ~= "" and not seen[n] then
                            seen[n] = true
                            names[#names + 1] = n
                        end
                    end
                end
            end
        end
        for n in pairs(CONFIG.mem) do
            if not seen[n] then
                seen[n] = true
                names[#names + 1] = n
            end
        end
        table.sort(names)
        return names
    end

    local function readData(name)
        if FS then
            local p = pathOf(name)
            local exists = false
            pcall(function() exists = isfile(p) end)
            if exists then
                local ok, txt = pcall(readfile, p)
                if ok and type(txt) == "string" then
                    local ok2, data = pcall(function() return HttpService:JSONDecode(txt) end)
                    if ok2 and type(data) == "table" then return data end
                end
            end
        end
        return CONFIG.mem[name]
    end

    local function refreshUI()
        for _, fn in ipairs(UIBIND) do pcall(fn) end
    end

    local function saveConfig(raw)
        local name = cleanName(raw)
        if name == "" then
            setStatus("имя пустое · сохранение отменено", "bad")
            UIX.notify("сохранение отменено", "имя конфига пустое", "bad")
            return
        end
        local data = snapshot()
        local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
        if not ok or type(encoded) ~= "string" then
            setStatus("не удалось собрать конфиг", "bad")
            UIX.notify("ошибка конфига", "не удалось собрать данные", "bad")
            return
        end
        if FS then
            ensureDir()
            if not pcall(writefile, pathOf(name), encoded) then
                setStatus("запись не удалась · " .. name, "bad")
                UIX.notify("запись не удалась", name .. " · проверь папку Quoin", "bad")
                return
            end
        else
            CONFIG.mem[name] = data
        end
        CONFIG.current = name
        if nameBox then nameBox.Text = name end
        refreshFiles()
        setStatus((FS and "сохранён · " or "в памяти · ") .. name, "good")
        UIX.notify("конфиг сохранён", name .. (FS and " · файл" or " · память сессии"), "good")
    end

    local function loadConfig(raw)
        local name = cleanName(raw)
        if name == "" then
            setStatus("имя пустое · загрузка отменена", "bad")
            UIX.notify("загрузка отменена", "имя конфига пустое", "bad")
            return
        end
        local data = readData(name)
        if type(data) ~= "table" then
            refreshFiles()
            setStatus("не найден · " .. name, "bad")
            UIX.notify("конфиг не найден", name .. " · список обновлён", "bad")
            return
        end
        local applied, skipped = 0, 0
        for _, e in ipairs(SPEC) do
            local v = data[e.key]
            if v ~= nil then
                if applyValue(e, v) then
                    applied = applied + 1
                else
                    skipped = skipped + 1
                end
            end
        end
        refreshUI()
        CONFIG.current = name
        if nameBox then nameBox.Text = name end
        refreshFiles()
        setStatus("загружен · " .. name .. " · " .. applied
            .. (skipped > 0 and (" · пропуск " .. skipped) or ""), "good")
        UIX.notify("конфиг загружен", name .. " · применено " .. applied
            .. (skipped > 0 and (" · пропуск " .. skipped) or ""), "good")
    end

    local function deleteConfig(raw)
        local name = cleanName(raw)
        if name == "" then
            setStatus("имя пустое · удаление отменено", "bad")
            UIX.notify("удаление отменено", "имя конфига пустое", "bad")
            return
        end
        local removed = false
        if FS and delfile then
            local p = pathOf(name)
            local exists = false
            pcall(function() exists = isfile(p) end)
            if exists then removed = pcall(delfile, p) end
        end
        if CONFIG.mem[name] then
            CONFIG.mem[name] = nil
            removed = true
        end
        refreshFiles()
        if removed then
            setStatus("удалён · " .. name, "warn")
            UIX.notify("конфиг удалён", name .. " · список обновлён", "warn")
        else
            setStatus("не найден · " .. name, "bad")
            UIX.notify("удаление не прошло", name .. " · конфиг не найден", "bad")
        end
    end

    addTab("Configs", "configs", 6)
    local cp = page("Configs")
    local storageCard, storageBody = addCard(cp, "хранилище", "папка · файлы · память", 156)
    UIX.badge(storageCard, FS and "fs" or "mem", FS and C.accent or C.accent2, 34,
        UDim2.new(1, -44, 0, 8), 7)
    local storageRow = new("Frame", {
        Size = UDim2.new(1, -4, 0, 92), BackgroundTransparency = 1,
        LayoutOrder = 1, ZIndex = 6,
    }, storageBody)
    UIX.fileStack(storageRow, 34, C.accent2, UDim2.new(0, 4, 0, 8), 7)
    new("TextLabel", {
        Size = UDim2.new(1, -150, 0, 12), Position = UDim2.new(0, 54, 0, 8),
        BackgroundTransparency = 1, Text = "ПАПКА КОНФИГОВ",
        Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, storageRow)
    local storagePath = new("TextLabel", {
        Size = UDim2.new(1, -150, 0, 16), Position = UDim2.new(0, 53, 0, 22),
        BackgroundTransparency = 1, Text = FS and DIR or "память сессии",
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, storageRow)
    UIX.gradient(storagePath, { { 0, C.fg }, { 0.7, C.fg }, { 1, C.mut } }, 0,
        { { 0, 0 }, { 0.75, 0 }, { 1, 0.25 } })
    new("TextLabel", {
        Size = UDim2.new(1, -150, 0, 12), Position = UDim2.new(0, 54, 0, 43),
        BackgroundTransparency = 1, Text = FS and "json · utf8 · автоматическая папка" or "файлы недоступны · только сессия",
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, storageRow)
    UIX.keycap(storageRow, "JSON", C.accent2, UDim2.new(0, 54, 0, 62), 8)
    UIX.pill(storageRow, FS and "folder ready" or "memory only", FS and C.accent or C.accent2,
        86, 16, UDim2.new(0, 108, 0, 63), 8)
    local countTile, countLbl = UIX.statTile(storageRow, "конфиги", "0", C.accent,
        UDim2.new(1, -92, 0, 8), UDim2.fromOffset(84, 52), 7)
    countTile.Position = UDim2.new(1, -92, 0, 8)
    CONFIG.countLbl = countLbl
    local storageLine = UIX.hline(storageRow, UDim2.new(0, 54, 0, 84),
        UDim2.new(1, -158, 0, 1), C.line, 0.45, 7)
    UIX.gradient(storageLine, { { 0, C.accent }, { 0.4, C.line }, { 1, C.bg } }, 0,
        { { 0, 0.45 }, { 0.4, 0.35 }, { 1, 1 } })
    addSection(cp, "files")
    nameBox = addText(cp, "имя конфига", CONFIG.current, "main", function(v)
        CONFIG.current = v
    end)
    new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 16), BackgroundTransparency = 1,
        Text = FS and ("папка · " .. DIR) or "файлы недоступны · конфиги в памяти",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = nextOrder(), ZIndex = 6,
    }, cp)
    refreshFiles = function()
        if not nameBox then return end
        for _, row in ipairs(CONFIG.rows) do
            pcall(function() row:Destroy() end)
        end
        CONFIG.rows = {}
        local names = configNames()
        if CONFIG.countLbl then CONFIG.countLbl.Text = tostring(#names) end
        if #names == 0 then
            local empty = new("Frame", {
                Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = C.row,
                BackgroundTransparency = 0.72, BorderSizePixel = 0,
                LayoutOrder = nextOrder(), ZIndex = 5,
            }, cp)
            round(empty, 9)
            edge(empty, C.line, 1, 0.55)
            UIX.gradient(empty, { { 0, C.row }, { 0.6, C.bg2 }, { 1, C.bg } }, 90,
                { { 0, 0.4 }, { 0.6, 0.15 }, { 1, 0.7 } })
            UIX.corners(empty, 8, 10, C.accent, 0.82, 7)
            UIX.fileStack(empty, 26, C.accent2, UDim2.new(0, 16, 0.5, -17), 6)
            new("TextLabel", {
                Size = UDim2.new(1, -82, 0, 16), Position = UDim2.new(0, 54, 0, 18),
                BackgroundTransparency = 1, Text = "пока пусто",
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.fg,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, empty)
            new("TextLabel", {
                Size = UDim2.new(1, -82, 0, 26), Position = UDim2.new(0, 54, 0, 36),
                BackgroundTransparency = 1, Text = "сохрани первый конфиг · имя в поле выше",
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.faint,
                TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7,
            }, empty)
            UIX.pill(empty, "empty", C.mut, 46, 16, UDim2.new(1, -56, 0, 10), 7)
            CONFIG.rows[1] = empty
            return
        end
        for _, name in ipairs(names) do
            local active = name == CONFIG.current
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.row,
                BackgroundTransparency = active and 0.62 or 0.84, BorderSizePixel = 0,
                LayoutOrder = nextOrder(), ZIndex = 5,
            }, cp)
            round(row, 8)
            edge(row, active and C.accent or C.line, 1, active and 0.68 or 0.82)
            UIX.gradient(row, active
                and { { 0, C.accent }, { 0.4, C.row }, { 1, C.bg } }
                or { { 0, C.row }, { 0.6, C.bg2 }, { 1, C.bg } }, 90,
                active and { { 0, 0.9 }, { 0.3, 0.78 }, { 1, 0.35 } }
                or { { 0, 0.42 }, { 0.6, 0.16 }, { 1, 0.72 } })
            local bar = UIX.stateBar(row, 42, active and C.accent or C.accent2)
            bar.BackgroundTransparency = active and 0.2 or 0.72
            UIX.fileStack(row, 13, active and C.accent or C.faint,
                UDim2.new(0, 13, 0, 15), 6)
            local nameLbl = new("TextLabel", {
                Size = UDim2.new(1, -150, 0, 18), Position = UDim2.new(0, 38, 0, 7),
                BackgroundTransparency = 1, Text = name,
                Font = active and Enum.Font.GothamBold or Enum.Font.Gotham,
                TextSize = 13, TextColor3 = active and C.fg or C.mut,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
            }, row)
            local sub = new("TextLabel", {
                Size = UDim2.new(1, -150, 0, 12), Position = UDim2.new(0, 38, 0, 24),
                BackgroundTransparency = 1,
                Text = active and "активный · применён" or "нажми чтобы загрузить",
                Font = Enum.Font.Gotham, TextSize = 9,
                TextColor3 = active and C.accent or C.faint,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
            }, row)
            local mark = UIX.dot(row, 5, active and C.accent or C.faint,
                UDim2.new(1, -72, 0.5, -2.5), active and 0.05 or 0.6, 7)
            local del = new("TextButton", {
                Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -38, 0.5, -13),
                BackgroundColor3 = C.bg, BackgroundTransparency = 0.4,
                Text = "×", Font = Enum.Font.GothamBold, TextSize = 14,
                TextColor3 = C.hurt, BorderSizePixel = 0,
                AutoButtonColor = false, ZIndex = 8,
            }, row)
            round(del, 6)
            local delStroke = edge(del, C.hurt, 1, 0.78)
            UIX.press(del, C.hurt)
            UIX.attach(del, "удалить · " .. name)
            local open = new("TextButton", {
                Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, ZIndex = 7,
            }, row)
            UIX.press(open, C.accent)
            UIX.attach(open, name .. (active and " · активный конфиг" or " · нажми чтобы загрузить"))
            UIX.hoverSweep(row, active and C.accent or C.accent2)
            track(open.MouseEnter:Connect(function()
                tween(row, TW.fast, { BackgroundTransparency = active and 0.4 or 0.6 })
                tween(bar, TW.fast, { BackgroundTransparency = 0.3 })
                tween(nameLbl, TW.fast, { TextColor3 = C.fg })
            end))
            track(open.MouseLeave:Connect(function()
                tween(row, TW.fast, { BackgroundTransparency = active and 0.62 or 0.84 })
                tween(bar, TW.fast, { BackgroundTransparency = active and 0.2 or 0.72 })
                tween(nameLbl, TW.fast, { TextColor3 = active and C.fg or C.mut })
            end))
            track(del.MouseEnter:Connect(function()
                tween(del, TW.fast, { BackgroundTransparency = 0.05, TextColor3 = C.fg })
                tween(delStroke, TW.fast, { Transparency = 0.4 })
            end))
            track(del.MouseLeave:Connect(function()
                tween(del, TW.fast, { BackgroundTransparency = 0.4, TextColor3 = C.hurt })
                tween(delStroke, TW.fast, { Transparency = 0.78 })
            end))
            track(open.MouseButton1Click:Connect(function()
                nameBox.Text = name
                task.defer(function() loadConfig(name) end)
            end))
            track(del.MouseButton1Click:Connect(function()
                nameBox.Text = name
                task.defer(function() deleteConfig(name) end)
            end))
            CONFIG.rows[#CONFIG.rows + 1] = row
        end
    end

    addAction(cp, "сохранить", function() saveConfig(nameBox.Text) end, false, true)
    addAction(cp, "загрузить", function() loadConfig(nameBox.Text) end)
    addAction(cp, "удалить", function() deleteConfig(nameBox.Text) end, true)
    addAction(cp, "обновить список", function()
        refreshFiles()
        setStatus("список обновлён", nil)
    end)
    addSection(cp, "state")
    statusCard = new("Frame", {
        Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = C.row,
        BackgroundTransparency = 0.62, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), ZIndex = 5,
    }, cp)
    round(statusCard, 8)
    statusStroke = edge(statusCard, C.line, 1, 0.72)
    UIX.gradient(statusCard, { { 0, C.row }, { 0.55, C.bg2 }, { 1, C.bg } }, 90,
        { { 0, 0.4 }, { 0.55, 0.15 }, { 1, 0.7 } })
    UIX.stateBar(statusCard, 48, C.mut)
    statusDot = UIX.dot(statusCard, 6, C.mut, UDim2.new(0, 14, 0.5, -3), 0.5, 6)
    table.insert(UIX.pulses, {
        obj = statusDot, prop = "BackgroundTransparency",
        base = 0.35, amp = 0.16, speed = 1.8, phase = 1.2,
    })
    statusLbl = new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 16), Position = UDim2.new(0, 28, 0, 8),
        BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.mut,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
    }, statusCard)
    new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 12), Position = UDim2.new(0, 28, 0, 25),
        BackgroundTransparency = 1, Text = "журнал операций · файлы и память",
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.faint,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, statusCard)
    local statusTag = UIX.badge(statusCard, FS and "fs" or "mem", C.accent2, 34,
        UDim2.new(1, -44, 0, 7), 6)
    UIX.attach(statusTag, FS and "конфиги пишутся в папку" or "конфиги живут в памяти сессии")
    addSection(cp, "saved")
    refreshFiles()
    setStatus(FS and "сохранение · загрузка · удаление" or "память сессии · файлы недоступны", nil)
end
buildConfigs()

selectPage("Main")

track(b.RenderStepped:Connect(function(dt)
    if not isOpen then
        FX.acc = 0
        return
    end
    if FX.perfWarm > 0 then
        FX.perfWarm = FX.perfWarm - dt
        FX.perfTimer, FX.perfSum, FX.perfN = 0, 0, 0
    else
        FX.perfTimer = FX.perfTimer + dt
        FX.perfSum = FX.perfSum + dt
        FX.perfN = FX.perfN + 1
        if FX.perfTimer >= 2.5 then
            local avg = FX.perfSum / math.max(FX.perfN, 1)
            FX.perfTimer, FX.perfSum, FX.perfN = 0, 0, 0
            if FX.auto and not PERF.on then
                if avg > 1 / 45 and FX.level > 0 then
                    FX.applyQuality(FX.level - 1)
                    FX.good = 0
                elseif avg < 1 / 55 and FX.level < 2 then
                    FX.good = FX.good + 1
                    if FX.good >= 3 then
                        FX.applyQuality(FX.level + 1)
                        FX.good = 0
                    end
                else
                    FX.good = 0
                end
            end
        end
    end
    FX.acc = FX.acc + dt
    if FX.acc < FX.tick then return end
    local step = math.min(FX.acc, 0.1)
    FX.acc = 0
    local now = os.clock()
    FX.tickN = FX.tickN + 1
    UIX.step(now, step)

    FX.animClock = FX.animClock + step
    if FX.animClock >= 0.1 then
        FX.animClock = 0
        if FX.santa and FX.level > 0 then
            FX.santa.Rotation = math.sin(now * 1.25) * 1.8
            FX.santa.Position = UDim2.new(0.5, 0, 0, 6 + math.sin(now * 0.9) * 0.8)
        end
    end
    local ss = FX.santaSnow
    if ss and ss.layer.Visible and ss.limit > 0 then
        for i = 1, ss.limit do
            local p = ss.items[i]
            p.age = p.age + step
            p.vy = p.vy + p.g * step
            p.x = p.x + p.vx * step + math.sin(now * 0.9 + p.phase) * p.sway * step
            p.y = p.y + p.vy * step
            if p.age >= p.life or p.y > ss.yMax or p.x < ss.xMin or p.x > ss.xMax then
                ss.spawn(p)
            end
            p.f.Position = UDim2.fromScale(p.x, p.y)
            local fadeIn = math.min(1, p.age / 0.4)
            local fadeOut = math.min(1, math.max(0, (p.life - p.age) / 0.8))
            local alpha = 1 - (1 - p.base) * fadeIn * fadeOut
            if math.abs(alpha - p.ta) > 0.035 then
                p.ta = alpha
                p.f.BackgroundTransparency = alpha
            end
        end
    end

    if DUST.on then
        for i = 1, DUST.limit do
            local p = DUST.items[i]
            p.y = p.y + p.speed * step
            p.x = p.x + p.drift * step + math.sin(now * 0.6 + p.phase) * p.sway * step
            if p.y > 1.02 then
                p.y = -0.02
                p.x = math.random()
            end
            if p.x < -0.02 then p.x = 1.02 elseif p.x > 1.02 then p.x = -0.02 end
            p.dot.Position = UDim2.fromScale(p.x, p.y)
        end
    end
end))

local dragging, dragStart, dragPos
track(header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = inp.Position
        dragPos = root.Position
    end
end))
track(c.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end))
track(c.InputChanged:Connect(function(inp)
    if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local dx = inp.Position - dragStart
        root.Position = UDim2.new(
            dragPos.X.Scale, dragPos.X.Offset + dx.X,
            dragPos.Y.Scale, dragPos.Y.Offset + dx.Y
        )
    end
end))

local grip = new("TextButton", {
    Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -22, 1, -22),
    BackgroundTransparency = 1, Text = "⌟", Font = Enum.Font.Gotham,
    TextSize = 14, TextColor3 = C.faint, AutoButtonColor = false, ZIndex = 9,
}, panel)
local resizing, resizeStart, resizeSize, resizePos
track(grip.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = true
        resizeStart = inp.Position
        resizeSize = root.Size
        resizePos = root.Position
    end
end))
track(c.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
end))
track(c.InputChanged:Connect(function(inp)
    if resizing and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local dx = inp.Position - resizeStart
        local w = math.clamp(resizeSize.X.Offset + dx.X, 520, 920)
        local h = math.clamp(resizeSize.Y.Offset + dx.Y, 360, 720)
        root.Size = UDim2.fromOffset(w, h)
        root.Position = UDim2.new(
            resizePos.X.Scale, resizePos.X.Offset + (w - resizeSize.X.Offset) / 2,
            resizePos.Y.Scale, resizePos.Y.Offset + (h - resizeSize.Y.Offset) / 2
        )
    end
end))

track(c.InputBegan:Connect(function(inp, gp)
    if gp or capturing or c:GetFocusedTextBox() then return end
    if inp.KeyCode == a22.a28 then
        setOpen(not isOpen)
    elseif inp.KeyCode == Enum.KeyCode.E then
        a13.a16 = not a13.a16
        flySw.set(a13.a16)
        if a13.a16 then a97() else a95() end
    elseif inp.KeyCode == Enum.KeyCode.N then
        a13.a15 = not a13.a15
        noclipSw.set(a13.a15)
        if not a13.a15 and g.Character then
            for _, p in ipairs(g.Character:GetDescendants()) do
                if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
            end
        end
    elseif inp.KeyCode == Enum.KeyCode.Delete then
        fullUnload()
    end
end))

setOpen(true)

-- ===== MOD WARNING =====
local modGui = track_gui(new("ScreenGui", {
    Name = "QuoinMods", ResetOnSpawn = false, DisplayOrder = 900,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, h))

local modToast
local function showModToast(title, names)
    if modToast then pcall(function() modToast:Destroy() end) end
    local box = new("Frame", {
        Size = UDim2.fromOffset(460, 118),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(22, 10, 19),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
    }, modGui)
    round(box, 10)
    local st = edge(box, Color3.fromRGB(255, 128, 178), 1, 1)
    local line = new("Frame", {
        Size = UDim2.new(1, -24, 0, 2), Position = UDim2.new(0, 12, 0, 10),
        BackgroundColor3 = Color3.fromRGB(255, 128, 178), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 3,
    }, box)
    round(line, 1)
    local titleLbl = new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 24), Position = UDim2.new(0, 12, 0, 18),
        BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold,
        TextSize = 16, TextColor3 = Color3.fromRGB(255, 154, 192),
        TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
    }, box)
    local namesLbl = new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 60), Position = UDim2.new(0, 12, 0, 48),
        BackgroundTransparency = 1, Text = names, Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.fg, TextTransparency = 1, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 3,
    }, box)
    modToast = box
    local fin = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    tween(box, fin, { BackgroundTransparency = 0.12 })
    tween(st, fin, { Transparency = 0.25 })
    tween(line, fin, { BackgroundTransparency = 0.2 })
    tween(titleLbl, fin, { TextTransparency = 0 })
    tween(namesLbl, fin, { TextTransparency = 0 })
    task.delay(6, function()
        if not box.Parent then return end
        local out = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        tween(box, out, { BackgroundTransparency = 1 })
        tween(st, out, { Transparency = 1 })
        tween(line, out, { BackgroundTransparency = 1 })
        tween(titleLbl, out, { TextTransparency = 1 })
        tween(namesLbl, out, { TextTransparency = 1 })
        task.delay(0.4, function()
            if modToast == box then modToast = nil end
            pcall(function() box:Destroy() end)
        end)
    end)
end

local function modsOnline()
    local list = {}
    for _, plr in ipairs(a:GetPlayers()) do
        if modPlayer(plr) then list[#list + 1] = plr.Name end
    end
    return list
end

local modsNow = modsOnline()
if #modsNow > 0 then
    showModToast("МОДЕРАТОР НА СЕРВЕРЕ", table.concat(modsNow, ", "))
end
track(a.PlayerAdded:Connect(function(plr)
    if modPlayer(plr) then
        task.delay(0.4, function()
            showModToast("МОДЕРАТОР ЗАШЁЛ НА СЕРВЕР", plr.Name)
        end)
    end
end))

-- ===== FIGHTFX =====
task.spawn(function()
    local a529
    for _ = 1, 40 do
        local a530, a531 = pcall(getgc, true)
        if a530 and type(a531) == "table" then
            for _, a532 in pairs(a531) do
                if type(a532) == "table"
                    and type(rawget(a532, "splatter")) == "function"
                    and type(rawget(a532, "onHurt")) == "function"
                    and type(rawget(a532, "knockout")) == "function"
                    and type(rawget(a532, "groundBlood")) == "function" then
                    a529 = a532; break
                end
            end
        end
        if a529 then break end
        task.wait(0.25)
    end
    if not a529 then return end
    a529.splatter = function() end
    a529.knockout = function() end
    a529.onHurt = function(a533, a534, a535, a536)
        if a535 == "block" then a529.flash(Color3.fromRGB(230, 225, 210), 0.18, 0.18); return end
        if a535 == "parry" then a529.flash(Color3.fromRGB(240, 220, 160), 0.25, 0.3); return end
        a529.flash(Color3.fromRGB(120, 6, 4), 0.25, 0.3)
    end
    for _, cc in ipairs(f:GetChildren()) do
        if cc:IsA("BlurEffect") and cc.Name == "KazanHitBlur" then cc.Size = 0 end
        if cc:IsA("BlurEffect") and cc.Name == "KazanKoBlur" then cc.Size = 0; cc.Enabled = false end
        if cc:IsA("ColorCorrectionEffect") and cc.Name == "KazanHitCC" then cc.Saturation = 0; cc.Contrast = 0; cc.Enabled = false end
        if cc:IsA("ColorCorrectionEffect") and cc.Name == "KazanKoCC" then cc.Enabled = false end
    end
end)
