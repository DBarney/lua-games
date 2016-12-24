local Asteroids = require("asteroids")
local Player = require("player")
local Items = require("items")
local StarField = require("star_field")
-- local Base = require("base")
local Base = require("base.base")
local Dispatch = require("dispatch.dispatch")

local Screen = require("views.screen")

local debug = true
local fullscreen = false
local debugInfo = {}

local paused = false
function love.load()
	for i=0,100 do
		Asteroids:newAsteroid()
	end
	StarField:init(20, 1000, 1000)
	-- Base:reCalculateUsage()
	Base:calculateFlow()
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
	Base:update(dt, dx, dy)
	Asteroids:update(dt, dx, dy)
	-- Dispatch:update(dt, dx, dy)

	-- Player:pickup(Items)
	if love.keyboard.isDown('f') then
		Player:mine(dt, Asteroids)
	end
	-- Player:check(dt, Asteroids, Enemies)
	Player:debug(debugInfo)
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	elseif key == '\\' then
		fullscreen = not fullscreen
		love.window.setFullscreen(fullscreen, "desktop")
	elseif key == 'p' then
		paused = not paused
		return
	elseif key == 's' then
		Player.dx = 0
		Player.dy = 0
	-- elseif key == 'd' then
	-- 	local dx = Player.x - Base.x
	-- 	local dy = Player.y - Base.y
	-- 	if math.sqrt(dx * dx + dy * dy) < 100 then
	-- 		for name,value in pairs(Player.cargo) do
	-- 			Base.cargo[name] = (Base.cargo[name] or 0) + value
	-- 		end
	-- 		Player.cargo = {}
	-- 	end
	-- elseif key == '1' then
	-- 	Dispatch:newJob("mine", {Asteroid = Asteroids:nearest(Player.x, Player.y), Base = Base})
	-- elseif key == '2' then
	-- 	Base:build("worker")
	-- elseif key == '3' then
	-- 	Base:build("solar panel")
	end
end

function love.draw()
	Screen:draw(love.graphics.getWidth(), love.graphics.getHeight(), debug, debugInfo)
end
