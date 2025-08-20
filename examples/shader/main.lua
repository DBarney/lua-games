

local names = {}
local shaders = {}

local shader_enabled = false
local index = 1
local name_index = 1

local image
function love.load()
	image = love.graphics.newImage("test.png")
	names = love.filesystem.getDirectoryItems("shaders/")
	for i,name in pairs(names) do
		print(i,name)
	end
end

local t = ""
function love.textinput(text)
	t = t .. text
	print(t)
end

function love.wheelmoved(x, y)
print(shaders, index, shaders[index])
	local externs = shaders[index].extern
	print(externs)
	local i = 1
	for key,value in pairs(externs) do
		if i == name_index then
			externs[key] = value+y/10
			return
		end
		i = i+1
	end
end

function love.keypressed(key)
	if key == "up" then
		if shader_enabled then
			name_index = math.max(name_index - 1, 1)
		else
			index = math.max(index - 1, 1)
		end
	elseif key == "down" then
		if shader_enabled then
			name_index = math.min(name_index + 1, shaders[index]._n)
		else
			index = math.min(index + 1, #names)
		end
	elseif key == "return" then
		if shader_enabled then
			print("changing value")
		else
			shader_enabled = true
		end
	elseif key == "escape" then
		shader_enabled = false
	end
	load_shader(index)
end
function load_shader(index)
	if shader_enabled and shaders[index] == nil and names[index] ~= nil then
		-- load the shader from disk
		local file = "shaders/".. names[index]
		print("loading", file)
		local content, err = love.filesystem.read(file)
		if content == nil and err ~= nil then
			print("unable to read error", err)
		else
			local externs = {}
			local count = 0
			for name, default in content:gmatch("extern [a-z]+ ([a-z1-9]+) = ([^;]+);") do
				externs[name] = tonumber(default)
				print(name)
				count = count + 1
			end
			shaders[index] = {
				shader = love.graphics.newShader(content),
				extern = externs,
				_n = count
			}
		end
	end
end

function update(extern, name, dv)
	if extern[name] ~= nil then
		extern[name] = extern[name] + dv
	end
end

function set(extern, name, value)
	if extern[name] ~= nil then
		extern[name] = value
	end
end

function love.update(dt)
	local shader = shaders[index]
	if shader ~= nil then
		local externs = shader.extern
		update(externs, "time", dt)
		for name, value in pairs(externs) do
			shader.shader:send(name, value)
		end
	end
end

function love.draw()
	if shader_enabled then
		draw_shader()
	else
		choose_shader()
	end
end

function choose_shader()
	for i, name in pairs(names) do
		if i == index then
			love.graphics.print("->",0,i*15 + 30)
		end
		love.graphics.print("   "..name, 0, i*15 + 30)
	end
end

function draw_shader()
	local theShader = shaders[index]
	if theShader == nil then
		love.graphics.print("no shader selected")
		return
	else
		local i = 1
		for name, value in pairs(theShader.extern) do
			if i == name_index then
				love.graphics.print("->",0,i*15+30) 
			end
			love.graphics.print("   " ..name..": ".. value,0,i*15 + 30)
			i = i +1
		end
		love.graphics.setShader(theShader.shader)
	end
	
	local width, height = love.graphics.getDimensions()
	local w, h = image:getDimensions()
	-- centered vertically, and against the right wall
	love.graphics.draw(image, width - w, (height - h)/2)
	love.graphics.setShader()
end