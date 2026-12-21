-- GRAND MALL gameplay server script
-- Add this as a normal Script under ServerScriptService in Modern Studio.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local playerStore = DataStoreService:GetDataStore("GrandMallPlayerData_v2")
local mall = workspace:WaitForChild("GrandMall")

local DEFAULT_CASH = 1500
local AUTOSAVE_SECONDS = 60

local function getCash(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Cash")
end

local function getOwnedShopIds(player)
    local owned = {}
    for _, shop in ipairs(mall:GetChildren()) do
        if shop:IsA("Model") then
            local owner = shop:FindFirstChild("OwnerUserId")
            local shopId = shop:GetAttribute("ShopId")
            if owner and owner.Value == tostring(player.UserId) and typeof(shopId) == "number" then
                table.insert(owned, shopId)
            end
        end
    end
    return owned
end

local function savePlayer(player)
    local cash = getCash(player)
    if not cash then return end
    local data = { Cash = cash.Value, OwnedShops = getOwnedShopIds(player) }
    local ok, err = pcall(function()
        playerStore:SetAsync("u_" .. player.UserId, data)
    end)
    if not ok then warn("GrandMall save failed for "..player.Name..": "..tostring(err)) end
end

local function startIncome(shop, player)
    local owner = shop:FindFirstChild("OwnerUserId")
    local income = shop:GetAttribute("Income") or 35
    task.spawn(function()
        while owner and owner.Value == tostring(player.UserId) and player.Parent do
            task.wait(10)
            if owner.Value ~= tostring(player.UserId) or not player.Parent then break end
            local cash = getCash(player)
            if cash then cash.Value += income end
        end
    end)
end

local function connectShop(shop)
    local owner = shop:FindFirstChild("OwnerUserId")
    local desk = shop:FindFirstChild("ClaimDesk")
    local prompt = desk and desk:FindFirstChild("ShopPrompt")
    if not owner or not prompt then return end

    local price = shop:GetAttribute("Price") or 500
    prompt.Triggered:Connect(function(player)
        if owner.Value ~= "" then return end
        local cash = getCash(player)
        if not cash or cash.Value < price then
            prompt.ActionText = "Need $" .. price
            return
        end
        cash.Value -= price
        owner.Value = tostring(player.UserId)
        prompt.Enabled = false
        startIncome(shop, player)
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

    local savedData
    local ok, err = pcall(function()
        savedData = playerStore:GetAsync("u_" .. player.UserId)
    end)
    if ok and typeof(savedData) == "table" then
        if typeof(savedData.Cash) == "number" then cash.Value = savedData.Cash end
        if typeof(savedData.OwnedShops) == "table" then
            local ownedLookup = {}
            for _, id in ipairs(savedData.OwnedShops) do ownedLookup[id] = true end
            for _, shop in ipairs(mall:GetChildren()) do
                local id = shop:GetAttribute("ShopId")
                local owner = shop:FindFirstChild("OwnerUserId")
                local prompt = shop:FindFirstChild("ClaimDesk") and shop.ClaimDesk:FindFirstChild("ShopPrompt")
                if owner and ownedLookup[id] then
                    owner.Value = tostring(player.UserId)
                    if prompt then prompt.Enabled = false end
                    startIncome(shop, player)
                end
            end
        end
    elseif not ok then
        warn("GrandMall load failed for "..player.Name..": "..tostring(err))
    end
end

for _, shop in ipairs(mall:GetChildren()) do
    if shop:IsA("Model") and shop:FindFirstChild("OwnerUserId") then connectShop(shop) end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(savePlayer)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

task.spawn(function()
    while true do
        task.wait(AUTOSAVE_SECONDS)
        for _, player in ipairs(Players:GetPlayers()) do savePlayer(player) end
    end
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do savePlayer(player) end
end)

print("GrandMall gameplay loaded: cash, shop claims, passive income, cash/shop saving.")
