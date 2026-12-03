local w = love.graphics.getWidth()
local h = love.graphics.getHeight()

local function clear(t)
    for i in pairs(t) do
        t[i] = nil
    end
end

local function drawBackground()
    love.graphics.setColor(0, 1, 0)
    love.graphics.line(1, 1,
                       w, 1,
                       w, h,
                       1, h,
                       1, 1)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Press C to remove balls", 5, 5, 0, 1.5, 1.5)
end

local Balls = {}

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
        ball.color = {r, g, b}
    else
        ball.size = size or 15
        ball.color = {0, 0, 0}
    end

    table.insert(Balls, ball)
end



local function drawBalls()
    for i, ball in pairs(Balls) do
        love.graphics.setColor(ball.color)
        love.graphics.circle("fill", ball.position.x, ball.position.y, ball.size)
    end
end

function love.mousepressed()
    local x,y = love.mouse.getPosition()
    newBall(x, y, true)
end

function love.keypressed(key)
    if key == "c" then
        clear(Balls)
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

    local restitucion = 1
    local j = -(1 + restitucion) * velNormal
    j = j / ((1 / ballA.size) + (1 / ballB.size))
    local impulsoX = j * nx
    local impulsoY = j * ny

    ballA.physics.vx = ballA.physics.vx - (impulsoX / ballA.size)
    ballA.physics.vy = ballA.physics.vy - (impulsoY / ballA.size)
    ballB.physics.vx = ballB.physics.vx + (impulsoX / ballB.size)
    ballB.physics.vy = ballB.physics.vy + (impulsoY / ballB.size)
end


-- Physics execution
function love.update(dt)
    local gravedad = 500 -- Píxeles por segundo al cuadrado
    local rebote = 0.7   -- Factor de rebote contra paredes/suelo

    for i, ball in ipairs(Balls) do
        -- Aplicar gravedad y mover
        ball.physics.vy = ball.physics.vy + gravedad * dt
        ball.position.x = ball.position.x + ball.physics.vx * dt
        ball.position.y = ball.position.y + ball.physics.vy * dt

        -- Rebote contra el suelo
        if ball.position.y >= h - ball.size then
            ball.position.y = h - ball.size
            ball.physics.vy = -ball.physics.vy * rebote
        end

        -- Rebote contra paredes izquierda y derecha (w = ancho de pantalla)
        if ball.position.x <= ball.size then
            ball.position.x = ball.size
            ball.physics.vx = -ball.physics.vx * rebote
        elseif ball.position.x >= w - ball.size then
            ball.position.x = w - ball.size
            ball.physics.vx = -ball.physics.vx * rebote
        end
    end

    -- Comprobar colisiones entre todos los pares de pelotas sin repetir
    for i = 1, #Balls - 1 do
        for j = i + 1, #Balls do
            collision(Balls[i], Balls[j])
        end
    end
end


function love.draw()
    drawBackground()
    drawBalls()
end
