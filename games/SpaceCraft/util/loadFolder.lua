return function(directory, object)
	object = object or {}
	local path = directory:gsub("/",".")
	files = love.filesystem.getDirectoryItems(directory)
	for name, file in pairs(files) do
		local key = file:sub(1,file:len() - 4)
		local name = key:gsub("_", " ")
		object[name] = require(path ..".".. key)
	end
	return object
end
