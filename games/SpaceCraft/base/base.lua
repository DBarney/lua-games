local Node = require('base.node')
local Base = Node.new('base')
Base.maxChildren = 3
Base.dx = 0
Base.dy = 0

-- local child = Base:addChild('forge', 1)
local strut = Base:addChild('strut', 1)
strut:addChild('solar panel', 1)
strut:addChild('solar panel', 2)
strut:addChild('solar panel', 3)
strut:addChild('solar panel', 4)
strut:addChild('solar panel', 5)

function Base:update(dt, dx, dy)
	self.dx = self.dx + dx
	self.dy = self.dy + dy

	-- produce all items that satisfy the production requirements
	self:each(function(node)
		node.active = true
		for key, needed in pairs(node.kind.usage or {}) do
			if (self.current[key] or 0) < needed * dt then
				node.active = false
			end
		end
		if node.active then
			local produce = dt
			for key, value in pairs(node.kind.produces or {}) do
				produce = math.min(math.max((self.kind.storage[key] or 0) - (self.current[key] or 0), 0), produce)
			end
			for key, value in pairs(node.kind.usage or {}) do
				self.current[key] = self.current[key] - value * produce
			end
			for key, value in pairs(node.kind.produces or {}) do
				self.current[key] = math.min((self.current[key] or 0) + value * produce, (self.kind.storage[key] or 0))
			end
			node.active = produce == 0
		end
	end)
end

function Base:draw(debug)
	love.graphics.push()
	love.graphics.translate(self.dx, self.dy)
	Node.draw(self, debug)
	love.graphics.pop()
end

return Base
