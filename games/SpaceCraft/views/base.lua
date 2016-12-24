-- Base = require('base')
Base = require('base.base')
Dispatch = require('dispatch.dispatch')
Container = require('container.container')
local BaseView = Container.new(0,0)

function BaseView:_draw(width, height)
	love.graphics.print("energy:   ",0,0)
	love.graphics.setColor(255,0,0)
	love.graphics.rectangle('fill', 60, 1, (width - 61) * Base:level("energy"), 11)

	love.graphics.setColor(255,255,255)
	local count = 1
	for key, value in pairs(Base.current) do
		love.graphics.print(key .. ": " .. string.format("%.1f", value), 0, count*15)
		count = count + 1
	end
	love.graphics.print("jobs: " .. #Dispatch.jobs, 0, height - 45)
	love.graphics.print("idle: " .. #Dispatch.idle, 0, height - 30)
	love.graphics.print("busy: " .. #Dispatch.active, 0, height - 15)
end

return BaseView
