--[[ Waypoint Walker v2 - Delta Executor
     GUI resize + minimize + slider tốc độ + visual nâng cao
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local env = getgenv and getgenv() or _G

local waypoints = {}
local rowFrames = {}
local isRunning = false
local moveSpeed = 30
local currentTween = nil

if env.WaypointWalkerGui then pcall(function() env.WaypointWalkerGui:Destroy() end) end

local C = {
    bg = Color3.fromRGB(24, 24, 32),
    bg2 = Color3.fromRGB(32, 32, 44),
    bg3 = Color3.fromRGB(46, 46, 62),
    accent = Color3.fromRGB(99, 102, 241),
    accent2 = Color3.fromRGB(139, 92, 246),
    green = Color3.fromRGB(52, 199, 89),
    red = Color3.fromRGB(239, 68, 68),
    text = Color3.fromRGB(240, 240, 245),
    textDim = Color3.fromRGB(148, 148, 165),
    border = Color3.fromRGB(55, 55, 72),
}

local function corner(parent, r)
    r = r or 6
    local c = Instance.new("UICorner")
    c.CornerRadius = (typeof(r) == "UDim") and r or UDim.new(0, r)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or C.border
    s.Thickness = thick or 1
    s.Parent = parent
    return s
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "WaypointWalkerGui"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999
local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
GUI.Parent = okCore and coreGui or player:WaitForChild("PlayerGui")
env.WaypointWalkerGui = GUI

-- ===== MAIN =====
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 460)
main.Position = UDim2.new(0, 40, 0.5, -230)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.Active = true
main.Parent = GUI
corner(main, 12)
addStroke(main, C.border, 1)

-- ===== TITLE BAR =====
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 42)
titleBar.BackgroundColor3 = C.bg2
titleBar.BorderSizePixel = 0
titleBar.Parent = main
corner(titleBar, 12)

local titleFill = Instance.new("Frame")
titleFill.Size = UDim2.new(1, 0, 0, 20)
titleFill.Position = UDim2.new(0, 0, 1, -20)
titleFill.BackgroundColor3 = C.bg2
titleFill.BorderSizePixel = 0
titleFill.ZIndex = 1
titleFill.Parent = titleBar

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(C.accent, C.accent2)
grad.Rotation = 45
grad.Parent = titleBar

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 10, 0, 10)
statusDot.Position = UDim2.new(0, 14, 0.5, -5)
statusDot.BackgroundColor3 = C.textDim
statusDot.BorderSizePixel = 0
statusDot.ZIndex = 2
statusDot.Parent = titleBar
corner(statusDot, UDim.new(1, 0))

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 1, 0)
title.Position = UDim2.new(0, 32, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Waypoint Walker"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 2
title.Parent = titleBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
minimizeBtn.Position = UDim2.new(1, -34, 0.5, -13)
minimizeBtn.BackgroundColor3 = Color3.new(1, 1, 1)
minimizeBtn.BackgroundTransparency = 0.85
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = C.text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.BorderSizePixel = 0
minimizeBtn.ZIndex = 3
minimizeBtn.Parent = titleBar
corner(minimizeBtn, UDim.new(1, 0))

-- ===== SAVE BUTTON =====
local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(1, -24, 0, 40)
saveBtn.Position = UDim2.new(0, 12, 0, 50)
saveBtn.BackgroundColor3 = C.accent
saveBtn.Text = "📍  Lưu tọa độ hiện tại"
saveBtn.TextColor3 = C.text
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 13
saveBtn.BorderSizePixel = 0
saveBtn.Parent = main
corner(saveBtn, 8)

-- ===== LIST =====
local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -24, 1, -234)
listFrame.Position = UDim2.new(0, 12, 0, 98)
listFrame.BackgroundColor3 = C.bg2
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.ScrollBarImageColor3 = C.bg3
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = main
corner(listFrame, 8)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listFrame

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 6)
listPad.PaddingRight = UDim.new(0, 6)
listPad.PaddingBottom = UDim.new(0, 6)
listPad.Parent = listFrame

local emptyLabel = Instance.new("TextLabel")
emptyLabel.Size = UDim2.new(1, 0, 0, 60)
emptyLabel.Position = UDim2.new(0, 0, 0.5, -30)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Text = "Chưa có tọa độ nào\nĐi tới vị trí và bấm Lưu"
emptyLabel.TextColor3 = C.textDim
emptyLabel.Font = Enum.Font.Gotham
emptyLabel.TextSize = 12
emptyLabel.Parent = listFrame

-- ===== SPEED =====
local speedHeader = Instance.new("TextLabel")
speedHeader.Size = UDim2.new(1, -24, 0, 16)
speedHeader.Position = UDim2.new(0, 12, 1, -128)
speedHeader.BackgroundTransparency = 1
speedHeader.Text = "Tốc độ di chuyển"
speedHeader.TextColor3 = C.textDim
speedHeader.Font = Enum.Font.Gotham
speedHeader.TextSize = 11
speedHeader.TextXAlignment = Enum.TextXAlignment.Left
speedHeader.Parent = main

local speedValue = Instance.new("TextLabel")
speedValue.Size = UDim2.new(1, -24, 0, 16)
speedValue.Position = UDim2.new(0, 12, 1, -128)
speedValue.BackgroundTransparency = 1
speedValue.Text = "30 studs/s"
speedValue.TextColor3 = C.accent2
speedValue.Font = Enum.Font.GothamBold
speedValue.TextSize = 11
speedValue.TextXAlignment = Enum.TextXAlignment.Right
speedValue.Parent = main

local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(1, -24, 0, 10)
sliderFrame.Position = UDim2.new(0, 12, 1, -106)
sliderFrame.BackgroundColor3 = C.bg3
sliderFrame.BorderSizePixel = 0
sliderFrame.Parent = main
corner(sliderFrame, UDim.new(1, 0))

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.1, 0, 1, 0)
sliderFill.BackgroundColor3 = C.accent
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderFrame
corner(sliderFill, UDim.new(1, 0))

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 16, 0, 16)
sliderKnob.Position = UDim2.new(0.1, -8, 0.5, -8)
sliderKnob.BackgroundColor3 = Color3.new(1, 1, 1)
sliderKnob.BorderSizePixel = 0
sliderKnob.Parent = sliderFrame
corner(sliderKnob, UDim.new(1, 0))
addStroke(sliderKnob, C.accent, 2)

-- ===== START BUTTON =====
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(1, -24, 0, 42)
startBtn.Position = UDim2.new(0, 12, 1, -90)
startBtn.BackgroundColor3 = C.green
startBtn.Text = "▶  Bắt đầu"
startBtn.TextColor3 = Color3.new(1, 1, 1)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 14
startBtn.BorderSizePixel = 0
startBtn.Parent = main
corner(startBtn, 8)

-- ===== CLEAR BUTTON =====
local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(1, -24, 0, 28)
clearBtn.Position = UDim2.new(0, 12, 1, -42)
clearBtn.BackgroundColor3 = C.bg3
clearBtn.Text = "🗑  Xóa tất cả"
clearBtn.TextColor3 = C.red
clearBtn.Font = Enum.Font.GothamMedium
clearBtn.TextSize = 12
clearBtn.BorderSizePixel = 0
clearBtn.Parent = main
corner(clearBtn, 8)

-- ===== RESIZE HANDLE =====
local resizeHandle = Instance.new("Frame")
resizeHandle.Size = UDim2.new(0, 22, 0, 22)
resizeHandle.Position = UDim2.new(1, -22, 1, -22)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Parent = main

for i = 0, 2 do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 3, 0, 3)
    dot.Position = UDim2.new(1, -18 + i * 5, 1, -18 + i * 5)
    dot.BackgroundColor3 = C.textDim
    dot.BorderSizePixel = 0
    dot.Parent = resizeHandle
    corner(dot, UDim.new(1, 0))
end

-- ===== MINI BUTTON =====
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 56, 0, 56)
miniBtn.Position = UDim2.new(0, 40, 0.5, -230)
miniBtn.BackgroundColor3 = C.accent
miniBtn.Text = "🎯"
miniBtn.TextColor3 = Color3.new(1, 1, 1)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 24
miniBtn.BorderSizePixel = 0
miniBtn.Visible = false
miniBtn.Parent = GUI
corner(miniBtn, UDim.new(1, 0))
addStroke(miniBtn, C.accent2, 2)

local miniGrad = Instance.new("UIGradient")
miniGrad.Color = ColorSequence.new(C.accent, C.accent2)
miniGrad.Rotation = 45
miniGrad.Parent = miniBtn

-- ===== LOGIC =====
local function updateEmptyState()
    emptyLabel.Visible = #waypoints == 0
end

local function setActiveRow(idx)
    for i, row in ipairs(rowFrames) do
        local accent = row:FindFirstChild("Accent")
        if accent then
            accent.BackgroundColor3 = (i == idx) and C.accent or C.bg3
        end
    end
end

local function refreshList()
    for _, child in ipairs(listFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    rowFrames = {}
    for i, pos in ipairs(waypoints) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -12, 0, 34)
        row.BackgroundColor3 = C.bg3
        row.BorderSizePixel = 0
        row.LayoutOrder = i
        row.Parent = listFrame
        corner(row, 6)
        rowFrames[i] = row

        local accent = Instance.new("Frame")
        accent.Name = "Accent"
        accent.Size = UDim2.new(0, 3, 1, -8)
        accent.Position = UDim2.new(0, 4, 0, 4)
        accent.BackgroundColor3 = C.bg3
        accent.BorderSizePixel = 0
        accent.Parent = row
        corner(accent, UDim.new(1, 0))

        local numBadge = Instance.new("TextLabel")
        numBadge.Size = UDim2.new(0, 22, 0, 22)
        numBadge.Position = UDim2.new(0, 12, 0.5, -11)
        numBadge.BackgroundColor3 = C.bg
        numBadge.Text = tostring(i)
        numBadge.TextColor3 = C.text
        numBadge.Font = Enum.Font.GothamBold
        numBadge.TextSize = 11
        numBadge.BorderSizePixel = 0
        numBadge.Parent = row
        corner(numBadge, UDim.new(1, 0))

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -90, 1, 0)
        lbl.Position = UDim2.new(0, 40, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.format("(%.0f, %.0f, %.0f)", pos.X, pos.Y, pos.Z)
        lbl.TextColor3 = C.text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 24, 0, 24)
        del.Position = UDim2.new(1, -30, 0.5, -12)
        del.BackgroundColor3 = C.bg
        del.Text = "✕"
        del.TextColor3 = C.red
        del.Font = Enum.Font.GothamBold
        del.TextSize = 12
        del.BorderSizePixel = 0
        del.Parent = row
        corner(del, UDim.new(1, 0))

        del.MouseButton1Click:Connect(function()
            if isRunning then return end
            table.remove(waypoints, i)
            refreshList()
        end)
    end
    updateEmptyState()
end

-- Save
saveBtn.MouseButton1Click:Connect(function()
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        table.insert(waypoints, char.HumanoidRootPart.Position)
        refreshList()
        saveBtn.BackgroundColor3 = C.green
        task.delay(0.15, function() saveBtn.BackgroundColor3 = C.accent end)
    end
end)

-- Clear
clearBtn.MouseButton1Click:Connect(function()
    if isRunning then return end
    table.clear(waypoints)
    refreshList()
end)

-- Slider
local draggingSlider = false
local function setSpeedFromX(absX)
    local rel = math.clamp((absX - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
    sliderFill.Size = UDim2.new(rel, 0, 1, 0)
    sliderKnob.Position = UDim2.new(rel, -8, 0.5, -8)
    moveSpeed = math.floor(10 + rel * 190)
    speedValue.Text = moveSpeed .. " studs/s"
end

sliderFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        setSpeedFromX(input.Position.X)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setSpeedFromX(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)

-- Init slider cho moveSpeed = 30
local initRel = (moveSpeed - 10) / 190
sliderFill.Size = UDim2.new(initRel, 0, 1, 0)
sliderKnob.Position = UDim2.new(initRel, -8, 0.5, -8)
speedValue.Text = moveSpeed .. " studs/s"

-- Tween
local function tweenToPosition(hrp, targetPos)
    local dist = (targetPos - hrp.Position).Magnitude
    if dist < 0.5 then return end
    local duration = dist / math.max(moveSpeed, 1)
    local wasAnchored = hrp.Anchored
    hrp.Anchored = true
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local goal = CFrame.new(targetPos) * hrp.CFrame.Rotation
    local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = goal})
    currentTween = tween
    tween:Play()
    tween.Completed:Wait()
    currentTween = nil
    hrp.Anchored = wasAnchored
end

local function stopRun()
    isRunning = false
    startBtn.Text = "▶  Bắt đầu"
    startBtn.BackgroundColor3 = C.green
    statusDot.BackgroundColor3 = C.textDim
    if currentTween then pcall(function() currentTween:Cancel() end) currentTween = nil end
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.Anchored = false end
    end
end

startBtn.MouseButton1Click:Connect(function()
    if isRunning then
        stopRun()
        return
    end
    if #waypoints == 0 then
        startBtn.Text = "⚠  Chưa có tọa độ!"
        task.wait(1.2)
        if not isRunning then startBtn.Text = "▶  Bắt đầu" end
        return
    end
    isRunning = true
    startBtn.Text = "⏸  Dừng"
    startBtn.BackgroundColor3 = C.red
    statusDot.BackgroundColor3 = C.green
    task.spawn(function()
        while isRunning do
            for i, pos in ipairs(waypoints) do
                if not isRunning then break end
                setActiveRow(i)
                local char = player.Character
                if not char then break end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then break end
                pcall(tweenToPosition, hrp, pos)
                task.wait(0.05)
            end
        end
        setActiveRow(0)
    end)
end)

-- ===== DRAG TITLE BAR =====
local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- ===== RESIZE =====
local resizing, resizeStart, startSize
resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeStart = input.Position
        startSize = main.AbsoluteSize
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - resizeStart
        main.Size = UDim2.new(0, math.max(260, startSize.X + d.X), 0, math.max(380, startSize.Y + d.Y))
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
    end
end)

-- ===== MINIMIZE =====
local lastMainPosition = main.Position

minimizeBtn.MouseButton1Click:Connect(function()
    lastMainPosition = main.Position
    local abs = main.AbsolutePosition
    miniBtn.Position = UDim2.new(0, abs.X, 0, abs.Y)
    main.Visible = false
    miniBtn.Visible = true
end)

local miniDragging, miniDragStart, miniStartPos, miniMoved

miniBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = true
        miniMoved = false
        miniDragStart = input.Position
        miniStartPos = miniBtn.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if miniDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - miniDragStart
        if d.Magnitude > 5 then miniMoved = true end
        miniBtn.Position = UDim2.new(miniStartPos.X.Scale, miniStartPos.X.Offset + d.X, miniStartPos.Y.Scale, miniStartPos.Y.Offset + d.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if miniDragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        miniDragging = false
        if not miniMoved then
            main.Position = lastMainPosition
            main.Visible = true
            miniBtn.Visible = false
        end
    end
end)

refreshList()
print("[Waypoint Walker v2] Loaded ✓")
