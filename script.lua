--[[ Waypoint Walker v4 - Delta Executor
     Mô phỏng joystick mobile: Humanoid:Move() liên tục theo hướng waypoint
     GUI nhỏ gọn, resize + minimize + auto-jump khi kẹt
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local env = getgenv and getgenv() or _G

local waypoints = {}
local rowFrames = {}
local isRunning = false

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
main.Size = UDim2.new(0, 250, 0, 340)
main.Position = UDim2.new(0, 40, 0.5, -170)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.Active = true
main.Parent = GUI
corner(main, 10)
addStroke(main, C.border, 1)

-- TITLE BAR
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = C.bg2
titleBar.BorderSizePixel = 0
titleBar.Parent = main
corner(titleBar, 10)

local titleFill = Instance.new("Frame")
titleFill.Size = UDim2.new(1, 0, 0, 18)
titleFill.Position = UDim2.new(0, 0, 1, -18)
titleFill.BackgroundColor3 = C.bg2
titleFill.BorderSizePixel = 0
titleFill.ZIndex = 1
titleFill.Parent = titleBar

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(C.accent, C.accent2)
grad.Rotation = 45
grad.Parent = titleBar

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 12, 0.5, -4)
statusDot.BackgroundColor3 = C.textDim
statusDot.BorderSizePixel = 0
statusDot.ZIndex = 2
statusDot.Parent = titleBar
corner(statusDot, UDim.new(1, 0))

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.new(0, 28, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Waypoint Walker"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 2
title.Parent = titleBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 24, 0, 24)
minimizeBtn.Position = UDim2.new(1, -30, 0.5, -12)
minimizeBtn.BackgroundColor3 = Color3.new(1, 1, 1)
minimizeBtn.BackgroundTransparency = 0.85
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = C.text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 13
minimizeBtn.BorderSizePixel = 0
minimizeBtn.ZIndex = 3
minimizeBtn.Parent = titleBar
corner(minimizeBtn, UDim.new(1, 0))

-- SAVE
local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(1, -20, 0, 34)
saveBtn.Position = UDim2.new(0, 10, 0, 42)
saveBtn.BackgroundColor3 = C.accent
saveBtn.Text = "📍  Lưu tọa độ"
saveBtn.TextColor3 = C.text
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 12
saveBtn.BorderSizePixel = 0
saveBtn.Parent = main
corner(saveBtn, 7)

-- LIST
local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -20, 1, -86)
listFrame.Position = UDim2.new(0, 10, 0, 84)
listFrame.BackgroundColor3 = C.bg2
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.ScrollBarImageColor3 = C.bg3
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = main
corner(listFrame, 7)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listFrame

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 5)
listPad.PaddingLeft = UDim.new(0, 5)
listPad.PaddingRight = UDim.new(0, 5)
listPad.PaddingBottom = UDim.new(0, 5)
listPad.Parent = listFrame

local emptyLabel = Instance.new("TextLabel")
emptyLabel.Size = UDim2.new(1, 0, 0, 50)
emptyLabel.Position = UDim2.new(0, 0, 0.5, -25)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Text = "Chưa có tọa độ\nĐi tới vị trí và bấm Lưu"
emptyLabel.TextColor3 = C.textDim
emptyLabel.Font = Enum.Font.Gotham
emptyLabel.TextSize = 11
emptyLabel.Parent = listFrame

-- START
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(1, -20, 0, 38)
startBtn.Position = UDim2.new(0, 10, 1, -78)
startBtn.BackgroundColor3 = C.green
startBtn.Text = "▶  Bắt đầu"
startBtn.TextColor3 = Color3.new(1, 1, 1)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 13
startBtn.BorderSizePixel = 0
startBtn.Parent = main
corner(startBtn, 7)

-- CLEAR
local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(1, -20, 0, 26)
clearBtn.Position = UDim2.new(0, 10, 1, -34)
clearBtn.BackgroundColor3 = C.bg3
clearBtn.Text = "🗑  Xóa tất cả"
clearBtn.TextColor3 = C.red
clearBtn.Font = Enum.Font.GothamMedium
clearBtn.TextSize = 11
clearBtn.BorderSizePixel = 0
clearBtn.Parent = main
corner(clearBtn, 7)

-- RESIZE HANDLE
local resizeHandle = Instance.new("Frame")
resizeHandle.Size = UDim2.new(0, 20, 0, 20)
resizeHandle.Position = UDim2.new(1, -20, 1, -20)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Parent = main

for i = 0, 2 do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 3, 0, 3)
    dot.Position = UDim2.new(1, -16 + i * 5, 1, -16 + i * 5)
    dot.BackgroundColor3 = C.textDim
    dot.BorderSizePixel = 0
    dot.Parent = resizeHandle
    corner(dot, UDim.new(1, 0))
end

-- MINI BUTTON
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 50, 0, 50)
miniBtn.Position = UDim2.new(0, 40, 0.5, -170)
miniBtn.BackgroundColor3 = C.accent
miniBtn.Text = "🎯"
miniBtn.TextColor3 = Color3.new(1, 1, 1)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 22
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
        row.Size = UDim2.new(1, -10, 0, 30)
        row.BackgroundColor3 = C.bg3
        row.BorderSizePixel = 0
        row.LayoutOrder = i
        row.Parent = listFrame
        corner(row, 5)
        rowFrames[i] = row

        local accent = Instance.new("Frame")
        accent.Name = "Accent"
        accent.Size = UDim2.new(0, 3, 1, -6)
        accent.Position = UDim2.new(0, 3, 0, 3)
        accent.BackgroundColor3 = C.bg3
        accent.BorderSizePixel = 0
        accent.Parent = row
        corner(accent, UDim.new(1, 0))

        local numBadge = Instance.new("TextLabel")
        numBadge.Size = UDim2.new(0, 18, 0, 18)
        numBadge.Position = UDim2.new(0, 10, 0.5, -9)
        numBadge.BackgroundColor3 = C.bg
        numBadge.Text = tostring(i)
        numBadge.TextColor3 = C.text
        numBadge.Font = Enum.Font.GothamBold
        numBadge.TextSize = 10
        numBadge.BorderSizePixel = 0
        numBadge.Parent = row
        corner(numBadge, UDim.new(1, 0))

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -80, 1, 0)
        lbl.Position = UDim2.new(0, 34, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.format("(%.0f, %.0f, %.0f)", pos.X, pos.Y, pos.Z)
        lbl.TextColor3 = C.text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 22, 0, 22)
        del.Position = UDim2.new(1, -26, 0.5, -11)
        del.BackgroundColor3 = C.bg
        del.Text = "✕"
        del.TextColor3 = C.red
        del.Font = Enum.Font.GothamBold
        del.TextSize = 11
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
    table.clear(waypoints)
    refreshList()
end)

-- ===== MÔ PHỎNG JOYSTICK: Humanoid:Move liên tục =====
local function joystickMoveTo(humanoid, hrp, targetPos)
    if not humanoid or humanoid.Health <= 0 then return end

    local startTime = os.clock()
    local dist0 = (targetPos - hrp.Position).Magnitude
    -- Timeout dự phòng (không giới hạn cứng để vẫn đi được đường dài)
    local timeout = (dist0 / math.max(humanoid.WalkSpeed, 1)) + 15

    local lastPos = hrp.Position
    local stuckTime = 0

    while isRunning do
        if not hrp or not hrp.Parent then break end
        if humanoid.Health <= 0 then break end

        -- Vector hướng tới target (bỏ trục Y để không bay)
        local delta = targetPos - hrp.Position
        local flat = Vector3.new(delta.X, 0, delta.Z)

        -- Đã tới đích?
        if flat.Magnitude < 2 then break end
        -- Quá thời gian? Thoát để khỏi kẹt vĩnh viễn
        if os.clock() - startTime > timeout then break end

        -- ⭐ ĐÂY LÀ PHẦN JOYSTICK: kéo "cần điều khiển" theo hướng flat
        humanoid:Move(flat.Unit, false)

        -- Nếu hướng khác biệt lớn so với hướng hiện tại → jump (kẹt vật cản)
        if (hrp.Position - lastPos).Magnitude < 0.2 then
            stuckTime = stuckTime + 0.05
            if stuckTime > 0.7 then
                humanoid.Jump = true
                stuckTime = 0
            end
        else
            stuckTime = 0
        end
        lastPos = hrp.Position

        task.wait(0.05)  -- cập nhật 20 lần/giây (đủ mượt để giống joystick)
    end

    -- Nhả joystick về giữa (dừng)
    if humanoid then
        humanoid:Move(Vector3.zero, false)
    end
end

local function stopRun()
    isRunning = false
    startBtn.Text = "▶  Bắt đầu"
    startBtn.BackgroundColor3 = C.green
    statusDot.BackgroundColor3 = C.textDim
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:Move(Vector3.zero, false)
        end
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

-- ===== KÉO CỬA SỔ =====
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
        main.Size = UDim2.new(0, math.max(220, startSize.X + d.X), 0, math.max(300, startSize.Y + d.Y))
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
print("[Waypoint Walker v4] Loaded ✓ — Joystick simulation mode")
