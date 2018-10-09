local load = require('util.loadFolder')
local Improvements = load("content/improvements")

for name, obj in pairs(Improvements) do
	obj.image = love.graphics.newImage("content/images/" .. name .. ".png")
	obj.image:setFilter("nearest", "linear")
end

return Improvements
