----------------------------------------------------------------
-- 6) SOFT AIMBOT - U = ON/OFF
--    Soft aim: kusang humahatak papunta sa torso, pero:
--    - hindi lalabas sa loob ng FOV circle
--    - sticky target: hindi mag-i-switch ng kusa; lilipat lang
--      kung sadyang itinutok mo sa ibang tao/NPC
--    - may wall check (hindi humahatak kung may harang)
--    - smooth, parang normal na aim lang
----------------------------------------------------------------
local A = {
    Enabled = false,               -- default OFF (U = ON/OFF)
    ToggleKey = Enum.KeyCode.U,
    FOV = 90,                      -- radius sa pixels: dito lang maa-attach ang target
    Smoothness = 0.18,             -- 0.05 = sobrang smooth/bagal, 0.3 = mabilis humatak
    PullStrength = 0.25,           -- gaano ka-lakas ang "hatak" (soft = maliit, 1 = full lock)
    MaxPullPerTick = 0.0035,       -- hard cap ng rotation bawat frame (para soft talaga)
    TargetPart = "Torso",          -- default tutok: Torso (fallback: HumanoidRootPart)
    TeamCheck = true,              -- hindi tutukin ang ka-team
    ShowNPCs = true,               -- kasama ang NPC/bot
    WallCheck = true,
    ShowFOVCircle = true,          -- guhit ng FOV circle (visual guide)
    CircleColor = Color3.fromRGB(255, 0, 0),
}

-- ---------- FOV CIRCLE (Drawing API kung mayroon, fallback GUI) ----------
local fovCircle = nil
local fovGui = nil
if Drawing then
    pcall(function()
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1
        fovCircle.Color = A.CircleColor
        fovCircle.Filled = false
        fovCircle.Visible = false
    end)
end
if not fovCircle then
    pcall(function()
        fovGui = Instance.new("Frame")
        fovGui.AnchorPoint = Vector2.new(0.5, 0.5)
        fovGui.BackgroundTransparency = 1
        fovGui.BorderSizePixel = 1
        fovGui.BorderColor3 = A.CircleColor
        fovGui.Visible = false
        fovGui.Parent = holder
    end)
end

local function updateCircle()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.ViewportSize / 2
    if fovCircle then
        fovCircle.Position = pos
        fovCircle.Radius = A.FOV
        fovCircle.Visible = A.Enabled and A.ShowFOVCircle
    elseif fovGui then
        fovGui.Position = UDim2.new(0.5, 0, 0.5, 0)
        fovGui.Size = UDim2.new(0, A.FOV * 2, 0, A.FOV * 2)
        fovGui.Visible = A.Enabled and A.ShowFOVCircle
    end
end

-- ---------- TARGET PICKING ----------
-- sticky target: kapag may hawak na, siya pa rin habang valid.
-- lilipat LANG kung ang crosshair (gitna ng screen) ay sadyang
-- naka-tutok sa ibang character sa loob ng FOV.
local currentTarget = nil   -- {model=, part=}

local function isAlive(model)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function visibleFrom(camPos, part)
    -- wall check: raycast mula camera papunta sa target part
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {workspace.CurrentCamera}
    if LP.Character then table.insert(exclude, LP.Character) end
    if currentTarget and currentTarget.model then table.insert(exclude, currentTarget.model) end
    params.FilterDescendantsInstances = exclude
    local dir = part.Position - camPos
    local hit = workspace:Raycast(camPos, dir, params)
    -- kung ang unang natamaan ay parte ng target mismo, kitang-kita
    if not hit then return true end
    local char = hit.Instance:FindFirstAncestorOfClass("Model")
    return char ~= nil and char == (currentTarget and currentTarget.model or char) or hit.Instance:IsDescendantOf(currentTarget.model)
end

local function pickTarget(camPos)
    local cam = workspace.CurrentCamera
    if not cam then return nil end

    -- 1) sticky: panatilihin ang kasalukuyang target kung valid pa
    if currentTarget then
        local m, p = currentTarget.model, currentTarget.part
        local stillValid = m and m.Parent and m:IsDescendantOf(workspace)
            and isAlive(m) and p and p.Parent == m
            and (p.Position - camPos).Magnitude <= (A.FOV / (cam.ViewportSize.Y / cam.FieldOfView))  -- approx FOV check sa mundo
        if stillValid then
            -- screen-space check (ang totoong FOV circle)
            local sp, onScreen = cam:WorldToViewportPoint(p.Position)
            if onScreen then
                local scr = Vector2.new(sp.X, sp.Y)
                if (scr - cam.ViewportSize / 2).Magnitude <= A.FOV then
                    return currentTarget
                end
            end
        end
        currentTarget = nil  -- nawala/na-out ng FOV/patay = bitaw
    end

    -- 2) walang target: kung ang crosshair ay malapit sa isang tao sa loob ng FOV, doon maa-attach
    local best, bestDist = nil, math.huge
    local center = cam.ViewportSize / 2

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
                        -- ATTACH CONDITION: malapit ang crosshair sa torso (sadyang itinutok mo)
                        -- para hindi kusa humatak sa malayong tao: 25px ang attach threshold
                        if d <= A.FOV and d <= 25 and d < bestDist then
                            if not A.WallCheck or visibleFrom(camPos, part) then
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

-- ---------- SOFT AIM STEP ----------
local aimAcc = 0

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

    local tp = t.part.Position
    local lookCFrame = CFrame.lookAt(camPos, tp)

    -- SOFT: hindi ituturo nang diretso, kundi bahagi lang ng distansya
    -- ang bawat frame (PullStrength), tapos may hard cap bawat frame
    -- para hindi biglang humatak.
    local current = cam.CFrame
    local delta = lookCFrame.Rotation:Lerp(current.Rotation, A.PullStrength)
    -- cap: kung sobrang laki ng rotation nitong frame, bawasan
    local angle = math.acos(math.clamp(
        current.Rotation.LookVector:Dot(delta.LookVector), -1, 1))
    if angle > A.MaxPullPerTick then
        local alpha = A.MaxPullPerTick / angle
        delta = current.Rotation:Lerp(delta, alpha)
    end

    cam.CFrame = CFrame.new(camPos) * delta
end

-- paikot-ikot sa loob ng FOV: dahil sticky ang target at soft ang pull,
-- habang ina-adjust mo ang camera ng normal na aim, hinahabol lang ng
-- pull ang torso pero kaya mong ikot-ikotin ang aim sa loob ng circle.
-- Ito ang dahilan kaya hindi nag-r hard-lock.

RunService:BindToRenderStep("SoftAimStep", Enum.RenderPriority.Camera.Value + 1, function(dt) pcall(aimStep, dt) end)

-- toggle sa loob ng EXISTING input handler:
-- (idagdag ito sa loob ng inputConn na ginawa mo, hindi bago)
-- if input.KeyCode == A.ToggleKey then
--     A.Enabled = not A.Enabled
--     print("[SoftAim] Enabled:", A.Enabled)
--     if WH.SendOnToggle then whSend("SoftAim toggled: " .. tostring(A.Enabled)) end
-- end

if getgenv then
    local oldCleanup = getgenv().__CamlockEspCleanup
    getgenv().__CamlockEspCleanup = function()
        pcall(function() RunService:UnbindFromRenderStep("SoftAimStep") end)
        if oldCleanup then pcall(oldCleanup) end
    end
end
