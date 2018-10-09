local SUIT = require('SUIT')

local menu = SUIT.new()
function love.load()

end

local system = {
	locations = {
		{name = "Mercury"},
		{name = "Venus"},
		{name = "Earth",
			hasBuildable = {"surface","orbit"},
			locations = {
				{name = "Moon"}
			}
		},
		{name = "Mars"},
		{name = "Asteriod Belt",
			locations = {
				{name = "Ceres"},
				{name = "Vesta"},
				{name = "Pallas"}
			}
		},
		{name = "Jupiter",
			locations = {
				{name = "Eruopa"},
				{name = "Callisto"},
				{name = "Ganymede"},
				{name = "Io"},
			}
		},
		{name = "Saturn",
			locations = {
				{name = "Titan"},
				{name = "Enceladus"},
				{name = "Dione"},
			}
		},
		{name = "Uranus"},
		{name = "Neptune"},
		{name = "Pluto",
			locations = {
				{name = "Charon"},
			}
		}
	}
}

local current = system
local prev = nil

function love.update(dt)
	-- layout navigation
	menu.layout:reset(15,15)
	if prev ~= nil and menu:Button("<- back", menu.layout:row(100,50)).hit then
		current = prev
		prev = prev.prev
		return
	end
	if current.locations ~= nil then
		for i, next in pairs(current.locations) do
			if menu:Button(next.name, menu.layout:row(100,50)).hit then
				prev = current
				current = next
				current.prev = prev
			end
		end
	end
	-- layout buildings
	if current.hasBuildable and #current.hasBuildable > 0 then
		local nextCol = menu.layout:nextCol(100,50)
		menu.layout:reset(nextCol,15)
		if menu:Button("build +", menu.layout:row(100,50)).hit then
			print("add a building")
		end
	end
end

function love.keypressed(key) end

function love.draw()
	menu:draw()
end
