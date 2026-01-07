-- DIVISIONAL NINJA V11 (PRECISION MAGNET)
-- Sem circulo, sem menus, foco total na cabeça.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local EspAtivo = false
local AimAssist = true
local FOV_LIMITE = 80 -- Área pequena (só gruda quando você já está mirando perto)
local ForcaGrude = 0.15 -- Aumentado para você sentir o "imã" funcionando

local function GetClosestToMouse()
    local target = nil
    local shortestDistance = FOV_LIMITE

    for _, p in pairs(Players:GetPlayers()) do
        -- Não mira em você e nem em amigos do mesmo time
        if p ~= LocalPlayer and p.Team ~= LocalPlayer.Team and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                local mousePos = Vector2.new(Mouse.X, Mouse.Y)
                local screenPos = Vector2.new(pos.X, pos.Y)
                local distance = (mousePos - screenPos).Magnitude
                
                -- Só seleciona se estiver dentro da pequena área da sua mira
                if distance < shortestDistance then
                    target = head
                    shortestDistance = distance
                end
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    if AimAssist then
        local target = GetClosestToMouse()
        if target then
            -- Suavização que "puxa" a mira para a cabeça
            local targetCFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, ForcaGrude)
        end
    end
end)

-- Tecla [V] para o ESP (Contorno Verde/Vermelho)
Mouse.KeyDown:Connect(function(key)
    if key:lower() == "v" then
        EspAtivo = not EspAtivo
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                if EspAtivo then
                    local hl = p.Character:FindFirstChild("Div_View") or Instance.new("Highlight", p.Character)
                    hl.Name = "Div_View"
                    hl.OutlineColor = (p.Team == LocalPlayer.Team) and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                else
                    if p.Character:FindFirstChild("Div_View") then p.Character.Div_View:Destroy() end
                end
            end
        end
    end
end)
