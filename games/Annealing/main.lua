local view = require('view')
function love.load()
end

function love.update(dt)
	local dx, dy = 0, 0
	view:scroll(dx, dy)
end

function love.keypressed(key)
end

function love.draw()
	view:draw()
end
