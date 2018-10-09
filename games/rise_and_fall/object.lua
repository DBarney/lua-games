local R = require('registry')
local id = 0 -- each object needs to have a unique id

return function (parent)
	local Object = {}
	local Object_mt = {__index = Object}
	
	function Object.new(...)
		local o = {
			id = id,
		}
		id = id + 1
		
		setmetatable(o, Object_mt)
		if type(o.init) == "function" then
			o:init(...)
		end
		R:Add(o)
		return o
	end

	if parent ~= nil then
		setmetatable(Object, {__index = parent})
	end
	return Object
end