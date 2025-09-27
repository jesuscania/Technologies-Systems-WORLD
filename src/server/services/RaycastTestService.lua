local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local RayCastClass = require(ReplicatedStorage.Shared.utils.Raycast)

local Knit = require(ReplicatedStorage.Packages.Knit)

local RaycastTest = Knit.CreateService({
    Name = "RaycastTest",
    Client = {}
})

function RaycastTest:KnitStart ()
    print("RaycastTest service started")

    for _, instance in ipairs(CollectionService:GetTagged("Raycast")) do
        print("Found tagged instance: " .. instance.Name)
        self:Test(instance)
    end
end

function RaycastTest:Test(instance : Instance)
    --print("Testing Raycast on instance: " .. instance.Name)

    RunService.Heartbeat:Connect(function()
        local goal : Instance = CollectionService:GetTagged("RaycastGoal")[1]
        local origin = instance.Position
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local direction = Vector3.new(100, 0, 0)
        local goalDirection = (goal.Position - origin).Unit * 100
        raycastParams.FilterDescendantsInstances = {goal, instance}
        local rayResult = workspace:Raycast(origin, goalDirection, raycastParams)
        if rayResult then
            --print("Raycast hit an object")
        else
            --print("Raycast did not hit anything")
        end

        RayCastClass:ViewRay(instance, origin, goalDirection)
    end)
end

return RaycastTest