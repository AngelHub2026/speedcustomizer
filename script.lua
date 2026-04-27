local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer

-- Color Palette
local COLORS = {
    MainBG = Color3.fromRGB(20, 25, 30),
    Border = Color3.fromRGB(50, 150, 250),
    TextActive = Color3.fromRGB(80, 180, 255),
    TextInactive = Color3.fromRGB(200, 200, 200)
}

-------------------------------------------------------------------------
-- UI CORE ENGINE
-------------------------------------------------------------------------
local function create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do if k ~= "Parent" then obj[k] = v end end
    obj.Parent = props.Parent
    return obj
end

-------------------------------------------------------------------------
-- SPEED CUSTOMIZER MODULE
-------------------------------------------------------------------------
local SpeedCustomizer = {
    Enabled = false,
    SpeedUI = nil,
    SpeedValue = 58,
    StealValue = 29,
    JumpValue = 80,
    HeartbeatConn = nil,
    JumpConn = nil,
    character = nil,
    hrp = nil,
    hum = nil
}

-- Function to setup character for speed customizer
local function setupSpeedCharacter(char)
    SpeedCustomizer.character = char
    SpeedCustomizer.hrp = char:WaitForChild("HumanoidRootPart")
    SpeedCustomizer.hum = char:WaitForChild("Humanoid")
end

-- Speed Customizer UI Creation
local function createSpeedUI()
    -- Create separate ScreenGui for speed UI
    local SpeedScreenGui = create("ScreenGui", {
        Name = "Kawatan_SpeedUI",
        ResetOnSpawn = false,
        Parent = CoreGui
    })

    local MainFrame = create("Frame", {
        Name = "SpeedMainFrame",
        Size = UDim2.new(0, 240, 0, 220),
        Position = UDim2.new(0.5, -120, 0.4, 0),
        BackgroundColor3 = COLORS.MainBG,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Active = true,
        Draggable = true,
        Parent = SpeedScreenGui
    })

    create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = MainFrame})
    create("UIStroke", {Color = COLORS.Border, Thickness = 2, Parent = MainFrame})

    local Title = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text = "Kawatan Speed Customizer",
        TextColor3 = COLORS.TextActive,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
        Parent = MainFrame
    })

    local Header = create("Frame", {
        Size = UDim2.new(1, -20, 0, 40),
        Position = UDim2.new(0, 10, 0, 50),
        BackgroundColor3 = Color3.fromRGB(0, 120, 215),
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = Header})

    local ToggleBtn = create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "OFF",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        Parent = Header
    })

    -- Function to create input row
    local function createInputRow(labelText, defaultValue, pos)
        local label = create("TextLabel", {
            Size = UDim2.new(0.6, 0, 0, 30),
            Position = UDim2.new(0, 12, 0, pos),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = COLORS.TextInactive,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.Gotham,
            Parent = MainFrame
        })
        
        local box = create("TextBox", {
            Size = UDim2.new(0, 80, 0, 30),
            Position = UDim2.new(1, -90, 0, pos),
            BackgroundColor3 = Color3.fromRGB(30, 35, 40),
            Text = tostring(defaultValue),
            TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold,
            ClearTextOnFocus = false,
            Parent = MainFrame
        })
        create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = box})
        return box
    end

    local SpeedInput = createInputRow("Speed", SpeedCustomizer.SpeedValue, 100)
    local StealInput = createInputRow("Steal Spd", SpeedCustomizer.StealValue, 140)
    local JumpInput = createInputRow("Jump", SpeedCustomizer.JumpValue, 180)

    -- Toggle button functionality
    ToggleBtn.MouseButton1Click:Connect(function()
        SpeedCustomizer.Enabled = not SpeedCustomizer.Enabled
        ToggleBtn.Text = SpeedCustomizer.Enabled and "ON" or "OFF"
        Header.BackgroundColor3 = SpeedCustomizer.Enabled and Color3.fromRGB(0, 120, 215) or Color3.fromRGB(150, 30, 30)
        
        if SpeedCustomizer.Enabled then
            enableSpeedCustomizer()
        else
            disableSpeedCustomizer()
        end
    end)

    -- Input validation and update
    local function validateInput(box, min, max)
        box.FocusLost:Connect(function()
            local num = tonumber(box.Text)
            if num then
                num = math.clamp(num, min, max)
                box.Text = tostring(num)
                
                if box == SpeedInput then
                    SpeedCustomizer.SpeedValue = num
                elseif box == StealInput then
                    SpeedCustomizer.StealValue = num
                elseif box == JumpInput then
                    SpeedCustomizer.JumpValue = num
                end
            else
                if box == SpeedInput then
                    box.Text = tostring(SpeedCustomizer.SpeedValue)
                elseif box == StealInput then
                    box.Text = tostring(SpeedCustomizer.StealValue)
                elseif box == JumpInput then
                    box.Text = tostring(SpeedCustomizer.JumpValue)
                end
            end
        end)
    end

    validateInput(SpeedInput, 1, 200)
    validateInput(StealInput, 1, 200)
    validateInput(JumpInput, 1, 200)

    return {
        ScreenGui = SpeedScreenGui,
        ToggleBtn = ToggleBtn,
        SpeedInput = SpeedInput,
        StealInput = StealInput,
        JumpInput = JumpInput
    }
end

-- Enable Speed Customizer
function enableSpeedCustomizer()
    if SpeedCustomizer.Enabled then return end
    
    -- Create UI if it doesn't exist
    if not SpeedCustomizer.SpeedUI then
        SpeedCustomizer.SpeedUI = createSpeedUI()
    else
        SpeedCustomizer.SpeedUI.ScreenGui.Enabled = true
    end
    
    SpeedCustomizer.Enabled = true
    if SpeedCustomizer.SpeedUI then
        SpeedCustomizer.SpeedUI.ToggleBtn.Text = "ON"
    end
    
    -- Setup character if exists
    if lp.Character then
        setupSpeedCharacter(lp.Character)
    end
    
    -- Character setup on respawn
    if not SpeedCustomizer.CharacterConn then
        SpeedCustomizer.CharacterConn = lp.CharacterAdded:Connect(setupSpeedCharacter)
    end
    
    -- Speed logic
    SpeedCustomizer.HeartbeatConn = RunService.Heartbeat:Connect(function()
        if not SpeedCustomizer.Enabled or not SpeedCustomizer.character or not SpeedCustomizer.hrp or not SpeedCustomizer.hum then 
            return 
        end
        
        -- Speed logic
        local moveDir = SpeedCustomizer.hum.MoveDirection
        if moveDir.Magnitude > 0 then
            local isSteal = SpeedCustomizer.hum.WalkSpeed < 25
            local targetSpeed = isSteal and SpeedCustomizer.StealValue or SpeedCustomizer.SpeedValue
            
            if targetSpeed then
                SpeedCustomizer.hrp.AssemblyLinearVelocity = Vector3.new(
                    moveDir.X * targetSpeed, 
                    SpeedCustomizer.hrp.AssemblyLinearVelocity.Y, 
                    moveDir.Z * targetSpeed
                )
            end
        end
    end)
    
    -- Jump logic
    SpeedCustomizer.JumpConn = UserInputService.JumpRequest:Connect(function()
        if SpeedCustomizer.Enabled and SpeedCustomizer.character and SpeedCustomizer.hum and SpeedCustomizer.hum.FloorMaterial ~= Enum.Material.Air then
            local jVal = SpeedCustomizer.JumpValue
            if jVal and SpeedCustomizer.hrp then
                SpeedCustomizer.hrp.AssemblyLinearVelocity = Vector3.new(
                    SpeedCustomizer.hrp.AssemblyLinearVelocity.X, 
                    jVal, 
                    SpeedCustomizer.hrp.AssemblyLinearVelocity.Z
                )
            end
        end
    end)
end

-- Disable Speed Customizer
function disableSpeedCustomizer()
    if not SpeedCustomizer.Enabled then return end
    
    SpeedCustomizer.Enabled = false
    
    -- Update UI button
    if SpeedCustomizer.SpeedUI then
        SpeedCustomizer.SpeedUI.ToggleBtn.Text = "OFF"
    end
    
    -- Disconnect connections
    if SpeedCustomizer.HeartbeatConn then
        SpeedCustomizer.HeartbeatConn:Disconnect()
        SpeedCustomizer.HeartbeatConn = nil
    end
    
    if SpeedCustomizer.JumpConn then
        SpeedCustomizer.JumpConn:Disconnect()
        SpeedCustomizer.JumpConn = nil
    end
end

-------------------------------------------------------------------------
-- INITIALIZATION
-------------------------------------------------------------------------

-- Create UI on script load
SpeedCustomizer.SpeedUI = createSpeedUI()

print("Kawatan Speed Customizer Loaded - Click the button to toggle on/off")
