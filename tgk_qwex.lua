
-- TGK QWEX | 18 + 18 TRADE CALCULATOR
-- Compact White Edition
-- PC / Laptop / Tablet / Phone Landscape
-- Manual AMVGG values
-- Does not automatically read the live Adopt Me trade.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("TGK_QWEX_18")
if old then old:Destroy() end

local C = {
    white = Color3.fromRGB(255,255,255),
    bg = Color3.fromRGB(245,247,251),
    blue = Color3.fromRGB(55,115,225),
    dark = Color3.fromRGB(30,40,65),
    grey = Color3.fromRGB(220,225,235),
    green = Color3.fromRGB(35,175,100),
    red = Color3.fromRGB(225,55,80),
    muted = Color3.fromRGB(125,135,150)
}

local gui = Instance.new("ScreenGui")
gui.Name = "TGK_QWEX_18"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local youItems = {}
local theirItems = {}

local selectedCurrency = "rp"

local currencyLabels = {
    base = "BASELESS",
    frost = "FROST",
    rp = "RIDE POTIONS"
}

local opened = false
local dragFrame = nil
local dragStart = nil
local dragOrigin = nil
local currentCamera = workspace.CurrentCamera

local function make(class,parent,props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj,radius)
    make("UICorner",obj,{
        CornerRadius = UDim.new(0,radius)
    })
end

local function label(parent,textValue,pos,size,font,color,textSize)
    return make("TextLabel",parent,{
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        Text = textValue,
        TextColor3 = color or C.dark,
        Font = font or Enum.Font.Gotham,
        TextSize = textSize or 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })
end

local function button(parent,textValue,pos,size,filled)
    local b = make("TextButton",parent,{
        Position = pos,
        Size = size,
        BackgroundColor3 = filled and C.blue or C.bg,
        Text = textValue,
        TextColor3 = filled and C.white or C.blue,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = true
    })
    round(b,7)
    return b
end

local function input(parent,placeholder,pos,size)
    local t = make("TextBox",parent,{
        Position = pos,
        Size = size,
        BackgroundColor3 = C.bg,
        TextColor3 = C.dark,
        PlaceholderColor3 = C.muted,
        PlaceholderText = placeholder,
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        ClearTextOnFocus = false
    })
    round(t,7)
    return t
end

local function numberFrom(value)
    local n = tonumber(
        tostring(value or ""):gsub(",",".")
    )

    if n and n >= 0 then
        return n
    end

    return nil
end

local function fmt(n)
    local s = string.format("%.4f",n)
    s = s:gsub("0+$","")
    s = s:gsub("%.$","")
    return s
end

local function sum(items,key)
    local total = 0

    for _,item in ipairs(items) do
        total += item[key] or 0
    end

    return total
end

-- Optional pet image cache.
-- If image download is unavailable, the slot displays a paw icon.

local function imageSlug(name)
    local slug = name:gsub("&","and")
    slug = slug:gsub("[’']","")
    slug = slug:gsub("[^%w%s%-]","")
    slug = slug:gsub("%s+","_")
    return slug
end

local function loadPetImage(name)
    local getAsset = getcustomasset or getsynasset

    if type(writefile) ~= "function"
    or type(getAsset) ~= "function" then
        return nil
    end

    local file = "TGK_QWEX_"..imageSlug(name)..".webp"

    local exists = false

    if type(isfile) == "function" then
        local ok,result = pcall(isfile,file)
        exists = ok and result == true
    end

    if not exists then
        local url = "https://amvgg.com/items/"
            ..imageSlug(name)..".webp"

        local ok,bytes = pcall(function()
            return game:HttpGet(url)
        end)

        if not ok or type(bytes) ~= "string"
        or #bytes < 20 then
            return nil
        end

        local wrote = pcall(writefile,file,bytes)
        if not wrote then return nil end
    end

    local ok,asset = pcall(getAsset,file)

    if ok and type(asset) == "string" then
        return asset
    end

    return nil
end

-- Movable window creator

local function makeWindow(name,titleText,size)
    local frame = make("Frame",gui,{
        Name = name,
        Size = size,
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Active = true,
        Visible = false
    })

    round(frame,10)

    make("UIStroke",frame,{
        Color = C.grey,
        Thickness = 1.2
    })

    local header = make("Frame",frame,{
        Size = UDim2.new(1,0,0,28),
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Active = true
    })

    round(header,9)

    label(
        header,
        titleText,
        UDim2.fromOffset(8,0),
        UDim2.new(1,-16,1,0),
        Enum.Font.GothamBold,
        C.blue,
        11
    )

    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then

            dragFrame = frame
            dragStart = i.Position
            dragOrigin = frame.Position
        end
    end)

    -- Four draggable corner handles

    local corners = {
        UDim2.fromOffset(0,0),
        UDim2.new(1,-17,0,0),
        UDim2.new(0,0,1,-17),
        UDim2.new(1,-17,1,-17)
    }

    for _,position in ipairs(corners) do
        local handle = make("TextButton",frame,{
            Position = position,
            Size = UDim2.fromOffset(17,17),
            BackgroundColor3 = C.bg,
            Text = "•",
            TextColor3 = C.blue,
            TextSize = 12,
            ZIndex = 10
        })

        round(handle,5)

        handle.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then

                dragFrame = frame
                dragStart = i.Position
                dragOrigin = frame.Position
            end
        end)
    end

    return frame
end

-- Result badge

local result = make("Frame",gui,{
    Name = "TGK_RESULT",
    Size = UDim2.fromOffset(154,30),
    BackgroundColor3 = C.green,
    BorderSizePixel = 0,
    Visible = false
})

round(result,9)

local resultText = make("TextLabel",result,{
    Size = UDim2.new(1,0,1,0),
    BackgroundTransparency = 1,
    Text = "FAIR",
    TextColor3 = C.white,
    Font = Enum.Font.GothamBold,
    TextSize = 14
})

-- Main calculator

local main = makeWindow(
    "TGK_MAIN",
    "TGK QWEX | AMVGG CALCULATOR",
    UDim2.fromOffset(390,625)
)

local closeButton = button(
    main,"X",
    UDim2.new(1,-28,0,2),
    UDim2.fromOffset(23,23)
)

local calculatorTab = button(
    main,"CALCULATOR",
    UDim2.fromOffset(7,33),
    UDim2.fromOffset(116,25),
    true
)

local trendingTab = button(
    main,"TRENDING",
    UDim2.fromOffset(127,33),
    UDim2.fromOffset(116,25)
)

local updatesTab = button(
    main,"VALUE UPDATES",
    UDim2.fromOffset(247,33),
    UDim2.fromOffset(136,25)
)

local calcPage = make("Frame",main,{
    Position = UDim2.fromOffset(7,64),
    Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1
})

local trendPage = make("Frame",main,{
    Position = UDim2.fromOffset(7,64),
    Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1,
    Visible = false
})

local updatePage = make("Frame",main,{
    Position = UDim2.fromOffset(7,64),
    Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1,
    Visible = false
})

-- 18 slots for each side

label(
    calcPage,"YOUR OFFER",
    UDim2.fromOffset(2,0),
    UDim2.fromOffset(181,18),
    Enum.Font.GothamBold,C.dark,11
)

label(
    calcPage,"THEIR OFFER",
    UDim2.fromOffset(197,0),
    UDim2.fromOffset(181,18),
    Enum.Font.GothamBold,C.dark,11
)

local function createSlotGrid(parent,name)
    local slots = {}

    for i = 1,18 do
        local col = (i-1)%3
        local row = math.floor((i-1)/3)

        local cell = make("TextButton",parent,{
            Name = name.."Slot"..i,
            Position = UDim2.fromOffset(
                5+col*59,
                5+row*55
            ),
            Size = UDim2.fromOffset(54,50),
            BackgroundColor3 = C.white,
            Text = "+",
            TextColor3 = C.muted,
            Font = Enum.Font.GothamBold,
            TextSize = 18,
            TextWrapped = true
        })

        round(cell,6)

        local picture = make("ImageLabel",cell,{
            Name = "PetImage",
            Position = UDim2.fromOffset(3,2),
            Size = UDim2.fromOffset(48,30),
            BackgroundTransparency = 1,
            Image = "",
            ScaleType = Enum.ScaleType.Fit,
            Visible = false
        })

        local fallback = make("TextLabel",cell,{
            Name = "Fallback",
            Size = UDim2.fromOffset(48,30),
            Position = UDim2.fromOffset(3,2),
            BackgroundTransparency = 1,
            Text = "🐾",
            TextSize = 18,
            Visible = false
        })

        local itemLabel = make("TextLabel",cell,{
            Name = "ItemName",
            Position = UDim2.fromOffset(1,31),
            Size = UDim2.new(1,-2,0,10),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = C.dark,
            Font = Enum.Font.Gotham,
            TextSize = 8,
            TextTruncate = Enum.TextTruncate.AtEnd
        })

        local valueLabel = make("TextLabel",cell,{
            Name = "ItemValue",
            Position = UDim2.fromOffset(1,41),
            Size = UDim2.new(1,-2,0,8),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = C.blue,
            Font = Enum.Font.GothamBold,
            TextSize = 7
        })

        picture.ZIndex = 2
        fallback.ZIndex = 3
        itemLabel.ZIndex = 4
        valueLabel.ZIndex = 4

        slots[i] = {
            button = cell,
            image = picture,
            fallback = fallback,
            name = itemLabel,
            value = valueLabel
        }
    end

    return slots
end

local yourGrid = make("Frame",calcPage,{
    Position = UDim2.fromOffset(0,20),
    Size = UDim2.fromOffset(184,338),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
})

round(yourGrid,8)

local theirGrid = make("Frame",calcPage,{
    Position = UDim2.fromOffset(192,20),
    Size = UDim2.fromOffset(184,338),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
})

round(theirGrid,8)

local yourSlots = createSlotGrid(yourGrid,"YourSlots")
local theirSlots = createSlotGrid(theirGrid,"TheirSlots")

local selectedSide = "you"

local sideButton = button(
    calcPage,"ADDING TO: YOU",
    UDim2.fromOffset(0,364),
    UDim2.fromOffset(184,25),
    true
)

local switchSide = button(
    calcPage,"SWITCH SIDE",
    UDim2.fromOffset(192,364),
    UDim2.fromOffset(184,25)
)

local nameBox = input(
    calcPage,"Pet name / item name",
    UDim2.fromOffset(0,396),
    UDim2.fromOffset(184,27)
)

label(calcPage,"BASE",
    UDim2.fromOffset(192,425),
    UDim2.fromOffset(58,14),
    Enum.Font.GothamBold,C.muted,8)

label(calcPage,"FROST",
    UDim2.fromOffset(256,425),
    UDim2.fromOffset(56,14),
    Enum.Font.GothamBold,C.muted,8)

label(calcPage,"RIDE POT",
    UDim2.fromOffset(318,425),
    UDim2.fromOffset(58,14),
    Enum.Font.GothamBold,C.muted,8)

local baseBox = input(
    calcPage,"0",
    UDim2.fromOffset(192,441),
    UDim2.fromOffset(58,27)
)

local frostBox = input(
    calcPage,"0",
    UDim2.fromOffset(256,441),
    UDim2.fromOffset(56,27)
)

local rpBox = input(
    calcPage,"0",
    UDim2.fromOffset(318,441),
    UDim2.fromOffset(58,27)
)

local addButton = button(
    calcPage,"ADD ITEM TO SELECTED SIDE",
    UDim2.fromOffset(0,475),
    UDim2.fromOffset(376,27),
    true
)

local currencyButton = button(
    calcPage,"COMPARE IN: RIDE POTIONS",
    UDim2.fromOffset(0,507),
    UDim2.fromOffset(376,24)
)

local status = label(
    calcPage,
    "Enter AMVGG values. Tap a filled slot to remove it.",
    UDim2.fromOffset(2,537),
    UDim2.fromOffset(374,14),
    Enum.Font.Gotham,C.muted,9
)

-- Your total window

local yourPanel = makeWindow(
    "TGK_YOUR_TOTAL",
    "YOUR TOTAL",
    UDim2.fromOffset(154,145)
)

local yourTotalText = label(
    yourPanel,
    "Baseless: 0\nFrost: 0\nRide Potions: 0",
    UDim2.fromOffset(8,35),
    UDim2.new(1,-16,0,75),
    Enum.Font.GothamBold,C.dark,10
)

local clearYou = button(
    yourPanel,"CLEAR",
    UDim2.new(1,-52,0,2),
    UDim2.fromOffset(43,22)
)

-- Their total window

local theirPanel = makeWindow(
    "TGK_THEIR_TOTAL",
    "THEIR TOTAL",
    UDim2.fromOffset(154,145)
)

local theirTotalText = label(
    theirPanel,
    "Baseless: 0\nFrost: 0\nRide Potions: 0",
    UDim2.fromOffset(8,35),
    UDim2.new(1,-16,0,75),
    Enum.Font.GothamBold,C.dark,10
)

local clearThem = button(
    theirPanel,"CLEAR",
    UDim2.new(1,-52,0,2),
    UDim2.fromOffset(43,22)
)

-- Draw slots

local function renderSlots(items,slots)
    for i = 1,18 do
        local slot = slots[i]
        local item = items[i]

        if item then
            slot.button.Text = ""
            slot.name.Text = item.name

            local key = selectedCurrency
            slot.value.Text = fmt(item[key]).." "..key:upper()

            slot.fallback.Visible = true
            slot.image.Image = ""
            slot.image.Visible = false

            if item.image then
                slot.image.Image = item.image
                slot.image.Visible = true
                slot.fallback.Visible = false
            end
        else
            slot.button.Text = "+"
            slot.name.Text = ""
            slot.value.Text = ""
            slot.image.Image = ""
            slot.image.Visible = false
            slot.fallback.Visible = false
        end
    end
end

-- Corrected totals: use the actual 18-slot grids.
-- No references to undefined yourList / theirList.

local function updateTotals()
    local baseYou = sum(youItems,"base")
    local frostYou = sum(youItems,"frost")
    local rpYou = sum(youItems,"rp")

    local baseThem = sum(theirItems,"base")
    local frostThem = sum(theirItems,"frost")
    local rpThem = sum(theirItems,"rp")

    yourTotalText.Text =
        "Baseless: "..fmt(baseYou)..
        "\nFrost: "..fmt(frostYou)..
        "\nRide Potions: "..fmt(rpYou)

    theirTotalText.Text =
        "Baseless: "..fmt(baseThem)..
        "\nFrost: "..fmt(frostThem)..
        "\nRide Potions: "..fmt(rpThem)

    renderSlots(youItems,yourSlots)
    renderSlots(theirItems,theirSlots)

    local mine = sum(youItems,selectedCurrency)
    local theirs = sum(theirItems,selectedCurrency)

    local difference = theirs-mine

    if math.abs(difference) < 0.00001 then
        resultText.Text = "FAIR"
        result.BackgroundColor3 = C.green

    elseif difference > 0 then
        resultText.Text =
            "WIN +"..fmt(difference)..
            " "..currencyLabels[selectedCurrency]

        result.BackgroundColor3 = C.green

    else
        resultText.Text =
            "LOSE -"..fmt(math.abs(difference))..
            " "..currencyLabels[selectedCurrency]

        result.BackgroundColor3 = C.red
    end
end

-- Add one item to the selected side

local function addItem()
    local name = nameBox.Text:gsub("^%s+",""):gsub("%s+$","")

    local base = numberFrom(baseBox.Text)
    local frost = numberFrom(frostBox.Text)
    local rp = numberFrom(rpBox.Text)

    if name == "" then
        status.Text = "Enter an item name first."
        return
    end

    if base == nil or frost == nil or rp == nil then
        status.Text = "Enter all 3 values. Use 0 if unknown."
        return
    end

    local items =
        selectedSide == "you" and youItems or theirItems

    if #items >= 18 then
        status.Text = "All 18 slots on this side are full."
        return
    end

    local item = {
        name = name,
        base = base,
        frost = frost,
        rp = rp,
        image = nil
    }

    table.insert(items,item)

    status.Text = "Added "..name..". Loading picture if supported..."

    updateTotals()

    task.spawn(function()
        local image = loadPetImage(name)

        if image then
            item.image = image
            updateTotals()
            status.Text = name.." picture loaded."
        else
            status.Text =
                name.." added. Picture unavailable; paw icon shown."
        end
    end)

    nameBox.Text = ""
    baseBox.Text = ""
    frostBox.Text = ""
    rpBox.Text = ""
end

addButton.Activated:Connect(addItem)

switchSide.Activated:Connect(function()
    selectedSide =
        selectedSide == "you" and "them" or "you"

    sideButton.Text =
        "ADDING TO: "..(selectedSide == "you" and "YOU" or "THEM")
end)

-- Clicking a filled slot removes that item

for i,slot in ipairs(yourSlots) do
    local index = i

    slot.button.Activated:Connect(function()
        if youItems[index] then
            table.remove(youItems,index)
            updateTotals()
        end
    end)
end

for i,slot in ipairs(theirSlots) do
    local index = i

    slot.button.Activated:Connect(function()
        if theirItems[index] then
            table.remove(theirItems,index)
            updateTotals()
        end
    end)
end

clearYou.Activated:Connect(function()
    table.clear(youItems)
    updateTotals()
end)

clearThem.Activated:Connect(function()
    table.clear(theirItems)
    updateTotals()
end)

-- Currency selector

currencyButton.Activated:Connect(function()
    if selectedCurrency == "rp" then
        selectedCurrency = "frost"
    elseif selectedCurrency == "frost" then
        selectedCurrency = "base"
    else
        selectedCurrency = "rp"
    end

    currencyButton.Text =
        "COMPARE IN: "..currencyLabels[selectedCurrency]

    updateTotals()
end)

-- Trending and Value Updates pages

label(
    trendPage,
    "AMVGG TRENDING\n\nSee rising and falling items on the official AMVGG page:\n\nhttps://amvgg.com/trending",
    UDim2.fromOffset(10,12),
    UDim2.new(1,-20,1,-24),
    Enum.Font.GothamBold,C.dark,12
)

label(
    updatePage,
    "AMVGG VALUE UPDATES\n\nSee recent value changes on the official AMVGG page:\n\nhttps://amvgg.com/updates",
    UDim2.fromOffset(10,12),
    UDim2.new(1,-20,1,-24),
    Enum.Font.GothamBold,C.dark,12
)

local function showTab(which)
    calcPage.Visible = which == 1
    trendPage.Visible = which == 2
    updatePage.Visible = which == 3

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
    showTab(1)
end)

trendingTab.Activated:Connect(function()
    showTab(2)
end)

updatesTab.Activated:Connect(function()
    showTab(3)
end)

closeButton.Activated:Connect(function()
    showWindows(false)
end)

-- Drag all windows with mouse or touch

UIS.InputChanged:Connect(function(i)
    if dragFrame and (
        i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = i.Position-dragStart

        dragFrame.Position = UDim2.new(
            dragOrigin.X.Scale,
            dragOrigin.X.Offset+delta.X,
            dragOrigin.Y.Scale,
            dragOrigin.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        dragFrame = nil
    end
end)

-- Rotation hint

local rotateHint = make("Frame",gui,{
    Size = UDim2.fromOffset(240,75),
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    BackgroundColor3 = C.white,
    Visible = false,
    ZIndex = 50
})

round(rotateHint,10)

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
    TextSize = 13,
    TextWrapped = true,
    ZIndex = 51
})

-- Open / hide all panels

local openButton = button(
    gui,"QWEX",
    UDim2.new(1,-58,1,-54),
    UDim2.fromOffset(50,40),
    true
)

local function showWindows(value)
    opened = value

    main.Visible = value
    yourPanel.Visible = value
    theirPanel.Visible = value
    result.Visible = value

    openButton.Text = value and "HIDE" or "QWEX"
end

openButton.Activated:Connect(function()
    showWindows(not opened)
end)

-- Responsive layout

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
    currentCamera = workspace.CurrentCamera
    if not currentCamera then return end

    local viewport = currentCamera.ViewportSize
    local w,h = viewport.X,viewport.Y

    if h > w then
        if opened then
            showWindows(false)
        end

        rotateHint.Visible = true
        openButton.Visible = false
        return
    end

    rotateHint.Visible = false
    openButton.Visible = true

    local totalWidth = 718
    local scale = math.clamp(
        math.min(
            (w-16)/totalWidth,
            (h-70)/625
        ),
        0.35,
        1
    )

    setScale(main,scale)
    setScale(yourPanel,scale)
    setScale(theirPanel,scale)
    setScale(result,scale)

    local startX = (w-totalWidth*scale)/2
    local y = 52

    yourPanel.Position = UDim2.fromOffset(
        startX,y+125*scale
    )

    main.Position = UDim2.fromOffset(
        startX+164*scale,y
    )

    theirPanel.Position = UDim2.fromOffset(
        startX+564*scale,y+125*scale
    )

    result.Position = UDim2.new(
        0.5,-77*scale,
        0,5
    )
end

-- Initial setup

showTab(1)
updateTotals()
responsive()

if currentCamera then
    currentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(responsive)
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    currentCamera = workspace.CurrentCamera

    if currentCamera then
        currentCamera:GetPropertyChangedSignal(
            "ViewportSize"
        ):Connect(responsive)

        responsive()
    end
end)

print("TGK QWEX FIXED")
print("18 YOUR SLOTS + 18 THEIR SLOTS")
print("Manual AMVGG values | No live trade reading")
