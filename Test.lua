-- Modern Roblox Touch Fling Script
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local FLING_VELOCITY = Vector3.new(999999, 999999, 999999) -- High velocity to break physics
local FLING_RADIUS = 5 -- How close you need to get to the target (in studs)

-- Function to get the closest player
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local localCharacter = LocalPlayer.Character
    
    if not localCharacter or not localCharacter:FindFirstChild("HumanoidRootPart") then 
        return nil 
    end
    
    local localHRP = localCharacter.HumanoidRootPart

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local targetHRP = player.Character.HumanoidRootPart
            local distance = (localHRP.Position - targetHRP.Position).Magnitude
            
            if distance < shortestDistance and distance <= FLING_RADIUS then
                shortestDistance = distance
                closestPlayer = player
            end
        end
    end
    return closestPlayer
end

-- Main Physics Loop
local flingConnection
flingConnection = RunService.Heartbeat:Connect(function()
    local character = LocalPlayer.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end
    
    -- Target the closest player within range
    local targetPlayer = getClosestPlayer()
    
    if targetPlayer and targetPlayer.Character then
        local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetHRP then
            -- Override assembly linear velocity to force the fling physics
            hrp.AssemblyLinearVelocity = FLING_VELOCITY
            
            -- Push your character slightly toward them to guarantee physical touch
            hrp.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 0.1)
        end
    else
        -- Reset velocity to normal when not near anyone to keep you stable
        if hrp.AssemblyLinearVelocity == FLING_VELOCITY then
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
    end
end)

-- Clean up script if character dies
LocalPlayer.CharacterRemoving:Connect(function()
    if flingConnection then
        flingConnection:Disconnect()
    end
end)
