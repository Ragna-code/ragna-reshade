local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local SAVE_FOLDER = "RagnaReShade_SaimaiTown"
local SAVE_FILE = SAVE_FOLDER .. "/saved_settings.json"

local function GetGuiParent()
    if gethui then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    return CoreGui
end

local function SaveUserSettings(tbl)
    if not writefile then return end
    pcall(function()
        if makefolder and isfolder and not isfolder(SAVE_FOLDER) then
            makefolder(SAVE_FOLDER)
        end
        writefile(SAVE_FILE, HttpService:JSONEncode(tbl))
    end)
end

local function LoadUserSettings()
    if not (isfile and readfile and isfile(SAVE_FILE)) then return nil end
    local ok, raw = pcall(readfile, SAVE_FILE)
    if not ok or not raw or raw == "" then return nil end
    local decOk, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if decOk and type(data) == "table" then
        return data
    end
    return nil
end

local function ClearUserSettings()
    if delfile and isfile and isfile(SAVE_FILE) then
        pcall(delfile, SAVE_FILE)
    end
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
-- รายการโทนสี UI ทั้งเมนู
-- ==========================================
local UI_THEMES = {
    ["ใส (Transparent)"] = {
        Bg = Color3.fromRGB(16, 20, 30),
        Accent = Color3.fromRGB(0, 229, 255),
        Stroke = Color3.fromRGB(180, 235, 255)
    },
    ["ฟ้า (Blue)"] = {
        Bg = Color3.fromRGB(12, 28, 56),
        Accent = Color3.fromRGB(30, 144, 255),
        Stroke = Color3.fromRGB(90, 185, 255)
    },
    ["แดง (Red)"] = {
        Bg = Color3.fromRGB(54, 14, 22),
        Accent = Color3.fromRGB(255, 59, 88),
        Stroke = Color3.fromRGB(255, 115, 135)
    },
    ["เหลือง (Yellow)"] = {
        Bg = Color3.fromRGB(56, 46, 12),
        Accent = Color3.fromRGB(255, 208, 25),
        Stroke = Color3.fromRGB(255, 226, 105)
    },
    ["เขียว (Green)"] = {
        Bg = Color3.fromRGB(12, 48, 30),
        Accent = Color3.fromRGB(22, 219, 125),
        Stroke = Color3.fromRGB(105, 245, 175)
    },
    ["ม่วง (Purple)"] = {
        Bg = Color3.fromRGB(36, 16, 62),
        Accent = Color3.fromRGB(168, 85, 247),
        Stroke = Color3.fromRGB(205, 155, 255)
    },
    ["ชมพู (Pink)"] = {
        Bg = Color3.fromRGB(58, 16, 42),
        Accent = Color3.fromRGB(255, 77, 166),
        Stroke = Color3.fromRGB(255, 145, 200)
    },
    ["ขาว (White)"] = {
        Bg = Color3.fromRGB(238, 242, 248),
        Accent = Color3.fromRGB(30, 41, 59),
        Stroke = Color3.fromRGB(255, 255, 255)
    },
    ["ดำ (Black)"] = {
        Bg = Color3.fromRGB(10, 10, 14),
        Accent = Color3.fromRGB(148, 163, 184),
        Stroke = Color3.fromRGB(60, 65, 78)
    }
}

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

    local UserState = {
        SoftMist = false,
        PresetMode = 1,
        SunsetWarmth = 1.0,
        ClockTime = DefaultLighting.ClockTime,
        Brightness = DefaultLighting.Brightness,
        Saturation = 0,
        Contrast = 0,
        DOF = false,
        WaterGroundEnabled = false,
        WaterGroundReflect = 0.55,
        WaterGroundStyle = "7. พื้น Saimai Town (ถนน/ลานปูนเงา)",
        RealWater = false,
        FpsCap = 240,
        ShowFps = false,
        HideWhenRecording = false,
        UiTheme = "ใส (Transparent)",
        MenuTransparency = 0.35,
        MenuOpen = true,
        BarPosX = 0.5,
        BarOffsetX = 0,
        BarOffsetY = -14,
        ToggleKey = "F",
        UnlockMouse = true
    }

    local savedData = LoadUserSettings()
    if savedData then
        for k, v in pairs(savedData) do
            if UserState[k] ~= nil then
                UserState[k] = v
            end
        end
    end

    local function PersistState()
        SaveUserSettings(UserState)
    end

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
        UserState.SoftMist = false
        SunRays.Enabled = false
        SunRays.Intensity = 0
        SunRays.Spread = 0.5
        Lighting.FogStart = DefaultLighting.FogStart
        Lighting.FogEnd = DefaultLighting.FogEnd
        Lighting.FogColor = DefaultLighting.FogColor
        PersistState()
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

        if mode == 1 then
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
        elseif mode == 2 then
            ApplySunsetPreset(UserState.SunsetWarmth)
        elseif mode == 3 then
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
        Folder = SAVE_FOLDER,
        Size = UDim2.fromOffset(500, 390),
        Transparent = true,
        Theme = "Dark",
        SideBarWidth = 148,
        Key = Enum.KeyCode[UserState.ToggleKey] or Enum.KeyCode.F,
        OpenButton = {
            Title = "รีเชด",
            Icon = "sparkles",
            CornerRadius = UDim.new(1, 0),
            StrokeThickness = 0,
            Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
            OnlyMobile = false,
            Enabled = false,
            Draggable = false
        }
    })

    -- ==========================================
    -- แท็บขีดสีขาวสไตล์ iPhone (กดแล้วโชว์เมนูขึ้นมาแน่นอน)
    -- ==========================================
    local IphoneBarGui = Instance.new("ScreenGui")
    IphoneBarGui.Name = "Ragna_IphoneHomeBar"
    IphoneBarGui.ResetOnSpawn = false
    IphoneBarGui.IgnoreGuiInset = true
    IphoneBarGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    IphoneBarGui.Parent = GetGuiParent()

    local BarHitArea = Instance.new("TextButton")
    BarHitArea.Name = "IphoneBarHitArea"
    BarHitArea.AnchorPoint = Vector2.new(0.5, 1)
    BarHitArea.Position = UDim2.new(UserState.BarPosX or 0.5, UserState.BarOffsetX or 0, 1, UserState.BarOffsetY or -14)
    BarHitArea.Size = UDim2.fromOffset(184, 30)
    BarHitArea.BackgroundTransparency = 1
    BarHitArea.Text = ""
    BarHitArea.AutoButtonColor = false
    BarHitArea.Active = true
    BarHitArea.ZIndex = 999
    BarHitArea.Parent = IphoneBarGui

    local WhiteBarLine = Instance.new("Frame")
    WhiteBarLine.Name = "WhiteBarLine"
    WhiteBarLine.AnchorPoint = Vector2.new(0.5, 0.5)
    WhiteBarLine.Position = UDim2.fromScale(0.5, 0.5)
    WhiteBarLine.Size = UDim2.fromOffset(154, 6)
    WhiteBarLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    WhiteBarLine.BackgroundTransparency = 0.05
    WhiteBarLine.BorderSizePixel = 0
    WhiteBarLine.ZIndex = 999
    WhiteBarLine.Parent = BarHitArea

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(1, 0)
    BarCorner.Parent = WhiteBarLine

    local BarShadow = Instance.new("UIStroke")
    BarShadow.Color = Color3.fromRGB(15, 23, 42)
    BarShadow.Thickness = 0.9
    BarShadow.Transparency = 0.6
    BarShadow.Parent = WhiteBarLine

    local function GetAllGuiRoots()
        local roots = { GetGuiParent(), CoreGui }
        local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then table.insert(roots, pg) end
        return roots
    end

    local function IsOurCustomGui(gui)
        return gui == IphoneBarGui or gui == FpsGui or gui.Name == "Ragna_SimpleKeyUI"
    end

    local function IsWindWindowFrame(obj)
        if not (obj:IsA("Frame") or obj:IsA("CanvasGroup")) then return false end
        if obj.AbsoluteSize.X >= 260 and obj.AbsoluteSize.Y >= 180 then
            return true
        end
        local nameLow = string.lower(obj.Name)
        if nameLow == "main" or nameLow == "window" or string.find(nameLow, "window") then
            return true
        end
        return false
    end

    local function ForceMenuVisibility(show)
        local touchedAny = false
        for _, root in ipairs(GetAllGuiRoots()) do
            pcall(function()
                for _, gui in ipairs(root:GetChildren()) do
                    if gui:IsA("ScreenGui") and not IsOurCustomGui(gui) then
                        if show then
                            gui.Enabled = true
                        end
                        for _, desc in ipairs(gui:GetDescendants()) do
                            if IsWindWindowFrame(desc) then
                                desc.Visible = show
                                touchedAny = true
                            end
                        end
                    end
                end
            end)
        end

        if show and not touchedAny then
            pcall(function()
                if Window and Window.Open then Window:Open() end
            end)
            pcall(function()
                if Window and Window.Toggle then Window:Toggle() end
            end)
        end
    end

    local function SetMenuOpenState(open)
        UserState.MenuOpen = open
        ForceMenuVisibility(open)
        TweenService:Create(WhiteBarLine, TweenInfo.new(0.16), {
            Size = open and UDim2.fromOffset(154, 6) or UDim2.fromOffset(128, 5),
            BackgroundTransparency = open and 0.05 or 0.18
        }):Play()
        PersistState()
        pcall(function()
            WindUI:Notify({
                Title = "RAGNA RESHADE",
                Content = open and "เปิดเมนูแล้ว (กดขีดขาวอีกครั้งเพื่อซ่อน)" or "ซ่อนเมนูแล้ว (กดขีดขาวเพื่อเปิด)",
                Duration = 1.5
            })
        end)
    end

    local draggingBar = false
    local movedWhileDrag = false
    local dragStartPos = Vector2.zero
    local startFramePos = UDim2.new()

    BarHitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingBar = true
            movedWhileDrag = false
            dragStartPos = input.Position
            startFramePos = BarHitArea.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingBar and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStartPos
            if delta.Magnitude > 6 then
                movedWhileDrag = true
            end
            if movedWhileDrag then
                local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local nx = math.clamp(startFramePos.X.Offset + delta.X, -vp.X * 0.42, vp.X * 0.42)
                local ny = math.clamp(startFramePos.Y.Offset + delta.Y, -vp.Y + 24, -8)
                BarHitArea.Position = UDim2.new(0.5, nx, 1, ny)
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if draggingBar and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            draggingBar = false
            if movedWhileDrag then
                UserState.BarPosX = 0.5
                UserState.BarOffsetX = BarHitArea.Position.X.Offset
                UserState.BarOffsetY = BarHitArea.Position.Y.Offset
                PersistState()
            else
                SetMenuOpenState(not UserState.MenuOpen)
            end
        end
    end)

    local function ApplyRecordingHideState(hideNow)
        BarHitArea.Visible = not hideNow
        for _, root in ipairs(GetAllGuiRoots()) do
            pcall(function()
                for _, gui in ipairs(root:GetChildren()) do
                    if gui:IsA("ScreenGui") then
                        if gui == FpsGui then
                            FpsLabel.Visible = (not hideNow) and UserState.ShowFps
                        elseif gui ~= IphoneBarGui and gui.Name ~= "Ragna_SimpleKeyUI" then
                            for _, obj in ipairs(gui:GetDescendants()) do
                                if (obj:IsA("TextButton") or obj:IsA("TextLabel")) and string.find(tostring(obj.Text), "รีเชด") then
                                    local topHolder = obj:FindFirstAncestorWhichIsA("Frame")
                                    if topHolder and topHolder.AbsoluteSize.X <= 180 and topHolder.AbsoluteSize.Y <= 95 then
                                        topHolder.Visible = false
                                    else
                                        obj.Visible = false
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end
    end

    local function ApplyEntireUiThemeAndTransparency(themeName, alpha)
        local themeSpec = UI_THEMES[themeName] or UI_THEMES["ใส (Transparent)"]
        local cleanAlpha = math.clamp(tonumber(alpha) or 0.35, 0.05, 0.9)
        if themeName == "ใส (Transparent)" then
            cleanAlpha = math.max(cleanAlpha, 0.55)
        end

        for _, root in ipairs(GetAllGuiRoots()) do
            pcall(function()
                for _, gui in ipairs(root:GetChildren()) do
                    if gui:IsA("ScreenGui") and not IsOurCustomGui(gui) then
                        for _, desc in ipairs(gui:GetDescendants()) do
                            if desc:IsA("Frame") then
                                if desc.AbsoluteSize.X > 350 and desc.AbsoluteSize.Y > 250 then
                                    desc.BackgroundColor3 = themeSpec.Bg
                                    desc.BackgroundTransparency = cleanAlpha
                                elseif desc.AbsoluteSize.X >= 100 and desc.AbsoluteSize.Y >= 24 and desc.AbsoluteSize.Y <= 120 then
                                    desc.BackgroundColor3 = themeSpec.Bg:Lerp(themeSpec.Accent, 0.16)
                                    desc.BackgroundTransparency = math.clamp(cleanAlpha + 0.06, 0.1, 0.92)
                                end
                            elseif desc:IsA("UIStroke") then
                                desc.Color = themeSpec.Stroke
                            elseif desc:IsA("TextLabel") or desc:IsA("TextButton") then
                                if themeName == "ขาว (White)" then
                                    desc.TextColor3 = Color3.fromRGB(15, 23, 42)
                                end
                            end
                        end
                    end
                end
            end)
        end
    end

    local function ResetAllToDefault(clearSaved)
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

        UserState.SoftMist = false
        UserState.PresetMode = 1
        UserState.SunsetWarmth = 1.0
        UserState.ClockTime = DefaultLighting.ClockTime
        UserState.Brightness = DefaultLighting.Brightness
        UserState.Saturation = 0
        UserState.Contrast = 0
        UserState.DOF = false
        UserState.WaterGroundEnabled = false
        UserState.WaterGroundReflect = 0.55
        UserState.WaterGroundStyle = "7. พื้น Saimai Town (ถนน/ลานปูนเงา)"
        UserState.RealWater = false
        UserState.ShowFps = false
        UserState.HideWhenRecording = false
        UserState.UiTheme = "ใส (Transparent)"
        UserState.MenuTransparency = 0.35
        UserState.MenuOpen = true
        UserState.BarPosX = 0.5
        UserState.BarOffsetX = 0
        UserState.BarOffsetY = -14
        BarHitArea.Position = UDim2.new(0.5, 0, 1, -14)
        FpsLabel.Visible = false
        SetMenuOpenState(true)
        ApplyRecordingHideState(false)
        ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)

        if clearSaved then
            ClearUserSettings()
        else
            PersistState()
        end
    end

    local UnlockMouseEnabled = UserState.UnlockMouse
    local themeRefreshTimer = 0
    RunService.RenderStepped:Connect(function(dt)
        themeRefreshTimer += dt
        if themeRefreshTimer >= 0.35 then
            themeRefreshTimer = 0
            ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)
            ApplyRecordingHideState(UserState.HideWhenRecording)
        end
        if UnlockMouseEnabled and (UserState.MenuOpen or (BarHitArea.Visible and not UserState.MenuOpen)) then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        end
    end)

    -- ==========================================
    -- แท็บ 1: โหมดภาพสวย & รีค่า
    -- ==========================================
    local PresetTab = Window:Tab({ Title = "โหมดภาพสวย", Icon = "sparkles" })
    PresetTab:Toggle({
        Title = "เปิด/ปิด โหมดฟุ้งๆ (Soft Mist / Foggy)",
        Desc = "เปิดหมอกฟุ้งละมุนและแสงฟุ้งนุ่มๆ",
        Value = UserState.SoftMist,
        Callback = function(state)
            UserState.SoftMist = state
            ToggleSoftMist(state)
            PersistState()
        end
    })
    PresetTab:Dropdown({
        Title = "เลือกโหมดภาพสวย",
        Values = {
            "1. เช้าใสๆ ไม่แสบตา",
            "2. แสงเย็นพระอาทิตย์ตก",
            "3. กลางคืนนีออนคมชัด"
        },
        Value = (UserState.PresetMode == 2 and "2. แสงเย็นพระอาทิตย์ตก")
            or (UserState.PresetMode == 3 and "3. กลางคืนนีออนคมชัด")
            or "1. เช้าใสๆ ไม่แสบตา",
        Callback = function(opt)
            local idx = tonumber(string.sub(opt, 1, 1)) or 1
            UserState.PresetMode = idx
            ApplyPreset(idx)
            PersistState()
            WindUI:Notify({ Title = "RAGNA", Content = "ใช้งาน: " .. opt, Duration = 2 })
        end
    })
    PresetTab:Button({
        Title = "เปิดแสงเย็นพระอาทิตย์ตก",
        Desc = "ปรับแสงเย็นโทนพระอาทิตย์ตกทันที",
        Callback = function()
            UserState.PresetMode = 2
            ApplySunsetPreset(UserState.SunsetWarmth)
            PersistState()
        end
    })
    PresetTab:Slider({
        Title = "ความเข้มแสงพระอาทิตย์ตก",
        Step = 0.1,
        Value = { Min = 0.2, Max = 2.0, Default = UserState.SunsetWarmth },
        Callback = function(val)
            UserState.SunsetWarmth = val
            ApplySunsetPreset(val)
            PersistState()
        end
    })
    PresetTab:Slider({
        Title = "ชั่วโมงพระอาทิตย์ตก (ClockTime)",
        Step = 0.1,
        Value = { Min = 16.5, Max = 19.0, Default = math.clamp(UserState.ClockTime, 16.5, 19.0) },
        Callback = function(val)
            UserState.ClockTime = val
            Lighting.ClockTime = val
            PersistState()
        end
    })
    PresetTab:Button({
        Title = "รีค่าความฟุ้ง / หมอก / แสงฟุ้ง (แยกเฉพาะ)",
        Desc = "คืนค่าฟุ้ง หมอก บลูม และลำแสงกลับเป็นค่าเดิม",
        Callback = function()
            ResetMistAndBloom()
            WindUI:Notify({ Title = "RAGNA", Content = "รีค่าความฟุ้งและหมอกแล้ว", Duration = 2 })
        end
    })
    PresetTab:Button({
        Title = "🔄 รีเซ็ตทั้งหมดกลับเป็นค่าเดิมของแมพ",
        Desc = "คืนค่าแสง สี หมอก พื้นน้ำ พื้นผิว และแผ่นน้ำจำลองทั้งหมด",
        Callback = function()
            ResetAllToDefault(false)
            WindUI:Notify({ Title = "RAGNA", Content = "รีเซ็ตทั้งหมดกลับเป็นค่าเดิมแล้ว", Duration = 2 })
        end
    })
    PresetTab:Button({
        Title = "🗑️ ล้างค่าที่เคยตั้งไว้ (รีเซ็ตค่าเซฟ)",
        Desc = "ลบค่าที่บันทึกไว้สำหรับรันรอบหน้าและคืนค่าเริ่มต้น",
        Callback = function()
            ResetAllToDefault(true)
            WindUI:Notify({ Title = "RAGNA", Content = "ล้างค่าที่เคยตั้งไว้เรียบร้อยแล้ว", Duration = 2.5 })
        end
    })

    -- ==========================================
    -- แท็บ 2 (หมวดหมู่แยก): โทนสี UI & ความใส
    -- ==========================================
    local ThemeTab = Window:Tab({ Title = "โทนสี UI", Icon = "palette" })
    ThemeTab:Dropdown({
        Title = "เลือกโทนสีทั้ง UI",
        Desc = "เปลี่ยนสีทั้งเมนู (ใส, ฟ้า, แดง, เหลือง, เขียว, ม่วง, ชมพู, ขาว, ดำ)",
        Values = {
            "ใส (Transparent)",
            "ฟ้า (Blue)",
            "แดง (Red)",
            "เหลือง (Yellow)",
            "เขียว (Green)",
            "ม่วง (Purple)",
            "ชมพู (Pink)",
            "ขาว (White)",
            "ดำ (Black)"
        },
        Value = UserState.UiTheme,
        Callback = function(opt)
            UserState.UiTheme = opt
            ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)
            PersistState()
        end
    })
    ThemeTab:Slider({
        Title = "ปรับความใสพื้นหลังเมนู",
        Step = 0.05,
        Value = { Min = 0.05, Max = 0.85, Default = UserState.MenuTransparency },
        Callback = function(val)
            UserState.MenuTransparency = val
            ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)
            PersistState()
        end
    })
    ThemeTab:Toggle({
        Title = "พับ/เปิดเมนูผ่านขีดขาวสไตล์ iPhone",
        Desc = "สลับเปิดหรือพับหน้าต่างเมนูหลัก",
        Value = UserState.MenuOpen,
        Callback = function(state)
            SetMenuOpenState(state)
        end
    })
    ThemeTab:Button({
        Title = "คืนค่าตำแหน่งขีดขาว & โทนใส",
        Desc = "รีเซ็ตตำแหน่งขีดขาวกลับกึ่งกลางด้านล่างและโทนสีใส",
        Callback = function()
            UserState.UiTheme = "ใส (Transparent)"
            UserState.MenuTransparency = 0.55
            UserState.BarPosX = 0.5
            UserState.BarOffsetX = 0
            UserState.BarOffsetY = -14
            BarHitArea.Position = UDim2.new(0.5, 0, 1, -14)
            ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)
            PersistState()
        end
    })

    -- ==========================================
    -- แท็บ 3: ปรับฟุ้งๆ แยกเฉพาะ
    -- ==========================================
    local MistTab = Window:Tab({ Title = "ปรับฟุ้งๆ แยก", Icon = "cloud" })
    MistTab:Toggle({
        Title = "เปิด/ปิด โหมดฟุ้งๆ (Soft Mist)",
        Desc = "สวิตช์เปิด-ปิดความฟุ้งละมุน",
        Value = UserState.SoftMist,
        Callback = function(state)
            UserState.SoftMist = state
            ToggleSoftMist(state)
            PersistState()
        end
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

    -- ==========================================
    -- แท็บ 4: พื้นน้ำ & เงา (Saimai Town)
    -- ==========================================
    local WaterTab = Window:Tab({ Title = "พื้นน้ำ & เงา", Icon = "droplets" })
    WaterTab:Toggle({
        Title = "เปิดใช้งานพื้นเงา / พื้นน้ำที่เลือก",
        Desc = "ปรับพื้นถนน/ลานกว้างตามสไตล์ที่เลือก (เดินได้ปกติ)",
        Value = UserState.WaterGroundEnabled,
        Callback = function(state)
            UserState.WaterGroundEnabled = state
            ToggleWaterGround(state, UserState.WaterGroundStyle, UserState.WaterGroundReflect)
            PersistState()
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
        Value = UserState.WaterGroundStyle,
        Callback = function(opt)
            UserState.WaterGroundStyle = opt
            if UserState.WaterGroundEnabled then
                ToggleWaterGround(true, UserState.WaterGroundStyle, UserState.WaterGroundReflect)
            end
            PersistState()
        end
    })
    WaterTab:Slider({
        Title = "ความแรงเงาสะท้อนบนพื้น",
        Step = 0.05,
        Value = { Min = 0.1, Max = 1, Default = UserState.WaterGroundReflect },
        Callback = function(val)
            UserState.WaterGroundReflect = val
            if UserState.WaterGroundEnabled then
                ToggleWaterGround(true, UserState.WaterGroundStyle, UserState.WaterGroundReflect)
            end
            PersistState()
        end
    })
    WaterTab:Button({
        Title = "วางแผ่นน้ำสะท้อนเงาข้างหน้า (เดินทะลุได้)",
        Desc = "สร้างผิวน้ำสะท้อนเงาด้านหน้าตัวละครเพื่อถ่ายรูป/เช็กเงา",
        Callback = function()
            SpawnMirrorWaterInFront()
            WindUI:Notify({ Title = "RAGNA", Content = "วางแผ่นน้ำสะท้อนเงาด้านหน้าแล้ว", Duration = 2 })
        end
    })
    WaterTab:Button({
        Title = "ลบแผ่นน้ำสะท้อนเงาจำลอง",
        Desc = "ลบแผ่นน้ำจำลองที่วางไว้ออก",
        Callback = function()
            RemoveMirrorWater()
            WindUI:Notify({ Title = "RAGNA", Content = "ลบแผ่นน้ำจำลองแล้ว", Duration = 2 })
        end
    })
    WaterTab:Toggle({
        Title = "ปรับน้ำทะเล/แม่น้ำในแมพให้ใสสะท้อนเงา",
        Desc = "เพิ่มความใสและคลื่นสะท้อนให้น้ำจริงในแมพ",
        Value = UserState.RealWater,
        Callback = function(state)
            UserState.RealWater = state
            ToggleRealWater(state)
            PersistState()
        end
    })

    -- ==========================================
    -- แท็บ 5: ปรับสี แสง และเอฟเฟกต์เพิ่ม
    -- ==========================================
    local TuneTab = Window:Tab({ Title = "สี & แสงเพิ่ม", Icon = "sliders" })
    TuneTab:Slider({
        Title = "ความสดของสี (Saturation)",
        Step = 0.05,
        Value = { Min = -0.5, Max = 1.5, Default = UserState.Saturation },
        Callback = function(val)
            UserState.Saturation = val
            ColorCorrection.Enabled = true
            ColorCorrection.Saturation = val
            PersistState()
        end
    })
    TuneTab:Slider({
        Title = "ความคมชัด/เข้มข้น (Contrast)",
        Step = 0.02,
        Value = { Min = -0.5, Max = 0.8, Default = UserState.Contrast },
        Callback = function(val)
            UserState.Contrast = val
            ColorCorrection.Enabled = true
            ColorCorrection.Contrast = val
            PersistState()
        end
    })
    TuneTab:Slider({
        Title = "ความสว่างแสงแดด (Brightness)",
        Step = 0.05,
        Value = { Min = 0.2, Max = 4, Default = UserState.Brightness },
        Callback = function(val)
            UserState.Brightness = val
            Lighting.Brightness = val
            PersistState()
        end
    })
    TuneTab:Slider({
        Title = "เวลาในเกม (ClockTime)",
        Step = 0.2,
        Value = { Min = 0, Max = 24, Default = UserState.ClockTime },
        Callback = function(val)
            UserState.ClockTime = val
            Lighting.ClockTime = val
            PersistState()
        end
    })
    TuneTab:Toggle({
        Title = "เบลอฉากหลัง (Depth of Field)",
        Desc = "เบลอระยะไกลให้ภาพมีมิติมากขึ้น",
        Value = UserState.DOF,
        Callback = function(state)
            UserState.DOF = state
            DepthOfField.Enabled = state
            DepthOfField.FarIntensity = 0.25
            DepthOfField.FocusDistance = 40
            DepthOfField.InFocusRadius = 30
            DepthOfField.NearIntensity = 0
            PersistState()
        end
    })

    -- ==========================================
    -- แท็บ 6: FPS, อัดคลิป & ตั้งค่า
    -- ==========================================
    local FpsTab = Window:Tab({ Title = "FPS & ตั้งค่า", Icon = "gauge" })
    FpsTab:Toggle({
        Title = "ซ่อนขีดขาว & UI เวลาอัดคลิป/อัดหน้าจอ",
        Desc = "เปิดไว้เวลาอัดคลิปเพื่อซ่อนขีดขาวและตัวนับบนหน้าจอ",
        Value = UserState.HideWhenRecording,
        Callback = function(state)
            UserState.HideWhenRecording = state
            ApplyRecordingHideState(state)
            PersistState()
        end
    })
    FpsTab:Slider({
        Title = "กำหนดค่า FPS (60 - 560)",
        Step = 10,
        Value = { Min = 60, Max = 560, Default = UserState.FpsCap },
        Callback = function(val)
            UserState.FpsCap = val
            ApplyFPSCap(val)
            PersistState()
        end
    })
    FpsTab:Button({
        Title = "ปลดล็อกสูงสุด 560 FPS ทันที",
        Desc = "ตั้งค่าลิมิตเฟรมเป็น 560 FPS (ขึ้นอยู่กับตัวรันและสเปคเครื่อง)",
        Callback = function()
            UserState.FpsCap = 560
            ApplyFPSCap(560)
            PersistState()
            WindUI:Notify({ Title = "FPS Cap", Content = "ตั้งค่า FPS เป็น 560 แล้ว", Duration = 2 })
        end
    })
    FpsTab:Toggle({
        Title = "แสดงตัวนับ FPS มุมขวาบน (อักษรสีขาว)",
        Desc = "แสดงตัวเลข FPS สีขาวล้วนที่มุมขวาบนของหน้าจอ",
        Value = UserState.ShowFps,
        Callback = function(state)
            UserState.ShowFps = state
            FpsLabel.Visible = (not UserState.HideWhenRecording) and state
            PersistState()
        end
    })
    FpsTab:Keybind({
        Title = "ปุ่มเปิด/ปิดเมนู (ค่าเริ่มต้น F)",
        Desc = "คลิกเพื่อเปลี่ยนปุ่มคีย์ลัดได้ตามต้องการ",
        Value = UserState.ToggleKey,
        Callback = function(v)
            if Enum.KeyCode[v] then
                UserState.ToggleKey = v
                Window:SetToggleKey(Enum.KeyCode[v])
                PersistState()
            end
        end
    })
    FpsTab:Toggle({
        Title = "โชว์เมาส์อัตโนมัติเวลาเปิดเมนู",
        Desc = "ช่วยให้กดเมนูได้แม้เล่นมุมมองที่ 1 หรือ Shift Lock",
        Value = UserState.UnlockMouse,
        Callback = function(state)
            UserState.UnlockMouse = state
            UnlockMouseEnabled = state
            PersistState()
        end
    })

    task.defer(function()
        ApplyFPSCap(UserState.FpsCap)
        ApplyEntireUiThemeAndTransparency(UserState.UiTheme, UserState.MenuTransparency)
        if UserState.PresetMode and UserState.PresetMode ~= 1 then
            ApplyPreset(UserState.PresetMode)
        end
        if UserState.SoftMist then
            ToggleSoftMist(true)
        end
        if UserState.WaterGroundEnabled then
            ToggleWaterGround(true, UserState.WaterGroundStyle, UserState.WaterGroundReflect)
        end
        if UserState.RealWater then
            ToggleRealWater(true)
        end
        if UserState.Saturation ~= 0 or UserState.Contrast ~= 0 then
            ColorCorrection.Enabled = true
            ColorCorrection.Saturation = UserState.Saturation
            ColorCorrection.Contrast = UserState.Contrast
        end
        if UserState.Brightness ~= DefaultLighting.Brightness then
            Lighting.Brightness = UserState.Brightness
        end
        if UserState.ClockTime ~= DefaultLighting.ClockTime then
            Lighting.ClockTime = UserState.ClockTime
        end
        if UserState.DOF then
            DepthOfField.Enabled = true
            DepthOfField.FarIntensity = 0.25
            DepthOfField.FocusDistance = 40
            DepthOfField.InFocusRadius = 30
            DepthOfField.NearIntensity = 0
        end
        FpsLabel.Visible = (not UserState.HideWhenRecording) and UserState.ShowFps
        ForceMenuVisibility(UserState.MenuOpen)
        ApplyRecordingHideState(UserState.HideWhenRecording)
    end)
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
