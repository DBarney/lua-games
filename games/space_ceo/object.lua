local Queues = require("queue")
local system = require("config/systems/sol")
local gravity = require("gravity")

local shader = love.graphics.newShader([[
const number pi = 3.14159265;
const number pi2 = 2.0 * pi;

extern number time;
		
vec4 effect(vec4 color, Image texture, vec2 tc, vec2 pixel_coords)
{
	vec2 p = 2.0 * (tc - 0.5);
	
	number r = sqrt(p.x*p.x + p.y*p.y);

	if (r > 1.0) discard;
	
	number d = r != 0.0 ? asin(r) / r : 0.0;
				
	vec2 p2 = d * p;
	
	number x3 = mod(p2.x / (pi2) + 0.5 + time, 1.0);
	number y3 = p2.y / (pi2) + 0.5;
	
	vec2 newCoord = vec2(x3, y3);
	
	vec4 sphereColor = color * Texel(texture, newCoord);
				
	return sphereColor;
}
]])

local Object = {}

function Object.new(name)
	local template = system.templates[name]
	if template == nil then
		print("unknown object", name)
		panic()
	end
	
	local calculated_speed = template.speed/(3600) -- km/h to hm/s
	local orbits_around = system.templates[template.orbits or "sol"] 
	if name ~= "sol" then
		calculated_speed = required_speed(template.position[1], orbits_around.weight, orbits_around.speed)
	end
	local object = {
		image = Object.build_image(template),
		name = name,
		template = template,
		selected = false,
		acceleration = {
			x = 0,
			y = 0
		},
		velocity = {
			x = 0,
			y = calculated_speed,
		},
		position = {
			x = template.position[1] + orbits_around.position[1],
			y = 0
		}
	}
	Queues.push("active", object)
	Queues.push("gravity", object)
end

function Object.new_inactive()
	local asteroid = system.config.asteriod_belt
	local distance = love.math.random(asteroid[1], asteroid[2])
	local orbits_around = system.templates["sol"]
	local speed = required_speed(distance, orbits_around.weight, orbits_around.speed)
	local object = {
		acceleration = {
			x = 0,
			y = 0
		},
		velocity = {
			x = 0,
			y = speed,
		},
		position = {
			x = distance,
			y = 0
		},
		template = {
			weight = asteroid[3],
		},
		speed = speed
	}
	Queues.push("inactive", object)
	Queues.push("gravity", object)
	return object
end

--dx[0] = Sqrt[(G m)/(r + 300000)]; (*Initial x-velocity required for orbiting*)
function required_speed(distance, weight, speed)
	return math.sqrt(gravity.G*weight/(distance)) + speed/3600
end

function Object.deselect()
	Object.selected = nil
	Queues.walk("active", function(object)
		object.highlight = nil
	end)
end

function Object.clicked(tx, ty, double)
	tx = tx - Object.x
	ty = ty - Object.y
	Queues.walk("active", function(object)
		local x, y = Object.location(object)
		local radius = Object.dimension(object)
		local w, h = object.image:getDimensions()
		sx = 2*radius/w
		sy = 2*radius/h
		x = x - w*sx/2
		y = y - h*sy/2
		
		if (tx > x and tx < x+w*sx) and (ty > y and ty < y+h*sy) and object.template.orbits == nil then
			if double  then
				Object.selected = object
				print("opening", object.name)
			else
				print("selected", object.name)
				object.highlight = true
			end
		else
		object.highlight = false
		end
	end)
end

local rotation = 0
function Object.update(dt)
	rotation = rotation + dt
	-- we are moving in meters an hour
	-- time is passed as an hour, so we convert it to seconds
	local seconds_passed = dt*60*60

	Queues.walk("gravity", function(object)
		-- reset acceleration as this needs to be recalculated every time period
		object.acceleration = {
			x = 0,
			y = 0
		}
	end)
	
	Queues.cross("gravity", function(a,b)
		local force, angle = gravity.calculate_force(a.position,a.template.weight,b.position,b.template.weight,a.name,b.name)
		
		local x_comp = force * math.cos(angle)
		local y_comp = force * math.sin(angle)
		
		a.acceleration.x = a.acceleration.x - x_comp/a.template.weight
		a.acceleration.y = a.acceleration.y - y_comp/a.template.weight

		-- force opporates in the opposite direction
		-- on the other object
		b.acceleration.x = b.acceleration.x + x_comp/b.template.weight
		b.acceleration.y = b.acceleration.y + y_comp/b.template.weight
	end)
	Queues.walk("gravity", function(object)
		-- time is in seconds
		-- v = v + a*t
		object.velocity.x = object.velocity.x + object.acceleration.x*seconds_passed
		object.position.x = object.position.x + object.velocity.x*seconds_passed
		
		object.velocity.y = object.velocity.y + object.acceleration.y*seconds_passed
		object.position.y = object.position.y + object.velocity.y*seconds_passed
	end)
end

function Object.draw(x,y)
	Object.x = x
	Object.y = y

	love.graphics.push()
	love.graphics.translate(x,y)
	if Object.selected ~= nil then
		local x, y = Object.location(Object.selected)
		love.graphics.translate(-x,-y)
	end
	Object.draw_system()
	love.graphics.pop()
end

function Object.draw_system(scale)
	Queues.walk("active", function(object)
		local x,y = Object.location(object)
		local radius = Object.dimension(object)
		love.graphics.setColor({0.3, 0.3, 0.3})
		love.graphics.circle("line", 0, 0, object.template.position[1]/Object.scale())
		local w, h = object.image:getDimensions()
		local sx = 2*radius/w
		love.graphics.setColor({1,1,1,1})
		love.graphics.setShader(shader)
		shader:send("time", rotation / object.template.rotation)
		love.graphics.draw(object.image, x - w*sx/2, y - h*sx/2,0,sx,sx)
		love.graphics.setShader()
		love.graphics.print(object.name,x,y)
		if object.highlight then
			love.graphics.setColor({0,1,0})
			love.graphics.rectangle("line", x- w*sx/2-5,y - h*sx/2-5,w*sx+10,h*sx+10)
		end
	end)
	love.graphics.setColor({1,0,0})
	Queues.walk("inactive", function(object)
		local x,y = Object.location(object)
		love.graphics.rectangle("line",x,y,10,10)
	end)
end

function Object.scale()
	if Object.selected ~= nil then
		return 1000000
	end
	return 1000000000
end
function Object.location(object)
	local amount = Object.scale()
	return object.position.x/amount, object.position.y/amount
end

function Object.dimension(object)
	local amount = 1
	if Object.selected ~= nil then
		amount = 1.5
	end
	return math.log(object.template.radius) * amount
end

function Object.build_image(template)
	local data = love.image.newImageData(100,100)
	local width = data:getWidth()
	local height = data:getHeight()
	for x=1, width do
		for y=1, height do
			local e = 0
			for _, freqency in pairs(template.freqencies) do
				e = e + Object.noise(x/width, y/height, template.seed, freqency)
			end
			e = math.pow(e,2)
			local c = Object.color(e, template.color_scheme)
			data:setPixel(x-1, y-1, c[1]/255, c[2]/255, c[3]/255, 1)
		end
	end
	return love.graphics.newImage(data)
end

function Object.noise(x,y,seed,freq)
	return (1/freq) * love.math.noise(freq * (x + seed), freq * (y + seed))
end

function Object.color(e, colors)
	for _, c in ipairs(colors) do
		if c[1] < e*100 then
			return c[2]
		end
	end
	return {0,0,0}
end

return Object