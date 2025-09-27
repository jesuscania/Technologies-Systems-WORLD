local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local VechicleService = Knit.CreateService({
    Name = "VechicleService",
    Client = {},
    tag = "vehicle",
    MAX_SPEED = 25,
    MAX_STEER = 30
})

function VechicleService:KnitStart()
    --Conectar a instancias nuevas
    CollectionService:GetInstanceAddedSignal(self.tag):Connect(function(instance)
       self:HandleNewVehicle(instance) 
    end)
    
    --Conectar a instancias removidas
    CollectionService:GetInstanceRemovedSignal(self.tag):Connect(function(instance)
        --print("Vehículo removido: " .. instance.Name)
        -- Aquí puedes agregar la lógica para manejar la remoción del vehículo
    end)

    --Conectar a instancias ya existentes
    for _, instance in ipairs(CollectionService:GetTagged(self.tag)) do
        self:HandleNewVehicle(instance)
    end
end

function  VechicleService:HandleNewVehicle(vehicle : Instance)
    --Verificar que sea un modelo
    if not vehicle then return end
    if not vehicle:IsA("Model") then return end


    local vehicle = vehicle
    local driveSeat : VehicleSeat? = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
    local leftMotor : HingeConstraint? = vehicle:FindFirstChild("LeftMotor", true)
    local rightMotor : HingeConstraint? = vehicle:FindFirstChild("RightMotor", true)

    local tags = CollectionService:GetTags(vehicle)
    local hasSuspension = table.find(tags, "suspension") ~= nil

    if not hasSuspension then
        -- Vehículo SIN suspensión → usa servo
        local leftServo : HingeConstraint? = vehicle:FindFirstChild("LeftServo", true)
        local rightServo : HingeConstraint? = vehicle:FindFirstChild("RightServo", true)

        local servoconection
        servoconection = RunService.Heartbeat:Connect(function()
            if not vehicle or not driveSeat then
                servoconection:Disconnect()
                return
            end

            leftServo.TargetAngle = self.MAX_STEER * driveSeat.SteerFloat
            rightServo.TargetAngle = self.MAX_STEER * driveSeat.SteerFloat
        end)

        --print("Es un vehículo SIN suspensión: " .. vehicle.Name)
    else
        -- Vehículo CON suspensión → usa cylindrical constraint o lo que quieras
        --print("Es un vehículo CON suspensión: " .. vehicle.Name)
        local leftServo : CylindricalConstraint? = vehicle:FindFirstChild("LeftServo", true)
        local rightServo : CylindricalConstraint? = vehicle:FindFirstChild("RightServo", true)

        local servoconection
        servoconection = RunService.Heartbeat:Connect(function()
            if not vehicle or not driveSeat then
                servoconection:Disconnect()
                return
            end

            leftServo.TargetAngle = self.MAX_STEER * driveSeat.SteerFloat
            rightServo.TargetAngle = self.MAX_STEER * driveSeat.SteerFloat
        end)

                --//Depuracion de suspensión
        --[[Dentro de tu función HandleNewVehicle
        local spring : SpringConstraint = vehicle:FindFirstChild("AbsorberFR", true)
        local cylindrical : CylindricalConstraint = vehicle:FindFirstChild("RightServo", true)

        -- Asegúrate de que los objetos existan
        if not spring or not cylindrical and vehicle.Name == "tesingVehicleWithSuspensionAll" then return end

        -- Crea un bucle para monitorear los valores
        game:GetService("RunService").Heartbeat:Connect(function()
            print("Longitud del resorte:", spring.CurrentLength)
            print("Posición del pistón:", cylindrical.CurrentPosition)
        end)
        ]]

    end

    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not vehicle or not driveSeat then
            connection:Disconnect()
            return
        end

        -- Aplica la lógica de conducción en cada frame
        leftMotor.AngularVelocity = self.MAX_SPEED * driveSeat.ThrottleFloat
        rightMotor.AngularVelocity = self.MAX_SPEED * driveSeat.ThrottleFloat
    end)

    --print("Nuevo vehículo detectado: " .. vehicle.Name)
    --print("Asociando asiento de conducción...", driveSeat and driveSeat.Name or "No se encontró asiento de conducción")
    -- Aquí puedes agregar la lógica para manejar el nuevo vehículo
end

return VechicleService