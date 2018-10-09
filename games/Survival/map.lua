local util = require('util')
local rooms = require('content.rooms')
local obstacles = require('content.obstacles')
local map = {
	location = {0,0},
	rooms = {},
	corridors = {}
}

function map:generate()
	print('obstales')
	for key,value in pairs(obstacles) do
		print(key,value)
	end
	-- place starting room
	map.currentRoom = {
			location = {0 ,0},
			id = 0,
			nodes = {},
			doors = {
				{
					200, 0,
					angle = math.pi,
					close = false
				},
				{
					200, 400,
					angle = 0,
					close = false
				},
				{
					0, 200,
					angle = math.pi/2,
					close = false
				},
				{
					400, 200,
					angle = -math.pi/2,
					close = false
				}
			},
			obstacles = {},
			vertexes = {
				{10,10},
				{10,390},
				{390,390},
				{390,10}
			},
			template = {
				name = "home base",
				size = {400, 400}
			}

	}

	-- set the maps location to be in the home base
	self.location[1] = map.currentRoom.location[1] + map.currentRoom.template.size[1]/2
	self.location[2] = map.currentRoom.location[2] + map.currentRoom.template.size[2]/2
end

function map:translate(x, y)
	if x == 0 and y == 0 then
		return
	end
	self:moveTo({x,y})

	-- check if we need to enter a different room
	if self:enterDoor() then
		self:findCurrentRoom()
	end
end

function map:moveTo(point)
	local prev = {
		self.location[1],
		self.location[2]
	}
	for i, value in pairs(point) do
		-- constrain to outer bounds of room, check for obstructions
		self.location[i] = self.location[i] + point[i]
		local passed = true
		for _,obstacle in pairs(self.currentRoom.obstacles) do
			local loc = combine(obstacle, self.currentRoom.location)
			if generalInside(self.location, obstacle.template.vertexes, loc) then
				self.location[i] = prev[i]
				passed = false
			end
		end
		if not passed or not self:enterDoor() and not generalInside(self.location, self.currentRoom.vertexes, self.currentRoom.location) then
			self.location[i] = prev[i]
		end
	end
end

function map:enterDoor()
	local entered = false
	for _, door in pairs(self.currentRoom.doors) do
		local offset = combine(door, self.currentRoom.location)
		local d = distance(offset, self.location)
		door.close = d < 25
		if not entered then
			entered = door.close
		end
		if door.close and door.node == nil then
			door.node = self:generateNode(door, self.currentRoom)
		end
	end
	return entered
end

local id = 0
function map:generateNode(door, node)
	id = id + 1
	local template = util.any(rooms)
	local room = {
		id = id,
		location = {node.location[1] + door[1] - template.size[1]/2,node.location[2] + door[2] - template.size[2]/2},
		vertexes = {},
		doors = {},
		obstacles = {},
		template = template
	}
	for i,door in pairs(template.doors) do
		room.doors[i] = {
			door[1],
			door[2],
			angle = door.angle
		}
	end
	for i,vertex in pairs(template.vertexes) do
		room.vertexes[i] = {
			vertex[1],
			vertex[2]
		}
	end

	-- for i, obstacle in pairs(template.obstacles) do
	-- 	print(obstacle[1],obstacle[2])
	-- 	local vertexes = {}
	-- 	for _, vertex in pairs()
	-- 	room.obstacles[i] = {
	-- 		vertexes = {}
	-- 		template = obstacles[obstacle.name]
	-- 	}
	-- end
	-- rotate the room to the correct orientation
	local entrance = util.any(room.doors)
	entrance.node = node
	local angle = (door.angle + entrance.angle + math.pi) % (2 * math.pi)
	print(door.angle, entrance.angle)
	local cos = math.cos(angle)
	local sin = math.sin(angle)
	for _, door in pairs(room.doors) do
		door.angle = door.angle + angle
	end
	for _, group in pairs({room.doors, room.vertexes}) do
		for _, point in pairs(group) do
			local dx = (point[1] - room.template.size[1]/2)
			local dy = (point[2] - room.template.size[2]/2)
			local rotatedX = cos * dx - sin * dy + room.template.size[1]/2
			local rotatedY = sin * dx + cos * dy + room.template.size[2]/2
			point[1] = rotatedX
			point[2] = rotatedY
		end
	end

	-- shift the room according to the size of the template
	room.location[1] = room.location[1] - (entrance[1] - room.template.size[1]/2)
	room.location[2] = room.location[2] - (entrance[2] - room.template.size[2]/2)
	return room
end

function map:findCurrentRoom(visited)
	visited = visited or {}
	if generalInside(self.location, self.currentRoom) then
		return
	end
	for _,door in pairs(self.currentRoom.doors) do
		if door.node ~= nil then
			if generalInside(self.location, door.node.vertexes, door.node.location) then
				self.currentRoom = door.node
			end
		end
	end
end

function combine(r1, r2)
	return {
		r1[1] + r2[1],
		r1[2] + r2[2]
	}
end

function distance(r1, r2)
	local dx = r1[1] - r2[1]
	local dy = r1[2] - r2[2]
	return math.sqrt(dx * dx + dy * dy)
end

function inside(point, r)
	return
		math.abs(point[1] - r.location[1]) < r.template.size[1]/2
		and
		math.abs(point[2] - r.location[2]) < r.template.size[2]/2
end

function generalInside(point, vertexes, location)
	local flag = false
	for i = 1, #vertexes do

		local v1
		if i == 1 then
			v1 = combine(vertexes[#vertexes], location)
		else
			v1 = combine(vertexes[i - 1], location)
		end
		local v2 = combine(vertexes[i], location)
		local crossesYAxis = (v2[2] > point[2]) ~= (v1[2] > point[2])
		local belowXLine
		if (v1[2]-v2[2]) == 0 then
			belowXLine = point[1] < v2[1]
		else
			projection = (v1[1]-v2[1]) * (point[2]-v2[2]) / (v1[2]-v2[2]) + v2[1]
			belowXLine = (point[1] < projection)
		end
		if crossesYAxis and belowXLine then
			flag = not flag
		end
	end
	return flag
end

function map:draw()
	love.graphics.translate(-self.location[1], -self.location[2])
	self:drawRoom(self.currentRoom, {255,0,0})
end

function map:drawRoom(parent, color, visited)
	visited = visited or {}
	love.graphics.setColor(color)
	if visited[parent.id] then
		return
	end
	visited[parent.id] = true

	love.graphics.rectangle('line', parent.location[1],parent.location[2],parent.template.size[1],parent.template.size[2])
	love.graphics.circle('line', parent.location[1], parent.location[2], 5)
	love.graphics.setColor({100,100,100})
	local verticies = {}
	for _, vertex in pairs(parent.vertexes) do
		vertex = combine(vertex, parent.location)
		verticies[#verticies + 1] = vertex[1]
		verticies[#verticies + 1] = vertex[2]
	end
	love.graphics.polygon('line', verticies)
	for _, obstacle in pairs(parent.obstacles) do
		verticies = {}
		local loc = combine(obstacle, parent.location)
		for _, vertex in pairs(obstacle.template.vertexes) do
			vertex = combine(vertex, loc)
			verticies[#verticies + 1] = vertex[1]
			verticies[#verticies + 1] = vertex[2]
		end
		love.graphics.polygon('line', verticies)
	end
	if color[2] ~= 255 then
		for _, door in pairs(parent.doors) do
			love.graphics.push()
			if door.close then
				love.graphics.setColor({0,0,255})
			else
				love.graphics.setColor({0,255,0})
			end
			love.graphics.translate(parent.location[1] + door[1], parent.location[2] + door[2])
			love.graphics.circle('line',0, 0, 20)
			love.graphics.rotate(door.angle)
			love.graphics.setColor({255,255,255})
			love.graphics.line(-15,1,15,1)
			love.graphics.line(0,1,0,5)
			love.graphics.pop()
			if door.node ~= nil then
				love.graphics.push()
				self:drawRoom(door.node, {0,255,0}, visited)
				love.graphics.pop()
			end
		end
	end
end

return function(...)
	map:generate(...)
	return map
end
