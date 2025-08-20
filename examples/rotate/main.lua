local width
local height
function love.load()
	width = love.graphics.getWidth()
	height = love.graphics.getHeight()
end

local object = {{0,0},{100,100},{-100,100}}
function love.draw()
	love.graphics.setColor(255,255,255)
	love.graphics.translate(width/2,height/2)
	local verticies = {}
	for _, vertex in pairs(object) do
		verticies[#verticies + 1] = vertex[1]
		verticies[#verticies + 1] = vertex[2]
	end
	love.graphics.polygon('line', verticies)
	local angle = math.atan2(-1 * (love.mouse.getX() - width/2),1 * (love.mouse.getY() - height/2))
	local newObject = rotate(object, {0,0}, angle)
	local verticies = {}
	for _, vertex in pairs(newObject) do
		verticies[#verticies + 1] = vertex[1]
		verticies[#verticies + 1] = vertex[2]
	end
	love.graphics.setColor(255,0,0)
	love.graphics.polygon('line', verticies)
end


function rotate(points, center, angle)
	local rotated = {}
	local cos = math.cos(angle)
	local sin = math.sin(angle)
	for i, point in pairs(points) do
		-- angle = (angle) * (Math.PI/180); // Convert to radians
					--  var rotatedX = Math.cos(angle) * (point.x - center.x) - Math.sin(angle) * (point.y - center.y) + center.x;
					--  var rotatedY = Math.sin(angle) * (point.x - center.x) + Math.cos(angle) * (point.y - center.y) + center.y;
		local dx = (point[1] - center[1])
		local dy = (point[2] - center[2])
		local rotatedX = cos * dx - sin * dy + center[1]
		local rotatedY = sin * dx + cos * dy + center[2]
		rotated[i] = {rotatedX, rotatedY}
	end
	return rotated
end
