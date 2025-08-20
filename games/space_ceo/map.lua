local Drones = require("drone")
local Opportunities = require("opportunity")
local Probes = require("probe")
local Locations = require("location")
local Objects = require("object")

local Map = {
	x = 0,
	y = 0,
	s = 1,
	ds = 0,
	stars = {},
	objects = {}
}

function generate_stars(count)
	for i=0, count do
		Map.stars[i] = {math.random(), math.random()}
	end
end

generate_stars(150)

function Map.translate(x,y)
	Map.x = Map.x + x
	Map.y = Map.y + y
end

function Map.scale(scale)
	Map.ds = Map.ds + scale
end

function Map.update(delta)
	local amount = Map.ds/10
	Map.s = Map.s + amount
	Map.ds = Map.ds - amount 
end

function Map.clicked(x, y, button, double)
	x = (x - Map.x) / Map.s
	y = (y - Map.y - 20) / Map.s
	print(x,y)
	Objects.clicked(x, y, double)
end

function Map.set_bounds(width, height)
	Map.width = width
	Map.height = height
end

function Map.draw(x, y)
	love.graphics.translate(x, y)
	local width, height = Map.width, Map.height
	local canvas = love.graphics.newCanvas(width, height)
	love.graphics.print(string.format("scale: %.1fx", Map.s),0,height)
	love.graphics.setCanvas(canvas)
	love.graphics.push()
	love.graphics.setColor({0,1,0})
	for _, star in pairs(Map.stars) do
		love.graphics.points(star[1]*width,star[2]*height)
	end
	love.graphics.translate(Map.x,Map.y)
	love.graphics.scale(Map.s)
	for _, obj in pairs(Map.objects) do
		obj.draw()
	end
	
	Objects.draw(width/2,height/2,width,height)
	Drones.draw(0,0, width, height)
	Probes.draw(0,0, width, height)
	Locations.draw(0,0, width, height)

	love.graphics.setCanvas()
	love.graphics.pop()
	love.graphics.setColor({1,1,1,1})
	love.graphics.draw(canvas)
end


return Map