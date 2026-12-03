local w = love.graphics.getWidth()
local h = love.graphics.getHeight()

local Balls = {}
local bpc = 1

local function clear(t)
    for i in pairs(t) do
        t[i] = nil
    end
end

local function drawBackground()
    love.graphics.setColor(0, 1, 0)
    love.graphics.line(1, 1, w, 1, w, h, 1, h, 1, 1)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Press C to remove balls", 5, 5, 0, 1.5, 1.5)
    love.graphics.setColor(0, 1, 0)
    love.graphics.print("Balls per click: " .. bpc .. " (press - or + to change)", 5, 25, 0, 1.5, 1.5)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Right click to attract balls", 5, 45, 0, 1.5, 1.5)
end

local Bursts = {}
local particleCanvas

function love.load()
    particleCanvas = love.graphics.newCanvas(8, 8)
    love.graphics.setCanvas(particleCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.circle("fill", 4, 4, 4)
    love.graphics.setCanvas()
end

local function emitBallParticles(ball)
    local ps = love.graphics.newParticleSystem(particleCanvas, 15)
    ps:setParticleLifetime(0.5, 1.5)
    ps:setSizes(1, 0.2)
    ps:setSpeed(50, 150)
    ps:setSpread(math.pi * 2)
    ps:setLinearAcceleration(0, 200, 0, 200)
    ps:setColors(ball.color.r, ball.color.g, ball.color.b, 1, ball.color.r, ball.color.g, ball.color.b, 0)

    ps:setPosition(ball.position.x, ball.position.y)
    ps:emit(15)
    table.insert(Bursts, ps)
end

local function newBall(x, y, random, size)
    local ball = {}
    ball.position = {x = x, y = y}

    ball.physics = {
        vx = love.math.random(-150, 150),
        vy = 0
    }

    if random then
        ball.size = love.math.random(10, 30)
        local r, g, b
        repeat
            r = love.math.random(0, 1)
            g = love.math.random(0, 1)
            b = love.math.random(0, 1)
        until (r + g + b > 0.4) and (r + g + b < 2.6)
        ball.color = {r = r, g = g, b = b}
    else
        ball.size = size or 15
        ball.color = {r = 0, g = 0, b = 0}
    end

    table.insert(Balls, ball)
end

local function drawBalls()
    for i, ball in pairs(Balls) do
        love.graphics.setColor(ball.color.r, ball.color.g, ball.color.b)
        love.graphics.circle("fill", ball.position.x, ball.position.y, ball.size)
    end
end

function love.mousepressed(x, y, button)
    if button == 2 then return end
    local mx, my = love.mouse.getPosition()
    for i = bpc, 1, -1 do
        newBall(mx + love.math.random(-5, 5), my + love.math.random(-5, 5), true)
    end
end

function love.keypressed(key)
    if key == "c" then
        for _, ball in ipairs(Balls) do
            emitBallParticles(ball)
        end
        clear(Balls)
    elseif key == "+" then
        bpc = bpc + 1
    elseif key == "-" then
        bpc = bpc - 1
    end
end

local function collision(ballA, ballB)
    local dx = ballB.position.x - ballA.position.x
    local dy = ballB.position.y - ballA.position.y
    local dist = math.sqrt(dx * dx + dy * dy)
    local minDist = ballA.size + ballB.size

    if dist >= minDist or dist == 0 then return end

    local nx = dx / dist
    local ny = dy / dist

    local overlap = (minDist - dist) / 2
    ballA.position.x = ballA.position.x - nx * overlap
    ballA.position.y = ballA.position.y - ny * overlap
    ballB.position.x = ballB.position.x + nx * overlap
    ballB.position.y = ballB.position.y + ny * overlap

    local rvx = ballB.physics.vx - ballA.physics.vx
    local rvy = ballB.physics.vy - ballA.physics.vy

    local velNormal = rvx * nx + rvy * ny

    if velNormal > 0 then return end

    local restitution = 1
    local j = -(1 + restitution) * velNormal
    j = j / ((1 / ballA.size) + (1 / ballB.size))
    local impulseX = j * nx
    local impulseY = j * ny

    ballA.physics.vx = ballA.physics.vx - (impulseX / ballA.size)
    ballA.physics.vy = ballA.physics.vy - (impulseY / ballA.size)
    ballB.physics.vx = ballB.physics.vx + (impulseX / ballB.size)
    ballB.physics.vy = ballB.physics.vy + (impulseY / ballB.size)
end

function love.update(dt)
    local gravity = 500
    local bounce = 0.7

    local attracting = love.mouse.isDown(2)
    local mx, my = love.mouse.getPosition()

    for i, ball in ipairs(Balls) do
        if attracting then
            local dx = mx - ball.position.x
            local dy = my - ball.position.y
            local dist = math.sqrt(dx * dx + dy * dy)

            if dist > 0 then
                local nx = dx / dist
                local ny = dy / dist

                local acceleration = 1800

                ball.physics.vx = ball.physics.vx + nx * acceleration * dt
                ball.physics.vy = ball.physics.vy + ny * acceleration * dt
            end

            ball.physics.vx = ball.physics.vx * 0.92
            ball.physics.vy = ball.physics.vy * 0.92
        else
            ball.physics.vy = ball.physics.vy + gravity * dt
        end

        ball.position.x = ball.position.x + ball.physics.vx * dt
        ball.position.y = ball.position.y + ball.physics.vy * dt

        if ball.position.y >= h - ball.size then
            ball.position.y = h - ball.size
            ball.physics.vy = -ball.physics.vy * bounce
        elseif ball.position.y <= ball.size then
            ball.position.y = ball.size
            ball.physics.vy = -ball.physics.vy * bounce
        end

        if ball.position.x <= ball.size then
            ball.position.x = ball.size
            ball.physics.vx = -ball.physics.vx * bounce
        elseif ball.position.x >= w - ball.size then
            ball.position.x = w - ball.size
            ball.physics.vx = -ball.physics.vx * bounce
        end
    end

    for i = 1, #Balls - 1 do
        for j = i + 1, #Balls do
            collision(Balls[i], Balls[j])
        end
    end

    for i = #Bursts, 1, -1 do
        Bursts[i]:update(dt)
        if Bursts[i]:getCount() == 0 then
            table.remove(Bursts, i)
        end
    end
end

function love.draw()
    drawBackground()
    drawBalls()

    love.graphics.setColor(1, 1, 1)
    for _, ps in ipairs(Bursts) do
        love.graphics.draw(ps, 0, 0)
    end
end
