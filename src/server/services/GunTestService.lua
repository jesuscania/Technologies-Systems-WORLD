local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Packages.Knit)
local RayCastClass = require(ReplicatedStorage.Shared.utils.Raycast)

local GunTestService = Knit.CreateService({
    Name = "GunTestService",
    Client = {
        Shoot = Knit.CreateSignal()
    }
})

function GunTestService:KnitStart()
    print("GunTestService started")
end

function GunTestService.Client:GunShoot(player,origin : Vector3, target : Vector3)
    return self.Server:GunShoot(origin, target, player)
end

function GunTestService:GunShoot (origin : Vector3, target : Vector3, player : Player)
    print("Gun Shoot", "Origin:", origin, "Target:", target, "Player:", player.Name)
        local direction = (target - origin).Unit * 100

        --Configuraciones
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = {player.Character}

        --Raycast
        local rayResult = workspace:Raycast(origin, direction, raycastParams)
        if rayResult then
            print("Raycast hit an object", rayResult.Instance.Name, " at position: ", tostring(rayResult.Position))
            local char = rayResult.Instance:FindFirstAncestorOfClass("Model")
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid:TakeDamage(10)
            end
            rayResult.Instance.Color = Color3.new(0.898039, 1, 0)
        else
            print("Raycast did not hit anything")
        end

        RayCastClass:ViewRay(workspace, origin, direction)
end

return GunTestService