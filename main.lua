
-- Berry Avenue Pink Outfit Inspector
-- Includes:
-- Player list, preview, item IDs, creator names
-- Save Outfit, Equip, Equip All, Remove Everything
-- Local-only appearance changes

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local InsertService = game:GetService("InsertService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local savedOutfits = getgenv().BerryAvenueSavedOutfits or {}
getgenv().BerryAvenueSavedOutfits = savedOutfits

local oldGui = PlayerGui:FindFirstChild("OutfitManagerGUI")
if oldGui then oldGui:Destroy() end

local pink = Color3.fromRGB(255, 225, 235)
local lightPink = Color3.fromRGB(255, 205, 220)
local buttonPink = Color3.fromRGB(255, 180, 200)
local darkPink = Color3.fromRGB(110, 60, 75)

local function round(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
end

local function makeButton(parent, text, size, position)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = buttonPink
    b.TextColor3 = darkPink
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.Parent = parent
    round(b, 6)
    return b
end

local gui = Instance.new("ScreenGui")
gui.Name = "OutfitManagerGUI"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 460, 0, 380)
main.Position = UDim2.new(0.5, -230, 0.5, -190)
main.BackgroundColor3 = pink
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
round(main, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundColor3 = lightPink
title.TextColor3 = darkPink
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.Text = "✨ Berry Avenue Outfit Inspector ✨"
title.Parent = main
round(title, 12)

local minimize = makeButton(main, "-", UDim2.new(0, 30, 0, 26), UDim2.new(1, -34, 0, 5))

local restore = makeButton(gui, "🎀", UDim2.new(0, 45, 0, 45), UDim2.new(0, 20, 0, 20))
restore.TextSize = 20
restore.Visible = false
restore.Active = true
restore.Draggable = true
round(restore, 22)

local refresh = makeButton(main, "🔄 Refresh Players", UDim2.new(0, 150, 0, 22), UDim2.new(0, 10, 0, 42))

local playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(0, 150, 0, 302)
playerList.Position = UDim2.new(0, 10, 0, 68)
playerList.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.Parent = main
round(playerList, 8)

local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0, 4)
playerLayout.Parent = playerList

local savedToggle = makeButton(main, "📂 View Saved Outfits", UDim2.new(0, 280, 0, 22), UDim2.new(0, 170, 0, 42))

local viewport = Instance.new("ViewportFrame")
viewport.Size = UDim2.new(0, 280, 0, 90)
viewport.Position = UDim2.new(0, 170, 0, 68)
viewport.BackgroundColor3 = Color3.fromRGB(255, 235, 242)
viewport.BorderSizePixel = 0
viewport.Parent = main
round(viewport, 8)

local details = Instance.new("ScrollingFrame")
details.Size = UDim2.new(0, 280, 0, 175)
details.Position = UDim2.new(0, 170, 0, 162)
details.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
details.BorderSizePixel = 0
details.ScrollBarThickness = 4
details.Parent = main
round(details, 8)

local detailsLayout = Instance.new("UIListLayout")
detailsLayout.Padding = UDim.new(0, 4)
detailsLayout.Parent = details

local saveButton = makeButton(main, "💖 Save Outfit", UDim2.new(0, 136, 0, 28), UDim2.new(0, 170, 0, 342))
local removeButton = makeButton(main, "🧹 Remove Everything", UDim2.new(0, 138, 0, 28), UDim2.new(0, 312, 0, 342))

local selectedPlayer
local selectedItems = {}
local savedMenu = false

local function clearDetails()
    for _, child in ipairs(details:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function clearViewport()
    for _, child in ipairs(viewport:GetChildren()) do
        if child:IsA("WorldModel") or child:IsA("Camera") then
            child:Destroy()
        end
    end
end

local function previewPlayer(player)
    clearViewport()

    if not player or not player.Character then return end

    local character = player.Character
    local previous = character.Archivable
    character.Archivable = true
    local clone = character:Clone()
    character.Archivable = previous

    if not clone then return end

    local world = Instance.new("WorldModel")
    world.Parent = viewport
    clone.Parent = world
    clone:PivotTo(CFrame.new(0, 0, 0))

    local camera = Instance.new("Camera")
    camera.CFrame = CFrame.lookAt(Vector3.new(0, 2, 8), Vector3.new(0, 2, 0))
    camera.Parent = viewport
    viewport.CurrentCamera = camera
end

local function getItems(player)
    local items = {}
    if not player or not player.Character then return items end

    local character = player.Character

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") then
            local id = child:GetAttribute("AssetId") or child:GetAttribute("Id")
            local handle = child:FindFirstChild("Handle")

            if not id and handle then
                for _, mesh in ipairs(handle:GetChildren()) do
                    if mesh:IsA("SpecialMesh") then
                        id = tonumber(tostring(mesh.MeshId):match("%d+"))
                        break
                    end
                end
            end

            table.insert(items, {
                Name = child.Name,
                ID = tonumber(id) or "Unknown",
                Type = "Accessory",
                Object = child:Clone()
            })

        elseif child:IsA("Shirt") then
            table.insert(items, {
                Name = "Shirt",
                ID = tonumber(child.ShirtTemplate:match("%d+")) or "Unknown",
                Type = "Shirt",
                Object = child:Clone()
            })

        elseif child:IsA("Pants") then
            table.insert(items, {
                Name = "Pants",
                ID = tonumber(child.PantsTemplate:match("%d+")) or "Unknown",
                Type = "Pants",
                Object = child:Clone()
            })
        end
    end

    return items
end

local function applyLocalItem(item)
    local character = LocalPlayer.Character
    if not character or not item then return false end

    if item.Type == "Accessory" and item.Object then
        local clone = item.Object:Clone()
        clone.Parent = character
        return true
    end

    if item.Type == "Shirt" or item.Type == "Pants" then
        local clone = item.Object and item.Object:Clone()
        if clone then
            local existing = character:FindFirstChildOfClass(item.Type)
            if existing then existing:Destroy() end
            clone.Parent = character
            return true
        end
    end

    return false
end

local function removeEverythingLocal()
    local character = LocalPlayer.Character
    if not character then return end

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") then
            child:Destroy()
        end
    end
end

local function displayItems(items)
    clearDetails()
    selectedItems = items

    for _, item in ipairs(items) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 48)
        row.BackgroundColor3 = Color3.fromRGB(255, 220, 230)
        row.Parent = details
        round(row, 6)

        local name = Instance.new("TextLabel")
        name.Size = UDim2.new(0, 135, 0, 15)
        name.Position = UDim2.new(0, 6, 0, 3)
        name.BackgroundTransparency = 1
        name.TextColor3 = darkPink
        name.TextSize = 9
        name.Font = Enum.Font.GothamBold
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.TextTruncate = Enum.TextTruncate.AtEnd
        name.Text = item.Name
        name.Parent = row

        local id = Instance.new("TextLabel")
        id.Size = UDim2.new(0, 135, 0, 12)
        id.Position = UDim2.new(0, 6, 0, 20)
        id.BackgroundTransparency = 1
        id.TextColor3 = darkPink
        id.TextSize = 8
        id.Font = Enum.Font.Gotham
        id.TextXAlignment = Enum.TextXAlignment.Left
        id.Text = "ID: " .. tostring(item.ID)
        id.Parent = row

        local creator = Instance.new("TextLabel")
        creator.Size = UDim2.new(0, 135, 0, 12)
        creator.Position = UDim2.new(0, 6, 0, 33)
        creator.BackgroundTransparency = 1
        creator.TextColor3 = darkPink
        creator.TextSize = 8
        creator.Font = Enum.Font.Gotham
        creator.TextXAlignment = Enum.TextXAlignment.Left
        creator.Text = "Creator: Loading..."
        creator.Parent = row

        if tonumber(item.ID) then
            task.spawn(function()
                local ok, info = pcall(function()
                    return MarketplaceService:GetProductInfo(tonumber(item.ID))
                end)
                if ok and info and info.Creator and creator.Parent then
                    creator.Text = "Creator: " .. info.Creator.Name
                elseif creator.Parent then
                    creator.Text = "Creator: Unknown"
                end
            end)
        else
            creator.Text = "Creator: Unknown"
        end

        local equip = makeButton(row, "Equip", UDim2.new(0, 54, 0, 26), UDim2.new(1, -60, 0.5, -13))
        equip.MouseButton1Click:Connect(function()
            local ok = applyLocalItem(item)
            equip.Text = ok and "Equipped" or "Unavailable"
            task.delay(1.3, function()
                if equip.Parent then equip.Text = "Equip" end
            end)
        end)
    end

    details.CanvasSize = UDim2.new(0, 0, 0, #items * 52)
end

local function displaySaved()
    clearDetails()

    for index, outfit in ipairs(savedOutfits) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 42)
        row.BackgroundColor3 = Color3.fromRGB(255, 220, 230)
        row.Parent = details
        round(row, 6)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 110, 1, 0)
        label.Position = UDim2.new(0, 5, 0, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = darkPink
        label.TextSize = 9
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Text = outfit.Title or ("Outfit " .. index)
        label.Parent = row

        local equipAll = makeButton(row, "Equip All", UDim2.new(0, 65, 0, 25), UDim2.new(1, -135, 0.5, -12))
        equipAll.MouseButton1Click:Connect(function()
            local count = 0
            for _, item in ipairs(outfit.Items) do
                if applyLocalItem(item) then count += 1 end
            end
            equipAll.Text = count .. " Added"
            task.delay(1.5, function()
                if equipAll.Parent then equipAll.Text = "Equip All" end
            end)
        end)

        local delete = makeButton(row, "Delete", UDim2.new(0, 55, 0, 25), UDim2.new(1, -62, 0.5, -12))
        delete.MouseButton1Click:Connect(function()
            table.remove(savedOutfits, index)
            displaySaved()
        end)
    end

    details.CanvasSize = UDim2.new(0, 0, 0, #savedOutfits * 46)
end

local function refreshPlayers()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local b = makeButton(playerList, player.Name, UDim2.new(1, -6, 0, 30), UDim2.new())
            b.MouseButton1Click:Connect(function()
                selectedPlayer = player
                savedMenu = false
                savedToggle.Text = "📂 View Saved Outfits"
                previewPlayer(player)
                displayItems(getItems(player))
            end)
        end
    end

    playerList.CanvasSize = UDim2.new(0, 0, 0, #Players:GetPlayers() * 34)
end

refresh.MouseButton1Click:Connect(refreshPlayers)

savedToggle.MouseButton1Click:Connect(function()
    savedMenu = not savedMenu

    if savedMenu then
        savedToggle.Text = "🔍 Back to Inspector"
        displaySaved()
    else
        savedToggle.Text = "📂 View Saved Outfits"
        if selectedPlayer then
            displayItems(getItems(selectedPlayer))
        else
            clearDetails()
        end
    end
end)

saveButton.MouseButton1Click:Connect(function()
    if #selectedItems == 0 then
        saveButton.Text = "Select a player!"
        task.delay(1.3, function()
            if saveButton.Parent then saveButton.Text = "💖 Save Outfit" end
        end)
        return
    end

    local items = {}

    for _, item in ipairs(selectedItems) do
        table.insert(items, {
            Name = item.Name,
            ID = item.ID,
            Type = item.Type,
            Object = item.Object and item.Object:Clone()
        })
    end

    table.insert(savedOutfits, {
        Title = selectedPlayer and (selectedPlayer.Name .. "'s Outfit") or "Saved Outfit",
        Items = items
    })

    saveButton.Text = "Saved! 💖"
    task.delay(1.3, function()
        if saveButton.Parent then saveButton.Text = "💖 Save Outfit" end
    end)
end)

removeButton.MouseButton1Click:Connect(function()
    removeEverythingLocal()
    removeButton.Text = "Removed locally"
    task.delay(1.3, function()
        if removeButton.Parent then removeButton.Text = "🧹 Remove Everything" end
    end)
end)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    restore.Visible = true
    restore.Position = main.Position
end)

restore.MouseButton1Click:Connect(function()
    main.Visible = true
    restore.Visible = false
end)

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

refreshPlayers()
