-- GRAND MALL COMPLETE RUNTIME
-- This Script is embedded inside the GrandMall model. If the importer strips scripts,
-- place this file as a Script under ServerScriptService after importing the model.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local mall = script.Parent
local npcFolder = mall:FindFirstChild("NPCs") or Instance.new("Folder")
npcFolder.Name = "NPCs"
npcFolder.Parent = mall

local PLAYER_STORE
local SHOP_STORE
pcall(function()
    PLAYER_STORE = DataStoreService:GetDataStore("GrandMallPlayers_v3")
    SHOP_STORE = DataStoreService:GetDataStore("GrandMallShops_v3")
end)

local DEFAULT_CASH = 1500
local random = Random.new()

local function findPart(name)
    return mall:FindFirstChild(name, true)
end

local function addLabel(part, caption, color)
    if not part or part:FindFirstChild("MallLabel") then return end
    local gui = Instance.new("SurfaceGui")
    gui.Name = "MallLabel"
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 35
    gui.Parent = part
    local text = Instance.new("TextLabel")
    text.BackgroundTransparency = 1
    text.Size = UDim2.fromScale(1,1)
    text.Text = caption
    text.TextScaled = true
    text.Font = Enum.Font.GothamBold
    text.TextColor3 = color or Color3.new(1,1,1)
    text.TextStrokeTransparency = 0.35
    text.Parent = gui
end

addLabel(findPart("EXTRA_PoliceStationSign"), "POLICE", Color3.new(1,1,1))
addLabel(findPart("EXTRA_InfoSign"), "INFORMATION", Color3.new(1,1,1))
addLabel(findPart("EXTRA_FoodCounterTop_1"), "FOOD COURT", Color3.new(0.2,0.2,0.2))
addLabel(findPart("EXTRA_CinemaSign"), "CINEMA", Color3.new(1,1,1))
addLabel(findPart("EXTRA_ArcadeSign"), "ARCADE", Color3.new(1,1,1))
addLabel(findPart("EXTRA_ClinicSign"), "FIRST AID", Color3.new(1,1,1))
addLabel(findPart("EXTRA_PrayerRoomSign"), "PRAYER ROOM", Color3.new(1,1,1))
addLabel(findPart("EXTRA_RestroomSign"), "RESTROOMS", Color3.new(1,1,1))
addLabel(findPart("EXTRA_FamilyRoomSign"), "FAMILY ROOM", Color3.new(1,1,1))

-- Simple block-style R6 NPC with a real Humanoid and Motor6D joints.
local function createNPC(name, role, position, shirtColor, pantsColor, skinColor)
    local m = Instance.new("Model")
    m.Name = name
    local function bodyPart(partName, size, offset, color, transparency)
        local p = Instance.new("Part")
        p.Name = partName
        p.Size = size
        p.CFrame = CFrame.new(position + offset)
        p.Color = color
        p.Material = Enum.Material.SmoothPlastic
        p.Anchored = false
        p.CanCollide = (partName == "Left Leg" or partName == "Right Leg")
        p.Transparency = transparency or 0
        p.Parent = m
        return p
    end
    local root = bodyPart("HumanoidRootPart", Vector3.new(2,2,1), Vector3.new(0,0,0), Color3.new(1,1,1), 1)
    root.CanCollide = false
    local torso = bodyPart("Torso", Vector3.new(2,2,1), Vector3.new(0,0,0), shirtColor)
    local head = bodyPart("Head", Vector3.new(2,1,1), Vector3.new(0,1.5,0), skinColor)
    local la = bodyPart("Left Arm", Vector3.new(1,2,1), Vector3.new(-1.5,0,0), shirtColor)
    local ra = bodyPart("Right Arm", Vector3.new(1,2,1), Vector3.new(1.5,0,0), shirtColor)
    local ll = bodyPart("Left Leg", Vector3.new(1,2,1), Vector3.new(-0.5,-2,0), pantsColor)
    local rl = bodyPart("Right Leg", Vector3.new(1,2,1), Vector3.new(0.5,-2,0), pantsColor)

    local function motor(nameM, p0, p1, c0, c1)
        local joint = Instance.new("Motor6D")
        joint.Name = nameM
        joint.Part0 = p0
        joint.Part1 = p1
        joint.C0 = c0
        joint.C1 = c1
        joint.Parent = p0
    end
    motor("RootJoint", root, torso, CFrame.new(), CFrame.new())
    motor("Neck", torso, head, CFrame.new(0,1,0), CFrame.new(0,-0.5,0))
    motor("Left Shoulder", torso, la, CFrame.new(-1,0.5,0), CFrame.new(0.5,0.5,0))
    motor("Right Shoulder", torso, ra, CFrame.new(1,0.5,0), CFrame.new(-0.5,0.5,0))
    motor("Left Hip", torso, ll, CFrame.new(-0.5,-1,0), CFrame.new(0,1,0))
    motor("Right Hip", torso, rl, CFrame.new(0.5,-1,0), CFrame.new(0,1,0))

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.DisplayName = name
    humanoid.WalkSpeed = (role == "Security" or role == "Police") and 10 or 8
    humanoid.Parent = m

    m.PrimaryPart = root
    m.Parent = npcFolder
    m:PivotTo(CFrame.new(position))
    pcall(function() root:SetNetworkOwner(nil) end)

    local tag = Instance.new("BillboardGui")
    tag.Name = "RoleTag"
    tag.Size = UDim2.fromOffset(150,34)
    tag.StudsOffset = Vector3.new(0,2.5,0)
    tag.AlwaysOnTop = true
    tag.Parent = head
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 0.25
    t.BackgroundColor3 = Color3.fromRGB(25,35,50)
    t.Size = UDim2.fromScale(1,1)
    t.Text = role .. " - " .. name
    t.TextScaled = true
    t.Font = Enum.Font.GothamBold
    t.TextColor3 = Color3.new(1,1,1)
    t.Parent = tag

    if role == "Police" then
        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = "Talk"
        prompt.ObjectText = "Police Officer"
        prompt.HoldDuration = 0.2
        prompt.MaxActivationDistance = 10
        prompt.Parent = head
        prompt.Triggered:Connect(function(player)
            local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
            if cash then
                -- Friendly roleplay interaction only; no combat or penalties.
                cash.Value += 10
            end
        end)
    end
    return m, humanoid
end

local groundWaypoints = {
    Vector3.new(-35,5,42), Vector3.new(0,5,40), Vector3.new(35,5,42),
    Vector3.new(-35,5,5), Vector3.new(0,5,8), Vector3.new(35,5,5),
    Vector3.new(-25,5,-25), Vector3.new(25,5,-25), Vector3.new(0,5,-40),
    Vector3.new(-5,5,52), Vector3.new(5,5,52)
}

local function wander(humanoid, points, minWait, maxWait)
    task.spawn(function()
        while humanoid.Parent and humanoid.Health > 0 do
            local destination = points[random:NextInteger(1,#points)]
            humanoid:MoveTo(destination)
            task.wait(random:NextNumber(minWait,maxWait))
        end
    end)
end

local customers = {
    {"Customer_Alya","Customer",Color3.fromRGB(175,95,150),Color3.fromRGB(45,55,85)},
    {"Customer_Omar","Customer",Color3.fromRGB(60,125,185),Color3.fromRGB(50,55,65)},
    {"Customer_Nora","Customer",Color3.fromRGB(80,150,110),Color3.fromRGB(65,50,80)},
    {"Customer_Salem","Customer",Color3.fromRGB(170,120,65),Color3.fromRGB(45,60,75)},
    {"Customer_Lina","Customer",Color3.fromRGB(145,90,175),Color3.fromRGB(55,65,85)},
    {"Customer_Fahad","Customer",Color3.fromRGB(65,125,145),Color3.fromRGB(45,50,60)},
    {"Customer_Maha","Customer",Color3.fromRGB(195,110,125),Color3.fromRGB(60,55,75)},
    {"Customer_Khalid","Customer",Color3.fromRGB(75,110,175),Color3.fromRGB(55,55,65)}
}
for i, data in ipairs(customers) do
    local pos = Vector3.new(-24 + (i%4)*16, 5, 38 + math.floor((i-1)/4)*-17)
    local npc, hum = createNPC(data[1], data[2], pos, data[3], data[4], Color3.fromRGB(210,170,135))
    wander(hum, groundWaypoints, 5, 11)
end

-- Employees remain near food counters and store service areas.
for i=1,4 do
    local x = -24 + (i-1)*16
    local npc = createNPC("Employee_"..i, "Employee", Vector3.new(x,5,-54), Color3.fromRGB(40,115,125), Color3.fromRGB(45,55,65), Color3.fromRGB(205,165,130))
end

-- Security patrol the two entrances and central walkway.
local securityRoute = {Vector3.new(-30,5,50),Vector3.new(-30,5,10),Vector3.new(0,5,10),Vector3.new(30,5,10),Vector3.new(30,5,50)}
for i=1,2 do
    local npc, hum = createNPC("Security_"..i, "Security", Vector3.new(i==1 and -28 or 28,5,48), Color3.fromRGB(35,45,65), Color3.fromRGB(35,40,50), Color3.fromRGB(195,155,120))
    wander(hum, securityRoute, 4, 7)
end

-- Police officers stand at the station and the mall entrance.
local policeRoute = {Vector3.new(118,3.5,85),Vector3.new(0,5,55),Vector3.new(0,5,35),Vector3.new(118,3.5,75)}
for i=1,2 do
    local npc, hum = createNPC("Police_Officer_"..i, "Police", Vector3.new(i==1 and 118 or 8, i==1 and 3.5 or 5, i==1 and 82 or 55), Color3.fromRGB(30,65,135), Color3.fromRGB(25,35,65), Color3.fromRGB(205,165,130))
    -- Police NPCs stay at their post; players can talk to them for a small roleplay bonus.
end

-- Shop ownership / cash / passive income. The claim desks are the original shop parts.
local function getCash(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Cash")
end

local incomeRunning = {}
local function startIncome(player, shopId, income)
    local key = tostring(player.UserId)..":"..tostring(shopId)
    if incomeRunning[key] then return end
    incomeRunning[key] = true
    task.spawn(function()
        while player.Parent and incomeRunning[key] do
            task.wait(10)
            local cash = getCash(player)
            if cash then cash.Value += income end
        end
        incomeRunning[key] = nil
    end)
end

local function savePlayer(player)
    if not PLAYER_STORE then return end
    local cash = getCash(player)
    if not cash then return end
    local owned = {}
    for id=1,16 do
        local part = findPart("Shop"..id.."_ClaimDesk")
        if part and part:GetAttribute("OwnerUserId") == player.UserId then
            table.insert(owned,id)
        end
    end
    pcall(function()
        PLAYER_STORE:SetAsync("u_"..player.UserId, {Cash=cash.Value, OwnedShops=owned})
    end)
end

local function setupPlayer(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = DEFAULT_CASH
    cash.Parent = stats

    if PLAYER_STORE then
        local ok, data = pcall(function() return PLAYER_STORE:GetAsync("u_"..player.UserId) end)
        if ok and type(data) == "table" and type(data.Cash) == "number" then
            cash.Value = data.Cash
        end
    end

    for id=1,16 do
        local desk = findPart("Shop"..id.."_ClaimDesk")
        if desk then
            local price = id <= 8 and 500 or 900
            local income = id <= 8 and 35 or 60
            local prompt = desk:FindFirstChild("ShopPrompt") or Instance.new("ProximityPrompt")
            prompt.Name = "ShopPrompt"
            prompt.ActionText = "Buy Shop - $"..price
            prompt.ObjectText = "Shop "..id
            prompt.HoldDuration = 0.6
            prompt.MaxActivationDistance = 12
            prompt.Parent = desk

            local globalOwner
            if SHOP_STORE then
                local ok, value = pcall(function() return SHOP_STORE:GetAsync("shop_"..id) end)
                if ok then globalOwner = value end
            end
            if globalOwner then desk:SetAttribute("OwnerUserId", globalOwner) end
            if desk:GetAttribute("OwnerUserId") == player.UserId then
                prompt.Enabled = false
                startIncome(player,id,income)
            end

            if not prompt:GetAttribute("Connected") then
                prompt:SetAttribute("Connected",true)
                prompt.Triggered:Connect(function(buyer)
                    local buyerCash = getCash(buyer)
                    if not buyerCash then return end
                    local currentOwner = desk:GetAttribute("OwnerUserId")
                    if currentOwner and currentOwner ~= buyer.UserId then
                        prompt.ActionText = "Already Owned"
                        return
                    end
                    if currentOwner == buyer.UserId then
                        prompt.ActionText = "Your Shop"
                        return
                    end
                    if buyerCash.Value < price then
                        prompt.ActionText = "Need $"..price
                        return
                    end
                    local reserved = false
                    if SHOP_STORE then
                        local ok, newOwner = pcall(function()
                            return SHOP_STORE:UpdateAsync("shop_"..id,function(old)
                                if old == nil or old == buyer.UserId then return buyer.UserId end
                                return old
                            end)
                        end)
                        reserved = ok and newOwner == buyer.UserId
                    else
                        reserved = true
                    end
                    if not reserved then
                        prompt.ActionText = "Already Owned"
                        return
                    end
                    buyerCash.Value -= price
                    desk:SetAttribute("OwnerUserId",buyer.UserId)
                    prompt.Enabled = false
                    prompt.ActionText = "Your Shop"
                    startIncome(buyer,id,income)
                    savePlayer(buyer)
                end)
            end
        end
    end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    for key in pairs(incomeRunning) do
        if key:sub(1,#tostring(player.UserId)+1) == tostring(player.UserId)..":" then
            incomeRunning[key] = nil
        end
    end
end)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer,player)
end

task.spawn(function()
    while true do
        task.wait(60)
        for _, player in ipairs(Players:GetPlayers()) do savePlayer(player) end
    end
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do savePlayer(player) end
end)

print("GrandMall complete runtime ready: NPCs, employees, security, police, shops, cash and saving.")
