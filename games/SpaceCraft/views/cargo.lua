Container = require('container.container')
local Cargo = Container.new(0,0)

function Cargo:_draw(width, height)
	love.graphics.setColor(255,255,255)
	love.graphics.rectangle('fill',0,0,width,height)
	love.graphics.setColor(0, 0, 255)
	love.graphics.circle('line', 15, 15, 5)
	love.graphics.setColor(0,0,0)
	love.graphics.print("x ".. #Player.items, 24, 10)
end

return Cargo
