local points = {}
local width
local height
function love.load()
	width = love.graphics.getWidth()
	height = love.graphics.getHeight()
	for i=1,6 do
		points[i] = {love.math.random(width), love.math.random(height)}
	end
end

function inside(point, points)
	local flag = false
	for i=1, #points do
		local v1
		if i == 1 then
			v1 = points[#points]
		else
			v1 = points[i - 1]
		end
		local v2 = points[i]
		local lessv2 = (v2[2] > point[2])
		local lessv1 = (v1[2] > point[2])
		local crossesYAxis = lessv2 ~= lessv1
		if crossesYAxis then
			love.graphics.setColor({0,0,255})
		else
			love.graphics.setColor({0,255,255})
		end
		love.graphics.line(v1[1], v1[2], v2[1], v2[2])
		if (v1[2]-v2[2]) == 0 then
			belowXLine = point[1] < v2[1]
		elseif crossesYAxis then
			local projection = (v1[1]-v2[1]) * (point[2]-v2[2]) / (v1[2]-v2[2]) + v2[1]
			love.graphics.setColor({0,0,255})
			love.graphics.circle('fill', projection, point[2], 5)
			-- y = (y1 - y2)/(x1 - x2) * (x - x2) - y2
			belowXLine = (point[1] < projection)
			-- belowXLine = (point[1] < (v1[1]-v2[1]) * (point[2]-v2[2]) / (v1[2]-v2[2]) + v2[1])
			if belowXLine then
				flag = not flag
			end
		end
	end
	return flag
end

function love.draw()
	love.graphics.setColor(255,255,255)
	local verticies = {}
	for _, vertex in pairs(points) do
		verticies[#verticies + 1] = vertex[1]
		verticies[#verticies + 1] = vertex[2]
	end
	love.graphics.polygon('line', verticies)
	local point = {love.mouse.getX(),love.mouse.getY()}
	if inside(point, points) then
		love.graphics.setColor({0,255,0})
	else
		love.graphics.setColor({255,0,0})
	end
	love.graphics.circle('fill', point[1], point[2], 5)
	love.graphics.line(0,point[2],width,point[2])
end
