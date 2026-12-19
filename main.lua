
-- BERRY AVENUE OUTFIT INSPECTOR & LOCAL COPIER
-- Pink UI | Player scan | Accessory IDs | Local copy
-- No anti-kick hooks or private remote calls

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local savedOutfits = {}
local copiedObjects = {}
local selectedPlayer = nil
local selectedItems = {}

-- Remove previous UI
local old = PlayerGui:FindFirstChild("BerryLocalCopier")
if old then old:Destroy() end

-- UI helpers
local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local pink = Color3.fromRGB(255, 150, 195)
local dark = Color3.fromRGB(40, 25, 38)
local light = Color3.fromRGB(255, 225, 239)

local gui = new("ScreenGui", {
    Name = "BerryLocalCopier",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local main = new("Frame", {
    Size = UDim2.fromOffset(390, 475),
    Position = UDim2.new(0.5, -195, 0.5, -237),
    BackgroundColor3 = dark,
    BorderSizePixel = 0
}, gui)

new("UICorner", {CornerRadius = UDim.new(0, 14)}, main)
new("UIStroke", {Color = pink, Thickness = 2}, main)

local title = new("TextLabel", {
    Size = UDim2.new(1, -50, 0, 42),
    Position = UDim2.fromOffset(12, 3),
    BackgroundTransparency = 1,
    Text = "♡ BERRY OUTFIT COPIER ♡",
    TextColor3 = pink,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local close = new("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -39, 0, 8),
    Text = "×",
    TextSize = 22,
    TextColor3 = Color3.new(1,1,1),
    BackgroundColor3 = Color3.fromRGB(160, 65, 105)
}, main)
new("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

local status = new("TextLabel", {
    Size = UDim2.new(1, -20, 0, 25),
    Position = UDim2.fromOffset(10, 45),
    BackgroundTransparency = 1,
    Text = "Select a player to inspect their outfit.",
    TextColor3 = light,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local playerList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(170, 300),
    Position = UDim2.fromOffset(10, 78),
    BackgroundColor3 = Color3.fromRGB(57, 38, 51),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
}, main)
new("UICorner", {CornerRadius = UDim.new(0, 8)}, playerList)

local itemList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(190, 300),
    Position = UDim2.fromOffset(190, 78),
    BackgroundColor3 = Color3.fromRGB(57, 38, 51),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
}, main)
new("UICorner", {CornerRadius = UDim.new(0, 8)}, itemList)

local function clearRows(frame)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function makeButton(parent, text, position, size, callback)
    local button = new("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = Color3.fromRGB(105, 55, 80),
        TextColor3 = Color3.new(1,1,1),
        Text = text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextWrapped = true,
        BorderSizePixel = 0
    }, parent)
    new("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
    button.Activated:Connect(callback)
    return button
end

local function getId(object)
    local attributes = object:GetAttributes()

    for _, key in ipairs({"AssetId", "Id", "AssetID"}) do
        local value = attributes[key]
        if value then
            local number = tonumber(tostring(value):match("%d+"))
            if number then return number end
        end
    end

    local handle = object:FindFirstChild("Handle")
    if handle then
        local mesh = handle:FindFirstChildWhichIsA("SpecialMesh")
        if mesh then
            local number = tonumber(mesh.MeshId:match("%d+"))
            if number then return number end
        end

        if handle:IsA("MeshPart") then
            local number = tonumber(handle.MeshId:match("%d+"))
            if number then return number end
        end
    end

    if object:IsA("Shirt") then
        return tonumber(object.ShirtTemplate:match("%d+"))
    elseif object:IsA("Pants") then
        return tonumber(object.PantsTemplate:match("%d+"))
    elseif object:IsA("ShirtGraphic") then
        return tonumber(object.Graphic:match("%d+"))
    end

    return nil
end

local function getCreator(id)
    if not id then return "UNKNOWN" end

    local success, info = pcall(function()
        return MarketplaceService:GetProductInfo(id)
    end)

    if success and info and info.Creator then
        return info.Creator.Name or "UNKNOWN"
    end

    return "UNKNOWN"
end

local function isWearable(object)
    return object:IsA("Accessory")
        or object:IsA("Shirt")
        or object:IsA("Pants")
        or object:IsA("ShirtGraphic")
        or object:IsA("BodyColors")
end

local function scanPlayer(player)
    local character = player.Character
    if not character then return {} end

    local results = {}

    for _, object in ipairs(character:GetDescendants()) do
        if isWearable(object) then
            table.insert(results, object)
        end
    end

    return results
end

local function clearCopied()
    for _, object in ipairs(copiedObjects) do
        pcall(function()
            object:Destroy()
        end)
    end
    table.clear(copiedObjects)
end

local function copyObject(source)
    local character = LocalPlayer.Character
    if not character then
        status.Text = "Your character isn't loaded."
        return
    end

    local oldArchivable = source.Archivable
    local clone

    local success = pcall(function()
        source.Archivable = true
        clone = source:Clone()
        source.Archivable = oldArchivable
    end)

    if not success or not clone then
        pcall(function()
            source.Archivable = oldArchivable
        end)
        status.Text = "Couldn't clone " .. source.Name
        return
    end

    local inserted = pcall(function()
        clone.Parent = character
    end)

    if inserted then
        table.insert(copiedObjects, clone)
        status.Text = "Locally copied: " .. source.Name
    else
        clone:Destroy()
        status.Text = "Couldn't add that object."
    end
end

local function copyAll()
    if #selectedItems == 0 then
        status.Text = "Scan a player first."
        return
    end

    clearCopied()

    for _, object in ipairs(selectedItems) do
        copyObject(object)
    end

    status.Text = "Finished local copy test."
end

local function showItems(player)
    selectedPlayer = player
    selectedItems = scanPlayer(player)
    clearRows(itemList)

    local y = 5

    for index, object in ipairs(selectedItems) do
        local id = getId(object)
        local creator = getCreator(id)

        local description = object.Name
        if id then
            description = description .. "\nID: " .. tostring(id)
        end
        description = description .. "\nCreator: " .. creator

        local button = makeButton(
            itemList,
            description,
            UDim2.fromOffset(5, y),
            UDim2.new(1, -10, 0, 57),
            function()
                copyObject(object)
            end
        )

        y = y + 62
    end

    itemList.CanvasSize = UDim2.fromOffset(0, y)
    status.Text = player.Name .. " — " .. #selectedItems .. " objects found."
end

local function refreshPlayers()
    clearRows(playerList)
    local y = 5

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            makeButton(
                playerList,
                player.DisplayName .. " (@" .. player.Name .. ")",
                UDim2.fromOffset(5, y),
                UDim2.new(1, -10, 0, 36),
                function()
                    showItems(player)
                end
            )
            y = y + 41
        end
    end

    playerList.CanvasSize = UDim2.fromOffset(0, y)
end

local refresh = makeButton(
    main, "REFRESH PLAYERS",
    UDim2.fromOffset(10, 390),
    UDim2.fromOffset(115, 30),
    refreshPlayers
)

local copy = makeButton(
    main, "COPY ALL",
    UDim2.fromOffset(135, 390),
    UDim2.fromOffset(105, 30),
    copyAll
)

local save = makeButton(
    main, "SAVE LOCAL",
    UDim2.fromOffset(250, 390),
    UDim2.fromOffset(125, 30),
    function()
        if not selectedPlayer or #selectedItems == 0 then
            status.Text = "Select and scan a player first."
            return
        end

        local templates = {}

        for _, object in ipairs(selectedItems) do
            local oldArchivable = object.Archivable
            local clone

            pcall(function()
                object.Archivable = true
                clone = object:Clone()
                object.Archivable = oldArchivable
            end)

            if clone then
                table.insert(templates, clone)
            end
        end

        savedOutfits[selectedPlayer.Name] = templates
        status.Text = "Saved locally for this session."
    end
)

local load = makeButton(
    main, "LOAD SAVED",
    UDim2.fromOffset(10, 430),
    UDim2.fromOffset(115, 30),
    function()
        if not selectedPlayer then
            status.Text = "Select the player whose outfit you saved."
            return
        end

        local templates = savedOutfits[selectedPlayer.Name]
        if not templates then
            status.Text = "No local save for that player."
            return
        end

        clearCopied()

        local character = LocalPlayer.Character
        if not character then return end

        for _, template in ipairs(templates) do
            local clone = template:Clone()
            clone.Parent = character
            table.insert(copiedObjects, clone)
        end

        status.Text = "Loaded local saved outfit."
    end
)

local clear = makeButton(
    main, "CLEAR COPIES",
    UDim2.fromOffset(135, 430),
    UDim2.fromOffset(105, 30),
    function()
        clearCopied()
        status.Text = "Locally copied objects cleared."
    end
)

local hide = makeButton(
    main, "MINIMIZE",
    UDim2.fromOffset(250, 430),
    UDim2.fromOffset(125, 30),
    function()
        main.Visible = false
    end
)

local reopen = new("TextButton", {
    Size = UDim2.fromOffset(105, 35),
    Position = UDim2.new(0, 15, 0.5, 0),
    Text = "♡ OPEN ♡",
    TextColor3 = Color3.new(1,1,1),
    BackgroundColor3 = Color3.fromRGB(180, 75, 120),
    Visible = false
}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 9)}, reopen)

hide.Activated:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

close.Activated:Connect(function()
    clearCopied()
    gui:Destroy()
end)

-- Dragging, including touch input
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

refreshPlayers()
status.Text = "Ready ♡ Select a player to begin."
