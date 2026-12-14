--[[ Waypoint Walker v8 - Delta Executor
     Fix: Xoa emoji, them try-catch, log ro rang
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = getgenv and getgenv() or _G

local waypoints, rowFrames = {}, {}
local isRunning = false
local controls = nil
local controlsDisabled = false

if env.WaypointWalkerGui then pcall(function() env.WaypointWalkerGui:Destroy() end) end

-- Hàm hiện lỗi ra màn hình (nếu có)
local function showError(msg)
    print("[v8] ERROR:", msg)
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    local sg = Instance.new("ScreenGui")
    sg.Name = "WaypointErrorGui"
    sg.Parent = pg
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 300, 0, 150)
    f.Position = UDim2.new(0.5, -150, 0.5, -75)
    f.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    f.Parent = sg
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 1, -20)
    t.Position = UDim2.new(0, 10, 0, 10)
    t.BackgroundTransparency = 1
    t.Text = "LOI SCRIPT:\n" .. tostring(msg)
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextWrapped = true
    t.Parent = f
end

-- Tải PlayerModule ngầm (có timeout, không block GUI)
task.spawn(function()
    pcall(function()
        local plrScripts = player:FindFirstChild("PlayerScripts")
        if plrScripts then
            local plrMod = plrScripts:WaitForChild("PlayerModule", 2)
            if plrMod then
                controls = require(plrMod):GetControls()
            end
        end
    end)
    print("[v8] Controls loaded:", controls ~= nil)
end)

-- Bọc toàn bộ GUI trong pcall
local success, err = pcall(function()
    print("[v8] Step 1: Creating GUI...")
    local C = {
        bg = Color3.fromRGB(24, 24, 32), bg2 = Color3.fromRGB(32, 32, 44),
        bg3 = Color3.fromRGB(46, 46, 62), accent = Color3.fromRGB(99, 102, 241),
        accent2 = Color3.fromRGB(139, 92, 246), green = Color3.fromRGB(52, 199, 89),
        red = Color3.fromRGB(239, 68, 68),
        text = Color3.fromRGB(240, 240, 245), textDim = Color3.fromRGB(148, 148, 165),
        border = Color3.fromRGB(55, 55, 72),
    }

    local function corner(p, r)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 6); c.Parent = p; return c
    end
    local function addStroke(p, col, t)
        local s = Instance.new("UIStroke"); s.Color = col or C.border; s.Thickness = t or 1; s.Parent = p; return s
    end

    local GUI = Instance.new("ScreenGui")
    GUI.Name = "WaypointWalkerGui"; GUI.ResetOnSpawn = false
    GUI.IgnoreGuiInset = true; GUI.DisplayOrder = 999
    
    -- Thử CoreGui, nếu lỗi thì dùng PlayerGui
    local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if okCore and coreGui then
        GUI.Parent = coreGui
    else
        GUI.Parent = player:WaitForChild("PlayerGui")
    end
    env.WaypointWalkerGui = GUI

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 250, 0, 360)
    main.Position = UDim2.new(0, 40, 0.5, -180)
    main.BackgroundColor3 = C.bg; main.BorderSizePixel = 0; main.Active = true; main.Parent = GUI
    corner(main, 10); addStroke(main, C.border, 1)

    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 36); titleBar.BackgroundColor3 = C.bg2
    titleBar.BorderSizePixel = 0; titleBar.Parent = main; corner(titleBar, 10)
    
    local tf = Instance.new("Frame"); tf.Size = UDim2.new(1, 0, 0, 18)
    tf.Position = UDim2.new(0, 0, 1, -18); tf.BackgroundColor3 = C.bg2
    tf.BorderSizePixel = 0; tf.ZIndex = 1; tf.Parent = titleBar
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new(C.accent, C.accent2)
    grad.Rotation = 45; grad.Parent = titleBar

    local statusDot = Instance.new("Frame")
    statusDot.Size = UDim2.new(0, 8, 0, 8); statusDot.Position = UDim2.new(0, 12, 0.5, -4)
    statusDot.BackgroundColor3 = C.textDim; statusDot.BorderSizePixel = 0; statusDot.ZIndex = 2
    statusDot.Parent = titleBar; corner(statusDot, 4)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -90, 1, 0); title.Position = UDim2.new(0, 28, 0, 0)
    title.BackgroundTransparency = 1; title.Text = "Waypoint Walker"
    title.TextColor3 = C.text; title.Font = Enum.Font.GothamBold; title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 2; title.Parent = titleBar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24); minBtn.Position = UDim2.new(1, -30, 0.5, -12)
    minBtn.BackgroundColor3 = Color3.new(1, 1, 1); minBtn.BackgroundTransparency = 0.85
    minBtn.Text = "-"; minBtn.TextColor3 = C.text; minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 16; minBtn.BorderSizePixel = 0; minBtn.ZIndex = 3; minBtn.Parent = titleBar
    corner(minBtn, 12)

    local saveBtn = Instance.new("TextButton")
    saveBtn.Size = UDim2.new(1, -20, 0, 34); saveBtn.Position = UDim2.new(0, 10, 0, 42)
    saveBtn.BackgroundColor3 = C.accent; saveBtn.Text = "Luu toa do"
    saveBtn.TextColor3 = C.text; saveBtn.Font = Enum.Font.GothamBold; saveBtn.TextSize = 12
    saveBtn.BorderSizePixel = 0; saveBtn.Parent = main; corner(saveBtn, 7)

    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Size = UDim2.new(1, -20, 1, -184); listFrame.Position = UDim2.new(0, 10, 0, 84)
    listFrame.BackgroundColor3 = C.bg2; listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 4; listFrame.ScrollBarImageColor3 = C.bg3
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.Parent = main; corner(listFrame, 7)

    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 4); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Parent = listFrame
    local lp = Instance.new("UIPadding")
    lp.PaddingTop = UDim.new(0, 5); lp.PaddingLeft = UDim.new(0, 5)
    lp.PaddingRight = UDim.new(0, 5); lp.PaddingBottom = UDim.new(0, 5); lp.Parent = listFrame

    local emptyLabel = Instance.new("TextLabel")
    emptyLabel.Size = UDim2.new(1, 0, 0, 50); emptyLabel.Position = UDim2.new(0, 0, 0.5, -25)
    emptyLabel.BackgroundTransparency = 1
    emptyLabel.Text = "Chua co toa do\nDi toi vi tri va bam Luu"
    emptyLabel.TextColor3 = C.textDim; emptyLabel.Font = Enum.Font.Gotham
    emptyLabel.TextSize = 11; emptyLabel.Parent = listFrame

    local debugLabel = Instance.new("TextLabel")
    debugLabel.Size = UDim2.new(1, -20, 0, 14); debugLabel.Position = UDim2.new(0, 10, 1, -100)
    debugLabel.BackgroundTransparency = 1; debugLabel.Text = "San sang"
    debugLabel.TextColor3 = C.textDim; debugLabel.Font = Enum.Font.Code
    debugLabel.TextSize = 10; debugLabel.TextXAlignment = Enum.TextXAlignment.Left
    debugLabel.Parent = main

    local startBtn = Instance.new("TextButton")
    startBtn.Size = UDim2.new(1, -20, 0, 38); startBtn.Position = UDim2.new(0, 10, 1, -78)
    startBtn.BackgroundColor3 = C.green; startBtn.Text = "Bat dau"
    startBtn.TextColor3 = Color3.new(1, 1, 1); startBtn.Font = Enum.Font.GothamBold
    startBtn.TextSize = 13; startBtn.BorderSizePixel = 0; startBtn.Parent = main
    corner(startBtn, 7)

    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(1, -20, 0, 26); clearBtn.Position = UDim2.new(0, 10, 1, -34)
    clearBtn.BackgroundColor3 = C.bg3; clearBtn.Text = "Xoa tat ca"
    clearBtn.TextColor3 = C.red; clearBtn.Font = Enum.Font.GothamMedium
    clearBtn.TextSize = 11; clearBtn.BorderSizePixel = 0; clearBtn.Parent = main
    corner(clearBtn, 7)

    local resizeHandle = Instance.new("Frame")
    resizeHandle.Size = UDim2.new(0, 20, 0, 20); resizeHandle.Position = UDim2.new(1, -20, 1, -20)
    resizeHandle.BackgroundTransparency = 1; resizeHandle.Parent = main
    for i = 0, 2 do
        local d = Instance.new("Frame")
        d.Size = UDim2.new(0, 3, 0, 3)
        d.Position = UDim2.new(1, -16 + i * 5, 1, -16 + i * 5)
        d.BackgroundColor3 = C.textDim; d.BorderSizePixel = 0; d.Parent = resizeHandle
        corner(d, 4)
    end

    local miniBtn = Instance.new("TextButton")
    miniBtn.Size = UDim2.new(0, 50, 0, 50); miniBtn.Position = UDim2.new(0, 40, 0.5, -180)
    miniBtn.BackgroundColor3 = C.accent; miniBtn.Text = "WW"
    miniBtn.TextColor3 = Color3.new(1, 1, 1); miniBtn.Font = Enum.Font.GothamBold
    miniBtn.TextSize = 18; miniBtn.BorderSizePixel = 0; miniBtn.Visible = false
    miniBtn.Parent = GUI; corner(miniBtn, 100); addStroke(miniBtn, C.accent2, 2)
    
    print("[v8] Step 2: GUI Objects Created")

    -- LOGIC
    local function updateEmptyState() emptyLabel.Visible = #waypoints == 0 end
    local function setActiveRow(idx)
        for i, row in ipairs(rowFrames) do
            local a = row:FindFirstChild("Accent")
            if a then a.BackgroundColor3 = (i == idx) and C.accent or C.bg3 end
        end
    end

    local function refreshList()
        for _, ch in ipairs(listFrame:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end
        rowFrames = {}
        for i, pos in ipairs(waypoints) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -10, 0, 30); row.BackgroundColor3 = C.bg3
            row.BorderSizePixel = 0; row.LayoutOrder = i; row.Parent = listFrame
            corner(row, 5); rowFrames[i] = row
            
            local acc = Instance.new("Frame"); acc.Name = "Accent"
            acc.Size = UDim2.new(0, 3, 1, -6); acc.Position = UDim2.new(0, 3, 0, 3)
            acc.BackgroundColor3 = C.bg3; acc.BorderSizePixel = 0; acc.Parent = row
            corner(acc, 4)
            
            local nb = Instance.new("TextLabel")
            nb.Size = UDim2.new(0, 18, 0, 18); nb.Position = UDim2.new(0, 10, 0.5, -9)
            nb.BackgroundColor3 = C.bg; nb.Text = tostring(i); nb.TextColor3 = C.text
            nb.Font = Enum.Font.GothamBold; nb.TextSize = 10; nb.BorderSizePixel = 0
            nb.Parent = row; corner(nb, 9)
            
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -80, 1, 0); lbl.Position = UDim2.new(0, 34, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = string.format("(%.0f, %.0f, %.0f)", pos.X, pos.Y, pos.Z)
            lbl.TextColor3 = C.text; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 10
            lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
            
            local del = Instance.new("TextButton")
            del.Size = UDim2.new(0, 22, 0, 22); del.Position = UDim2.new(1, -26, 0.5, -11)
            del.BackgroundColor3 = C.bg; del.Text = "X"; del.TextColor3 = C.red
            del.Font = Enum.Font.GothamBold; del.TextSize = 11; del.BorderSizePixel = 0
            del.Parent = row; corner(del, 11)
            
            del.MouseButton1Click:Connect(function()
                if isRunning then return end
                table.remove(waypoints, i); refreshList()
            end)
        end
        updateEmptyState()
    end

    saveBtn.MouseButton1Click:Connect(function()
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            table.insert(waypoints, char.HumanoidRootPart.Position)
            refreshList()
            saveBtn.BackgroundColor3 = C.green
            task.delay(0.15, function() saveBtn.BackgroundColor3 = C.accent end)
        end
    end)

    clearBtn.MouseButton1Click:Connect(function()
        if isRunning then return end
        table.clear(waypoints); refreshList()
    end)

    local function joystickMoveTo(humanoid, hrp, targetPos)
        if not humanoid or humanoid.Health <= 0 then return end
        local startTime = os.clock()
        local timeout = ((targetPos - hrp.Position).Magnitude / math.max(humanoid.WalkSpeed, 1)) + 20
        local lastPos = hrp.Position
        local stuck = 0

        while isRunning do
            if not hrp or not hrp.Parent then break end
            if humanoid.Health <= 0 then break end
            
            local delta = targetPos - hrp.Position
            local flat = Vector3.new(delta.X, 0, delta.Z)
            local dist = flat.Magnitude
            
            debugLabel.Text = string.format("WS:%d | Dst:%d | %s | Ctrl:%s",
                math.floor(humanoid.WalkSpeed), math.floor(dist),
                tostring(humanoid:GetState()):gsub("Enum.HumanoidStateType.", ""),
                controls and "Y" or "N")
                
            if dist < 2 then break end
            if os.clock() - startTime > timeout then break end
            
            humanoid:Move(flat.Unit, false)
            
            if (hrp.Position - lastPos).Magnitude < 0.2 then
                stuck = stuck + 0.03
                if stuck > 0.7 then humanoid.Jump = true; stuck = 0 end
            else stuck = 0 end
            lastPos = hrp.Position
            task.wait(0.03)
        end
        if humanoid then humanoid:Move(Vector3.zero, false) end
    end

    local function stopRun()
        isRunning = false
        startBtn.Text = "Bat dau"
        startBtn.BackgroundColor3 = C.green
        statusDot.BackgroundColor3 = C.textDim
        debugLabel.Text = "Da dung"
        if controlsDisabled and controls then
            pcall(function() controls:Enable(true) end)
            controlsDisabled = false
        end
        local char = player.Character
        if char then
            local h = char:FindFirstChildOfClass("Humanoid")
            if h then h:Move(Vector3.zero, false) end
        end
    end

    startBtn.MouseButton1Click:Connect(function()
        if isRunning then stopRun(); return end
        if #waypoints == 0 then
            startBtn.Text = "Chua co toa do!"
            task.wait(1.2)
            if not isRunning then startBtn.Text = "Bat dau" end
            return
        end
        if controls then
            local okD = pcall(function() controls:Disable() end)
            if okD then controlsDisabled = true end
        end
        isRunning = true
        startBtn.Text = "Dung"
        startBtn.BackgroundColor3 = C.red
        statusDot.BackgroundColor3 = C.green
        
        task.spawn(function()
            while isRunning do
                for i, pos in ipairs(waypoints) do
                    if not isRunning then break end
                    setActiveRow(i)
                    local char = player.Character
                    if not char then break end
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if not humanoid or not hrp then break end
                    joystickMoveTo(humanoid, hrp, pos)
                    task.wait(0.1)
                end
            end
            setActiveRow(0)
        end)
    end)

    -- Kéo thả, Resize, Minimize
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    local rs, rStart, rSize
    resizeHandle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            rs = true; rStart = i.Position; rSize = main.AbsoluteSize
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if rs and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - rStart
            main.Size = UDim2.new(0, math.max(230, rSize.X + d.X), 0, math.max(320, rSize.Y + d.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then rs = false end
    end)

    local lastMain = main.Position
    minBtn.MouseButton1Click:Connect(function()
        lastMain = main.Position
        local a = main.AbsolutePosition
        miniBtn.Position = UDim2.new(0, a.X, 0, a.Y)
        main.Visible = false; miniBtn.Visible = true
    end)
    
    local mdr, mds, mdp, mmoved
    miniBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            mdr = true; mmoved = false; mds = i.Position; mdp = miniBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if mdr and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - mds
            if d.Magnitude > 5 then mmoved = true end
            miniBtn.Position = UDim2.new(mdp.X.Scale, mdp.X.Offset + d.X, mdp.Y.Scale, mdp.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if mdr and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            mdr = false
            if not mmoved then
                main.Position = lastMain; main.Visible = true; miniBtn.Visible = false
            end
        end
    end)

    refreshList()
    print("[v8] Step 3: All logic connected. Success!")
end)

if not success then
    showError(err)
end
