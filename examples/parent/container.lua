local Container = {}

local Container_mt = { __index = Container}

function Container.create(...)
	local obj = {
		children = {},
		x = 0,
		y = 0
	}
	setmetatable(obj, Container_mt)
	return obj
end

function Container:addChild(child)
	table.insert(self.children, child)
end

function Container:draw()
	love.graphics.push()
	love.graphics.translate(self.x, self.y)
	if type(self.render) == "function" then
		self:render()
	end
	for _, child in pairs(self.children) do
		child:draw()
	end
	love.graphics.pop()
end
return Container
