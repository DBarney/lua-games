local R = {
	responders = {},
}

local scale = 1
local funs = {
	"Click",
	"Update",
	"Draw",
	"spacePressed"
}



function R:AddResponder(name)
	self.responders[name] = setmetatable({},{__mode = "v"}) -- auto remove values from table with the GC
end

function R:Trigger(name,...)
	if self.responders[name] == nil then
		self:AddResponder(name)
	end
	for _, object in pairs(self.responders[name]) do
		if object["Should" .. name] == nil or object["Should" .. name](object) then
			object[name](object,...)
		end
	end
end

function R:Add(object)
	assert(object.id ~= nil, "object does not have an ID")
	print("adding", object.id)
	for f, _ in pairs(self.responders) do
		if type(object[f]) == "function" then
			self.responders[f][object.id] = object
		end
	end
end

function R:IsDown(key)
	return love.keyboard.isDown(key)
end

function love.update(dt)
	--collectgarbage() -- every tick remove old objects
	R:Trigger("Update", dt)
end

function love.draw()
	R:Trigger("Draw")
end

function love.mousepressed(x,y,button)
	R:Trigger("Click", x, y, button)
end

function love.keypressed(key)
	-- implement basic pause, normal, fast speed
	if key == "[" then
		scale = 0
	elseif key == "]" then
		scale = 1
	elseif key == "\\" then
		scale = 60
	elseif key == "`" then
		for name,objs in pairs(R.responders) do
			print(name)
			for id,obj in pairs(objs) do
				print(id,obj)
			end
		end
	else
		R:Trigger(key .. "Pressed")
	end
end

for _, fun in pairs(funs) do
	R:AddResponder(fun)
end

return R