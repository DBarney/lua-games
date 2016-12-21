Container = require('container.container')
local SideBar = Container.new(0,0)
SideBar.Map = require('views.map')
SideBar.Health = require('views.health')
SideBar.Selector = require('views.selector')
SideBar.Cargo = require('views.cargo')

function SideBar:_draw(width, height, debug)
	love.graphics.setColor(0,0,0)
	love.graphics.rectangle('fill',0,0,width,height)
	self.Map:draw(width, height * 0.2, debug)
	love.graphics.setColor(100, 100, 100)
	love.graphics.rectangle('fill', 0, height * 0.2 + 1, width, height)

	self.Health.y = height * 0.2 + 1
	self.Health:draw(width,height * 0.1, debug)

	self.Selector.y = height * 0.3 + 2
	self.Selector:draw(width,height * 0.4, debug)

	self.Cargo.y = height * 0.7 + 3
	self.Cargo:draw(width,height * 0.3, debug)
end

return SideBar
