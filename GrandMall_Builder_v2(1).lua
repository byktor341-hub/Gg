-- GRAND MALL: map builder for Modern Studio / Roblox Luau
-- Run this as an edit-time build script in the script-running tool provided by your studio app.
-- It builds the map only. Add GrandMall_Gameplay.server.lua as a separate Server Script.

local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")
local Lighting = game:GetService("Lighting")

local OLD = Workspace:FindFirstChild("GrandMall")
if OLD then OLD:Destroy() end
local oldGame = ServerScriptService:FindFirstChild("GrandMallGame")
if oldGame then oldGame:Destroy() end

local mall = Instance.new("Folder")
mall.Name = "GrandMall"
mall.Parent = Workspace

local function part(parent, name, size, cf, color, material, transparency)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Color = color or Color3.fromRGB(220,220,220)
    p.Material = material or Enum.Material.SmoothPlastic
    p.Transparency = transparency or 0
    p.Parent = parent
    return p
end

local function label(parent, text, face, color)
    local gui = Instance.new("SurfaceGui")
    gui.Face = face or Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 45
    gui.Parent = parent
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1,1)
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextScaled = true
    t.Font = Enum.Font.GothamBold
    t.TextColor3 = color or Color3.fromRGB(255,255,255)
    t.TextStrokeTransparency = 0.35
    t.Parent = gui
end

local function neonLine(name, size, cf, color)
    return part(mall, name, size, cf, color, Enum.Material.Neon)
end

-- Main dimensions: 180 x 130 studs, two levels around a central atrium.
local floor1Y, floor2Y = 1, 27
local floorColor = Color3.fromRGB(226,225,218)
local wallColor = Color3.fromRGB(238,237,231)
local dark = Color3.fromRGB(38,45,55)
local glass = Color3.fromRGB(140,210,230)

part(mall,"GroundFloor",(180,2,130),CFrame.new(0,floor1Y,0),floorColor,Enum.Material.Marble)

-- Exterior walls with a wide glass entrance on the front.
-- Exterior shell encloses both floors; the front entrance remains open at ground level.
part(mall,"BackWall",(180,37,2),CFrame.new(0,20.5,-65),wallColor)
part(mall,"LeftWall",(2,37,130),CFrame.new(-90,20.5,0),wallColor)
part(mall,"RightWall",(2,37,130),CFrame.new(90,20.5,0),wallColor)
part(mall,"FrontLeftWall",(65,37,2),CFrame.new(-57.5,20.5,65),wallColor)
part(mall,"FrontRightWall",(65,37,2),CFrame.new(57.5,20.5,65),wallColor)
part(mall,"FrontTopBeam",(50,4,3),CFrame.new(0,24,65),dark)
for x=-22,22,11 do
    part(mall,"EntranceGlass",(1,19,0.7),CFrame.new(x,13.5,64.8),glass,Enum.Material.Glass,0.45)
    part(mall,"UpperEntranceGlass",(1,13,0.7),CFrame.new(x,32.5,64.8),glass,Enum.Material.Glass,0.45)
end
part(mall,"Roof",(180,2,130),CFrame.new(0,40,0),Color3.fromRGB(248,248,245),Enum.Material.SmoothPlastic)
part(mall,"EntranceCanopy",(58,2,14),CFrame.new(0,27,73),dark)
local sign = part(mall,"GrandMallSign",(46,8,1),CFrame.new(0,31,80),Color3.fromRGB(25,75,115),Enum.Material.SmoothPlastic)
label(sign,"GRAND MALL",Enum.NormalId.Front,Color3.fromRGB(255,255,255))

-- Atrium opening: upper floor is built as four galleries, leaving a central opening.
-- Cover the center only on the ground floor; upper floor gallery pieces surround it.
part(mall,"UpperNorthGallery",(180,2,28),CFrame.new(0,floor2Y, -51),floorColor,Enum.Material.Marble)
part(mall,"UpperSouthGallery",(180,2,28),CFrame.new(0,floor2Y, 51),floorColor,Enum.Material.Marble)
part(mall,"UpperWestGallery",(44,2,74),CFrame.new(-68,floor2Y,0),floorColor,Enum.Material.Marble)
part(mall,"UpperEastGallery",(44,2,74),CFrame.new(68,floor2Y,0),floorColor,Enum.Material.Marble)

-- Atrium railings.
for z=-34,34,6 do
    part(mall,"AtriumRailWest",(1,4,5),CFrame.new(-46,30,z),glass,Enum.Material.Glass,0.25)
    part(mall,"AtriumRailEast",(1,4,5),CFrame.new(46,30,z),glass,Enum.Material.Glass,0.25)
end
part(mall,"AtriumRailNorth",(92,4,1),CFrame.new(0,30,-37),glass,Enum.Material.Glass,0.25)
part(mall,"AtriumRailSouth",(92,4,1),CFrame.new(0,30,37),glass,Enum.Material.Glass,0.25)

-- Ceiling lights and decorative columns.
for _,x in ipairs({-45,45}) do
    for z=-50,50,25 do
        part(mall,"Column",(2,24,2),CFrame.new(x,14,z),Color3.fromRGB(210,210,205),Enum.Material.Marble)
    end
end
for x=-60,60,30 do
    local lamp = part(mall,"CeilingLight",(16,0.35,3),CFrame.new(x,38,0),Color3.fromRGB(255,245,190),Enum.Material.Neon)
end

-- Main walkway floor strips.
for _,y in ipairs({2.1,28.1}) do
    for z=-55,55,22 do
        part(mall,"FloorAccent",(160,0.12,0.35),CFrame.new(0,y,z),Color3.fromRGB(55,165,190),Enum.Material.Neon)
    end
end

-- Stairs/escalator-style paired staircases between floors.
local function staircase(x, z, direction)
    local steps = 18
    for i=1,steps do
        local y = 2 + i*1.42
        local zz = z + (direction * i*1.15)
        part(mall,"EscalatorStep",(9,0.7,1.35),CFrame.new(x,y,zz),Color3.fromRGB(70,75,82),Enum.Material.Metal)
    end
    for side=-1,1,2 do
        part(mall,"EscalatorSide",(0.5,22,23),CFrame.new(x+side*5,15,z+direction*10),dark,Enum.Material.Metal)
        part(mall,"EscalatorHandrail",(0.5,0.5,23),CFrame.new(x+side*5,26,z+direction*10),Color3.fromRGB(30,30,30),Enum.Material.SmoothPlastic)
    end
end
staircase(-34,18,1)
staircase(34,-18,-1)

-- Storefront creator: 4 shops on each side of each floor.
local shopIndex = 0
local shopNames = {"Fashion","Electronics","Toy Store","Sports","Cafe","Book Shop","Beauty","Market"}
local shopColors = {
    Color3.fromRGB(65,125,190), Color3.fromRGB(75,85,105),
    Color3.fromRGB(190,105,145), Color3.fromRGB(70,150,115),
    Color3.fromRGB(170,115,70), Color3.fromRGB(120,95,165),
    Color3.fromRGB(190,135,155), Color3.fromRGB(85,145,145)
}
local function makeShop(floor, side, slot)
    shopIndex += 1
    local y = floor == 1 and 2 or 28
    local z = -48 + (slot-1)*32
    local x = side == "Left" and -76.5 or 76.5
    local inward = side == "Left" and 1 or -1
    local wallHeight = floor == 1 and 12 or 9
    local wallCenterY = y + 0.3 + wallHeight/2
    local model = Instance.new("Model")
    model.Name = string.format("Shop_%02d_%s_F%d",shopIndex,side,floor)
    model.Parent = mall
    model:SetAttribute("ShopId",shopIndex)
    model:SetAttribute("Price", floor == 1 and 500 or 900)
    model:SetAttribute("Income", floor == 1 and 35 or 60)

    part(model,"ShopFloor",(27,0.5,25),CFrame.new(x,y+0.3,z),Color3.fromRGB(190,178,160),Enum.Material.WoodPlanks)
    -- Back wall faces the outside; the glass storefront faces the central walkway.
    part(model,"BackWall",(1,wallHeight,25),CFrame.new(x-inward*13,wallCenterY,z),wallColor)
    part(model,"SideWallA",(27,wallHeight,1),CFrame.new(x,wallCenterY,z-12),wallColor)
    part(model,"SideWallB",(27,wallHeight,1),CFrame.new(x,wallCenterY,z+12),wallColor)
    local storefrontX = x + inward*13
    local windowHeight = wallHeight - 2
    local windowY = y + 0.3 + wallHeight/2
    part(model,"ShopWindow",(0.7,windowHeight,20),CFrame.new(storefrontX,windowY,z),glass,Enum.Material.Glass,0.35)
    local header = part(model,"Header",(1.5,1.6,24),CFrame.new(storefrontX, y+0.3+wallHeight-0.8,z),shopColors[(shopIndex-1)%#shopColors+1])
    local sign = part(model,"ShopSign",(0.7,3,22),CFrame.new(x+inward*14,y+wallHeight-1,z),shopColors[(shopIndex-1)%#shopColors+1])
    local signFace = inward == 1 and Enum.NormalId.Right or Enum.NormalId.Left
    label(sign,shopNames[(shopIndex-1)%#shopNames+1],signFace,Color3.fromRGB(255,255,255))

    -- Display counters and claim desk are placed inside the shop, facing the walkway.
    for n=-1,1 do
        part(model,"DisplayCounter",(7,2,3),CFrame.new(x+inward*5.5,y+1.5,z+n*6),Color3.fromRGB(115,75,48),Enum.Material.Wood)
        part(model,"DisplayTop",(7.3,0.35,3.3),CFrame.new(x+inward*5.5,y+2.65,z+n*6),Color3.fromRGB(235,235,230),Enum.Material.Marble)
    end
    local promptPart = part(model,"ClaimDesk",(3,4,3),CFrame.new(x+inward*9,y+2.5,z),Color3.fromRGB(35,105,145),Enum.Material.SmoothPlastic)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "ShopPrompt"
    prompt.ActionText = "Buy / Claim Shop"
    prompt.ObjectText = "Shop "..shopIndex.." - "..shopNames[(shopIndex-1)%#shopNames+1]
    prompt.HoldDuration = 0.6
    prompt.MaxActivationDistance = 12
    prompt.Parent = promptPart
    local owner = Instance.new("StringValue")
    owner.Name = "OwnerUserId"
    owner.Value = ""
    owner.Parent = model
end

for _,floor in ipairs({1,2}) do
    for _,side in ipairs({"Left","Right"}) do
        for slot=1,4 do makeShop(floor,side,slot) end
    end
end

-- Seating and planters: ground-floor planters stay on the lower floor;
-- upper planters are positioned on the side galleries, not over the atrium void.
for _,pos in ipairs({Vector3.new(-12,2,0),Vector3.new(12,2,0)}) do
    part(mall,"Planter",(10,2,7),CFrame.new(pos+Vector3.new(0,1,0)),Color3.fromRGB(90,75,60),Enum.Material.Wood)
    part(mall,"Plant",(5,6,5),CFrame.new(pos+Vector3.new(0,5,0)),Color3.fromRGB(45,130,75),Enum.Material.Grass)
end
for _,pos in ipairs({Vector3.new(-55,28,0),Vector3.new(55,28,0)}) do
    part(mall,"UpperPlanter",(7,2,7),CFrame.new(pos+Vector3.new(0,1,0)),Color3.fromRGB(90,75,60),Enum.Material.Wood)
    part(mall,"UpperPlant",(4,5,4),CFrame.new(pos+Vector3.new(0,4.5,0)),Color3.fromRGB(45,130,75),Enum.Material.Grass)
end

for _,floorY in ipairs({2,28}) do
    local board = part(mall,"MallDirectory",(1,12,9),CFrame.new(0,floorY+7,-58),Color3.fromRGB(25,65,95))
    label(board, floorY==2 and "DIRECTORY\nGROUND FLOOR" or "DIRECTORY\nUPPER FLOOR",Enum.NormalId.Right)
end

-- Spawn point at the front entrance.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "MallSpawn"
spawn.Size = Vector3.new(8,1,8)
spawn.CFrame = CFrame.new(0,3,54)
spawn.Anchored = true
spawn.Neutral = true
spawn.Color = Color3.fromRGB(70,180,190)
spawn.Material = Enum.Material.Neon
spawn.Parent = mall

-- Lighting.
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(150,150,155)
Lighting.OutdoorAmbient = Color3.fromRGB(170,170,175)

-- Build summary / sanity checks.
local shopCount = 0
for _,obj in ipairs(mall:GetChildren()) do
    if obj:IsA("Model") and obj:FindFirstChild("OwnerUserId") then shopCount += 1 end
end
assert(shopCount == 16, "GrandMall build check failed: expected 16 shops, got "..shopCount)
assert(mall:FindFirstChild("GroundFloor"), "Ground floor missing")
assert(mall:FindFirstChild("UpperNorthGallery") and mall:FindFirstChild("UpperSouthGallery"), "Upper galleries missing")
assert(not mall:FindFirstChild("UpperFloor"), "Atrium error: a full upper slab would cover the opening")
print("GRAND MALL BUILD OK | shops="..shopCount.." | floors=2 | atrium=open | gameplay script must be added separately")
