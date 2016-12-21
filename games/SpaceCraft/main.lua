local Asteroids = require("asteroids")
local Player = require("player")
local Items = require("items")
local StarField = require("star_field")
local Planet = require("planet")

local Screen = require("views.screen")

local debug = false
local fullscreen = false
local debugInfo = {}

local paused = false
function love.load()
	for i=0,100 do
		Asteroids:newAsteroid()
	end
	StarField:init(20, 1000, 1000)
end

function love.update(dt)
	if paused then
		return
	end
	local rotate = 0
	if love.keyboard.isDown('left') then
		rotate = rotate - dt
	end
	if love.keyboard.isDown('right') then
		rotate = rotate + dt
	end
	if love.keyboard.isDown('down') then
		-- rotate to opposite the direction of thrust
	end

	Player:rotate(rotate)

	local dx, dy = Player:update(dt, love.keyboard.isDown('up'))
	debugInfo.dx = dx
	debugInfo.dy = dy
	StarField:update(dx, dy)
	Planet:update(dx, dy)
	Items:update(dt, dx, dy)
	Asteroids:update(dt, dx, dy)

	Player:pickup(Items)
	Player:check(dt, Asteroids, Enemies, Items)
	Player:debug(debugInfo)
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	elseif key == 'f' then
		fullscreen = not fullscreen
		love.window.setFullscreen(fullscreen, "desktop")
	elseif key == 'p' and not Planet.landed then
		paused = not paused
		return
	elseif key == 'escape' and Planet.landed then
		paused = false
		Planet.landed = false
		for i=0,100 do
			Asteroids:newAsteroid()
		end
	end

	if paused then
		if Planet.landed then
			if key == 'g' then
				Screen.View.Landed:purchase()
			end
		end

	else
		if key == 'space' then
			Player:fire()
		elseif key == 'l' then
			local dx = Planet.x - Player.x
			local dy = Planet.y - Player.y
			local distance = math.sqrt(dx * dx + dy * dy)
			if distance < 500 and math.sqrt(Player.dx * Player.dx + Player.dy * Player.dy) < 0.5 then
				paused = true
				Planet.landed = true
				Planet.x = 0
				Planet.y = 0
				Player.dx = 0
				Player.dy = 0
				Asteroids:clear()
				Items:clear()
			end
			--land on the planet if it is close enough
		elseif key == "tab" then
			Map:selectNext()
			--select next thing
		end
	end
end

function love.draw()
	Screen:draw(love.graphics.getWidth(), love.graphics.getHeight(), debug, debugInfo)
end
