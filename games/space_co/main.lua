local FEL = require('FEL')

-- the global time that has elapsed.
local time = 0
-- how quickly time passes
local speed = 1

-- money that the player has.
local money = 100

-- rocket status
local rockets = FEL:new()

local Graph = {}
local Graph_mt = {__index = Graph}

function Graph:new()
	local g = {}
	setmetatable(g, Graph_mt)
	return g
end

local colors = {
	{1,1,1},
	{1,0,0},
	{0,1,0},
	{0,0,1}
}
function Graph:push(name, x, y)
	local elem = self[name]
	if elem == nil then
		elem = {0,0, rgb = colors[1]}
		self[name] = elem
		table.remove(colors,1)
		table.insert(colors,elem.rgb)
	end
	table.insert(elem, x*10)
	table.insert(elem, y*10)
	--elem.min = math.min(elem.min, y)
	--elem.max = math.max(elem.max, y)
	-- cap the number of elements
	if #elem > 1000 then
		table.remove(elem, 1)
		table.remove(elem, 1)
	end
end

function Graph:draw(x, y, width, height)
	love.graphics.translate(x, y)
	love.graphics.setColor(0.5, 0.5, 0.5)
	love.graphics.rectangle("fill", 0, 0, width, height)
	local label = 0
	for key, points in pairs(self) do
		-- move the graph to render from the right side
		local last = points[#points-1]
		love.graphics.push()
		
		love.graphics.setColor(points.rgb)
		love.graphics.print(key, width + 5, label * 15)
		label = label + 1
		
		love.graphics.translate(width - last, height)
		love.graphics.scale(1,-2)
		love.graphics.line(unpack(points))
		love.graphics.pop()
	end
end

local info = Graph:new()

function love.load()

end

function love.mousepressed(x, y, button, _, presses)

end

function love.mousereleased(x, y, button, _, presses)

end

local economies = {
	earth = {
		gold = {
			demand = 200,
			supply = 100
		},
		copper = {
			demand = 4000,
			supply = 3500,
		}
	}
}

local storage = {
	gold = 0,
	copper = 0
}

function love.update(dt)
	dt = speed * dt
	time = time + dt
	rockets:get(time, function(t, f, args)
		f(unpack(args))
	end)

	-- now to calculate how much was sold, and what is the current
	-- price

	for loc, e in pairs(economies) do
		for name, resource in pairs(e) do
			local supply = resource.supply + storage[name]

			-- TODO: calculate an actual resource demand supply graph
			-- this is just a POC
			local ratio = resource.demand / supply

			-- calculate how much will be sold
			local amount = math.min(1, ratio)

			-- take into account our current supply
			amount = math.min(storage[name], dt) * amount
			money = money + amount * ratio
			storage[name] = storage[name] - amount

			info:push(loc .. "." .. name .. ".price", time, ratio)
			info:push(loc .. "." .. name .. ".profit", time, amount * ratio / dt)
		end
	end
end

local rocket = {}

function rocket:build()
	if money < 75 then
		print("unable to build rocket, not enough money")
		return
	end
	money = money - 75
	print("building a rocket")
	rockets:add(time + 1, self.test, self)
end

function rocket:test()
	print("testing a rocket")
	rockets:add(time + 1, self.launch, self)
end

function rocket:launch()
	print("launching a rocket")
	rockets:add(time + 1, self.travel, self)
end

function rocket:travel()
	print("rocket is traveling")
	rockets:add(time + 1, self.work, self)
end

function rocket:work()
	print("rocket is working")
	rockets:add(time + 1, self.home, self)
end

function rocket:home()
	print("rocket is heading home")
	rockets:add(time + 1, self.land, self)
end

function rocket:land()
	print("rocket has landed, unloading goods")
	generate_metal("gold", 2)
	generate_metal("copper", 4)
end

function generate_metal(name, amount)
	storage[name] = storage[name] + amount
end

function love.keypressed(key)
	if key == "1" then
		rocket:build()
	elseif key == "2" then
	elseif key == "q" then
		generate_metal("gold",10)
	elseif key == "w" then
		generate_metal("copper",10)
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


function love.wheelmoved(x, y)

end

function love.draw()
	love.graphics.print(string.format("time: %.1f",time),0,0)
	love.graphics.print(string.format("speed: %.1f",speed),0,15)
	love.graphics.print(string.format("money: %.1f",money),0,30)

	local i = 0
	for loc, e in pairs(economies) do
		love.graphics.print(loc, 0, 45 + i *15)
		i = i + 1
		for name, resource in pairs(e) do
		 	local s = string.format("storage: %.1f supply: %.1f demand: %.1f",storage[name],resource.supply,resource.demand)
			love.graphics.print(s, 0, 45 + i *15)
			i = i + 1
		end
	end

	love.graphics.setColor(1,1,1)
	info:draw(0, 200, 100, 100)
end
