local TOP_W, TOP_H = 400, 240
local BOTTOM_W, BOTTOM_H = 320, 240
local GAME_W, GAME_H = 720, 240

local palette = {
    {0.72, 0.79, 0.66},
    {0.88, 0.2, 0.16},
    {0.13, 0.48, 0.88},
    {0.18, 0.72, 0.35},
    {0.96, 0.68, 0.1},
    {0.59, 0.28, 0.78}
}

local monsters = {
    {name = "The Grinner", color = {0.76, 0.77, 0.73}, ability = "Heavy Punch",
        radius = 46, stun = 1.4, cooldown = 7},
    {name = "The Robot", color = {0.43, 0.22, 0.2}, ability = "Chain Sweep",
        radius = 68, stun = 1.8, cooldown = 8},
    {name = "Rot", color = {0.38, 0.34, 0.22}, ability = "Lunge",
        radius = 44, stun = 1.1, cooldown = 7},
    {name = "Crush", color = {0.28, 0.25, 0.23}, ability = "Hammer Slam",
        radius = 84, stun = 2.2, cooldown = 10},
    {name = "Pickaxe", color = {0.39, 0.19, 0.17}, ability = "Pickaxe Hook",
        radius = 95, stun = 1.6, cooldown = 8},
    {name = "Skewer", color = {0.58, 0.17, 0.19}, ability = "Blade Charge",
        radius = 105, stun = 1.7, cooldown = 9},
    {name = "Shapeshifter", color = {0.45, 0.32, 0.49}, ability = "Disguise",
        radius = 66, stun = 1.6, cooldown = 13}
}

local cosmetics = {
    {name = "Classic", color = {0.06, 0.39, 0.94}},
    {name = "Frost", color = {0.43, 0.78, 0.87}},
    {name = "Custom Outfit", color = {0.82, 0.55, 0.34}}
}

local accessories = {
    "None", "Crown", "Horns", "Wings", "Backpack", "Pickaxe", "Spear", "Halo"
}

local passives = {
    "Heavy Punch", "Chain Sweep", "Lunge", "Hammer Slam", "Pickaxe Hook",
    "Blade Charge", "Disguise", "Teleport", "Legs", "+20 Move Speed",
    "Double Jump", "Wall Grip", "Long Reach", "Quick Recovery",
    "Air Control", "Thick Hide", "Silent Steps", "Bounce",
    "Shadow Blend", "Rainbow Aura", "Quick Feet", "Sprint Burst",
    "Marathon", "Long Arms", "Climber's Grip", "High Jumper",
    "Triple Jump", "Phase Step", "Quick Hands", "Power Stun",
    "Wide Sweep", "Hook Specialist", "Blade Runner", "Silent Hunter",
    "Disguise Master", "Sticky Hands", "Second Wind", "Bounce Back",
    "Fast Climber", "Air Controller", "Runner's Instinct", "Energy Saver",
    "Echo Pulse", "Hardened Hide", "Shadow Veil", "Spring Legs",
    "Magnet Grip", "Hooked Arms", "Overclock", "Prism Aura"
}

local customMonsters = {}

local state = {
    screen = "menu",
    lastMode = "race",
    tab = "Home",
    inventoryTab = "Monsters",
    monster = 1,
    cosmetic = 1,
    selectedCustom = nil,
    workshopPage = "Model",
    workshopModel = 1,
    workshopAccessory = 1,
    workshopColor = 1,
    workshopPassives = {8, 9, 10},
    workshopBuild = 0,
    deleteConfirm = false,
    search = {Monsters = "", Cosmetics = "", Passives = ""},
    listPage = {Monsters = 1, Cosmetics = 1},
    passivePage = 1,
    keyboardTarget = nil,
    customEditor = false,
    strokes = {},
    player = {x = 98, y = 177, w = 18, h = 27, vy = 0, grounded = true},
    bots = {},
    runners = {},
    platforms = {},
    cameraX = 0,
    cameraY = 0,
    cameraPan = 0,
    timer = 0,
    caught = 0,
    captured = nil,
    abilityCooldown = 0,
    stamina = 100,
    message = "",
    messageTime = 0,
    jumpPressed = false,
    abilityPressed = false,
    climbPressed = false,
    climbing = false,
    running = false,
    moving = false,
    facingX = 1,
    facingY = 0,
    disguised = 0,
    animationTime = 0,
    splatters = {},
    abilityPulse = 0,
    abilityColor = {0.2, 0.75, 0.78},
    capturedSwipeStart = nil,
    capturedPortrait = {x = 12, y = 48, w = 78, h = 82},
    paintColor = 1,
    paintLast = nil,
    finish = 0
}

local titleFont
local resultFont
local uiFont

local function setColor(color, alpha)
    love.graphics.setColor(color[1], color[2], color[3], alpha or 1)
end

local function text(value, x, y, width, font)
    love.graphics.setFont(font or uiFont)
    love.graphics.setColor(0.91, 0.94, 0.9, 1)
    love.graphics.printf(value, x, y, width, "center")
end

local function button(label, x, y, width, height, selected, color)
    love.graphics.setColor(0.065, 0.066, 0.061, 1)
    love.graphics.rectangle("fill", x, y, width, height, 5, 5)
    love.graphics.setColor(0.36, 0.29, 0.2, 1)
    love.graphics.rectangle("line", x, y, width, height, 5, 5)
    if selected then
        setColor(color or {0.9, 0.55, 0.19}, 0.24)
        love.graphics.rectangle("fill", x + 2, y + 2, width - 4, height - 4, 4, 4)
        love.graphics.setColor(0.95, 0.65, 0.28, 1)
        love.graphics.rectangle("fill", x + 3, y + 4, 2, height - 8, 1, 1)
    end
    text(label, x + 4, y + height / 2 - 6, width - 8)
end

local function meter(label, value, maximum, x, y, width, color)
    local ratio = maximum > 0 and math.max(0, math.min(1, value / maximum)) or 0
    text(label, x, y, width)
    love.graphics.setColor(0.08, 0.1, 0.09, 1)
    love.graphics.rectangle("fill", x + 3, y + 13, width - 6, 6, 2, 2)
    setColor(color or {0.82, 0.56, 0.18})
    love.graphics.rectangle("fill", x + 4, y + 14,
        (width - 8) * ratio, 4, 2, 2)
end

local function inside(x, y, box)
    return x >= box[1] and x <= box[1] + box[3] and
        y >= box[2] and y <= box[2] + box[4]
end

local function viewCameraX(worldWidth)
    local maxX = math.max(0, worldWidth - TOP_W)
    return math.max(0, math.min(maxX, state.cameraX + state.cameraPan))
end

local function panCamera(direction)
    state.cameraPan = math.max(-120, math.min(120,
        state.cameraPan + direction * 60))
end

local function tell(message)
    state.message = message
    state.messageTime = 2.4
end

local function loadOutfit()
    if not love.filesystem or not love.filesystem.getInfo("gilla-outfit.txt") then
        return
    end
    for line in love.filesystem.lines("gilla-outfit.txt") do
        local x1, y1, x2, y2, color = line:match(
            "^([%-%d%.]+),([%-%d%.]+),([%-%d%.]+),([%-%d%.]+),(%d+)%s*$")
        local px1, py1 = tonumber(x1), tonumber(y1)
        local px2, py2, brush = tonumber(x2), tonumber(y2), tonumber(color)
        if px1 and py1 and px2 and py2 and brush and
            brush >= 1 and brush <= #palette and #state.strokes < 220 then
            state.strokes[#state.strokes + 1] = {
                x1 = math.max(-1, math.min(1, px1)),
                y1 = math.max(-1, math.min(1, py1)),
                x2 = math.max(-1, math.min(1, px2)),
                y2 = math.max(-1, math.min(1, py2)),
                color = brush
            }
        end
    end
end

local function saveOutfit()
    if not love.filesystem then
        tell("This runtime cannot save outfit data.")
        return
    end
    local lines = {}
    for i, stroke in ipairs(state.strokes) do
        lines[i] = string.format("%.3f,%.3f,%.3f,%.3f,%d",
            stroke.x1, stroke.y1, stroke.x2, stroke.y2, stroke.color)
    end
    local ok = love.filesystem.write("gilla-outfit.txt", table.concat(lines, "\n"))
    tell(ok and "Outfit saved on this device." or "Could not save outfit.")
end

local function validPassiveSelection(selection)
    if type(selection) ~= "table" then return false end
    local seen = {}
    local count = 0
    for _, index in ipairs(selection) do
        if type(index) ~= "number" or index < 1 or index > #passives or
            index ~= math.floor(index) or seen[index] then
            return false
        end
        seen[index] = true
        count = count + 1
    end
    return count == 3
end

local function saveCustomMonsters()
    if not love.filesystem then
        tell("This runtime cannot save custom monsters.")
        return false
    end
    local lines = {}
    for i, build in ipairs(customMonsters) do
        if not validPassiveSelection(build.passives) then
            tell("Custom monster needs exactly three passives before saving.")
            return false
        end
        lines[i] = table.concat({
            build.model, build.accessory, build.color,
            build.passives[1], build.passives[2], build.passives[3]
        }, ",")
    end
    local ok = love.filesystem.write("gilla-custom-monsters.txt",
        table.concat(lines, "\n"))
    if not ok then tell("Could not save custom monsters.") end
    return ok
end

local function loadCustomMonsters()
    if not love.filesystem or
        not love.filesystem.getInfo("gilla-custom-monsters.txt") then
        return
    end
    for line in love.filesystem.lines("gilla-custom-monsters.txt") do
        local values = {}
        for value in line:gmatch("[^,]+") do
            values[#values + 1] = tonumber(value)
        end
        local build = {
            model = values[1], accessory = values[2], color = values[3],
            passives = {values[4], values[5], values[6]}
        }
        if #values == 6 and build.model and build.model >= 1 and
            build.model <= #monsters and build.model == math.floor(build.model) and
            build.accessory and build.accessory >= 1 and
            build.accessory <= #accessories and
            build.color and build.color >= 1 and build.color <= #palette and
            validPassiveSelection(build.passives) and #customMonsters < 12 then
            customMonsters[#customMonsters + 1] = build
        end
    end
end

local function currentCustom()
    return state.selectedCustom and customMonsters[state.selectedCustom] or nil
end

local function hasPassive(index)
    local build = currentCustom()
    if not build then return false end
    for _, passive in ipairs(build.passives) do
        if passive == index then return true end
    end
    return false
end

local function passiveSpeedBonus(running)
    return (hasPassive(10) and 20 or 0) +
        (hasPassive(3) and 12 or 0) +
        (hasPassive(21) and 10 or 0) +
        (running and hasPassive(22) and 25 or 0) +
        (running and hasPassive(41) and 20 or 0)
end

local function outfitColor()
    return cosmetics[state.cosmetic].color
end

local function drawOutfitStrokes(centerX, centerY, radiusX, radiusY, scale)
    for _, stroke in ipairs(state.strokes) do
        local color = palette[stroke.color] or palette[1]
        setColor(color)
        love.graphics.setLineWidth(math.max(1, 2 * scale))
        love.graphics.line(
            centerX + stroke.x1 * radiusX,
            centerY + stroke.y1 * radiusY,
            centerX + stroke.x2 * radiusX,
            centerY + stroke.y2 * radiusY
        )
        love.graphics.circle("fill",
            centerX + stroke.x2 * radiusX,
            centerY + stroke.y2 * radiusY,
            math.max(1.5, 1.5 * scale))
    end
end

local function drawMonsterFace(kind, x, y, scale, bob, side, phase, color)
    local faceX = x + side * 1.5 * scale
    local faceY = y + 6 * scale + bob
    local headColor = kind == 0 and color or
        kind == 3 and {0.64, 0.62, 0.48} or
        kind == 4 and {0.67, 0.64, 0.56} or
        (kind == 1 or kind == 5 or kind == 2) and {0.67, 0.68, 0.64} or
        kind == 6 and {0.7, 0.25, 0.24} or {0.79, 0.72, 0.58}
    love.graphics.setColor(0.018, 0.024, 0.023, 1)
    love.graphics.ellipse("fill", faceX, faceY + 1 * scale,
        (kind == 1 and 6 or 6.8) * scale, (kind == 3 and 7 or 6.5) * scale)
    setColor(headColor)
    love.graphics.ellipse("fill", faceX, faceY,
        (kind == 1 and 5 or kind == 5 and 6.5 or kind == 3 and 8 or
            kind == 4 and 7 or 6.2) * scale,
        (kind == 1 and 6.5 or kind == 5 and 5.8 or kind == 3 and 8.5 or
            kind == 4 and 6.5 or 5.8) * scale)

    if kind == 0 then
        for eyeSide = -1, 1, 2 do
            local eyeX = faceX + eyeSide * 2.45 * scale
            local eyeY = faceY - 0.9 * scale
            love.graphics.setColor(0.97, 0.95, 0.87, 1)
            love.graphics.ellipse("fill", eyeX, eyeY, 2.35 * scale, 2.9 * scale)
            love.graphics.setColor(0.035, 0.04, 0.04, 1)
            love.graphics.circle("fill", eyeX + side * 0.35 * scale,
                eyeY + 0.1 * scale, 1.1 * scale)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.circle("fill", eyeX + side * 0.05 * scale,
                eyeY - 0.55 * scale, 0.48 * scale)
        end
        love.graphics.setColor(0.025, 0.065, 0.12, 1)
        love.graphics.arc("line", "open", faceX, faceY + 3.2 * scale,
            2.6 * scale, 0.2, math.pi - 0.2)
    elseif kind == 1 then
        love.graphics.setColor(0.18, 0.04, 0.045, 1)
        love.graphics.ellipse("fill", faceX, faceY + 0.1 * scale,
            5.4 * scale, 5.7 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.045, 0.025, 0.025, 1)
            love.graphics.ellipse("fill", faceX + eyeSide * 2.1 * scale,
                faceY - 1.2 * scale, 1.8 * scale, 2.6 * scale)
            love.graphics.setColor(0.91, 0.12, 0.07, 1)
            love.graphics.circle("fill", faceX + eyeSide * 2.1 * scale,
                faceY - 0.5 * scale, 0.62 * scale)
        end
        love.graphics.setColor(0.035, 0.025, 0.024, 1)
        love.graphics.ellipse("fill", faceX, faceY + 3.1 * scale,
            4.2 * scale, 2 * scale)
        for tooth = -2, 2 do
            love.graphics.setColor(0.88, 0.81, 0.67, 1)
            love.graphics.polygon("fill",
                faceX + tooth * 1.45 * scale, faceY + 1.7 * scale,
                faceX + (tooth * 1.45 + 0.65) * scale, faceY + 1.7 * scale,
                faceX + tooth * 1.45 * scale, faceY + 3.4 * scale)
        end
    elseif kind == 2 then
        love.graphics.setColor(0.085, 0.075, 0.069, 1)
        love.graphics.rectangle("fill", faceX - 5.3 * scale,
            faceY - 2.3 * scale, 10.6 * scale, 5.6 * scale, 2 * scale, 2 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.95, 0.17, 0.08, 1)
            love.graphics.ellipse("fill", faceX + eyeSide * 2.35 * scale,
                faceY - 0.6 * scale, 1.4 * scale, 1.15 * scale)
            love.graphics.setColor(1, 0.62, 0.24, 0.9)
            love.graphics.circle("fill", faceX + eyeSide * 2.35 * scale,
                faceY - 0.6 * scale, 0.45 * scale)
        end
        love.graphics.setColor(0.54, 0.58, 0.56, 1)
        love.graphics.rectangle("fill", faceX - 3.7 * scale,
            faceY + 2.1 * scale, 7.4 * scale, 2.1 * scale)
        love.graphics.setColor(0.12, 0.1, 0.09, 1)
        for tooth = -2, 2 do
            love.graphics.line(faceX + tooth * 1.35 * scale,
                faceY + 2.1 * scale, faceX + tooth * 1.35 * scale,
                faceY + 4.2 * scale)
        end
        love.graphics.setColor(0.81, 0.52, 0.22, 1)
        love.graphics.circle("fill", faceX - 4.3 * scale,
            faceY + 4.8 * scale, 0.65 * scale)
    elseif kind == 3 then
        love.graphics.setColor(0.76, 0.7, 0.54, 1)
        love.graphics.ellipse("fill", faceX, faceY + 1 * scale,
            6.2 * scale, 5.8 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.13, 0.075, 0.055, 1)
            love.graphics.ellipse("fill", faceX + eyeSide * 2.45 * scale,
                faceY - 1 * scale, 2.3 * scale, 3 * scale)
            love.graphics.setColor(0.035, 0.03, 0.028, 1)
            love.graphics.circle("fill", faceX + eyeSide * 2.45 * scale,
                faceY - 0.8 * scale, 1.15 * scale)
        end
        love.graphics.setColor(0.22, 0.1, 0.07, 1)
        love.graphics.ellipse("fill", faceX, faceY + 3.3 * scale,
            3.2 * scale, 1.7 * scale)
        love.graphics.setColor(0.85, 0.8, 0.65, 1)
        for tooth = -2, 2 do
            love.graphics.line(faceX + tooth * 1.25 * scale,
                faceY + 2.4 * scale, faceX + tooth * 1.25 * scale,
                faceY + 4 * scale)
        end
    elseif kind == 4 then
        love.graphics.setColor(0.77, 0.72, 0.63, 1)
        love.graphics.ellipse("fill", faceX, faceY,
            6.5 * scale, 5.8 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.12, 0.085, 0.071, 1)
            love.graphics.ellipse("fill", faceX + eyeSide * 2.55 * scale,
                faceY - 1 * scale, 2.4 * scale, 2.9 * scale)
            love.graphics.setColor(0.035, 0.03, 0.028, 1)
            love.graphics.circle("fill", faceX + eyeSide * 2.55 * scale,
                faceY - 0.6 * scale, 1.25 * scale)
        end
        love.graphics.setColor(0.1, 0.065, 0.055, 1)
        love.graphics.ellipse("fill", faceX, faceY + 3.4 * scale,
            3.4 * scale, 2 * scale)
        love.graphics.setColor(0.86, 0.77, 0.62, 1)
        love.graphics.line(faceX - 2 * scale, faceY + 3 * scale,
            faceX - 2 * scale, faceY + 4.8 * scale)
        love.graphics.line(faceX + 2 * scale, faceY + 3 * scale,
            faceX + 2 * scale, faceY + 4.8 * scale)
    elseif kind == 5 then
        love.graphics.setColor(0.76, 0.65, 0.53, 1)
        love.graphics.ellipse("fill", faceX, faceY + 0.5 * scale,
            5.5 * scale, 5.4 * scale)
        love.graphics.setColor(0.16, 0.1, 0.085, 1)
        love.graphics.ellipse("fill", faceX, faceY + 0.2 * scale,
            5 * scale, 3 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.91, 0.13, 0.07, 1)
            love.graphics.circle("fill", faceX + eyeSide * 2.1 * scale,
                faceY - 0.1 * scale, 1.15 * scale)
            love.graphics.setColor(1, 0.62, 0.2, 1)
            love.graphics.circle("fill", faceX + eyeSide * 2.1 * scale,
                faceY - 0.1 * scale, 0.45 * scale)
        end
        love.graphics.setColor(0.07, 0.045, 0.04, 1)
        love.graphics.rectangle("fill", faceX - 3.6 * scale,
            faceY + 2.5 * scale, 7.2 * scale, 2.1 * scale)
        love.graphics.setColor(0.9, 0.79, 0.6, 1)
        for tooth = -2, 2 do
            love.graphics.polygon("fill",
                faceX + tooth * 1.4 * scale, faceY + 2.5 * scale,
                faceX + (tooth * 1.4 + 0.6) * scale, faceY + 2.5 * scale,
                faceX + tooth * 1.4 * scale, faceY + 4.4 * scale)
        end
    elseif kind == 6 then
        love.graphics.setColor(0.72, 0.5, 0.41, 1)
        love.graphics.ellipse("fill", faceX, faceY,
            5.6 * scale, 5.7 * scale)
        for eyeSide = -1, 1, 2 do
            love.graphics.setColor(0.08, 0.035, 0.034, 1)
            love.graphics.ellipse("fill", faceX + eyeSide * 2.35 * scale,
                faceY - 0.7 * scale, 2 * scale, 2.7 * scale)
        end
        love.graphics.setColor(0.08, 0.025, 0.03, 1)
        love.graphics.ellipse("fill", faceX, faceY + 3.4 * scale,
            2.5 * scale, 2.3 * scale)
        love.graphics.setColor(0.88, 0.76, 0.57, 1)
        for fang = -1, 1, 2 do
            love.graphics.polygon("fill",
                faceX + fang * 1.5 * scale, faceY + 2 * scale,
                faceX + (fang * 1.5 + 0.8) * scale, faceY + 2.2 * scale,
                faceX + fang * 1.3 * scale, faceY + 4.5 * scale)
        end
    else
        love.graphics.setColor(0.65, 0.11, 0.58, 0.9)
        love.graphics.ellipse("line", faceX, faceY + 0.5 * scale,
            5.5 * scale, 5.5 * scale)
        love.graphics.setColor(0.94, 0.29, 0.78, 1)
        for eyeSide = -1, 1, 2 do
            love.graphics.circle("fill", faceX + eyeSide * 2.25 * scale,
                faceY - 0.5 * scale, 1.2 * scale)
        end
        love.graphics.setColor(0.09, 0.025, 0.09, 1)
        love.graphics.line(faceX - 2.8 * scale, faceY + 3.3 * scale,
            faceX, faceY + 4.5 * scale, faceX + 2.8 * scale,
            faceY + 3.3 * scale)
    end
end

local function drawCharacter(x, y, color, scale, custom, kind, phase, facing,
    running, frost, accessory, hasLegs, rainbowAura, sprinting)
    kind = kind or 0
    phase = phase or state.animationTime
    facing = facing or 1
    local strideRate = sprinting and 13 or 8
    local step = running and math.sin(phase * strideRate) or
        math.sin(phase * 3.2) * 0.16
    local limbSway = running and math.sin(phase * (sprinting and 9 or 5.5)) or
        math.sin(phase * 2.4) * 0.35
    local bob = running and math.abs(math.sin(phase * strideRate)) *
        (sprinting and 1.6 or 0.9) or
        math.sin(phase * 3.2) * 0.55
    local rx = (kind == 4 and 11 or kind == 1 and 7 or kind == 5 and 11 or
        kind == 0 and 9.5 or 9) * scale
    local ry = (kind == 6 and 13 or kind == 1 and 15 or kind == 5 and 12 or
        kind == 0 and 11 or 10) * scale
    local bodyY = y + 16 * scale + bob
    local side = facing < 0 and -1 or 1

    if frost then
        love.graphics.setColor(0.35, 0.82, 0.98, 0.2)
        love.graphics.ellipse("fill", x, bodyY, rx + 7 * scale, ry + 8 * scale)
        love.graphics.setColor(0.59, 0.89, 0.98, 0.72)
        love.graphics.ellipse("line", x, bodyY, rx + 5 * scale, ry + 6 * scale)
        love.graphics.circle("fill", x - 12 * scale, bodyY - 5 * scale, scale)
        love.graphics.circle("fill", x + 12 * scale, bodyY + 3 * scale, scale)
    end

    setColor({0.018, 0.026, 0.028}, 0.72)
    love.graphics.ellipse("fill", x, y + 28 * scale, 10 * scale, 2.4 * scale)

    if hasLegs and kind ~= 5 then
        local legSwing = running and math.sin(phase * strideRate) *
            (sprinting and 4 or 2.5) or
            math.sin(phase * 3.2) * 0.6
        setColor(color)
        love.graphics.setLineWidth(math.max(1, 3.5 * scale))
        love.graphics.line(x - 3 * scale, y + 19 * scale,
            x - 5 * scale - legSwing * scale, y + 27 * scale)
        love.graphics.line(x + 3 * scale, y + 19 * scale,
            x + 5 * scale + legSwing * scale, y + 27 * scale)
        love.graphics.line(x - 5 * scale - legSwing * scale, y + 27 * scale,
            x - 1 * scale - legSwing * scale, y + 28 * scale)
        love.graphics.line(x + 5 * scale + legSwing * scale, y + 27 * scale,
            x + 9 * scale + legSwing * scale, y + 28 * scale)
    end

    if kind == 5 then
        setColor({0.3, 0.15, 0.13})
        love.graphics.setLineWidth(math.max(1, 4.2 * scale))
        love.graphics.line(x - 3.5 * scale, y + 21 * scale,
            x - 5 * scale - step * scale, y + 29 * scale)
        love.graphics.line(x + 3.5 * scale, y + 21 * scale,
            x + 5 * scale + step * scale, y + 29 * scale)
        love.graphics.setLineWidth(math.max(1, 3 * scale))
        love.graphics.line(x - 5 * scale - step * scale, y + 29 * scale,
            x - 1 * scale - step * scale, y + 29 * scale)
        love.graphics.line(x + 5 * scale + step * scale, y + 29 * scale,
            x + 9 * scale + step * scale, y + 29 * scale)
        setColor({0.18, 0.105, 0.09})
        love.graphics.polygon("fill",
            x - 8 * scale - step * scale, y + 27 * scale,
            x - 1 * scale - step * scale, y + 27 * scale,
            x + 1 * scale - step * scale, y + 30 * scale,
            x - 7 * scale - step * scale, y + 30 * scale)
        love.graphics.polygon("fill",
            x + 2 * scale + step * scale, y + 27 * scale,
            x + 9 * scale + step * scale, y + 27 * scale,
            x + 12 * scale + step * scale, y + 30 * scale,
            x + 3 * scale + step * scale, y + 30 * scale)
    end

    local armSwing = (kind == 0 and step * 3 or kind == 1 and step * 2 or 0) * scale
    if kind == 1 then
        for armSide = -1, 1, 2 do
            local shoulderX = x + armSide * 5 * scale
            local elbowX = x + armSide * 7 * scale + armSwing * armSide * 0.45
            local handX = x + armSide * 9 * scale + armSwing * armSide
            local shoulderY = bodyY - 2 * scale
            local elbowY = bodyY + 10 * scale
            local handY = bodyY + 23 * scale
            setColor({0.65, 0.66, 0.63})
            love.graphics.setLineWidth(math.max(1, 4 * scale))
            love.graphics.line(shoulderX, shoulderY, elbowX, elbowY)
            setColor({0.77, 0.13, 0.11})
            love.graphics.setLineWidth(math.max(1, 4.5 * scale))
            love.graphics.line(elbowX, elbowY, handX, handY)
            love.graphics.circle("fill", handX, handY, 3 * scale)
            love.graphics.setLineWidth(math.max(1, 1.8 * scale))
            for finger = -1, 2 do
                local startX = handX + finger * 1.45 * scale
                local endX = startX + finger * 0.9 * scale
                love.graphics.line(startX, handY + 1.5 * scale,
                    endX, handY + (6 + math.abs(finger % 2)) * scale)
            end
        end
    elseif kind == 2 then
        local weaponX = x - side * 17 * scale + limbSway * 2.2 * scale
        setColor({0.32, 0.16, 0.15})
        love.graphics.setLineWidth(math.max(1, 5 * scale))
        love.graphics.line(x - 5 * scale, bodyY - 2 * scale,
            x - 13 * scale, bodyY + 8 * scale)
        love.graphics.line(x - 13 * scale, bodyY + 8 * scale,
            weaponX, bodyY + 19 * scale)
        love.graphics.line(x + 5 * scale, bodyY - 2 * scale,
            x + 17 * scale, bodyY + 10 * scale)
        love.graphics.line(x + 17 * scale, bodyY + 10 * scale,
            x + (29 + limbSway * 2) * scale,
            bodyY + (29 + math.abs(limbSway)) * scale)
        setColor({0.24, 0.13, 0.12})
        love.graphics.rectangle("fill", weaponX - 4 * scale,
            bodyY - 23 * scale, 8 * scale, 39 * scale, 3 * scale, 3 * scale)
        love.graphics.setColor(0.58, 0.61, 0.59, 1)
        love.graphics.rectangle("line", weaponX - 4 * scale,
            bodyY - 23 * scale, 8 * scale, 39 * scale, 3 * scale, 3 * scale)
        love.graphics.setColor(0.55, 0.17, 0.14, 1)
        love.graphics.rectangle("fill", weaponX - 2.5 * scale,
            bodyY - 20 * scale, 5 * scale, 32 * scale)
        setColor({0.75, 0.72, 0.65})
        for tooth = 0, 5 do
            local toothY = bodyY - 18 * scale + tooth * 5.5 * scale
            love.graphics.polygon("fill",
                weaponX - 4 * scale, toothY,
                weaponX - 7 * scale, toothY + 2.5 * scale,
                weaponX - 4 * scale, toothY + 4 * scale)
            love.graphics.polygon("fill",
                weaponX + 4 * scale, toothY,
                weaponX + 7 * scale, toothY + 2.5 * scale,
                weaponX + 4 * scale, toothY + 4 * scale)
        end
        setColor({0.39, 0.4, 0.38})
        love.graphics.rectangle("fill", weaponX - 6 * scale,
            bodyY + 11 * scale, 12 * scale, 7 * scale, 2 * scale, 2 * scale)
    elseif kind == 3 then
        setColor({0.36, 0.2, 0.17})
        love.graphics.setLineWidth(math.max(1, 4.5 * scale))
        for armSide = -1, 1, 2 do
            local shoulderX = x + armSide * 5 * scale
            local elbowX = x + armSide * 12 * scale
            local handX = x + armSide * 15 * scale
            local shoulderY = bodyY - 2 * scale
            local elbowY = bodyY + (11 + limbSway * armSide * 1.4) * scale
            local handY = bodyY + (28 + limbSway * armSide * 2) * scale
            love.graphics.line(shoulderX, shoulderY, elbowX, elbowY)
            love.graphics.line(elbowX, elbowY, handX, handY)
            setColor({0.32, 0.13, 0.12})
            love.graphics.circle("fill", handX, handY, 3.6 * scale)
            love.graphics.setLineWidth(math.max(1, 1.8 * scale))
            for finger = -1, 2 do
                local startX = handX + finger * 1.7 * scale
                love.graphics.line(startX, handY + 1 * scale,
                    startX + finger * 1.7 * scale,
                    handY + (6 + math.abs(finger % 2)) * scale)
            end
            setColor({0.36, 0.2, 0.17})
            love.graphics.setLineWidth(math.max(1, 4.5 * scale))
        end
    elseif kind == 4 then
        setColor({0.14, 0.145, 0.14})
        love.graphics.setLineWidth(math.max(1, 9 * scale))
        love.graphics.line(x - 6 * scale, bodyY - 2 * scale,
            x - 21 * scale, bodyY - (10 + limbSway * 1.7) * scale)
        love.graphics.line(x - 21 * scale,
            bodyY - (10 + limbSway * 1.7) * scale,
            x - 35 * scale, bodyY - (7 + limbSway * 1.7) * scale)
        love.graphics.ellipse("fill", x - 36 * scale,
            bodyY - (7 + limbSway * 1.7) * scale, 10 * scale, 8 * scale)
        setColor({0.23, 0.12, 0.11})
        love.graphics.rectangle("fill", x - 39 * scale,
            bodyY - 12 * scale, 10 * scale, 4 * scale)
        setColor({0.39, 0.16, 0.15})
        love.graphics.setLineWidth(math.max(1, 5 * scale))
        love.graphics.line(x + 5 * scale, bodyY - 2 * scale,
            x + 17 * scale, bodyY + (10 + limbSway * 1.7) * scale)
        love.graphics.line(x + 17 * scale,
            bodyY + (10 + limbSway * 1.7) * scale,
            x + 20 * scale, bodyY + (29 + limbSway * 2) * scale)
        love.graphics.circle("fill", x + 20 * scale,
            bodyY + (30 + limbSway * 2) * scale, 3.8 * scale)
        love.graphics.setLineWidth(math.max(1, 1.8 * scale))
        for finger = -1, 2 do
            love.graphics.line(x + 20 * scale + finger * 1.5 * scale,
                bodyY + 32 * scale,
                x + 20 * scale + finger * 2.2 * scale,
                bodyY + (38 + math.abs(finger % 2)) * scale)
        end
    elseif kind == 6 then
        local sway = limbSway * 3 * scale
        setColor({0.4, 0.12, 0.14})
        love.graphics.setLineWidth(math.max(1, 5 * scale))
        love.graphics.line(x - 5 * scale, bodyY - 2 * scale,
            x - 20 * scale + sway, bodyY + 8 * scale)
        love.graphics.line(x - 20 * scale + sway, bodyY + 8 * scale,
            x - 31 * scale + sway, bodyY - 9 * scale)
        love.graphics.line(x + 5 * scale, bodyY - 2 * scale,
            x + 17 * scale - sway, bodyY + 11 * scale)
        love.graphics.line(x + 17 * scale - sway, bodyY + 11 * scale,
            x + 31 * scale - sway, bodyY + 31 * scale)
        setColor(color)
        love.graphics.circle("fill", x - 31 * scale + sway,
            bodyY - 9 * scale, 4 * scale)
        love.graphics.circle("fill", x + 31 * scale - sway,
            bodyY + 31 * scale, 4 * scale)
        for finger = -1, 1 do
            love.graphics.line(x - 31 * scale + sway + finger * 2 * scale,
                bodyY - 11 * scale,
                x - 34 * scale + sway + finger * 3 * scale,
                bodyY - 15 * scale)
            love.graphics.line(x + 31 * scale - sway + finger * 2 * scale,
                bodyY + 33 * scale,
                x + 34 * scale - sway + finger * 3 * scale,
                bodyY + 39 * scale)
        end
    elseif kind == 0 then
        for armSide = -1, 1, 2 do
            local shoulderX = x + armSide * 5 * scale
            local elbowX = x + armSide * 11 * scale + armSwing * armSide * 0.45
            local handX = x + armSide * 16 * scale + armSwing * armSide
            local shoulderY = bodyY - 2 * scale
            local elbowY = bodyY + 7 * scale - armSwing * armSide * 0.25
            local handY = bodyY + 18 * scale + armSwing * armSide * 0.35
            setColor({0.025, 0.07, 0.16})
            love.graphics.setLineWidth(math.max(1, 4.5 * scale))
            love.graphics.line(shoulderX, shoulderY, elbowX, elbowY)
            love.graphics.line(elbowX, elbowY, handX, handY)
            setColor(color)
            love.graphics.circle("fill", handX, handY, 2.8 * scale)
        end
    else
        setColor(kind == 5 and {0.3, 0.15, 0.13} or {0.028, 0.035, 0.034})
        love.graphics.setLineWidth(math.max(1, scale *
            (kind == 0 and 4 or kind == 5 and 3.5 or 2.5)))
        love.graphics.line(x - 5 * scale, bodyY - 2 * scale,
            x - 9 * scale * side + armSwing,
            bodyY + 9 * scale + math.abs(armSwing) * 0.35)
        love.graphics.line(x + 5 * scale, bodyY - 2 * scale,
            x + 10 * scale * side - armSwing,
            bodyY + 8 * scale - math.abs(armSwing) * 0.35)
    end
    love.graphics.setLineWidth(math.max(1, 2.5 * scale))

    if kind == 2 then
        setColor({0.29, 0.16, 0.15})
        love.graphics.ellipse("fill", x, bodyY, 10 * scale, 12 * scale)
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, 7 * scale, 9 * scale)
        setColor({0.72, 0.68, 0.59})
        love.graphics.ellipse("fill", x, bodyY + 6 * scale,
            4 * scale, 5.5 * scale)
        setColor({0.49, 0.43, 0.37})
        love.graphics.rectangle("fill", x - 8 * scale, bodyY - 8 * scale,
            3 * scale, 9 * scale)
        love.graphics.rectangle("fill", x + 5 * scale, bodyY - 4 * scale,
            3 * scale, 11 * scale)
    elseif kind == 3 then
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, rx, ry)
        setColor({0.64, 0.61, 0.46})
        love.graphics.ellipse("fill", x, bodyY + 5 * scale,
            4.8 * scale, 6.5 * scale)
        setColor({0.34, 0.12, 0.11})
        love.graphics.rectangle("fill", x - 7 * scale, bodyY + 8 * scale,
            14 * scale, 4 * scale)
        setColor({0.55, 0.23, 0.18})
        love.graphics.circle("fill", x - 4 * scale, bodyY + 9 * scale,
            1.2 * scale)
        love.graphics.circle("fill", x + 3 * scale, bodyY + 9 * scale,
            1 * scale)
    elseif kind == 4 then
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, rx + 3 * scale, ry + 3 * scale)
        setColor({0.55, 0.21, 0.18})
        love.graphics.ellipse("fill", x, bodyY - 5 * scale,
            9 * scale, 7 * scale)
        setColor({0.69, 0.58, 0.48})
        love.graphics.ellipse("fill", x, bodyY + 5 * scale,
            4.5 * scale, 6 * scale)
        setColor({0.43, 0.16, 0.14})
        love.graphics.rectangle("fill", x - 7 * scale, bodyY + 8 * scale,
            14 * scale, 4 * scale)
        setColor({0.22, 0.14, 0.12})
        love.graphics.circle("fill", x - 5 * scale, bodyY + 10 * scale, scale)
        love.graphics.circle("fill", x + 3 * scale, bodyY + 10 * scale, scale)
    elseif kind == 5 then
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, rx, ry)
        setColor({0.55, 0.25, 0.21})
        love.graphics.ellipse("fill", x, bodyY - 5 * scale,
            9 * scale, 6 * scale)
        setColor({0.64, 0.3, 0.24})
        love.graphics.ellipse("fill", x - 5 * scale, bodyY + 4 * scale,
            2.3 * scale, 4 * scale)
        love.graphics.ellipse("fill", x + 5 * scale, bodyY - 1 * scale,
            1.8 * scale, 3.2 * scale)
        local weaponX = x - side * 11 * scale + limbSway * 1.8 * scale
        local weaponTopY = bodyY - 8 * scale
        setColor({0.37, 0.23, 0.13})
        love.graphics.setLineWidth(math.max(1, 2.8 * scale))
        love.graphics.line(weaponX - side * 4 * scale, weaponTopY,
            weaponX, bodyY + 18 * scale)
        setColor({0.68, 0.7, 0.67})
        love.graphics.polygon("fill",
            weaponX - side * 11 * scale, weaponTopY - 3 * scale,
            weaponX + side * 4 * scale, weaponTopY - 7 * scale,
            weaponX + side * 7 * scale, weaponTopY - 3 * scale,
            weaponX + side * 2 * scale, weaponTopY + 1 * scale,
            weaponX - side * 12 * scale, weaponTopY + 2 * scale)
        setColor({0.42, 0.45, 0.44})
        love.graphics.line(weaponX - side * 10 * scale, weaponTopY - 2 * scale,
            weaponX + side * 4 * scale, weaponTopY - 6 * scale)
    elseif kind == 6 then
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, rx, ry)
        setColor({0.82, 0.53, 0.49})
        love.graphics.ellipse("fill", x, bodyY + 6 * scale,
            4.5 * scale, 6.5 * scale)
        setColor({0.38, 0.12, 0.12})
        love.graphics.polygon("fill",
            x - 7 * scale, bodyY - 7 * scale,
            x - 11 * scale, bodyY - 14 * scale,
            x - 4 * scale, bodyY - 10 * scale)
        love.graphics.polygon("fill",
            x + 6 * scale, bodyY - 8 * scale,
            x + 10 * scale, bodyY - 15 * scale,
            x + 11 * scale, bodyY - 7 * scale)
        setColor({0.73, 0.57, 0.31})
        love.graphics.polygon("fill",
            x - 5 * scale, bodyY - 9 * scale,
            x - 9 * scale, bodyY - 18 * scale,
            x - 2 * scale, bodyY - 11 * scale)
        love.graphics.polygon("fill",
            x + 4 * scale, bodyY - 10 * scale,
            x + 8 * scale, bodyY - 19 * scale,
            x + 10 * scale, bodyY - 9 * scale)
        local spearTipX, spearTipY = x - 46 * scale, y - 1 * scale
        local spearBaseX, spearBaseY = x + 42 * scale, y + 49 * scale
        setColor({0.24, 0.13, 0.1})
        love.graphics.setLineWidth(math.max(1, 2.4 * scale))
        love.graphics.line(spearTipX, spearTipY, spearBaseX, spearBaseY)
        setColor({0.63, 0.67, 0.66})
        love.graphics.polygon("fill",
            spearTipX - 2 * scale, spearTipY + 4 * scale,
            spearTipX + 1 * scale, spearTipY - 9 * scale,
            spearTipX + 5 * scale, spearTipY + 3 * scale)
        setColor({0.77, 0.7, 0.48})
        love.graphics.polygon("fill",
            spearBaseX - 2 * scale, spearBaseY - 3 * scale,
            spearBaseX + 3 * scale, spearBaseY + 8 * scale,
            spearBaseX - 4 * scale, spearBaseY + 3 * scale)
    else
        setColor(color)
        love.graphics.ellipse("fill", x, bodyY, rx, ry)
    end

    love.graphics.setColor(0.018, 0.022, 0.02, 0.48)
    love.graphics.ellipse("line", x, bodyY, rx * 0.96, ry * 0.96)
    if kind == 0 then
        love.graphics.setColor(0.25, 0.63, 0.98, 0.65)
        love.graphics.ellipse("fill", x - side * 2 * scale,
            bodyY - 2 * scale, 4.5 * scale, 7 * scale)
        love.graphics.setColor(0.035, 0.17, 0.36, 0.8)
        love.graphics.ellipse("line", x, bodyY, rx * 0.96, ry * 0.96)
    elseif kind == 1 then
        love.graphics.setColor(0.9, 0.84, 0.72, 0.76)
        love.graphics.ellipse("fill", x, bodyY + 1 * scale,
            4.2 * scale, 6.2 * scale)
        love.graphics.setColor(0.38, 0.08, 0.07, 0.78)
        love.graphics.polygon("fill",
            x - 2 * scale, bodyY - 8 * scale,
            x + 1 * scale, bodyY - 5 * scale,
            x - 1 * scale, bodyY - 1 * scale,
            x + 2 * scale, bodyY + 2 * scale,
            x, bodyY + 8 * scale,
            x - 1 * scale, bodyY + 3 * scale,
            x + 1 * scale, bodyY - 1 * scale)
        love.graphics.setColor(0.34, 0.27, 0.23, 0.8)
        for rib = -1, 1, 2 do
            love.graphics.line(x + rib * 3 * scale, bodyY - 1 * scale,
                x + rib * 4 * scale, bodyY + 4 * scale)
        end
    elseif kind == 2 then
        love.graphics.setColor(0.18, 0.2, 0.2, 0.9)
        love.graphics.rectangle("fill", x - 6 * scale, bodyY - 5 * scale,
            12 * scale, 9 * scale, 2 * scale, 2 * scale)
        love.graphics.setColor(0.76, 0.43, 0.18, 1)
        love.graphics.rectangle("line", x - 6 * scale, bodyY - 5 * scale,
            12 * scale, 9 * scale, 2 * scale, 2 * scale)
        love.graphics.setColor(0.95, 0.17, 0.08, 1)
        love.graphics.rectangle("fill", x - 2 * scale, bodyY - 2 * scale,
            4 * scale, 2 * scale)
        love.graphics.setColor(0.68, 0.65, 0.54, 1)
        love.graphics.circle("fill", x - 4.2 * scale, bodyY - 3.5 * scale,
            0.7 * scale)
        love.graphics.circle("fill", x + 4.2 * scale, bodyY - 3.5 * scale,
            0.7 * scale)
    elseif kind == 3 then
        love.graphics.setColor(0.79, 0.74, 0.59, 0.72)
        love.graphics.ellipse("fill", x, bodyY + 2 * scale,
            4.5 * scale, 6.3 * scale)
        love.graphics.setColor(0.21, 0.25, 0.12, 0.8)
        love.graphics.circle("fill", x - 7 * scale, bodyY - 4 * scale,
            1.8 * scale)
        love.graphics.circle("fill", x + 6 * scale, bodyY + 5 * scale,
            2.1 * scale)
        love.graphics.setColor(0.65, 0.69, 0.48, 0.8)
        love.graphics.arc("line", "open", x + 6 * scale, bodyY + 5 * scale,
            1.7 * scale, 0, math.pi)
    elseif kind == 4 then
        love.graphics.setColor(0.71, 0.67, 0.57, 0.62)
        love.graphics.ellipse("fill", x + 1 * scale, bodyY + 2 * scale,
            4.7 * scale, 6.7 * scale)
        love.graphics.setColor(0.47, 0.13, 0.1, 0.78)
        love.graphics.ellipse("fill", x - 6 * scale, bodyY - 6 * scale,
            3.3 * scale, 4 * scale)
        love.graphics.setColor(0.25, 0.2, 0.16, 0.9)
        love.graphics.line(x - 5 * scale, bodyY + 3 * scale,
            x - 2 * scale, bodyY + 6 * scale,
            x - 4 * scale, bodyY + 9 * scale)
    elseif kind == 5 then
        love.graphics.setColor(0.55, 0.24, 0.19, 0.85)
        love.graphics.ellipse("fill", x, bodyY - 6 * scale,
            8 * scale, 5 * scale)
        love.graphics.setColor(0.72, 0.61, 0.49, 0.75)
        love.graphics.ellipse("fill", x + 1 * scale, bodyY + 3 * scale,
            4 * scale, 5.2 * scale)
        love.graphics.setColor(0.19, 0.11, 0.09, 0.9)
        love.graphics.line(x - 6 * scale, bodyY - 4 * scale,
            x + 4 * scale, bodyY + 7 * scale)
        love.graphics.setColor(0.79, 0.64, 0.38, 0.9)
        for rivet = -1, 1, 2 do
            love.graphics.circle("fill", x + rivet * 5 * scale,
                bodyY - 3 * scale, 0.8 * scale)
        end
    elseif kind == 6 then
        love.graphics.setColor(0.85, 0.72, 0.6, 0.77)
        love.graphics.ellipse("fill", x, bodyY + 3 * scale,
            4.7 * scale, 6.5 * scale)
        love.graphics.setColor(0.35, 0.08, 0.09, 0.9)
        love.graphics.line(x - 4 * scale, bodyY - 6 * scale,
            x - 1 * scale, bodyY - 2 * scale, x + 2 * scale,
            bodyY - 4 * scale, x + 5 * scale, bodyY + 1 * scale)
    elseif kind == 7 then
        love.graphics.setColor(0.42, 0.14, 0.47, 0.62)
        love.graphics.ellipse("fill", x, bodyY, 5 * scale, 7 * scale)
        love.graphics.setColor(0.92, 0.32, 0.79, 0.85)
        love.graphics.circle("fill", x, bodyY, 1.3 * scale)
    end

    if kind == 3 then
        setColor({0.25, 0.21, 0.13})
        love.graphics.circle("fill", x - 6 * scale, bodyY - 3 * scale, 2.2 * scale)
        love.graphics.circle("fill", x + 6 * scale, bodyY + 4 * scale, 1.8 * scale)
        love.graphics.circle("fill", x + 5 * scale, bodyY - 7 * scale, 1.6 * scale)
        setColor({0.75, 0.68, 0.49})
        love.graphics.circle("fill", x - 2 * scale, bodyY - 5 * scale, 1.1 * scale)
    elseif kind == 6 then
        setColor({0.71, 0.64, 0.49})
        love.graphics.polygon("fill", x - 5 * scale, y + 6 * scale,
            x - 9 * scale, y - 2 * scale, x - 1 * scale, y + 3 * scale)
        love.graphics.polygon("fill", x + 5 * scale, y + 6 * scale,
            x + 9 * scale, y - 2 * scale, x + 1 * scale, y + 3 * scale)
    elseif kind == 7 then
        setColor({0.38, 0.22, 0.42})
        love.graphics.polygon("fill", x - 6 * scale, bodyY - 5 * scale,
            x - 14 * scale, bodyY - 13 * scale, x - 10 * scale, bodyY + 2 * scale)
        love.graphics.polygon("fill", x + 6 * scale, bodyY - 5 * scale,
            x + 14 * scale, bodyY - 13 * scale, x + 10 * scale, bodyY + 2 * scale)
    end

    local headColor = kind == 0 and color or
        kind == 3 and {0.64, 0.62, 0.48} or
        kind == 4 and {0.55, 0.53, 0.47} or
        (kind == 1 or kind == 5 or kind == 2) and {0.67, 0.68, 0.64} or
        {0.79, 0.72, 0.58}
    setColor(headColor)
    love.graphics.ellipse("fill", x + side * 1.5 * scale, y + 6 * scale + bob,
        (kind == 1 and 5 or kind == 5 and 6.5 or kind == 3 and 8 or kind == 4 and 7 or 6.2) * scale,
        (kind == 1 and 6.5 or kind == 5 and 5.8 or kind == 3 and 8.5 or kind == 4 and 6.5 or 5.4) * scale)
    if kind == 0 then
        setColor({0.95, 0.91, 0.82})
        love.graphics.ellipse("fill", x - 2.3 * scale, y + 5 * scale + bob,
            2.2 * scale, 2.7 * scale)
        love.graphics.ellipse("fill", x + 2.3 * scale, y + 5 * scale + bob,
            2.2 * scale, 2.7 * scale)
        setColor({0.08, 0.065, 0.055})
        love.graphics.circle("fill", x - 1.8 * scale, y + 5.3 * scale + bob,
            1.15 * scale)
        love.graphics.circle("fill", x + 2.8 * scale, y + 5.3 * scale + bob,
            1.15 * scale)
        setColor({1, 1, 1})
        love.graphics.circle("fill", x - 2.2 * scale, y + 4.5 * scale + bob,
            0.5 * scale)
        love.graphics.circle("fill", x + 2.4 * scale, y + 4.5 * scale + bob,
            0.5 * scale)
    elseif kind == 1 then
        setColor({0.16, 0.075, 0.07})
        love.graphics.ellipse("fill", x, y + 6.5 * scale + bob,
            3.8 * scale, 3.2 * scale)
        setColor({0.92, 0.12, 0.08})
        love.graphics.circle("fill", x - 2 * scale, y + 5.8 * scale + bob,
            1.1 * scale)
        love.graphics.circle("fill", x + 2 * scale, y + 5.8 * scale + bob,
            1.1 * scale)
    else
        local eye = kind == 2 and {1, 0.18, 0.08} or
            kind == 7 and {0.92, 0.23, 0.74} or {0.95, 0.19, 0.11}
        setColor(eye)
        love.graphics.circle("fill", x - 2.3 * scale, y + 5.5 * scale + bob, 1.15 * scale)
        love.graphics.circle("fill", x + 2.3 * scale, y + 5.5 * scale + bob, 1.15 * scale)
    end
    setColor({0.045, 0.05, 0.045})
    if kind == 0 then
        love.graphics.setLineWidth(math.max(1, scale))
        love.graphics.line(x - 2.2 * scale, y + 9.2 * scale + bob,
            x, y + 10 * scale + bob, x + 2.2 * scale, y + 9.2 * scale + bob)
    else
        love.graphics.line(x - 3.4 * scale, y + 9 * scale + bob,
            x + 3.4 * scale, y + 9 * scale + bob)
    end

    drawMonsterFace(kind, x, y, scale, bob, side, phase, color)

    if kind == 1 then
        setColor({0.08, 0.055, 0.052})
        love.graphics.rectangle("fill", x - 5 * scale, y + 8 * scale,
            10 * scale, 3 * scale)
        setColor({0.86, 0.79, 0.64})
        for tooth = -2, 2 do
            love.graphics.polygon("fill",
                x + tooth * 2 * scale, y + 8 * scale,
                x + (tooth * 2 + 1) * scale, y + 8 * scale,
                x + tooth * 2 * scale, y + 11 * scale)
        end
        setColor({0.18, 0.13, 0.11})
        for claw = -1, 1, 2 do
            love.graphics.line(x + claw * 10 * scale, bodyY + 7 * scale,
                x + claw * 15 * scale, bodyY + 14 * scale,
                x + claw * 17 * scale, bodyY + 10 * scale)
        end
    elseif kind == 5 then
        setColor({0.13, 0.065, 0.06})
        love.graphics.ellipse("fill", x, y + 6.5 * scale + bob,
            4.2 * scale, 3.5 * scale)
        setColor({0.9, 0.19, 0.09})
        love.graphics.circle("fill", x - 2.2 * scale,
            y + 5.9 * scale + bob, 1.3 * scale)
        love.graphics.circle("fill", x + 2.2 * scale,
            y + 5.9 * scale + bob, 1.3 * scale)
        setColor({0.09, 0.055, 0.045})
        love.graphics.rectangle("fill", x - 4 * scale, y + 8.5 * scale + bob,
            8 * scale, 2.5 * scale)
        setColor({0.85, 0.69, 0.39})
        for tooth = -2, 2 do
            love.graphics.polygon("fill",
                x + tooth * 1.6 * scale, y + 8.5 * scale + bob,
                x + (tooth * 1.6 + 0.8) * scale, y + 8.5 * scale + bob,
                x + tooth * 1.6 * scale, y + 11 * scale + bob)
        end
    elseif kind == 2 then
        setColor({0.12, 0.075, 0.07})
        love.graphics.ellipse("fill", x - 2.6 * scale,
            y + 5.8 * scale + bob, 2.2 * scale, 3 * scale)
        love.graphics.ellipse("fill", x + 2.5 * scale,
            y + 5.8 * scale + bob, 2 * scale, 2.8 * scale)
        setColor({0.92, 0.12, 0.08})
        love.graphics.circle("fill", x + 2.5 * scale,
            y + 5.8 * scale + bob, 1.1 * scale)
        setColor({0.1, 0.055, 0.05})
        love.graphics.rectangle("fill", x - 3.8 * scale,
            y + 9 * scale + bob, 7.6 * scale, 2.4 * scale)
        setColor({0.81, 0.76, 0.65})
        for tooth = -2, 2 do
            love.graphics.line(x + tooth * 1.5 * scale,
                y + 9 * scale + bob,
                x + tooth * 1.5 * scale,
                y + 10.6 * scale + bob)
        end
    elseif kind == 3 then
        setColor({0.14, 0.1, 0.08})
        love.graphics.ellipse("fill", x - 2.7 * scale,
            y + 5.5 * scale + bob, 2.6 * scale, 3.4 * scale)
        love.graphics.ellipse("fill", x + 2.7 * scale,
            y + 5.5 * scale + bob, 2.6 * scale, 3.4 * scale)
        love.graphics.ellipse("fill", x, y + 10 * scale + bob,
            2.5 * scale, 3.1 * scale)
        setColor({0.79, 0.74, 0.59})
        for tooth = -2, 2 do
            love.graphics.line(x + tooth * 1.5 * scale,
                y + 9 * scale + bob,
                x + tooth * 1.5 * scale,
                y + 10.6 * scale + bob)
        end
    elseif kind == 4 then
        setColor({0.085, 0.075, 0.07})
        love.graphics.ellipse("fill", x - 2.5 * scale,
            y + 5.5 * scale + bob, 2.4 * scale, 2.8 * scale)
        love.graphics.ellipse("fill", x + 2.5 * scale,
            y + 5.5 * scale + bob, 2.4 * scale, 2.8 * scale)
        setColor({0.9, 0.87, 0.72})
        love.graphics.circle("fill", x - 2.5 * scale,
            y + 5.5 * scale + bob, 0.55 * scale)
        love.graphics.circle("fill", x + 2.5 * scale,
            y + 5.5 * scale + bob, 0.55 * scale)
        setColor({0.13, 0.08, 0.07})
        love.graphics.rectangle("fill", x - 3.5 * scale,
            y + 9 * scale + bob, 7 * scale, 2.7 * scale)
    elseif kind == 6 then
        setColor({0.055, 0.025, 0.03})
        love.graphics.ellipse("fill", x - 2.4 * scale,
            y + 5.5 * scale + bob, 2 * scale, 2.5 * scale)
        love.graphics.ellipse("fill", x + 2.4 * scale,
            y + 5.5 * scale + bob, 2 * scale, 2.5 * scale)
        love.graphics.ellipse("fill", x, y + 10 * scale + bob,
            2.4 * scale, 3.2 * scale)
        setColor({0.74, 0.7, 0.57})
        love.graphics.polygon("fill", x - 4 * scale, bodyY - 8 * scale,
            x - 10 * scale, bodyY - 14 * scale, x - 2 * scale, bodyY - 6 * scale)
        love.graphics.polygon("fill", x + 4 * scale, bodyY - 8 * scale,
            x + 10 * scale, bodyY - 14 * scale, x + 2 * scale, bodyY - 6 * scale)
    elseif kind == 7 then
        setColor({0.77, 0.16, 0.72}, 0.9)
        love.graphics.circle("line", x, bodyY, 5 * scale + math.sin(phase * 4) * scale)
        love.graphics.circle("fill", x, bodyY, 2.4 * scale)
    end

    if kind == 1 then
        setColor({0.47, 0.44, 0.4})
        love.graphics.line(x - 5 * scale, bodyY + 3 * scale,
            x - 8 * scale, bodyY + 8 * scale)
        love.graphics.line(x + 5 * scale, bodyY + 4 * scale,
            x + 7 * scale, bodyY + 9 * scale)
    elseif kind == 2 then
        setColor({0.2, 0.13, 0.11})
        love.graphics.rectangle("fill", x - 5 * scale, bodyY + 3 * scale,
            10 * scale, 4 * scale)
        setColor({0.83, 0.52, 0.2})
        love.graphics.circle("fill", x - 3 * scale, bodyY + 5 * scale, scale)
        love.graphics.circle("fill", x + 3 * scale, bodyY + 5 * scale, scale)
    elseif kind == 3 then
        setColor({0.45, 0.57, 0.26})
        love.graphics.circle("fill", x - 7 * scale, bodyY - 5 * scale, 2 * scale)
        love.graphics.circle("fill", x + 8 * scale, bodyY + 2 * scale, 2.3 * scale)
    elseif kind == 4 then
        setColor({0.62, 0.52, 0.4})
        love.graphics.line(x - 7 * scale, bodyY - 2 * scale,
            x - 3 * scale, bodyY + 1 * scale, x - 5 * scale, bodyY + 5 * scale)
        love.graphics.line(x + 5 * scale, bodyY + 3 * scale,
            x + 2 * scale, bodyY + 7 * scale)
    elseif kind == 7 then
        love.graphics.setColor(0.82, 0.38, 0.76, 0.8)
        love.graphics.circle("fill", x - 7 * scale, bodyY + 4 * scale, scale)
        love.graphics.circle("fill", x + 7 * scale, bodyY - 3 * scale, scale)
    end

    if custom and #state.strokes > 0 then
        drawOutfitStrokes(x, bodyY, rx * 0.88, ry * 0.82, scale)
    end

    if accessory == 2 then
        setColor({0.91, 0.63, 0.16})
        love.graphics.polygon("fill",
            x - 7 * scale, y + 1 * scale,
            x - 5 * scale, y - 10 * scale,
            x, y - 4 * scale,
            x + 5 * scale, y - 10 * scale,
            x + 7 * scale, y + 1 * scale)
    elseif accessory == 3 then
        setColor({0.77, 0.57, 0.31})
        love.graphics.polygon("fill", x - 4 * scale, y + 3 * scale,
            x - 10 * scale, y - 9 * scale, x - 1 * scale, y - 3 * scale)
        love.graphics.polygon("fill", x + 4 * scale, y + 3 * scale,
            x + 10 * scale, y - 9 * scale, x + 1 * scale, y - 3 * scale)
    elseif accessory == 4 then
        setColor({0.54, 0.69, 0.72}, 0.85)
        love.graphics.polygon("fill", x - 7 * scale, y + 12 * scale,
            x - 20 * scale, y + 4 * scale, x - 15 * scale, y + 22 * scale)
        love.graphics.polygon("fill", x + 7 * scale, y + 12 * scale,
            x + 20 * scale, y + 4 * scale, x + 15 * scale, y + 22 * scale)
    elseif accessory == 5 then
        setColor({0.42, 0.25, 0.14})
        love.graphics.rectangle("fill", x - 7 * scale, bodyY - 5 * scale,
            14 * scale, 12 * scale, 2 * scale, 2 * scale)
        love.graphics.setColor(0.7, 0.56, 0.33, 1)
        love.graphics.rectangle("line", x - 7 * scale, bodyY - 5 * scale,
            14 * scale, 12 * scale)
    elseif accessory == 6 or accessory == 7 then
        setColor(accessory == 6 and {0.64, 0.67, 0.64} or {0.77, 0.73, 0.6})
        love.graphics.setLineWidth(math.max(1, 2.5 * scale))
        love.graphics.line(x + 11 * scale, bodyY - 12 * scale,
            x + 20 * scale, bodyY + 13 * scale)
        if accessory == 6 then
            love.graphics.polygon("fill",
                x + 12 * scale, bodyY - 14 * scale,
                x + 24 * scale, bodyY - 17 * scale,
                x + 23 * scale, bodyY - 11 * scale,
                x + 14 * scale, bodyY - 9 * scale)
        else
            love.graphics.polygon("fill",
                x + 7 * scale, bodyY - 16 * scale,
                x + 13 * scale, bodyY - 27 * scale,
                x + 16 * scale, bodyY - 14 * scale)
        end
    elseif accessory == 8 then
        love.graphics.setColor(0.96, 0.78, 0.25, 0.85)
        love.graphics.ellipse("line", x, y - 7 * scale, 8 * scale, 3 * scale)
    end
    if rainbowAura then
        love.graphics.setColor(0.28, 0.8, 0.66, 0.42)
        love.graphics.ellipse("line", x, bodyY, rx + 5 * scale, ry + 5 * scale)
    end
end

local function drawPlayerCharacter(x, y, color, scale, defaultKind, phase,
    facing, running, frost, sprinting)
    local build = currentCustom()
    drawCharacter(x, y, build and palette[build.color] or color, scale,
        state.cosmetic == 3, build and build.model or defaultKind,
        phase, facing, running, frost, build and build.accessory or 1,
        hasPassive(9), hasPassive(20) or hasPassive(50), sprinting)
end

local startMode

local function buildRace()
    state.platforms = {
        {x = 0, y = 204, w = 180},
        {x = 220, y = 185, w = 120},
        {x = 390, y = 160, w = 130},
        {x = 580, y = 180, w = 120},
        {x = 760, y = 150, w = 140},
        {x = 960, y = 180, w = 140},
        {x = 1160, y = 155, w = 140},
        {x = 1370, y = 180, w = 120},
        {x = 1570, y = 150, w = 130},
        {x = 1780, y = 180, w = 230}
    }
    state.finish = 1940
    state.player = {
        x = 36, y = 177, w = 17, h = 27, vy = 0, grounded = false,
        vx = 0, jumpCount = 0, jumpBuffer = 0, coyoteTime = 0,
        usedBounceBack = false
    }
    state.bots = {}
    local colors = {{0.28, 0.78, 0.24}, {0.98, 0.79, 0.18}, {0.94, 0.2, 0.16}}
    local speeds = {95, 105, 115}
    local jumpLeads = {12, 12, 12}
    for i = 1, #colors do
        state.bots[i] = {
            x = 26 + i * 18, y = 177, w = 17, h = 27, vy = 0,
            grounded = false, platform = 1, color = colors[i], finished = false,
            speed = speeds[i], jumpLead = jumpLeads[i],
            jumpVelocity = -300 - i * 20
        }
    end
end

local function buildMonsterMode()
    local monsterColor = monsters[state.monster].color
    if state.cosmetic ~= 1 then
        monsterColor = outfitColor()
    end
    state.player = {
        x = 300, y = 240, w = 18, h = 28, color = monsterColor,
        vx = 0, vy = 0
    }
    state.runners = {}
    local colors = {{0.12, 0.8, 0.34}, {0.05, 0.72, 0.91},
        {0.62, 0.32, 0.9}, {0.97, 0.48, 0.14}}
    local places = {{100, 100}, {520, 100}, {120, 380}, {540, 360}}
    local runnerSpeeds = {67, 74, 70, 78}
    for i, place in ipairs(places) do
        state.runners[i] = {
            x = place[1], y = place[2], color = colors[i],
            stunned = 0, caught = false, phase = i * 1.7,
            speed = runnerSpeeds[i], style = i
        }
    end
    state.caught = 0
    state.captured = nil
end

startMode = function(mode)
    state.screen = mode
    state.lastMode = mode
    state.timer = (mode == "race" and 75 or 60) +
        (hasPassive(23) and 8 or 0) + (hasPassive(37) and 12 or 0)
    state.abilityCooldown = 0
    state.stamina = 100
    state.message = ""
    state.messageTime = 0
    state.cameraX, state.cameraY = 0, 0
    state.cameraPan = 0
    state.climbing = false
    state.disguised = 0
    state.jumpPressed = false
    state.abilityPressed = false
    state.splatters = {}
    state.capturedSwipeStart = nil
    if mode == "race" then
        buildRace()
    else
        buildMonsterMode()
    end
end

local function returnToLobby()
    state.screen = "menu"
    state.tab = "Home"
    state.customEditor = false
    state.player = {
        x = 98, y = 183, w = 18, h = 27, vy = 0, vx = 0,
        grounded = true
    }
    state.cameraX, state.cameraY = 0, 0
    state.cameraPan = 0
    state.climbing = false
    state.running = false
    state.moving = false
    state.disguised = 0
    state.captured = nil
    state.capturedSwipeStart = nil
    state.message = ""
    state.messageTime = 0
end

local function movementInput()
    local x, y = 0, 0
    if love.keyboard.isDown("left", "a") then x = x - 1 end
    if love.keyboard.isDown("right", "d") then x = x + 1 end
    if love.keyboard.isDown("up", "w") then y = y - 1 end
    if love.keyboard.isDown("down", "s") then y = y + 1 end
    local joysticks = love.joystick.getJoysticks()
    for _, joystick in ipairs(joysticks) do
        if joystick:isGamepad() then
            local jx = joystick:getGamepadAxis("leftx")
            local jy = joystick:getGamepadAxis("lefty")
            if math.abs(jx) > math.abs(x) then x = jx end
            if math.abs(jy) > math.abs(y) then y = jy end
        end
    end
    local magnitude = math.sqrt(x * x + y * y)
    if magnitude > 1 then
        x, y = x / magnitude, y / magnitude
    end
    return x, y
end

local function isRunHeld()
    if love.keyboard.isDown("lshift", "rshift") then
        return true
    end
    for _, joystick in ipairs(love.joystick.getJoysticks()) do
        if joystick:isGamepad() and joystick:isGamepadDown("y") then
            return true
        end
    end
    return false
end

local function approach(value, target, amount)
    if value < target then
        return math.min(value + amount, target)
    end
    return math.max(value - amount, target)
end

local function updateRunState(dt, moving)
    state.moving = moving
    state.running = isRunHeld() and moving and state.stamina > 0
    if state.running then
        local drain = hasPassive(42) and 18 or 27
        state.stamina = math.max(0, state.stamina - drain * dt)
    else
        local recovery = hasPassive(42) and 26 or 19
        state.stamina = math.min(100, state.stamina + recovery * dt)
    end
end

local function updateLobby(dt)
    local player = state.player
    local x, y = movementInput()
    updateRunState(dt, math.abs(x) > 0.05 or
        (state.climbing and math.abs(y) > 0.05))

    if state.climbPressed then
        if math.abs(player.x - 520) < 52 then
            state.climbing = not state.climbing
            if state.climbing then
                player.x = 520
                player.vy = 0
                tell("Climbing: use the Circle Pad to move up.")
            else
                tell("Climb released.")
            end
        else
            tell("Walk up to the marked wall to climb.")
        end
        state.climbPressed = false
    end

    if state.jumpPressed and not state.climbing then
        local targetMode = nil
        if math.abs(player.x - 230) < 44 then
            targetMode = "race"
        elseif math.abs(player.x - 390) < 44 then
            targetMode = "monster"
        end
        if targetMode then
            state.jumpPressed = false
            startMode(targetMode)
            return
        end
    end

    if state.climbing then
        local climbBoost = 1 + (hasPassive(12) and 0.3 or 0) +
            (hasPassive(25) and 0.5 or 0) + (hasPassive(39) and 0.4 or 0)
        local climbSideSpeed = 32 * (hasPassive(47) and 1.6 or 1)
        player.vx = 0
        player.x = math.max(508, math.min(532,
            player.x + x * climbSideSpeed * dt))
        player.y = math.max(82, math.min(183,
            player.y + y * 88 * climbBoost * dt))
        player.grounded = false
        if state.jumpPressed then
            state.climbing = false
            player.vy = -224
            state.jumpPressed = false
        end
    else
        local speed = (state.running and 150 or 105) +
            passiveSpeedBonus(state.running)
        if hasPassive(15) then speed = speed * 1.08 end
        player.vx = approach(player.vx or 0, x * speed,
            (x == 0 and 1050 or 760) * dt)
        player.x = math.max(20, math.min(700, player.x + player.vx * dt))
        if x ~= 0 then state.facingX = x > 0 and 1 or -1 end
        if state.jumpPressed and player.grounded then
            player.vy = -224
            player.grounded = false
        end
        state.jumpPressed = false
        player.vy = player.vy + 620 * dt
        player.y = player.y + player.vy * dt
        if player.y >= 183 then
            player.y = 183
            player.vy = 0
            player.grounded = true
        end
    end

    state.cameraX = math.max(0, math.min(320, player.x - TOP_W * 0.42))
end

local function movePlatformActor(actor, dx, dt)
    local oldBottom = actor.y + actor.h
    actor.x = actor.x + dx
    actor.vy = actor.vy + 620 * dt
    actor.y = actor.y + actor.vy * dt
    actor.grounded = false
    if actor.vy >= 0 then
        for i, platform in ipairs(state.platforms) do
            local newBottom = actor.y + actor.h
            if oldBottom <= platform.y and newBottom >= platform.y and
                actor.x + actor.w / 2 > platform.x and
                actor.x - actor.w / 2 < platform.x + platform.w then
                actor.y = platform.y - actor.h
                actor.vy = 0
                actor.grounded = true
                actor.platform = i
                break
            end
        end
    end
end

local function updateRace(dt)
    local actor = state.player
    local inputX = movementInput()
    updateRunState(dt, math.abs(inputX) > 0.05)
    if inputX ~= 0 then state.facingX = inputX > 0 and 1 or -1 end
    local speed = (state.running and 158 or 118) +
        passiveSpeedBonus(state.running)
    if not actor.grounded and hasPassive(15) then speed = speed * 1.15 end
    if not actor.grounded and hasPassive(40) then speed = speed * 1.15 end
    actor.vx = approach(actor.vx or 0, inputX * speed,
        (inputX == 0 and 1000 or 720) * dt)
    movePlatformActor(actor, actor.vx * dt, dt)
    if actor.grounded then
        actor.jumpCount = 0
        actor.coyoteTime = 0.12
    else
        actor.coyoteTime = math.max(0, (actor.coyoteTime or 0) - dt)
    end
    if state.jumpPressed then
        actor.jumpBuffer = 0.13
    else
        actor.jumpBuffer = math.max(0, (actor.jumpBuffer or 0) - dt)
    end
    local jumpLimit = hasPassive(27) and 3 or (hasPassive(11) and 2 or 1)
    local canJump = actor.grounded or actor.coyoteTime > 0 or
        (actor.jumpCount or 0) > 0
    if actor.jumpBuffer > 0 and canJump and
        (actor.jumpCount or 0) < jumpLimit then
        actor.jumpCount = (actor.jumpCount or 0) + 1
        actor.vy = -224 - (hasPassive(18) and 32 or 0) -
            (hasPassive(26) and 38 or 0) - (hasPassive(46) and 28 or 0)
        actor.grounded = false
        actor.coyoteTime = 0
        actor.jumpBuffer = 0
    end
    state.jumpPressed = false

    for _, bot in ipairs(state.bots) do
        if not bot.finished then
            local current = state.platforms[bot.platform or 1]
            local nextPlatform = state.platforms[(bot.platform or 1) + 1]
            if bot.grounded and current and nextPlatform and
                bot.x >= current.x + current.w - bot.jumpLead then
                bot.vy = bot.jumpVelocity
                bot.grounded = false
            end
            movePlatformActor(bot, bot.speed * dt, dt)
            if bot.x > state.finish then
                bot.finished = true
            elseif bot.y > TOP_H + 45 then
                bot.x, bot.y, bot.vy, bot.platform = 34, 177, 0, 1
            end
        end
    end

    if actor.y > TOP_H + 45 then
        if hasPassive(38) and not actor.usedBounceBack then
            actor.x, actor.y, actor.vy = 36, 177, 0
            actor.vx, actor.jumpBuffer, actor.coyoteTime = 0, 0, 0
            actor.grounded, actor.jumpCount = false, 0
            actor.usedBounceBack = true
            tell("Bounce Back saved you once!")
        else
            actor.x, actor.y, actor.vy = 36, 177, 0
            actor.vx, actor.jumpBuffer, actor.coyoteTime = 0, 0, 0
            tell("You splashed! Try the course again.")
        end
    elseif actor.x >= state.finish then
        state.screen = "result"
        local finished = 0
        for _, bot in ipairs(state.bots) do
            if bot.finished then finished = finished + 1 end
        end
        tell("You finished! " .. finished .. "/" .. #state.bots .. " AI runners finished.")
    end
    state.cameraX = math.max(0, math.min(state.finish - TOP_W + 36, actor.x - 105))
end

local function updateMonsterMode(dt)
    local player = state.player
    local x, y = movementInput()
    updateRunState(dt, math.abs(x) > 0.05 or math.abs(y) > 0.05)
    if x ~= 0 or y ~= 0 then
        local length = math.sqrt(x * x + y * y)
        state.facingX, state.facingY = x / length, y / length
    end
    local speed = (state.running and 145 or 105) +
        passiveSpeedBonus(state.running)
    if hasPassive(15) then speed = speed * 1.08 end
    if hasPassive(40) then speed = speed * 1.15 end
    player.vx = approach(player.vx or 0, x * speed,
        (x == 0 and 1050 or 760) * dt)
    player.vy = approach(player.vy or 0, y * speed,
        (y == 0 and 1050 or 760) * dt)
    player.x = math.max(28, math.min(692, player.x + player.vx * dt))
    player.y = math.max(32, math.min(448, player.y + player.vy * dt))
    state.cameraX = math.max(0, math.min(320, player.x - TOP_W / 2))
    state.cameraY = math.max(0, math.min(240, player.y - TOP_H / 2))
    if state.disguised > 0 then
        state.disguised = math.max(0, state.disguised - dt)
        if state.disguised == 0 then
            state.abilityPulse = 0.6
            state.abilityColor = monsters[state.monster].color
            for _, runner in ipairs(state.runners) do
                local dx, dy = runner.x - player.x, runner.y - player.y
                if not runner.caught and dx * dx + dy * dy < 76 * 76 then
                    runner.stunned = 1.4
                end
            end
            tell("Disguise revealed! Nearby runners are stunned.")
        end
    end

    for i, runner in ipairs(state.runners) do
        if not runner.caught and state.captured ~= i then
            if runner.stunned > 0 then
                runner.stunned = math.max(0, runner.stunned - dt)
            else
                runner.phase = runner.phase + dt
                local dx, dy = runner.x - player.x, runner.y - player.y
                local distance = math.sqrt(dx * dx + dy * dy)
                if state.disguised > 0 and distance > 0 then
                    dx, dy = -dx / distance, -dy / distance
                elseif distance < ((hasPassive(17) or hasPassive(7) or
                    hasPassive(34) or hasPassive(45)) and 65 or 130 + i * 10) and
                    distance > 0 then
                    local awayX, awayY = dx / distance, dy / distance
                    local side = math.sin(runner.phase * 2 + i) >= 0 and 1 or -1
                    if runner.style == 2 then
                        dx = awayX * 0.72 - awayY * 0.69
                        dy = awayY * 0.72 + awayX * 0.69
                    elseif runner.style == 3 then
                        dx = awayX * 0.72 + awayY * 0.69 * side
                        dy = awayY * 0.72 - awayX * 0.69 * side
                    elseif runner.style == 4 then
                        dx = awayX * 0.84 + awayY * 0.54 * side
                        dy = awayY * 0.84 - awayX * 0.54 * side
                    else
                        dx, dy = awayX, awayY
                    end
                else
                    dx = math.sin(runner.phase * 1.1 + i)
                    dy = math.cos(runner.phase * 0.8 + i * 2)
                    local length = math.sqrt(dx * dx + dy * dy)
                    dx, dy = dx / length, dy / length
                end
                if (runner.x <= 32 and dx < 0) or (runner.x >= 688 and dx > 0) then
                    dx = -dx
                end
                if (runner.y <= 32 and dy < 0) or (runner.y >= 448 and dy > 0) then
                    dy = -dy
                end
                runner.x = runner.x + dx * runner.speed * dt
                runner.y = runner.y + dy * runner.speed * dt
                runner.x = math.max(32, math.min(688, runner.x))
                runner.y = math.max(32, math.min(448, runner.y))
            end
            local nearX, nearY = runner.x - player.x, runner.y - player.y
            local grabRange = 26 + (hasPassive(13) and 10 or 0) +
                (hasPassive(24) and 12 or 0) +
                (hasPassive(36) and 8 or 0) + (hasPassive(48) and 12 or 0)
            if not state.captured and
                nearX * nearX + nearY * nearY < grabRange * grabRange then
                state.captured = i
                tell("Runner grabbed! Tap TAG OUT below.")
            end
        end
    end
end

local function tagCapturedRunner()
    if not state.captured then return end
    local runner = state.runners[state.captured]
    if runner then
        runner.caught = true
        state.splatters[#state.splatters + 1] = {
            x = runner.x, y = runner.y, age = 0, color = {0.52, 0.045, 0.055}
        }
        state.caught = state.caught + 1
    end
    state.captured = nil
    state.capturedSwipeStart = nil
    tell("Runner tagged out safely.")
    if state.caught == #state.runners then
        state.screen = "result"
        tell("Monster wins! All runners are tagged out.")
    end
end

local function stunRunnersInRadius(radius, duration)
    local limit = radius * radius
    for _, runner in ipairs(state.runners) do
        local dx, dy = runner.x - state.player.x, runner.y - state.player.y
        if not runner.caught and dx * dx + dy * dy <= limit then
            runner.stunned = math.max(runner.stunned, duration)
        end
    end
end

local function stunRunnersInFront(range, width, duration)
    for _, runner in ipairs(state.runners) do
        local dx, dy = runner.x - state.player.x, runner.y - state.player.y
        local forward = dx * state.facingX + dy * state.facingY
        local lateral = math.abs(dx * state.facingY - dy * state.facingX)
        if not runner.caught and forward >= 0 and forward <= range and lateral <= width then
            runner.stunned = math.max(runner.stunned, duration)
        end
    end
end

local function passiveCooldownMultiplier()
    local multiplier = (hasPassive(14) and 0.82 or 1) *
        (hasPassive(29) and 0.75 or 1) *
        (hasPassive(49) and 0.7 or 1)
    return math.max(0.4, multiplier)
end

local function useAbility()
    if state.screen ~= "monster" then return end
    if state.captured then
        if state.abilityCooldown > 0 then
            tell("Ability recharging. Swipe the portrait to tag out now.")
        else
            state.abilityCooldown = monsters[state.monster].cooldown *
                passiveCooldownMultiplier()
            tagCapturedRunner()
        end
        return
    end
    if state.abilityCooldown > 0 or state.disguised > 0 then
        tell("Ability is recharging.")
        return
    end

    local monster = monsters[state.monster]
    state.abilityCooldown = monster.cooldown * passiveCooldownMultiplier()
    state.abilityPulse = 0.42
    state.abilityColor = monster.color
    if hasPassive(8) or hasPassive(28) then
        local teleportDistance = (hasPassive(8) and 105 or 55) *
            (hasPassive(28) and 1.55 or 1)
        state.player.x = math.max(28, math.min(692,
            state.player.x + state.facingX * teleportDistance))
        state.player.y = math.max(32, math.min(448,
            state.player.y + state.facingY * teleportDistance))
    end
    local stunBoost = 1 + (hasPassive(1) and 0.25 or 0) +
        (hasPassive(4) and 0.15 or 0) + (hasPassive(16) and 0.15 or 0) +
        (hasPassive(30) and 0.2 or 0) + (hasPassive(43) and 0.15 or 0) +
        (hasPassive(44) and 0.15 or 0)
    local radiusBoost = (hasPassive(2) and 1.2 or 1) *
        (hasPassive(31) and 1.25 or 1)
    local dashBoost = 1 + (hasPassive(3) and 0.2 or 0) +
        (hasPassive(6) and 0.2 or 0) + (hasPassive(33) and 0.35 or 0)
    local hookBoost = 1 + (hasPassive(32) and 0.25 or 0) +
        (hasPassive(48) and 0.2 or 0)
    if state.monster == 1 then
        stunRunnersInFront(54 * hookBoost, 30, monster.stun * stunBoost)
    elseif state.monster == 2 then
        stunRunnersInRadius(monster.radius * radiusBoost, monster.stun * stunBoost)
    elseif state.monster == 3 then
        state.player.x = math.max(28, math.min(692,
            state.player.x + state.facingX * 58 * dashBoost))
        state.player.y = math.max(32, math.min(448,
            state.player.y + state.facingY * 58 * dashBoost))
        stunRunnersInRadius(monster.radius * radiusBoost, monster.stun * stunBoost)
    elseif state.monster == 4 then
        stunRunnersInRadius(monster.radius * radiusBoost, monster.stun * stunBoost)
    elseif state.monster == 5 then
        stunRunnersInFront(monster.radius * (hasPassive(5) and 1.2 or 1) *
            hookBoost,
            36, monster.stun * stunBoost)
    elseif state.monster == 6 then
        state.player.x = math.max(28, math.min(692,
            state.player.x + state.facingX * 76 * dashBoost))
        state.player.y = math.max(32, math.min(448,
            state.player.y + state.facingY * 76 * dashBoost))
        stunRunnersInFront(monster.radius * hookBoost, 44,
            monster.stun * stunBoost)
    else
        state.disguised = 5 + (hasPassive(7) and 2 or 0) +
            (hasPassive(19) and 2 or 0) + (hasPassive(35) and 3 or 0)
        state.abilityCooldown = monster.cooldown * passiveCooldownMultiplier()
        tell("Disguised! Runners are investigating.")
        return
    end
    tell(monster.name .. ": " .. monster.ability .. "!")
end

local function update(dt)
    dt = math.min(dt, 1 / 20)
    state.animationTime = state.animationTime + dt
    state.messageTime = math.max(0, state.messageTime - dt)
    state.abilityPulse = math.max(0, state.abilityPulse - dt)
    for i = #state.splatters, 1, -1 do
        state.splatters[i].age = state.splatters[i].age + dt
        if state.splatters[i].age > 1.2 then
            table.remove(state.splatters, i)
        end
    end
    if state.screen == "menu" then
        updateLobby(dt)
    elseif state.screen == "race" then
        state.timer = math.max(0, state.timer - dt)
        updateRace(dt)
        if state.timer == 0 and state.screen == "race" then
            state.screen = "result"
            tell("Time is up. Try the race again.")
        end
    elseif state.screen == "monster" then
        state.timer = math.max(0, state.timer - dt)
        state.abilityCooldown = math.max(0, state.abilityCooldown - dt)
        updateMonsterMode(dt)
        if state.timer == 0 and state.screen == "monster" then
            state.screen = "result"
            tell("Time is up! Runners escaped.")
        end
    end
    if state.abilityPressed then
        useAbility()
        state.abilityPressed = false
    end
end

local function drawMineBackground()
    love.graphics.clear(0.018, 0.029, 0.035, 1)
    love.graphics.setColor(0.035, 0.065, 0.07, 1)
    love.graphics.rectangle("fill", 0, 82, TOP_W, TOP_H - 82)
    love.graphics.setColor(0.045, 0.063, 0.067, 1)
    love.graphics.polygon("fill", 0, 0, 400, 0, 400, 42, 354, 53,
        316, 39, 271, 57, 224, 43, 175, 56, 125, 40, 78, 56, 36, 42, 0, 54)
    for i = 0, 8 do
        local x = i * 58 - ((state.cameraX + state.cameraPan) * 0.18) % 58
        local tip = 56 + (i * 29 % 34)
        love.graphics.setColor(0.025, 0.043, 0.047, 1)
        love.graphics.polygon("fill", x, 32, x + 13, tip, x + 28, 31)
        love.graphics.setColor(0.08, 0.12, 0.12, 1)
        love.graphics.line(x + 13, tip, x + 13, tip + 13)
        love.graphics.line(x + 5, tip - 13, x + 10, tip - 9, x + 8, tip - 2)
        love.graphics.line(x + 19, tip - 12, x + 15, tip - 8, x + 17, tip - 3)
        love.graphics.setColor(0.1, 0.16, 0.16, 1)
        love.graphics.circle("fill", x + 14, 28 + (i % 3) * 9, 2)
    end
    love.graphics.setColor(0.022, 0.035, 0.038, 1)
    love.graphics.polygon("fill", 0, 185, 42, 161, 84, 184, 132, 154,
        178, 181, 230, 160, 278, 185, 330, 158, 400, 183, 400, 240, 0, 240)
    for i = 0, 4 do
        local x = 42 + i * 82 - ((state.cameraX + state.cameraPan) * 0.08) % 82
        local glow = 0.12 + math.sin(state.animationTime * 2 + i) * 0.025
        love.graphics.setColor(0.82, 0.48, 0.17, 0.08)
        love.graphics.polygon("fill", x - 13, 48, x + 13, 48, x + 30, 116, x - 28, 116)
        love.graphics.setColor(glow, glow * 0.72, 0.22, 1)
        love.graphics.circle("fill", x, 51, 3.2)
        love.graphics.setColor(0.24, 0.2, 0.13, 1)
        love.graphics.line(x, 20, x, 48)
    end
    love.graphics.setColor(0.16, 0.12, 0.085, 1)
    love.graphics.rectangle("fill", 0, 210, TOP_W, 30)
    love.graphics.setColor(0.34, 0.24, 0.14, 1)
    love.graphics.rectangle("fill", 0, 211, TOP_W, 2)
    for tie = 0, 10 do
        local x = tie * 42 - (state.cameraX * 0.55) % 42
        love.graphics.setColor(0.25, 0.18, 0.11, 1)
        love.graphics.rectangle("fill", x, 221, 24, 5)
    end
    love.graphics.setColor(0.33, 0.27, 0.18, 1)
    love.graphics.rectangle("fill", 0, 219, TOP_W, 2)
    love.graphics.rectangle("fill", 0, 229, TOP_W, 2)
end

local function drawPortal(x, color, label)
    local pulse = 0.75 + math.sin(state.animationTime * 3 + x) * 0.12
    love.graphics.setColor(0.035, 0.06, 0.065, 1)
    love.graphics.rectangle("fill", x - 31, 98, 62, 94)
    love.graphics.setColor(0.28, 0.2, 0.12, 1)
    love.graphics.rectangle("fill", x - 34, 94, 8, 102)
    love.graphics.rectangle("fill", x + 26, 94, 8, 102)
    love.graphics.rectangle("fill", x - 37, 91, 74, 7)
    love.graphics.setColor(0.75, 0.53, 0.27, 1)
    for bolt = -1, 1, 2 do
        love.graphics.circle("fill", x + bolt * 30, 101, 1.5)
        love.graphics.circle("fill", x + bolt * 30, 189, 1.5)
    end
    love.graphics.setColor(0.24, 0.29, 0.28, 1)
    love.graphics.setLineWidth(4)
    love.graphics.rectangle("line", x - 29, 96, 58, 97, 8, 8)
    setColor(color, 0.18 + pulse * 0.08)
    love.graphics.rectangle("fill", x - 24, 101, 48, 86, 7, 7)
    setColor(color, pulse)
    love.graphics.rectangle("line", x - 24, 101, 48, 86, 7, 7)
    love.graphics.setColor(0.95, 0.86, 0.65, 0.85)
    love.graphics.circle("fill", x, 110 + math.sin(state.animationTime * 2 + x) * 3, 3)
    text(label, x - 58, 77, 116)
end

local function drawBackground()
    drawMineBackground()
end

local function drawRace()
    drawBackground()
    love.graphics.setColor(0.018, 0.026, 0.028, 0.84)
    love.graphics.rectangle("fill", 0, 0, TOP_W, 43)
    love.graphics.setColor(0.7, 0.42, 0.19, 0.9)
    love.graphics.rectangle("fill", 0, 42, TOP_W, 2)
    love.graphics.push()
    love.graphics.translate(-viewCameraX(state.finish + 240), 0)
    love.graphics.setColor(0.025, 0.085, 0.1, 1)
    love.graphics.rectangle("fill", 0, 212, state.finish + 240, 100)
    for wave = 0, 17 do
        local wx = wave * 115 + math.sin(state.animationTime * 2 + wave) * 10
        love.graphics.setColor(0.06, 0.21, 0.22, 0.75)
        love.graphics.line(wx, 219 + wave % 3 * 3,
            wx + 45, 219 + wave % 3 * 3)
    end
    for i, platform in ipairs(state.platforms) do
        love.graphics.setColor(0.12, 0.19, 0.19, 1)
        love.graphics.rectangle("fill", platform.x, platform.y, platform.w, 240 - platform.y)
        love.graphics.setColor(0.23, 0.28, 0.25, 1)
        love.graphics.rectangle("fill", platform.x, platform.y, platform.w, 3)
        love.graphics.setColor(i == #state.platforms and 0.95 or 0.64,
            i == #state.platforms and 0.59 or 0.3, 0.14, 1)
        love.graphics.rectangle("fill", platform.x, platform.y, platform.w, 4)
        for seam = 1, math.floor(platform.w / 32) do
            love.graphics.setColor(0.04, 0.065, 0.066, 0.65)
            love.graphics.line(platform.x + seam * 32, platform.y + 8,
                platform.x + seam * 32, 239)
        end
        if i % 2 == 0 then
            love.graphics.setColor(0.32, 0.24, 0.16, 1)
            love.graphics.rectangle("fill", platform.x + 14, platform.y + 8,
                3, 16)
        end
    end
    love.graphics.setColor(0.94, 0.56, 0.14, 1)
    love.graphics.rectangle("fill", state.finish, 112, 5, 92)
    love.graphics.rectangle("fill", state.finish + 38, 112, 5, 92)
    love.graphics.setColor(0.94, 0.56, 0.14, 1)
    love.graphics.polygon("fill", state.finish + 5, 112,
        state.finish + 33, 121, state.finish + 5, 132)
    for _, bot in ipairs(state.bots) do
        drawCharacter(bot.x, bot.y, bot.color, 0.86, false, 0,
            state.animationTime + bot.x, 1, true)
    end
    drawPlayerCharacter(state.player.x, state.player.y, outfitColor(), 1,
        0, state.animationTime, state.facingX, state.moving,
        state.cosmetic == 2, state.running)
    love.graphics.pop()
    text("DON'T SPLASH  /  BOT RACE", 8, 7, 210)
    text(string.format("%02d", math.ceil(state.timer)), 354, 7, 38)
    text("AI " .. (function()
        local count = 0
        for _, bot in ipairs(state.bots) do
            if bot.finished then count = count + 1 end
        end
        return count
    end)() .. "/" .. #state.bots, 8, 25, 90)
    if state.messageTime > 0 then
        text(state.message, 58, 218, 284)
    end
end

local function drawMonsterArena()
    love.graphics.clear(0.016, 0.032, 0.034, 1)
    love.graphics.push()
    love.graphics.translate(-viewCameraX(720), -state.cameraY)
    love.graphics.setColor(0.055, 0.075, 0.067, 1)
    love.graphics.rectangle("fill", 0, 0, 720, 480)
    for x = 20, 700, 48 do
        love.graphics.setColor(0.105, 0.12, 0.095, 1)
        love.graphics.line(x, 16, x, 464)
    end
    for y = 18, 464, 48 do
        love.graphics.setColor(0.105, 0.12, 0.095, 1)
        love.graphics.line(16, y, 704, y)
    end
    love.graphics.setColor(0.12, 0.09, 0.061, 1)
    love.graphics.rectangle("fill", 0, 0, 720, 34)
    love.graphics.rectangle("fill", 0, 446, 720, 34)
    love.graphics.setColor(0.25, 0.17, 0.095, 1)
    for beam = 0, 5 do
        local x = 35 + beam * 130
        love.graphics.rectangle("fill", x, 33, 7, 70)
        love.graphics.rectangle("fill", x - 8, 31, 25, 6)
        love.graphics.rectangle("fill", x, 408, 7, 38)
    end
    love.graphics.setColor(0.32, 0.22, 0.13, 1)
    love.graphics.setLineWidth(5)
    love.graphics.rectangle("line", 8, 8, 704, 464)
    love.graphics.setColor(0.3, 0.13, 0.08, 0.3)
    love.graphics.ellipse("fill", 360, 240, 100, 54)
    love.graphics.setColor(0.74, 0.29, 0.11, 0.7)
    love.graphics.ellipse("line", 360, 240, 100, 54)
    for i = 0, 5 do
        local px, py = 60 + (i % 3) * 300, 75 + math.floor(i / 3) * 300
        love.graphics.setColor(0.11, 0.17, 0.13, 1)
        love.graphics.rectangle("fill", px, py, 30, 36)
        love.graphics.setColor(0.46, 0.25, 0.12, 1)
        love.graphics.rectangle("line", px, py, 30, 36)
        love.graphics.setColor(0.95, 0.47, 0.13, 0.14)
        love.graphics.circle("fill", px + 15, py + 18, 22)
        love.graphics.setColor(0.95, 0.52, 0.16, 1)
        love.graphics.circle("fill", px + 15, py + 18, 3)
    end
    for crate = 0, 2 do
        local cx = 176 + crate * 186
        local cy = crate % 2 == 0 and 101 or 337
        love.graphics.setColor(0.19, 0.14, 0.09, 1)
        love.graphics.rectangle("fill", cx, cy, 36, 27)
        love.graphics.setColor(0.4, 0.27, 0.13, 1)
        love.graphics.rectangle("line", cx, cy, 36, 27)
        love.graphics.line(cx + 3, cy + 3, cx + 33, cy + 24)
        love.graphics.line(cx + 33, cy + 3, cx + 3, cy + 24)
    end
    if state.abilityPulse > 0 then
        local radius = monsters[state.monster].radius *
            (1 - state.abilityPulse / 0.42)
        setColor(state.abilityColor, 0.35 * state.abilityPulse / 0.42)
        love.graphics.circle("line", state.player.x, state.player.y + 13, radius)
        love.graphics.circle("line", state.player.x, state.player.y + 13, radius * 0.72)
    end
    for i, runner in ipairs(state.runners) do
        if not runner.caught then
            if runner.stunned > 0 then
                love.graphics.setColor(1, 0.85, 0.3, 1)
                love.graphics.circle("line", runner.x, runner.y + 13, 16)
            end
            if state.captured == i then
                love.graphics.setColor(1, 0.83, 0.28, 0.95)
                love.graphics.circle("line", runner.x, runner.y + 13, 20)
            end
            drawCharacter(runner.x, runner.y, runner.color, 0.92, false, 0,
                runner.phase, 1, runner.stunned <= 0)
        end
    end
    local playerColor = state.player.color or monsters[state.monster].color
    if state.disguised > 0 then playerColor = {0.72, 0.68, 0.54} end
    local build = state.disguised == 0 and currentCustom() or nil
    local playerKind = build and build.model or
        (state.disguised > 0 and 0 or state.monster)
    drawCharacter(state.player.x, state.player.y,
        build and palette[build.color] or playerColor, 1,
        state.cosmetic == 3 and state.disguised == 0, playerKind, state.animationTime,
        state.facingX, state.moving, state.cosmetic == 2 and state.disguised == 0,
        build and build.accessory or 1,
        build and hasPassive(9) or false,
        build and (hasPassive(20) or hasPassive(50)) or false,
        state.running)
    for _, splatter in ipairs(state.splatters) do
        setColor(splatter.color, 0.65 * (1 - splatter.age / 1.2))
        love.graphics.ellipse("fill", splatter.x, splatter.y + 25,
            9 + splatter.age * 4, 3 + splatter.age)
        for droplet = 1, 4 do
            love.graphics.circle("fill",
                splatter.x + math.sin(droplet * 5) * (8 + splatter.age * 5),
                splatter.y + 24 + math.cos(droplet * 7) * (4 + splatter.age * 2), 1.6)
        end
    end
    love.graphics.pop()
    love.graphics.setColor(0.018, 0.026, 0.028, 0.84)
    love.graphics.rectangle("fill", 0, 0, TOP_W, 43)
    love.graphics.setColor(0.74, 0.28, 0.14, 0.9)
    love.graphics.rectangle("fill", 0, 42, TOP_W, 2)
    text("BE THE MONSTER  /  TAG", 8, 7, 200)
    text(string.format("%02d", math.ceil(state.timer)), 354, 7, 38)
    text("Tagged: " .. state.caught .. "/" .. #state.runners, 135, 7, 130)
    if state.disguised > 0 then
        text("DISGUISED " .. math.ceil(state.disguised), 130, 25, 120)
    end
    if state.messageTime > 0 then
        text(state.message, 58, 218, 284)
    end
end

local function drawLobby()
    drawMineBackground()
    love.graphics.push()
    love.graphics.translate(-viewCameraX(760), 0)
    love.graphics.setColor(0.06, 0.09, 0.09, 1)
    love.graphics.rectangle("fill", 0, 210, 760, 40)
    love.graphics.setColor(0.32, 0.24, 0.15, 1)
    love.graphics.rectangle("fill", 0, 218, 760, 2)
    love.graphics.rectangle("fill", 0, 230, 760, 2)
    for tie = 0, 18 do
        love.graphics.setColor(0.24, 0.17, 0.1, 1)
        love.graphics.rectangle("fill", tie * 42, 215, 23, 18)
    end
    love.graphics.setColor(0.11, 0.09, 0.065, 1)
    love.graphics.rectangle("fill", 0, 216, 760, 2)
    love.graphics.rectangle("fill", 0, 228, 760, 2)
    love.graphics.setColor(0.22, 0.18, 0.12, 1)
    for brace = 0, 4 do
        local x = 60 + brace * 165
        love.graphics.rectangle("fill", x, 55, 7, 155)
        love.graphics.rectangle("fill", x + 58, 55, 7, 155)
        love.graphics.rectangle("fill", x, 55, 65, 6)
    end
    for crate = 0, 3 do
        local x = 92 + crate * 185
        love.graphics.setColor(0.16, 0.13, 0.095, 1)
        love.graphics.rectangle("fill", x, 179, 25, 28)
        love.graphics.setColor(0.33, 0.25, 0.15, 1)
        love.graphics.rectangle("line", x, 179, 25, 28)
        love.graphics.line(x + 3, 183, x + 22, 203)
        love.graphics.line(x + 22, 183, x + 3, 203)
    end
    love.graphics.setColor(0.075, 0.065, 0.052, 1)
    love.graphics.rectangle("fill", 66, 59, 96, 28, 3, 3)
    love.graphics.setColor(0.62, 0.42, 0.2, 1)
    love.graphics.rectangle("line", 66, 59, 96, 28, 3, 3)
    text("GILLA  /  MINE 03", 70, 67, 88)
    love.graphics.setColor(0.23, 0.16, 0.095, 1)
    love.graphics.rectangle("fill", 112, 196, 60, 12)
    love.graphics.setColor(0.46, 0.31, 0.16, 1)
    love.graphics.rectangle("line", 112, 196, 60, 12)
    love.graphics.setColor(0.075, 0.06, 0.047, 1)
    love.graphics.circle("fill", 124, 208, 5)
    love.graphics.circle("fill", 160, 208, 5)
    love.graphics.setColor(0.39, 0.27, 0.14, 1)
    love.graphics.circle("line", 124, 208, 3)
    love.graphics.circle("line", 160, 208, 3)
    drawPortal(230, {0.1, 0.75, 0.73}, "DON'T SPLASH")
    drawPortal(390, {0.9, 0.34, 0.18}, "BE THE MONSTER")
    love.graphics.setColor(0.12, 0.22, 0.23, 1)
    love.graphics.rectangle("fill", 502, 88, 36, 122)
    love.graphics.setColor(0.15, 0.67, 0.72, 1)
    for rung = 0, 6 do
        love.graphics.rectangle("fill", 506, 101 + rung * 15, 28, 2)
    end
    love.graphics.setColor(0.55, 0.78, 0.74, 1)
    love.graphics.rectangle("line", 500, 86, 40, 126)
    drawPlayerCharacter(state.player.x, state.player.y, outfitColor(), 1,
        0, state.animationTime, state.facingX, state.moving,
        state.cosmetic == 2, state.running)
    love.graphics.pop()
    love.graphics.setColor(0.018, 0.026, 0.028, 0.84)
    love.graphics.rectangle("fill", 0, 0, TOP_W, 43)
    love.graphics.setColor(0.7, 0.42, 0.19, 0.9)
    love.graphics.rectangle("fill", 0, 42, TOP_W, 2)
    text("GILLA MINE LOBBY", 8, 7, 150)
    text("WALK  •  JUMP  •  CLIMB", 112, 7, 180)
    if math.abs(state.player.x - 520) < 70 then
        text("X / E  CLIMB", 258, 25, 125)
    elseif math.abs(state.player.x - 230) < 48 then
        text("A: START RACE", 255, 25, 125)
    elseif math.abs(state.player.x - 390) < 48 then
        text("A: HUNT RUNNERS", 250, 25, 140)
    else
        text("Choose a mode below", 260, 25, 130)
    end
    if state.messageTime > 0 then
        text(state.message, 45, 218, 310)
    end
end

local function inventoryItems()
    return state.inventoryTab == "Monsters" and monsters or cosmetics
end

local function inventoryIndex()
    return state.inventoryTab == "Monsters" and state.monster or state.cosmetic
end

local function equipInventoryItem(index)
    if state.inventoryTab == "Monsters" then
        state.monster = index
        state.selectedCustom = nil
        if state.screen == "monster" then
            state.player.color = state.cosmetic == 1 and monsters[index].color or outfitColor()
        end
    else
        state.cosmetic = index
        if state.screen == "monster" then
            state.player.color = state.cosmetic == 1 and monsters[state.monster].color or outfitColor()
        end
    end
end

local function drawFuturePanel(x, y, width, height)
    love.graphics.setColor(0.047, 0.064, 0.067, 1)
    love.graphics.rectangle("fill", x, y, width, height, 5, 5)
    love.graphics.setColor(0.18, 0.25, 0.24, 1)
    love.graphics.rectangle("line", x, y, width, height, 5, 5)
    text("FUTURE", x + 3, y + 7, width - 6)
    if height < 75 then
        love.graphics.setColor(0.39, 0.48, 0.44, 1)
        love.graphics.line(x + 13, y + 33, x + width - 13, y + 33)
        love.graphics.line(x + 18, y + 39, x + width - 18, y + 39)
        love.graphics.setColor(0.15, 0.22, 0.21, 1)
        love.graphics.circle("line", x + width - 14, y + height - 12, 6)
        love.graphics.line(x + width - 17, y + height - 12,
            x + width - 11, y + height - 12)
        love.graphics.line(x + width - 14, y + height - 15,
            x + width - 14, y + height - 9)
        return
    end
    love.graphics.setColor(0.39, 0.48, 0.44, 1)
    for row = 0, 2 do
        love.graphics.rectangle("fill", x + 12, y + 31 + row * 17,
            width - 24 - row * 9, 3)
    end
    love.graphics.setColor(0.15, 0.22, 0.21, 1)
    love.graphics.circle("line", x + width / 2, y + height - 19, 8)
    love.graphics.line(x + width / 2 - 4, y + height - 19,
        x + width / 2 + 4, y + height - 19)
    love.graphics.line(x + width / 2, y + height - 23,
        x + width / 2, y + height - 15)
end

local function drawPaintCanvas()
    love.graphics.setColor(0.03, 0.05, 0.055, 1)
    love.graphics.rectangle("fill", 8, 41, 304, 151, 6, 6)
    love.graphics.setColor(0.72, 0.79, 0.66, 1)
    love.graphics.ellipse("fill", 160, 116, 35, 57)
    love.graphics.setColor(0.82, 0.75, 0.58, 1)
    love.graphics.circle("fill", 160, 69, 26)
    love.graphics.setColor(0.9, 0.2, 0.14, 1)
    love.graphics.circle("fill", 151, 67, 3)
    love.graphics.circle("fill", 169, 67, 3)
    love.graphics.setColor(0.045, 0.05, 0.045, 1)
    love.graphics.line(149, 83, 171, 83)
    drawOutfitStrokes(160, 116, 32, 52, 1)
    for i, color in ipairs(palette) do
        setColor(color)
        love.graphics.circle("fill", 30 + (i - 1) * 40, 209, 10)
        if state.paintColor == i then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.circle("line", 30 + (i - 1) * 40, 209, 13)
        end
    end
    button("BACK", 8, 164, 58, 27, false)
    button("CLEAR", 70, 164, 58, 27, false)
    button("SAVE", 254, 197, 58, 27, false)
end

local function matchesSearch(name, query)
    return query == "" or string.find(string.lower(name),
        string.lower(query), 1, true) ~= nil
end

local function drawSearchKeyboard()
    love.graphics.setColor(0.035, 0.055, 0.06, 1)
    love.graphics.rectangle("fill", 0, 0, BOTTOM_W, BOTTOM_H)
    text("SEARCH: " .. state.search[state.keyboardTarget], 8, 14, 304)
    for i = 1, 26 do
        local column = (i - 1) % 9
        local row = math.floor((i - 1) / 9)
        local label = string.char(96 + i)
        button(label, 8 + column * 34, 47 + row * 34, 31, 29, false)
    end
    button("DEL", 8, 153, 45, 28, false)
    button("SPACE", 57, 153, 64, 28, false)
    button("CLEAR", 125, 153, 57, 28, false)
    button("DONE", 186, 153, 126, 28, true)
    text("Tap letters to filter the list.", 8, 202, 304)
end

local function filteredMonsters()
    local items = {}
    for i, monster in ipairs(monsters) do
        if matchesSearch(monster.name, state.search.Monsters) then
            items[#items + 1] = {name = monster.name, color = monster.color, index = i}
        end
    end
    return items
end

local function cosmeticEntries()
    local items = {}
    for i, cosmetic in ipairs(cosmetics) do
        items[#items + 1] = {name = cosmetic.name, color = cosmetic.color,
            kind = "cosmetic", index = i}
    end
    for i, name in ipairs(accessories) do
        if i > 1 then
            items[#items + 1] = {name = name, color = palette[4],
                kind = "accessory", index = i}
        end
    end
    return items
end

local function workshopHasPassive(index)
    for _, passive in ipairs(state.workshopPassives) do
        if passive == index then return true end
    end
    return false
end

local function drawWorkshop()
    local pages = {"Model", "Gear", "Paint", "Passives"}
    for i, page in ipairs(pages) do
        button(page, 8 + (i - 1) * 48, 58, 45, 22,
            state.workshopPage == page)
    end
    local model = state.workshopModel
    local accessory = state.workshopAccessory
    local colorIndex = state.workshopColor
    local selections = state.workshopPassives

    if state.workshopPage == "Model" then
        text("BASE MODEL", 8, 84, 192)
        button("<", 8, 105, 28, 27, false)
        button(monsters[model].name, 40, 105, 128, 27, true,
            monsters[model].color)
        button(">", 172, 105, 28, 27, false)
        drawCharacter(103, 147, palette[colorIndex], 1.1, false,
            model, state.animationTime, 1, false, false, accessory,
            workshopHasPassive(9),
            workshopHasPassive(20) or workshopHasPassive(50))
        button(state.workshopBuild == 0 and "NEW BUILD" or
            ("BUILD " .. state.workshopBuild .. "/" .. #customMonsters),
            8, 184, 96, 24, false)
        button("SAVE + EQUIP", 108, 184, 92, 24, true)
        if #customMonsters > 0 then
            button("<", 8, 211, 34, 20, false)
            button("SAVED BUILDS", 46, 211, 72, 20, false)
            if state.workshopBuild > 0 then
                button("DELETE", 120, 211, 45, 20, false,
                    {0.72, 0.18, 0.14})
            end
            button(">", 166, 211, 34, 20, false)
        end
    elseif state.workshopPage == "Gear" then
        text("ACCESSORY", 8, 88, 192)
        button("<", 8, 112, 28, 27, false)
        button(accessories[accessory], 40, 112, 128, 27, true)
        button(">", 172, 112, 28, 27, false)
        drawCharacter(103, 163, palette[colorIndex], 1.25, false,
            model, state.animationTime, 1, false, false, accessory,
            workshopHasPassive(9),
            workshopHasPassive(20) or workshopHasPassive(50))
        text("Tap arrows to attach an item.", 8, 204, 192)
    elseif state.workshopPage == "Paint" then
        text("PAINT MODEL + ACCESSORY", 8, 86, 192)
        drawCharacter(103, 143, palette[colorIndex], 1.15, false,
            model, state.animationTime, 1, false, false, accessory,
            workshopHasPassive(9),
            workshopHasPassive(20) or workshopHasPassive(50))
        for i, color in ipairs(palette) do
            local x = 18 + (i - 1) * 30
            setColor(color)
            love.graphics.circle("fill", x, 190, 9)
            if colorIndex == i then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.circle("line", x, 190, 12)
            end
        end
        text("Tap a swatch to paint.", 8, 209, 192)
    else
        button("SEARCH " .. (state.search.Passives ~= "" and
            state.search.Passives or "PASSIVES"), 8, 84, 192, 19, false)
        local filtered = {}
        for i, name in ipairs(passives) do
            if matchesSearch(name, state.search.Passives) then
                filtered[#filtered + 1] = {name = name, index = i}
            end
        end
        local first = (state.passivePage - 1) * 6 + 1
        for row = 0, 5 do
            local item = filtered[first + row]
            if item then
                local chosen = false
                for _, passive in ipairs(selections) do
                    if passive == item.index then chosen = true end
                end
                button(item.name, 8, 105 + row * 17, 192, 16, chosen,
                    chosen and {0.14, 0.62, 0.4} or nil)
            end
        end
        button("<", 8, 211, 34, 20, false)
        text(#selections .. " / 3 SELECTED   PAGE " ..
            state.passivePage, 45, 214, 116)
        button(">", 166, 211, 34, 20, false)
    end
    drawFuturePanel(210, 58, 102, 163)
    if state.workshopPage ~= "Passives" then
        text("Passives: " .. #selections .. "/3", 210, 225, 102)
    end
end

local function drawMenuBottom()
    love.graphics.setColor(0.035, 0.055, 0.06, 1)
    love.graphics.rectangle("fill", 0, 0, BOTTOM_W, BOTTOM_H)
    love.graphics.setColor(0.19, 0.14, 0.09, 1)
    love.graphics.rectangle("fill", 0, 0, BOTTOM_W, 24)
    love.graphics.setColor(0.73, 0.47, 0.2, 1)
    love.graphics.rectangle("fill", 0, 23, BOTTOM_W, 2)
    for rivet = 0, 7 do
        love.graphics.setColor(0.55, 0.39, 0.22, 1)
        love.graphics.circle("fill", 8 + rivet * 43, 12, 1.3)
    end
    text("GILLA  /  MINE TERMINAL", 10, 7, 300)
    local tabNames = {"Home", "Monsters", "Cosmetics", "Workshop"}
    for i, name in ipairs(tabNames) do
        button(name, 5 + (i - 1) * 77, 27, 73, 27, state.tab == name)
    end

    if state.keyboardTarget then
        drawSearchKeyboard()
    elseif state.customEditor then
        drawPaintCanvas()
    elseif state.tab == "Home" then
        text("CHOOSE A MODE", 8, 65, 192)
        button("DON'T SPLASH", 8, 88, 192, 49, false, {0.12, 0.68, 0.68})
        button("BE THE MONSTER", 8, 146, 192, 49, false, {0.78, 0.23, 0.16})
        drawFuturePanel(210, 65, 102, 142)
        text("Tap a gate or use A nearby.", 8, 211, 192)
    elseif state.tab == "Monsters" then
        text("MONSTER INVENTORY", 8, 58, 194)
        button("SEARCH " .. (state.search.Monsters ~= "" and
            state.search.Monsters or "MONSTERS"), 8, 75, 192, 19, false)
        local items = filteredMonsters()
        for i, item in ipairs(items) do
            local y = 97 + (i - 1) * 17
            button(item.name, 8, y, 192, 16,
                state.selectedCustom == nil and state.monster == item.index,
                item.color)
        end
        drawFuturePanel(210, 65, 102, 142)
        if state.selectedCustom then
            local build = customMonsters[state.selectedCustom]
            if build then
                text("EQUIPPED: BUILD " .. state.selectedCustom, 210, 176, 102)
            end
        end
    elseif state.tab == "Cosmetics" then
        text("COSMETIC + GEAR SEARCH", 8, 58, 194)
        button("SEARCH " .. (state.search.Cosmetics ~= "" and
            state.search.Cosmetics or "COSMETICS"), 8, 75, 192, 19, false)
        local items = {}
        for _, item in ipairs(cosmeticEntries()) do
            if matchesSearch(item.name, state.search.Cosmetics) then
                items[#items + 1] = item
            end
        end
        local first = (state.listPage.Cosmetics - 1) * 7 + 1
        for row = 0, 6 do
            local item = items[first + row]
            if item then
                local selected = item.kind == "cosmetic" and
                    state.cosmetic == item.index or
                    item.kind == "accessory" and
                    state.workshopAccessory == item.index
                button(item.name, 8, 97 + row * 17, 192, 16, selected,
                    item.color)
            end
        end
        button("<", 8, 218, 34, 17, false)
        if state.cosmetic == 3 then
            button("DRAW", 70, 216, 65, 19, false)
        end
        button(">", 166, 218, 34, 17, false)
        drawFuturePanel(210, 65, 102, 142)
    elseif state.tab == "Workshop" then
        drawWorkshop()
    end
    if state.deleteConfirm then
        love.graphics.setColor(0.01, 0.02, 0.02, 0.88)
        love.graphics.rectangle("fill", 0, 0, BOTTOM_W, BOTTOM_H)
        button("DELETE BUILD " .. state.workshopBuild .. "?", 34, 83,
            252, 39, false, {0.72, 0.18, 0.14})
        button("CANCEL", 42, 137, 108, 34, false)
        button("DELETE", 170, 137, 108, 34, true, {0.72, 0.18, 0.14})
        text("This cannot be undone.", 34, 184, 252)
    end
    if state.messageTime > 0 then
        text(state.message, 8, 228, 304)
    end
end

local function drawCapturedPortrait()
    local portrait = state.capturedPortrait
    local runner = state.runners[state.captured]
    love.graphics.setColor(0.025, 0.035, 0.038, 1)
    love.graphics.rectangle("fill", portrait.x, portrait.y, portrait.w, portrait.h, 5, 5)
    love.graphics.setColor(0.83, 0.69, 0.28, 1)
    love.graphics.rectangle("line", portrait.x, portrait.y, portrait.w, portrait.h, 5, 5)
    if runner then
        drawCharacter(portrait.x + portrait.w / 2, portrait.y + 13,
            runner.color, 1.65, false, 0, state.animationTime, 1, false)
    end
    text("HELD", portrait.x + 2, portrait.y + portrait.h - 18, portrait.w - 4)
end

local function drawGameBottom()
    love.graphics.setColor(0.035, 0.055, 0.06, 1)
    love.graphics.rectangle("fill", 0, 0, BOTTOM_W, BOTTOM_H)
    love.graphics.setColor(0.19, 0.14, 0.09, 1)
    love.graphics.rectangle("fill", 0, 0, BOTTOM_W, 25)
    love.graphics.setColor(0.73, 0.47, 0.2, 1)
    love.graphics.rectangle("fill", 0, 24, BOTTOM_W, 2)
    local title = state.screen == "race" and "DON'T SPLASH" or
        (state.screen == "monster" and "BE THE MONSTER" or "ROUND COMPLETE")
    text(title .. "   " .. string.format("%02d", math.ceil(state.timer)) .. "s",
        8, 7, 304)

    button("MONSTERS", 8, 29, 88, 23, state.inventoryTab == "Monsters")
    button("COSMETICS", 100, 29, 88, 23, state.inventoryTab == "Cosmetics")
    drawFuturePanel(203, 29, 109, 49)

    local index = inventoryIndex()
    local items = inventoryItems()
    button("<", 8, 59, 25, 23, false)
    button(items[index].name, 37, 59, 122, 23, true, items[index].color)
    button(">", 163, 59, 25, 23, false)
    text(index .. " / " .. #items, 36, 84, 124)
    text(state.running and "SPRINT" or "STAMINA", 190, 86, 47)
    love.graphics.setColor(0.08, 0.1, 0.09, 1)
    love.graphics.rectangle("fill", 238, 92, 67, 7, 2, 2)
    if state.stamina <= 22 then
        love.graphics.setColor(0.87, 0.23, 0.13, 1)
    else
        love.graphics.setColor(0.82, 0.56, 0.18, 1)
    end
    love.graphics.rectangle("fill", 239, 93,
        65 * state.stamina / 100, 5, 2, 2)

    if state.screen == "race" then
        text("Race bots to the gold gate.", 8, 107, 178)
        text("AI finishers: " .. (function()
            local count = 0
            for _, bot in ipairs(state.bots) do
                if bot.finished then count = count + 1 end
            end
            return count
        end)() .. "/" .. #state.bots, 8, 124, 178)
        meter("COURSE", state.player.x, state.finish, 8, 134, 180,
            {0.14, 0.68, 0.68})
        button("JUMP", 8, 151, 92, 48, false, {0.14, 0.58, 0.65})
        button("LOBBY", 108, 151, 80, 48, false)
    elseif state.screen == "monster" then
        if state.captured then
            drawCapturedPortrait()
            text("Swipe portrait to safely tag out.", 99, 105, 208)
            button("USE " .. monsters[state.monster].ability,
                99, 132, 208, 43, false, {0.7, 0.22, 0.16})
        else
            local build = currentCustom()
            drawCharacter(52, 118,
                build and palette[build.color] or
                    (state.player.color or monsters[state.monster].color),
                1.5, state.cosmetic == 3, build and build.model or state.monster,
                state.animationTime, 1, false, state.cosmetic == 2,
                build and build.accessory or 1,
                hasPassive(9), hasPassive(20) or hasPassive(50))
            text("CAUGHT " .. state.caught .. "/" .. #state.runners, 8, 105, 88)
            button(state.abilityCooldown > 0 and
                ("WAIT " .. math.ceil(state.abilityCooldown) .. "s") or
                monsters[state.monster].ability, 99, 132, 208, 43,
                false, monsters[state.monster].color)
        end
        button("LOBBY", 99, 181, 208, 34, false)
    else
        text(state.message ~= "" and state.message or "Round over.", 8, 111, 184)
        button("PLAY AGAIN", 8, 151, 92, 48, false)
        button("LOBBY", 108, 151, 80, 48, false)
    end
    text("L/R VIEW   Y SPRINT   A JUMP   X ACT   B BACK", 8, 221, 304)
end

local function drawBottom()
    if state.screen == "menu" then
        drawMenuBottom()
    else
        drawGameBottom()
    end
end

local function drawLobbyOrGame()
    if state.screen == "menu" then
        drawLobby()
    elseif state.screen == "race" then
        drawRace()
    elseif state.screen == "monster" then
        drawMonsterArena()
    else
        drawBackground()
        text("ROUND COMPLETE", 60, 82, 280, resultFont)
        text(state.message, 60, 116, 280)
        text("Touch PLAY AGAIN or return to the lobby.", 50, 145, 300)
    end
end

local function draw(screen)
    if screen == "bottom" then
        drawBottom()
    elseif screen == nil and not love._console then
        drawLobbyOrGame()
        love.graphics.push()
        love.graphics.translate(TOP_W, 0)
        drawBottom()
        love.graphics.pop()
    else
        drawLobbyOrGame()
    end
end

local function paintAt(x, y)
    if x < 42 or x > 278 or y < 48 or y > 184 then
        state.paintLast = nil
        return
    end
    local nx, ny = (x - 160) / 33, (y - 116) / 53
    if nx * nx + ny * ny > 1 then
        state.paintLast = nil
        return
    end
    if #state.strokes >= 220 then
        tell("Outfit drawing is full; save or clear it.")
        return
    end
    if state.paintLast then
        state.strokes[#state.strokes + 1] = {
            x1 = state.paintLast.x, y1 = state.paintLast.y,
            x2 = nx, y2 = ny, color = state.paintColor
        }
    else
        state.strokes[#state.strokes + 1] = {
            x1 = nx, y1 = ny, x2 = nx, y2 = ny, color = state.paintColor
        }
    end
    state.paintLast = {x = nx, y = ny}
end

local function loadWorkshopBuild(index)
    state.workshopBuild = index
    local build = customMonsters[index]
    if build then
        state.workshopModel = build.model
        state.workshopAccessory = build.accessory
        state.workshopColor = build.color
        state.workshopPassives = {
            build.passives[1], build.passives[2], build.passives[3]
        }
    else
        state.workshopBuild = 0
        state.workshopModel = 1
        state.workshopAccessory = 1
        state.workshopColor = 1
        state.workshopPassives = {8, 9, 10}
    end
end

local function syncWorkshopBuild()
    if state.workshopBuild > 0 and
        validPassiveSelection(state.workshopPassives) then
        local build = customMonsters[state.workshopBuild]
        if build then
            build.model = state.workshopModel
            build.accessory = state.workshopAccessory
            build.color = state.workshopColor
            build.passives = {
                state.workshopPassives[1],
                state.workshopPassives[2],
                state.workshopPassives[3]
            }
            saveCustomMonsters()
        end
    end
end

local function saveWorkshopBuild()
    if not validPassiveSelection(state.workshopPassives) then
        tell("Choose exactly three different passives first.")
        return
    end
    local build = {
        model = state.workshopModel,
        accessory = state.workshopAccessory,
        color = state.workshopColor,
        passives = {
            state.workshopPassives[1],
            state.workshopPassives[2],
            state.workshopPassives[3]
        }
    }
    if state.workshopBuild == 0 then
        if #customMonsters >= 12 then
            tell("Custom monster storage is full.")
            return
        end
        customMonsters[#customMonsters + 1] = build
        state.workshopBuild = #customMonsters
    else
        customMonsters[state.workshopBuild] = build
    end
    if saveCustomMonsters() then
        state.selectedCustom = state.workshopBuild
        state.monster = build.model
        tell("Custom monster saved and equipped.")
    end
end

local function deleteWorkshopBuild()
    local index = state.workshopBuild
    if not index or index < 1 or index > #customMonsters then
        state.deleteConfirm = false
        tell("Select a saved build to delete.")
        return
    end
    table.remove(customMonsters, index)
    if state.selectedCustom == index then
        state.selectedCustom = nil
    elseif state.selectedCustom and state.selectedCustom > index then
        state.selectedCustom = state.selectedCustom - 1
    end
    if #customMonsters == 0 then
        loadWorkshopBuild(0)
    else
        loadWorkshopBuild(math.min(index, #customMonsters))
    end
    state.deleteConfirm = false
    if saveCustomMonsters() then
        tell("Custom monster deleted.")
    end
end

local function openSearch(target)
    state.keyboardTarget = target
end

local function editSearchKeyboard(x, y)
    if inside(x, y, {186, 153, 126, 28}) then
        state.keyboardTarget = nil
        state.passivePage = 1
        state.listPage.Monsters = 1
        state.listPage.Cosmetics = 1
        return
    elseif inside(x, y, {8, 153, 45, 28}) then
        local value = state.search[state.keyboardTarget]
        state.search[state.keyboardTarget] = value:sub(1, math.max(0, #value - 1))
        return
    elseif inside(x, y, {57, 153, 64, 28}) then
        state.search[state.keyboardTarget] =
            state.search[state.keyboardTarget] .. " "
        return
    elseif inside(x, y, {125, 153, 57, 28}) then
        state.search[state.keyboardTarget] = ""
        return
    end
    for i = 1, 26 do
        local column = (i - 1) % 9
        local row = math.floor((i - 1) / 9)
        if inside(x, y, {8 + column * 34, 47 + row * 34, 31, 29}) then
            state.search[state.keyboardTarget] =
                state.search[state.keyboardTarget] .. string.char(96 + i)
            return
        end
    end
end

local function bottomPressed(x, y)
    if state.screen ~= "menu" then
        if y >= 29 and y <= 52 and x <= 190 then
            state.inventoryTab = x < 98 and "Monsters" or "Cosmetics"
        elseif y >= 59 and y <= 82 and x <= 190 then
            local items = inventoryItems()
            local index = inventoryIndex()
            if x < 35 then
                index = (index + #items - 2) % #items + 1
                equipInventoryItem(index)
            elseif x > 160 then
                index = index % #items + 1
                equipInventoryItem(index)
            else
                equipInventoryItem(index)
            end
        elseif state.screen == "result" and inside(x, y, {8, 151, 92, 48}) then
            startMode(state.lastMode)
        elseif state.screen == "race" and inside(x, y, {8, 151, 92, 48}) then
            state.jumpPressed = true
        elseif state.screen == "monster" and inside(x, y, {99, 132, 208, 43}) then
            state.abilityPressed = true
        elseif state.screen == "result" and inside(x, y, {108, 151, 80, 48}) then
            returnToLobby()
        elseif state.screen == "race" and inside(x, y, {108, 151, 80, 48}) then
            returnToLobby()
        elseif state.screen == "monster" and inside(x, y, {99, 181, 208, 34}) then
            returnToLobby()
        end
        return
    end

    if state.keyboardTarget then
        editSearchKeyboard(x, y)
        return
    end

    if state.deleteConfirm then
        if inside(x, y, {42, 137, 108, 34}) then
            state.deleteConfirm = false
        elseif inside(x, y, {170, 137, 108, 34}) then
            deleteWorkshopBuild()
        end
        return
    end

    if state.customEditor then
        if inside(x, y, {254, 197, 58, 27}) then
            saveOutfit()
        elseif inside(x, y, {8, 164, 58, 27}) then
            state.customEditor = false
            state.paintLast = nil
        elseif inside(x, y, {70, 164, 58, 27}) then
            state.strokes = {}
            tell("Drawing cleared.")
        elseif y > 194 and y < 229 then
            local index = math.floor((x - 10) / 40) + 1
            if index >= 1 and index <= #palette then state.paintColor = index end
        elseif x >= 42 and x <= 278 and y >= 48 and y <= 184 then
            paintAt(x, y)
        end
        return
    end

    if y >= 27 and y <= 54 then
        if x < 78 then
            state.tab = "Home"
        elseif x < 155 then
            state.tab = "Monsters"
        elseif x < 232 then
            state.tab = "Cosmetics"
        else
            state.tab = "Workshop"
        end
        return
    end

    if state.tab == "Home" then
        if inside(x, y, {8, 88, 192, 49}) then
            startMode("race")
        elseif inside(x, y, {8, 146, 192, 49}) then
            startMode("monster")
        end
    elseif state.tab == "Monsters" then
        if inside(x, y, {8, 75, 192, 19}) then
            openSearch("Monsters")
        else
            for row, item in ipairs(filteredMonsters()) do
                if inside(x, y, {8, 97 + (row - 1) * 17, 192, 16}) then
                    state.monster = item.index
                    state.selectedCustom = nil
                    break
                end
            end
        end
    elseif state.tab == "Cosmetics" then
        if inside(x, y, {8, 75, 192, 19}) then
            openSearch("Cosmetics")
        elseif inside(x, y, {8, 218, 34, 17}) then
            state.listPage.Cosmetics = math.max(1,
                state.listPage.Cosmetics - 1)
        elseif inside(x, y, {166, 218, 34, 17}) then
            local count = 0
            for _, item in ipairs(cosmeticEntries()) do
                if matchesSearch(item.name, state.search.Cosmetics) then
                    count = count + 1
                end
            end
            local maxPage = math.max(1, math.ceil(count / 7))
            state.listPage.Cosmetics = math.min(maxPage,
                state.listPage.Cosmetics + 1)
        elseif state.cosmetic == 3 and inside(x, y, {70, 216, 65, 19}) then
            state.customEditor = true
        else
            local items = {}
            for _, item in ipairs(cosmeticEntries()) do
                if matchesSearch(item.name, state.search.Cosmetics) then
                    items[#items + 1] = item
                end
            end
            local first = (state.listPage.Cosmetics - 1) * 7 + 1
            for row = 0, 6 do
                local item = items[first + row]
                if item and inside(x, y, {8, 97 + row * 17, 192, 16}) then
                    if item.kind == "cosmetic" then
                        state.cosmetic = item.index
                    else
                        state.workshopAccessory = item.index
                        syncWorkshopBuild()
                    end
                    break
                end
            end
        end
    elseif state.tab == "Workshop" then
        local pages = {"Model", "Gear", "Paint", "Passives"}
        for i, page in ipairs(pages) do
            if inside(x, y, {8 + (i - 1) * 48, 58, 45, 22}) then
                state.workshopPage = page
                return
            end
        end
        if state.workshopPage == "Model" then
            if inside(x, y, {8, 105, 28, 27}) then
                state.workshopModel = (state.workshopModel + #monsters - 2) %
                    #monsters + 1
                syncWorkshopBuild()
            elseif inside(x, y, {172, 105, 28, 27}) then
                state.workshopModel = state.workshopModel % #monsters + 1
                syncWorkshopBuild()
            elseif inside(x, y, {8, 184, 96, 24}) then
                loadWorkshopBuild(0)
            elseif inside(x, y, {108, 184, 92, 24}) then
                saveWorkshopBuild()
            elseif #customMonsters > 0 and inside(x, y, {8, 211, 34, 20}) then
                loadWorkshopBuild(math.max(1, state.workshopBuild - 1))
            elseif #customMonsters > 0 and inside(x, y, {166, 211, 34, 20}) then
                loadWorkshopBuild(math.min(#customMonsters,
                    state.workshopBuild + 1))
            elseif state.workshopBuild > 0 and
                inside(x, y, {120, 211, 45, 20}) then
                state.deleteConfirm = true
            end
        elseif state.workshopPage == "Gear" then
            if inside(x, y, {8, 112, 28, 27}) then
                state.workshopAccessory =
                    (state.workshopAccessory + #accessories - 2) % #accessories + 1
                syncWorkshopBuild()
            elseif inside(x, y, {172, 112, 28, 27}) then
                state.workshopAccessory =
                    state.workshopAccessory % #accessories + 1
                syncWorkshopBuild()
            end
        elseif state.workshopPage == "Paint" then
            if y >= 178 and y <= 202 then
                local index = math.floor((x - 3) / 30) + 1
                if index >= 1 and index <= #palette then
                    state.workshopColor = index
                    syncWorkshopBuild()
                end
            end
        else
            if inside(x, y, {8, 84, 192, 19}) then
                openSearch("Passives")
            elseif inside(x, y, {8, 211, 34, 20}) then
                state.passivePage = math.max(1, state.passivePage - 1)
            elseif inside(x, y, {166, 211, 34, 20}) then
                local count = 0
                for _, name in ipairs(passives) do
                    if matchesSearch(name, state.search.Passives) then
                        count = count + 1
                    end
                end
                state.passivePage = math.min(math.max(1, math.ceil(count / 6)),
                    state.passivePage + 1)
            else
                local filtered = {}
                for i, name in ipairs(passives) do
                    if matchesSearch(name, state.search.Passives) then
                        filtered[#filtered + 1] = i
                    end
                end
                local first = (state.passivePage - 1) * 6 + 1
                for row = 0, 5 do
                    local passive = filtered[first + row]
                    if passive and inside(x, y, {8, 105 + row * 17, 192, 16}) then
                        local found
                        for index, value in ipairs(state.workshopPassives) do
                            if value == passive then found = index end
                        end
                        if found then
                            table.remove(state.workshopPassives, found)
                        elseif #state.workshopPassives < 3 then
                            state.workshopPassives[#state.workshopPassives + 1] =
                                passive
                        else
                            tell("Choose only three passives.")
                        end
                        syncWorkshopBuild()
                        break
                    end
                end
            end
        end
    end
end

function love.load()
    if not love._console and love.window then
        love.window.setMode(GAME_W, GAME_H, {resizable = false, highdpi = false})
        love.window.setTitle("Gilla: Mine Run")
    end
    if love.graphics.set3D then
        love.graphics.set3D(false)
    end
    titleFont = love.graphics.newFont(18)
    resultFont = love.graphics.newFont(20)
    uiFont = love.graphics.newFont(12)
    love.graphics.setBackgroundColor(0.025, 0.04, 0.045, 1)
    loadOutfit()
    loadCustomMonsters()
end

function love.update(dt)
    update(dt)
end

function love.draw(screen)
    draw(screen)
end

function love.keypressed(key)
    if key == "q" then
        panCamera(-1)
    elseif key == "c" then
        panCamera(1)
    elseif key == "escape" or key == "backspace" then
        returnToLobby()
    elseif key == "space" then
        if state.screen == "menu" or state.screen == "race" then
            state.jumpPressed = true
        elseif state.screen == "monster" then
            state.abilityPressed = true
        elseif state.screen == "result" then
            startMode(state.lastMode)
        end
    elseif key == "z" and state.screen == "monster" then
        state.abilityPressed = true
    elseif (key == "e" or key == "x") and state.screen == "menu" then
        state.climbPressed = true
    end
end

function love.gamepadpressed(_, buttonName)
    if buttonName == "leftshoulder" then
        panCamera(-1)
    elseif buttonName == "rightshoulder" then
        panCamera(1)
    elseif buttonName == "b" or buttonName == "back" or buttonName == "start" then
        returnToLobby()
    elseif buttonName == "a" then
        if state.screen == "menu" or state.screen == "race" then
            state.jumpPressed = true
        elseif state.screen == "monster" then
            state.abilityPressed = true
        elseif state.screen == "result" then
            startMode(state.lastMode)
        end
    elseif buttonName == "x" then
        if state.screen == "menu" then
            state.climbPressed = true
        elseif state.screen == "monster" then
            state.abilityPressed = true
        end
    end
end

function love.touchpressed(_, x, y)
    if not love._console and x >= TOP_W then x = x - TOP_W end
    if state.captured and inside(x, y, {
        state.capturedPortrait.x, state.capturedPortrait.y,
        state.capturedPortrait.w, state.capturedPortrait.h
    }) then
        state.capturedSwipeStart = {x = x, y = y}
        return
    end
    bottomPressed(x, y)
end

function love.touchmoved(_, x, y)
    if not love._console and x >= TOP_W then x = x - TOP_W end
    if state.capturedSwipeStart then
        if math.abs(x - state.capturedSwipeStart.x) >= 44 then
            tagCapturedRunner()
        end
        return
    end
    if state.screen == "menu" and state.customEditor then
        paintAt(x, y)
    end
end

function love.touchreleased()
    state.paintLast = nil
    state.capturedSwipeStart = nil
end

function love.mousepressed(x, y, buttonName)
    if buttonName ~= 1 then return end
    if x >= TOP_W then
        x = x - TOP_W
        if state.captured and inside(x, y, {
            state.capturedPortrait.x, state.capturedPortrait.y,
            state.capturedPortrait.w, state.capturedPortrait.h
        }) then
            state.capturedSwipeStart = {x = x, y = y}
            return
        end
        bottomPressed(x, y)
    end
end

function love.mousemoved(x, y)
    if state.capturedSwipeStart and love.mouse.isDown(1) then
        if math.abs(x - TOP_W - state.capturedSwipeStart.x) >= 44 then
            tagCapturedRunner()
        end
        return
    end
    if state.customEditor and x >= TOP_W and love.mouse.isDown(1) then
        paintAt(x - TOP_W, y)
    end
end

function love.mousereleased()
    state.paintLast = nil
    state.capturedSwipeStart = nil
end
