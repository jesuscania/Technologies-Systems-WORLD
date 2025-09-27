local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Mouse = game.Players.LocalPlayer:GetMouse()
local Gun : Tool = workspace:WaitForChild("Gun")

local Knit = require(ReplicatedStorage.Packages.Knit)

local GunTestController = Knit.CreateController({
    Name = "GunTestController",
    Client = {}
})

function GunTestController:KnitStart()
    local player = game.Players.LocalPlayer
    local gunService = Knit.GetService("GunTestService")

    Mouse.Button1Down:Connect(function()
        if player.Character:FindFirstChild("Gun") then
            local pointPart : Part = player.Character:FindFirstChild("Gun"):WaitForChild("Point")
            gunService:GunShoot(pointPart.Position, Mouse.Hit.Position):andThen(function()
                print("Gun shoot signal received")
            end):catch(warn)
        else
            --print("Player does not have a gun")
        end
    end)

end

return GunTestController