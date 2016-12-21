Container = require('container.container')
Player = require('player')
local Health = Container.new(0,0)

function Health:_draw(width, height)
	love.graphics.setColor(255,255,255)
	love.graphics.rectangle('fill',0,0,width,height)
	love.graphics.setColor(0,0,0)
	love.graphics.print("sheilds:",0,0)
	love.graphics.print("armor:  ",0,12)
	love.graphics.print("fuel:   ",0,24)
	love.graphics.setColor(255,0,0)
	love.graphics.rectangle('fill', 60, 1, (width - 61) * Player:shield(), 11)
	love.graphics.setColor(0,255,0)
	love.graphics.rectangle('fill', 60, 14, (width - 61) * Player:armor(), 11)
	love.graphics.setColor(0,0,255)
	love.graphics.rectangle('fill', 60, 26, (width - 61) * Player:fuel(), 11)
end

return Health
