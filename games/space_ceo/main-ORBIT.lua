load_config = require("config")

local system = load_config("systems/sol.txt")
local center = {x=0,y=0}

function love.load() 
	for key, value in pairs(system) do
		value.x = 0
		value.y = 0
		value.image = love.graphics.newImage("images/"..key..".png")
		local width, height = value.image:getDimensions()
		value.quad = love.graphics.newQuad(0,0,width,height,width,height)
	end
	for key,value in pairs(system) do 
		scale = value.radius/(system.sol.radius*10) 
		value.scale = math.sqrt(math.sqrt(scale))
	end
	love.update(0)
end

local time = 0
local time_scale = 1
local paused = false
function love.update(dt)
	if love.keyboard.isDown("w") then
		center.y = center.y + dt*30
	elseif love.keyboard.isDown("s") then
		center.y = center.y - dt*30
	end
	if love.keyboard.isDown("d") then
		center.x = center.x - dt*30
	elseif love.keyboard.isDown("a") then
		center.x = center.x + dt*30
	end
	dt = dt/10
	if paused then
		dt = 0
	end
	time = time + dt*time_scale
	for name, info in pairs(system) do
		info.x, info.y = get_position(info.distance/1000, info.speed, time)
		if info.orbit_around ~= nil then
			info.x = info.x + system[info.orbit_around].x
			info.y = info.y + system[info.orbit_around].y
		end
	end
end

function get_position(radius, speed, hour)
	if speed == 0 then
		return 0,0
	end
	local circumference = (2 * math.pi * radius)
	local distance = speed * hour
	local rads = (distance / circumference) * 2 * math.pi
	local x = math.cos(rads) * radius
	local y = math.sin(rads) * radius
	return x,y
end


function love.keypressed(key)
	if key == "[" then
		time_scale = 1
	elseif key == "]" then
		time_scale = 10
	elseif key == "\\" then
		time_scale = 100
	elseif key == "p" then
		paused = not paused
	end
end

local zoom = 1
function love.wheelmoved(x, y)
	zoom = zoom + y/10
	time = time - x/100
end

function love.draw()
	love.graphics.print(time)
	love.graphics.print(zoom,0,15)
	love.graphics.print("x: "..center.x,0,30)
	love.graphics.print("y: "..center.y,0,45)
	love.graphics.scale(zoom)
	local width, height = love.graphics.getDimensions()
	love.graphics.translate(width/2 + center.x, height/2 + center.y)
	
	for name, info in pairs(system) do
		local width, height = info.quad:getTextureDimensions()
		print(name,info.x/100,info.y/100)
		love.graphics.draw(
			info.image,
			info.quad,
			info.x/100,
			info.y/100,
			0,
			info.scale,
			info.scale,
			width/2,
			height/2)
		love.graphics.print(name,info.x/100,info.y/100)
	end
end
