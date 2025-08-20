local Queues = require("queue")
local probe_templates = require("config/probes")
local Locations = require("location")

local Console = require("console")

local Probe = {}

function Probe.new(name, opportunity, x, y)
	local template = probe_templates[name]
	if template == nil then
		print("missing probe template", name)
	end



	Queues.push("probes_accel",{
		x = x,
		y = y,
		accumulated = 0,
		fuel = 10,
		half = 5,
		speed = 0,
		opportunity = opportunity,
		template = template
	})
end

function Probe.update(delta)
	Queues.walk("probes_accel", function(probe,_,rm)
		local delta_x = probe.opportunity.x - probe.x
		local delta_y = probe.opportunity.y - probe.y
		local distance = math.sqrt(math.pow(delta_x,2)+math.pow(delta_y,2))
		local used_fuel = math.min(probe.fuel - probe.half, probe.template.fuel.use * delta)
		if used_fuel == 0 then
			rm()
			Console.log("probe finished inital burn")
			Queues.push("probes_coast", probe)
			return
		end
		probe.fuel = probe.fuel - used_fuel
		probe.speed = probe.speed + (used_fuel * probe.template.fuel.thrust)
		local speed = math.min(delta * probe.speed, distance)
		local move_x = (speed/distance) * delta_x
		local move_y = (speed/distance) * delta_y
		probe.x = probe.x + move_x
		probe.y = probe.y + move_y
	end)
	Queues.walk("probes_coast", function(probe,_,rm)
		local delta_x = probe.opportunity.x - probe.x
		local delta_y = probe.opportunity.y - probe.y
		local distance = math.sqrt(math.pow(delta_x,2)+math.pow(delta_y,2))
		local speed = math.min(delta * probe.speed, distance)
		local move_x = (speed/distance) * delta_x
		local move_y = (speed/distance) * delta_y
		probe.x = probe.x + move_x
		probe.y = probe.y + move_y
	end)
	Queues.walk("probes_decel", function(probe,_,rm)
		if probe.x ~= probe.opportunity.x or probe.y ~= probe.opportunity.y then
			return
		end
		rm()
				
		Queues.push("probes_busy", probe)
	end)
	Queues.walk("probes_busy",function(probe,_,rm)
		probe.accumulated = probe.accumulated + probe.template.speed.discover * delta
		if probe.accumulated <= probe.opportunity.required then
			return
		end
		rm()
		-- now we need to figure out what sort of discovery this was
		Locations.new(probe.opportunity.name, probe.opportunity.x, probe.opportunity.y)
	end)
end

function Probe.draw()
	Queues.walk("probes_accel", function(probe)
		love.graphics.setColor({1,0,1})
		love.graphics.points(probe.x, probe.y)
		love.graphics.setColor({1,0,0})
		love.graphics.print("x", probe.opportunity.x, probe.opportunity.y)
	end)
	Queues.walk("probes_coast", function(probe)
		love.graphics.setColor({0,1,1})
		love.graphics.points(probe.x, probe.y)
		love.graphics.setColor({1,0,0})
		love.graphics.print("x", probe.opportunity.x, probe.opportunity.y)
	end)
	Queues.walk("probes_decel", function(probe)
		love.graphics.setColor({1,0,1})
		love.graphics.points(probe.x, probe.y)
		love.graphics.setColor({1,0,0})
		love.graphics.print("x", probe.opportunity.x, probe.opportunity.y)
	end)
	Queues.walk("probes_busy", function(probe)
		love.graphics.setColor({0,1,1})
		love.graphics.print("x", probe.opportunity.x, probe.opportunity.y)
	end)
end

return Probe