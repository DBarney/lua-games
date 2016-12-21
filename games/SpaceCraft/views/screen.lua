Container = require('container.container')
local Screen = Container.new(0,0)
Screen.View = require('views.view')
Screen.SideBar = require('views.side_bar')

function Screen:_draw(width, height, debug, debugInfo)
	self.View.x = math.min(width * 0.2, 200)
	self.View:draw(width - self.View.x, height, debug, debugInfo)
	self.SideBar:draw(self.View.x, height, debug)
end

return Screen
