local Queues = require("queue")
local opportunity_templates = require("config/opportunities")

local Console = require("console")

local Opportunity = {}

function Opportunity.new(system)
	local object = system.new_inactive()
	local opportunity = {
		name = generate_name(2, 4),
		location = object,
		required = 10,
		description = string.format("%s %s, %s",
			any(opportunity_templates.description),
			any(opportunity_templates.ending),
			any(opportunity_templates.extra))
	}
	opportunity.description = opportunity.description:gsub("$NAME",opportunity.name)
	Console.log(opportunity.description)
	Queues.push("opportunities", opportunity)
end

function generate_name(f_count, s_count)
	local first = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	local second = "1234567890"
	local name = {}
	for i=0,f_count do
		name[#name + 1] = any(first)
	end
	name[f_count + 1] = "-"
 	for i=0,s_count do
 		name[#name + 1] = any(second)
 	end
 	return table.concat(name,"")
end

function any(t)
	if type(t) == "string" then
		local idx = love.math.random(1,t:len())
		return t:sub(idx,idx)
	else
		return t[love.math.random(1,#t)]
	end
end

return Opportunity