local w = love.graphics.getWidth()
local h = love.graphics.getHeight()

local function drawBorder()
    love.graphics.setColor(0, 1, 0)
    love.graphics.line(1, 1,
                       w, 1,
                       w, h,
                       1, h,
                       1, 1)
end

function love.draw()
    drawBorder()
end
