local menu = require("config/menu")
local opportunities = require("config/opportunities")
local building_templates = require("config/buildings")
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
	drones = {
		{speed = 1}
	},
	probes = {
		{speed = 1, distance = 0}
	},
	observatories = {
		{accumulated=0,needed=2,success=0.9}
	},
	locations = {},
}

function love.load() 
	
end

function any(t)
	if type(t) == "string" then
		local idx = love.math.random(1,t:len())
		return t:sub(idx,idx)
	else
		return t[love.math.random(1,#t)]
	end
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

local now = 0
local speed = 1
function love.update(dt)
	local delta = dt*speed
	now = now + delta

	for id, obs in pairs(info.observatories) do
		obs.accumulated = obs.accumulated + delta
		if obs.accumulated > obs.needed then
			obs.accumulated = obs.accumulated - obs.needed
			if love.math.random() <= obs.success then
				name = generate_name(2,4)
				info.queues.opportunities = {
					next = info.queues.opportunities,
					name = name,
					distance = 10,
					description = string.format("%s %s, %s",
						string.format(any(opportunities.description),name),
						any(opportunities.ending),
						any(opportunities.extra))
				}
				info.queues.opportunities.description = info.queues.opportunities.description:gsub("$NAME",name)
			end
		end
	end
	
	for id, drone in pairs(info.drones) do
		assign_task(drone)
		run_task(delta, drone)
	end

	for id, probe in pairs(info.probes) do
		move(delta, probe)
	end
	
	for id, building in pairs(info.buildings) do
		building.tmp = {}
	end
	for id, building in pairs(info.buildings) do
		run_consumption(delta, building)
	end
	for id, building in pairs(info.buildings) do
		run_production(delta, building)
	end
end

function move(delta, probe)
	if probe.opportunity == nil then
		return
	end
	probe.distance = probe.distance + delta*probe.speed
	if probe.distance >= probe.opportunity.distance then
		print("probe got to", probe.opportunity.name)
		probe.opportunity = nil
		probe.distance = 0
	end
end

function assign_task(drone)
	if drone.job ~= nil then
		return
	end

	local job = info.queues.drone
	if job == nil then
		return
	end
	info.queues.drone = job.next
	job.next = nil
	drone.job = job
end

function run_task(delta, drone)
	local job = drone.job
	if job == nil then
		return
	end
	local passed = true
	for name, amount in pairs(drone.job.template.initial) do
		local used = job.used[name]
		if used == nil then
			used = 0
		end
		local needed = math.min(delta * drone.speed, amount - used)
		if needed < info.levels[name] then
			job.used[name] = used + needed
			info.levels[name] = info.levels[name] - needed
		end
		if job.used[name] ~= amount then
			passed = false
		end
	end
	if passed then
		drone.job = nil
		info.buildings[#info.buildings + 1] = {
			template = job.template,
			construction_date = now,
		}
	end
end

function run_production(delta, building)
	if building.template.produces == nil then
		return
	end
	for name, amount in pairs(building.template.produces) do
		if not building.tmp.can_produce then
			return
		end
		info.levels[name] = math.min(info.levels[name] + amount * delta, info.storage[name])
	end
end

function run_consumption(delta, building)
	building.tmp.can_produce = true
	if building.template.consumes == nil then
		return
	end
	for name, amount in pairs(building.template.consumes) do
		if info.levels[name] < amount*delta then
			building.tmp.can_produce = false
			return
		end
		info.levels[name] = math.max(info.levels[name] - amount * delta, 0)
	end
end

function process_oportunity()
	print("grabbing opportunity")
	local opportunity = info.queues.opportunities
	if opportunity == nil then
		print("none available")
		return
	end
	print("grabbed", opportunity.name)
	if info.probes[1].opportunity == nil then
		info.probes[1].opportunity = opportunity
		info.queues.opportunities = opportunity.next
	end
end

local selected = nil
function love.keypressed(key)
	if key == "p" then
		speed = 0
	elseif key == "[" then
		speed = 1
	elseif  key == "]" then
		speed = 2
	elseif key == "\\" then
		speed = 5
	elseif key == "1" then
		process_oportunity()
	end
	if selected == nil then
		selected = menu[key]
	else
		selected = selected[key]
		if type(selected) == "string" then
			--build(selected)
			local template = building_templates[selected]
			if template == nil then
				print("missing template for", selected)
				return
			end
			info.queues.drone = {
				next = info.queues.drone,
				template = template,
				used = {}
			}
			selected = nil
		end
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

function love.draw()
	love.graphics.print(string.format("now: %.1f", now))
	draw_bar(100,5,150,15, "metal", info.levels.metal, info.storage.metal)
	draw_bar(275,5,150,15, "energy", info.levels.energy, info.storage.energy)
	local width, height = love.graphics.getDimensions()
	love.graphics.setColor({1,1,1})
	for id, drone in pairs(info.drones) do
		if drone.job == nil then
			love.graphics.setColor({1,0,0})
		else
			love.graphics.setColor({0,1,0})
		end
		love.graphics.circle("fill", width - 10, 15 * id, 5)
	end

	local oportunity = info.queues.opportunities
	local idx = 1

	while oportunity ~= nil do
		love.graphics.print(oportunity.description,10,15*idx)
		idx = idx + 1
		oportunity = oportunity.next
	end

	love.graphics.setColor({1,1,1})
	if selected == nil then
		love.graphics.print("press b to build", width/2, height/2)
		return
	end

	local row = 1
	for k, v in pairs(selected) do
		love.graphics.print(k..": "..v,10,10 + row*15)
		row = row + 1
	end

end

function check_requirements(template)
	for key, value in pairs(template.initial) do
		if info.levels[key] == nil then
			print("missing resources", key)
			return false
		end
		print(value, info.levels[key], value > info.levels[key])
		if value > info.levels[key] then
			return false
		end
	end
	return true
end
