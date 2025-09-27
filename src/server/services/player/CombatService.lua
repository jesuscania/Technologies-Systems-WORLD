local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastUtils = require(ReplicatedStorage.Shared.utils.Raycast)
local Promise = require(ReplicatedStorage.Packages.Promise)

local Knit = require(ReplicatedStorage.Packages.Knit)

local CombatService = Knit.CreateService({
    Name = "CombatService",
    Client = {
        --Events
        AttackHit = Knit.CreateSignal(),
    },
    Styles = {
        --Class 1
        PunchStyle = {
            name = "PunchStyle",
            DamageMultiplier = 1.0,
            --Config each attack with its own properties
            Attacks = {
                [1] = {
                    Animation = "rbxassetid://129185949301775", -- Replace with actual asset ID
                    Damage = 15,
                    RaycastLenght = 7,
                    Knockback = 40,
                },
                [2] = {
                    Animation = "rbxassetid://116949864438312", -- Replace with actual asset ID
                    Damage = 25,
                    RaycastLenght = 7,
                    Knockback = 40,
                },
                [3] = {
                    Animation = "rbxassetid://101470629446774", -- Replace with actual asset ID
                    Damage = 35,
                    RaycastLenght = 7,
                    Knockback = 40,
                },
                [4] = {
                    Animation = "rbxassetid://118551663537224", -- Replace with actual asset ID
                    Damage = 50,
                    RaycastLenght = 7,
                    Knockback = 40,
                    PlayerSlowdown = 1, -- Slowdown factor (0.5 means half speed)
                },
                [5] = {
                    Animation = "rbxassetid://132485144000596", -- Replace with actual asset ID
                    Damage = 75,
                    RaycastLenght = 7,
                    Knockback = 40,
                    PlayerSlowdown = 1, -- Slowdown factor (0.5 means half speed)
                },
            }
        }
    },

    SoundAssets = {
        HitSound = "rbxassetid://9117969687", -- Replace with actual asset ID
        NoHitSound = "rbxassetid://5835032207", -- Replace with actual asset ID
    },
    Sounds = {}, -- To store loaded sound instances

    LastAttackTimes = {}, -- To track last attack times for players (for cooldowns, etc.)
    currentComboIndex = {}, -- To track current combo index per player
    playerCanAttack = {}, -- To track if player can attack (not in cooldown)
    COMBO_WINDOWS_TIME = 1, -- seconds to input next attack in combo

})

function CombatService:KnitStart()
    --Preload sounds
    local ContentProvider = game:GetService("ContentProvider")
    local AssetsToPreload = {}

    for soundName, soundId in pairs(self.SoundAssets) do
        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Name = soundName
        sound.Parent = workspace -- Temporarily parent to workspace for preloading
        self.Sounds[soundName] = sound
        table.insert(AssetsToPreload, sound)
    end

    
    for _, styleData in pairs(self.Styles) do
        for _, attackData in pairs(styleData.Attacks) do
            table.insert(AssetsToPreload, attackData.Animation)
        end
    end

    ContentProvider:PreloadAsync(AssetsToPreload)

     -- Initialize playerCanAttack for all current players
    print("CombatService started")
end

function CombatService.Client:RequestAttack(player : Player, StyleName : string, isInAir : boolean)
    return self.Server:RequestAttack(StyleName, isInAir, player)
end

function CombatService:RequestAttack(styleName, isInAir, player : Player)
    local styleData = self.Styles[styleName]
    if not styleData then return nil end

    -- Check if player can attack
    if self.playerCanAttack[player.UserId] == false then
        return nil
    end
    self.playerCanAttack[player.UserId] = false

    --Initialize player data if not present
    if not self.currentComboIndex[player.UserId] then
        self.currentComboIndex[player.UserId] = 1
    end

    local raycastResult
    local now = tick()
    local lastAttackTime = self.LastAttackTimes[player.UserId] or 0
    local comboIndex = self.currentComboIndex[player.UserId] or 1


    local fuera = now - lastAttackTime > self.COMBO_WINDOWS_TIME

    
    if fuera then
        self.currentComboIndex[player.UserId] = 1
        comboIndex = 1
    end

    if comboIndex > #styleData.Attacks then
        comboIndex = 1
    end
    local attackData = styleData.Attacks[comboIndex]

    local track = self:PlayAnimation(player, styleData, attackData)
    if not track then
        return nil
    end

    --Animation Events
    track:GetMarkerReachedSignal("InSlowDown"):Connect(function(markerName)
        print("Marker reached:", markerName)
        local character = player.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = attackData.PlayerSlowdown
                print("Player slowed down to:", humanoid.WalkSpeed)
            end
        end
    end)

    track:GetMarkerReachedSignal("Hit"):Connect(function(markerName)
        print("Marker reached:", markerName)
        local character = player.Character
        if character then
            local origin = character:FindFirstChild("HumanoidRootPart").Position
            local lookVector = character:FindFirstChild("HumanoidRootPart").CFrame.LookVector
            local fixedOrigin = origin - (lookVector * 2.3) + Vector3.new(0,1.5,0) -- Adjust height and backward offset
            --Raycast parameters
            local RaycastRadius = 4 

            print("Origin:", origin, "LookVector:", lookVector)
            local target = (lookVector * attackData.RaycastLenght)

            --Config params
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            raycastParams.FilterDescendantsInstances = {player.Character}

            --Raycast
            local rayResult = workspace:Spherecast(fixedOrigin, RaycastRadius, target, raycastParams)
            if rayResult then
                print("Raycast hit an object", rayResult.Instance.Name, " at position: ", tostring(rayResult.Position))
                local char = rayResult.Instance:FindFirstAncestorOfClass("Model")
                --Damage hit something
                if char and char:FindFirstChild("Humanoid") then
                    local humanoidRootPart = char:FindFirstChild("HumanoidRootPart")
                    char.Humanoid:TakeDamage(attackData.Damage * styleData.DamageMultiplier)
                    --Knockback
                    if humanoidRootPart then
                        local direction = (humanoidRootPart.Position - origin).Unit
                        humanoidRootPart.Velocity = direction * attackData.Knockback + Vector3.new(0, 20, 0) -- Add slight upward force
                    end
                    --Sound Effect if hit something
                    local sound = self.Sounds["HitSound"]

                    if sound then
                        local clonedSound = sound:Clone()
                        clonedSound.Parent = character:FindFirstChild("HumanoidRootPart") or workspace
                        clonedSound:Play()

                        clonedSound.Ended:Connect(function()
                            clonedSound:Destroy()
                        end)
                    end

                    raycastResult = rayResult
                end
                --Notify clients of a successful hit
                self.Client.AttackHit:FireAll(rayResult.Position)
            else
                print("Raycast did not hit anything")

                --Sound Effect if hit nothing
                local sound = self.Sounds["NoHitSound"]

                if sound then
                    local clonedSound = sound:Clone()
                    clonedSound.Parent = character:FindFirstChild("HumanoidRootPart") or workspace
                    clonedSound:Play()

                    clonedSound.Ended:Connect(function()
                        clonedSound:Destroy()
                    end)
                end
            end

            --View Ray
            --RaycastUtils:ViewSphereRay(origin, target, rayResult, RaycastRadius)
        end
    end)

    track:GetMarkerReachedSignal("OutSlowDown"):Connect(function(markerName)
        print("Marker reached:", markerName)
                local character = player.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = 16 -- Reset to default walk speed
                print("Player slowed down to:", humanoid.WalkSpeed)
            end
        end
    end)

    -- Espera a que termine la animación, con timeout de seguridad
    local finished = false
    local conn = track.Stopped:Connect(function()
        finished = true
    end)

    local TIMEOUT = 5
    local t0 = tick()
    while not finished and tick() - t0 < TIMEOUT do
        task.wait()
    end

    if conn then conn:Disconnect() end

    self.playerCanAttack[player.UserId] = true

    -- Avanzar combo y devolver el valor final
    local current = self.currentComboIndex[player.UserId]
    local nextIndex = current + 1
    if nextIndex > #styleData.Attacks then nextIndex = 1 end
    self.currentComboIndex[player.UserId] = nextIndex
    self.LastAttackTimes[player.UserId] = now

    return raycastResult
end

function CombatService:PlayAnimation(player : Player, styleData, attackData) : AnimationTrack?
    -- Logic to load and play the animation on the player's character
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end

    local anim = Instance.new("Animation")
    anim.AnimationId = attackData.Animation
    local track = animator:LoadAnimation(anim)
    track:Play()
    return track
end


return CombatService