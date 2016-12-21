Container = require('container.container')
Planet = require('planet')
Asteroids = require('asteroids')
Items = require('items')
Player = require('player')
StarField = require('star_field')
local View = Container.new(0,0)
View.Landed = require('views.landed')

function View:_draw(width, height, debug, debugInfo)
	StarField:draw(debug, width, height)
	love.graphics.push()
	love.graphics.translate(width/2, height/2)
	Planet:draw(debug)
	Player:draw(debug)
	Asteroids:draw(debug)
	Items:draw(debug)
	love.graphics.pop()
	View.Landed.x = width * 0.1
	View.Landed.y = height * 0.1
	View.Landed:draw(width * 0.8, height * 0.8, debug)
	if debug then
		love.graphics.setColor(255,255,255)
		debugInfo["FPS"] = love.timer.getFPS()
		local count = 1
		for key, value in pairs(debugInfo) do
			love.graphics.print(key .. ": " .. value, 10, count*20)
			count = count + 1
		end
	end
end

return View
