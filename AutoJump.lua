--[[
    Nama Script: AutoJumpGUI AntiKick By Cxz
    Fungsi: Auto Jump Client-Side dengan Interval, Pengaturan Grafis, dan Kustomisasi GUI.
    Diletakkan di: StarterGui atau StarterPlayerScripts.
]]--

-- 1. SERVICES
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")

-- 2. PLAYER & CHARACTER
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

-- 3. KONFIGURASI APLIKASI (untuk Dragging & Minimizing)
local isJumping = false
local jumpThread = nil
local guiHidden = false
local isDragging = false
local dragStartPos = nil

-- ==============================================================================
-- 4. FUNGSI INTI: AUTO JUMP
-- ==============================================================================

local function forceJump()
    -- Pastikan karakter hidup sebelum melompat
    if Humanoid and Humanoid.Health > 0 then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end

-- Fungsi untuk mendapatkan interval dalam detik
local function getIntervalInSeconds(value, unit)
    local num = tonumber(value)
    if not num or num < 0.01 then return 1 end -- Minimal 0.01 detik

    if unit == "mnt" then
        return num * 60
    elseif unit == "hrs" then
        return num * 3600
    else -- "dtk"
        return num
    end
end

-- Fungsi Toggle Auto Jump
local function toggleAutoJump(gui)
    local intervalValue = gui.MainFrame.Main.IntervalValue.Text
    local unit = gui.MainFrame.Main.UnitDropdown.Text

    if isJumping then
        -- STOP JUMPING
        isJumping = false
        if jumpThread then
            task.cancel(jumpThread)
            jumpThread = nil
        end
        gui.MainFrame.Main.ToggleButton.Text = "Auto Jump: OFF"
        gui.MainFrame.Main.ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50) -- Merah
        gui.FloatingButton.Text = "Cxz (OFF)"
    else
        -- START JUMPING
        local intervalSeconds = getIntervalInSeconds(intervalValue, unit)
        isJumping = true
        gui.MainFrame.Main.ToggleButton.Text = "Auto Jump: ON"
        gui.MainFrame.Main.ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50) -- Hijau
        gui.FloatingButton.Text = "Cxz (ON)"

        jumpThread = task.spawn(function()
            while isJumping do
                forceJump()
                task.wait(intervalSeconds)
            end
        end)
    end
end

-- ==============================================================================
-- 5. FUNGSI QOL: PENGATURAN GRAFIS & VISUAL
-- ==============================================================================

-- Fungsi untuk mengatur kualitas grafis (Super Low)
local function setGraphicsSuperLow()
    -- Level 1 adalah kualitas grafis terendah
    settings().Rendering.QualityLevel = 1 
    warn("Kualitas Grafis diatur ke level 1 (Paling Rendah) untuk performa.")
end

-- Fungsi untuk menerapkan tema warna (Hitam)
local function applyBlackTheme(gui, color)
    gui.MainFrame.BackgroundColor3 = color -- Frame utama
    gui.MainFrame.TitleBar.BackgroundColor3 = color * 0.7 -- Title bar lebih gelap
    gui.MainFrame.Main.BackgroundColor3 = color * 1.1 -- Content area sedikit lebih terang
    gui.MainFrame.Settings.BackgroundColor3 = color * 1.1
    
    gui.FloatingButton.BackgroundColor3 = color * 0.7
end

-- ==============================================================================
-- 6. FUNGSI BUILDER: MEMBUAT GUI
-- ==============================================================================

local function createGUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoJumpGUI AntiKick By Cxz"
    gui.ResetOnSpawn = false

    -- FLOATING BUTTON (Jendela Mengambang)
    local FloatingButton = Instance.new("TextButton")
    FloatingButton.Name = "FloatingButton"
    FloatingButton.Size = UDim2.new(0, 80, 0, 30)
    FloatingButton.Position = UDim2.new(0, 5, 0.5, -15)
    FloatingButton.Text = "Cxz (OFF)"
    FloatingButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    FloatingButton.TextColor3 = Color3.new(1, 1, 1)
    FloatingButton.Font = Enum.Font.SourceSansBold
    FloatingButton.TextSize = 14
    FloatingButton.Parent = gui

    -- MAIN FRAME
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 300, 0, 250)
    MainFrame.Position = UDim2.new(0.5, -150, 0.5, -125)
    MainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false -- Mulai tersembunyi
    MainFrame.Parent = gui

    -- TITLE BAR (Drag, Minimize, Close)
    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0, 30)
    TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    TitleBar.Parent = MainFrame

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(0.6, 0, 1, 0)
    TitleLabel.Text = "AutoJumpGUI AntiKick By Cxz"
    TitleLabel.TextColor3 = Color3.new(1, 1, 1)
    TitleLabel.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3) -- Transparan
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Font = Enum.Font.SourceSansBold
    TitleLabel.TextSize = 16
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Position = UDim2.new(0.02, 0, 0, 0)
    TitleLabel.Parent = TitleBar

    -- CLOSE BUTTON (Stop Run Script)
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "Close"
    CloseButton.Size = UDim2.new(0, 30, 1, 0)
    CloseButton.Position = UDim2.new(1, -30, 0, 0)
    CloseButton.Text = "❌"
    CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CloseButton.Font = Enum.Font.Code
    CloseButton.TextSize = 18
    CloseButton.Parent = TitleBar

    -- MINIMIZE/MAXIMIZE BUTTON
    local MinimizeButton = Instance.new("TextButton")
    MinimizeButton.Name = "Minimize"
    MinimizeButton.Size = UDim2.new(0, 30, 1, 0)
    MinimizeButton.Position = UDim2.new(1, -60, 0, 0)
    MinimizeButton.Text = "—" -- Untuk minimize (semula full screen)
    MinimizeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 200)
    MinimizeButton.Font = Enum.Font.Code
    MinimizeButton.TextSize = 18
    MinimizeButton.Parent = TitleBar

    -- TAB BAR (Main & Settings)
    local TabBar = Instance.new("Frame")
    TabBar.Name = "TabBar"
    TabBar.Size = UDim2.new(1, 0, 0, 25)
    TabBar.Position = UDim2.new(0, 0, 0, 30)
    TabBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    TabBar.Parent = MainFrame

    local TabMain = Instance.new("TextButton")
    TabMain.Name = "TabMain"
    TabMain.Size = UDim2.new(0.5, 0, 1, 0)
    TabMain.Text = "Main"
    TabMain.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    TabMain.Font = Enum.Font.SourceSansBold
    TabMain.TextSize = 15
    TabMain.Parent = TabBar

    local TabSettings = Instance.new("TextButton")
    TabSettings.Name = "TabSettings"
    TabSettings.Size = UDim2.new(0.5, 0, 1, 0)
    TabSettings.Position = UDim2.new(0.5, 0, 0, 0)
    TabSettings.Text = "Settings"
    TabSettings.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    TabSettings.Font = Enum.Font.SourceSansBold
    TabSettings.TextSize = 15
    TabSettings.Parent = TabBar

    -- CONTENT AREA: MAIN
    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = UDim2.new(1, 0, 1, -55)
    Main.Position = UDim2.new(0, 0, 0, 55)
    Main.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Main.Visible = true
    Main.Parent = MainFrame

    -- Main: Toggle Button
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Name = "ToggleButton"
    ToggleButton.Size = UDim2.new(0.9, 0, 0.2, 0)
    ToggleButton.Position = UDim2.new(0.05, 0, 0.1, 0)
    ToggleButton.Text = "Auto Jump: OFF"
    ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    ToggleButton.Font = Enum.Font.SourceSansBold
    ToggleButton.TextSize = 20
    ToggleButton.Parent = Main

    -- Main: Interval Label
    local IntervalLabel = Instance.new("TextLabel")
    IntervalLabel.Size = UDim2.new(0.9, 0, 0.15, 0)
    IntervalLabel.Position = UDim2.new(0.05, 0, 0.35, 0)
    IntervalLabel.Text = "Interval Lompat:"
    IntervalLabel.TextColor3 = Color3.new(1, 1, 1)
    IntervalLabel.BackgroundTransparency = 1
    IntervalLabel.Font = Enum.Font.SourceSans
    IntervalLabel.TextSize = 16
    IntervalLabel.TextXAlignment = Enum.TextXAlignment.Left
    IntervalLabel.Parent = Main

    -- Main: Interval Input & Unit Dropdown
    local IntervalValue = Instance.new("TextBox")
    IntervalValue.Name = "IntervalValue"
    IntervalValue.Size = UDim2.new(0.5, 0, 0.18, 0)
    IntervalValue.Position = UDim2.new(0.05, 0, 0.5, 0)
    IntervalValue.Text = "1"
    IntervalValue.PlaceholderText = "Nilai Interval"
    IntervalValue.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    IntervalValue.TextColor3 = Color3.new(1, 1, 1)
    IntervalValue.Font = Enum.Font.SourceSans
    IntervalValue.TextSize = 16
    IntervalValue.TextEditable = true
    IntervalValue.Parent = Main

    local UnitDropdown = Instance.new("TextButton")
    UnitDropdown.Name = "UnitDropdown"
    UnitDropdown.Size = UDim2.new(0.35, 0, 0.18, 0)
    UnitDropdown.Position = UDim2.new(0.6, 0, 0.5, 0)
    UnitDropdown.Text = "dtk" -- Default
    UnitDropdown.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    UnitDropdown.Font = Enum.Font.SourceSans
    UnitDropdown.TextSize = 16
    UnitDropdown.Parent = Main

    local UnitContainer = Instance.new("Frame")
    UnitContainer.Name = "UnitContainer"
    UnitContainer.Size = UDim2.new(1, 0, 3, 0)
    UnitContainer.Position = UDim2.new(0, 0, 1, 0)
    UnitContainer.Visible = false
    UnitContainer.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    UnitContainer.Parent = UnitDropdown
    
    local dtk = Instance.new("TextButton"); dtk.Text = "dtk"; dtk.Size = UDim2.new(1,0,1/3,0); dtk.BackgroundColor3 = UnitDropdown.BackgroundColor3; dtk.Parent = UnitContainer
    local mnt = Instance.new("TextButton"); mnt.Text = "mnt"; mnt.Size = UDim2.new(1,0,1/3,0); mnt.Position = UDim2.new(0,0,1/3,0); mnt.BackgroundColor3 = UnitDropdown.BackgroundColor3; mnt.Parent = UnitContainer
    local hrs = Instance.new("TextButton"); hrs.Text = "hrs"; hrs.Size = UDim2.new(1,0,1/3,0); hrs.Position = UDim2.new(0,0,2/3,0); hrs.BackgroundColor3 = UnitDropdown.BackgroundColor3; hrs.Parent = UnitContainer
    
    -- CONTENT AREA: SETTINGS
    local Settings = Instance.new("Frame")
    Settings.Name = "Settings"
    Settings.Size = UDim2.new(1, 0, 1, -55)
    Settings.Position = UDim2.new(0, 0, 0, 55)
    Settings.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Settings.Visible = false
    Settings.Parent = MainFrame

    -- Settings: Low Graphics Button
    local LowGraphicsButton = Instance.new("TextButton")
    LowGraphicsButton.Name = "LowGraphics"
    LowGraphicsButton.Size = UDim2.new(0.9, 0, 0.18, 0)
    LowGraphicsButton.Position = UDim2.new(0.05, 0, 0.05, 0)
    LowGraphicsButton.Text = "Misc: Set Graphics Super Low"
    LowGraphicsButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    LowGraphicsButton.Font = Enum.Font.SourceSans
    LowGraphicsButton.TextSize = 16
    LowGraphicsButton.Parent = Settings

    -- Settings: Black Theme Button
    local BlackThemeButton = Instance.new("TextButton")
    BlackThemeButton.Name = "BlackTheme"
    BlackThemeButton.Size = UDim2.new(0.9, 0, 0.18, 0)
    BlackThemeButton.Position = UDim2.new(0.05, 0, 0.25, 0)
    BlackThemeButton.Text = "Visual: Apply Black GUI Theme"
    BlackThemeButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    BlackThemeButton.Font = Enum.Font.SourceSans
    BlackThemeButton.TextSize = 16
    BlackThemeButton.Parent = Settings

    -- Settings: Color Customization (RGB Sliders)
    local ColorLabel = Instance.new("TextLabel")
    ColorLabel.Size = UDim2.new(0.9, 0, 0.15, 0)
    ColorLabel.Position = UDim2.new(0.05, 0, 0.45, 0)
    ColorLabel.Text = "Custom GUI Color (R/G/B):"
    ColorLabel.TextColor3 = Color3.new(1, 1, 1)
    ColorLabel.BackgroundTransparency = 1
    ColorLabel.Font = Enum.Font.SourceSans
    ColorLabel.TextSize = 16
    ColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    ColorLabel.Parent = Settings
    
    -- Fungsi kecil untuk membuat slider
    local function createSlider(name, yPos, color)
        local slider = Instance.new("Frame")
        slider.Name = name .. "Slider"
        slider.Size = UDim2.new(0.9, 0, 0.08, 0)
        slider.Position = UDim2.new(0.05, 0, yPos, 0)
        slider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        slider.Parent = Settings

        local colorFill = Instance.new("Frame")
        colorFill.Name = "ColorFill"
        colorFill.Size = UDim2.new(0.5, 0, 1, 0)
        colorFill.BackgroundColor3 = color
        colorFill.Parent = slider
        
        local valueText = Instance.new("TextLabel")
        valueText.Size = UDim2.new(0.2, 0, 1, 0)
        valueText.Position = UDim2.new(0.8, 0, 0, 0)
        valueText.BackgroundTransparency = 1
        valueText.Text = name .. ": 128"
        valueText.TextColor3 = Color3.new(1, 1, 1)
        valueText.Font = Enum.Font.SourceSans
        valueText.TextSize = 14
        valueText.Parent = slider

        return slider, colorFill
    end
    
    local R_Slider, R_Fill = createSlider("R", 0.6, Color3.fromRGB(255, 0, 0))
    local G_Slider, G_Fill = createSlider("G", 0.7, Color3.fromRGB(0, 255, 0))
    local B_Slider, B_Fill = createSlider("B", 0.8, Color3.fromRGB(0, 0, 255))

    -- Mengembalikan objek GUI yang telah dibuat
    return gui
end

local GUI = createGUI()
GUI.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

-- ==============================================================================
-- 7. EVENT HANDLER & LOGIC
-- ==============================================================================

local MainFrame = GUI.MainFrame
local TitleBar = MainFrame.TitleBar
local TabMain = MainFrame.TabBar.TabMain
local TabSettings = MainFrame.TabBar.TabSettings
local ToggleButton = MainFrame.Main.ToggleButton
local IntervalValue = MainFrame.Main.IntervalValue
local UnitDropdown = MainFrame.Main.UnitDropdown
local UnitContainer = UnitDropdown.UnitContainer
local CloseButton = MainFrame.TitleBar.Close
local MinimizeButton = MainFrame.TitleBar.Minimize
local FloatingButton = GUI.FloatingButton

-- ** DRAG & DROP FUNGSI **
local function startDrag(input)
    isDragging = true
    dragStartPos = TitleBar.AbsolutePosition - input.Position
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local newX = input.Position.X + dragStartPos.X
            local newY = input.Position.Y + dragStartPos.Y
            MainFrame.Position = UDim2.new(0, newX, 0, newY)
        end
    end)
end

local function endDrag(input)
    isDragging = false
end

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        startDrag(input)
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        endDrag(input)
    end
end)

-- ** TAB & KONTROL JENDELA **

-- Toggle Tab
TabMain.MouseButton1Click:Connect(function()
    MainFrame.Main.Visible = true
    MainFrame.Settings.Visible = false
    TabMain.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    TabSettings.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
end)

TabSettings.MouseButton1Click:Connect(function()
    MainFrame.Main.Visible = false
    MainFrame.Settings.Visible = true
    TabMain.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    TabSettings.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
end)

-- Floating Button (Buka/Tutup GUI)
FloatingButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Close Button (Stop Script)
CloseButton.MouseButton1Click:Connect(function()
    toggleAutoJump(GUI) -- Pastikan auto jump berhenti
    GUI:Destroy() -- Menghapus GUI (secara efektif 'close script')
end)

-- Minimize/Maximize Button (Menyembunyikan content area)
MinimizeButton.MouseButton1Click:Connect(function()
    local targetSize = MainFrame.Size.Y.Offset == 250 and 55 or 250
    local targetText = targetSize == 250 and "—" or "⬜"
    
    MainFrame:TweenSize(UDim2.new(0, 300, 0, targetSize), "Out", "Quad", 0.2, true)
    MinimizeButton.Text = targetText
    -- Menyembunyikan konten saat di-minimize
    MainFrame.Main.Visible = targetSize == 250 and MainFrame.Main.Visible
    MainFrame.Settings.Visible = targetSize == 250 and MainFrame.Settings.Visible
end)

-- ** FITUR MAIN: AUTO JUMP **
ToggleButton.MouseButton1Click:Connect(function()
    toggleAutoJump(GUI)
end)

-- Interval Unit Dropdown
UnitDropdown.MouseButton1Click:Connect(function()
    UnitContainer.Visible = not UnitContainer.Visible
end)

for _, button in ipairs(UnitContainer:GetChildren()) do
    if button:IsA("TextButton") then
        button.MouseButton1Click:Connect(function()
            UnitDropdown.Text = button.Text
            UnitContainer.Visible = false
        end)
    end
end

-- ** FITUR SETTINGS: MISC & VISUAL **

-- Low Graphics
MainFrame.Settings.LowGraphics.MouseButton1Click:Connect(setGraphicsSuperLow)

-- Black Theme (Menggunakan Color3 Hitam pekat)
MainFrame.Settings.BlackTheme.MouseButton1Click:Connect(function()
    applyBlackTheme(GUI, Color3.fromRGB(15, 15, 15))
end)

-- RGB Sliders
local function updateCustomColor()
    local r = tonumber(R_Fill.Size.X.Scale * 255)
    local g = tonumber(G_Fill.Size.X.Scale * 255)
    local b = tonumber(B_Fill.Size.X.Scale * 255)
    
    local newColor = Color3.fromRGB(r, g, b)
    
    applyBlackTheme(GUI, newColor)
end

-- Fungsi Drag Slider
local function startSliderDrag(sliderFrame, fillFrame, valueLabel, colorType)
    local isSliderDragging = true
    ContextActionService:BindAction("DragSlider", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
            isSliderDragging = false
            ContextActionService:UnbindAction("DragSlider")
            return Enum.ContextActionResult.Pass
        end
        if isSliderDragging then
            local relativeX = math.clamp(inputObject.Position.X - sliderFrame.AbsolutePosition.X, 0, sliderFrame.AbsoluteSize.X)
            local newScale = relativeX / sliderFrame.AbsoluteSize.X
            
            fillFrame.Size = UDim2.new(newScale, 0, 1, 0)
            
            local value = math.floor(newScale * 255)
            valueLabel.Text = colorType .. ": " .. value
            
            updateCustomColor()
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.UserInputType.MouseMovement, Enum.UserInputType.Touch)
end

local function setupSlider(sliderFrame, fillFrame)
    local valueLabel = sliderFrame:FindFirstChildOfClass("TextLabel")
    local colorType = string.sub(sliderFrame.Name, 1, 1)

    sliderFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            startSliderDrag(sliderFrame, fillFrame, valueLabel, colorType)
        end
    end)
end

setupSlider(R_Slider, R_Fill)
setupSlider(G_Slider, G_Fill)
setupSlider(B_Slider, B_Fill)

-- Inisialisasi awal agar Main tab terpilih
TabMain.MouseButton1Click:Fire() 
