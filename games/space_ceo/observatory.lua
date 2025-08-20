local Queues = require("queue")
local Opportunity = require("opportunity")
local observatory_templates = require("config/observatory")

local Console = require("console")

local Observatory = {}

function Observatory.new(name, system)
	local template = observatory_templates[name]
	if template == nil then
		print("missing observatory template", name)
		panic()
	end
	local obs = {
		template = template,
		accumulated = 0
	}
	Observatory.system = system
	Queues.push("observatories", obs)
end

function Observatory.update(delta)
	Queues.walk("observatories", function(obs)
		obs.accumulated = obs.accumulated + delta * obs.template.speed
		if obs.accumulated < obs.template.needed then
			return
		end
		Opportunity.new(Observatory.system)
		obs.accumulated = obs.accumulated - obs.template.needed
	end)
end

return Observatory 