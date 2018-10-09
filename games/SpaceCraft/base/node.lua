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
	-- interesting. you have to draw complete white to draw an image.
	love.graphics.setColor(255, 255, 255)
	love.graphics.draw(self.kind.image, self.x, self.y, nil, nil, nil, self.kind.center[1], self.kind.center[2])
	love.graphics.setColor(0, 0, 255)
	for i, child in pairs(self.children) do
		local location = self.kind.children[i]
		if location ~= nil then
			love.graphics.push()
			love.graphics.translate(location[1] - self.kind.center[1], location[2] - self.kind.center[2])
			love.graphics.rotate(location[3])
			child:draw(debug)
			love.graphics.pop()
		end
	end
	love.graphics.pop()
end

return Node
