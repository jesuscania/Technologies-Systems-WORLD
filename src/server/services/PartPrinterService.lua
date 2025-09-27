local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)

local PartPrinterService = Knit.CreateService({
    Name = "PartPrinterService",
    Client = {}
})

function PartPrinterService:KnitStart()
    self:SetupPartObserver()
end

function PartPrinterService:SetupPartObserver()
    workspace.ChildAdded:Connect(function(child)

        if child:IsA("Part") and child.Name == "DebugPart" then
            self:HandleNewPart(child)
        end

        for _, child in ipairs(workspace:GetChildren()) do
            self:HandleNewPart(child)
        end
    end)
    
end

function PartPrinterService:HandleNewPart(instance : Instance)
    if instance:IsA("Part") and instance.Name == "DebugPart" then
        self:SetupDebugPart(instance)
    end
end

function PartPrinterService:SetupDebugPart(part : Part)
    part.Touched:Connect(function(otherPart)
        print("DebugPart tocada por: " .. otherPart.Name)
        print("Posición de la parte que tocó: " .. tostring(otherPart.Position))
    end)
end

return PartPrinterService