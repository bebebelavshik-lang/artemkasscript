
-- TGK QWEX | FINAL RESPONSIVE EDITION
-- PC / LAPTOP / TABLET / PHONE LANDSCAPE
-- 4 WINDOWS | MANUAL AMVGG CALCULATOR
-- Baseless / Frost / Ride Potions

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then return end

local old = player.PlayerGui:FindFirstChild("TGK_QWEX_FINAL")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "TGK_QWEX_FINAL"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local C = {
    white = Color3.fromRGB(255,255,255),
    bg = Color3.fromRGB(245,247,251),
    blue = Color3.fromRGB(55,115,225),
    dark = Color3.fromRGB(30,40,65),
    grey = Color3.fromRGB(220,225,235),
    green = Color3.fromRGB(35,175,100),
    red = Color3.fromRGB(225,55,80)
}

local youItems = {}
local theirItems = {}

local currencyIndex = 3
local currencies = {"Baseless","Frost","RP"}
local currencyNames = {
    "Baseless","Frost Dragons","Ride Potions"
}

local opened = false
local portrait = false
local draggingFrame = nil
local dragStart
local startPosition

local function make(class,parent,props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj,r)
    make("UICorner",obj,{
        CornerRadius = UDim.new(0,r)
    })
end

local function text(parent,value,pos,size,font,color)
    return make("TextLabel",parent,{
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or C.dark,
        Font = font or Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    })
end

local function button(parent,value,pos,size)
    local b = make("TextButton",parent,{
        Position = pos,
        Size = size,
        BackgroundColor3 = C.bg,
        Text = value,
        TextColor3 = C.blue,
        Font = Enum.Font.GothamBold,
        TextSize = 12
    })
    round(b,8)
    return b
end

local function input(parent,placeholder,pos,size)
    local b = make("TextBox",parent,{
        Position = pos,
        Size = size,
        BackgroundColor3 = C.bg,
        TextColor3 = C.dark,
        PlaceholderText = placeholder,
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ClearTextOnFocus = false
    })
    round(b,7)
    return b
end

local function parseNumber(value)
    return tonumber(
        tostring(value):gsub(",",".")
    )
end

local function fmt(n)
    return string.format("%.4f",n)
        :gsub("0+$","")
        :gsub("%.$","")
end

local function total(items,key)
    local sum = 0
    for _,item in ipairs(items) do
        sum += item[key]
    end
    return sum
end

-- CREATE MOVABLE WINDOWS

local function makeWindow(name,titleValue,size)
    local frame = make("Frame",gui,{
        Name = name,
        Size = size,
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Visible = false,
        Active = true
    })
    round(frame,12)

    make("UIStroke",frame,{
        Color = C.grey,
        Thickness = 1.5
    })

    local header = make("Frame",frame,{
        Size = UDim2.new(1,0,0,34),
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Active = true
    })
    round(header,10)

    text(header,titleValue,
        UDim2.fromOffset(10,0),
        UDim2.new(1,-20,1,0),
        Enum.Font.GothamBold,C.blue)

    -- Drag using header
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            draggingFrame = frame
            dragStart = i.Position
            startPosition = frame.Position
        end
    end)

    -- Four corner drag handles
    local corners = {
        UDim2.fromOffset(0,0),
        UDim2.new(1,-17,0,0),
        UDim2.new(0,0,1,-17),
        UDim2.new(1,-17,1,-17)
    }

    for _,p in ipairs(corners) do
        local h = make("TextButton",frame,{
            Position = p,
            Size = UDim2.fromOffset(17,17),
            BackgroundColor3 = C.bg,
            Text = "•",
            TextColor3 = C.blue,
            TextSize = 12,
            ZIndex = 10
        })
        round(h,5)

        h.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                draggingFrame = frame
                dragStart = i.Position
                startPosition = frame.Position
            end
        end)
    end

    return frame
end

-- TOP RESULT WINDOW

local result = make("Frame",gui,{
    Name = "QWEX_RESULT",
    Size = UDim2.fromOffset(190,42),
    BackgroundColor3 = C.green,
    BorderSizePixel = 0,
    Visible = false
})
round(result,11)

local resultText = make("TextLabel",result,{
    Size = UDim2.new(1,0,1,0),
    BackgroundTransparency = 1,
    Text = "FAIR",
    TextColor3 = C.white,
    Font = Enum.Font.GothamBold,
    TextSize = 18
})

-- YOUR TOTAL

local yourFrame = makeWindow(
    "YOUR_TOTAL","YOUR TOTAL",
   UDim2.fromOffset(205,330)
)

local yourPrices = text(
    yourFrame,
    "Baseless: 0\nFrost: 0\nRide Potions: 0",
    UDim2.fromOffset(10,42),
    UDim2.new(1,-20,0,68),
    Enum.Font.GothamBold
)

local yourList = make("ScrollingFrame",yourFrame,{
    Position = UDim2.fromOffset(8,116),
    Size = UDim2.new(1,-16,0,170),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
})
round(yourList,7)

make("UIListLayout",yourList,{
    Padding = UDim.new(0,4)
})

local clearYou = button(
    yourFrame,"CLEAR MY TRADE",
   UDim2.fromOffset(8,294),
    UDim2.new(1,-16,0,27)
)

-- THEIR TOTAL

local theirFrame = makeWindow(
    "THEIR_TOTAL","THEIR TOTAL",
   UDim2.fromOffset(205,330)
)

local theirPrices = text(
    theirFrame,
    "Baseless: 0\nFrost: 0\nRide Potions: 0",
    UDim2.fromOffset(10,42),
    UDim2.new(1,-20,0,68),
    Enum.Font.GothamBold
)

local theirList = make("ScrollingFrame",theirFrame,{
    Position = UDim2.fromOffset(8,116),
    Size = UDim2.new(1,-16,0,170),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
})
round(theirList,7)

make("UIListLayout",theirList,{
    Padding = UDim.new(0,4)
})

local clearThem = button(
    theirFrame,"CLEAR THEIR TRADE",
   UDim2.fromOffset(8,294),
    UDim2.new(1,-16,0,27)
)

-- MAIN WINDOW

local main = makeWindow(
    "MAIN","TGK QWEX | AMVGG",
   UDim2.fromOffset(300,330)
)

local close = button(
    main,"X",
   UDim2.new(1,-30,0,3),
   UDim2.fromOffset(25,26)
)

-- MAIN TABS

local calculatorTab = button(
    main,"CALCULATOR",
   UDim2.fromOffset(7,40),
   UDim2.fromOffset(91,28)
)

local trendingTab = button(
    main,"TRENDING",
   UDim2.fromOffset(103,40),
   UDim2.fromOffset(91,28)
)

local updatesTab = button(
    main,"UPDATES",
   UDim2.fromOffset(199,40),
   UDim2.fromOffset(94,28)
)

-- CALCULATOR

local calcPage = make("Frame",main,{
    Position = UDim2.fromOffset(8,76),
    Size = UDim2.new(1,-16,1,-84),
    BackgroundTransparency = 1
})

text(calcPage,"ITEM NAME",
    UDim2.fromOffset(2,0),
    UDim2.new(1,-4,0,18),
    Enum.Font.GothamBold)

local nameBox = input(
    calcPage,"Pet or item name",
   UDim2.fromOffset(2,20),
    UDim2.new(1,-4,0,30)
)

text(calcPage,"AMVGG VALUES",
    UDim2.fromOffset(2,55),
    UDim2.new(1,-4,0,18),
    Enum.Font.GothamBold)

local baseBox = input(
    calcPage,"Base",
   UDim2.fromOffset(2,77),
    UDim2.new(0.32,-3,0,30)
)

local frostBox = input(
    calcPage,"Frost",
   UDim2.new(0.34,0,0,77),
    UDim2.new(0.32,-3,0,30)
)

local rpBox = input(
    calcPage,"RP",
   UDim2.new(0.68,0,0,77),
    UDim2.new(0.32,-3,0,30)
)

local currencyButton = button(
    calcPage,"COMPARE: RIDE POTIONS",
   UDim2.fromOffset(2,114),
    UDim2.new(1,-4,0,29)
)

local addYou = button(
    calcPage,"ADD TO MINE",
   UDim2.fromOffset(2,150),
    UDim2.new(0.49,-3,0,32)
)

local addThem = button(
    calcPage,"ADD TO THEIRS",
   UDim2.new(0.51,0,0,150),
    UDim2.new(0.49,-3,0,32)
)

local status = text(
    calcPage,
    "Enter item values from AMVGG.\nUse 0 when a value is unavailable.",
    UDim2.fromOffset(4,190),
    UDim2.new(1,-8,0,70)
)

-- TRENDING PAGE

local trendingPage = make("Frame",main,{
    Position = UDim2.fromOffset(8,76),
    Size = UDim2.new(1,-16,1,-84),
    BackgroundTransparency = 1,
    Visible = false
})

text(
    trendingPage,
    "AMVGG TRENDING\n\nSee rising and falling items.\n\nOfficial page:\namvgg.com/trending",
    UDim2.fromOffset(8,8),
    UDim2.new(1,-16,1,-16),
    Enum.Font.GothamBold
)

-- UPDATES PAGE

local updatesPage = make("Frame",main,{
    Position = UDim2.fromOffset(8,76),
    Size = UDim2.new(1,-16,1,-84),
    BackgroundTransparency = 1,
    Visible = false
})

text(
    updatesPage,
    "AMVGG VALUE UPDATES\n\nSee recent changes in values.\n\nOfficial page:\namvgg.com/updates",
    UDim2.fromOffset(8,8),
    UDim2.new(1,-16,1,-16),
    Enum.Font.GothamBold
)

local function showPage(which)
    calcPage.Visible = which == 1
    trendingPage.Visible = which == 2
    updatesPage.Visible = which == 3

    calculatorTab.BackgroundColor3 =
        which == 1 and C.blue or C.bg

    trendingTab.BackgroundColor3 =
        which == 2 and C.blue or C.bg

    updatesTab.BackgroundColor3 =
        which == 3 and C.blue or C.bg

    calculatorTab.TextColor3 =
        which == 1 and C.white or C.blue

    trendingTab.TextColor3 =
        which == 2 and C.white or C.blue

    updatesTab.TextColor3 =
        which == 3 and C.white or C.blue
end

calculatorTab.Activated:Connect(function()
    showPage(1)
end)

trendingTab.Activated:Connect(function()
    showPage(2)
end)

updatesTab.Activated:Connect(function()
    showPage(3)
end)

-- UPDATE TOTALS

local function calculate(items,key)
    return total(items,key)
end

local function refreshList(frame,items)
    for _,child in ipairs(frame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    for i,item in ipairs(items) do
        local row = make("TextLabel",frame,{
            Size = UDim2.new(1,-8,0,23),
            BackgroundColor3 = C.white,
            Text = item.name.." | "..fmt(item[currencies[currencyIndex]:lower() == "rp" and "rp" or currencyIndex == 2 and "frost" or "base"]),
            TextColor3 = C.dark,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = i
        })
        round(row,5)
    end
end

local function updateTotals()
    local baseYou = calculate(youItems,"base")
    local frostYou = calculate(youItems,"frost")
    local rpYou = calculate(youItems,"rp")

    local baseThem = calculate(theirItems,"base")
    local frostThem = calculate(theirItems,"frost")
    local rpThem = calculate(theirItems,"rp")

    yourPrices.Text =
        "Baseless: "..fmt(baseYou)..
        "\nFrost: "..fmt(frostYou)..
        "\nRide Potions: "..fmt(rpYou)

    theirPrices.Text =
        "Baseless: "..fmt(baseThem)..
        "\nFrost: "..fmt(frostThem)..
        "\nRide Potions: "..fmt(rpThem)

    refreshList(yourList,youItems)
    refreshList(theirList,theirItems)

    local key =
        currencyIndex == 1 and "base"
        or currencyIndex == 2 and "frost"
        or "rp"

    local a = total(youItems,key)
    local b = total(theirItems,key)

    local difference = b-a

    if math.abs(difference) < 0.00001 then
        resultText.Text = "FAIR"
        result.BackgroundColor3 = C.green

    elseif difference > 0 then
        resultText.Text =
            "WIN +"..fmt(difference).." "..currencies[currencyIndex]
        result.BackgroundColor3 = C.green

    else
        resultText.Text =
            "LOSE -"..fmt(math.abs(difference)).." "..currencies[currencyIndex]
        result.BackgroundColor3 = C.red
    end
end

-- ADD ITEMS

local function addItem(side)
    local name = nameBox.Text
    local base = parseNumber(baseBox.Text)
    local frost = parseNumber(frostBox.Text)
    local rp = parseNumber(rpBox.Text)

    if name == "" then
        status.Text = "Enter an item name."
        return
    end

    if base == nil or frost == nil or rp == nil
    or base < 0 or frost < 0 or rp < 0 then
        status.Text = "Enter valid values in all 3 boxes."
        return
    end

    local item = {
        name = name,
        base = base,
        frost = frost,
        rp = rp
    }

    if side == "you" then
        table.insert(youItems,item)
        status.Text = name.." added to your offer."
    else
        table.insert(theirItems,item)
        status.Text = name.." added to their offer."
    end

    nameBox.Text = ""
    baseBox.Text = ""
    frostBox.Text = ""
    rpBox.Text = ""

    updateTotals()
end

addYou.Activated:Connect(function()
    addItem("you")
end)

addThem.Activated:Connect(function()
    addItem("them")
end)

currencyButton.Activated:Connect(function()
    currencyIndex = currencyIndex % 3 + 1
    currencyButton.Text =
        "COMPARE: "..string.upper(currencyNames[currencyIndex])
    updateTotals()
end)

clearYou.Activated:Connect(function()
    table.clear(youItems)
    updateTotals()
end)

clearThem.Activated:Connect(function()
    table.clear(theirItems)
    updateTotals()
end)

close.Activated:Connect(function()
    main.Visible = false
end)

-- FOURTH WINDOW IS THE RESULT
-- RESULT IS CALCULATED IN THE SELECTED CURRENCY

-- DRAG ALL WINDOWS
UIS.InputChanged:Connect(function(i)
    if draggingFrame and (
        i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = i.Position-dragStart

        draggingFrame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        draggingFrame = nil
    end
end)

-- OPEN BUTTON

local openButton = button(
    gui,"QWEX",
   UDim2.new(1,-58,1,-55),
    UDim2.fromOffset(50,42)
)
openButton.BackgroundColor3 = C.blue
openButton.TextColor3 = C.white
openButton.Visible = true

local function showWindows(value)
    opened = value

    main.Visible = value
    yourFrame.Visible = value
    theirFrame.Visible = value
    result.Visible = value

    openButton.Text = value and "HIDE" or "QWEX"
end

openButton.Activated:Connect(function()
    showWindows(not opened)
end)

-- RESPONSIVE LANDSCAPE LAYOUT

local camera = workspace.CurrentCamera

local rotateHint = make("Frame",gui,{
    Size = UDim2.fromOffset(245,85),
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    BackgroundColor3 = C.white,
    Visible = false,
    ZIndex = 20
})
round(rotateHint,12)

make("UIStroke",rotateHint,{
    Color = C.blue,
    Thickness = 2
})

make("TextLabel",rotateHint,{
    Size = UDim2.new(1,0,1,0),
    BackgroundTransparency = 1,
    Text = "TGK QWEX\nПоверни телефон горизонтально",
    TextColor3 = C.blue,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextWrapped = true,
    ZIndex = 21
})

local function setScale(frame,value)
    local s = frame:FindFirstChildOfClass("UIScale")
    if not s then
        s = make("UIScale",frame,{
            Scale = 1
        })
    end
    s.Scale = value
end

local function responsive()
    camera = workspace.CurrentCamera
    if not camera then return end

    local v = camera.ViewportSize
    local w,h = v.X,v.Y

    portrait = h > w

    if portrait then
        showWindows(false)
        rotateHint.Visible = true
        openButton.Visible = false
        return
    end

    rotateHint.Visible = false
    openButton.Visible = true

    local baseWidth = 205+8+300+8+205
    local baseHeight = 330

    local scale = math.clamp(
        math.min((w-16)/baseWidth,(h-60)/baseHeight),
        0.55,
        1
    )

    setScale(yourFrame,scale)
    setScale(main,scale)
    setScale(theirFrame,scale)
    setScale(result,scale)

    local totalWidth = baseWidth*scale
    local startX = (w-totalWidth)/2
    local y = 55

    yourFrame.Position = UDim2.fromOffset(startX,y)

    main.Position = UDim2.fromOffset(
        startX+213*scale,y
    )

    theirFrame.Position = UDim2.fromOffset(
        startX+521*scale,y
    )

    result.Position = UDim2.new(
        0.5,-95*scale,
        0,5
    )
end

responsive()

if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive)
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    camera = workspace.CurrentCamera
    if camera then
        responsive()
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive)
    end
end)

showPage(1)
updateTotals()

print("TGK QWEX RESPONSIVE CALCULATOR READY")
