local getgenv = getgenv or function() return _G end
local function getSafeGui()
    local s, cg = pcall(function() return game:GetService("CoreGui") end)
    if s and cg then local rg = cg:FindFirstChild("RobloxGui") if rg then return rg end return cg end
    return nil -- INSTANT BAN AVOIDANCE 
end
local gethui = gethui or getSafeGui

local Drawing = Drawing or (function()
    local D = {}
    local ui = Instance.new("ScreenGui"); ui.Name = game:GetService("HttpService"):GenerateGUID(false):gsub("-", "")
    ui.IgnoreGuiInset = true; ui.DisplayOrder = 1000; pcall(function() ui.Parent = gethui() end)
    local gl = getgenv().XenoDXGuis or {}; table.insert(gl, ui); getgenv().XenoDXGuis = gl
    function D.new(t)
        local proxy = {}; local state = {Visible=false, Transparency=1, Color=Color3.new(1,1,1)}
        local frame = nil
        if t == "Line" then
            frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0, 0.5); frame.BorderSizePixel = 0; frame.Parent = ui
            local line = {From = Vector2.new(0,0), To = Vector2.new(0,0), Thickness = 1}
            setmetatable(proxy, {
                __index = function(_, k) if line[k] then return line[k] else return state[k] end end,
                __newindex = function(_, k, v)
                    if line[k] then line[k] = v elseif k=="Visible" then state[k]=v; frame.Visible=v elseif k=="Color" then state[k]=v; frame.BackgroundColor3=v elseif k=="Transparency" then state[k]=v; frame.BackgroundTransparency=1-v end
                    if line.From and line.To then frame.Size = UDim2.new(0, (line.To - line.From).Magnitude, 0, line.Thickness) frame.Position = UDim2.new(0, line.From.X, 0, line.From.Y) if line.From.X ~= line.To.X or line.From.Y ~= line.To.Y then frame.Rotation = math.deg(math.atan2(line.To.Y - line.From.Y, line.To.X - line.From.X)) end end
                end
            }) 
        elseif t == "Circle" or t == "Square" then
            frame = Instance.new("Frame"); frame.BorderSizePixel = 0; frame.Parent = ui
            if t == "Circle" then frame.AnchorPoint = Vector2.new(0.5, 0.5); Instance.new("UICorner", frame).CornerRadius = UDim.new(1,0) end
            local s = {Position = Vector2.new(0,0), Radius = 10, Size = Vector2.new(0,0), Filled = false}
            setmetatable(proxy, {
                __index = function(_, k) if s[k]~=nil then return s[k] else return state[k] end end,
                __newindex = function(_, k, v)
                    if s[k]~=nil then s[k]=v if k=="Position" then frame.Position=UDim2.new(0, v.X, 0, v.Y) elseif k=="Radius" then frame.Size=UDim2.new(0, v*2, 0, v*2) elseif k=="Size" then frame.Size=UDim2.new(0, v.X, 0, v.Y) elseif k=="Filled" then frame.BackgroundTransparency = v and 0 or (state.Transparency or 0) end
                    elseif k=="Visible" then state[k]=v; frame.Visible=v elseif k=="Color" then state[k]=v; frame.BackgroundColor3=v elseif k=="Transparency" then state[k]=v; frame.BackgroundTransparency=1-v end
                end
            })
        end
        function proxy:Remove() if frame then frame:Destroy() end end
        return proxy
    end
    return D
end)()

pcall(function() if getgenv().XenoDXCleanup then getgenv().XenoDXCleanup() end end)

local connections = {}
getgenv().XenoDXCleanup = function()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if getgenv().XBoxESP then for _,x in pairs(getgenv().XBoxESP) do if x.L then for _,l in pairs(x.L) do pcall(function() l:Remove() end) end end end end
    if getgenv().XAdvESP then for _,x in pairs(getgenv().XAdvESP) do if x.L then for _,l in pairs(x.L) do pcall(function() l:Remove() end) end end if x.A then pcall(function() x.A:Remove() end) end if x.N then pcall(function() x.N:Remove() end) end if x.HB then pcall(function() x.HB:Remove() end) end if x.HF then pcall(function() x.HF:Remove() end) end end end
    pcall(function() local p = gethui() or game:GetService("CoreGui"); local g = p:FindFirstChild("DXPanel"); if g then g:Destroy() end end)
    if getgenv().XenoDXGuis then for _, g in ipairs(getgenv().XenoDXGuis) do pcall(function() g:Destroy() end) end getgenv().XenoDXGuis = {} end
    if getgenv().DXAimLockName then pcall(function() game:GetService("RunService"):UnbindFromRenderStep(getgenv().DXAimLockName) end) end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local S = {
    Aimbot=false, AimbotPart="Head", AimKey=Enum.UserInputType.MouseButton2, AimbotMethod=UIS.TouchEnabled and "Touch" or "Mouse", AimMode="Hold", Smoothness=10, AimOffset=0, ShowFov=false, FovRadius=100, TeamCheck=true,
    Triggerbot=false, TriggerKey=Enum.KeyCode.T, TriggerMethod="PC", TriggerDelay=50,
    BoxESP=false, BoxCol=Color3.new(1,1,1), SkeletonESP=false, SkelCol=Color3.new(1,1,1), AccurateHead=false, AccCol=Color3.new(1,1,1), NormalHead=false, NormCol=Color3.new(1,1,1), HealthESP=false, HealthCol=Color3.new(0,1,0)
}

local gui = Instance.new("ScreenGui"); gui.Name = "DXPanel"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local gl2 = getgenv().XenoDXGuis or {}; table.insert(gl2, gui); getgenv().XenoDXGuis = gl2

local bg = Instance.new("Frame", gui); bg.Size = UDim2.new(0, 480, 0, 35); bg.Position = UDim2.new(0.5, 0, 0.5, 0); bg.AnchorPoint = Vector2.new(0.5, 0.5); bg.BackgroundColor3 = Color3.fromRGB(20, 20, 20); bg.Active = true; bg.ClipsDescendants = true
Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 12)

local top = Instance.new("Frame", bg); top.Size = UDim2.new(1, 0, 0, 35); top.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)
local tf = Instance.new("Frame", top); tf.Size = UDim2.new(1, 0, 0, 12); tf.Position = UDim2.new(0, 0, 1, -12); tf.BackgroundColor3 = Color3.fromRGB(30, 30, 30); tf.BorderSizePixel = 0
local tLbl = Instance.new("TextLabel", top); tLbl.Size = UDim2.new(1, -100, 1, 0); tLbl.Position = UDim2.new(0, 15, 0, 0); tLbl.BackgroundTransparency = 1; tLbl.Text = "DvD Panel [Press K to Show]"; tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 14; tLbl.TextColor3 = Color3.new(1, 1, 1); tLbl.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", top); closeBtn.Size = UDim2.new(0, 35, 0, 35); closeBtn.Position = UDim2.new(1, -35, 0, 0); closeBtn.BackgroundTransparency = 1; closeBtn.Text = "X"; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 16; closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80); closeBtn.ZIndex = 100
local minBtn = Instance.new("TextButton", top); minBtn.Size = UDim2.new(0, 35, 0, 35); minBtn.Position = UDim2.new(1, -70, 0, 0); minBtn.BackgroundTransparency = 1; minBtn.Text = "+"; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 22; minBtn.TextColor3 = Color3.new(1, 1, 1); minBtn.ZIndex = 100

local tH = Instance.new("Frame", bg); tH.Size = UDim2.new(1, 0, 0, 35); tH.Position = UDim2.new(0, 0, 0, 35); tH.BackgroundColor3 = Color3.fromRGB(23, 23, 23); tH.BorderSizePixel = 0; tH.Visible = false
local sep = Instance.new("Frame", bg); sep.Size = UDim2.new(1, 0, 0, 1); sep.Position = UDim2.new(0, 0, 0, 70); sep.BackgroundColor3 = Color3.fromRGB(40, 40, 40); sep.BorderSizePixel = 0; sep.Visible = false
local pH = Instance.new("Frame", bg); pH.Size = UDim2.new(1, 0, 1, -71); pH.Position = UDim2.new(0, 0, 0, 71); pH.BackgroundTransparency = 1; pH.Visible = false

local isMin = true
closeBtn.Activated:Connect(function() if getgenv().XenoDXCleanup then getgenv().XenoDXCleanup() end end)
minBtn.Activated:Connect(function() 
    isMin = not isMin 
    minBtn.Text = isMin and "+" or "-" 
    tLbl.Text = isMin and "DvD Panel [Press K to Show]" or "DvD Panel [Press K to Hide]"
    bg.Size = isMin and UDim2.new(0, 480, 0, 35) or UDim2.new(0, 480, 0, 360) 
    tH.Visible = not isMin; sep.Visible = not isMin; pH.Visible = not isMin
end)

local dU, dS, sPos2 = false, nil, nil
top.InputBegan:Connect(function(i) 
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
        local pPos = i.Position
        if minBtn.AbsolutePosition.X <= pPos.X and pPos.X <= closeBtn.AbsolutePosition.X + closeBtn.AbsoluteSize.X and minBtn.AbsolutePosition.Y <= pPos.Y and pPos.Y <= minBtn.AbsolutePosition.Y + minBtn.AbsoluteSize.Y then return end
        dU = true; dS = i.Position; sPos2 = bg.Position 
    end 
end)
table.insert(connections, UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dU = false end end))
table.insert(connections, UIS.InputChanged:Connect(function(i) if dU and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d = i.Position - dS bg.Position = UDim2.new(sPos2.X.Scale, sPos2.X.Offset + d.X, sPos2.Y.Scale, sPos2.Y.Offset + d.Y) end end))

local pages = {}
local tabs = {}
local function switchTab(idx)
    for i, t in ipairs(tabs) do
        t.b.BackgroundColor3 = (i == idx) and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(35, 35, 35)
        t.b.TextColor3 = (i == idx) and Color3.new(1,1,1) or Color3.fromRGB(180, 180, 180)
        t.p.Visible = (i == idx)
    end
end

local function createPageAndTab(name, idx, tot)
    local btn = Instance.new("TextButton", tH); btn.Size = UDim2.new(1/tot, -6, 0, 26); btn.Position = UDim2.new((idx-1)/tot, 3, 0, 4); btn.Text = name; btn.Font = Enum.Font.GothamMedium; btn.TextSize = 13; btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35); btn.TextColor3 = Color3.fromRGB(180, 180, 180)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local sf = Instance.new("ScrollingFrame", pH); sf.Size = UDim2.new(1, 0, 1, 0); sf.BackgroundTransparency = 1; sf.ScrollBarThickness = 4; sf.CanvasSize = UDim2.new(0, 0, 0, 0); sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.Visible = false
    local layout = Instance.new("UIListLayout", sf); layout.Padding = UDim.new(0, 8); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local uiPad = Instance.new("UIPadding", sf); uiPad.PaddingTop = UDim.new(0, 10); uiPad.PaddingBottom = UDim.new(0, 10)
    
    table.insert(tabs, {b = btn, p = sf})
    local cIdx = #tabs
    btn.MouseButton1Click:Connect(function() switchTab(cIdx) end)
    return sf
end

local pAim = createPageAndTab("Aimbot", 1, 3)
local pVis = createPageAndTab("Visuals", 2, 3)
local pMs = createPageAndTab("Misc", 3, 3)

local function makeToggle(parent, label, key)
    local f = Instance.new("TextButton", parent); f.Size = UDim2.new(0.95, 0, 0, 32); f.BackgroundColor3 = Color3.fromRGB(40, 40, 40); f.Text = ""
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1, -40, 1, 0); l.Position = UDim2.new(0, 10, 0, 0); l.BackgroundTransparency = 1; l.Text = label; l.Font = Enum.Font.GothamMedium; l.TextSize = 13; l.TextColor3 = Color3.new(1,1,1); l.TextXAlignment = Enum.TextXAlignment.Left
    local ind = Instance.new("Frame", f); ind.Size = UDim2.new(0, 20, 0, 20); ind.AnchorPoint = Vector2.new(1, 0.5); ind.Position = UDim2.new(1, -10, 0.5, 0); ind.BackgroundColor3 = S[key] and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 60)
    Instance.new("UICorner", ind).CornerRadius = UDim.new(0, 4)
    f.MouseButton1Click:Connect(function() S[key] = not S[key] ind.BackgroundColor3 = S[key] and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 60) end)
end

local function makeSlider(parent, label, key, min, max)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(0.95, 0, 0, 45); f.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(1, -20, 0, 20); t.Position = UDim2.new(0, 10, 0, 5); t.BackgroundTransparency = 1; t.Text = label..": "..tostring(S[key]); t.Font = Enum.Font.GothamMedium; t.TextSize = 12; t.TextColor3 = Color3.new(1,1,1); t.TextXAlignment = Enum.TextXAlignment.Left
    local bgS = Instance.new("Frame", f); bgS.Size = UDim2.new(1, -20, 0, 8); bgS.Position = UDim2.new(0, 10, 0, 28); bgS.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Instance.new("UICorner", bgS).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", bgS); fill.Size = UDim2.new((S[key]-min)/(max-min), 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local dragging = false
    bgS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true end end)
    table.insert(connections, UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end))
    table.insert(connections, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local pos = math.clamp((i.Position.X - bgS.AbsolutePosition.X) / bgS.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            S[key] = math.floor(min + (pos * (max - min)))
            t.Text = label..": "..tostring(S[key])
        end
    end))
end

local function makeCycler(parent, label, key, options)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(0.95, 0, 0, 32); f.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local tL = Instance.new("TextLabel", f); tL.Size = UDim2.new(0.5, 0, 1, 0); tL.Position = UDim2.new(0, 10, 0, 0); tL.BackgroundTransparency = 1; tL.Text = label..":"; tL.Font = Enum.Font.GothamMedium; tL.TextSize = 13; tL.TextColor3 = Color3.new(1,1,1); tL.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 100, 0, 22); btn.AnchorPoint = Vector2.new(1, 0.5); btn.Position = UDim2.new(1, -10, 0.5, 0); btn.Text = tostring(S[key]); btn.BackgroundColor3 = Color3.fromRGB(60,60,60); btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamMedium; btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    btn.MouseButton1Click:Connect(function()
        local idx = 1 for i,v in ipairs(options) do if v == S[key] then idx = i break end end
        S[key] = options[(idx % #options) + 1]
        btn.Text = tostring(S[key])
    end)
end

local function makeKeybind(parent, label, key)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(0.95, 0, 0, 32); f.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local tL = Instance.new("TextLabel", f); tL.Size = UDim2.new(0.5, 0, 1, 0); tL.Position = UDim2.new(0, 10, 0, 0); tL.BackgroundTransparency = 1; tL.Text = label..":"; tL.Font = Enum.Font.GothamMedium; tL.TextSize = 13; tL.TextColor3 = Color3.new(1,1,1); tL.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 100, 0, 22); btn.AnchorPoint = Vector2.new(1, 0.5); btn.Position = UDim2.new(1, -10, 0.5, 0); btn.Text = S[key].Name; btn.BackgroundColor3 = Color3.fromRGB(60,60,60); btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamMedium; btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    local bd = false
    btn.MouseButton1Click:Connect(function() bd=true; btn.Text="..." end)
    table.insert(connections, UIS.InputBegan:Connect(function(i, gp) if bd then local kx = i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode or i.UserInputType if kx.Name ~= "MouseMovement" then bd=false S[key]=kx btn.Text=kx.Name end end end))
end

local function makeColor(parent, label, key)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(0.95, 0, 0, 68); f.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(1, -20, 0, 16); t.Position = UDim2.new(0, 10, 0, 2); t.BackgroundTransparency = 1; t.Text = label.." Color"; t.Font = Enum.Font.GothamMedium; t.TextSize = 12; t.TextColor3 = Color3.new(1,1,1); t.TextXAlignment = Enum.TextXAlignment.Left
    local pre = Instance.new("Frame", f); pre.Size = UDim2.new(0, 12, 0, 12); pre.Position = UDim2.new(1, -22, 0, 4); pre.BackgroundColor3 = S[key]
    Instance.new("UICorner", pre).CornerRadius = UDim.new(1, 0)
    local function addRGB(y, c, cc)
        local cL = Instance.new("TextLabel", f); cL.Size = UDim2.new(0,10,0,8); cL.Position = UDim2.new(0,10,0,y-1); cL.BackgroundTransparency=1; cL.Text=c; cL.Font=Enum.Font.GothamMedium; cL.TextSize=11; cL.TextColor3=Color3.fromRGB(150,150,150)
        local bgS = Instance.new("Frame", f); bgS.Size = UDim2.new(1, -35, 0, 6); bgS.Position = UDim2.new(0, 25, 0, y); bgS.BackgroundColor3 = Color3.fromRGB(20,20,20)
        Instance.new("UICorner", bgS).CornerRadius = UDim.new(1, 0)
        local cv = c=="R" and S[key].R or c=="G" and S[key].G or S[key].B
        local fill = Instance.new("Frame", bgS); fill.Size = UDim2.new(cv, 0, 1, 0); fill.BackgroundColor3 = cc
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
        local dr = false
        bgS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true end end)
        table.insert(connections, UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end))
        table.insert(connections, UIS.InputChanged:Connect(function(i)
            if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
                local pos = math.clamp((i.Position.X - bgS.AbsolutePosition.X) / bgS.AbsoluteSize.X, 0, 1)
                fill.Size = UDim2.new(pos, 0, 1, 0)
                S[key] = c=="R" and Color3.new(pos, S[key].G, S[key].B) or c=="G" and Color3.new(S[key].R, pos, S[key].B) or Color3.new(S[key].R, S[key].G, pos)
                pre.BackgroundColor3 = S[key]
            end
        end))
    end
    addRGB(22, "R", Color3.new(1,0,0)); addRGB(36, "G", Color3.new(0,1,0)); addRGB(50, "B", Color3.new(0,0,1))
end

-- Populate Aimbot Tab
makeToggle(pAim, "Enable Aimbot", "Aimbot")
makeKeybind(pAim, "Activation Key", "AimKey")
makeCycler(pAim, "Aim Mode", "AimMode", {"Hold", "Toggle"})
makeCycler(pAim, "Target Part", "AimbotPart", {"Head", "Torso", "HumanoidRootPart"})
makeCycler(pAim, "Aim Method", "AimbotMethod", {"Touch", "Mouse"})
makeToggle(pAim, "Show FOV", "ShowFov")
makeSlider(pAim, "FOV Radius", "FovRadius", 10, 600)
makeSlider(pAim, "Smoothness", "Smoothness", 1, 25)

-- Populate Visuals Tab
makeToggle(pVis, "Box ESP", "BoxESP"); makeColor(pVis, "Box ESP", "BoxCol")
makeToggle(pVis, "Skeleton ESP", "SkeletonESP"); makeColor(pVis, "Skeleton ESP", "SkelCol")
makeToggle(pVis, "Dynamic Circle", "AccurateHead"); makeColor(pVis, "Dynamic Circle", "AccCol")
makeToggle(pVis, "Small Circle", "NormalHead"); makeColor(pVis, "Small Circle", "NormCol")
makeToggle(pVis, "Health Bar", "HealthESP"); makeColor(pVis, "Health Bar", "HealthCol")

-- Populate Misc Tab
makeToggle(pMs, "Triggerbot", "Triggerbot")
makeKeybind(pMs, "Trigger Key", "TriggerKey")
makeCycler(pMs, "Trigger Method", "TriggerMethod", {"PC", "Mobile"}) 
makeSlider(pMs, "Trigger Delay (ms)", "TriggerDelay", 0, 500)

switchTab(1)

local uiParent = gethui()
if not uiParent then pcall(function() uiParent = LocalPlayer:WaitForChild("PlayerGui", 5) end) end
pcall(function() for _, v in ipairs(uiParent:GetChildren()) do if v.Name=="DXPanel" or v.Name=="DXFovCircle" then v:Destroy() end end end)
pcall(function() gui.Parent = uiParent end)

local fovGui = Instance.new("ScreenGui"); fovGui.Name = "DXFovCircle"; fovGui.ResetOnSpawn=false; fovGui.IgnoreGuiInset=true; fovGui.Parent = uiParent
table.insert(gl2, fovGui)
local fovFrame = Instance.new("Frame", fovGui); fovFrame.BackgroundTransparency=1; fovFrame.AnchorPoint=Vector2.new(0.5,0.5); fovFrame.Position=UDim2.new(0.5,0,0.5,0)
Instance.new("UICorner", fovFrame).CornerRadius=UDim.new(1,0)
local fovStroke = Instance.new("UIStroke", fovFrame); fovStroke.Thickness=1.5; fovStroke.Color=Color3.new(1,1,1); fovStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border

local isAiming, isTriggering, cTarget, tbDelay = false, false, nil, 0

table.insert(connections, UIS.InputBegan:Connect(function(i, gp)
    local k = i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode or i.UserInputType
    if k == Enum.KeyCode.K and not gp then bg.Visible = not bg.Visible end
    if k == S.AimKey then
        if S.AimMode == "Toggle" then isAiming = not isAiming if not isAiming then cTarget = nil end
        else isAiming = true end
    elseif k == S.TriggerKey and not (gp and k == i.KeyCode) then
        isTriggering = true
    end
end))
table.insert(connections, UIS.InputEnded:Connect(function(i, gp)
    local k = i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode or i.UserInputType
    if k == S.AimKey and S.AimMode == "Hold" then
        isAiming = false; cTarget = nil
    elseif k == S.TriggerKey then
        isTriggering = false
    end
end))

local eD, aD = {}, {}; getgenv().XBoxESP, getgenv().XAdvESP = eD, aD
local BONES = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local function buildESP(p)
    if not Drawing then return end
    local L={} for i=1,4 do pcall(function() L[i]=Drawing.new("Line"); L[i].Thickness=2; L[i].Visible=false end) end; eD[p]={L=L}
    local B={} for i=1,#BONES do pcall(function() B[i]=Drawing.new("Line"); B[i].Thickness=1.5; B[i].Visible=false end) end
    local A, N, HB, HF; pcall(function() A=Drawing.new("Circle"); A.Thickness=1.5; N=Drawing.new("Circle"); N.Thickness=1.5; HB=Drawing.new("Square"); HB.Thickness=1; HB.Filled=false; HB.Visible=false; HF=Drawing.new("Square"); HF.Thickness=0; HF.Filled=true; HF.Visible=false end)
    aD[p]={L=B,A=A,N=N,HB=HB,HF=HF}
end
for _,p in pairs(Players:GetPlayers()) do if p~=LocalPlayer then buildESP(p) end end
table.insert(connections, Players.PlayerAdded:Connect(function(p) if p~=LocalPlayer then buildESP(p) end end))
table.insert(connections, Players.PlayerRemoving:Connect(function(p) pcall(function() if eD[p] then for _,l in pairs(eD[p].L) do l:Remove() end eD[p]=nil end if aD[p] then for _,l in pairs(aD[p].L) do l:Remove() end if aD[p].A then aD[p].A:Remove() end if aD[p].N then aD[p].N:Remove() end if aD[p].HB then aD[p].HB:Remove() end if aD[p].HF then aD[p].HF:Remove() end aD[p]=nil end end) end))

local function isValid(p) 
    if not (p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")) then return false end
    if S.TeamCheck and p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then return false end
    return p.Character:FindFirstChildOfClass("Humanoid").Health > 0 and not p.Character:FindFirstChildOfClass("ForceField")
end

local rX, rY = 0, 0
table.insert(connections, RunService.RenderStepped:Connect(function(deltaTime)
    local Cam = workspace.CurrentCamera; if not Cam then return end
    
    local mLoc = UIS:GetMouseLocation()
    fovFrame.Visible=S.ShowFov; fovFrame.Size=UDim2.new(0,S.FovRadius*2,0,S.FovRadius*2); fovFrame.Position = UDim2.new(0, mLoc.X, 0, mLoc.Y)
    
    if S.Triggerbot and isTriggering and tick()-tbDelay>(S.TriggerDelay/1000) then
        local rayOrigin, rayDir = Cam.CFrame.Position, Cam.CFrame.LookVector * 1000
        local rParams = RaycastParams.new(); rParams.FilterType = Enum.RaycastFilterType.Exclude; rParams.FilterDescendantsInstances = {LocalPlayer.Character, Cam}; rParams.IgnoreWater = true
        local result = workspace:Raycast(rayOrigin, rayDir, rParams)
        local c = nil
        if result and result.Instance then local t = result.Instance c = (t.Parent:FindFirstChildOfClass("Humanoid") and t.Parent) or (t.Parent.Parent and t.Parent.Parent:FindFirstChildOfClass("Humanoid") and t.Parent.Parent) if not c and t.Parent.Parent and t.Parent.Parent.Parent and t.Parent.Parent.Parent:FindFirstChildOfClass("Humanoid") then c = t.Parent.Parent.Parent end end
        if not c then local t = LocalPlayer:GetMouse().Target if t and t.Parent then c = (t.Parent:FindFirstChildOfClass("Humanoid") and t.Parent) or (t.Parent.Parent and t.Parent.Parent:FindFirstChildOfClass("Humanoid") and t.Parent.Parent) if not c and t.Parent.Parent and t.Parent.Parent.Parent and t.Parent.Parent.Parent:FindFirstChildOfClass("Humanoid") then c = t.Parent.Parent.Parent end end end
        if c and Players:GetPlayerFromCharacter(c) ~= LocalPlayer and isValid(Players:GetPlayerFromCharacter(c)) then 
            if S.TriggerMethod == "PC" then
                local vim = game:GetService("VirtualInputManager")
                if vim then task.spawn(function() pcall(function() vim:SendMouseButtonEvent(mLoc.X, mLoc.Y, 0, true, game, 1); task.wait(0.04); vim:SendMouseButtonEvent(mLoc.X, mLoc.Y, 0, false, game, 1) end) end) end
            else if type(mouse1click) == "function" then task.spawn(function() pcall(mouse1click) end) end end
            tbDelay=tick() 
        end
    end

    local vMid = mLoc
    local targetStillValid = false
    if cTarget and isValid(cTarget) then
        local p = cTarget.Character:FindFirstChild(S.AimbotPart) or cTarget.Character:FindFirstChild("Head") or cTarget.Character:FindFirstChild("UpperTorso")
        if p then local pS, oS = Cam:WorldToViewportPoint(p.Position) if oS and pS.Z > 1 then if (Vector2.new(pS.X,pS.Y)-vMid).Magnitude <= S.FovRadius * 1.3 then targetStillValid = true end end end
    end
    if not targetStillValid then
        cTarget = nil; rX, rY = 0, 0
        local sDist = S.FovRadius
        for _,p in pairs(Players:GetPlayers()) do 
            if p~=LocalPlayer and isValid(p) then 
                local part = p.Character:FindFirstChild(S.AimbotPart) or p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("UpperTorso")
                if part then 
                    local pS, oS = Cam:WorldToViewportPoint(part.Position) 
                    if oS and pS.Z > 1 then 
                        local dist = (Vector2.new(pS.X,pS.Y)-vMid).Magnitude
                        if dist <= sDist then cTarget, sDist = p, dist end 
                    end 
                end
            end 
        end
    end
    if isAiming and S.Aimbot and cTarget then
        local tPart = cTarget.Character:FindFirstChild(S.AimbotPart) or cTarget.Character:FindFirstChild("Head") or cTarget.Character:FindFirstChild("UpperTorso")
        if tPart then
            local tPos = tPart.Position + Vector3.new(0, S.AimOffset, 0)
            local sPos, oS = Cam:WorldToViewportPoint(tPos)
            if oS and sPos.Z > 1 then
                if S.AimbotMethod == "Mouse" and type(mousemoverel) == "function" and not UIS.TouchEnabled then 
                    local curScale = math.clamp(S.Smoothness, 1, 25) * 1.5 
                    local moveX = (sPos.X - vMid.X) / curScale + rX
                    local moveY = (sPos.Y - vMid.Y) / curScale + rY
                    local mX = math.floor(moveX + 0.5); local mY = math.floor(moveY + 0.5)
                    rX = moveX - mX; rY = moveY - mY
                    if mX ~= 0 or mY ~= 0 then mousemoverel(mX, mY) end
                else 
                    Cam.CFrame = Cam.CFrame:Lerp(CFrame.lookAt(Cam.CFrame.Position, tPos), math.clamp((deltaTime * 60) / math.max(1.5, S.Smoothness - 4), 0, 1)) 
                end
            end
        end
    end

    local sP = {}
    local function getS(part) if sP[part] then return unpack(sP[part]) end local pS, oS = Cam:WorldToViewportPoint(part.Position) sP[part] = {Vector2.new(math.floor(pS.X), math.floor(pS.Y)), oS and pS.Z > 0} return unpack(sP[part]) end

    local sCamSubj = Cam.CameraSubject
    local spectated = nil
    if sCamSubj and sCamSubj:IsA("BasePart") and sCamSubj.Parent:FindFirstChildOfClass("Humanoid") then spectated = Players:GetPlayerFromCharacter(sCamSubj.Parent)
    elseif sCamSubj and sCamSubj:IsA("Humanoid") and sCamSubj.Parent then spectated = Players:GetPlayerFromCharacter(sCamSubj.Parent) end

    for p, d in pairs(eD) do
        local ch, sD = p.Character, aD[p]
        if ch and sD and p ~= spectated and isValid(p) then
            local hrp, hd = ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChild("Head")
            if hrp then
                hd = hd or hrp
                local headP, headO = getS(hd); local rootP, rootO = getS(hrp)
                local tPV, tOV = Cam:WorldToViewportPoint(hd.Position + Vector3.new(0, 1, 0))
                local bPV, bOV = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                local tP, bP = Vector2.new(math.floor(tPV.X), math.floor(tPV.Y)), Vector2.new(math.floor(bPV.X), math.floor(bPV.Y))
                
                if S.BoxESP and tOV and bOV then
                    local w = math.abs(tP.Y - bP.Y) * 0.65; local hV = rootP; local w2 = w / 2
                    local xs, ys = {hV.X-w2, hV.X+w2, hV.X+w2, hV.X-w2}, {tP.Y, tP.Y, bP.Y, bP.Y}
                    for i=1,4 do d.L[i].Color=S.BoxCol; d.L[i].From=Vector2.new(xs[i],ys[i]); d.L[i].To=Vector2.new(xs[(i%4)+1],ys[(i%4)+1]); d.L[i].Visible=true end
                else for _,l in pairs(d.L) do l.Visible=false end end
                
                if S.SkeletonESP then
                    for i, bn in ipairs(BONES) do
                        local p1, p2 = ch:FindFirstChild(bn[1]), ch:FindFirstChild(bn[2])
                        if p1 and p2 then 
                            local s1, o1 = getS(p1); local s2, o2 = getS(p2)
                            if bn[1] == "Head" then local sp1, so1 = Cam:WorldToViewportPoint(p1.Position - p1.CFrame.UpVector * 1.3) s1, o1 = Vector2.new(math.floor(sp1.X), math.floor(sp1.Y)), so1 and sp1.Z > 0
                            elseif bn[2] == "Head" then local sp2, so2 = Cam:WorldToViewportPoint(p2.Position - p2.CFrame.UpVector * 1.3) s2, o2 = Vector2.new(math.floor(sp2.X), math.floor(sp2.Y)), so2 and sp2.Z > 0 end
                            if o1 and o2 then sD.L[i].Color=S.SkelCol; sD.L[i].From=s1; sD.L[i].To=s2; sD.L[i].Visible=true else sD.L[i].Visible=false end 
                        else sD.L[i].Visible=false end
                    end
                else for _,l in pairs(sD.L) do l.Visible=false end end
                
                if headO then 
                    local rad = math.abs(tP.Y - bP.Y) * 0.15
                    if S.AccurateHead then sD.A.Color=S.AccCol; sD.A.Radius=rad * 1.2; sD.A.Position=headP; sD.A.Visible=true else sD.A.Visible=false end 
                    if S.NormalHead then sD.N.Color=S.NormCol; sD.N.Radius=rad * 0.7; sD.N.Position=headP; sD.N.Visible=true else sD.N.Visible=false end 
                else sD.A.Visible=false; sD.N.Visible=false end
                
                if S.HealthESP and tOV and bOV then
                    local hum = ch:FindFirstChildOfClass("Humanoid")
                    if hum then local h = math.clamp(hum.Health/hum.MaxHealth,0,1); sD.HF.Color=S.HealthCol; sD.HF.Size=Vector2.new(2, math.abs(tP.Y-bP.Y)*h); sD.HF.Position=Vector2.new(tP.X-math.abs(tP.Y-bP.Y)*0.35-5, bP.Y-sD.HF.Size.Y); sD.HF.Visible=true else sD.HF.Visible=false end
                else sD.HF.Visible=false end
            end
        else 
            pcall(function()
                if d and d.L then for _,l in pairs(d.L) do l.Visible=false end end
                if sD then if sD.L then for _,l in pairs(sD.L) do l.Visible=false end end if sD.A then sD.A.Visible=false end if sD.N then sD.N.Visible=false end if sD.HB then sD.HB.Visible=false end if sD.HF then sD.HF.Visible=false end end
            end)
        end
    end
end))
print("DX: Universal UX update applied.")
