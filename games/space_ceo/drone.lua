local Queues = require("queue")
local drone_templates = require("config/drone")
local Drone = {}

function Drone.new(name, x, y)
	local template = drone_templates[name]
	if template == nil then
		print("missing drone", name)
		panic()
	end
	Queues.push("drone_idle",{
		x = x,
		y = y,
		work = 0,
		template = template
	})
end

-- Drones are reusable. as such they need to have enough fuel to move to the destination
-- and return. this includes fuel for slowing down.
-- TODO: this needs to take into account fuel, and acceleration.
function Drone.update(delta)
	--TODO: find the closest drone, not just the first available
	Queues.walk("drone_idle",function(drone, _, rm)
		job = Queues.pop("drone_ready_jobs", "lifo")
		if job == nil then return false end

		drone.job = job
		rm()
		Queues.push("drone_busy", drone)
	end)
	Queues.walk("drone_moving", function(drone, _, rm)
		local delta_x = drone.x - drone.job.x 
		local delta_y = drone.y - drone.job.y
		local distance = math.sqrt(math.pow(delta_x,2)+math.pow(delta_y,2))
		local speed = math.min(delta * drone.template.speed.move, distance)
		local move_x = (speed/distance) * delta_x
		local move_y = (speed/distance) * delta_y
		drone.x = drone.x + move_x
		drone.y = drone.y + move_y
		if drone.x ~= drone.job.x or drone.y ~= drone.job.y then
			return
		end
		rm()
		Queues.push("drone_working", drone)
	end)
	Queues.walk("drone_working", function(drone,_,rm)
		--TODO: ensure the delta is not doubly counted
		drone.work = drone.work + delta*drone.speed.work
		if drone.work < drone.job.duration then
			return
		end
		rm()
		drone.job.done()
		drone.work = 0
		drone.job = nil
		Queues.push("drone_idle", drone)
	end)
end

function Drone.draw()
	love.graphics.setColor({1,0,0})
	Queues.walk("drone_idle",function(drone)
		love.graphics.points(drone.x, drone.y)
	end)
	love.graphics.setColor({0,1,0})
	Queues.walk("drone_busy",function(drone)
		love.graphics.points(drone.x, drone.y)
	end)
	love.graphics.setColor({0,0,1})
	Queues.walk("drone_busy",function(drone)
		love.graphics.points(drone.x, drone.y)
	end)
end

return Drone
