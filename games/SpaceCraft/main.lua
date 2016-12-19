local Asteroids = require("asteroids")
local Player = require("player")
local Items = require("items")
local Enemies = require("enemies")
local StarField = require("star_field")
local Shop = require("shop")
local Planet = require("planet")
local Map = require("map")
local HUD = require("hud")

local debug = true
local enableMap = true
local debugInfo = {}

local paused = false
function love.load()
	for i=0,4 do
		Asteroids:newAsteroid()
	end
	StarField:init(20)
	Shop:init(Player)
	Map:init(Planet, Asteroids, Player)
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
	end
	if key == 'p' then
		paused = not paused
		return
	end

	if paused then

	else
		if key == 'space' then
			Player:fire()
		end
	end
end

function love.draw()

	local width = love.graphics.getWidth()
	local height = love.graphics.getHeight()
	love.graphics.push()
	love.graphics.translate(width/2, height/2)
	StarField:draw()
	Planet:draw()
	Asteroids:draw(debug)
	Items:draw(debug)
	Player:draw(debug)
	love.graphics.pop()
	HUD:draw(width, height, Player, Map)

	if paused then
		love.graphics.setColor(255,255,255)
		love.graphics.print("PAUSED", 100, 100)
	end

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
