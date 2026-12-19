
-- BERRY AVENUE OUTFIT INSPECTOR ♡
-- Pink UI | Player list | Accessory IDs | Creator lookup
-- Local inspection only

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("BerryInspector")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BerryInspector"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local pink = Color3.fromRGB(255,145,190)
local dark = Color3.fromRGB(45,28,42)

local main = make("Frame", {
    Size = UDim2.fromOffset(370,440),
    Position = UDim2.new(.5,-185,.5,-220),
    BackgroundColor3 = dark,
    BorderSizePixel = 0
},gui)

make("UICorner",{CornerRadius=UDim.new(0,12)},main)
make("UIStroke",{Color=pink,Thickness=2},main)

make("TextLabel",{
    Size=UDim2.new(1,-45,0,42),
    Position=UDim2.fromOffset(10,0),
    BackgroundTransparency=1,
    Text="♡ BERRY OUTFIT INSPECTOR",
    TextColor3=pink,
    Font=Enum.Font.GothamBold,
    TextSize=16,
    TextXAlignment=Enum.TextXAlignment.Left
},main)

local close = make("TextButton",{
    Size=UDim2.fromOffset(30,30),
    Position=UDim2.new(1,-36,0,6),
    Text="×",
    TextSize=22,
    TextColor3=Color3.new(1,1,1),
    BackgroundColor3=Color3.fromRGB(160,65,105)
},main)

local status = make("TextLabel",{
    Size=UDim2.new(1,-20,0,25),
    Position=UDim2.fromOffset(10,42),
    BackgroundTransparency=1,
    Text="Choose a player ♡",
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.Gotham,
    TextSize=12
},main)

local playersFrame = make("ScrollingFrame",{
    Size=UDim2.fromOffset(145,320),
    Position=UDim2.fromOffset(10,72),
    BackgroundColor3=Color3.fromRGB(65,43,58),
    BorderSizePixel=0,
    ScrollBarThickness=4,
    CanvasSize=UDim2.new()
},main)

local itemsFrame = make("ScrollingFrame",{
    Size=UDim2.fromOffset(200,320),
    Position=UDim2.fromOffset(165,72),
    BackgroundColor3=Color3.fromRGB(65,43,58),
    BorderSizePixel=0,
    ScrollBarThickness=4,
    CanvasSize=UDim2.new()
},main)

make("UICorner",{CornerRadius=UDim.new(0,8)},playersFrame)
make("UICorner",{CornerRadius=UDim.new(0,8)},itemsFrame)

local function clear(frame)
    for _,v in ipairs(frame:GetChildren()) do
        if v:IsA("TextButton") or v:IsA("TextLabel") then
            v:Destroy()
        end
    end
end

local function button(parent,text,y,height,callback)
    local b=make("TextButton",{
        Size=UDim2.new(1,-10,0,height),
        Position=UDim2.fromOffset(5,y),
        BackgroundColor3=Color3.fromRGB(120,65,95),
        TextColor3=Color3.new(1,1,1),
        Text=text,
        TextSize=11,
        TextWrapped=true,
        Font=Enum.Font.GothamBold,
        BorderSizePixel=0
    },parent)
    make("UICorner",{CornerRadius=UDim.new(0,6)},b)
    b.Activated:Connect(callback)
    return b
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

    if id then
        return tonumber(tostring(id):match("%d+"))
    end
end

local function creator(id)
    if not id then return "UNKNOWN" end

    local ok,result=pcall(function()
        return MarketplaceService:GetProductInfo(id)
    end)

    if ok and result and result.Creator then
        return result.Creator.Name or "UNKNOWN"
    end

    return "UNKNOWN"
end

local function inspect(player)
    clear(itemsFrame)

    local character=player.Character
    if not character then
        status.Text="Character not loaded."
        return
    end

    local y=5
    local count=0

    for _,obj in ipairs(character:GetDescendants()) do
        if obj:IsA("Accessory")
        or obj:IsA("Shirt")
        or obj:IsA("Pants")
        or obj:IsA("ShirtGraphic")
        or obj:IsA("BodyColors") then

            count=count+1
            local id=assetId(obj)
            local text=obj.Name

            if id then
                text=text.."\nID: "..id
            end

            if obj:IsA("Accessory") then
                text=text.."\nCreator: "..creator(id)
            end

            button(itemsFrame,text,y,55,function()
                status.Text="Selected: "..obj.Name
            end)

            y=y+60
        end
    end

    itemsFrame.CanvasSize=UDim2.fromOffset(0,y)
    status.Text=player.DisplayName.." — "..count.." items"
end

local function refresh()
    clear(playersFrame)
    local y=5

    for _,player in ipairs(Players:GetPlayers()) do
        if player~=LocalPlayer then
            button(playersFrame,player.DisplayName,y,38,function()
                inspect(player)
            end)
            y=y+43
        end
    end

    playersFrame.CanvasSize=UDim2.fromOffset(0,y)
end

button(main,"REFRESH PLAYERS",400,30,refresh)

close.Activated:Connect(function()
    gui:Destroy()
end)

refresh()

