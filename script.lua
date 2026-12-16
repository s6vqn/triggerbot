-- =============================================================
--  DROPZONE METHODS + SCRIPT (final merged + soft aimbot)
--  K = ESP ON/OFF | Y = Recoil ON/OFF | U = Soft Aim ON/OFF
-- =============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

----------------------------------------------------------------
-- 1) CLEANUP NG LUMANG RUN
----------------------------------------------------------------
if getgenv then
    for _, k in ipairs({"__CamlockEspCleanup", "__CamlockCleanup", "__ChamsCleanup"}) do
        if getgenv()[k] then pcall(getgenv()[k]) end
    end
end
pcall(function() RunService:UnbindFromRenderStep("CamlockStep") end)
pcall(function() RunService:UnbindFromRenderStep("ChamsStep") end)
pcall(function() RunService:UnbindFromRenderStep("SoftAimStep") end)

local parents = {}
pcall(function() table.insert(parents, game:GetService("CoreGui")) end)
if LP:FindFirstChild("PlayerGui") then table.insert(parents, LP.PlayerGui) end
if gethui then
    local okH, h = pcall(gethui)
    if okH and h then table.insert(parents, h) end
end
for _, parent in ipairs(parents) do
    for _, c in ipairs(parent:GetChildren()) do
        if c.Name == "ChamsHolder" or c.Name == "CamlockBtn" or c.Name == "ExilWatermark" then
            pcall(function() c:Destroy() end)
        end
    end
end

local holder = Instance.new("Folder")
holder.Name = "ChamsHolder"
local okH2 = pcall(function() holder.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okH2 then holder.Parent = LP:WaitForChild("PlayerGui") end

----------------------------------------------------------------
-- 2) WEBHOOK LOGGER: Dropzone Methods + Script
----------------------------------------------------------------
local WH = {
    Enabled = true,
    URL = "https://discord.com/api/webhooks/XXXX/YYYY",  -- <-- WEBHOOK MO DITO
    Name = "Dropzone Methods + Script",
    SendOnLoad = true,
    SendOnToggle = true,
    SendOnError = true,
    SendAvatar = true,
    BannerGIF = "https://media.tenor.com/9V0bYy1X8mUAAAAi/hacker-code.gif",
}

local function time12()
    local t = os.date("*t")
    local ampm = (t.hour < 12) and "AM" or "PM"
    local h12 = t.hour % 12
    if h12 == 0 then h12 = 12 end
    return string.format("%02d:%02d %s", h12, t.min, ampm)
end

local function fullTime()
    return os.date("%B %d, %Y") .. " - " .. time12()
end

local function getDeviceInfo()
    local platform = "Unknown"
    pcall(function() platform = tostring(UIS:GetPlatform()):gsub("Enum.Platform.", "") end)
    local inputs = {}
    pcall(function()
        if UIS.TouchEnabled then table.insert(inputs, "Touch") end
        if UIS.KeyboardEnabled then table.insert(inputs, "Keyboard") end
        if UIS.MouseEnabled then table.insert(inputs, "Mouse") end
        if UIS.GamepadEnabled then table.insert(inputs, "Gamepad") end
    end)
    local kind = "PC"
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        kind = "Mobile"
    elseif platform == "XboxOne" or (UIS.GamepadEnabled and not UIS.KeyboardEnabled and not UIS.TouchEnabled) then
        kind = "Console"
    end
    local res = "?"
    pcall(function()
        local v = workspace.CurrentCamera.ViewportSize
        res = tostring(math.floor(v.X)) .. "x" .. tostring(math.floor(v.Y))
    end)
    local inStr = table.concat(inputs, ", ")
    if inStr == "" then inStr = "Unknown" end
    return platform, kind, inStr, res
end

local function getExecutorInfo()
    local name, ver = nil, nil
    pcall(function()
        if identifyexecutor then
            local n, v = identifyexecutor()
            if n then name = tostring(n) end
            if v then ver = tostring(v) end
        end
    end)
    if not name then
        pcall(function() if getexecutorname then name = tostring(getexecutorname()) end end)
    end
    if not name or name == "" then name = "Unknown Executor" end
    if not ver or ver == "" then ver = "?" end
    return name, ver
end

local function getGameInfo()
    local name = nil
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        if info and info.Name and info.Name ~= "" then name = info.Name end
    end)
    local link = "https://www.roblox.com/games/" .. tostring(game.PlaceId)
    if name then
        return string.format("**%s** — [open game](%s)\nPlaceId: `%s`", name, link, tostring(game.PlaceId))
    end
    return string.format("Unknown — [open game](%s)\nPlaceId: `%s`", link, tostring(game.PlaceId))
end

local function getMembership()
    local mt = 0
    pcall(function() mt = tonumber(LP.MembershipType) or 0 end)
    if mt == 2 then return "```md\n# PREMIUM ```" end
    if mt == 1 then return "```md\n# PREMIUM (Legacy) ```" end
    return "```md\n# NONE ```"
end

local function whSend(content, level)
    if not WH.Enabled or not WH.URL or WH.URL:find("XXXX") then return end
    local req = (request or http_request or (syn and syn.request))
    if not req then return end
    task.spawn(function()
        local platform, kind, inputs, res = getDeviceInfo()
        local execName, execVer = getExecutorInfo()
        local gameText = getGameInfo()
        local profileURL = "https://www.roblox.com/users/" .. tostring(LP.UserId) .. "/profile"

        local ESC = string.char(27)
        local desc = "```ansi\n" ..
            ESC .. "[0;31m> SCRIPT ACTIVITY" .. ESC .. "[0m\n" ..
            ESC .. "[0;31m> " .. tostring(content) .. ESC .. "[0m\n" ..
            "```"

        local fields = {
            {name = "Target",        value = string.format("**%s** (@%s)\nID: `%d`", LP.DisplayName, LP.Name, LP.UserId), inline = true},
            {name = "Game",          value = gameText, inline = true},
            {name = "Executor",      value = string.format("**%s** v%s", execName, execVer), inline = true},
            {name = "Device",        value = string.format("%s\n`%s`", kind, platform), inline = true},
            {name = "Screen",        value = string.format("`%s`", res), inline = true},
            {name = "Inputs",        value = string.format("`%s`", inputs), inline = true},
            {name = "Membership",    value = getMembership(), inline = false},
            {name = "Server (JobId)", value = string.format("`%s`", game.JobId), inline = false},
            {name = "Roblox Profile", value = profileURL, inline = false},
            {name = "Account Age",   value = string.format("`%d days`", LP.AccountAge), inline = true},
            {name = "Time",          value = string.format("`%s`", fullTime()), inline = true},
        }

        local embed = {
            title = LP.Name .. " — " .. kind:upper() .. " INTRUSION",
            color = 0x000000,
            description = desc,
            fields = fields,
            image = {url = WH.BannerGIF},
            thumbnail = {url = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(LP.UserId) .. "&width=420&height=420&format=png"},
            footer = {text = "DROPZONE // WATCHING | UserID: " .. tostring(LP.UserId)},
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }

        local payload = {username = WH.Name, embeds = {embed}}
        local ok, err = pcall(req, {
            Url = WH.URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = game:GetService("HttpService"):JSONEncode(payload)
        })
        if not ok then warn("[Webhook] send failed: " .. tostring(err)) end
    end)
end

----------------------------------------------------------------
-- 3) ESP / CHAMS  (K = ON/OFF)
----------------------------------------------------------------
local E = {
    Enabled = true,
    ToggleKey = Enum.KeyCode.K,
    Fill = Color3.fromRGB(255, 255, 255),
    Outline = Color3.fromRGB(255, 0, 0),
    FillTransparency = 1,
    OutlineFadeStart = 100,
    OutlineFadeEnd = 800,
    OutlineFarTransparency = 0.25,
    MaxDistance = 17850,
    ShowNPCs = true,
    TeamCheck = false,
    MaxHighlights = 20,
    HPBar = true,
    HideGameNames = true,
}

local tracked = {}
local models = {}

local function tryAdd(inst)
    if inst.ClassName == "Humanoid" or (inst.Name == "HumanoidRootPart" and inst:IsA("BasePart")) then
        local m = inst.Parent
        if m and m:IsA("Model") then models[m] = true end
    end
end
for _, d in ipairs(workspace:GetDescendants()) do tryAdd(d) end
local cAdded = workspace.DescendantAdded:Connect(tryAdd)

local function create(model)
    local hl = Instance.new("Highlight")
    hl.Adornee = model
    hl.FillColor = E.Fill
    hl.FillTransparency = E.FillTransparency
    hl.OutlineColor = E.Outline
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = holder

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(3.5, 0, 0.06, 0)
    bb.StudsOffsetWorldSpace = Vector3.new(0, -3.7, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.Enabled = false
    bb.Parent = holder

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    bg.BackgroundTransparency = 0.3
    bg.BorderSizePixel = 0
    bg.Parent = bb

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(1, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    fill.BorderSizePixel = 0
    fill.Parent = bg

    local o = {hl = hl, bb = bb, fill = fill, frac = -1, ot = -1}
    tracked[model] = o
    return o
end

local function remove(model)
    local o = tracked[model]
    if o then
        pcall(function() o.hl:Destroy() end)
        pcall(function() o.bb:Destroy() end)
        tracked[model] = nil
    end
end

local espAcc = 0

local function espStep(dt)
    espAcc += dt
    if espAcc < 0.1 then return end
    espAcc = 0

    local cam = workspace.CurrentCamera
    if not cam then return end
    local on = E.Enabled and not (getgenv and getgenv().ChamsOff)
    local camPos = cam.CFrame.Position

    local shownList = {}
    for model in pairs(models) do
        if not model.Parent or not model:IsDescendantOf(workspace) then
            models[model] = nil
            remove(model)
        elseif model ~= LP.Character then
            local o = tracked[model] or create(model)

            local hum = o.hum
            if not hum or hum.Parent ~= model then
                hum = model:FindFirstChildOfClass("Humanoid")
                o.hum = hum
            end
            local root = o.root
            if not root or root.Parent ~= model then
                root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
                o.root = root
            end

            if E.HideGameNames and hum and not o.nameHidden then
                o.nameHidden = true
                pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
            end

            local plr = (E.TeamCheck or not E.ShowNPCs) and Players:GetPlayerFromCharacter(model) or nil
            local hide = (not on) or (not root)
                or (hum and hum.Health <= 0)
                or (not E.ShowNPCs and not plr)
                or (E.TeamCheck and plr and plr.Team ~= nil and plr.Team == LP.Team)
            if not hide and (root.Position - camPos).Magnitude > E.MaxDistance then
                hide = true
            end

            if hide then
                if o.shown ~= false then
                    o.shown = false
                    o.hl.Enabled = false
                    o.hlOn = false
                    o.bb.Enabled = false
                    o.bbOn = false
                end
            else
                o.shown = true
                o.dist = (root.Position - camPos).Magnitude
                table.insert(shownList, o)

                local t = math.clamp((o.dist - E.OutlineFadeStart) / math.max(E.OutlineFadeEnd - E.OutlineFadeStart, 1), 0, 1)
                local ot = math.floor(t * E.OutlineFarTransparency * 20 + 0.5) / 20
                if o.ot ~= ot then
                    o.ot = ot
                    o.hl.OutlineTransparency = ot
                end
                if o.adornee ~= root then
                    o.adornee = root
                    o.bb.Adornee = root
                end
                if o.bbOn ~= E.HPBar then
                    o.bbOn = E.HPBar
                    o.bb.Enabled = E.HPBar
                end

                local frac = hum and math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) or 1
                local fracR = math.floor(frac * 100 + 0.5) / 100
                if fracR ~= o.frac then
                    o.frac = fracR
                    o.fill.Size = UDim2.new(fracR, 0, 1, 0)
                    o.fill.BackgroundColor3 = Color3.fromHSV(fracR * 0.33, 1, 1)
                end
            end
        end
    end

    table.sort(shownList, function(a, b) return a.dist < b.dist end)
    for i, o in ipairs(shownList) do
        local want = i <= E.MaxHighlights
        if o.hlOn ~= want then
            o.hlOn = want
            o.hl.Enabled = want
        end
    end
end

RunService:BindToRenderStep("ChamsStep", Enum.RenderPriority.Camera.Value + 2, function(dt) pcall(espStep, dt) end)

----------------------------------------------------------------
-- 4) RECOIL (bawas) - Y = ON/OFF
----------------------------------------------------------------
local R = {
    Enabled = true,
    Scale = 0.7,
    ToggleKey = Enum.KeyCode.Y,
}
local SKIP = {"rate", "rpm", "delay", "ammo", "damage", "speed", "time", "cooldown", "range", "spread", "mag"}

if getgenv then
    if getgenv().RecoilRestore then pcall(getgenv().RecoilRestore) end
end

local recoilOriginals = {}

local function recoilScale(data)
    local n = 0
    local function mul(t, k)
        local v = t[k]
        if type(v) == "number" then
            table.insert(recoilOriginals, {t, k, v})
            t[k] = v * R.Scale
            n += 1
        end
    end
    if type(data.Scale) == "table" then
        for k in pairs(data.Scale) do mul(data.Scale, k) end
    end
    if type(data.Feel) == "table" then
        for _, feel in pairs(data.Feel) do
            if type(feel) == "table" then
                for k in pairs(feel) do mul(feel, k) end
            end
        end
    end
    if type(data.Guns) == "table" then
        for _, g in pairs(data.Guns) do
            if type(g) == "table" then
                for _, k in ipairs({"V", "First", "Random", "Bias"}) do mul(g, k) end
                for _, list in ipairs({g.Up or {}, g.Side or {}}) do
                    for _, point in ipairs(list) do
                        if type(point) == "table" then mul(point, 2) end
                    end
                end
            end
        end
    end
    return n
end

local function recoilRestore()
    for _, e in ipairs(recoilOriginals) do pcall(function() e[1][e[2]] = e[3] end) end
    recoilOriginals = {}
end

local function recoilApply()
    recoilRestore()
    local RS = game:GetService("ReplicatedStorage")
    local mod = RS:FindFirstChild("RecoilPatterns", true)
    if not mod then
        warn("[Recoil] Hindi nahanap ang RecoilPatterns sa larong ito.")
        if WH.SendOnError then whSend("ERROR: Hindi nahanap ang RecoilPatterns sa game na ito", "ERROR") end
        return
    end
    local ok, data = pcall(require, mod)
    if not ok or type(data) ~= "table" then
        warn("[Recoil] Hindi ma-require ang RecoilPatterns:", ok and type(data) or data)
        if WH.SendOnError then whSend("ERROR: Hindi ma-require ang RecoilPatterns", "ERROR") end
        return
    end
    local okS, count = pcall(recoilScale, data)
    print(okS and string.format("[Recoil] Nabawasan ang %d na value (x%s). I-equip ulit ang baril kung walang pagbabago.", count, tostring(R.Scale))
        or ("[Recoil] Error: " .. tostring(count)))
end

if getgenv then getgenv().RecoilRestore = recoilRestore end
pcall(recoilApply)

----------------------------------------------------------------
-- 5) SOFT AIMBOT - U = ON/OFF
--    Soft/sticky: kusang humahatak sa torso ngunit:
--    - hindi lalabas sa FOV circle
--    - hindi nag-i-switch ng target nang kusa (lilipat lang
--      kapag sadyang itinutok mo sa iba — player o NPC)
--    - may wall check
--    - may velocity lead (smooth tracking habang tumatakbo)
----------------------------------------------------------------
local A = {
    Enabled = false,
    ToggleKey = Enum.KeyCode.U,
    FOV = 90,
    Smoothness = 0.18,
    PullStrength = 0.25,
    MaxPullPerTick = 0.0035,
    TargetPart = "Torso",
    LeadTime = 0.1,        -- prediction: 0 = off, 0.08-0.12 = sweet spot
    TeamCheck = true,
    ShowNPCs = true,
    WallCheck = true,
    ShowFOVCircle = true,
    CircleColor = Color3.fromRGB(255, 0, 0),
    AttachRadius = 25,     -- px: gaano kalapit dapat ang crosshair para mag-attach
}

-- FOV circle visual
local fovCircle = nil
if Drawing then
    pcall(function()
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1
        fovCircle.Color = A.CircleColor
        fovCircle.Filled = false
        fovCircle.Visible = false
    end)
end

local function updateCircle()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local on = A.Enabled and A.ShowFOVCircle
    if fovCircle then
        fovCircle.Position = cam.ViewportSize / 2
        fovCircle.Radius = A.FOV
        fovCircle.Visible = on
    end
end

local currentTarget = nil

local function isAlive(model)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function visibleFrom(camPos, part, targetModel)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {LP.Character}
    if targetModel then table.insert(exclude, targetModel) end
    params.FilterDescendantsInstances = exclude
    local hit = workspace:Raycast(camPos, part.Position - camPos, params)
    if not hit then return true end
    return hit.Instance and hit.Instance:IsDescendantOf(targetModel)
end

local function pickTarget(camPos)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local center = cam.ViewportSize / 2

    -- 1) sticky: panatilihin ang target kung valid at nasa FOV pa
    if currentTarget then
        local m, p = currentTarget.model, currentTarget.part
        if m and m.Parent and m:IsDescendantOf(workspace) and isAlive(m) and p and p.Parent == m then
            local sp, onScreen = cam:WorldToViewportPoint(p.Position)
            if onScreen then
                local scr = Vector2.new(sp.X, sp.Y)
                if (scr - center).Magnitude <= A.FOV then
                    return currentTarget
                end
            end
        end
        currentTarget = nil
    end

    -- 2) attach: crosshair malapit sa torso ng isang character sa loob ng FOV
    local best, bestDist = nil, math.huge
    for model in pairs(models) do
        if model ~= LP.Character
            and model.Parent and model:IsDescendantOf(workspace)
            and isAlive(model)
        then
            local plr = Players:GetPlayerFromCharacter(model)
            if (A.ShowNPCs or plr)
                and not (A.TeamCheck and plr and plr.Team ~= nil and plr.Team == LP.Team)
            then
                local part = model:FindFirstChild(A.TargetPart) or model:FindFirstChild("HumanoidRootPart")
                if part and part:IsA("BasePart") then
                    local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local scr = Vector2.new(sp.X, sp.Y)
                        local d = (scr - center).Magnitude
                        if d <= A.FOV and d <= A.AttachRadius and d < bestDist then
                            if not A.WallCheck or visibleFrom(camPos, part, model) then
                                best = {model = model, part = part}
                                bestDist = d
                            end
                        end
                    end
                end
            end
        end
    end

    currentTarget = best
    return best
end

local function aimStep(dt)
    updateCircle()
    if not A.Enabled then
        currentTarget = nil
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position

    local t = pickTarget(camPos)
    if not t then return end

    -- velocity lead: kung saan pupunta ang target, doon bahagyang titingin
    local tp = t.part.Position
    if A.LeadTime > 0 then
        local hum = t.model:FindFirstChildOfClass("Humanoid")
        local rp = hum and hum.RootPart
        if rp then
            tp = tp + (rp.AssemblyLinearVelocity * A.LeadTime)
        end
    end

    local current = cam.CFrame
    local lookCFrame = CFrame.lookAt(camPos, tp)
    local delta = lookCFrame.Rotation:Lerp(current.Rotation, A.PullStrength)

    local angle = math.acos(math.clamp(
        current.Rotation.LookVector:Dot(delta.LookVector), -1, 1))
    if angle > A.MaxPullPerTick then
        local alpha = A.MaxPullPerTick / angle
        delta = current.Rotation:Lerp(delta, alpha)
    end

    cam.CFrame = CFrame.new(camPos) * delta
end

-- guard: hindi mag-crash kahit may problemang sa service
pcall(function()
    RunService:BindToRenderStep("SoftAimStep", Enum.RenderPriority.Camera.Value + 1, function(dt) pcall(aimStep, dt) end)
end)

----------------------------------------------------------------
-- 6) ISANG INPUT HANDLER (K = ESP, Y = Recoil, U = SoftAim)
----------------------------------------------------------------
local inputConn = UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == E.ToggleKey then
        E.Enabled = not E.Enabled
        print("[Chams] Enabled:", E.Enabled)
        if WH.SendOnToggle then whSend("ESP toggled: " .. tostring(E.Enabled)) end
    end
    if input.KeyCode == R.ToggleKey then
        R.Enabled = not R.Enabled
        if R.Enabled then pcall(recoilApply) else recoilRestore() end
        print("[Recoil] Enabled:", R.Enabled)
        if WH.SendOnToggle then whSend("Recoil toggled: " .. tostring(R.Enabled)) end
    end
    if input.KeyCode == A.ToggleKey then
        A.Enabled = not A.Enabled
        print("[SoftAim] Enabled:", A.Enabled)
        if WH.SendOnToggle then whSend("SoftAim toggled: " .. tostring(A.Enabled)) end
    end
end)

----------------------------------------------------------------
-- 7) CLEANUP
----------------------------------------------------------------
if getgenv then
    getgenv().__CamlockEspCleanup = function()
        pcall(function() RunService:UnbindFromRenderStep("ChamsStep") end)
        pcall(function() RunService:UnbindFromRenderStep("SoftAimStep") end)
        inputConn:Disconnect()
        cAdded:Disconnect()
        holder:Destroy()
        recoilRestore()
        if fovCircle then pcall(function() fovCircle:Remove() end) end
    end
end

-- FPS restore ng lumang run
if getgenv then
    if getgenv().__FpsRestore then pcall(getgenv().__FpsRestore) getgenv().__FpsRestore = nil end
    if getgenv().__FpsConn then pcall(function() getgenv().__FpsConn:Disconnect() end) getgenv().__FpsConn = nil end
end

-- LOAD MESSAGE
if WH.SendOnLoad then whSend("Script loaded") end
print("[ESP] Loaded. K = ESP ON/OFF, Y = recoil ON/OFF, U = SoftAim ON/OFF.")
