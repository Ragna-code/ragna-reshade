local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function GetGuiParent()
    if gethui then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    return CoreGui
end

-- ==========================================
-- ระบบคีย์ (พิมพ์ตัวเล็กหรือตัวใหญ่ก็ได้หมด + ไม่ใบ้คีย์)
-- ==========================================
local KeyConfig = {
    KeyURL = "",
    FallbackKeys = {
        "rambo",
        "jonhft",
        "ragna",
        "dev"
    }
}

local function GetValidKeyList()
    local list = {}
    for _, k in ipairs(KeyConfig.FallbackKeys) do
        table.insert(list, string.lower(tostring(k)))
    end

    if KeyConfig.KeyURL ~= "" then
        local ok, body = pcall(function()
            return game:HttpGet(KeyConfig.KeyURL)
        end)
        if ok and type(body) == "string" then
            for line in string.gmatch(body, "[^\r\n]+") do
                local cleaned = string.lower(line:gsub("^%s+", ""):gsub("%s+$", ""))
                if cleaned ~= "" and not string.match(cleaned, "^#") then
                    table.insert(list, cleaned)
                end
            end
        end
    end

    return list
end

local function CheckKeyAnyCase(userInput)
    local cleanInput = string.lower(tostring(userInput or "")):gsub("^%s+", ""):gsub("%s+$", "")
    if cleanInput == "" then
        return false, "กรุณากรอกรหัสคีย์ก่อนครับ"
    end

    for _, validKey in ipairs(GetValidKeyList()) do
        if cleanInput == validKey then
            return true, "ยืนยันคีย์สำเร็จ กำลังเปิดเมนู..."
        end
    end

    return false, "รหัสคีย์ไม่ถูกต้อง"
end

-- ==========================================
-- เมนูหลัก RAGNA RESHADE (เวอร์ชัน Saimai Town)
-- ==========================================
local function OpenRagnaReShadeMain()
    local DefaultLighting = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FogColor = Lighting.FogColor,
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        ColorShift_Bottom = Lighting.ColorShift_Bottom,
        ColorShift_Top = Lighting.ColorShift_Top,
        ShadowSoftness = Lighting.ShadowSoftness,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
    }

    local ExistingAtmos = Lighting:FindFirstChildOfClass("Atmosphere")
    local DefaultAtmos = ExistingAtmos and {
        Density = ExistingAtmos.Density,
        Offset = ExistingAtmos.Offset,
        Color = ExistingAtmos.Color,
        Decay = ExistingAtmos.Decay,
        Glare = ExistingAtmos.Glare,
        Haze = ExistingAtmos.Haze
    } or nil

    local DefaultTerrainWater = Terrain and {
        WaterColor = Terrain.WaterColor,
        WaterTransparency = Terrain.WaterTransparency,
        WaterReflectance = Terrain.WaterReflectance,
        WaterWaveSize = Terrain.WaterWaveSize,
        WaterWaveSpeed = Terrain.WaterWaveSpeed
    } or nil

    local ModifiedParts = {}

    local function GetOrCreate(className, name)
        local obj = Lighting:FindFirstChild(name)
        if not obj then
            obj = Instance.new(className)
            obj.Name = name
            obj.Parent = Lighting
        end
        return obj
    end

    local Bloom = GetOrCreate("BloomEffect", "Ragna_Bloom")
    local ColorCorrection = GetOrCreate("ColorCorrectionEffect", "Ragna_ColorCorrection")
    local SunRays = GetOrCreate("SunRaysEffect", "Ragna_SunRays")
    local DepthOfField = GetOrCreate("DepthOfFieldEffect", "Ragna_DOF")
    local Atmosphere = ExistingAtmos or GetOrCreate("Atmosphere", "Ragna_Atmosphere")

    Bloom.Enabled = false
    ColorCorrection.Enabled = false
    SunRays.Enabled = false
    DepthOfField.Enabled = false

    local Sky = Lighting:FindFirstChildOfClass("Sky")
    local function EnsureSky()
        if not Sky then
            Sky = GetOrCreate("Sky", "Ragna_Sky")
            Sky.SkyboxBk = "rbxassetid://6444884337"
            Sky.SkyboxDn = "rbxassetid://6444884785"
            Sky.SkyboxFt = "rbxassetid://6444884337"
            Sky.SkyboxLf = "rbxassetid://6444884337"
            Sky.SkyboxRt = "rbxassetid://6444884337"
            Sky.SkyboxUp = "rbxassetid://6444884785"
            Sky.SunAngularSize = 14
            Sky.MoonAngularSize = 11
        end
    end

    local function ForceLightingTech()
        Lighting.GlobalShadows = true
        Lighting.ShadowSoftness = 0.25
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        if sethiddenproperty then
            pcall(function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Future) end)
        end
    end

    local MirrorWaterPart = nil
    local function RemoveMirrorWater()
        if MirrorWaterPart and MirrorWaterPart.Parent then MirrorWaterPart:Destroy() end
        MirrorWaterPart = nil
    end

    local function SpawnMirrorWaterInFront()
        RemoveMirrorWater()
        EnsureSky()
        ForceLightingTech()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local part = Instance.new("Part")
        part.Name = "Ragna_MirrorWaterPad"
        part.Size = Vector3.new(28, 0.25, 22)
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.Material = Enum.Material.Glass
        part.Reflectance = 0.92
        part.Transparency = 0.22
        part.Color = Color3.fromRGB(48, 128, 118)

        local lookDir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        if lookDir.Magnitude < 0.01 then lookDir = Vector3.new(0, 0, -1) end
        lookDir = lookDir.Unit

        local spawnPos = root.Position + (lookDir * 14) - Vector3.new(0, 2.75, 0)
        part.CFrame = CFrame.lookAt(spawnPos, spawnPos + lookDir)
        part.Parent = workspace
        MirrorWaterPart = part
    end

    local function ToggleSoftMist(state)
        if state then
            EnsureSky()
            ForceLightingTech()
            Bloom.Enabled = true
            Bloom.Intensity = 0.36
            Bloom.Size = 36
            Bloom.Threshold = 1.15
            Atmosphere.Density = 0.46
            Atmosphere.Offset = 0.15
            Atmosphere.Color = Color3.fromRGB(178, 186, 198)
            Atmosphere.Decay = Color3.fromRGB(130, 138, 152)
            Atmosphere.Glare = 0.25
            Atmosphere.Haze = 2.4
        else
            Bloom.Enabled = false
            Bloom.Intensity = 0
            if DefaultAtmos then
                for k, v in pairs(DefaultAtmos) do Atmosphere[k] = v end
            else
                Atmosphere.Density = 0
                Atmosphere.Offset = 0
                Atmosphere.Glare = 0
                Atmosphere.Haze = 0
            end
        end
    end

    local function RestoreModifiedParts()
        for part, data in pairs(ModifiedParts) do
            if part and part.Parent then
                pcall(function()
                    part.Material = data.Material
                    part.Reflectance = data.Reflectance
                    part.Color = data.Color
                end)
            end
        end
        table.clear(ModifiedParts)
    end

    local function ResetMistAndBloom()
        ToggleSoftMist(false)
        SunRays.Enabled = false
        SunRays.Intensity = 0
        SunRays.Spread = 0.5
        Lighting.FogStart = DefaultLighting.FogStart
        Lighting.FogEnd = DefaultLighting.FogEnd
        Lighting.FogColor = DefaultLighting.FogColor
    end

    local function ResetAllToDefault()
        RemoveMirrorWater()
        RestoreModifiedParts()
        for prop, val in pairs(DefaultLighting) do
            pcall(function() Lighting[prop] = val end)
        end
        ResetMistAndBloom()
        ColorCorrection.Enabled = false
        ColorCorrection.Brightness = 0
        ColorCorrection.Contrast = 0
        ColorCorrection.Saturation = 0
        ColorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
        DepthOfField.Enabled = false
        if Terrain and DefaultTerrainWater then
            for k, v in pairs(DefaultTerrainWater) do Terrain[k] = v end
        end
    end

    local function ApplySunsetPreset(warmthFactor)
        local w = math.clamp(warmthFactor or 1, 0.2, 2)
        EnsureSky()
        ForceLightingTech()
        Bloom.Enabled = true
        ColorCorrection.Enabled = true
        SunRays.Enabled = true

        Lighting.Brightness = math.clamp(1.85 * w, 0.8, 3.2)
        Lighting.ClockTime = 17.5
        Lighting.Ambient = Color3.fromRGB(60, 45, 42)
        Lighting.OutdoorAmbient = Color3.fromRGB(130, 95, 82)
        Lighting.ColorShift_Top = Color3.fromRGB(255, math.clamp(math.round(185 / w), 110, 230), math.clamp(math.round(125 / w), 75, 190))
        Lighting.ColorShift_Bottom = Color3.fromRGB(55, 40, 58)

        Bloom.Intensity = math.clamp(0.30 * w, 0.1, 0.85)
        Bloom.Size = 24
        Bloom.Threshold = 1.45

        ColorCorrection.Brightness = 0.01
        ColorCorrection.Contrast = 0.20
        ColorCorrection.Saturation = math.clamp(0.42 * w, 0.1, 0.9)
        ColorCorrection.TintColor = Color3.fromRGB(255, math.clamp(math.round(232 - (w - 1) * 25), 180, 255), math.clamp(math.round(210 - (w - 1) * 40), 140, 245))

        SunRays.Intensity = math.clamp(0.12 * w, 0.04, 0.45)
        SunRays.Spread = 0.65

        Atmosphere.Density = math.clamp(0.28 * w, 0.1, 0.7)
        Atmosphere.Offset = 0.15
        Atmosphere.Color = Color3.fromRGB(255, 190, 140)
        Atmosphere.Decay = Color3.fromRGB(170, 105, 80)
        Atmosphere.Glare = 0.22
        Atmosphere.Haze = math.clamp(1.1 * w, 0.4, 2.8)
    end

    local function ApplyPreset(mode)
        EnsureSky()
        ForceLightingTech()
        Bloom.Enabled = true
        ColorCorrection.Enabled = true
        SunRays.Enabled = true

        if mode == 1 then -- เช้าใสๆ ไม่แสบตา
            Lighting.Brightness = 1.55
            Lighting.ClockTime = 8.2
            Lighting.Ambient = Color3.fromRGB(60, 65, 78)
            Lighting.OutdoorAmbient = Color3.fromRGB(110, 118, 132)
            Lighting.ColorShift_Top = Color3.fromRGB(250, 248, 240)
            Lighting.ColorShift_Bottom = Color3.fromRGB(45, 55, 75)
            Bloom.Intensity = 0.18; Bloom.Size = 20; Bloom.Threshold = 1.9
            ColorCorrection.Brightness = 0; ColorCorrection.Contrast = 0.16; ColorCorrection.Saturation = 0.35; ColorCorrection.TintColor = Color3.fromRGB(252, 252, 255)
            SunRays.Intensity = 0.05; SunRays.Spread = 0.45
            Atmosphere.Density = 0.22; Atmosphere.Offset = 0.3; Atmosphere.Color = Color3.fromRGB(195, 208, 225); Atmosphere.Decay = Color3.fromRGB(110, 120, 138); Atmosphere.Glare = 0.08; Atmosphere.Haze = 0.9
        elseif mode == 2 then -- แสงเย็นพระอาทิตย์ตก
            ApplySunsetPreset(1)
        elseif mode == 3 then -- กลางคืนนีออนคมชัด
            Lighting.Brightness = 1.6
            Lighting.ClockTime = 21.5
            Lighting.Ambient = Color3.fromRGB(40, 46, 72)
            Lighting.OutdoorAmbient = Color3.fromRGB(70, 82, 118)
            Lighting.ColorShift_Top = Color3.fromRGB(125, 155, 255)
            Lighting.ColorShift_Bottom = Color3.fromRGB(25, 30, 52)
            Bloom.Intensity = 0.50; Bloom.Size = 26; Bloom.Threshold = 1.1
            ColorCorrection.Brightness = 0.03; ColorCorrection.Contrast = 0.22; ColorCorrection.Saturation = 0.38; ColorCorrection.TintColor = Color3.fromRGB(228, 238, 255)
            SunRays.Intensity = 0.03; SunRays.Spread = 0.4
            Atmosphere.Density = 0.24; Atmosphere.Offset = 0.3; Atmosphere.Color = Color3.fromRGB(70, 85, 130); Atmosphere.Decay = Color3.fromRGB(30, 35, 60); Atmosphere.Glare = 0.1; Atmosphere.Haze = 1.0
        end
    end

    local WaterGroundEnabled = false
    local WaterGroundReflect = 0.55
    local WaterGroundStyle = "7. พื้น Saimai Town (ถนน/ลานปูนเงา)"

    local function IsCandidateFloor(obj)
        if not obj:IsA("BasePart") or obj:IsA("Terrain") then return false end
        if obj.Name == "Ragna_MirrorWaterPad" then return false end
        if not obj.CanCollide then return false end
        local char = LocalPlayer.Character
        if char and obj:IsDescendantOf(char) then return false end
        if obj.Parent and obj.Parent:FindFirstChildOfClass("Humanoid") then return false end
        local wideEnough = (obj.Size.X >= 10 and obj.Size.Z >= 10)
        local flatEnough = (obj.Size.Y <= math.max(obj.Size.X, obj.Size.Z) * 0.5)
        return wideEnough and flatEnough
    end

    local function ToggleWaterGround(state, styleName, reflectVal)
        if not state then
            RestoreModifiedParts()
            return
        end
        EnsureSky()
        ForceLightingTech()
        local ref = reflectVal or 0.55

        for _, obj in ipairs(workspace:GetDescendants()) do
            if IsCandidateFloor(obj) then
                if not ModifiedParts[obj] then
                    ModifiedParts[obj] = {
                        Material = obj.Material,
                        Reflectance = obj.Reflectance,
                        Color = obj.Color
                    }
                end
                local origColor = ModifiedParts[obj].Color

                if string.find(styleName, "7. พื้น Saimai Town") then
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = math.clamp(ref * 0.65, 0.2, 0.75)
                    obj.Color = origColor:Lerp(Color3.fromRGB(75, 92, 108), 0.18)
                elseif string.find(styleName, "1. พื้นน้ำใส") then
                    obj.Material = Enum.Material.Glass
                    obj.Reflectance = ref
                    obj.Color = origColor:Lerp(Color3.fromRGB(45, 95, 125), 0.28)
                elseif string.find(styleName, "2. พื้นน้ำแข็ง") then
                    obj.Material = Enum.Material.Ice
                    obj.Reflectance = ref
                    obj.Color = origColor:Lerp(Color3.fromRGB(70, 125, 155), 0.25)
                elseif string.find(styleName, "3. พื้นน้ำเปียกฝน") then
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = math.clamp(ref * 0.75, 0.15, 0.7)
                    obj.Color = origColor:Lerp(Color3.fromRGB(35, 45, 58), 0.25)
                elseif string.find(styleName, "4. พื้นน้ำลากูน") then
                    obj.Material = Enum.Material.Glass
                    obj.Reflectance = ref
                    obj.Color = origColor:Lerp(Color3.fromRGB(20, 145, 165), 0.35)
                elseif string.find(styleName, "5. พื้นกระจกเงา") then
                    obj.Material = Enum.Material.Glass
                    obj.Reflectance = math.clamp(ref + 0.25, 0.4, 1)
                    obj.Color = origColor:Lerp(Color3.fromRGB(85, 110, 130), 0.18)
                end
            end
        end
    end

    local function ToggleRealWater(state)
        EnsureSky()
        ForceLightingTech()
        if Terrain then
            if state then
                Terrain.WaterColor = Color3.fromRGB(22, 95, 130)
                Terrain.WaterTransparency = 0.78
                Terrain.WaterReflectance = 1
                Terrain.WaterWaveSize = 0.22
                Terrain.WaterWaveSpeed = 14
            elseif DefaultTerrainWater then
                for k, v in pairs(DefaultTerrainWater) do Terrain[k] = v end
            end
        end
    end

    local FpsGui = Instance.new("ScreenGui")
    FpsGui.Name = "Ragna_WhiteFPS"
    FpsGui.ResetOnSpawn = false
    FpsGui.IgnoreGuiInset = true
    FpsGui.Parent = GetGuiParent()

    local FpsLabel = Instance.new("TextLabel")
    FpsLabel.AnchorPoint = Vector2.new(1, 0)
    FpsLabel.Position = UDim2.new(1, -18, 0, 14)
    FpsLabel.Size = UDim2.fromOffset(140, 28)
    FpsLabel.BackgroundTransparency = 1
    FpsLabel.Text = "FPS: --"
    FpsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    FpsLabel.TextStrokeTransparency = 0.65
    FpsLabel.TextXAlignment = Enum.TextXAlignment.Right
    FpsLabel.Font = Enum.Font.GothamBold
    FpsLabel.TextSize = 16
    FpsLabel.Visible = false
    FpsLabel.Parent = FpsGui

    local frameCounter, fpsTimer = 0, 0
    RunService.RenderStepped:Connect(function(dt)
        if FpsLabel.Visible then
            frameCounter += 1
            fpsTimer += dt
            if fpsTimer >= 0.35 then
                FpsLabel.Text = "FPS: " .. tostring(math.round(frameCounter / fpsTimer))
                frameCounter = 0
                fpsTimer = 0
            end
        end
    end)

    local function ApplyFPSCap(fpsVal)
        if setfpscap then
            pcall(function() setfpscap(fpsVal) end)
        end
    end

    local Window = WindUI:CreateWindow({
        Title = "RAGNA RESHADE",
        Icon = "sparkles",
        Author = "Saimai Town Edition (กด F เปิด/ปิด)",
        Folder = "RagnaReShade_SaimaiTown",
        Size = UDim2.fromOffset(500, 390),
        Transparent = true,
        Theme = "Dark",
        SideBarWidth = 148,
        Key = Enum.KeyCode.F,
        OpenButton = {
            Title = "รีเชด",
            Icon = "sparkles",
            CornerRadius = UDim.new(1, 0),
            StrokeThickness = 2,
            Color = ColorSequence.new(Color3.fromHex("#00E5FF"), Color3.fromHex("#7C4DFF")),
            OnlyMobile = false,
            Enabled = true,
            Draggable = true
        }
    })

    local UnlockMouseEnabled = true
    local function IsWindUIVisible()
        local targetParent = GetGuiParent()
        for _, gui in ipairs(targetParent:GetChildren()) do
            if gui:IsA("ScreenGui") and (string.find(gui.Name, "WindUI") or gui:FindFirstChild("Main", true)) then
                for _, frame in ipairs(gui:GetDescendants()) do
                    if frame:IsA("Frame") and frame.AbsoluteSize.X > 350 and frame.AbsoluteSize.Y > 250 and frame.Visible then
                        return true
                    end
                end
            end
        end
        return false
    end

    RunService.RenderStepped:Connect(function()
        if UnlockMouseEnabled and IsWindUIVisible() then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        end
    end)

    local currentSunsetWarmth = 1

    local PresetTab = Window:Tab({ Title = "โหมดภาพสวย", Icon = "sparkles" })
    PresetTab:Toggle({
        Title = "เปิด/ปิด โหมดฟุ้งๆ (Soft Mist / Foggy)",
        Desc = "เปิดหมอกฟุ้งละมุนและแสงฟุ้งนุ่มๆ",
        Value = false,
        Callback = function(state) ToggleSoftMist(state) end
    })
    PresetTab:Dropdown({
        Title = "เลือกโหมดภาพสวย",
        Values = {
            "1. เช้าใสๆ ไม่แสบตา",
            "2. แสงเย็นพระอาทิตย์ตก",
            "3. กลางคืนนีออนคมชัด"
        },
        Value = "1. เช้าใสๆ ไม่แสบตา",
        Callback = function(opt)
            ApplyPreset(tonumber(string.sub(opt, 1, 1)) or 1)
            WindUI:Notify({ Title = "รีเชด", Content = "ใช้งาน: " .. opt, Duration = 2 })
        end
    })
    PresetTab:Button({
        Title = "เปิดแสงเย็นพระอาทิตย์ตก",
        Desc = "ปรับแสงเย็นโทนพระอาทิตย์ตกทันที",
        Callback = function() ApplySunsetPreset(currentSunsetWarmth) end
    })
    PresetTab:Slider({
        Title = "ความเข้มแสงพระอาทิตย์ตก",
        Step = 0.1,
        Value = { Min = 0.2, Max = 2.0, Default = 1.0 },
        Callback = function(val)
            currentSunsetWarmth = val
            ApplySunsetPreset(currentSunsetWarmth)
        end
    })
    PresetTab:Slider({
        Title = "ชั่วโมงพระอาทิตย์ตก (ClockTime)",
        Step = 0.1,
        Value = { Min = 16.5, Max = 19.0, Default = 17.5 },
        Callback = function(val) Lighting.ClockTime = val end
    })
    PresetTab:Button({
        Title = "รีค่าความฟุ้ง / หมอก / แสงฟุ้ง (แยกเฉพาะ)",
        Desc = "คืนค่าฟุ้ง หมอก บลูม และลำแสงกลับเป็นค่าเดิม",
        Callback = function()
            ResetMistAndBloom()
            WindUI:Notify({ Title = "รีเชด", Content = "รีค่าความฟุ้งและหมอกแล้ว", Duration = 2 })
        end
    })
    PresetTab:Button({
        Title = "🔄 รีเซ็ตทั้งหมดกลับเป็นค่าเดิมของแมพ",
        Desc = "คืนค่าแสง สี หมอก พื้นน้ำ พื้นผิว และแผ่นน้ำจำลองทั้งหมด",
        Callback = function()
            ResetAllToDefault()
            WindUI:Notify({ Title = "รีเชด", Content = "รีเซ็ตทั้งหมดกลับเป็นค่าเดิมแล้ว", Duration = 2 })
        end
    })

    local MistTab = Window:Tab({ Title = "ปรับฟุ้งๆ แยก", Icon = "cloud" })
    MistTab:Toggle({
        Title = "เปิด/ปิด โหมดฟุ้งๆ (Soft Mist)",
        Desc = "สวิตช์เปิด-ปิดความฟุ้งละมุน",
        Value = false,
        Callback = function(state) ToggleSoftMist(state) end
    })
    MistTab:Slider({
        Title = "ความฟุ้งระยะไกล (Atmosphere Density)",
        Step = 0.02,
        Value = { Min = 0, Max = 1, Default = DefaultAtmos and DefaultAtmos.Density or 0 },
        Callback = function(val) EnsureSky(); Atmosphere.Density = val end
    })
    MistTab:Slider({
        Title = "ความฟุ้งละมุน (Atmosphere Haze)",
        Step = 0.1,
        Value = { Min = 0, Max = 5, Default = DefaultAtmos and DefaultAtmos.Haze or 0 },
        Callback = function(val) EnsureSky(); Atmosphere.Haze = val end
    })
    MistTab:Slider({
        Title = "แสงฟุ้งรอบวัตถุสว่าง (Bloom Intensity)",
        Step = 0.05,
        Value = { Min = 0, Max = 1.5, Default = 0 },
        Callback = function(val)
            Bloom.Enabled = (val > 0)
            Bloom.Intensity = val
            Bloom.Size = 32
            Bloom.Threshold = 1.15
        end
    })
    MistTab:Slider({
        Title = "ลำแสงพระอาทิตย์ (SunRays)",
        Step = 0.02,
        Value = { Min = 0, Max = 0.8, Default = 0 },
        Callback = function(val)
            SunRays.Enabled = (val > 0)
            SunRays.Intensity = val
            SunRays.Spread = 0.5
        end
    })
    MistTab:Button({
        Title = "รีค่าความฟุ้ง / หมอก / แสงฟุ้ง",
        Desc = "ล้างค่าฟุ้งและหมอกที่ปรับแยกไว้",
        Callback = function()
            ResetMistAndBloom()
            WindUI:Notify({ Title = "รีเชด", Content = "รีค่าความฟุ้งและหมอกเรียบร้อย", Duration = 2 })
        end
    })

    local WaterTab = Window:Tab({ Title = "พื้นน้ำ & เงา", Icon = "droplets" })
    WaterTab:Toggle({
        Title = "เปิดใช้งานพื้นเงา / พื้นน้ำที่เลือก",
        Desc = "ปรับพื้นถนน/ลานกว้างตามสไตล์ที่เลือก (เดินได้ปกติ)",
        Value = false,
        Callback = function(state)
            WaterGroundEnabled = state
            ToggleWaterGround(state, WaterGroundStyle, WaterGroundReflect)
        end
    })
    WaterTab:Dropdown({
        Title = "เลือกแบบพื้นผิว / พื้นน้ำ",
        Values = {
            "7. พื้น Saimai Town (ถนน/ลานปูนเงา)",
            "1. พื้นน้ำใสสะท้อนเงา (Glass Water)",
            "2. พื้นน้ำแข็งเงาใส (Ice Water)",
            "3. พื้นน้ำเปียกฝน (Wet Floor)",
            "4. พื้นน้ำลากูน (Lagoon Teal)",
            "5. พื้นกระจกเงา (Mirror Gloss)"
        },
        Value = "7. พื้น Saimai Town (ถนน/ลานปูนเงา)",
        Callback = function(opt)
            WaterGroundStyle = opt
            if WaterGroundEnabled then ToggleWaterGround(true, WaterGroundStyle, WaterGroundReflect) end
        end
    })
    WaterTab:Slider({
        Title = "ความแรงเงาสะท้อนบนพื้น",
        Step = 0.05,
        Value = { Min = 0.1, Max = 1, Default = 0.55 },
        Callback = function(val)
            WaterGroundReflect = val
            if WaterGroundEnabled then ToggleWaterGround(true, WaterGroundStyle, WaterGroundReflect) end
        end
    })
    WaterTab:Button({
        Title = "วางแผ่นน้ำสะท้อนเงาข้างหน้า (เดินทะลุได้)",
        Desc = "สร้างผิวน้ำสะท้อนเงาด้านหน้าตัวละครเพื่อถ่ายรูป/เช็กเงา",
        Callback = function()
            SpawnMirrorWaterInFront()
            WindUI:Notify({ Title = "รีเชด", Content = "วางแผ่นน้ำสะท้อนเงาด้านหน้าแล้ว", Duration = 2 })
        end
    })
    WaterTab:Button({
        Title = "ลบแผ่นน้ำสะท้อนเงาจำลอง",
        Desc = "ลบแผ่นน้ำจำลองที่วางไว้ออก",
        Callback = function()
            RemoveMirrorWater()
            WindUI:Notify({ Title = "รีเชด", Content = "ลบแผ่นน้ำจำลองแล้ว", Duration = 2 })
        end
    })
    WaterTab:Toggle({
        Title = "ปรับน้ำทะเล/แม่น้ำในแมพให้ใสสะท้อนเงา",
        Desc = "เพิ่มความใสและคลื่นสะท้อนให้น้ำจริงในแมพ",
        Value = false,
        Callback = function(state) ToggleRealWater(state) end
    })

    local TuneTab = Window:Tab({ Title = "สี & แสงเพิ่ม", Icon = "sliders" })
    TuneTab:Slider({
        Title = "ความสดของสี (Saturation)",
        Step = 0.05,
        Value = { Min = -0.5, Max = 1.5, Default = 0 },
        Callback = function(val) ColorCorrection.Enabled = true; ColorCorrection.Saturation = val end
    })
    TuneTab:Slider({
        Title = "ความคมชัด/เข้มข้น (Contrast)",
        Step = 0.02,
        Value = { Min = -0.5, Max = 0.8, Default = 0 },
        Callback = function(val) ColorCorrection.Enabled = true; ColorCorrection.Contrast = val end
    })
    TuneTab:Slider({
        Title = "ความสว่างแสงแดด (Brightness)",
        Step = 0.05,
        Value = { Min = 0.2, Max = 4, Default = DefaultLighting.Brightness },
        Callback = function(val) Lighting.Brightness = val end
    })
    TuneTab:Slider({
        Title = "เวลาในเกม (ClockTime)",
        Step = 0.2,
        Value = { Min = 0, Max = 24, Default = DefaultLighting.ClockTime },
        Callback = function(val) Lighting.ClockTime = val end
    })
    TuneTab:Toggle({
        Title = "เบลอฉากหลัง (Depth of Field)",
        Desc = "เบลอระยะไกลให้ภาพมีมิติมากขึ้น",
        Value = false,
        Callback = function(state)
            DepthOfField.Enabled = state
            DepthOfField.FarIntensity = 0.25
            DepthOfField.FocusDistance = 40
            DepthOfField.InFocusRadius = 30
            DepthOfField.NearIntensity = 0
        end
    })

    local FpsTab = Window:Tab({ Title = "FPS & ตั้งค่า", Icon = "gauge" })
    FpsTab:Slider({
        Title = "กำหนดค่า FPS (60 - 560)",
        Step = 10,
        Value = { Min = 60, Max = 560, Default = 240 },
        Callback = function(val) ApplyFPSCap(val) end
    })
    FpsTab:Button({
        Title = "ปลดล็อกสูงสุด 560 FPS ทันที",
        Desc = "ตั้งค่าลิมิตเฟรมเป็น 560 FPS (ขึ้นอยู่กับตัวรันและสเปคเครื่อง)",
        Callback = function()
            ApplyFPSCap(560)
            WindUI:Notify({ Title = "FPS Cap", Content = "ตั้งค่า FPS เป็น 560 แล้ว", Duration = 2 })
        end
    })
    FpsTab:Toggle({
        Title = "แสดงตัวนับ FPS มุมขวาบน (อักษรสีขาว)",
        Desc = "แสดงตัวเลข FPS สีขาวล้วนที่มุมขวาบนของหน้าจอ",
        Value = false,
        Callback = function(state) FpsLabel.Visible = state end
    })
    FpsTab:Keybind({
        Title = "ปุ่มเปิด/ปิดเมนู (ค่าเริ่มต้น F)",
        Desc = "คลิกเพื่อเปลี่ยนปุ่มคีย์ลัดได้ตามต้องการ",
        Value = "F",
        Callback = function(v)
            if Enum.KeyCode[v] then Window:SetToggleKey(Enum.KeyCode[v]) end
        end
    })
    FpsTab:Toggle({
        Title = "โชว์เมาส์อัตโนมัติเวลาเปิดเมนู",
        Desc = "ช่วยให้กดเมนูได้แม้เล่นมุมมองที่ 1 หรือ Shift Lock",
        Value = true,
        Callback = function(state) UnlockMouseEnabled = state end
    })
end

-- ==========================================
-- หน้าต่างใส่คีย์ (ไม่บอกชื่อคีย์ + รองรับพิมพ์เล็ก/ใหญ่)
-- ==========================================
local function CreateSimpleKeyUI()
    local old = GetGuiParent():FindFirstChild("Ragna_SimpleKeyUI")
    if old then old:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Ragna_SimpleKeyUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = GetGuiParent()

    local Backdrop = Instance.new("Frame")
    Backdrop.Size = UDim2.fromScale(1, 1)
    Backdrop.BackgroundColor3 = Color3.fromRGB(4, 6, 12)
    Backdrop.BackgroundTransparency = 0.45
    Backdrop.BorderSizePixel = 0
    Backdrop.Parent = ScreenGui

    local Card = Instance.new("Frame")
    Card.AnchorPoint = Vector2.new(0.5, 0.5)
    Card.Position = UDim2.fromScale(0.5, 0.5)
    Card.Size = UDim2.fromOffset(380, 210)
    Card.BackgroundColor3 = Color3.fromRGB(12, 16, 28)
    Card.BorderSizePixel = 0
    Card.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 16)
    Corner.Parent = Card

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(0, 240, 255)
    Stroke.Thickness = 1.6
    Stroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Position = UDim2.fromOffset(18, 16)
    Title.Size = UDim2.new(1, -36, 0, 24)
    Title.BackgroundTransparency = 1
    Title.Text = "RAGNA RESHADE • KEY SYSTEM"
    Title.TextColor3 = Color3.fromRGB(0, 240, 255)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Font = Enum.Font.GothamBlack
    Title.TextSize = 15
    Title.Parent = Card

    local Sub = Instance.new("TextLabel")
    Sub.Position = UDim2.fromOffset(18, 40)
    Sub.Size = UDim2.new(1, -36, 0, 20)
    Sub.BackgroundTransparency = 1
    Sub.Text = "กรอกรหัสคีย์เพื่อเข้าใช้งานเมนู"
    Sub.TextColor3 = Color3.fromRGB(150, 165, 195)
    Sub.TextXAlignment = Enum.TextXAlignment.Left
    Sub.Font = Enum.Font.Gotham
    Sub.TextSize = 12
    Sub.Parent = Card

    local Box = Instance.new("TextBox")
    Box.Position = UDim2.fromOffset(18, 70)
    Box.Size = UDim2.new(1, -36, 0, 42)
    Box.BackgroundColor3 = Color3.fromRGB(20, 27, 45)
    Box.Text = ""
    Box.PlaceholderText = "ใส่รหัสคีย์ที่นี่"
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.PlaceholderColor3 = Color3.fromRGB(115, 130, 160)
    Box.ClearTextOnFocus = false
    Box.Font = Enum.Font.Code
    Box.TextSize = 14
    Box.Parent = Card

    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius = UDim.new(0, 10)
    BoxCorner.Parent = Box

    local Msg = Instance.new("TextLabel")
    Msg.Position = UDim2.fromOffset(18, 118)
    Msg.Size = UDim2.new(1, -36, 0, 20)
    Msg.BackgroundTransparency = 1
    Msg.Text = ""
    Msg.TextColor3 = Color3.fromRGB(130, 215, 255)
    Msg.TextXAlignment = Enum.TextXAlignment.Left
    Msg.Font = Enum.Font.GothamMedium
    Msg.TextSize = 12
    Msg.Parent = Card

    local Btn = Instance.new("TextButton")
    Btn.Position = UDim2.fromOffset(18, 148)
    Btn.Size = UDim2.new(1, -36, 0, 42)
    Btn.BackgroundColor3 = Color3.fromRGB(0, 215, 240)
    Btn.Text = "ยืนยันคีย์"
    Btn.TextColor3 = Color3.fromRGB(6, 10, 18)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.Parent = Card

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 10)
    BtnCorner.Parent = Btn

    local conn = RunService.RenderStepped:Connect(function()
        if not ScreenGui.Parent then return end
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)

    Btn.MouseButton1Click:Connect(function()
        Btn.Text = "กำลังเช็ก..."
        local ok, info = CheckKeyAnyCase(Box.Text)
        if ok then
            Msg.TextColor3 = Color3.fromRGB(0, 255, 163)
            Msg.Text = info
            task.wait(0.2)
            if conn then conn:Disconnect() end
            ScreenGui:Destroy()
            OpenRagnaReShadeMain()
        else
            Btn.Text = "ยืนยันคีย์"
            Msg.TextColor3 = Color3.fromRGB(255, 90, 130)
            Msg.Text = info
            local p = Card.Position
            TweenService:Create(Card, TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true), {
                Position = p + UDim2.fromOffset(8, 0)
            }):Play()
        end
    end)
end

CreateSimpleKeyUI()
