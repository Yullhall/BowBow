
-- BERRY AVENUE OUTFIT INSPECTOR V2 ♡
-- Draggable | Minimize | Player scan | Local copy
-- Copy all | Remove copies | Save/load session

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("BerryInspectorV2")
if old then old:Destroy() end

local saved = {}
local copied = {}
local selectedItems = {}
local selectedPlayer

local pink = Color3.fromRGB(255,145,190)
local dark = Color3.fromRGB(45,28,42)

local function make(class,props,parent)
    local obj=Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end

local gui=make("ScreenGui",{
    Name="BerryInspectorV2",
    ResetOnSpawn=false,
    DisplayOrder=999
},PlayerGui)

local main=make("Frame",{
    Size=UDim2.fromOffset(400,490),
    Position=UDim2.new(.5,-200,.5,-245),
    BackgroundColor3=dark,
    BorderSizePixel=0
},gui)

make("UICorner",{CornerRadius=UDim.new(0,13)},main)
make("UIStroke",{Color=pink,Thickness=2},main)

local title=make("TextLabel",{
    Size=UDim2.new(1,-90,0,42),
    Position=UDim2.fromOffset(12,2),
    BackgroundTransparency=1,
    Text="♡ BERRY OUTFIT COPIER",
    TextColor3=pink,
    TextSize=17,
    Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left
},main)

local function button(parent,text,pos,size,callback)
    local b=make("TextButton",{
        Size=size,
        Position=pos,
        BackgroundColor3=Color3.fromRGB(120,65,95),
        TextColor3=Color3.new(1,1,1),
        Text=text,
        TextSize=11,
        TextWrapped=true,
        Font=Enum.Font.GothamBold,
        BorderSizePixel=0
    },parent)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b)
    b.Activated:Connect(callback)
    return b
end

local status=make("TextLabel",{
    Size=UDim2.new(1,-20,0,25),
    Position=UDim2.fromOffset(10,45),
    BackgroundTransparency=1,
    Text="Select a player ♡",
    TextColor3=Color3.new(1,1,1),
    TextSize=12,
    Font=Enum.Font.Gotham
},main)

local playersFrame=make("ScrollingFrame",{
    Size=UDim2.fromOffset(165,305),
    Position=UDim2.fromOffset(10,77),
    BackgroundColor3=Color3.fromRGB(65,43,58),
    BorderSizePixel=0,
    ScrollBarThickness=4,
    CanvasSize=UDim2.new()
},main)

local itemsFrame=make("ScrollingFrame",{
    Size=UDim2.fromOffset(205,305),
    Position=UDim2.fromOffset(185,77),
    BackgroundColor3=Color3.fromRGB(65,43,58),
    BorderSizePixel=0,
    ScrollBarThickness=4,
    CanvasSize=UDim2.new()
},main)

make("UICorner",{CornerRadius=UDim.new(0,8)},playersFrame)
make("UICorner",{CornerRadius=UDim.new(0,8)},itemsFrame)

local function clearRows(frame)
    for _,v in ipairs(frame:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
end

local function assetId(obj)
    local id

    if obj:IsA("Shirt") then
        id=obj.ShirtTemplate
    elseif obj:IsA("Pants") then
        id=obj.PantsTemplate
    elseif obj:IsA("ShirtGraphic") then
        id=obj.Graphic
    else
        local handle=obj:FindFirstChild("Handle")
        if handle then
            local mesh=handle:FindFirstChildWhichIsA("SpecialMesh")
            if mesh then
                id=mesh.MeshId
            elseif handle:IsA("MeshPart") then
                id=handle.MeshId
            end
        end
    end

    return id and tonumber(tostring(id):match("%d+"))
end

local function getCreator(id)
    if not id then return "UNKNOWN" end

    local ok,info=pcall(function()
        return MarketplaceService:GetProductInfo(id)
    end)

    if ok and info and info.Creator then
        return info.Creator.Name or "UNKNOWN"
    end

    return "UNKNOWN"
end

local function isWearable(obj)
    return obj:IsA("Accessory")
        or obj:IsA("Shirt")
        or obj:IsA("Pants")
        or obj:IsA("ShirtGraphic")
end

local function clearCopies()
    for _,obj in ipairs(copied) do
        pcall(function() obj:Destroy() end)
    end
    table.clear(copied)
    status.Text="Local copies removed ♡"
end

local function copyOne(source)
    if not source or not source.Parent then return end

    local character=LocalPlayer.Character
    if not character then
        status.Text="Your character isn't loaded."
        return
    end

    local clone
    local oldArchivable=source.Archivable

    local ok=pcall(function()
        source.Archivable=true
        clone=source:Clone()
        source.Archivable=oldArchivable
    end)

    pcall(function()
        source.Archivable=oldArchivable
    end)

    if not ok or not clone then
        status.Text="Couldn't copy "..source.Name
        return
    end

    local inserted=pcall(function()
        clone.Parent=character
    end)

    if inserted then
        table.insert(copied,clone)
        status.Text="Local copy: "..source.Name
    else
        clone:Destroy()
        status.Text="Couldn't add that object."
    end
end

local function copyAll()
    if #selectedItems==0 then
        status.Text="Select a player first."
        return
    end

    clearCopies()

    for _,obj in ipairs(selectedItems) do
        copyOne(obj)
    end

    status.Text="Local copy test finished ♡"
end

local function inspect(player)
    selectedPlayer=player
    selectedItems={}
    clearRows(itemsFrame)

    local character=player.Character
    if not character then
        status.Text="Character not loaded."
        return
    end

    local y=5

    for _,obj in ipairs(character:GetDescendants()) do
        if isWearable(obj) then
            table.insert(selectedItems,obj)

            local id=assetId(obj)
            local label=obj.Name

            if id then
                label=label.."\nID: "..id
            end

            if obj:IsA("Accessory") then
                label=label.."\nCreator: "..getCreator(id)
            end

            button(
                itemsFrame,
                label,
                UDim2.fromOffset(5,y),
                UDim2.new(1,-10,0,58),
                function()
                    copyOne(obj)
                end
            )

            y=y+63
        end
    end

    itemsFrame.CanvasSize=UDim2.fromOffset(0,y)
    status.Text=player.DisplayName.." — "..#selectedItems.." items"
end

local function refreshPlayers()
    clearRows(playersFrame)
    local y=5

    for _,player in ipairs(Players:GetPlayers()) do
        if player~=LocalPlayer then
            button(
                playersFrame,
                player.DisplayName.." (@"..player.Name..")",
                UDim2.fromOffset(5,y),
                UDim2.new(1,-10,0,38),
                function()
                    inspect(player)
                end
            )
            y=y+43
        end
    end

    playersFrame.CanvasSize=UDim2.fromOffset(0,y)
end

button(main,"REFRESH",UDim2.fromOffset(10,392),UDim2.fromOffset(90,32),refreshPlayers)

button(main,"COPY ALL",UDim2.fromOffset(108,392),UDim2.fromOffset(90,32),copyAll)

button(main,"REMOVE EVERYTHING",UDim2.fromOffset(206,392),UDim2.fromOffset(180,32),clearCopies)

button(main,"SAVE OUTFIT",UDim2.fromOffset(10,435),UDim2.fromOffset(110,32),function()
    if not selectedPlayer or #selectedItems==0 then
        status.Text="Select a player first."
        return
    end

    local templates={}

    for _,obj in ipairs(selectedItems) do
        local clone
        pcall(function()
            obj.Archivable=true
            clone=obj:Clone()
        end)
        if clone then table.insert(templates,clone) end
    end

    saved[selectedPlayer.Name]=templates
    status.Text="Saved for this session ♡"
end)

button(main,"LOAD OUTFIT",UDim2.fromOffset(130,435),UDim2.fromOffset(110,32),function()
    if not selectedPlayer then
        status.Text="Select a player first."
        return
    end

    local templates=saved[selectedPlayer.Name]
    if not templates then
        status.Text="No saved outfit found."
        return
    end

    clearCopies()

    local character=LocalPlayer.Character
    if not character then return end

    for _,template in ipairs(templates) do
        local clone=template:Clone()
        clone.Parent=character
        table.insert(copied,clone)
    end

    status.Text="Loaded local outfit ♡"
end)

local minimize=button(main,"—",UDim2.new(1,-72,0,7),UDim2.fromOffset(28,27),function()
    main.Visible=false
    reopen.Visible=true
end)

button(main,"×",UDim2.new(1,-38,0,7),UDim2.fromOffset(28,27),function()
    clearCopies()
    gui:Destroy()
end)

local reopen=button(gui,"♡ OPEN",UDim2.new(0,15,.5,0),UDim2.fromOffset(95,35),function()
    main.Visible=true
    reopen.Visible=false
end)
reopen.Visible=false

-- Touch and mouse dragging
local dragging=false
local dragStart
local startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
    or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true
        dragStart=input.Position
        startPos=main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType==Enum.UserInputType.MouseMovement
        or input.UserInputType==Enum.UserInputType.Touch
    ) then
        local delta=input.Position-dragStart
        main.Position=UDim2.new(
            startPos.X.Scale,startPos.X.Offset+delta.X,
            startPos.Y.Scale,startPos.Y.Offset+delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
    or input.UserInputType==Enum.UserInputType.Touch then
        dragging=false
    end
end)

refreshPlayers()
status.Text="Ready ♡"
