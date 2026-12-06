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
local CLEANUP = { conns = {}, guis = {}, draws = {} }
local function track(conn) table.insert(CLEANUP.conns, conn) return conn end
local function track_gui(gui) table.insert(CLEANUP.guis, gui) return gui end
local function track_draw(draw) table.insert(CLEANUP.draws, draw) return draw end

local function unload()
    for _, cn in ipairs(CLEANUP.conns) do pcall(function() cn:Disconnect() end) end
    for _, gu in ipairs(CLEANUP.guis) do pcall(function() gu:Destroy() end) end
    for _, dr in ipairs(CLEANUP.draws) do pcall(function() dr:Remove() end) end
    CLEANUP.conns, CLEANUP.guis, CLEANUP.draws = {}, {}, {}
    
    -- Удаляем ESP (Highlight + Billboard) у всех игроков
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
    
    -- Отключаем Fly и возвращаем коллизию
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
local a22={a23=false,a24=300,a25=220,a26=1200,a27=Enum.KeyCode.Q,a28=Enum.KeyCode.RightShift,a29="Head",a30=1200,a31=0.0,a32=true,a33=true,a34="Nearest",a35=false,a36=300,a37=false}
local a38={a39=false,a40=500,a41=500,a42=false,a43=true,a44=0.15,a45=0.0,a46=true,a47=false,a48=false}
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
local a129={}
local function a130(a131)if a131==g then return false end if not a13.a17 then return false end local a132=a74(a131)if a73 then return true end if a132==nil or a70[a132]==nil then return false end return a70[a132]==true end
local function a133(a134)local a135=a129[a134]if not a135 then return end if a135.conn then a135.conn:Disconnect()end if a135.highlight then a135.highlight:Destroy()end if a135.billboard then a135.billboard:Destroy()end a129[a134]=nil end
local function a136(a137)a133(a137)local a138=a137.Character if not a138 then return end local a139=a138:FindFirstChild("Head")if not a139 then return end local a140=a74(a137)local a141=a77(a140)if a79(a137)then a141=Color3.fromRGB(230,90,100)end local a142=a140 and(a137.Name.." ["..a140.."]")or a137.Name local a143=Instance.new("Highlight")a143.FillColor=a141 a143.FillTransparency=.7 a143.OutlineColor=a141 a143.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop a143.Parent=a138 local a144=Instance.new("BillboardGui")a144.Size=UDim2.fromOffset(120,30)a144.StudsOffset=Vector3.new(0,2.2,0)a144.AlwaysOnTop=true a144.Parent=a139 local a145=Instance.new("TextLabel")a145.Size=UDim2.new(1,0,0,12)a145.BackgroundTransparency=1 a145.Text=a142 a145.TextColor3=a141 a145.TextStrokeTransparency=.3 a145.Font=Enum.Font.GothamBold a145.TextSize=10 a145.Parent=a144 local a146=Instance.new("Frame")a146.Size=UDim2.new(.8,0,0,3)a146.Position=UDim2.new(.1,0,0,15)a146.BackgroundColor3=Color3.fromRGB(30,30,30)a146.BorderSizePixel=0 a146.Parent=a144 Instance.new("UICorner",a146).CornerRadius=UDim.new(1,0)local a147=Instance.new("Frame")a147.Size=UDim2.new(1,0,1,0)a147.BackgroundColor3=Color3.fromRGB(70,200,110)a147.BorderSizePixel=0 a147.Parent=a146 Instance.new("UICorner",a147).CornerRadius=UDim.new(1,0)local a148=Instance.new("TextLabel")a148.Size=UDim2.new(1,0,0,10)a148.Position=UDim2.new(0,0,0,19)a148.BackgroundTransparency=1 a148.Text="100"a148.TextColor3=Color3.fromRGB(255,255,255)a148.TextStrokeTransparency=.3 a148.Font=Enum.Font.GothamBold a148.TextSize=9 a148.Parent=a144 a129[a137]={highlight=a143,billboard=a144,name_lbl=a145,hp_fill=a147,hp_lbl=a148,hp_bar=a146}a129[a137].conn=track(a137.CharacterAdded:Connect(function()task.wait(.3)if a130(a137)then a136(a137)end end))end
local function a149(a150)local a151=a129[a150]if not a151 then return end if not a130(a150)then if a151.highlight then a151.highlight.Enabled=false end if a151.billboard then a151.billboard.Enabled=false end return end local a152=a150.Character if not a152 then a133(a150)return end local a153=a152:FindFirstChild("Head")if not a153 then a133(a150)return end local a154=a152:FindFirstChildOfClass("Humanoid")if not a154 then return end local a155=a74(a150)local a156=a77(a155)if a79(a150)then a156=Color3.fromRGB(230,90,100)end a151.highlight.Enabled=true a151.billboard.Enabled=a13.a18 or a13.a19 a151.highlight.FillColor=a156 a151.highlight.OutlineColor=a156 a151.name_lbl.Text=a155 and(a150.Name.." ["..a155.."]")or a150.Name a151.name_lbl.TextColor3=a156 a151.name_lbl.Visible=a13.a19 local a157=math.clamp(a154.Health/math.max(a154.MaxHealth,1),0,1)a151.hp_fill.Size=UDim2.new(a157,0,1,0)a151.hp_fill.BackgroundColor3=a157>.5 and Color3.fromRGB(70,200,110)or(a157>.25 and Color3.fromRGB(230,190,70)or Color3.fromRGB(220,70,70))a151.hp_lbl.Text=tostring(math.floor(a154.Health))a151.hp_bar.Visible=a13.a18 a151.hp_lbl.Visible=a13.a18 end
task.spawn(function()while task.wait(.25)do if a13.a17 then for _,a158 in ipairs(a:GetPlayers())do if a158~=g then if not a129[a158]then if a130(a158)then a136(a158)end else a149(a158)end end end else for _,a159 in pairs(a129)do if a159.highlight then a159.highlight.Enabled=false end if a159.billboard then a159.billboard.Enabled=false end end end end end)
track(a.PlayerRemoving:Connect(a133))
local a160={}
local function a161(a162)local a163=a160[a162]if not a163 then return end if a163.conn then a163.conn:Disconnect()end if a163.box then pcall(function()a163.box:Remove()end)end if a163.name then pcall(function()a163.name:Remove()end)end a160[a162]=nil end
local function a164(a165)a161(a165)local a166=track_draw(Drawing.new("Square"))a166.Visible=false a166.Color=a77(a74(a165))a166.Thickness=1 a166.Filled=false local a167=track_draw(Drawing.new("Text"))a167.Visible=false a167.Center=true a167.Outline=true a167.OutlineColor=Color3.new(0,0,0)a167.Size=14 a167.Font=2 a167.Color=a77(a74(a165))a167.Text=a165.Name a160[a165]={box=a166,name=a167}a160[a165].conn=track(b.RenderStepped:Connect(function()if not a13.a17 or not a13.a20 then a166.Visible=false a167.Visible=false return end if not a130(a165)then a166.Visible=false a167.Visible=false return end local a168=a165.Character if a168 and a168:FindFirstChild("HumanoidRootPart")then local a169=a168.HumanoidRootPart local a170,a171=workspace.CurrentCamera:WorldToViewportPoint(a169.Position)if a171 then local a172=workspace.CurrentCamera:WorldToViewportPoint(a169.Position+Vector3.new(0,3,0))local a173=workspace.CurrentCamera:WorldToViewportPoint(a169.Position-Vector3.new(0,3.5,0))local a174=math.abs(a172.Y-a173.Y)local a175=a174*.6 local a176=a170.X-a175/2 local a177=a170.Y-a174/2 a166.Size=Vector2.new(a175,a174)a166.Position=Vector2.new(a176,a177)local a178=a74(a165)a166.Color=a79(a165)and Color3.fromRGB(230,90,100)or a77(a178)a166.Visible=true if a13.a19 then a167.Visible=true a167.Color=a166.Color a167.Text=a178 and(a165.Name.." ["..a178.."]")or a165.Name a167.Position=Vector2.new(a170.X,a177-16)else a167.Visible=false end else a166.Visible=false a167.Visible=false end else a166.Visible=false a167.Visible=false end end))end
for _,a179 in ipairs(a:GetPlayers())do if a179~=g then a164(a179)end end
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
track(c.InputBegan:Connect(function(a236,a237)if a237 then return end if a236.KeyCode==a22.a27 then a67=true end end))
track(c.InputEnded:Connect(function(a238)if a238.KeyCode==a22.a27 then a67=false a201()end end))
local a239=track_draw(Drawing.new("Circle"))a239.Thickness=1.5 a239.Transparency=.7 a239.Color=Color3.fromRGB(120,210,150)a239.Filled=false a239.NumSides=64 a239.Visible=false
track(b.RenderStepped:Connect(function()if not a22.a37 or not a22.a23 then a239.Visible=false return end local a240=workspace.CurrentCamera if not a240 then a239.Visible=false return end a239.Visible=true a239.Position=Vector2.new(a240.ViewportSize.X/2,a240.ViewportSize.Y/2)a239.Radius=a22.a25 end))
local a241={"fire","reload","onFx","init","setAim","getAmmo"}
local function a242()local a243,a244=pcall(getgc,true)if not a243 or type(a244)~="table"then return nil end for _,a245 in pairs(a244)do if type(a245)=="table"then local a246=true for _,a247 in ipairs(a241)do if type(rawget(a245,a247))~="function"then a246=false break end end if a246 then return a245 end end end end
local a248=a242()
local a249=RaycastParams.new()a249.FilterType=Enum.RaycastFilterType.Exclude a249.IgnoreWater=true
local function a250(a251)if not a38.a42 then return true end local a252=workspace.CurrentCamera if not a252 then return false end local a253={g.Character,a252}for _,a254 in ipairs(a251.Parent:GetDescendants())do if a254~=a251 and a254:IsA("BasePart")then table.insert(a253,a254)end end a249.FilterDescendantsInstances=a253 local a255=workspace:Raycast(a252.CFrame.Position,a251.Position-a252.CFrame.Position,a249)if not a255 then return true end return a255.Instance and a255.Instance:IsDescendantOf(a251.Parent)end
local function a256(a257)return a257.Position+Vector3.new(0,a38.a45-a38.a44,0)end
local function a258(a259)if a259==g then return false end if a65 and a63[a259.Name]then return false end if a79(a259)then return false end if not a38.a46 then return true end if g.Team and a259.Team and g.Team==a259.Team then return false end return true end
local function a260()local a261=workspace.CurrentCamera if not a261 then return nil end local a262=a261.CFrame.Position local a263=Vector2.new(a261.ViewportSize.X/2,a261.ViewportSize.Y/2)local a264,a265=nil,math.huge for _,a266 in ipairs(a:GetPlayers())do if a258(a266)then local a267=a266.Character local a268=a267 and a267:FindFirstChild("Head")if a268 then local a269=a267:FindFirstChildOfClass("Humanoid")if a269 and a269.Health>0 and a250(a268)then local a270=a256(a268)local a271=(a270-a262).Magnitude if a271<=a38.a40 then local a272,a273=a261:WorldToViewportPoint(a270)if a273 and a272.Z>0 then local a274=(Vector2.new(a272.X,a272.Y)-a263).Magnitude if a274<=a38.a41 and a274<a265 then a264,a265=a268,a274 end end end end end end end return a264 end
local a275=false
local function a276()if not a248 or not a248.fire or a275 then return end a275=true local a277=a248.fire a248.fire=function(...)if not a38.a39 then return a277(...)end local a278=a260()if not a278 then return a277(...)end local a279=workspace.CurrentCamera if not a279 then return a277(...)end local a280=a279.CFrame local a281=a280.Position local a282=(a256(a278)-a281).Unit pcall(function()a279.CFrame=CFrame.lookAt(a281,a281+a282)end)local a283,a284=pcall(a277,...)if a38.a43 then pcall(function()a279.CFrame=a280 end)end if not a283 then warn("[казахи-боги-headshot] fire error:",a284)end end end
a276()
task.spawn(function()while not a248 do a248=a242()if a248 then a276()end task.wait(1)end end)
local a285=track_draw(Drawing.new("Circle"))a285.Thickness=1.5 a285.Transparency=.7 a285.Color=Color3.fromRGB(230,90,100)a285.Filled=false a285.NumSides=64 a285.Visible=false
track(b.RenderStepped:Connect(function()if not a38.a39 or not a38.a47 then a285.Visible=false return end local a286=workspace.CurrentCamera if not a286 then a285.Visible=false return end a285.Visible=true a285.Position=Vector2.new(a286.ViewportSize.X/2,a286.ViewportSize.Y/2)a285.Radius=a38.a41 end))
local a287=track_draw(Drawing.new("Circle"))a287.Thickness=2 a287.Transparency=.85 a287.NumSides=48 a287.Filled=false a287.Color=Color3.fromRGB(230,90,100)a287.Visible=false
local a288=track_draw(Drawing.new("Circle"))a288.Thickness=0 a288.Transparency=.18 a288.NumSides=32 a288.Filled=true a288.Color=Color3.fromRGB(230,90,100)a288.Visible=false
local a289=track_draw(Drawing.new("Text"))a289.Visible=false a289.Center=true a289.Outline=true a289.OutlineColor=Color3.new(0,0,0)a289.Size=13 a289.Font=2 a289.Color=Color3.fromRGB(230,90,100)
local a290=0
track(b.RenderStepped:Connect(function(a291)a290=(a290+a291*2.2)%(math.pi*2)if not a38.a39 or not a38.a48 then a287.Visible=false a288.Visible=false a289.Visible=false return end local a292=a260()if not a292 then a287.Visible=false a288.Visible=false a289.Visible=false return end local a293=workspace.CurrentCamera if not a293 then a287.Visible=false a288.Visible=false a289.Visible=false return end local a294=a256(a292)local a295,a296=a293:WorldToViewportPoint(a294)if not a296 or a295.Z<=0 then a287.Visible=false a288.Visible=false a289.Visible=false return end local a297=(a294-a293.CFrame.Position).Magnitude local a298=math.clamp(1800/math.max(a297,1),10,60)a287.Position=Vector2.new(a295.X,a295.Y)a287.Radius=a298+math.sin(a290)*2 a287.Visible=true a288.Position=Vector2.new(a295.X,a295.Y)a288.Radius=a298-2 a288.Visible=true local a299=a:GetPlayerFromCharacter(a292.Parent)a289.Text=a299 and a299.Name or "TARGET"a289.Position=Vector2.new(a295.X,a295.Y-a298-18)a289.Visible=true end))
local a300={bg0=Color3.fromRGB(15,16,20),bg1=Color3.fromRGB(21,23,29),card=Color3.fromRGB(28,31,39),cardH=Color3.fromRGB(36,40,50),brd=Color3.fromRGB(46,51,64),brdH=Color3.fromRGB(78,86,108),fg=Color3.fromRGB(238,240,246),fgDim=Color3.fromRGB(172,178,194),fgMut=Color3.fromRGB(132,139,158),acc=Color3.fromRGB(122,214,152),accD=Color3.fromRGB(62,132,92),red=Color3.fromRGB(236,110,122)}
local a301={W=660,H=520,SB=172,HH=58,R=10}
local a302={fast=TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),med=TweenInfo.new(.20,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)}
local function a303(a304,a305,a306)local a307=Instance.new(a304)for a308,a309 in pairs(a305 or{})do a307[a308]=a309 end if a306 then a307.Parent=a306 end return a307 end
local function a310(a311,a312)return a303("UICorner",{CornerRadius=UDim.new(0,a312 or a301.R)},a311)end
local function a313(a314,a315,a316)return a303("UIStroke",{Color=a315 or a300.brd,Thickness=a316 or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},a314)end
local function a317(a318,a319)return a303("UIPadding",{PaddingLeft=UDim.new(0,a319),PaddingRight=UDim.new(0,a319),PaddingTop=UDim.new(0,a319),PaddingBottom=UDim.new(0,a319)},a318)end
local a320=track_gui(a303("ScreenGui",{Name="KazakhBogiV49",ResetOnSpawn=false,DisplayOrder=500,IgnoreGuiInset=true,Enabled=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},h))
local a321=a303("Frame",{Name="Root",Size=UDim2.fromOffset(a301.W,a301.H),Position=UDim2.new(.5,-a301.W/2,.5,-a301.H/2),BackgroundTransparency=1,BorderSizePixel=0},a320)a303("UIScale",{Scale=1},a321)
local a322=a303("Frame",{Name="Body",Size=UDim2.fromScale(1,1),BackgroundColor3=a300.bg0,BorderSizePixel=0,ClipsDescendants=true,Active=true},a321)a310(a322,a301.R)a313(a322,a300.brd,1)
local a323=a303("Frame",{Name="Header",Size=UDim2.new(1,0,0,a301.HH),BackgroundColor3=a300.bg1,BorderSizePixel=0,Active=true},a322)a303("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=a300.brd,BorderSizePixel=0},a323)
local a324=a303("Frame",{Size=UDim2.fromOffset(30,30),Position=UDim2.new(0,18,.5,-15),BackgroundColor3=a300.acc,BorderSizePixel=0},a323)a310(a324,8)a303("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="Б",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=a300.bg0},a324)a303("TextLabel",{Size=UDim2.new(0,260,0,20),Position=UDim2.new(0,60,0,12),BackgroundTransparency=1,Text="КАЗАХИ БОГИ",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a323)a303("TextLabel",{Size=UDim2.new(0,320,0,16),Position=UDim2.new(0,60,0,32),BackgroundTransparency=1,Text="v4.9 · ghost + unload",Font=Enum.Font.Gotham,TextSize=12,TextColor3=a300.fgMut,TextXAlignment=Enum.TextXAlignment.Left},a323)
local a325=a303("Frame",{Size=UDim2.fromOffset(96,26),Position=UDim2.new(1,-166,.5,-13),BackgroundColor3=a300.card,BorderSizePixel=0},a323)a310(a325,13)a313(a325,a300.brd,1)
local a326=a303("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(0,12,.5,-4),BackgroundColor3=a300.acc,BorderSizePixel=0},a325)a310(a326,4)a303("TextLabel",{Size=UDim2.new(0,70,1,0),Position=UDim2.new(0,28,0,0),BackgroundTransparency=1,Text="READY",Font=Enum.Font.GothamBold,TextSize=11,TextColor3=a300.fgDim,TextXAlignment=Enum.TextXAlignment.Left},a325)
local a327=a303("TextButton",{Size=UDim2.fromOffset(30,30),Position=UDim2.new(1,-42,.5,-15),BackgroundColor3=a300.card,Text="×",Font=Enum.Font.GothamBold,TextSize=20,TextColor3=a300.fgDim,BorderSizePixel=0,AutoButtonColor=false},a323)a310(a327,8)a313(a327,a300.brd,1)a327.MouseEnter:Connect(function()d:Create(a327,a302.fast,{BackgroundColor3=a300.red,TextColor3=a300.fg}):Play()end)a327.MouseLeave:Connect(function()d:Create(a327,a302.fast,{BackgroundColor3=a300.card,TextColor3=a300.fgDim}):Play()end)
local a328=a303("Frame",{Name="Sidebar",Size=UDim2.new(0,a301.SB,1,-a301.HH-16),Position=UDim2.new(0,10,0,a301.HH+8),BackgroundColor3=a300.bg1,BorderSizePixel=0},a322)a310(a328,10)a313(a328,a300.brd,1)a303("TextLabel",{Size=UDim2.new(1,-24,0,16),Position=UDim2.new(0,14,0,14),BackgroundTransparency=1,Text="NAVIGATION",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=a300.fgMut,TextXAlignment=Enum.TextXAlignment.Left},a328)
local a329=a303("Frame",{Size=UDim2.new(1,-16,1,-48),Position=UDim2.new(0,8,0,38),BackgroundTransparency=1},a328)a303("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},a329)
local a330=a303("Frame",{Name="Content",Size=UDim2.new(1,-a301.SB-32,1,-a301.HH-16),Position=UDim2.new(0,a301.SB+22,0,a301.HH+8),BackgroundTransparency=1},a322)
local a331,a332,a333,a334={},{},{},nil
local a335,a336=nil,nil
local function a337(a338)if a331[a338]then return a331[a338]end local a339=a303("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=a300.brdH,ScrollBarImageTransparency=.2,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false,ClipsDescendants=true},a330)a303("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},a339)a317(a339,2)a331[a338]=a339 a332[a338]={}a335,a336=a339,a338 return a339 end
local function a340(a341)if a334==a341 then return end for a342,a343 in pairs(a331)do if a342~=a341 then a343.Visible=false end end local a344=a337(a341)a344.Visible=true a344.CanvasPosition=Vector2.zero a334=a341 end
local function a345(a346,a347)local a348=a303("TextButton",{Size=UDim2.new(1,0,0,36),BackgroundColor3=a300.bg1,Text="",BorderSizePixel=0,AutoButtonColor=false},a329)a310(a348,8)local a349=a303("Frame",{Size=UDim2.new(0,3,0,18),Position=UDim2.new(0,0,.5,-9),BackgroundColor3=a300.acc,BorderSizePixel=0,BackgroundTransparency=1},a348)a310(a349,2)local a350=a303("TextLabel",{Size=UDim2.fromOffset(20,20),Position=UDim2.new(0,14,.5,-10),BackgroundTransparency=1,Text=a347,Font=Enum.Font.GothamBold,TextSize=15,TextColor3=a300.fgDim},a348)local a351=a303("TextLabel",{Size=UDim2.new(1,-52,1,0),Position=UDim2.new(0,40,0,0),BackgroundTransparency=1,Text=a346,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fgDim,TextXAlignment=Enum.TextXAlignment.Left},a348)
local function a352()d:Create(a348,a302.med,{BackgroundColor3=a300.card}):Play()d:Create(a349,a302.fast,{BackgroundTransparency=0,Size=UDim2.new(0,3,1,0),Position=UDim2.new(0,0,.5,-18)}):Play()d:Create(a351,a302.fast,{TextColor3=a300.fg}):Play()d:Create(a350,a302.fast,{TextColor3=a300.acc}):Play()end
local function a353()d:Create(a348,a302.fast,{BackgroundColor3=a300.bg1}):Play()d:Create(a349,a302.fast,{BackgroundTransparency=1,Size=UDim2.new(0,3,0,18),Position=UDim2.new(0,0,.5,-9)}):Play()d:Create(a351,a302.fast,{TextColor3=a300.fgDim}):Play()d:Create(a350,a302.fast,{TextColor3=a300.fgDim}):Play()end
track(a348.MouseEnter:Connect(function()if a334~=a346 then d:Create(a348,a302.fast,{BackgroundColor3=a300.cardH}):Play()d:Create(a351,a302.fast,{TextColor3=a300.fg}):Play()end end))track(a348.MouseLeave:Connect(function()if a334~=a346 then a353()end end))
track(a348.MouseButton1Click:Connect(function()for a354,a355 in pairs(a333)do if a354~=a346 then a355.off()end end a352()a340(a346)end))a333[a346]={on=a352,off=a353}end
local function a356(a357,a358)local a359=a303("Frame",{Size=UDim2.new(1,0,0,26),BackgroundTransparency=1},a357)local a360=a303("Frame",{Size=UDim2.fromOffset(4,4),Position=UDim2.new(0,2,.5,-2),BackgroundColor3=a300.acc,BorderSizePixel=0},a359)a310(a360,2)a303("TextLabel",{Size=UDim2.new(1,-22,1,0),Position=UDim2.new(0,16,0,0),BackgroundTransparency=1,Text=string.upper(a358),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=a300.fgMut,TextXAlignment=Enum.TextXAlignment.Left},a359)end
local function a361(a362,a363)local a364=a303("Frame",{Size=UDim2.new(1,0,0,a363),BackgroundColor3=a300.card,BorderSizePixel=0,ClipsDescendants=false},a362)a310(a364,8)a313(a364,a300.brd,1)track(a364.MouseEnter:Connect(function()d:Create(a364,a302.fast,{BackgroundColor3=a300.cardH}):Play()local a365=a364:FindFirstChildOfClass("UIStroke")if a365 then d:Create(a365,a302.fast,{Color=a300.brdH}):Play()end end))track(a364.MouseLeave:Connect(function()d:Create(a364,a302.fast,{BackgroundColor3=a300.card}):Play()local a366=a364:FindFirstChildOfClass("UIStroke")if a366 then d:Create(a366,a302.fast,{Color=a300.brd}):Play()end end))if a335 and a336 then table.insert(a332[a336],a364)end return a364 end
local function a367(a368,a369,a370,a371)d:Create(a370,a302.fast,{Position=a371 and UDim2.new(1,-21,.5,-9)or UDim2.new(0,3,.5,-9),BackgroundColor3=a371 and a300.fg or a300.fgDim}):Play()d:Create(a369,a302.fast,{Size=a371 and UDim2.new(1,0,1,0)or UDim2.new(0,0,1,0)}):Play()d:Create(a368,a302.fast,{BackgroundColor3=a371 and a300.accD or a300.bg0}):Play()end
local function a372(a373,a374,a375,a376,a377)local a378=a361(a373,a377 and 48 or 42)a303("TextLabel",{Size=UDim2.new(1,-88,0,a377 and 18 or 42),Position=UDim2.new(0,14,0,a377 and 6 or 0),BackgroundTransparency=1,Text=a374,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a378)if a377 then a303("TextLabel",{Size=UDim2.new(1,-88,0,14),Position=UDim2.new(0,14,0,25),BackgroundTransparency=1,Text=a377,Font=Enum.Font.Gotham,TextSize=11,TextColor3=a300.fgMut,TextXAlignment=Enum.TextXAlignment.Left},a378)end local a379=a303("Frame",{Size=UDim2.fromOffset(46,24),Position=UDim2.new(1,-60,.5,-12),BackgroundColor3=a375()and a300.accD or a300.bg0,BorderSizePixel=0},a378)a310(a379,12)a313(a379,a300.brd,1)local a380=a303("Frame",{Size=a375()and UDim2.new(1,0,1,0)or UDim2.new(0,0,1,0),BackgroundColor3=a300.acc,BorderSizePixel=0},a379)a310(a380,11)local a381=a303("Frame",{Size=UDim2.fromOffset(18,18),Position=a375()and UDim2.new(1,-21,.5,-9)or UDim2.new(0,3,.5,-9),BackgroundColor3=a375()and a300.fg or a300.fgDim,BorderSizePixel=0},a379)a310(a381,9)local a382=a303("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=""},a378)track(a382.MouseButton1Click:Connect(function()local a383=not a375()a376(a383)a367(a379,a380,a381,a383)end))end
local function a384(a385,a386,a387,a388,a389,a390,a391)a391=a391 or 0 local a392=a361(a385,56)a303("TextLabel",{Size=UDim2.new(1,-90,0,20),Position=UDim2.new(0,14,0,7),BackgroundTransparency=1,Text=a386,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a392)local a393=a303("TextLabel",{Size=UDim2.new(0,76,0,20),Position=UDim2.new(1,-90,0,7),BackgroundTransparency=1,Text=tostring(a389()),Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.acc,TextXAlignment=Enum.TextXAlignment.Right},a392)local a394=a303("Frame",{Size=UDim2.new(1,-28,0,5),Position=UDim2.new(0,14,1,-18),BackgroundColor3=a300.bg0,BorderSizePixel=0},a392)a310(a394,2)local a395=a303("Frame",{Size=UDim2.new((a389()-a387)/math.max(1,a388-a387),0,1,0),BackgroundColor3=a300.acc,BorderSizePixel=0},a394)a310(a395,2)local a396=a303("Frame",{Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(a395.Size.X.Scale,0,.5,0),BackgroundColor3=a300.fg,BorderSizePixel=0},a394)a310(a396,7)local a397=false local function a398(a399)local a400=math.clamp((a399-a394.AbsolutePosition.X)/a394.AbsoluteSize.X,0,1)local a401=a387+(a388-a387)*a400 if a391==0 then a401=math.floor(a401+.5)else a401=math.floor(a401*(10^a391)+.5)/(10^a391)end a390(a401)a393.Text=tostring(a401)a395.Size=UDim2.new(a400,0,1,0)a396.Position=UDim2.new(a400,0,.5,0)end local a402=a303("TextButton",{Size=UDim2.new(1,0,1,-30),Position=UDim2.new(0,0,1,-30),BackgroundTransparency=1,Text=""},a392)track(a402.InputBegan:Connect(function(a403)if a403.UserInputType==Enum.UserInputType.MouseButton1 then a397=true a398(a403.Position.X)end end))track(c.InputChanged:Connect(function(a404)if a397 and a404.UserInputType==Enum.UserInputType.MouseMovement then a398(a404.Position.X)end end))track(c.InputEnded:Connect(function(a405)if a405.UserInputType==Enum.UserInputType.MouseButton1 then a397=false end end))end
local function a406(a407,a408,a409,a410)local a411=a361(a407,44)a303("TextLabel",{Size=UDim2.new(1,-150,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,Text=a408,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a411)local a412=a303("TextButton",{Size=UDim2.fromOffset(126,28),Position=UDim2.new(1,-140,.5,-14),BackgroundColor3=a300.bg0,Text=a409().Name,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,BorderSizePixel=0,AutoButtonColor=false},a411)a310(a412,7)a313(a412,a300.brd,1)local a413=false track(a412.MouseButton1Click:Connect(function()a413=true a412.Text="..."d:Create(a412,a302.fast,{BackgroundColor3=a300.accD}):Play()end))track(c.InputBegan:Connect(function(a414,a415)if a413 and not a415 and a414.UserInputType==Enum.UserInputType.Keyboard then a410(a414.KeyCode)a412.Text=a414.KeyCode.Name a413=false d:Create(a412,a302.fast,{BackgroundColor3=a300.bg0}):Play()end end))end
local function a416(a417,a418,a419,a420,a421)local a422=a361(a417,44)a303("TextLabel",{Size=UDim2.new(1,-150,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,Text=a418,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a422)local a423=a303("TextButton",{Size=UDim2.fromOffset(126,28),Position=UDim2.new(1,-140,.5,-14),BackgroundColor3=a300.bg0,Text=a420(),Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,BorderSizePixel=0,AutoButtonColor=false},a422)a310(a423,7)a313(a423,a300.brd,1)local a424,a425=nil,nil local function a426()if a425 then a425:Destroy()a425=nil end a424=false a422.ZIndex=1 end track(a423.MouseButton1Click:Connect(function()if a424 then a426()return end a424=true a422.ZIndex=20 a425=a303("Frame",{Size=UDim2.new(0,126,0,#a419*26+8),Position=UDim2.new(1,-140,1,6),BackgroundColor3=a300.bg1,BorderSizePixel=0,ClipsDescendants=true},a422)a310(a425,7)a313(a425,a300.brdH,1)a303("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder},a425)a317(a425,4)for _,a427 in ipairs(a419)do local a428=a303("TextButton",{Size=UDim2.new(1,0,0,22),BackgroundColor3=a300.card,Text=a427,Font=Enum.Font.Gotham,TextSize=12,TextColor3=a300.fg,BorderSizePixel=0,AutoButtonColor=false},a425)a310(a428,5)track(a428.MouseEnter:Connect(function()a428.BackgroundColor3=a300.cardH end))track(a428.MouseLeave:Connect(function()a428.BackgroundColor3=a300.card end))track(a428.MouseButton1Click:Connect(function()a421(a427)a423.Text=a427 a426()end))end end))end
local function a429(a430,a431,a432,a433,a434)local a435=a361(a430,64)a303("TextLabel",{Size=UDim2.new(1,-24,0,16),Position=UDim2.new(0,14,0,9),BackgroundTransparency=1,Text=a431,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a435)local a436=a303("TextBox",{Size=UDim2.new(1,-28,0,28),Position=UDim2.new(0,14,0,29),BackgroundColor3=a300.bg0,BorderSizePixel=0,Text=a432()or"",PlaceholderText=a434 or"",Font=Enum.Font.Gotham,TextSize=12,TextColor3=a300.fg,PlaceholderColor3=a300.fgMut,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left},a435)a310(a436,6)a313(a436,a300.brd,1)a303("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},a436)track(a436:GetPropertyChangedSignal("Text"):Connect(function()a433(a436.Text)end))end
local function a437(a438,a439,a440,a441)local a442=a361(a438,42)local a443=a303("TextButton",{Size=UDim2.new(1,-8,1,-8),Position=UDim2.new(0,4,0,4),BackgroundColor3=a441 and a300.accD or a300.bg0,Text=a439,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,BorderSizePixel=0,AutoButtonColor=false},a442)a310(a443,6)track(a443.MouseEnter:Connect(function()d:Create(a443,a302.fast,{BackgroundColor3=a441 and a300.acc or a300.cardH,TextColor3=a441 and a300.bg0 or a300.fg}):Play()end))track(a443.MouseLeave:Connect(function()d:Create(a443,a302.fast,{BackgroundColor3=a441 and a300.accD or a300.bg0,TextColor3=a300.fg}):Play()end))track(a443.MouseButton1Click:Connect(function()a440()end))end
a345("Main","◆")a345("Visuals","◉")a345("Aimbot","⌖")a345("Target","◎")a345("Whitelist","★")
local a444=a337("Main")
a356(a444,"General")
a372(a444,"Stamina",function()return a13.a14 end,function(a445)a13.a14=a445 end,"бесконечная выносливость")
a372(a444,"No Fatigue",function()return a59.a60 end,function(a446)a59.a60=a446 a61()end,"сброс Exhausted / Fatigue")
a372(a444,"Noclip",function()return a13.a15 end,function(a447)a13.a15=a447 end,"проход сквозь стены")
a372(a444,"Fly (E)",function()return a13.a16 end,function(a448)a13.a16=a448 end,"полёт по WASD")
a356(a444,"Anti-Stun")
a372(a444,"Anti-Stun",function()return a49.a50 end,function(a449)a49.a50=a449 a53(g.Character)end,"снимает StunUntil")
a437(a444,"Выгрузить скрипт (Unload)",function() unload() end,true)
a444=a337("Visuals")
a356(a444,"ESP")
a372(a444,"ESP вкл",function()return a13.a17 end,function(a450)a13.a17=a450 end)
a372(a444,"Drawing Box",function()return a13.a20 end,function(a451)a13.a20=a451 end)
a372(a444,"Показывать имя",function()return a13.a19 end,function(a452)a13.a19=a452 end)
a372(a444,"Показывать HP",function()return a13.a18 end,function(a453)a13.a18=a453 end)
a356(a444,"Team filter")
do local a454=a361(a444,44)a303("TextLabel",{Size=UDim2.new(1,-150,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,Text="Все команды",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a454)local a455=a303("TextButton",{Size=UDim2.fromOffset(126,28),Position=UDim2.new(1,-140,.5,-14),BackgroundColor3=a300.accD,Text=a73 and"ВКЛ"or"ВЫКЛ",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,BorderSizePixel=0,AutoButtonColor=false},a454)a310(a455,7)a313(a455,a300.brd,1)track(a455.MouseButton1Click:Connect(function()a73=not a73 a455.Text=a73 and"ВКЛ"or"ВЫКЛ"a455.BackgroundColor3=a73 and a300.accD or a300.bg0 end))end
for _,a456 in ipairs(a69)do local a457=a361(a444,40)local a458=a303("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(0,14,.5,-4),BackgroundColor3=a77(a456),BorderSizePixel=0},a457)a310(a458,4)a303("TextLabel",{Size=UDim2.new(1,-110,1,0),Position=UDim2.new(0,30,0,0),BackgroundTransparency=1,Text=a456,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a457)local a459=a303("Frame",{Size=UDim2.fromOffset(46,24),Position=UDim2.new(1,-60,.5,-12),BackgroundColor3=a70[a456]and a300.accD or a300.bg0,BorderSizePixel=0},a457)a310(a459,12)a313(a459,a300.brd,1)local a460=a303("Frame",{Size=UDim2.new(a70[a456]and 1 or 0,0,1,0),BackgroundColor3=a300.acc,BorderSizePixel=0},a459)a310(a460,11)local a461=a303("Frame",{Size=UDim2.fromOffset(18,18),Position=a70[a456]and UDim2.new(1,-21,.5,-9)or UDim2.new(0,3,.5,-9),BackgroundColor3=a70[a456]and a300.fg or a300.fgDim,BorderSizePixel=0},a459)a310(a461,9)local a462=a303("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=""},a457)track(a462.MouseButton1Click:Connect(function()a70[a456]=not a70[a456]a367(a459,a460,a461,a70[a456])end))end
a444=a337("Aimbot")
a356(a444,"Aimbot")
a406(a444,"Клавиша аима",function()return a22.a27 end,function(a463)a22.a27=a463 end)
a372(a444,"Enabled",function()return a22.a23 end,function(a464)a22.a23=a464 end)
a372(a444,"Wall Check",function()return a22.a33 end,function(a465)a22.a33=a465 end)
a372(a444,"Lead",function()return a22.a32 end,function(a466)a22.a32=a466 end)
a372(a444,"Target Lock",function()return a22.a35 end,function(a467)a22.a35=a467 if not a467 then a201()end end)
a372(a444,"FOV Circle",function()return a22.a37 end,function(a468)a22.a37=a468 end)
a356(a444,"Settings")
a416(a444,"Target Mode",{"Nearest","Crosshair"},function()return a22.a34 end,function(a469)a22.a34=a469 end)
a416(a444,"Aim Part",{"Head","HumanoidRootPart","UpperTorso"},function()return a22.a29 end,function(a470)a22.a29=a470 end)
a384(a444,"Speed",5,3000,function()return a22.a24 end,function(a471)a22.a24=a471 end,0)
a384(a444,"FOV",20,800,function()return a22.a25 end,function(a472)a22.a25=a472 end,0)
a384(a444,"Max Range",10,2000,function()return a22.a26 end,function(a473)a22.a26=a473 end,0)
a384(a444,"Lock Dist",50,1000,function()return a22.a36 end,function(a474)a22.a36=a474 end,0)
a384(a444,"Bullet Speed",100,3000,function()return a22.a30 end,function(a475)a22.a30=a475 end,0)
a384(a444,"Vertical Bias",-3,3,function()return a22.a31 end,function(a476)a22.a31=a476 end,2)
a356(a444,"Headshot")
a372(a444,"Always Headshot",function()return a38.a39 end,function(a477)a38.a39=a477 end,"хук fire → голова")
a372(a444,"Wall Check (HS)",function()return a38.a42 end,function(a478)a38.a42=a478 end)
a372(a444,"Silent Aim",function()return a38.a43 end,function(a479)a38.a43=a479 end,"камера не дёргается")
a372(a444,"Team Check (HS)",function()return a38.a46 end,function(a480)a38.a46=a480 end,"не стрелять в своих")
a372(a444,"FOV Circle (HS)",function()return a38.a47 end,function(a481)a38.a47=a481 end)
a372(a444,"Target Ring (HS)",function()return a38.a48 end,function(a482)a38.a48=a482 end,"кружок на голове цели")
a384(a444,"Max Range (HS)",50,2000,function()return a38.a40 end,function(a483)a38.a40=a483 end,0)
a384(a444,"FOV (HS)",20,1000,function()return a38.a41 end,function(a484)a38.a41=a484 end,0)
a384(a444,"Aim Offset (down)",0,2,function()return a38.a44 end,function(a485)a38.a44=a485 end,2)
a384(a444,"Aim Offset (up)",0,5,function()return a38.a45 end,function(a486)a38.a45=a486 end,2)
a444=a337("Target")
a356(a444,"Target Pull")
a429(a444,"Ник цели",function()return a103.a104 end,function(a487)a103.a104=a487 a103.a106=a112(a487)end,"ник игрока")
a372(a444,"Телепорт к цели",function()return a103.a105 end,function(a488)a103.a105=a488 end)
a384(a444,"Дистанция",1,12,function()return a103.a107 end,function(a489)a103.a107=a489 end,0)
a384(a444,"Боковое смещение",0,4,function()return a103.a108 end,function(a490)a103.a108=a490 end,1)
a444=a337("Whitelist")
a356(a444,"HS Whitelist — ники")
a372(a444,"HS Whitelist активен",function()return a65 end,function(a491)a65=a491 end,"исключает ники из сайлент-аима")
a429(a444,"HS ники через запятую",function()return""end,function(a492)a63={}for a493 in string.gmatch(a492,"([^,%s]+)")do a63[a493]=true end end,"ник1, ник2")
a356(a444,"Team Whitelist — команды")
a372(a444,"Team Whitelist активен",function()return a66 end,function(a494)a66=a494 end,"не аимить выбранные команды")
for _,a495 in ipairs(a69)do local a496=a361(a444,40)local a497=a303("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(0,14,.5,-4),BackgroundColor3=a77(a495),BorderSizePixel=0},a496)a310(a497,4)a303("TextLabel",{Size=UDim2.new(1,-110,1,0),Position=UDim2.new(0,30,0,0),BackgroundTransparency=1,Text=a495.." (protect)",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=a300.fg,TextXAlignment=Enum.TextXAlignment.Left},a496)local a498=a64[a495]==true local a499=a303("Frame",{Size=UDim2.fromOffset(46,24),Position=UDim2.new(1,-60,.5,-12),BackgroundColor3=a498 and a300.red or a300.bg0,BorderSizePixel=0},a496)a310(a499,12)a313(a499,a300.brd,1)local a500=a303("Frame",{Size=UDim2.new(a498 and 1 or 0,0,1,0),BackgroundColor3=a300.red,BorderSizePixel=0},a499)a310(a500,11)local a501=a303("Frame",{Size=UDim2.fromOffset(18,18),Position=a498 and UDim2.new(1,-21,.5,-9)or UDim2.new(0,3,.5,-9),BackgroundColor3=a498 and a300.fg or a300.fgDim,BorderSizePixel=0},a499)a310(a501,9)local a502=a303("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=""},a496)track(a502.MouseButton1Click:Connect(function()a64[a495]=not a64[a495]local a503=a64[a495]d:Create(a501,a302.fast,{Position=a503 and UDim2.new(1,-21,.5,-9)or UDim2.new(0,3,.5,-9),BackgroundColor3=a503 and a300.fg or a300.fgDim}):Play()d:Create(a500,a302.fast,{Size=UDim2.new(a503 and 1 or 0,0,1,0)}):Play()d:Create(a499,a302.fast,{BackgroundColor3=a503 and a300.red or a300.bg0}):Play()end))end
a356(a444,"Aimbot Whitelist — ники")
a372(a444,"Aimbot Whitelist активен",function()return a13.a21 end,function(a504)a13.a21=a504 end,"исключает ники из обычного аимбота")
a429(a444,"Aimbot ники через запятую",function()return""end,function(a505)a62={}for a506 in string.gmatch(a505,"([^,%s]+)")do a62[a506]=true end end,"ник1, ник2")
local function a507(a508)a68=a508 if a508 then a320.Enabled=true a321.Size=UDim2.fromOffset(a301.W,a301.H)else a320.Enabled=false end end
track(a327.MouseButton1Click:Connect(function()a507(false)end))
task.wait(.05)
a340("Main")
if a333["Main"]then a333["Main"].on()end
a507(true)
local a509,a510,a511
local function a512(a513)if a513.UserInputType==Enum.UserInputType.MouseButton1 then a509=true a510=a513.Position a511=a321.Position end end
track(a323.InputBegan:Connect(a512))
track(c.InputEnded:Connect(function(a514)if a514.UserInputType==Enum.UserInputType.MouseButton1 then a509=false end end))
track(c.InputChanged:Connect(function(a515)if a509 and a515.UserInputType==Enum.UserInputType.MouseMovement then local a516=a515.Position-a510 a321.Position=UDim2.new(a511.X.Scale,a511.X.Offset+a516.X,a511.Y.Scale,a511.Y.Offset+a516.Y)end end))
local a517=a303("TextButton",{Size=UDim2.fromOffset(20,20),Position=UDim2.new(1,-24,1,-24),BackgroundColor3=a300.card,BackgroundTransparency=.3,Text="⋰",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=a300.fgDim,BorderSizePixel=0,AutoButtonColor=false},a322)a310(a517,5)
local a518,a519,a520
local function a521(a522)if a522.UserInputType==Enum.UserInputType.MouseButton1 then a518=true a519=a522.Position a520=a321.Size end end
track(a517.InputBegan:Connect(a521))
track(c.InputEnded:Connect(function(a523)if a523.UserInputType==Enum.UserInputType.MouseButton1 then a518=false end end))
track(c.InputChanged:Connect(function(a524)if a518 and a524.UserInputType==Enum.UserInputType.MouseMovement then local a525=a524.Position-a519 a321.Size=UDim2.fromOffset(math.clamp(a520.X.Offset+a525.X,460,900),math.clamp(a520.Y.Offset+a525.Y,340,760))end end))
track(c.InputBegan:Connect(function(a526,a527)if a527 then return end if a526.KeyCode==a22.a28 then a507(not a68)end if a526.KeyCode==Enum.KeyCode.E then a13.a16=not a13.a16 if a13.a16 then a97()else a95()end elseif a526.KeyCode==Enum.KeyCode.N then a13.a15=not a13.a15 if not a13.a15 and g.Character then for _,a528 in ipairs(g.Character:GetDescendants())do if a528:IsA("BasePart")then pcall(function()a528.CanCollide=true end)end end end elseif a526.KeyCode==Enum.KeyCode.Delete then unload() end end))
task.spawn(function()local a529 for _=1,40 do local a530,a531=pcall(getgc,true)if a530 and type(a531)=="table"then for _,a532 in pairs(a531)do if type(a532)=="table"and type(rawget(a532,"splatter"))=="function"and type(rawget(a532,"onHurt"))=="function"and type(rawget(a532,"knockout"))=="function"and type(rawget(a532,"groundBlood"))=="function"then a529=a532 break end end end if a529 then break end task.wait(.25)end if not a529 then return end a529.splatter=function()end a529.knockout=function()end a529.onHurt=function(a533,a534,a535,a536)if a535=="block"then a529.flash(Color3.fromRGB(230,225,210),.18,.18)return end if a535=="parry"then a529.flash(Color3.fromRGB(240,220,160),.25,.3)return end a529.flash(Color3.fromRGB(120,6,4),.25,.3)end for _,a537 in ipairs(f:GetChildren())do if a537:IsA("BlurEffect")and a537.Name=="KazanHitBlur"then a537.Size=0 end if a537:IsA("BlurEffect")and a537.Name=="KazanKoBlur"then a537.Size=0 a537.Enabled=false end if a537:IsA("ColorCorrectionEffect")and a537.Name=="KazanHitCC"then a537.Saturation=0 a537.Contrast=0 a537.Enabled=false end if a537:IsA("ColorCorrectionEffect")and a537.Name=="KazanKoCC"then a537.Enabled=false end end end)
