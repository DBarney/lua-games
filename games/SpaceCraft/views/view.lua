Container = require('container.container')
-- Base = require('base')
Base = require('base.base')
Asteroids = require('asteroids')
Items = require('items')
Player = require('player')
Dispatch = require('dispatch.dispatch')
StarField = require('star_field')
local View = Container.new(0,0)

function View:_draw(width, height, debug, debugInfo)
	StarField:draw(debug, width, height)
	love.graphics.push()
	love.graphics.translate(width/2, height/2)
	Base:draw(debug)
	Player:draw(debug)
	Asteroids:draw(debug)
	Items:draw(debug)
	Dispatch:draw(debug)
	love.graphics.pop()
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
