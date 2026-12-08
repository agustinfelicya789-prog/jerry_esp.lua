-- =======================================================
-- JERRY STORE ULTIMATE ESP v6
-- ANTI-HILANG TOTAL: Respawn, Reset, Join, Round Baru
-- =======================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ==========================================
-- STATE (GLOBAL)
-- ==========================================
local highlightEnabled = true
local bypassEnabled = true
local activePlayers = {}
local MAX_HIGHLIGHT = 28

-- ==========================================
-- CLEANUP AWAL
-- ==========================================
pcall(function()
    local old = PlayerGui:FindFirstChild("JerryESP_Folder")
    if old then old:Destroy() end
    local oldUI = PlayerGui:FindFirstChild("JerryStoreUI")
    if oldUI then oldUI:Destroy() end
end)

-- ==========================================
-- HOLDER (PARENT KE PlayerGui, TAPI RESET-SAFE)
-- ==========================================
-- Pakai fungsi rebuild yang bisa dipanggil ulang kalau PlayerGui reset
local Holder
local ScreenGui
local MainFrame
local Content
local EspToggle
local EspStroke
local ToggleBtn
local BtnStroke
local CloseBtn
local NameTagTemplate
local HighlightTemplate
local BoxTemplate

local function buildTemplates()
    -- NameTag Template
    NameTagTemplate = Instance.new("BillboardGui")
    NameTagTemplate.Name = "JerryNameTagTpl"
    NameTagTemplate.Size = UDim2.new(0, 180, 0, 50)
    NameTagTemplate.AlwaysOnTop = true
    NameTagTemplate.StudsOffset = Vector3.new(0, 2.2, 0)
    NameTagTemplate.Adornee = nil

    local Tag = Instance.new("TextLabel", NameTagTemplate)
    Tag.Name = "Tag"
    Tag.BackgroundTransparency = 1
    Tag.Size = UDim2.new(1, 0, 1, 0)
    Tag.TextSize = 11
    Tag.TextColor3 = Color3.fromRGB(255, 255, 255)
    Tag.TextStrokeTransparency = 0.5
    Tag.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    Tag.Font = Enum.Font.GothamBold
    Tag.Text = "Player"
    Tag.TextWrapped = true

    local UIGradient = Instance.new("UIGradient")
    UIGradient.Name = "RainbowGradient"
    UIGradient.Parent = Tag
    UIGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 128, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 128, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(128, 0, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
    })

    -- Highlight Template
    HighlightTemplate = Instance.new("Highlight")
    HighlightTemplate.Name = "JerryHighlightTpl"
    HighlightTemplate.FillColor = Color3.fromRGB(255, 255, 255)
    HighlightTemplate.FillTransparency = 0.6
    HighlightTemplate.OutlineColor = Color3.fromRGB(255, 255, 255)
    HighlightTemplate.OutlineTransparency = 0.2
    HighlightTemplate.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    HighlightTemplate.Adornee = nil

    -- Box Template
    BoxTemplate = Instance.new("SelectionBox")
    BoxTemplate.Name = "JerryBoxTpl"
    BoxTemplate.Color3 = Color3.fromRGB(255, 255, 255)
    BoxTemplate.LineThickness = 0.05
    BoxTemplate.SurfaceColor3 = Color3.fromRGB(255, 255, 255)
    BoxTemplate.SurfaceTransparency = 1
    BoxTemplate.Adornee = nil
end

local function buildHolder()
    Holder = Instance.new("Folder")
    Holder.Name = "JerryESP_Folder"
    Holder.Parent = PlayerGui
end

-- ==========================================
-- DETEKSI MURDERER
-- ==========================================
local function detectMurderer(char, player)
    local function hasKnife(container)
        if not container then return false end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "knife") then
                return true
            end
        end
        return false
    end
    return hasKnife(char) or hasKnife(player:FindFirstChild("Backpack"))
end

-- ==========================================
-- APPLY ESP (FALLBACK HEAD/ROOT)
-- ==========================================
local function applyESP(player)
    if player == LocalPlayer then return end
    if not Holder or not Holder.Parent then return end
    local char = player.Character
    if not char then return end

    local head = char:FindFirstChild("Head")
    local root = char:FindFirstChild("HumanoidRootPart")
    local adornTarget = head or root
    if not adornTarget then return end

    local pFolder = Holder:FindFirstChild(player.Name)
    if not pFolder then
        pFolder = Instance.new("Folder")
        pFolder.Name = player.Name
        pFolder.Parent = Holder
    end

    -- NAMETAG
    local nameTag = pFolder:FindFirstChild("JerryNameTag")
    if not nameTag then
        nameTag = NameTagTemplate:Clone()
        nameTag.Name = "JerryNameTag"
        nameTag.Parent = pFolder
    end
    if nameTag.Adornee ~= adornTarget then nameTag.Adornee = adornTarget end
    nameTag.Enabled = true

    -- HIGHLIGHT + BOX
    if highlightEnabled then
        local hl = pFolder:FindFirstChild("JerryHighlight")
        if not hl then
            hl = HighlightTemplate:Clone()
            hl.Name = "JerryHighlight"
            hl.Parent = pFolder
        end
        if hl.Adornee ~= char then hl.Adornee = char end

        local box = pFolder:FindFirstChild("JerryBox")
        if not box then
            box = BoxTemplate:Clone()
            box.Name = "JerryBox"
            box.Parent = pFolder
        end
        if root and box.Adornee ~= root then box.Adornee = root end
    end

    -- MURDERER STATUS
    local isMurderer = detectMurderer(char, player)
    local tagLabel = nameTag:FindFirstChild("Tag")
    if tagLabel then
        local grad = tagLabel:FindFirstChild("RainbowGradient")
        if isMurderer then
            tagLabel.Text = player.Name .. "\n[PEMBUNUH]"
            tagLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
            if grad then grad.Enabled = false end
        else
            tagLabel.Text = player.Name
            tagLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            if grad then grad.Enabled = true end
        end
    end

    local hl = pFolder:FindFirstChild("JerryHighlight")
    local box = pFolder:FindFirstChild("JerryBox")
    if isMurderer then
        if hl then
            hl.FillColor = Color3.fromRGB(255, 50, 50)
            hl.OutlineColor = Color3.fromRGB(255, 0, 0)
        end
        if box then
            box.Color3 = Color3.fromRGB(255, 50, 50)
            box.SurfaceColor3 = Color3.fromRGB(255, 50, 50)
        end
    else
        if hl then
            hl.FillColor = Color3.fromRGB(255, 255, 255)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        end
        if box then
            box.Color3 = Color3.fromRGB(255, 255, 255)
            box.SurfaceColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- ==========================================
-- SETUP PLAYER
-- ==========================================
local function setupPlayer(player)
    if player == LocalPlayer then return end
    if activePlayers[player] then return end
    activePlayers[player] = true

    local lastApply = 0
    local function safeApply()
        local now = tick()
        if now - lastApply < 0.1 then return end
        lastApply = now
        applyESP(player)
    end

    if player.Character then applyESP(player) end

    player.CharacterAdded:Connect(function(char)
        local head = char:WaitForChild("Head", 10)
        local root = char:WaitForChild("HumanoidRootPart", 10)
        if not head and not root then return end
        task.wait(0.15)
        applyESP(player)
        for i = 1, 8 do
            task.wait(0.4)
            if player.Character == char then
                applyESP(player)
            end
        end
    end)

    local function watchTools()
        local bp = player:FindFirstChild("Backpack")
        if bp then
            bp.ChildAdded:Connect(safeApply)
            bp.ChildRemoved:Connect(safeApply)
        end
        if player.Character then
            player.Character.ChildAdded:Connect(safeApply)
            player.Character.ChildRemoved:Connect(safeApply)
        end
    end
    watchTools()
    player.ChildAdded:Connect(function(c)
        if c.Name == "Backpack" then watchTools() end
    end)
end

for _, p in pairs(Players:GetPlayers()) do setupPlayer(p) end
Players.PlayerAdded:Connect(function(p)
    if p.Character then setupPlayer(p)
    else
        task.spawn(function()
            p.CharacterAdded:Wait()
            setupPlayer(p)
        end)
    end
end)
Players.PlayerRemoving:Connect(function(p)
    activePlayers[p] = nil
    if Holder then
        local f = Holder:FindFirstChild(p.Name)
        if f then f:Destroy() end
    end
end)

-- ==========================================
-- RAINBOW ANIMATION (GLOBAL)
-- ==========================================
task.spawn(function()
    while task.wait(0.06) do
        if not Holder or not Holder.Parent then continue end
        for _, folder in pairs(Holder:GetChildren()) do
            local nt = folder:FindFirstChild("JerryNameTag")
            if nt then
                local tagLabel = nt:FindFirstChild("Tag")
                if tagLabel then
                    local grad = tagLabel:FindFirstChild("RainbowGradient")
                    if grad and grad.Enabled then
                        grad.Rotation = (grad.Rotation + 6) % 360
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- WATCHDOG (ANTI-HILANG TOTAL)
-- ==========================================
task.spawn(function()
    while task.wait(0.1) do
        -- 🔥 RECOVERY: kalau Holder hilang (game reset PlayerGui), rebuild!
        if not Holder or not Holder.Parent then
            pcall(function()
                buildHolder()
                -- Re-apply semua player
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        applyESP(p)
                    end
                end
            end)
            continue
        end

        -- Kumpulkan folder valid
        local playerFolders = {}
        for _, folder in pairs(Holder:GetChildren()) do
            local p = Players:FindFirstChild(folder.Name)
            if not p then
                folder:Destroy()
                continue
            end
            table.insert(playerFolders, {folder = folder, player = p})
        end

        -- Prioritas murderer (biar dapat slot highlight)
        table.sort(playerFolders, function(a, b)
            local am = detectMurderer(a.player.Character, a.player)
            local bm = detectMurderer(b.player.Character, b.player)
            if am ~= bm then return am end
            return false
        end)

        local highlightBudget = MAX_HIGHLIGHT

        for _, entry in ipairs(playerFolders) do
            local p = entry.player
            local pFolder = entry.folder
            if p == LocalPlayer then continue end

            local char = p.Character
            if not char or not char.Parent then continue end

            local head = char:FindFirstChild("Head")
            local root = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")

            -- Fallback Head → Root (biar nametag tetap muncul)
            local adornTarget = head or root
            if not adornTarget then continue end

            -- Kalau player mati, sembunyikan nametag sementara (bukan destroy)
            if hum and hum.Health <= 0 then
                local nt = pFolder:FindFirstChild("JerryNameTag")
                if nt and nt.Enabled then nt.Enabled = false end
                continue
            end

            -- Pastikan folder di Holder
            if pFolder.Parent ~= Holder then pFolder.Parent = Holder end

            -- NAMETAG (WAJIB ADA)
            local nt = pFolder:FindFirstChild("JerryNameTag")
            if not nt then
                nt = NameTagTemplate:Clone()
                nt.Name = "JerryNameTag"
                nt.Parent = pFolder
            end
            if nt.Adornee ~= adornTarget then nt.Adornee = adornTarget end
            if not nt.Enabled then nt.Enabled = true end

            -- Update murderer status (fallback kalau applyESP belum jalan)
            local isMurderer = detectMurderer(char, p)
            local tagLabel = nt:FindFirstChild("Tag")
            if tagLabel then
                local grad = tagLabel:FindFirstChild("RainbowGradient")
                if isMurderer then
                    local expected = p.Name .. "\n[PEMBUNUH]"
                    if tagLabel.Text ~= expected then tagLabel.Text = expected end
                    tagLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
                    if grad and grad.Enabled then grad.Enabled = false end
                else
                    if tagLabel.Text ~= p.Name then tagLabel.Text = p.Name end
                    tagLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    if grad and not grad.Enabled then grad.Enabled = true end
                end
            end

            -- HIGHLIGHT + BOX (BUDGET)
            if highlightEnabled and highlightBudget > 0 then
                highlightBudget -= 1

                local hl = pFolder:FindFirstChild("JerryHighlight")
                if not hl then
                    hl = HighlightTemplate:Clone()
                    hl.Name = "JerryHighlight"
                    hl.Parent = pFolder
                end
                if hl.Adornee ~= char then hl.Adornee = char end
                if isMurderer then
                    hl.FillColor = Color3.fromRGB(255, 50, 50)
                    hl.OutlineColor = Color3.fromRGB(255, 0, 0)
                else
                    hl.FillColor = Color3.fromRGB(255, 255, 255)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                end

                local box = pFolder:FindFirstChild("JerryBox")
                if not box then
                    box = BoxTemplate:Clone()
                    box.Name = "JerryBox"
                    box.Parent = pFolder
                end
                if root and box.Adornee ~= root then box.Adornee = root end
                if isMurderer then
                    box.Color3 = Color3.fromRGB(255, 50, 50)
                    box.SurfaceColor3 = Color3.fromRGB(255, 50, 50)
                else
                    box.Color3 = Color3.fromRGB(255, 255, 255)
                    box.SurfaceColor3 = Color3.fromRGB(255, 255, 255)
                end
            else
                local hl = pFolder:FindFirstChild("JerryHighlight")
                local box = pFolder:FindFirstChild("JerryBox")
                if hl then hl:Destroy() end
                if box then box:Destroy() end
            end
        end
    end
end)

-- ==========================================
-- BUILD UI (RESET-SAFE)
-- ==========================================
local function buildUI()
    -- Hapus UI lama kalau ada
    local old = PlayerGui:FindFirstChild("JerryStoreUI")
    if old then old:Destroy() end

    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "JerryStoreUI"
    ScreenGui.ResetOnSpawn = false -- ✅ WAJIB: biar ga hilang saat respawn
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 180, 0, 130)
    MainFrame.Position = UDim2.new(0.5, -90, 0.1, 0)
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    MainFrame.BackgroundTransparency = 0.1
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Parent = ScreenGui
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

    local MainStroke = Instance.new("UIStroke", MainFrame)
    MainStroke.Color = Color3.fromRGB(100, 100, 100)
    MainStroke.Thickness = 1

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 35)
    Header.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Header.BorderSizePixel = 0
    Header.Parent = MainFrame
    Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 6)

    local HeaderStroke = Instance.new("UIStroke", Header)
    HeaderStroke.Color = Color3.fromRGB(255, 215, 0)
    HeaderStroke.Thickness = 1
    HeaderStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -30, 1, 0)
    Title.Position = UDim2.new(0, 8, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "👑 Bye JRY 👑 | JERRY"
    Title.TextColor3 = Color3.fromRGB(255, 215, 0)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 11
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Header

    CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 20, 0, 20)
    CloseBtn.Position = UDim2.new(1, -25, 0, 7)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CloseBtn.Text = "-"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 14
    CloseBtn.Parent = Header
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)

    -- DRAG MANUAL
    local dragging, dragStart, startPos = false, nil, nil

    local function startDrag(input)
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end

    local function updateDrag(input)
        if not dragging then return end
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end

    local function endDrag() dragging = false end

    local function bindDrag(guiObj)
        guiObj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                startDrag(input)
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        endDrag()
                    end
                end)
            end
        end)
    end

    bindDrag(Header)
    bindDrag(Title)

    UserInputService.InputChanged:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) and dragging then
            updateDrag(input)
        end
    end)

    -- CONTENT
    Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, 0, 1, -35)
    Content.Position = UDim2.new(0, 0, 0, 35)
    Content.BackgroundTransparency = 1
    Content.Parent = MainFrame

    EspToggle = Instance.new("TextButton")
    EspToggle.Size = UDim2.new(0.9, 0, 0, 30)
    EspToggle.Position = UDim2.new(0.05, 0, 0, 5)
    EspToggle.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    EspToggle.Text = highlightEnabled and "ESP Highlight: ON" or "ESP Highlight: OFF"
    EspToggle.TextColor3 = highlightEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
    EspToggle.Font = Enum.Font.GothamSemibold
    EspToggle.TextSize = 10
    EspToggle.Parent = Content
    Instance.new("UICorner", EspToggle).CornerRadius = UDim.new(0, 4)
    EspStroke = Instance.new("UIStroke", EspToggle)
    EspStroke.Color = EspToggle.TextColor3
    EspStroke.Thickness = 1

    ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0.9, 0, 0, 30)
    ToggleBtn.Position = UDim2.new(0.05, 0, 0, 42)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ToggleBtn.Text = bypassEnabled and "Bypass Screen: ON" or "Bypass Screen: OFF"
    ToggleBtn.TextColor3 = bypassEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
    ToggleBtn.Font = Enum.Font.GothamSemibold
    ToggleBtn.TextSize = 10
    ToggleBtn.Parent = Content
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 4)
    BtnStroke = Instance.new("UIStroke", ToggleBtn)
    BtnStroke.Color = ToggleBtn.TextColor3
    BtnStroke.Thickness = 1

    -- EVENT HANDLERS
    EspToggle.MouseButton1Click:Connect(function()
        highlightEnabled = not highlightEnabled
        if highlightEnabled then
            EspToggle.Text = "ESP Highlight: ON"
            EspToggle.TextColor3 = Color3.fromRGB(0, 255, 0)
            EspStroke.Color = Color3.fromRGB(0, 255, 0)
            for _, p in pairs(Players:GetPlayers()) do applyESP(p) end
        else
            EspToggle.Text = "ESP Highlight: OFF"
            EspToggle.TextColor3 = Color3.fromRGB(255, 50, 50)
            EspStroke.Color = Color3.fromRGB(255, 50, 50)
            for _, f in pairs(Holder:GetChildren()) do
                local h = f:FindFirstChild("JerryHighlight")
                local b = f:FindFirstChild("JerryBox")
                if h then h:Destroy() end
                if b then b:Destroy() end
            end
        end
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        bypassEnabled = not bypassEnabled
        if bypassEnabled then
            ToggleBtn.Text = "Bypass Screen: ON"
            ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
            BtnStroke.Color = Color3.fromRGB(0, 255, 0)
        else
            ToggleBtn.Text = "Bypass Screen: OFF"
            ToggleBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
            BtnStroke.Color = Color3.fromRGB(255, 50, 50)
        end
    end)

    local isMinimized = false
    local isAnimating = false
    CloseBtn.MouseButton1Click:Connect(function()
        if isAnimating then return end
        isAnimating = true
        isMinimized = not isMinimized
        if isMinimized then
            Content.Visible = false
            MainFrame:TweenSize(UDim2.new(0, 180, 0, 35), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
            CloseBtn.Text = "+"
            CloseBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        else
            MainFrame:TweenSize(UDim2.new(0, 180, 0, 130), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
            task.wait(0.2)
            Content.Visible = true
            CloseBtn.Text = "-"
            CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end
        task.wait(0.05)
        isAnimating = false
    end)
end

-- ==========================================
-- ANTI-BANDEL SCREEN (NON-DESTRUCTIVE)
-- ==========================================
local BLACKLIST = {
    "ramalkan",
    "seseorang telah dibunuh",
    "prediksi dibuka",
    "murderer telah",
    "the murderer",
    "membunuh",
    "telah dibunuh",
}

local function shouldHide(text)
    if not text or text == "" then return false end
    local lower = string.lower(text)
    for _, kw in ipairs(BLACKLIST) do
        if string.find(lower, kw, 1, true) then return true end
    end
    return false
end

local hiddenSet = setmetatable({}, {__mode = "k"})
local function hideTextElement(desc)
    if hiddenSet[desc] then return end
    hiddenSet[desc] = true
    desc.Visible = false
end

local function isBlackFullscreen(guiObj, screenGui)
    if not guiObj:IsA("GuiObject") then return false end
    if screenGui and screenGui.Name == "JerryStoreUI" then return false end

    local abs = guiObj.AbsoluteSize
    local vp = workspace.CurrentCamera.ViewportSize
    if vp.X <= 0 or vp.Y <= 0 then return false end
    if abs.X < vp.X * 0.95 or abs.Y < vp.Y * 0.95 then return false end

    local bg = guiObj.BackgroundColor3
    if guiObj.BackgroundTransparency > 0.3 then return false end
    if bg.R > 0.15 or bg.G > 0.15 or bg.B > 0.15 then return false end

    local interactiveCount = 0
    for _, child in ipairs(guiObj:GetDescendants()) do
        if child:IsA("TextButton") or child:IsA("ImageButton") then
            interactiveCount += 1
            if interactiveCount >= 2 then return false end
        end
    end
    return true
end

task.spawn(function()
    while task.wait(0.15) do
        if not bypassEnabled then continue end

        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if not gui:IsA("ScreenGui") then continue end
            if gui.Name == "JerryStoreUI" then continue end
            if gui.Enabled == false then continue end

            for _, desc in ipairs(gui:GetDescendants()) do
                if (desc:IsA("Frame") or desc:IsA("ImageLabel"))
                    and desc.Visible
                    and isBlackFullscreen(desc, gui)
                then
                    desc.Visible = false
                end

                if (desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox"))
                    and desc.Visible
                    and shouldHide(desc.Text)
                then
                    hideTextElement(desc)
                end
            end
        end
    end
end)

-- ==========================================
-- INIT: BUILD EVERYTHING
-- ==========================================
buildTemplates()
buildHolder()
buildUI()

-- ==========================================
-- 🔥 REBUILD WATCHDOG (ANTI-RESET TOTAL)
-- ==========================================
-- Kalau game reset PlayerGui (misal ResetOnSpawn dari game),
-- rebuild Holder + UI + templates otomatis.
task.spawn(function()
    while task.wait(0.5) do
        -- Cek apakah PlayerGui di-reset / Holder hilang
        local needsRebuild = false
        if not Holder or not Holder.Parent then
            needsRebuild = true
        end
        if not ScreenGui or not ScreenGui.Parent then
            needsRebuild = true
        end

        if needsRebuild then
            pcall(function()
                -- Rebuild templates kalau perlu
                if not NameTagTemplate or not HighlightTemplate or not BoxTemplate then
                    buildTemplates()
                end

                -- Rebuild holder
                if not Holder or not Holder.Parent then
                    buildHolder()
                end

                -- Rebuild UI
                if not ScreenGui or not ScreenGui.Parent then
                    buildUI()
                end

                -- Re-apply semua player
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        applyESP(p)
                    end
                end
            end)
        end
    end
end)

-- ==========================================
-- LOCALPLAYER RESPAWN HANDLER
-- ==========================================
-- Kalau kita sendiri respawn, pastikan PlayerGui sudah siap
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5) -- tunggu PlayerGui refresh
    -- Pastikan Holder & UI masih ada
    if not Holder or not Holder.Parent then
        buildHolder()
    end
    if not ScreenGui or not ScreenGui.Parent then
        buildUI()
    end
    -- Re-apply ESP ke semua player (orang lain bisa respawn duluan)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            applyESP(p)
        end
    end
end)

-- ==========================================
-- CLEANUP TEMPLATE (dari PlayerGui)
-- ==========================================
NameTagTemplate.Parent = nil
HighlightTemplate.Parent = nil
BoxTemplate.Parent = nil

print("[Jerry Store v6] ESP Loaded ✅ | Anti-Hilang TOTAL Active")
