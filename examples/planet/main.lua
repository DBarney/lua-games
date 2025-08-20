local planet = love.image.newImageData(300,300)
local image 
local seed = 0

local first = true
local second = true
local third = true
local enable_colors = true
local enable_shader = true

local shader = love.graphics.newShader([[
const number pi = 3.14159265;
const number pi2 = 2.0 * pi;

extern number time;
		
vec4 effect(vec4 color, Image texture, vec2 tc, vec2 pixel_coords)
{
	vec2 p = 2.0 * (tc - 0.5);
	
	number r = sqrt(p.x*p.x + p.y*p.y);

	if (r > 1.0) discard;
	
	number d = r != 0.0 ? asin(r) / r : 0.0;
				
	vec2 p2 = d * p;
	
	number x3 = mod(p2.x / (pi2) + 0.5 + time, 1.0);
	number y3 = p2.y / (pi2) + 0.5;
	
	vec2 newCoord = vec2(x3, y3);
	
	vec4 sphereColor = color * Texel(texture, newCoord);
				
	return sphereColor;
}
]])
 
function love.load()
	image = regenerate(planet, seed)
end

local time = 0
local x,y = 0,0
function love.update(dt)
	time = time + dt
	shader:send("time", time/10)
	if love.keyboard.isDown("w") then
		y = y - dt*50
	elseif love.keyboard.isDown("s") then
		y = y + dt*50
	end
end

function love.draw()
	love.graphics.print(string.format("time: %.1f", time))
	local width, height = love.graphics.getDimensions()
	love.graphics.translate(width/2, height/2 + y)
	if image == nil then return end
	if enable_shader then 
		love.graphics.setShader(shader)
	end
	love.graphics.draw(image, -planet:getWidth()/2, -planet:getHeight()/2)
	love.graphics.setShader()
end

function love.keypressed(key)
	if key == "r" then
		seed = love.math.random()*100
		print("new planet from seed: "..seed)
	elseif key == "1" then
		first = not first
	elseif key == "2" then
		second = not second
	elseif key == "3" then
		third = not third
	elseif key =="4" then
		enable_colors = not enable_colors
	elseif key == "5" then
		enable_shader = not enable_shader
	end
	print("regenerating")
	image = regenerate(planet,seed)
end

function regenerate(img, seed, freq)
	freq = freq or 1
	local width = img:getWidth()
	local height = img:getHeight()
	for x=1, width do
		for y=1, height do
			local x_pos = x/width
			local y_pos = y/width
			local e = 0
			if first then e = e + noise(x_pos, y_pos, seed, 1.5) end
			if second then e = e + noise(x_pos, y_pos, seed, 3) end
			if third then e = e + noise(x_pos, y_pos, seed, 5) end
			e = math.pow(e,2)
			local c = calculate_color(e)
			img:setPixel(x-1,y-1,c[1]/255,c[2]/255,c[3]/255,e)
		end
	end
	return love.graphics.newImage(img)
end

local colors = {
	{90,{222,247,255}}, --ICE
	{80,{188,188,188}}, --ROCK
	{70,{143,222,135}}, --TUNDRA
	{60,{11,138,0}}, --TREES
	{50,{54,219,39}}, --SHRUBS
	{40,{55,255,0}}, --GRASS
	{35,{255,205,117}}, --BEACH
	{30,{117,214,255}}, --WATER
	{25,{11,26,191}}  --OCEAN
}

function calculate_color(e)
	if not enable_colors then return {255*e,255*e,255*e} end
	for _, p in ipairs(colors) do
		if p[1] < e*100 then
			return p[2]
		end
	end
	return {0,0,0}
end
function noise(x,y,seed,freq)
	return (1/freq) * love.math.noise(freq * (x + seed), freq * (y + seed))
end