local cx, cy

local speed = 100
local map
function love.load()
		cx, cy = love.graphics.getWidth()/2, love.graphics.getHeight()/2
		map = require('map')(10)
end

function love.update(dt)
	local dx, dy = 0, 0
	if love.keyboard.isDown('a') then
		dx = dx - dt
	end
	if love.keyboard.isDown('d') then
		dx = dx + dt
	end
	if love.keyboard.isDown('w') then
		dy = dy - dt
	end
	if love.keyboard.isDown('s') then
		dy = dy + dt
	end
	dx = dx * speed
	dy = dy * speed
	if love.keyboard.isDown('lshift') then
		dx = dx * 2
		dy = dy * 2
	end
	map:translate(dx, dy)
end

function love.keypressed(key)
end

function love.mousepressed(x, y, button, istouch)
	local angle = math.atan2(-1 * (x - cx),1 * (y - cy)) + math.pi/2
	print("fire!", angle)
end

function love.draw()
	love.graphics.translate(cx, cy)
	love.graphics.push()
	map:draw()
	love.graphics.pop()
	love.graphics.setColor(255,255,255)
	love.graphics.circle('fill',0,0,15)
	local angle = math.atan2(-1 * (love.mouse.getX() - cx),1 * (love.mouse.getY() - cy)) + math.pi/2
	love.graphics.setColor(255,0,0)
	love.graphics.arc('line',0,0,70,angle-math.pi/4,angle+math.pi/4)
end
