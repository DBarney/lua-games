local bodies = {}

function love.load()
	local width, height = love.graphics.getDimensions()
	for i = 0, 500 do
		bodies[#bodies+1] = {
			x = love.math.random(0,width*4),
			y = love.math.random(0,height*4),
			weight = love.math.random(1,100000),
			vx = love.math.random()-.5,
			vy = love.math.random()-.5,
		}
	end
	bodies[1].weight = bodies[1].weight*1000000000
	sun = bodies[1]
	for i, body in pairs(bodies) do
		local dx = sun.x - body.x
		local dy = sun.y - body.y
		body.vx = dy*100
		body.vy = dx*100
	end
	print("load finished")
end

local scale = 1
function love.update(dt)
	dt = dt * scale
	for i, a in pairs(bodies) do
		for j, b in pairs(bodies) do
			if j > i then
				local distance = calculate_distance(a,b)
				local force = calculate_force(distance, a, b)
				local dvx, dvy = calculate_force_vectors(force, distance, a, b)
				a.vx = a.vx - dvx
				a.vy = a.vy - dvy
				b.vx = b.vx + dvx
				b.vy = b.vy + dvy
			end
		end
	end

	for i, body in pairs(bodies) do
		body.x =  body.x + (body.vx / body.weight)*dt
		body.y =  body.y + (body.vy / body.weight)*dt
	end

	for i, a in pairs(bodies) do
		for j, b in pairs(bodies) do
			if j > i then
				local distance = calculate_distance(a,b)
				if distance < math.log(a.weight)+math.log(b.weight) then
					bodies[j] = nil
					a.weight = a.weight + b.weight
					a.vx = a.vx + b.vx
					a.vy = a.vy + b.vy
				end
			end
		end
	end
end

function love.keypressed(key)
	if key == "`" then
		scale = 0
	elseif key == "1" then
		scale = 10
	elseif key == "2" then
		scale = 20
	elseif key == "3" then
		scale = 30
	elseif key == "4" then
		scale = 40
	elseif key == "5" then
		scale = 50
	elseif key == "6" then
		scale = 60
	elseif key == "7" then
		scale = 70
	elseif key == "8" then
		scale = 80
	elseif key == "9" then
		scale = 90
	elseif key == "0" then
		scale = 100000000
	end
end

function calculate_force_vectors(force, distance, a, b)
	local dx = a.x - b.x
	local dy = a.y - b.y
	local dvx = dx/(distance/force)
	local dvy = dy/(distance/force)
	return dvx, dvy
end

local GravitationalConstant =  6.674*math.pow(10,-11)
function calculate_force(distance, a, b)
	-- returns Newtons
	-- weight is in killograms
	-- distance is in meters
	return GravitationalConstant * (a.weight*b.weight)/math.pow(distance, 2)
end
function calculate_distance(a, b)
	return math.sqrt(math.pow(a.x-b.x,2) + math.pow(a.y-b.y,2))
end

local scale = 1

function love.wheelmoved(x, y)
	scale = scale + y/10
end

function love.draw()
	love.graphics.print(scale.."x")
	local width, height = love.graphics.getDimensions()
	love.graphics.translate(width/2 - bodies[1].x, height/2 - bodies[1].y)
	love.graphics.scale(scale, scale)
	for _, body in pairs(bodies) do
		love.graphics.circle("line", body.x, body.y, math.log(body.weight))
		love.graphics.line(body.x,body.y,body.x + body.vx/ body.weight, body.y)
		love.graphics.line(body.x,body.y,body.x, body.y + body.vy/ body.weight)
	end
end