--[[ Waypoint Walker - Delta Executor
     Lưu tọa độ -> tự động tween tuần tự qua các điểm đã lưu
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local env = getgenv and getgenv() or _G

-- ===== STATE =====
local waypoints = {}      -- danh sách Vector3
local isRunning = false   -- trạng thái chạy
local moveSpeed = 30      -- studs / giây
local currentTween = nil

-- Dọn GUI cũ nếu chạy lại script
if env.WaypointWalkerGui then
    pcall(function() env.WaypointWalkerGui:Destroy() end)
end

-- ===== TẠO GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "WaypointWalkerGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui")) or player:WaitForChild("PlayerGui")
env.WaypointWalkerGui = gui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 430)
main.Position = UDim2.new(0, 20, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- Title bar (kéo được)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
titleBar.BorderSizePixel = 0
titleBar.Parent = main
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🎯 Waypoint Walker"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

-- Kéo GUI
local dragging, dragInput, dragStart, startPos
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
titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- Nút Lưu tọa độ
local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(1, -20, 0, 36)
saveBtn.Position = UDim2.new(0, 10, 0, 42)
saveBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 210)
saveBtn.Text = "📍 Lưu tọa độ hiện tại"
saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveBtn.Font = Enum.Font.GothamMedium
saveBtn.TextSize = 13
saveBtn.BorderSizePixel = 0
saveBtn.Parent = main
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

-- Danh sách waypoint
local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -20, 0, 190)
listFrame.Position = UDim2.new(0, 10, 0, 86)
listFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 6
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = main
Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 6)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listFrame

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 4)
listPad.PaddingLeft = UDim.new(0, 4)
listPad.PaddingRight = UDim.new(0, 4)
listPad.Parent = listFrame

-- Speed
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -20, 0, 20)
speedLabel.Position = UDim2.new(0, 10, 0, 284)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Tốc độ: 30 studs/s"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 12
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = main

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1, -20, 0, 30)
speedBox.Position = UDim2.new(0, 10, 0, 308)
speedBox.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
speedBox.Text = "30"
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.Gotham
speedBox.TextSize = 13
speedBox.BorderSizePixel = 0
speedBox.ClearTextOnFocus = false
speedBox.Parent = main
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 6)

speedBox.FocusLost:Connect(function()
    local n = tonumber(speedBox.Text)
    if n and n > 0 then
        moveSpeed = n
        speedLabel.Text = "Tốc độ: " .. n .. " studs/s"
    else
        speedBox.Text = tostring(moveSpeed)
    end
end)

-- Nút Bắt đầu / Dừng
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(1, -20, 0, 40)
startBtn.Position = UDim2.new(0, 10, 0, 346)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
startBtn.Text = "▶ Bắt đầu"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 14
startBtn.BorderSizePixel = 0
startBtn.Parent = main
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

-- Nút Xóa tất cả
local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(1, -20, 0, 30)
clearBtn.Position = UDim2.new(0, 10, 0, 392)
clearBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
clearBtn.Text = "🗑 Xóa tất cả"
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.Font = Enum.Font.GothamMedium
clearBtn.TextSize = 12
clearBtn.BorderSizePixel = 0
clearBtn.Parent = main
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 6)

-- ===== LOGIC =====
local function refreshList()
    for _, child in ipairs(listFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for i, pos in ipairs(waypoints) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 28)
        row.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
        row.BorderSizePixel = 0
        row.LayoutOrder = i
        row.Parent = listFrame
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -70, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.format("%d. (%.0f, %.0f, %.0f)", i, pos.X, pos.Y, pos.Z)
        lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 30, 0, 22)
        del.Position = UDim2.new(1, -36, 0, 3)
        del.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
        del.Text = "X"
        del.TextColor3 = Color3.fromRGB(255, 255, 255)
        del.Font = Enum.Font.GothamBold
        del.TextSize = 12
        del.BorderSizePixel = 0
        del.Parent = row
        Instance.new("UICorner", del).CornerRadius = UDim.new(0, 4)

        del.MouseButton1Click:Connect(function()
            table.remove(waypoints, i)
            refreshList()
        end)
    end
end

saveBtn.MouseButton1Click:Connect(function()
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        table.insert(waypoints, char.HumanoidRootPart.Position)
        refreshList()
    end
end)

clearBtn.MouseButton1Click:Connect(function()
    if isRunning then return end
    waypoints = {}
    refreshList()
end)

-- Tween tới 1 tọa độ
local function tweenToPosition(hrp, targetPos)
    local startPos = hrp.Position
    local dist = (targetPos - startPos).Magnitude
    if dist < 0.5 then return end

    local duration = dist / moveSpeed
    local wasAnchored = hrp.Anchored

    -- Anchor để tween ổn định, không bị trọng lực kéo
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

-- Vòng lặp chạy
local function runLoop()
    task.spawn(function()
        while isRunning do
            for _, pos in ipairs(waypoints) do
                if not isRunning then break end
                local char = player.Character
                if not char then break end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then break end
                pcall(tweenToPosition, hrp, pos)
                task.wait(0.05)
            end
        end
    end)
end

startBtn.MouseButton1Click:Connect(function()
    if not isRunning then
        if #waypoints == 0 then
            startBtn.Text = "⚠ Chưa có tọa độ!"
            task.wait(1.2)
            if not isRunning then startBtn.Text = "▶ Bắt đầu" end
            return
        end
        isRunning = true
        startBtn.Text = "⏸ Dừng"
        startBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
        runLoop()
    else
        isRunning = false
        startBtn.Text = "▶ Bắt đầu"
        startBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.Anchored = false end
        end
    end
end)

print("[Waypoint Walker] Đã tải. Lưu tọa độ → bấm Bắt đầu.")
