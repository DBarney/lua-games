local Object = require('object')
local R = require('registry')
local test = Object()

function test:Update(dt)
	
end

function test:ShouldDraw()
	return self.active
end

function test:Draw()
	love.graphics.print(self.str, 0, 0)
end

function test:init(str, active)
	self.str = str
	self.active = active
end

local switcher = Object()

function switcher:spacePressed()
	print("got a space!!!")
	print(self.a.active, self.b.active)
	self.b.active = self.a.active
	self.a.active = not self.a.active
end

function switcher:init(a,b)
	self.a = a
	self.b = b
end

local s
function love.load()
	
	-- setup our game
	local b = test.new("2", false)
	local a = test.new("1", true)
	print(a.id, b.id)
	s = switcher.new(a,b)
end
