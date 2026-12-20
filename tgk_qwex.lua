-- TGK QWEX | 18 SLOT TRADE CALCULATOR
-- Compact white interface | PC + landscape mobile
-- Manual values: enter values exactly as shown by AMVGG.
-- Pet pictures: tries to cache AMVGG WebP images through executor file APIs.
-- This does NOT read the live Adopt Me trade automatically.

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

local youItems, theirItems = {}, {}
local selectedCurrency = "rp"
local currencyLabels = {base = "BASELESS", frost = "FROST", rp = "RIDE POTIONS"}
local opened = false
local dragFrame, dragStart, dragOrigin
local currentCamera = workspace.CurrentCamera

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius)})
end

local function label(parent, textValue, pos, size, font, color, textSize)
    return make("TextLabel", parent, {
        Position = pos, Size = size,
        BackgroundTransparency = 1,
        Text = textValue, TextColor3 = color or C.dark,
        Font = font or Enum.Font.Gotham,
        TextSize = textSize or 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })
end

local function button(parent, textValue, pos, size, filled)
    local b = make("TextButton", parent, {
        Position = pos, Size = size,
        BackgroundColor3 = filled and C.blue or C.bg,
        Text = textValue,
        TextColor3 = filled and C.white or C.blue,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = true
    })
    round(b, 7)
    return b
end

local function input(parent, placeholder, pos, size)
    local t = make("TextBox", parent, {
        Position = pos, Size = size,
        BackgroundColor3 = C.bg,
        TextColor3 = C.dark,
        PlaceholderColor3 = C.muted,
        PlaceholderText = placeholder,
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        ClearTextOnFocus = false
    })
    round(t, 7)
    return t
end

local function numberFrom(textValue)
    local n = tonumber(tostring(textValue or ""):gsub(",", "."))
    if n and n >= 0 then return n end
    return nil
end

local function fmt(n)
    return string.format("%.4f", n):gsub("0+$", ""):gsub("%.$", "")
end

local function sum(items, key)
    local n = 0
    for _, item in ipairs(items) do n += item[key] or 0 end
    return n
end

-- Optional image cache. Roblox ImageLabel normally expects Roblox-hosted
-- image assets; external AMVGG WebP files need executor custom-asset support.
local function imageSlug(name)
    local slug = name:gsub("&", "and"):gsub("[’']", "")
    slug = slug:gsub("[^%w%s%-]", ""):gsub("%s+", "_")
    return slug
end

local function loadPetImage(name)
    local getAsset = getcustomasset or getsynasset
    if type(writefile) ~= "function" or type(getAsset) ~= "function" then
        return nil
    end

    local file = "TGK_QWEX_" .. imageSlug(name) .. ".webp"

    local exists = false
    if type(isfile) == "function" then
        local ok, result = pcall(isfile, file)
        exists = ok and result == true
    end

    if not exists then
        local url = "https://amvgg.com/items/" .. imageSlug(name) .. ".webp"
        local ok, bytes = pcall(function() return game:HttpGet(url) end)
        if not ok or type(bytes) ~= "string" or #bytes < 20 then
            return nil
        end
        local wrote = pcall(writefile, file, bytes)
        if not wrote then return nil end
    end

    local ok, asset = pcall(getAsset, file)
    if ok and type(asset) == "string" then return asset end
    return nil
end

local function makeWindow(name, titleText, size)
    local frame = make("Frame", gui, {
        Name = name, Size = size,
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Active = true,
        Visible = false
    })
    round(frame, 10)
    make("UIStroke", frame, {Color = C.grey, Thickness = 1.2})

    local header = make("Frame", frame, {
        Size = UDim2.new(1,0,0,28),
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
        Active = true
    })
    round(header, 9)
    label(header, titleText, UDim2.fromOffset(8,0), UDim2.new(1,-16,1,0), Enum.Font.GothamBold, C.blue, 11)

    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragFrame, dragStart, dragOrigin = frame, i.Position, frame.Position
        end
    end)

    return frame
end

-- RESULT badge above the three panels
local result = make("Frame", gui, {
    Name = "TGK_RESULT", Size = UDim2.fromOffset(154,30),
    BackgroundColor3 = C.green, BorderSizePixel = 0, Visible = false
})
round(result, 9)
local resultText = make("TextLabel", result, {
    Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
    Text = "FAIR", TextColor3 = C.white,
    Font = Enum.Font.GothamBold, TextSize = 14
})

-- MAIN calculator window
local main = makeWindow("TGK_MAIN", "TGK QWEX | AMVGG CALCULATOR", UDim2.fromOffset(390,625))
local closeButton = button(main, "X", UDim2.new(1,-28,0,2), UDim2.fromOffset(23,23))

local calculatorTab = button(main, "CALCULATOR", UDim2.fromOffset(7,33), UDim2.fromOffset(116,25), true)
local trendingTab = button(main, "TRENDING", UDim2.fromOffset(127,33), UDim2.fromOffset(116,25))
local updatesTab = button(main, "VALUE UPDATES", UDim2.fromOffset(247,33), UDim2.fromOffset(136,25))

local calcPage = make("Frame", main, {
    Position = UDim2.fromOffset(7,64), Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1
})
local trendPage = make("Frame", main, {
    Position = UDim2.fromOffset(7,64), Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1, Visible = false
})
local updatePage = make("Frame", main, {
    Position = UDim2.fromOffset(7,64), Size = UDim2.new(1,-14,1,-71),
    BackgroundTransparency = 1, Visible = false
})

-- 36 total trade-like cells: 18 YOUR + 18 THEIR (3 columns x 6 rows)
label(calcPage, "YOUR OFFER", UDim2.fromOffset(2,0), UDim2.fromOffset(181,18), Enum.Font.GothamBold, C.dark, 11)
label(calcPage, "THEIR OFFER", UDim2.fromOffset(197,0), UDim2.fromOffset(181,18), Enum.Font.GothamBold, C.dark, 11)

local function createSlotGrid(parent, name)
    local slots = {}
    for i=1,18 do
        local col = (i-1)%3
        local row = math.floor((i-1)/3)
        local cell = make("TextButton", parent, {
            Name = name .. "Slot" .. i,
            Position = UDim2.fromOffset(5+col*59,5+row*55),
            Size = UDim2.fromOffset(54,50),
            BackgroundColor3 = C.white,
            Text = "+", TextColor3 = C.muted,
            Font = Enum.Font.GothamBold, TextSize = 18,
            TextWrapped = true
        })
        round(cell, 6)
        local picture = make("ImageLabel", cell, {
            Name = "PetImage", Position = UDim2.fromOffset(3,2),
            Size = UDim2.fromOffset(48,34),
            BackgroundTransparency = 1,
            Image = "", ScaleType = Enum.ScaleType.Fit,
            Visible = false
        })
        local fallback = make("TextLabel", cell, {
            Name = "Fallback", Size = UDim2.fromOffset(48,34),
            Position = UDim2.fromOffset(3,2), BackgroundTransparency = 1,
            Text = "🐾", TextSize = 20, Visible = false
        })
        local itemLabel = make("TextLabel", cell, {
            Name = "ItemName", Position = UDim2.fromOffset(1,35),
            Size = UDim2.new(1,-2,0,13), BackgroundTransparency = 1,
            Text = "", TextColor3 = C.dark,
            Font = Enum.Font.Gotham, TextSize = 8,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
        picture.ZIndex = 2
        fallback.ZIndex = 3
        itemLabel.ZIndex = 4
        slots[i] = {button=cell, image=picture, fallback=fallback, name=itemLabel}
    end
    return slots
end

local yourGrid = make("Frame", calcPage, {
    Position = UDim2.fromOffset(0,20), Size = UDim2.fromOffset(184,338),
    BackgroundColor3 = C.bg, BorderSizePixel = 0
})
round(yourGrid, 8)
local theirGrid = make("Frame", calcPage, {
    Position = UDim2.fromOffset(192,20), Size = UDim2.fromOffset(184,338),
    BackgroundColor3 = C.bg, BorderSizePixel = 0
})
round(theirGrid, 8)
local yourSlots = createSlotGrid(yourGrid, "YourSlots")
local theirSlots = createSlotGrid(theirGrid, "TheirSlots")

local selectedSide = "you"
local sideButton = button(calcPage, "ADDING TO: YOU", UDim2.fromOffset(0,364), UDim2.fromOffset(184,25), true)
local switchSide = button(calcPage, "SWITCH SIDE", UDim2.fromOffset(192,364), UDim2.fromOffset(184,25))
local nameBox = input(calcPage, "Pet name (e.g. Crocodile)", UDim2.fromOffset(0,396), UDim2.fromOffset(184,27))
label(calcPage, "BASE", UDim2.fromOffset(192,425), UDim2.fromOffset(58,14), Enum.Font.GothamBold, C.muted, 8)
label(calcPage, "FROST", UDim2.fromOffset(256,425), UDim2.fromOffset(56,14), Enum.Font.GothamBold, C.muted, 8)
label(calcPage, "RIDE POT", UDim2.fromOffset(318,425), UDim2.fromOffset(58,14), Enum.Font.GothamBold, C.muted, 8)
local baseBox = input(calcPage, "0", UDim2.fromOffset(192,441), UDim2.fromOffset(58,27))
local frostBox = input(calcPage, "0", UDim2.fromOffset(256,441), UDim2.fromOffset(56,27))
local rpBox = input(calcPage, "0", UDim2.fromOffset(318,441), UDim2.fromOffset(58,27))
local addButton = button(calcPage, "ADD ITEM TO SELECTED SIDE", UDim2.fromOffset(0,475), UDim2.fromOffset(376,27), true)
local status = label(calcPage, "Enter AMVGG values; tap a filled slot to remove it.", UDim2.fromOffset(2,537), UDim2.fromOffset(374,14), Enum.Font.Gotham, C.muted, 9)

-- TOTAL PANELS
local yourPanel = makeWindow("TGK_YOUR_TOTAL", "YOUR TOTAL", UDim2.fromOffset(154,115))
local yourTotalText = label(yourPanel, "Baseless  0\nFrost  0\nRide Potions  0", UDim2.fromOffset(8,35), UDim2.new(1,-16,0,64), Enum.Font.GothamBold, C.dark, 10)
local clearYou = button(yourPanel, "CLEAR", UDim2.new(1,-52,0,2), UDim2.fromOffset(43,22))

local theirPanel = makeWindow("TGK_THEIR_TOTAL", "THEIR TOTAL", UDim2.fromOffset(154,115))
local theirTotalText = label(theirPanel, "Baseless  0\nFrost  0\nRide Potions  0", UDim2.fromOffset(8,35), UDim2.new(1,-16,0,64), Enum.Font.GothamBold, C.dark, 10)
local clearThem = button(theirPanel, "CLEAR", UDim2.new(1,-52,0,2), UDim2.fromOffset(43,22))

-- List item rendering
local function renderSlots(items, slots, side)
    for i=1,18 do
        local slot = slots[i]
        local item = items[i]
        if item then
            slot.button.Text = ""
            slot.name.Text = item.name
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
            slot.image.Image = ""
            slot.image.Visible = false
            slot.fallback.Visible = false
        end
    end
end

local function updateTotals()
    yourTotalText.Text = "Baseless  "..fmt(sum(youItems,"base"))..
        "\nFrost  "..fmt(sum(youItems,"frost"))..
        "\nRide Potions  "..fmt(sum(youItems,"rp"))
    theirTotalText.Text = "Baseless  "..fmt(sum(theirItems,"base"))..
        "\nFrost  "..fmt(sum(theirItems,"frost"))..
        "\nRide Potions  "..fmt(sum(theirItems,"rp"))

    renderSlots(youItems,yourSlots,"you")
    renderSlots(theirItems,theirSlots,"them")

    local mine = sum(youItems, selectedCurrency)
    local theirs = sum(theirItems, selectedCurrency)
    local diff = theirs - mine
    if math.abs(diff) < 0.00001 then
        resultText.Text = "FAIR"
        result.BackgroundColor3 = C.green
    elseif diff > 0 then
        resultText.Text = "WIN +"..fmt(diff).." "..currencyLabels[selectedCurrency]
        result.BackgroundColor3 = C.green
    else
        resultText.Text = "LOSE -"..fmt(math.abs(diff)).." "..currencyLabels[selectedCurrency]
        result.BackgroundColor3 = C.red
    end
end

local function addItem()
    local name = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    local base = numberFrom(baseBox.Text)
    local frost = numberFrom(frostBox.Text)
    local rp = numberFrom(rpBox.Text)
    if name == "" then status.Text = "Type a pet name first." return end
    if not base or not frost or not rp then
        status.Text = "Enter all three values. Use 0 if unknown."
        return
    end

    local items = selectedSide == "you" and youItems or theirItems
    if #items >= 18 then status.Text = "All 18 slots are full on this side." return end

    local item = {name=name, base=base, frost=frost, rp=rp, image=nil}
    table.insert(items,item)
    status.Text = "Added "..name..". Loading pet picture if supported..."
    updateTotals()

    task.spawn(function()
        local image = loadPetImage(name)
        if image then
            item.image = image
            updateTotals()
            status.Text = name.." added with picture."
        else
            status.Text = name.." added; image cache unavailable, showing paw placeholder."
        end
    end)
    nameBox.Text,baseBox.Text,frostBox.Text,rpBox.Text = "","","",""
end

addButton.Activated:Connect(addItem)
switchSide.Activated:Connect(function()
    selectedSide = selectedSide == "you" and "them" or "you"
    sideButton.Text = "ADDING TO: "..(selectedSide == "you" and "YOU" or "THEM")
end)

for i,slot in ipairs(yourSlots) do
    slot.button.Activated:Connect(function()
        if youItems[i] then table.remove(youItems,i); updateTotals() end
    end)
end
for i,slot in ipairs(theirSlots) do
    slot.button.Activated:Connect(function()
        if theirItems[i] then table.remove(theirItems,i); updateTotals() end
    end)
end

clearYou.Activated:Connect(function() table.clear(youItems); updateTotals() end)
clearThem.Activated:Connect(function() table.clear(theirItems); updateTotals() end)

local currencyButton = button(calcPage, "COMPARE IN: RIDE POTIONS", UDim2.fromOffset(0,507), UDim2.fromOffset(376,24))
currencyButton.Activated:Connect(function()
    if selectedCurrency == "rp" then selectedCurrency = "frost"
    elseif selectedCurrency == "frost" then selectedCurrency = "base"
    else selectedCurrency = "rp" end
    currencyButton.Text = "COMPARE IN: "..currencyLabels[selectedCurrency]
    updateTotals()
end)

-- Trending and updates pages show direct official pages.
label(trendPage, "AMVGG TRENDING\n\nSee items gaining or losing value on the official AMVGG page:\n\nhttps://amvgg.com/trending", UDim2.fromOffset(10,12), UDim2.new(1,-20,1,-24), Enum.Font.GothamBold, C.dark, 12)
label(updatePage, "AMVGG VALUE UPDATES\n\nSee the official value history and recent changes:\n\nhttps://amvgg.com/updates", UDim2.fromOffset(10,12), UDim2.new(1,-20,1,-24), Enum.Font.GothamBold, C.dark, 12)

local function showTab(which)
    calcPage.Visible = which == 1
    trendPage.Visible = which == 2
    updatePage.Visible = which == 3
    calculatorTab.BackgroundColor3 = which == 1 and C.blue or C.bg
    trendingTab.BackgroundColor3 = which == 2 and C.blue or C.bg
    updatesTab.BackgroundColor3 = which == 3 and C.blue or C.bg
    calculatorTab.TextColor3 = which == 1 and C.white or C.blue
    trendingTab.TextColor3 = which == 2 and C.white or C.blue
    updatesTab.TextColor3 = which == 3 and C.white or C.blue
end
calculatorTab.Activated:Connect(function() showTab(1) end)
trendingTab.Activated:Connect(function() showTab(2) end)
updatesTab.Activated:Connect(function() showTab(3) end)
closeButton.Activated:Connect(function()
    main.Visible = false
end)

-- Drag any window by its header. Touch and mouse supported.
UIS.InputChanged:Connect(function(i)
    if dragFrame and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local delta = i.Position - dragStart
        dragFrame.Position = UDim2.new(
            dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X,
            dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y
        )
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragFrame = nil
    end
end)

-- Responsive landscape arrangement: panels shrink to fit.
local rotateHint = make("Frame", gui, {
    Size = UDim2.fromOffset(240,75), AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5), BackgroundColor3 = C.white,
    Visible = false, ZIndex = 50
})
round(rotateHint, 10)
make("UIStroke", rotateHint, {Color = C.blue, Thickness = 2})
make("TextLabel", rotateHint, {
    Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
    Text = "TGK QWEX\nПоверни телефон горизонтально",
    TextColor3 = C.blue, Font = Enum.Font.GothamBold,
    TextSize = 13, TextWrapped = true, ZIndex = 51
})

local function setScale(frame, value)
    local s = frame:FindFirstChildOfClass("UIScale")
    if not s then s = make("UIScale", frame, {Scale = 1}) end
    s.Scale = value
end

local openButton = button(gui, "QWEX", UDim2.new(1,-58,1,-54), UDim2.fromOffset(50,40), true)
local function showWindows(value)
    opened = value
    main.Visible = value
    yourPanel.Visible = value
    theirPanel.Visible = value
    result.Visible = value
    openButton.Text = value and "HIDE" or "QWEX"
end
openButton.Activated:Connect(function() showWindows(not opened) end)

local function responsive()
    currentCamera = workspace.CurrentCamera
    if not currentCamera then return end
    local viewport = currentCamera.ViewportSize
    local w,h = viewport.X,viewport.Y
    if h > w then
        if opened then showWindows(false) end
        rotateHint.Visible = true
        openButton.Visible = false
        return
    end
    rotateHint.Visible = false
    openButton.Visible = true

    local scale = math.clamp(math.min((w-16)/730,(h-70)/640),0.48,1)
    setScale(main,scale)
    setScale(yourPanel,scale)
    setScale(theirPanel,scale)
    setScale(result,scale)

    local fullWidth = 154 + 10 + 390 + 10 + 154
    local startX = (w-fullWidth*scale)/2
    local y = 52
    yourPanel.Position = UDim2.fromOffset(startX,y+125*scale)
    main.Position = UDim2.fromOffset(startX+164*scale,y)
    theirPanel.Position = UDim2.fromOffset(startX+564*scale,y+125*scale)
    result.Position = UDim2.new(0.5,-77*scale,0,7)
end

responsive()
if currentCamera then
    currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    currentCamera = workspace.CurrentCamera
    if currentCamera then
        currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive)
        responsive()
    end
end)

showTab(1)
updateTotals()
print("TGK QWEX LOADED: 18 YOUR SLOTS + 18 THEIR SLOTS")

