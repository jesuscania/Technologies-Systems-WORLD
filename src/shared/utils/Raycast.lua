local RayCastClass = {}
RayCastClass.__index = RayCastClass

function RayCastClass.new()
    local self = setmetatable({}, RayCastClass)

    return self
end

function RayCastClass:ViewRay(instance : Instance,origin : Vector3, direction : Vector3)
    local lenght = direction.Magnitude
    local midPoint = origin + (direction / 2)

    --Instancia del laser
    local part = Instance.new("Part")
    part.Name = "RayVisual"
    part.Parent = instance
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Material = Enum.Material.Neon
    part.Color = Color3.fromRGB(255, 0, 0)


    --Change the part size and position to visualize the ray
    part.Size = Vector3.new(0.1, 0.1, lenght)
    part.CFrame = CFrame.new(midPoint, origin + direction)

    game.Debris:AddItem(part, 0.5)
end

function RayCastClass:ViewSphereRay(origin, direction, rayResult, radius : number)

    local distance = direction.Magnitude
    local midPoint = origin + (direction / 2)

    local newBullet = Instance.new("Part")
    newBullet.Name = "SphereRayVisual"
    newBullet.Parent = workspace
    newBullet.Anchored = true
    newBullet.CanCollide = false
    newBullet.CanTouch = false
    newBullet.CanQuery = false
    newBullet.Material = Enum.Material.Neon
    newBullet.Color = Color3.fromRGB(255, 0, 0)

    newBullet.Size = Vector3.new(radius * 2, radius * 2, distance)
    newBullet.CFrame = CFrame.new(midPoint, origin) * CFrame.Angles(0, math.rad(90), 0)

    game.Debris:AddItem(newBullet, 0.5)
end

return RayCastClass