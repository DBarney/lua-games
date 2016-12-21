Container = require('container.container')
Player = require('player')
Planet = require('planet')
local Landed = Container.new(0,0)

function Landed:_draw(width, height)
	if Planet.landed then
		love.graphics.setColor(100,100,100)
		love.graphics.rectangle('fill',0,0,width,height)
	end
end

function Landed:purchase()
	if #Player.items > 5 then
		print('purchase')
	end
end

return Landed
