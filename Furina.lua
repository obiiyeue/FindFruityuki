-- FIND FRUIT + TP + STORE + HOP + SAVE + STATUS UI + AVATAR
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local HttpService = game:GetService("HttpService")

-----------------------------------------------------
-- TÙY CHỈNH AVATAR ID
-----------------------------------------------------
_G.AvatarID = 123456789 -- ĐỔI ID Ở ĐÂY

-----------------------------------------------------
-- STATUS UI (VÀNG SỮA + AVATAR)
-----------------------------------------------------
local screen = Instance.new("ScreenGui", player.PlayerGui)
screen.Name = "FruitStatus"

local holder = Instance.new("Frame", screen)
holder.Size = UDim2.new(0, 260, 0, 70)
holder.Position = UDim2.new(0, 10, 0, 200)
holder.BackgroundColor3 = Color3.fromRGB(255, 236, 190)
holder.BackgroundTransparency = 0.05
holder.BorderSizePixel = 0
holder.Active = true
holder.Draggable = true

local UICorner = Instance.new("UICorner", holder)
UICorner.CornerRadius = UDim.new(0, 14)

local shadow = Instance.new("ImageLabel", holder)
shadow.Size = UDim2.new(1, 25, 1, 25)
shadow.Position = UDim2.new(0, -12, 0, -12)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://1316045217"
shadow.ImageTransparency = 0.65

-- Avatar frame
local avatarFrame = Instance.new("Frame", holder)
avatarFrame.Size = UDim2.new(0, 55, 0, 55)
avatarFrame.Position = UDim2.new(0, 7, 0, 7)
avatarFrame.BackgroundColor3 = Color3.fromRGB(255, 230, 170)
avatarFrame.BorderSizePixel = 0

local avatarCorner = Instance.new("UICorner", avatarFrame)
avatarCorner.CornerRadius = UDim.new(1, 0)

local avatarImage = Instance.new("ImageLabel", avatarFrame)
avatarImage.Size = UDim2.new(1, 0, 1, 0)
avatarImage.BackgroundTransparency = 1

local avatarImageCorner = Instance.new("UICorner", avatarImage)
avatarImageCorner.CornerRadius = UDim.new(1, 0)

-----------------------------------------------------
-- Load avatar từ ID
-----------------------------------------------------
task.spawn(function()
    if typeof(_G.AvatarID) == "number" then
        local img = game.Players:GetUserThumbnailAsync(
            _G.AvatarID,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size100x100
        )
        avatarImage.Image = img
    else
        avatarImage.Image = ""
    end
end)

-----------------------------------------------------
-- TEXT STATUS
-----------------------------------------------------
local box = Instance.new("TextLabel", holder)
box.Size = UDim2.new(0, 180, 0, 50)
box.Position = UDim2.new(0, 70, 0, 10)
box.BackgroundTransparency = 1
box.TextColor3 = Color3.fromRGB(255, 255, 255)
box.TextSize = 16
box.Font = Enum.Font.GothamBold
box.Text = "Đang chạy..."
box.TextWrapped = true
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top

function UpdateStatus(txt)
    box.Text = txt
end

-----------------------------------------------------
-- SAVE FRUIT FIX 100%
-----------------------------------------------------
local function SaveFruit(name, pos)
    local file = "FoundFruits.txt"

    if not isfile(file) then
        writefile(file, "")
    end

    local posString = string.format("%d, %d, %d",
        math.floor(pos.X),
        math.floor(pos.Y),
        math.floor(pos.Z)
    )

    local old = readfile(file)
    local newLine = "["..os.date("%H:%M:%S").."]  "..name.."  | Pos: "..posString.."\n"

    writefile(file, old .. newLine)
end

-----------------------------------------------------
-- NOTIFY
-----------------------------------------------------
local function Notify(t)
    pcall(function()
        game.StarterGui:SetCore("SendNotification", {
            Title = "Find Fruit";
            Text = t;
            Duration = 5;
        })
    end)
end

-----------------------------------------------------
-- TELEPORT
-----------------------------------------------------
local function TP(pos)
    pcall(function()
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0,4,0))
        end
    end)
end

-----------------------------------------------------
-- AUTO STORE FRUIT
-----------------------------------------------------
local function AutoStore()
    task.spawn(function()
        while task.wait(2) do
            local char = player.Character
            if not char then continue end

            for _,tool in pairs(char:GetChildren()) do
                if tool:IsA("Tool") and string.find(tool.Name, "Fruit") then
                    UpdateStatus("Store: "..tool.Name)
                    Notify("Store: "..tool.Name)

                    local npc = workspace:FindFirstChild("Blox Fruit Dealer")
                    if npc and npc:FindFirstChild("HumanoidRootPart") then
                        TP(npc.HumanoidRootPart.Position)
                        task.wait(1)

                        pcall(function()
                            game.ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", tool.Name)
                        end)
                    end
                end
            end
        end
    end)
end
AutoStore()

-----------------------------------------------------
-- HOP SERVER
-----------------------------------------------------
local function HopServer()
    UpdateStatus("Đang đổi server...")
    Notify("Đổi server để tìm trái mới!")

    local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
    local servers = HttpService:JSONDecode(game:HttpGet(url))

    for _,v in pairs(servers.data) do
        if v.playing < v.maxPlayers and v.id ~= game.JobId then
            UpdateStatus("Hopping...")
            game:GetService("TeleportService"):TeleportToPlaceInstance(
                game.PlaceId, v.id, player
            )
            return
        end
    end
end

-----------------------------------------------------
-- FIND FRUIT LOOP
-----------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        local found = false

        for _,v in pairs(workspace:GetChildren()) do
            if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:find("Fruit") then
                found = true

                local fruit = v.Name
                local pos = v.Handle.Position

                UpdateStatus("Phát hiện: "..fruit)
                Notify("Tìm được: "..fruit)
                SaveFruit(fruit, pos)

                TP(pos)
                task.wait(0.4)

                pcall(function()
                    firetouchinterest(player.Character.HumanoidRootPart, v.Handle, 0)
                    firetouchinterest(player.Character.HumanoidRootPart, v.Handle, 1)
                end)

                task.wait(2)
            end
        end

        if not found then
            UpdateStatus("Không có trái → Hop...")
            HopServer()
            task.wait(2)
        end
    end
end)

Notify("Find Fruit + GUI + Avatar đã chạy!")
UpdateStatus("Hoạt động!")