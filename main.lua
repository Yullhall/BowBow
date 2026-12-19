
--[[
    Berry Avenue Outfit Inspector & Manager
    Original Pink GUI - Restored Layout
    Inspection and local preview version
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if getgenv and getgenv().BerryAvenueInspectorRunning then
    local old = PlayerGui:FindFirstChild("OutfitManagerGUI")
    if old then old:Destroy() end
end

if getgenv then
    getgenv().BerryAvenueInspectorRunning = true
    getgenv().BerryAvenueSavedOutfits =
        getgenv().BerryAvenueSavedOutfits or {}
end

local savedOutfits = getgenv and getgenv().BerryAvenueSavedOutfits or {}

local oldGui = PlayerGui:FindFirstChild("OutfitManagerGUI")
if oldGui then oldGui:Destroy() end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function makeButton(parent, text, size, position, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.fromRGB(110, 60, 75)
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.Parent = parent
    corner(b, 6)
    return b
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "OutfitManagerGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 460, 0, 380)
mainFrame.Position = UDim2.new(0.5, -230, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 225, 235)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
corner(mainFrame, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundColor3 = Color3.fromRGB(255, 205, 220)
title.TextColor3 = Color3.fromRGB(110, 60, 75)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.Text = "✨ Berry Avenue Outfit Inspector ✨"
title.Parent = mainFrame
corner(title, 12)

local minimizeButton = makeButton(
    mainFrame, "-", UDim2.new(0, 30, 0, 26),
    UDim2.new(1, -34, 0, 5),
    Color3.fromRGB(255, 170, 195)
)

local minButton = makeButton(
    screenGui, "🎀", UDim2.new(0, 45, 0, 45),
    UDim2.new(0, 20, 0, 20),
    Color3.fromRGB(255, 205, 220)
)
minButton.TextSize = 20
minButton.Visible = false
minButton.Active = true
minButton.Draggable = true
corner(minButton, 22)

local refreshButton = makeButton(
    mainFrame, "🔄 Refresh Players",
    UDim2.new(0, 150, 0, 22),
    UDim2.new(0, 10, 0, 42),
    Color3.fromRGB(255, 180, 200)
)

local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Size = UDim2.new(0, 150, 0, 302)
playerListFrame.Position = UDim2.new(0, 10, 0, 68)
playerListFrame.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
playerListFrame.BorderSizePixel = 0
playerListFrame.ScrollBarThickness = 4
playerListFrame.Parent = mainFrame
corner(playerListFrame, 8)

local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0, 4)
playerLayout.Parent = playerListFrame

local viewModeButton = makeButton(
    mainFrame,
    "📂 View Saved Outfits (" .. #savedOutfits .. ")",
    UDim2.new(0, 280, 0, 22),
    UDim2.new(0, 170, 0, 42),
    Color3.fromRGB(255, 180, 200)
)

local avatarViewport = Instance.new("ViewportFrame")
avatarViewport.Size = UDim2.new(0, 280, 0, 90)
avatarViewport.Position = UDim2.new(0, 170, 0, 68)
avatarViewport.BackgroundColor3 = Color3.fromRGB(255, 235, 242)
avatarViewport.BorderSizePixel = 0
avatarViewport.Parent = mainFrame
corner(avatarViewport, 8)

local previewStatusLabel = Instance.new("TextLabel")
previewStatusLabel.Size = UDim2.new(1, -10, 1, -10)
previewStatusLabel.Position = UDim2.new(0, 5, 0, 5)
previewStatusLabel.BackgroundTransparency = 1
previewStatusLabel.TextColor3 = Color3.fromRGB(140, 70, 90)
previewStatusLabel.TextSize = 11
previewStatusLabel.Font = Enum.Font.GothamMedium
previewStatusLabel.TextWrapped = true
previewStatusLabel.Text = "Select a player to preview"
previewStatusLabel.Parent = avatarViewport

local detailsFrame = Instance.new("ScrollingFrame")
detailsFrame.Size = UDim2.new(0, 280, 0, 175)
detailsFrame.Position = UDim2.new(0, 170, 0, 162)
detailsFrame.BackgroundColor3 = Color3.fromRGB(255, 240, 245)
detailsFrame.BorderSizePixel = 0
detailsFrame.ScrollBarThickness = 4
detailsFrame.Parent = mainFrame
corner(detailsFrame, 8)

local detailsLayout = Instance.new("UIListLayout")
detailsLayout.Padding = UDim.new(0, 4)
detailsLayout.Parent = detailsFrame

local saveButton = makeButton(
    mainFrame, "💖 Save Outfit",
    UDim2.new(0, 136, 0, 28),
    UDim2.new(0, 170, 0, 342),
    Color3.fromRGB(255, 150, 180)
)
saveButton.TextColor3 = Color3.new(1, 1, 1)

local unequipAllButton = makeButton(
    mainFrame, "🧹 Clear Local Items",
    UDim2.new(0, 138, 0, 28),
    UDim2.new(0, 312, 0, 342),
    Color3.fromRGB(230, 120, 150)
)
unequipAllButton.TextColor3 = Color3.new(1, 1, 1)

local selectedPlayerItems = {}
local currentSelectedPlayer = nil
local showingSavedOutfitsMenu = false

local function clearDetails()
    for _, child in ipairs(detailsFrame:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function extractAssetId(value)
    if type(value) == "number" and value > 0 then
        return value
    end

    if type(value) == "string" then
        local id = value:match("%d+")
        if id then return tonumber(id) end
    end

    return nil
end

local function getPlayerOutfit(player)
    local items = {}
    local character = player and player.Character

    if not character then return items end

    local bodyColors = character:FindFirstChildOfClass("BodyColors")
    if bodyColors then
        table.insert(items, {
            Name = "Skin Tone / Body Colors",
            ID = "SkinTone",
            Type = "BodyColors",
            Object = bodyColors:Clone(),
            IsUnknown = false
        })
    end

    for _, child in ipairs(character:GetDescendants()) do
        if child:IsA("Accessory") then
            local rawId = child:GetAttribute("AssetId")
                or child:GetAttribute("Id")

            local assetId = extractAssetId(rawId)

            if not assetId then
                local handle = child:FindFirstChild("Handle")
                if handle then
                    for _, mesh in ipairs(handle:GetChildren()) do
                        if mesh:IsA("SpecialMesh")
                            or mesh:IsA("MeshPart") then
                            assetId = extractAssetId(mesh.MeshId)
                            if assetId then break end
                        end
                    end
                end
            end

            table.insert(items, {
                Name = child.Name,
                ID = assetId or "ID Unknown",
                Type = "Accessory",
                AssetType = tostring(child.AccessoryType),
                Object = child:Clone(),
                IsUnknown = assetId == nil
            })

        elseif child:IsA("Shirt") then
            table.insert(items, {
                Name = child.Name,
                ID = extractAssetId(child.ShirtTemplate) or "ID Unknown",
                Type = "Shirt",
                Object = child:Clone(),
                IsUnknown = extractAssetId(child.ShirtTemplate) == nil
            })

        elseif child:IsA("Pants") then
            table.insert(items, {
                Name = child.Name,
                ID = extractAssetId(child.PantsTemplate) or "ID Unknown",
                Type = "Pants",
                Object = child:Clone(),
                IsUnknown = extractAssetId(child.PantsTemplate) == nil
            })
        end
    end

    if #items == 0 then
        table.insert(items, {
            Name = "No Inspectable Items",
            ID = "ID Unknown",
            Type = "None",
            IsUnknown = true
        })
    end

    return items
end

local function updateAvatarPreview(player)
    for _, child in ipairs(avatarViewport:GetChildren()) do
        if child:IsA("WorldModel") or child:IsA("Camera") then
            child:Destroy()
        end
    end

    if not player or not player.Character then
        previewStatusLabel.Text = "⚠️ Character not loaded"
        previewStatusLabel.Visible = true
        return
    end

    local oldArchivable = player.Character.Archivable
    player.Character.Archivable = true
    local clone = player.Character:Clone()
    player.Character.Archivable = oldArchivable

    if not clone then
        previewStatusLabel.Text = "Preview unavailable"
        previewStatusLabel.Visible = true
        return
    end

    local world = Instance.new("WorldModel")
    world.Parent = avatarViewport
    clone.Parent = world
    clone:PivotTo(CFrame.new(0, 0, 0))

    local camera = Instance.new("Camera")
    camera.CFrame = CFrame.lookAt(
        Vector3.new(0, 2, 8),
        Vector3.new(0, 2, 0)
    )
    camera.Parent = avatarViewport
    avatarViewport.CurrentCamera = camera

    previewStatusLabel.Visible = false
end

local function displayItems(items)
    clearDetails()
    selectedPlayerItems = items

    for _, item in ipairs(items) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 48)
        row.BackgroundColor3 = item.IsUnknown
            and Color3.fromRGB(255, 210, 215)
            or Color3.fromRGB(255, 220, 230)
        row.Parent = detailsFrame
        corner(row, 6)

        local name = Instance.new("TextLabel")
        name.Size = UDim2.new(0, 160, 0, 15)
        name.Position = UDim2.new(0, 8, 0, 3)
        name.BackgroundTransparency = 1
        name.TextColor3 = Color3.fromRGB(90, 50, 65)
        name.TextSize = 10
        name.Font = Enum.Font.GothamBold
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.TextTruncate = Enum.TextTruncate.AtEnd
        name.Text = item.Name
        name.Parent = row

        local creator = Instance.new("TextLabel")
        creator.Size = UDim2.new(0, 160, 0, 12)
        creator.Position = UDim2.new(0, 8, 0, 18)
        creator.BackgroundTransparency = 1
        creator.TextColor3 = Color3.fromRGB(120, 80, 95)
        creator.TextSize = 8
        creator.Font = Enum.Font.Gotham
        creator.TextXAlignment = Enum.TextXAlignment.Left
        creator.Text = item.Type == "BodyColors"
            and "Skin Tone"
            or "Creator: Loading..."
        creator.Parent = row

        local idLabel = Instance.new("TextLabel")
        idLabel.Size = UDim2.new(0, 160, 0, 12)
        idLabel.Position = UDim2.new(0, 8, 0, 31)
        idLabel.BackgroundTransparency = 1
        idLabel.TextColor3 = Color3.fromRGB(140, 90, 105)
        idLabel.TextSize = 8
        idLabel.Font = Enum.Font.Gotham
        idLabel.TextXAlignment = Enum.TextXAlignment.Left
        idLabel.Text = "ID: " .. tostring(item.ID)
        idLabel.Parent = row

        if not item.IsUnknown
            and item.Type ~= "BodyColors"
            and item.Type ~= "None" then

            task.spawn(function()
                local success, info = pcall(function()
                    return MarketplaceService:GetProductInfo(
                        tonumber(item.ID),
                        Enum.InfoType.Asset
                    )
                end)

                if success and info and info.Creator and creator.Parent then
                    creator.Text = "By: " .. tostring(info.Creator.Name)
                elseif creator.Parent then
                    creator.Text = "By: Unknown"
                end
            end)
        end

        local inspectButton = makeButton(
            row, "Details",
            UDim2.new(0, 58, 0, 28),
            UDim2.new(1, -64, 0.5, -14),
            Color3.fromRGB(255, 165, 195)
        )
        inspectButton.TextColor3 = Color3.new(1, 1, 1)

        inspectButton.MouseButton1Click:Connect(function()
            inspectButton.Text = item.Type
            task.delay(1.5, function()
                if inspectButton.Parent then
                    inspectButton.Text = "Details"
                end
            end)
        end)
    end

    detailsFrame.CanvasSize = UDim2.new(0, 0, 0, #items * 52)
end

local function displaySavedOutfits()
    clearDetails()

    if #savedOutfits == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, -10, 0, 70)
        empty.BackgroundTransparency = 1
        empty.TextColor3 = Color3.fromRGB(140, 80, 100)
        empty.TextSize = 11
        empty.Font = Enum.Font.GothamMedium
        empty.TextWrapped = true
        empty.Text = "No saved outfits yet.\nInspect a player and tap Save Outfit!"
        empty.Parent = detailsFrame
        return
    end

    for index, outfit in ipairs(savedOutfits) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 40)
        row.BackgroundColor3 = Color3.fromRGB(255, 220, 230)
        row.Parent = detailsFrame
        corner(row, 6)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 140, 1, 0)
        label.Position = UDim2.new(0, 6, 0, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(90, 50, 65)
        label.TextSize = 10
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Text = outfit.Title or ("Outfit #" .. index)
        label.Parent = row

        local delete = makeButton(
            row, "Delete",
            UDim2.new(0, 55, 0, 22),
            UDim2.new(1, -60, 0.5, -11),
            Color3.fromRGB(230, 100, 120)
        )
        delete.TextColor3 = Color3.new(1, 1, 1)

        delete.MouseButton1Click:Connect(function()
            table.remove(savedOutfits, index)
            viewModeButton.Text =
                "📂 View Saved Outfits (" .. #savedOutfits .. ")"
            displaySavedOutfits()
        end)
    end

    detailsFrame.CanvasSize = UDim2.new(0, 0, 0, #savedOutfits * 44)
end

local function refreshPlayerList()
    for _, child in ipairs(playerListFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local button = makeButton(
                playerListFrame,
                player.Name,
                UDim2.new(1, -6, 0, 30),
                UDim2.new(0, 0, 0, 0),
                Color3.fromRGB(255, 220, 230)
            )

            button.Font = Enum.Font.GothamMedium
            button.TextTruncate = Enum.TextTruncate.AtEnd

            button.MouseButton1Click:Connect(function()
                showingSavedOutfitsMenu = false
                currentSelectedPlayer = player
                viewModeButton.Text =
                    "📂 View Saved Outfits (" .. #savedOutfits .. ")"

                updateAvatarPreview(player)
                displayItems(getPlayerOutfit(player))
            end)
        end
    end

    playerListFrame.CanvasSize =
        UDim2.new(0, 0, 0, #Players:GetPlayers() * 34)
end

refreshButton.MouseButton1Click:Connect(refreshPlayerList)

viewModeButton.MouseButton1Click:Connect(function()
    showingSavedOutfitsMenu = not showingSavedOutfitsMenu

    if showingSavedOutfitsMenu then
        viewModeButton.Text = "🔍 Back to Inspector"
        displaySavedOutfits()
    else
        viewModeButton.Text =
            "📂 View Saved Outfits (" .. #savedOutfits .. ")"

        if currentSelectedPlayer then
            displayItems(getPlayerOutfit(currentSelectedPlayer))
        else
            clearDetails()
        end
    end
end)

minimizeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    minButton.Visible = true
    minButton.Position = mainFrame.Position
end)

minButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = true
    minButton.Visible = false
end)

saveButton.MouseButton1Click:Connect(function()
    if #selectedPlayerItems == 0 then
        saveButton.Text = "Select a player!"
        task.delay(1.5, function()
            if saveButton.Parent then
                saveButton.Text = "💖 Save Outfit"
            end
        end)
        return
    end

    local titleText = currentSelectedPlayer
        and (currentSelectedPlayer.Name .. "'s Outfit")
        or ("Outfit #" .. (#savedOutfits + 1))

    local copiedItems = {}

    for _, item in ipairs(selectedPlayerItems) do
        table.insert(copiedItems, {
            Name = item.Name,
            ID = item.ID,
            Type = item.Type,
            AssetType = item.AssetType
        })
    end

    table.insert(savedOutfits, {
        Title = titleText,
        Items = copiedItems
    })

    viewModeButton.Text =
        "📂 View Saved Outfits (" .. #savedOutfits .. ")"

    saveButton.Text = "Saved! 💖"
    task.delay(1.5, function()
        if saveButton.Parent then
            saveButton.Text = "💖 Save Outfit"
        end
    end)
end)

unequipAllButton.MouseButton1Click:Connect(function()
    unequipAllButton.Text = "Inspection only"
    task.delay(1.5, function()
        if unequipAllButton.Parent then
            unequipAllButton.Text = "🧹 Clear Local Items"
        end
    end)
end)

Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)

refreshPlayerList()
