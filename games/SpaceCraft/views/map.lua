Container = require('container.container')
Base = require('base')
Asteroids = require('asteroids')
Items = require('items')
Player = require('player')
local Map = Container.new(0,0)

function Map:_draw(width, height)
	love.graphics.translate(width/2, height/2)
	-- local distance = math.sqrt(Base.x*Base.x + Base.y*Base.y)
	-- local smallest = math.min(width/2, height/2)
	-- local scale = math.min(smallest/distance, 0.2)
	-- local scale = math.min(1/math.sqrt(distance), 0.2)
	-- local scale = 1/math.max(math.log(distance*distance), 1)
	-- local scale = 100/math.max(distance - 100, 100) * 0.1
	love.graphics.scale(0.02)
	Base:draw(false, 100)
	-- if scale > 0.01 then
	Asteroids:draw(false, 100)
	Items:draw(false, 100)
	-- end
	Player:draw(false, 100)
end

return Map
