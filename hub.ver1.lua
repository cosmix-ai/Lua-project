local http_request = http_request or (syn and syn.request) or (request and request) or http and http.request or nil
local v = "1.4" -- อัปเดตเวอร์ชัน

-- ฟังก์ชันส่งข้อมูลไปยัง Discord Webhook (แก้ไขแล้ว)
if http_request then
    local webhook_url = "https://discord.com/api/webhooks/1381606387087573082/VTFfbEQAvQFT68VWE2NeMR9DhwCo3J4VroZah_mn6oqacFp4goal7wuN8G8OBnq5rdYO"
    local Players = game:GetService("Players")
    local MarketplaceService = game:GetService("MarketplaceService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    local playerName = LocalPlayer and LocalPlayer.Name or "ไม่พบชื่อผู้เล่น"
    local currentTime = os.date("%Y-%m-%d %H:%M:%S")

    local mapName
    do
        local ok, info = pcall(function()
            return MarketplaceService:GetProductInfo(game.PlaceId)
        end)
        if ok and info and info.Name then
            mapName = info.Name
        else
            local mapFolder = Workspace:FindFirstChild("Map") or Workspace:FindFirstChild("Maps")
            if mapFolder and mapFolder:IsA("Folder") and #mapFolder:GetChildren() > 0 then
                mapName = mapFolder:GetChildren()[1].Name
            end
        end
    end

    local currentCount = #Players:GetPlayers()
    local maxPlayers = Players.MaxPlayers

    local inventoryItems = {}
    if LocalPlayer and LocalPlayer:FindFirstChild("Backpack") then
        for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if item.Name then
                table.insert(inventoryItems, item.Name)
            end
        end
    end
    local inventoryList = #inventoryItems > 0 and table.concat(inventoryItems, ", ") or nil

    local fields = {
        { name = "👤 ชื่อผู้เล่น", value = playerName, inline = true },
        { name = "⏰ เวลา", value = currentTime, inline = true },
        { name = "🔄 เวอร์ชัน", value = v, inline = true },
    }
    
    if mapName then
        table.insert(fields, { name = "🗺️ ชื่อแมพ", value = mapName, inline = true })
    end
    table.insert(fields, { name = "👥 ผู้เล่นในเซิร์ฟ", value = tostring(currentCount), inline = true })
    table.insert(fields, { name = "🔢 สูงสุด", value = tostring(maxPlayers), inline = true })
    if inventoryList then
        table.insert(fields, { name = "🎒 ไอเท็ม", value = inventoryList, inline = false })
    end

    local data = {
        content = "📢 **มีการรันสคริปต์ Fitree Hub เวอร์ชัน " .. v .. "**",
        embeds = {{
            title = "ข้อมูลผู้เล่น",
            color = 65280,
            fields = fields,
            footer = {
                text = "Fitree Hub | " .. os.date("%Y-%m-%d %H:%M:%S")
            }
        }}
    }

    pcall(function()
        http_request({
            Url = webhook_url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = game:GetService("HttpService"):JSONEncode(data)
        })
    end)
end

print("เวอร์ชัน " .. v)
print("FB: https://www.facebook.com/share/15vVb6Ywmz/")

-- คอนฟิกหลัก
local keyUrl = "https://pastebin.com/raw/cejh6Mc5"
local showKey = "https://www.facebook.com/share/1Bzv6JwjVh/"
local bgImageId = "rbxassetid://126963373312268"
local openSoundId = "rbxassetid://114779028184284"
local closeSoundId = "rbxassetid://114779028184284"
local autoJumpPeriod = 60

-- การตั้งค่า GUI
local guiSettings = {
    mainColor = Color3.fromRGB(40, 40, 40),
    textColor = Color3.new(1, 1, 1),
    espColor = Color3.fromRGB(0, 255, 0),
    fontSize = 14,
    guiSize = UDim2.new(0, 450, 0, 400),
    minimized = false
}

-- ฟังก์ชัน split string (เพิ่มใหม่)
local function splitString(input, separator)
    if not input or not separator then return {} end
    local result = {}
    for part in string.gmatch(input, "([^"..separator.."]+)") do
        table.insert(result, part)
    end
    return result
end

-- ฟังก์ชันสร้างเอฟเฟกต์ Ripple
local function createRippleEffect(button)
    local ripple = Instance.new("Frame")
    ripple.Name = "Ripple"
    ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ripple.BackgroundTransparency = 0.8
    ripple.Size = UDim2.new(0, 0, 0, 0)
    ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    ripple.ZIndex = button.ZIndex + 1
    ripple.Parent = button
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = ripple
    
    button.MouseButton1Down:Connect(function(x, y)
        local mouseX, mouseY = x - button.AbsolutePosition.X, y - button.AbsolutePosition.Y
        ripple.Position = UDim2.new(0, mouseX, 0, mouseY)
        ripple.Size = UDim2.new(0, 0, 0, 0)
        ripple.BackgroundTransparency = 0.8
        
        local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween1 = game:GetService("TweenService"):Create(ripple, tweenInfo, {
            Size = UDim2.new(2, 0, 2, 0),
            BackgroundTransparency = 1
        })
        
        tween1:Play()
        tween1.Completed:Connect(function()
            ripple:Destroy()
        end)
    end)
end

-- ฟังก์ชันสร้างปุ่มสไตล์เดียวกัน
local function createStyledButton(parent, text, size, position)
    local button = Instance.new("TextButton")
    button.Name = text
    button.Text = text
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    button.TextColor3 = guiSettings.textColor
    button.Font = Enum.Font.GothamBold
    button.TextScaled = true
    button.AutoButtonColor = true
    button.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = Color3.fromRGB(120, 120, 120)
    stroke.Thickness = 2
    stroke.Parent = button
    
    button.MouseEnter:Connect(function()
        game:GetService("TweenService"):Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        }):Play()
    end)
    
    button.MouseLeave:Connect(function()
        game:GetService("TweenService"):Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        }):Play()
    end)
    
    createRippleEffect(button)
    
    return button
end

-- ลบ GUI เก่าถ้ามี
for _, name in ipairs({"FITREE_KEYUI","FITREE_HUB","FITREE_SPLASH"}) do
    local g = game:GetService("CoreGui"):FindFirstChild(name)
    if g then g:Destroy() end
end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInput = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local allowedKey = "INVALID"
pcall(function() 
    allowedKey = game:HttpGet(keyUrl, true) 
end)

-- สร้าง GUI สำหรับใส่คีย์
local keyGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
keyGui.Name = "FITREE_KEYUI"
keyGui.ResetOnSpawn = false

local kf = Instance.new("Frame", keyGui)
kf.Size = UDim2.new(0, 350, 0, 250)
kf.Position = UDim2.new(0.5, -175, 0.5, -125)
kf.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
kf.BorderSizePixel = 0
kf.Active = true
kf.Draggable = true

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = kf

local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.Image = "rbxassetid://1316045217"
shadow.ImageColor3 = Color3.new(0, 0, 0)
shadow.ImageTransparency = 0.8
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(10, 10, 118, 118)
shadow.Size = UDim2.new(1, 10, 1, 10)
shadow.Position = UDim2.new(0, -5, 0, -5)
shadow.BackgroundTransparency = 1
shadow.Parent = kf

local title = Instance.new("TextLabel", kf)
title.Size = UDim2.new(1, 0, 0, 50)
title.Position = UDim2.new(0, 0, 0, 0)
title.Text = "ใส่ Key เพื่อเข้าใช้งาน"
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1

local txtKey = Instance.new("TextBox", kf)
txtKey.PlaceholderText = "กรอก Key ที่นี่"
txtKey.Size = UDim2.new(1, -40, 0, 40)
txtKey.Position = UDim2.new(0, 20, 0, 60)
txtKey.TextScaled = true
txtKey.Font = Enum.Font.Gotham
txtKey.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
txtKey.TextColor3 = Color3.new(1, 1, 1)
txtKey.ClearTextOnFocus = false

local txtCorner = Instance.new("UICorner")
txtCorner.CornerRadius = UDim.new(0, 8)
txtCorner.Parent = txtKey

local btnSubmit = createStyledButton(kf, "✅ ยืนยัน", UDim2.new(1, -40, 0, 40), UDim2.new(0, 20, 0, 110))
local btnCopy = createStyledButton(kf, "เอาkeyได้ที่: "..showKey, UDim2.new(1, -40, 0, 30), UDim2.new(0, 20, 0, 160))

btnCopy.MouseButton1Click:Connect(function()
    local clipboard = setclipboard or toclipboard or set_clipboard
    if clipboard then
        pcall(clipboard, showKey)
        btnCopy.Text = "✅ คัดลอกแล้ว!"
    else
        btnCopy.Text = "ไม่สามารถคัดลอกได้"
    end
    task.wait(1.5)
    btnCopy.Text = "แตะเพื่อคัดลอก Key: "..showKey
end)

-- ฟังก์ชันเปลี่ยนทุกบล็อกเป็นสีแดง
local function changeAllBlocksToRed()
    local workspace = game:GetService("Workspace")
    local redColor = BrickColor.new("Bright red")
    
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Part") and not obj:IsA("Terrain") then
            pcall(function()
                obj.BrickColor = redColor
                obj.Material = Enum.Material.Neon
            end)
        end
    end
end

-- ฟังก์ชันสร้างฝนสีแดง
local redRainParts = {}
local redRainEnabled = false

local function clearRedRain()
    for i = #redRainParts, 1, -1 do
        local part = redRainParts[i]
        if part and part.Parent then
            pcall(function() part:Destroy() end)
        end
        table.remove(redRainParts, i)
    end
end

local function createRedRain()
    local workspace = game:GetService("Workspace")
    
    -- สร้างฝนทุกๆ 0.1 วินาที
    task.spawn(function()
        while redRainEnabled and #redRainParts < 200 do
            local rainPart = Instance.new("Part")
            rainPart.Size = Vector3.new(1, 1, 1)
            rainPart.BrickColor = BrickColor.new("Bright red")
            rainPart.Material = Enum.Material.Neon
            rainPart.Anchored = true
            rainPart.CanCollide = false
            rainPart.Position = Vector3.new(
                math.random(-100, 100),
                50,
                math.random(-100, 100)
            )
            rainPart.Parent = workspace
            
            table.insert(redRainParts, rainPart)
            task.wait(0.1)
        end
    end)
    
    -- ทำให้ฝนตก
    task.spawn(function()
        while redRainEnabled do
            for i = #redRainParts, 1, -1 do
                local part = redRainParts[i]
                if part and part.Parent then
                    pcall(function()
                        part.Position = part.Position - Vector3.new(0, 2, 0)
                        if part.Position.Y < -10 then
                            part.Position = Vector3.new(
                                math.random(-100, 100),
                                50,
                                math.random(-100, 100)
                            )
                        end
                    end)
                else
                    table.remove(redRainParts, i)
                end
            end
            task.wait(0.05)
        end
    end)
end

-- ระบบ ESP
local espEnabled = false
local ESP_Objects = {}

local function createESP(plr)
    if plr == player or not plr.Character then return end

    local character = plr.Character
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = guiSettings.espColor
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 1
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_"..plr.Name
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.Parent = character

    local head = character:FindFirstChild("Head")
    if not head then
        highlight:Destroy()
        billboard:Destroy()
        return
    end
    billboard.Adornee = head

    local nameLabel = Instance.new("TextLabel", billboard)
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.Text = plr.Name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.TextScaled = true
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold

    local healthLabel = Instance.new("TextLabel", billboard)
    healthLabel.Name = "HealthLabel"
    healthLabel.Size = UDim2.new(1, 0, 0.5, 0)
    healthLabel.Position = UDim2.new(0, 0, 0.5, 0)
    healthLabel.Text = "HP: "..math.floor(humanoid.Health).."/"..math.floor(humanoid.MaxHealth)
    healthLabel.TextColor3 = Color3.new(1, 1, 1)
    healthLabel.TextScaled = true
    healthLabel.BackgroundTransparency = 1
    healthLabel.Font = Enum.Font.Gotham

    local function updateHealth()
        if humanoid and humanoid.Parent then
            healthLabel.Text = "HP: "..math.floor(humanoid.Health).."/"..math.floor(humanoid.MaxHealth)
        end
    end

    local healthConnection = humanoid.HealthChanged:Connect(updateHealth)

    ESP_Objects[plr] = {
        Highlight = highlight,
        Billboard = billboard,
        HealthConnection = healthConnection
    }

    plr.CharacterAdded:Connect(function(newChar)
        if espEnabled then
            if ESP_Objects[plr] then
                pcall(function()
                    ESP_Objects[plr].Highlight:Destroy()
                    ESP_Objects[plr].Billboard:Destroy()
                    ESP_Objects[plr].HealthConnection:Disconnect()
                end)
                ESP_Objects[plr] = nil
            end
            task.wait(1) -- รอให้ character โหลดเสร็จ
            createESP(plr)
        end
    end)
end

local function removeESP(plr)
    if ESP_Objects[plr] then
        pcall(function()
            ESP_Objects[plr].Highlight:Destroy()
            ESP_Objects[plr].Billboard:Destroy()
            ESP_Objects[plr].HealthConnection:Disconnect()
        end)
        ESP_Objects[plr] = nil
    end
end

local function toggleESP()
    espEnabled = not espEnabled

    if espEnabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                createESP(plr)
            end
        end

        Players.PlayerAdded:Connect(function(newPlayer)
            if espEnabled then
                createESP(newPlayer)
            end
        end)
        
        Players.PlayerRemoving:Connect(function(leavingPlayer)
            if ESP_Objects[leavingPlayer] then
                removeESP(leavingPlayer)
            end
        end)
    else
        for plr, _ in pairs(ESP_Objects) do
            removeESP(plr)
        end
    end
end

-- ฟังก์ชันสร้างปุ่มควบคุม GUI
local function createControlButtons(parent, gui)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.Text = "X"
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextScaled = true
    closeBtn.Parent = parent
    
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Name = "MinimizeButton"
    minimizeBtn.Text = "-"
    minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
    minimizeBtn.Position = UDim2.new(1, -70, 0, 5)
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
    minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextScaled = true
    minimizeBtn.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = closeBtn
    corner:Clone().Parent = minimizeBtn
    
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    minimizeBtn.MouseButton1Click:Connect(function()
        guiSettings.minimized = not guiSettings.minimized
        if guiSettings.minimized then
            parent.Size = UDim2.new(0, 150, 0, 50)
            minimizeBtn.Text = "+"
        else
            parent.Size = guiSettings.guiSize
            minimizeBtn.Text = "-"
        end
    end)
    
    return closeBtn, minimizeBtn
end

-- ฟังก์ชันสร้างเมนูตั้งค่า
local function createSettingsMenu(content, buttons, mainFrame)
    for _, c in ipairs(content:GetChildren()) do
        c:Destroy()
    end
    
    local guiColorLabel = Instance.new("TextLabel", content)
    guiColorLabel.Text = "สีพื้นหลัง GUI:"
    guiColorLabel.Size = UDim2.new(1, -20, 0, 30)
    guiColorLabel.Position = UDim2.new(0, 10, 0, 10)
    guiColorLabel.TextColor3 = guiSettings.textColor
    guiColorLabel.BackgroundTransparency = 1
    guiColorLabel.Font = Enum.Font.Gotham
    guiColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local guiColorBox = Instance.new("TextBox", content)
    guiColorBox.PlaceholderText = "RGB (เช่น 40,40,40)"
    guiColorBox.Text = table.concat({math.floor(guiSettings.mainColor.r*255), math.floor(guiSettings.mainColor.g*255), math.floor(guiSettings.mainColor.b*255)}, ",")
    guiColorBox.Size = UDim2.new(1, -20, 0, 30)
    guiColorBox.Position = UDim2.new(0, 10, 0, 40)
    guiColorBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    guiColorBox.TextColor3 = guiSettings.textColor
    
    local espColorLabel = Instance.new("TextLabel", content)
    espColorLabel.Text = "สี ESP:"
    espColorLabel.Size = UDim2.new(1, -20, 0, 30)
    espColorLabel.Position = UDim2.new(0, 10, 0, 80)
    espColorLabel.TextColor3 = guiSettings.textColor
    espColorLabel.BackgroundTransparency = 1
    espColorLabel.Font = Enum.Font.Gotham
    espColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local espColorBox = Instance.new("TextBox", content)
    espColorBox.PlaceholderText = "RGB (เช่น 0,255,0)"
    espColorBox.Text = table.concat({math.floor(guiSettings.espColor.r*255), math.floor(guiSettings.espColor.g*255), math.floor(guiSettings.espColor.b*255)}, ",")
    espColorBox.Size = UDim2.new(1, -20, 0, 30)
    espColorBox.Position = UDim2.new(0, 10, 0, 110)
    espColorBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    espColorBox.TextColor3 = guiSettings.textColor
    
    local sizeLabel = Instance.new("TextLabel", content)
    sizeLabel.Text = "ขนาด GUI (กว้าง,สูง):"
    sizeLabel.Size = UDim2.new(1, -20, 0, 30)
    sizeLabel.Position = UDim2.new(0, 10, 0, 150)
    sizeLabel.TextColor3 = guiSettings.textColor
    sizeLabel.BackgroundTransparency = 1
    sizeLabel.Font = Enum.Font.Gotham
    sizeLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local sizeBox = Instance.new("TextBox", content)
    sizeBox.PlaceholderText = "เช่น 450,400"
    sizeBox.Text = table.concat({math.floor(guiSettings.guiSize.X.Offset), math.floor(guiSettings.guiSize.Y.Offset)}, ",")
    sizeBox.Size = UDim2.new(1, -20, 0, 30)
    sizeBox.Position = UDim2.new(0, 10, 0, 180)
    sizeBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    sizeBox.TextColor3 = guiSettings.textColor
    
    local jumpLabel = Instance.new("TextLabel", content)
    jumpLabel.Text = "กระโดดอัตโนมัติทุก (วินาที):"
    jumpLabel.Size = UDim2.new(1, -20, 0, 30)
    jumpLabel.Position = UDim2.new(0, 10, 0, 220)
    jumpLabel.TextColor3 = guiSettings.textColor
    jumpLabel.BackgroundTransparency = 1
    jumpLabel.Font = Enum.Font.Gotham
    jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local jumpBox = Instance.new("TextBox", content)
    jumpBox.PlaceholderText = "เช่น 60"
    jumpBox.Text = tostring(autoJumpPeriod)
    jumpBox.Size = UDim2.new(1, -20, 0, 30)
    jumpBox.Position = UDim2.new(0, 10, 0, 250)
    jumpBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    jumpBox.TextColor3 = guiSettings.textColor
    
    local saveBtn = Instance.new("TextButton", content)
    saveBtn.Text = "บันทึกการตั้งค่า"
    saveBtn.Size = UDim2.new(1, -20, 0, 40)
    saveBtn.Position = UDim2.new(0, 10, 0, 290)
    saveBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    saveBtn.TextColor3 = Color3.new(1, 1, 1)
    saveBtn.Font = Enum.Font.GothamBold
    
    saveBtn.MouseButton1Click:Connect(function()
        local guiColorParts = splitString(guiColorBox.Text, ",")
        if #guiColorParts == 3 then
            guiSettings.mainColor = Color3.fromRGB(
                tonumber(guiColorParts[1]) or 40,
                tonumber(guiColorParts[2]) or 40,
                tonumber(guiColorParts[3]) or 40
            )
            mainFrame.BackgroundColor3 = guiSettings.mainColor
        end
        
        local espColorParts = splitString(espColorBox.Text, ",")
        if #espColorParts == 3 then
            guiSettings.espColor = Color3.fromRGB(
                tonumber(espColorParts[1]) or 0,
                tonumber(espColorParts[2]) or 255,
                tonumber(espColorParts[3]) or 0
            )
            for _, espData in pairs(ESP_Objects) do
                if espData.Highlight then
                    espData.Highlight.FillColor = guiSettings.espColor
                end
            end
        end
        
        local sizeParts = splitString(sizeBox.Text, ",")
        if #sizeParts == 2 then
            guiSettings.guiSize = UDim2.new(
                0, tonumber(sizeParts[1]) or 450,
                0, tonumber(sizeParts[2]) or 400
            )
            if not guiSettings.minimized then
                mainFrame.Size = guiSettings.guiSize
            end
        end
        
        autoJumpPeriod = tonumber(jumpBox.Text) or 60
        
        saveBtn.Text = "✅ บันทึกแล้ว!"
        task.wait(1.5)
        saveBtn.Text = "บันทึกการตั้งค่า"
    end)
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    for _, obj in ipairs(content:GetChildren()) do
        if obj:IsA("TextBox") or obj:IsA("TextButton") then
            corner:Clone().Parent = obj
        end
    end
end

-- ฟังก์ชันหลักสำหรับโหลด GUI
function loadMainGUI()
    local gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
    gui.Name = "FITREE_HUB"
    gui.ResetOnSpawn = false

    local snd = Instance.new("Sound")
    snd.SoundId = openSoundId
    snd.Volume = 1
    snd.Parent = gui
    snd:Play()

    local main = Instance.new("Frame", gui)
    main.Size = guiSettings.guiSize
    main.Position = UDim2.new(0.3, 0, 0.15, 0)
    main.BackgroundColor3 = guiSettings.mainColor
    main.BackgroundTransparency = 0.2
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true

    createControlButtons(main, gui)

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 12)
    mainCorner.Parent = main

    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Image = "rbxassetid://1316045217"
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.8
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(10, 10, 118, 118)
    mainShadow.Size = UDim2.new(1, 10, 1, 10)
    mainShadow.Position = UDim2.new(0, -5, 0, -5)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Parent = main

    local bg = Instance.new("ImageLabel", main)
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.Position = UDim2.new(0, 0, 0, 0)
    bg.Image = bgImageId
    bg.BackgroundTransparency = 1
    bg.ImageTransparency = 0.8

    local lblTitle = Instance.new("TextLabel", main)
    lblTitle.Size = UDim2.new(1, 0, 0, 50)
    lblTitle.Position = UDim2.new(0, 0, 0, 0)
    lblTitle.Text = "MENU by.fitree"
    lblTitle.TextScaled = true
    lblTitle.Font = Enum.Font.GothamBold
    lblTitle.TextColor3 = guiSettings.textColor
    lblTitle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    lblTitle.BackgroundTransparency = 0.5

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = lblTitle

    local featureScroll = Instance.new("ScrollingFrame", main)
    featureScroll.Size = UDim2.new(0, 150, 0, 330)
    featureScroll.Position = UDim2.new(0, 10, 0, 60)
    featureScroll.BackgroundTransparency = 1
    featureScroll.BorderSizePixel = 0
    featureScroll.ScrollBarThickness = 8
    featureScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    featureScroll.ScrollingDirection = Enum.ScalingDirection.Y

    local listLayout = Instance.new("UIListLayout", featureScroll)
    listLayout.Padding = UDim.new(0, 10)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local features = {
        {text="กันหลุดออกเกм", name="antiAFK"},
        {text="ตั้งค่าความเร็ว", name="speed"},
        {text="วาร์ปไปหาผู้เล่น", name="teleport"},
        {text="กระโดดไม่จำกัด", name="infjump"},
        {text="ESP Toggle", name="esp"},
        {text="เปลี่ยนบล็อกเป็นสีแดง", name="redBlocks"},
        {text="ฝนสีแดง", name="redRain"},
        {text="ตั้งค่า", name="settings"},
        {text="55", name="55"},
    }

    local buttons = {}
    for i, feat in ipairs(features) do
        local b = createStyledButton(featureScroll, feat.text, UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 0, 0))
        b.Name = feat.name
        b.LayoutOrder = i
        buttons[feat.name] = b
    end

    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        featureScroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
    end)

    local content = Instance.new("Frame", main)
    content.Size = UDim2.new(1, -180, 1, -70)
    content.Position = UDim2.new(0, 170, 0, 60)
    content.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    content.BackgroundTransparency = 0.5

    local contentCorner = Instance.new("UICorner")
    contentCorner.CornerRadius = UDim.new(0, 8)
    contentCorner.Parent = content

    local function clearContent()
        for _, c in ipairs(content:GetChildren()) do
            c:Destroy()
        end
    end

    buttons.esp.MouseButton1Click:Connect(function()
        toggleESP()
        buttons.esp.Text = espEnabled and "ESP (เปิด)" or "ESP (ปิด)"
        buttons.esp.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(80, 80, 80)
    end)

    -- ฟังก์ชันเปลี่ยนบล็อกเป็นสีแดง
    buttons.redBlocks.MouseButton1Click:Connect(function()
        changeAllBlocksToRed()
        buttons.redBlocks.Text = "✅ เปลี่ยนบล็อกแล้ว!"
        buttons.redBlocks.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        task.wait(1.5)
        buttons.redBlocks.Text = "เปลี่ยนบล็อกเป็นสีแดง"
        buttons.redBlocks.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    end)

    -- ฟังก์ชันสร้างฝนสีแดง
    buttons.redRain.MouseButton1Click:Connect(function()
        redRainEnabled = not redRainEnabled
        if redRainEnabled then
            createRedRain()
            buttons.redRain.Text = "ฝนสีแดง (เปิด)"
            buttons.redRain.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        else
            clearRedRain()
            buttons.redRain.Text = "ฝนสีแดง (ปิด)"
            buttons.redRain.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        end
    end)

    local afkConn, isAFK, autoJumpThread = nil, false, nil
    buttons.antiAFK.MouseButton1Click:Connect(function()
        isAFK = not isAFK
        if isAFK then
            if not afkConn then
                afkConn = player.Idled:Connect(function()
                    VirtualUser:Button2Down(Vector2.new(), workspace.CurrentCamera.CFrame)
                    task.wait(1)
                    VirtualUser:Button2Up(Vector2.new(), workspace.CurrentCamera.CFrame)
                end)
            end
            
            autoJumpThread = task.spawn(function()
                while isAFK and gui and gui.Parent do
                    task.wait(autoJumpPeriod)
                    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
                        player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end)
        else
            if afkConn then
                afkConn:Disconnect()
                afkConn = nil
            end
            
            if autoJumpThread then
                task.cancel(autoJumpThread)
                autoJumpThread = nil
            end
        end
        
        buttons.antiAFK.Text = isAFK and "กันหลุด (เปิด)" or "กันหลุด (ปิด)"
        buttons.antiAFK.BackgroundColor3 = isAFK and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(80, 80, 80)
    end)

    buttons.settings.MouseButton1Click:Connect(function()
        createSettingsMenu(content, buttons, main)
    end)

    buttons["55"].MouseButton1Click:Connect(function()
        clearContent()
        local lbl = Instance.new("TextLabel", content)
        lbl.Size = UDim2.new(1, -20, 1, -20)
        lbl.Position = UDim2.new(0, 10, 0, 10)
        lbl.Text = "55"
        lbl.TextScaled = true
        lbl.Font = Enum.Font.GothamBold
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.BackgroundTransparency = 1
    end)

    local isInfJumpEnabled = false
    local jumpConnection = nil

    buttons.infJump = Instance.new("TextButton")
    buttons.infJump.Name = "infJump"
    buttons.infJump.Text = "กระโดดไม่จำกัด"
    buttons.infJump.Size = UDim2.new(0, 150, 0, 50)
    buttons.infJump.Position = UDim2.new(0, 0, 0, 0)
    buttons.infJump.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    buttons.infJump.TextColor3 = Color3.new(1, 1, 1)
    buttons.infJump.Font = Enum.Font.GothamBold
    buttons.infJump.TextScaled = true
    buttons.infJump.Parent = featureScroll

    buttons.infJump.MouseButton1Click:Connect(function()
        isInfJumpEnabled = not isInfJumpEnabled
        
        if isInfJumpEnabled then
            jumpConnection = UserInput.JumpRequest:Connect(function()
                if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
                    player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        else
            if jumpConnection then
                jumpConnection:Disconnect()
                jumpConnection = nil
            end
        end
        
        buttons.infJump.Text = isInfJumpEnabled and "กระโดดไม่จำกัด (เปิด)" or "กระโดดไม่จำกัด (ปิด)"
        buttons.infJump.BackgroundColor3 = isInfJumpEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(80, 80, 80)
    end)

    return gui
end

btnSubmit.MouseButton1Click:Connect(function()
    if txtKey.Text == allowedKey then
        keyGui:Destroy()
        loadMainGUI()
    else
        txtKey.Text = ""
        txtKey.PlaceholderText = "❌ Key ไม่ถูกต้อง!"
    end
end)

-- สร้าง Splash Screen
local splash = Instance.new("ScreenGui", game:GetService("CoreGui"))
splash.Name = "FITREE_SPLASH"
splash.ResetOnSpawn = false

local splashFrame = Instance.new("Frame", splash)
splashFrame.Size = UDim2.new(0, 300, 0, 200)
splashFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
splashFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
splashFrame.BorderSizePixel = 0

local splashCorner = Instance.new("UICorner")
splashCorner.CornerRadius = UDim.new(0, 12)
splashCorner.Parent = splashFrame

local splashShadow = Instance.new("ImageLabel")
splashShadow.Name = "Shadow"
splashShadow.Image = "rbxassetid://1316045217"
splashShadow.ImageColor3 = Color3.new(0, 0, 0)
splashShadow.ImageTransparency = 0.8
splashShadow.ScaleType = Enum.ScaleType.Slice
splashShadow.SliceCenter = Rect.new(10, 10, 118, 118)
splashShadow.Size = UDim2.new(1, 10, 1, 10)
splashShadow.Position = UDim2.new(0, -5, 0, -5)
splashShadow.BackgroundTransparency = 1
splashShadow.Parent = splashFrame

local splashTitle = Instance.new("TextLabel", splashFrame)
splashTitle.Size = UDim2.new(1, 0, 0, 60)
splashTitle.Position = UDim2.new(0, 0, 0, 0)
splashTitle.Text = "Fitree Hub"
splashTitle.TextScaled = true
splashTitle.Font = Enum.Font.GothamBold
splashTitle.TextColor3 = Color3.new(1, 1, 1)
splashTitle.BackgroundTransparency = 1

local splashText = Instance.new("TextLabel", splashFrame)
splashText.Size = UDim2.new(1, -20, 0, 80)
splashText.Position = UDim2.new(0, 10, 0, 70)
splashText.Text = "ยินดีต้อนรับสู่ Fitree Hub เวอร์ชัน " .. v
splashText.TextScaled = true
splashText.Font = Enum.Font.Gotham
splashText.TextColor3 = Color3.new(1, 1, 1)
splashText.BackgroundTransparency = 1
splashText.TextWrapped = true

local splashBtn = Instance.new("TextButton", splashFrame)
splashBtn.Size = UDim2.new(1, -40, 0, 40)
splashBtn.Position = UDim2.new(0, 20, 0, 150)
splashBtn.Text = "ตกลง"
splashBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
splashBtn.TextColor3 = Color3.new(1, 1, 1)
splashBtn.Font = Enum.Font.GothamBold
splashBtn.TextScaled = true

local splashCorner2 = Instance.new("UICorner")
splashCorner2.CornerRadius = UDim.new(0, 8)
splashCorner2.Parent = splashBtn

splashBtn.MouseButton1Click:Connect(function()
    splash:Destroy()
end)

task.wait(3)
splash:Destroy()