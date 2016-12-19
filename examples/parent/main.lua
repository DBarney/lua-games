Container = require("container")

local parent = Container.create()
local child = Container.create()
function love.load()
	parent.render = function(self)
		love.graphics.setColor(0, 0, 255)
		love.graphics.rectangle('fill', 0, 0, 150, 150)
	end
	child.render = function(self)
		love.graphics.setColor(255, 0, 0)
		love.graphics.rectangle('fill', 0, 0, 50, 50)
	end
	parent.x = 100
	parent.y = 100
	child.x = 50
	child.y = 50

	parent:addChild(child)
end

function love.update(dt)

end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
end

function love.draw()
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
	parent:draw()
end
