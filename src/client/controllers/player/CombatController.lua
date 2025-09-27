local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)

local CombatController = Knit.CreateController({
    Name = "CombatController",
    Client = {},
    ParticleEffect = {
        [1] = ReplicatedStorage.Particles:WaitForChild("Punch-01"),
        [2] = ReplicatedStorage.Particles:WaitForChild("Punch-02"),
        [3] = ReplicatedStorage.Particles:WaitForChild("Punch-03"),
    },
})
local character = nil
local humanoid = nil
local isAttacking = false

function CombatController:KnitStart()
    print("CombatController started")
    character = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
    local CombatService = Knit.GetService("CombatService")

    -- Listen for attack hit events from the server
    CombatService.AttackHit:Connect(function(hitPosition)
        print("Hit registered at position:", hitPosition)
        -- Here you can add visual effects or sounds at the hit position    
        self:CastParticle(hitPosition)
    end)


    --Conect Input of attacks
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                if not isAttacking then
                    isAttacking = true
                    -- Tiempo de bloqueo: duración de animación o cooldown
                    task.delay(0.2, function()
                        isAttacking = false
                    end)
                    self:HandleAttack()
                end
            end
    end)
end

function CombatController:HandleAttack()
    local CombatService = Knit.GetService("CombatService")

    CombatService:RequestAttack("PunchStyle" , self:IsPlayerInAir())
        :catch(function(err)
            warn("❌ Server rejected attack:", err)
    end)
end

function CombatController:CastParticle(hitPosition)
    local randomIndex = math.random(1, #self.ParticleEffect)
    local particleClone = self.ParticleEffect[randomIndex]:Clone()
    local character = Players.LocalPlayer.Character
    if not character then return end
    particleClone.Parent = workspace
    particleClone.Position = hitPosition
    particleClone.Main.Hit1:Emit(2)
    game.Debris:AddItem(particleClone, 1.2)
end

function CombatController:IsPlayerInAir()
    --Basic logic to check if player is in air
    return humanoid.FloorMaterial == Enum.Material.Air
end

return CombatController