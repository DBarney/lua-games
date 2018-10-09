local colors = require('misc.colors')
local tools = require('content.tool')
local office_owner = require('content.office')
local people = require('content.people')
local buildings = {
	inside = {},
	outside = {},
}
local vacant = {}
local individuals = {}
local arrive = {}
local leave = {}
local away = {}
local here = {}

local money = 200000
local population = 0

local tick = 0
local time = 0
local selectedTool = "office"
local seasons = {
	"spring",
	"summer",
	"fall",
	"winter"
}
local paused = false
local test = false

local buttons = {
	{
		x = 0,
		y = 0,
		name = "office"
	},
	{
		x = 1,
		y = 0,
		name = "apartment"
	},
	{
		x = 1,
		y = 1,
		name = "lobby"
	}
}

function love.load()
	print(tools,#tools)
	for name, tool in pairs(tools) do
		print(name,tool)
	end
end

function love.mousereleased(x, y, button)
	if x < 100 and y < 350 and y > 50 then
		print(x,y)
		x = math.floor(x/50)
		y = math.floor((y-50)/50)
		print(x,y)
		for _, button in pairs(buttons) do
			if button.x == x and button.y == y then
				selectedTool = button.name
				break
			end
		end
	else
		local tool = tools[selectedTool]
		if money < tool.cost then
			return
		end
		local tool = tools[selectedTool]
		local x = math.floor((x - tool.size[1]/2*5) / 5)
		local y = math.floor((y) / 20)
		local row = buildings.inside[y]
		if row == nil then
			row = {}
			buildings.inside[y] = row
		end
		-- is the floor below filled in over the range?
		local rowCheck
		if y+1 == 20 then
			if selectedTool ~= "lobby" then
				return
			end
		elseif y+1 > 20 then
			rowCheck = buildings.inside[y-1] or {}
		else
			rowCheck = buildings.inside[y+1] or {}
		end
		local passedCount = 0
		if rowCheck ~= nil then
			for bx,building in pairs(rowCheck) do
				if (x >= bx and x <= building.size[1] + bx) then
					passedCount = passedCount + 1
				end
				if (x + tool.size[1] >= bx and x + tool.size[1] <= building.size[1] + bx) then
					passedCount = passedCount + 1
				end
			end
			if passedCount < 2 then
				return
			end
		end
		-- don't build a building overlaping another one
		for bx,building in pairs(row) do
			if
				(x > bx and x < building.size[1] + bx)
					or
				(x + tool.size[1] > bx and x + tool.size[1] < building.size[1] + bx)
			then
				return
			end
		end
		row[x] = {
			rent = tool.rent,
			downpayment = tool.downpayment,
			color = tool.color,
			size = tool.size,
			floor = y,
			x = x
		}
		if tool.needs_owners then
			row[x].vacant = true
			vacant[#vacant + 1] = row[x]
		else
			row[x].vacant = false
		end
		money = money - tool.cost
	end
end

function love.update(dt)
	if paused then
		return
	end
	step = not step
	local hour = math.floor(time / 60) % 24
	if hour < 6 then
		dt = dt * 5 * (6 - hour)
	elseif hour > 18 then
		dt = dt * 5 * (hour - 18)
	end
	time = time + dt*4
	local newHour = math.floor(time / 60) % 24
	if hour >= 6 and hour <= 18 then
		for i, building in pairs(vacant) do
			-- do some fancy maths here
			if love.math.random() > .99 then
				local owner = office_owner.daniel
				building.vacant = false
				building.owners = owner
				money = money + building.downpayment
				vacant[i] = nil
				local people = math.floor(love.math.random() * owner.people) + 1
				population = population + people
				for i =1, people do
					individuals[#individuals + 1] = {
						floor = 20,
						offset = love.math.random() + 0.5,
						building = building
					}
					away[#away + 1] = #individuals
				end
			end
		end
	end
	if newHour ~= hour then
		-- process office builling
		if newHour == 0 then
			for _, row in pairs(buildings) do
				for _, building in pairs(row) do
					if not building.vacant then
						money = money + (building.rent or 0)
					end
				end
			end
		end
	end

	for i=0,100 do
		if hour >= 6 and not test then
			local id = away[#away]
			away[#away] = nil
			if id ~= nil then
				arrive[#arrive + 1] = id
			end
		else
			local id = here[#here]
			here[#here] = nil
			if id ~= nil then
				leave[#leave + 1] = id
			end
		end
	end

	for i, id in pairs(arrive) do
		local person = individuals[id]
		if person ~= nil then
			person.floor = math.max(person.floor - 5 * dt * person.offset, person.building.floor)
			if person.floor == person.building.floor then
				arrive[i] = nil
				here[#here + 1] = i
			end
		else
			arrive[i] = nil
		end
	end
	for i, id in pairs(leave) do
		local person = individuals[id]
		person.floor = math.min(person.floor + 5 * dt * person.offset, 20)
		if person.floor == 20 then
			leave[i] = nil
			away[#away + 1] = i
		end
	end
end

function love.keypressed(key)
	if key == 'p' then
		paused = not paused
	end
	if key == 't' then
		test = not test
	end
end

function love.draw()
	love.graphics.setColor(100, 200, 255)
	love.graphics.rectangle('fill', 0, 0, love.graphics.getWidth(), 400)
	love.graphics.setColor(150, 200, 0)
	love.graphics.rectangle('fill', 0, 400, love.graphics.getWidth(), love.graphics.getHeight() - 400)

	local x, y = love.mouse.getPosition()

	local tool = tools[selectedTool]
	if tool ~= nil then

		y = math.floor((y) / 20)
		x = math.floor((x - tool.size[1]/2*5) / 5)

		love.graphics.setColor(200,255,255)
		love.graphics.rectangle('line',x*5, y*20, tool.size[1] * 5, tool.size[2] * 20)
	end

	love.graphics.setColor(100, 100, 100)
	love.graphics.rectangle('fill', 0, 0, 100, 350)

	for _, button in pairs(buttons) do
		love.graphics.setColor(255, 255, 255)
		love.graphics.rectangle('line', button.x * 50, 50 + button.y * 50, 50, 50)
		love.graphics.print(button.name:sub(1,1), button.x * 50 + 20, 70 + button.y * 50)
		if selectedTool == button.name then
			love.graphics.setColor(0, 255, 0)
			love.graphics.circle('line', button.x * 50 + 25, button.y * 50 + 75, 25)
		end
	end

	love.graphics.setColor(255, 255, 255)
	local minute = time % 60
	local hour = (time / 60) % 12
	local day = math.floor((time / 60) / 24) % 10
	local season = seasons[math.floor(((time / 60) / 24) / 4) % 4 + 1]
	love.graphics.print("$" ..money,32,0)
	love.graphics.print(season .. " day: ".. day,32,15)
	love.graphics.print("pop: ".. #here,32,30)
	love.graphics.push()
	love.graphics.translate(16, 16)
	love.graphics.circle('fill', 0, 0, 15)
	love.graphics.setColor(0,0,0)
	love.graphics.push()
	love.graphics.rotate(2*math.pi / 60 * minute)
	love.graphics.line(0,0,0,-13)
	love.graphics.pop()
	love.graphics.push()
	love.graphics.rotate(2*math.pi / 12 * hour)
	love.graphics.line(0,0,0,-8)
	love.graphics.pop()
	love.graphics.pop()
	for y, row in pairs(buildings.inside) do
		for x, building in pairs(row) do
			love.graphics.setColor(building.color)
			love.graphics.rectangle('line',x*5, y*20, building.size[1] * 5, building.size[2] * 20)
			if building.vacant then
				love.graphics.setColor(colors.red)
			else
				love.graphics.setColor(colors.green)
			end
			love.graphics.circle('fill',x*5+4, y*20+4, 2)
		end
	end

local count = 0
love.graphics.setColor(colors.blue)
	for _, id in pairs(leave) do
		local person = individuals[id]
		love.graphics.circle('fill', person.building.x*5, person.floor * 20, 4)
		-- love.graphics.print(math.floor(person.floor),love.graphics.getWidth()-50, count * 15)
		count = count + 1
	end
	for _, id in pairs(arrive) do
		local person = individuals[id]
		love.graphics.circle('fill', person.building.x*5, person.floor * 20, 4)
		-- love.graphics.print(math.floor(person.floor),love.graphics.getWidth()-50, count * 15)
		count = count + 1
	end
end
