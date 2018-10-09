local names = require('contents.names')
local resort = require('resort')
local util = require('util')
local queue = require('queue')

local customer = {
	id = 0
}

function customer.new()
	local length_of_stay = love.math.random(7)
	local activities = {
		{
			name = "unpack",
			cost = 0
		}
	}
	for i=2,length_of_stay * 24 do
		if i % 24 < 8 then
			activities[i] = {
				cost = 0,
				name = "sleeping"
			}
		else
			activities[i] = util.any(resort.activities)
		end
	end

	return {
		name = util.any(names.first) .. " " .. util.any(names.last),
		satisfaction = 20,
		influence = 0.5,
		stay_length = length_of_stay,
		activities = activities,
		id = customer.nextID()
	}
end

function customer.nextID()
	local id = customer.id
	customer.id = customer.id + 1
	return id
end

return customer
