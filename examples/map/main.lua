map = require("map")
tiles = require("tiles")

local debug = true

local currentMap = map:create()

function love.load()
	currentMap:init("basic", 32, 32, 100, 100, tiles.Colors)
end

function love.update(dt)
	local dx, dy = 0, 0
	if love.keyboard.isDown('left') then
		dx = dx - dt
	end
	if love.keyboard.isDown('right') then
		dx = dx + dt
	end
	if love.keyboard.isDown('up') then
		dy = dy - dt
	end
	if love.keyboard.isDown('down') then
		dy = dy + dt
	end

	currentMap:scroll(dx * 60, dy * 60)
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
end

function love.draw()
	currentMap:draw()
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
end
