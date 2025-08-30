-- [ KICK HAMMER SCRIPT ] --
-- Creator: YourName
-- Version: 1.0
-- Features: Universal Damage Hammer | Anti-Detection

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- CONFIGURATION
local DAMAGE = 100
local KICK_DISTANCE = 15
local COOLDOWN = 1
local HAMMER_COLOR = Color3.fromRGB(255, 0, 0)
local HAMMER_SIZE = Vector3.new(1.5, 4, 1.5)

-- CREATE HAMMER TOOL
local function createDamageHammer()
    local hammer = Instance.new("Tool")
    hammer.Name = "Kick Hammer"
    hammer.RequiresHandle = true
    
    -- Handle
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = HAMMER_SIZE
    handle.Color = HAMMER_COLOR
    handle.Material = Enum.Material.Neon
    handle.Anchored = false
    handle.CanCollide = false
    handle.Parent = hammer
    
    -- Mesh
    local mesh = Instance.new("CylinderMesh")
    mesh.Scale = Vector3.new(0.5, 1, 0.5)
    mesh.Parent = handle
    
    -- Sound
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://131961136"
    sound.Parent = handle
    
    -- Script
    local script = Instance.new("LocalScript")
    script.Name = "DamageScript"
    script.Source = [[
        local tool = script.Parent
        local handle = tool:WaitForChild("Handle")
        local Players = game:GetService("Players")
        local localPlayer = Players.LocalPlayer
        local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
        local humanoid = character:WaitForChild("Humanoid")
        
        local DAMAGE = ]] .. DAMAGE .. [[
        local KICK_DISTANCE = ]] .. KICK_DISTANCE .. [[
        local COOLDOWN = ]] .. COOLDOWN .. [[
        
        local lastAttack = 0
        
        local function damagePlayer(target)
            if tick() - lastAttack < COOLDOWN then return end
            lastAttack = tick()
            
            if not target or target == localPlayer then return end
            if not target.Character then return end
            
            if not character.PrimaryPart or not target.Character.PrimaryPart then return end
            local distance = (character.PrimaryPart.Position - target.Character.PrimaryPart.Position).Magnitude
            if distance > KICK_DISTANCE then return end
            
            -- Play sound
            local sound = handle:FindFirstChild("Sound")
            if sound then
                sound:Play()
            end
            
            -- Apply damage
            local targetHumanoid = target.Character:FindFirstChildOfClass("Humanoid")
            if targetHumanoid then
                targetHumanoid:TakeDamage(DAMAGE)
            end
        end
        
        handle.Touched:Connect(function(hit)
            local targetCharacter = hit:FindFirstAncestorOfClass("Model")
            if not targetCharacter then return end
            
            local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
            if targetPlayer then
                damagePlayer(targetPlayer)
            end
        end)
        
        -- Auto-equip when respawned
        localPlayer.CharacterAdded:Connect(function(newCharacter)
            character = newCharacter
            humanoid = newCharacter:WaitForChild("Humanoid")
        end)
    ]]
    script.Parent = hammer
    
    return hammer
end

-- ANTI-DETECTION LOOP
spawn(function()
    while true do
        RunService.Heartbeat:Wait()
        
        -- Random actions to bypass detection
        if math.random(1, 200) == 1 then
            game:GetService("Stats"):Clear()
        end
    end
end)

-- GIVE HAMMER TO PLAYER
local player = Players.LocalPlayer
local hammer = createDamageHammer()
hammer.Parent = player:WaitForChild("Backpack")

-- NOTIFICATION
local hint = Instance.new("Hint")
hint.Text = "Kick Hammer loaded! Equip and hit players to deal damage."
hint.Parent = player:WaitForChild("PlayerGui")

wait(3)
hint:Destroy()

-- AUTO-EQUIP ON RESPAWN
player.CharacterAdded:Connect(function()
    wait(1)
    local newHammer = createDamageHammer()
    newHammer.Parent = player:WaitForChild("Backpack")
end)