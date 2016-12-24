local Improvements = require("content.improvements")
local Node = {}
local Node_mt = {__index = Node}

function Node.new(name)
	local child = {
		request = {},
		current = {},
		kind = Improvements[name],
		children = {},
		leafs = {},
		maxChildren = 2,
		x = 0,
		y = 0
	}
	setmetatable(child, Node_mt)
	return child
end

function Node:level(name)
	if (self.current[name] or 0) > 0 and self.kind.storage ~= nil and self.kind.storage[name] then
		return self.current[name] / self.kind.storage[name]
	else
		return 0
	end
end

function Node:addChild(name, location)
	child = Node.new(name)
	child.parent = self
	self.children[location] = child
	return child
end

function Node:each(cb)
	for _, child in pairs(self.children) do
		child:each(cb)
	end
	cb(self)
end

function Node:draw(debug)
	love.graphics.push()
	love.graphics.rotate(math.pi)
	love.graphics.setColor(0, 0, 255)
	love.graphics.circle('line', self.x, self.y, 25)
	love.graphics.print(self.kind.description:sub(1,1),0,0)
	local count = 0
	for _,key in pairs(self.kind.show) do
		local percent = self:level(key)
		love.graphics.setColor(255 - 255 * percent, 255 * percent, 0)
		love.graphics.arc('line', 'open', 0, 0, 23 - count * 2, 0, 2 * math.pi * percent)
		count = count + 1
	end
	local count = self.maxChildren
	if self.parent ~= nil then
		count = count + 1
	end
	love.graphics.setColor(0, 0, 255)
	for i=1, count do
		love.graphics.rotate(2 * math.pi/count)
		if debug then
			love.graphics.line(self.x, self.y, 0, 50)
		end
		love.graphics.push()
		love.graphics.translate(0,50)
		local child = self.children[i]
		if child ~= nil then
			child:draw(debug)
		end
		love.graphics.pop()
	end
	love.graphics.pop()
end

return Node
