local names = require('contents.names')
local clock = require('clock')
local queue = require('queue')
local util = require('util')

local resort = require('resort')
local customer = require('customer')
local multiplyer = 1

function love.load()
	queue:enqueue(boarding_earth, 0)
	resort:calculateExpenses()
end


local boat = {
	people = {},
	location = "INIT"
}

local id = 0
function boarding_earth()
	boat.location = "earth"
	-- need to do some fancy math to figure out how many people will book
	-- a stay at the resort
	local count = resort:calculateBookings()
	print(count)
 	while count > 0 do
		local person = customer.new()
		boat.people[person.id] = person
		count = count - 1
	end
	print('boarding (earth)')
	queue:enqueue(leaving_earth, 10)
end

function leaving_earth()
	boat.location = "travelling"
	print('leaving (earth)')
	queue:enqueue(arrived_resort, 10)
end

function arrived_resort()
	boat.location = "resort"
	for id, person in pairs(boat.people) do
		resort:checkIn(person)
	end
	boat.people = {}
	print('arrived (resort)')
	queue:enqueue(boarding_resort, 30)
end

function boarding_resort()
	for id, person in pairs(resort.people_leaving) do
		boat.people[id] = person
		resort.population = resort.population - 1
	end
	resort.people_leaving = {}
	print('boarding (resort)')
	queue:enqueue(leaving_resort, 10)
end

function leaving_resort()
	boat.location = "travelling"
	print('leaving (resort)')
	queue:enqueue(arrived_earth, 10)
end

function arrived_earth()
	boat.location = "earth"
	boat.people = {}
	print('arrived (earth)')
	queue:enqueue(boarding_earth, 10)
end

function love.update(dt)
	dt = dt * multiplyer
	clock:update(dt)
	queue:run()
	resort:update(dt)
end

function love.keypressed(key)
	if key == 'p' then
		multiplyer = 0
	elseif key == '[' then
		multiplyer = 1
	elseif key == ']' then
		multiplyer = 60
	elseif key == '\\' then
		multiplyer = 60*60
	end
end

function love.draw()
	local count = 0
	local print = function(string)
		love.graphics.print(string, 0, count*20)
		count = count + 1
	end
	print("$" .. resort.money)
	print(clock:date())
	print(resort.name)
	print(resort.expenses)
	print(resort.population)
	print(resort.reputation)
	print(#boat.people)
	print(boat.location)
	local count = 0
	for _, person in pairs(resort.people) do
		if count > 10 then
			return
		end
		count = count + 1
		print(person.name)
		print(" " .. person.activities[person.activity].name)
		print(" " .. person.satisfaction)
	end
end
