local menu = require("config/menu")
local opportunities = require("config/opportunities")
local building_templates = require("config/buildings")

local Global = require("global")
local Queues = require("queue")
local Console = require("console")
local Map = require("map")
local Drones = require("drone")
local Probes = require("probe")
local Observatories = require("observatory")
local Opportunities = require("opportunity")

local Locations = require("location")
local Objects = require("object")

local info = {
	buildings = {
		{template = building_templates["station"]}
	},
	cash = 10000,
	loan = 10000,
	storage = {
		metal = 1000,
		energy = 1000
	},
	levels = {
		metal = 100,
		energy = 100		
	},
	queues = {},
	probes = {
		{speed = 1, distance = 0}
	},
	locations = {},
}

function love.load()
	Observatories.new("basic", Objects)
	objects = {"sol","mercury","venus","earth","mars","jupiter","saturn","uranus","neptune","pluto","moon"}
	for _, obj in pairs(objects) do
		Objects.new(obj)
	end
end

function love.mousepressed(x, y, button, _, presses)

end

function love.mousereleased(x, y, button, _, presses)
	if presses == 1 or presses == 2 then
		-- the map doesn't display on the top 20 pixels
		Map.clicked(x, y - 20, button, presses == 2)
	end
end

local speed = 1
function love.update(dt)
	local dx, dy = 0 ,0
	if love.keyboard.isDown("w") then
		dy = dt*60
	elseif love.keyboard.isDown("s") then
		dy = -dt*60
	end
	if love.keyboard.isDown("a") then
		dx = dt*60
	elseif love.keyboard.isDown("d") then
		dx = -dt*60
	end
	Map.translate(dx*3,dy*3)
	
	local delta = dt*speed

	
	Global.add_delta(delta)
	Map.update(delta)
	Observatories.update(delta)
	Drones.update(delta)
	Probes.update(delta)
	Locations.update(delta)
	Objects.update(delta)
end

local selected = nil
function love.keypressed(key)
	if key == "escape" then
		Objects.deselect()
	elseif key == "p" then
		speed = 0
	elseif key == "[" then
		speed = 1
	elseif  key == "]" then
		speed = 10
	elseif key == "\\" then
		speed = 100
	end
end

function draw_bar(x, y, width, height, name, count, max)
	local percent = count/max
	love.graphics.setColor({1-percent,percent,0})
	love.graphics.rectangle("fill", x, y, width*percent, height)
	love.graphics.setColor({1,1,1})
	love.graphics.rectangle("line", x, y, width, height)
	love.graphics.setColor({percent,1-percent,1})
	love.graphics.print(string.format("%s: %.1f/%.1f", name, count, max),x,y)
	
end

function love.wheelmoved(x, y)
	local mx,my = love.mouse.getPosition()
	local width, height = love.graphics.getDimensions()
	if my > height - 100 then
		Console.scroll(-y)
	else
		Map.scale(y/10)
	end
end

function love.draw()
	love.graphics.print(string.format("day: %.1f", Global.now() / 24))
	draw_bar(100,5,150,15, "metal", info.levels.metal, info.storage.metal)
	draw_bar(275,5,150,15, "energy", info.levels.energy, info.storage.energy)
	local width, height = love.graphics.getDimensions()
	Map.set_bounds(width, height - 120)
	Map.draw(0, 20)
	Console.draw(0, height-100, width, 100)
end
