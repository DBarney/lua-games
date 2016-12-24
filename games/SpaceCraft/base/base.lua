local Node = require('base.node')
local Base = Node.new('base')
Base.maxChildren = 3
Base.dx = 0
Base.dy = 0

local child = Base:addChild('forge', 1)
local panel = Base:addChild('solar panel', 2)
panel:addChild('solar panel', 1)
panel:addChild('solar panel', 2)
child:addChild('forge', 1)
child:addChild('forge', 2)

function Base:calculateFlow()
	-- calculate how manny of each item needs to be request from the parent
	self:each(function(node)
		print(node.kind.description)
		for name, amount in pairs(node.kind.usage or {}) do
			print(name, amount)
			node.request[name] = (node.request[name] or 0 ) + amount
			local parent = node.parent
		end
		for _, child in pairs(node.children) do
			for name, amount in pairs(child.request) do
				node.request[name] = (node.request[name] or 0 ) + amount
			end
		end
	end)

	self:each(function(node)
		for name, value in pairs(node.request) do
			print(node.kind.description, name, value)
		end
	end)
end

function Base:update(dt, dx, dy)
	self.dx = self.dx + dx
	self.dy = self.dy + dy

	-- produce all items that satisfy the production requirements
	self:each(function(node)
		local passed = true
		for key, needed in pairs(node.kind.usage or {}) do
			if (node.current[key] or 0) < needed * dt then
				passed = false
			end
		end
		if passed then
			local produce = dt
			for key, value in pairs(node.kind.produces) do
				if key ~= 'energy' then
					produce = math.min(math.max((node.kind.storage[key] or 0) - (node.current[key] or 0), 0), produce)
				end
			end
			for key, value in pairs(node.kind.usage or {}) do
				node.current[key] = node.current[key] - value * produce
			end
			for key, value in pairs(node.kind.produces or {}) do
				node.current[key] = math.min((node.current[key] or 0) + value * produce, (node.kind.storage[key] or 0))
			end
		end
	end)

	-- pull requested items from the parent
	self:each(function(node)
		if node.parent ~= nil then
			local count = 0
			for name, value in pairs(node.request) do
				if (self.current[name] or 0) ~= node.kind.storage[name] then
					count = count + math.min(value, node.kind.storage[name] - (node.current[name] or 0))
				end
			end
			count = count * dt
			for name, value in pairs(node.request) do
				local needed = node.kind.storage[name] - (node.current[name] or 0)
				local amount = math.min(value / count, node.parent.current[name] or 0)
				amount = math.min(needed, amount)
				node.parent.current[name] = (node.parent.current[name] or 0) - amount
				node.current[name] = (node.current[name] or 0) + amount
			end
		end
	end)

	-- forward produced items to the base
	print("forward")
	self:each(function(node)
		-- if node.parent == nil then
		-- 	return
		-- end
		-- for key in pairs(node.kind.produces) do
		-- 	local needed = math.min((node.current[key] or 0), math.max((self.kind.storage[key] or 0) - (self.current[key] or 0),0))
		-- 	-- needed = math.min(needed, dt)
		-- 	self.current[key] = (self.current[key] or 0) + needed
		-- 	node.current[key] = (node.current[key] or 0) - needed
		-- 	print(key, needed)
		-- end
	end)
end

function Base:draw(debug)
	love.graphics.push()
	love.graphics.translate(self.dx, self.dy)
	Node.draw(self, debug)
	love.graphics.pop()
end

return Base
