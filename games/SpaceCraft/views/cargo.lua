Container = require('container.container')
local Cargo = Container.new(0,0)

function Cargo:_draw(width, height)
	love.graphics.setColor(255,255,255)
	love.graphics.rectangle('fill',0,0,width,height)
	love.graphics.setColor(0,0,0)
	local count = 1
	for name,value in pairs(Player.cargo) do
		love.graphics.print(name .. " x ".. string.format("%.1f", value), 24, 10 * count)
		count = count + 1
	end
end

return Cargo
