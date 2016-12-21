Container = require('container.container')
local Selector = Container.new(0,0)

function Selector:_draw(width, height)
	love.graphics.setColor(255,255,255)
	love.graphics.rectangle('fill',0,0,width,height)
	love.graphics.setColor(0, 0, 255)
	love.graphics.rectangle('fill',10,10,width - 20,height - 20)
end

return Selector
