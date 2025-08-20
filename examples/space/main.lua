local size = 300
local space = love.image.newImageData(size, size)
local r_data = love.image.newImageData(size, size)
local g_data = love.image.newImageData(size, size)
local b_data = love.image.newImageData(size, size)
local a_data = love.image.newImageData(size, size)
local r_img, g_img, b_,img, a_img
local base, distorted, stars, colored
local seed = 0

local shader = love.graphics.newShader([[

extern number distortion = 0.3;

vec4 effect (vec4 color, Image noise, vec2 noise_coords, vec2 screen_coords){
	vec4 c = Texel(noise, noise_coords);
	vec2 offset = (c.xy -0.5) * distortion;
	vec2 cords = vec2(noise_coords.x + offset.x, noise_coords.y + offset.y);
	vec4 r = Texel(noise, cords);
	return color * vec4(c.r, c.g, c.b, r.g);
}
]])

local distortion = 0.3
local s1, s2, s3, s4 = 1, 2, 3, 4
function love.load()
	regenerate(space, s1, s2, s3, s4)
end

local full_screen = true
function love.draw()
	love.graphics.print("distortion factor:" .. distortion,0,0)
	if full_screen then
		--love.graphics.draw(stars,   15, 45)
		love.graphics.draw(colored, 15, 45)
		--love.graphics.draw(distorted, 15, 45)
		love.graphics.setShader(shader)
		love.graphics.draw(base, stars:getWidth() + 30, 45)
		love.graphics.setShader()
	else
		local w = r_img:getWidth()
		love.graphics.draw(r_img, 0        , 45, 0, .5, .5)
		love.graphics.draw(g_img, w*.5 +5  , 45, 0, .5, .5)
		love.graphics.draw(b_img, w    +10 , 45, 0, .5, .5)
		love.graphics.draw(a_img, w*1.5+15 , 45, 0, .5, .5)
		love.graphics.draw(distorted, 0, 45 + w/2 + 5)
		love.graphics.draw(stars, w + 15, 45 + w/2 + 5)
		love.graphics.draw(colored, w + 15, 45 + w/2 + 5)
	end
end


function love.wheelmoved(x,y)
	distortion = distortion + y/10
	--regenerate(space, s1, s2, s3, s4)
	shader:send("distortion", distortion)
end

function love.keypressed(key)
	if key == "r" then
		s1 = love.math.random() * 100
		s2 = love.math.random() * 100
		s3 = love.math.random() * 100
		s4 = love.math.random() * 100
		regenerate(space, s1, s2, s3, s4)
	elseif key == "1" then
		full_screen = not full_screen
	end
end

function regenerate(img, s1, s2, s3, s4)
	local width = img:getWidth()
	local height = img:getHeight()
	for x=1, width do
		for y=1, height do
			local x_pos = x/width
			local y_pos = y/width
			
			local color = {
				get_color(x_pos, y_pos, s1),
				get_color(x_pos, y_pos, s2),
				get_color(x_pos, y_pos, s3),
				get_color(x_pos, y_pos, s4),
				math.pow(noise(x_pos, y_pos, s3, 40, 1),2)
			}
			img:setPixel(x-1, y-1, color[1], color[2], color[3], color[4])
			r_data:setPixel(x-1, y-1, color[1], 0, 0, 1)
			g_data:setPixel(x-1, y-1, 0, color[2], 0, 1)
			b_data:setPixel(x-1, y-1, 0, 0, color[3], 1)
			a_data:setPixel(x-1, y-1, color[4], color[4], color[4], 1)
		end
	end
	base = love.graphics.newImage(img)
	r_img = love.graphics.newImage(r_data)
	g_img = love.graphics.newImage(g_data)
	b_img = love.graphics.newImage(b_data)
	a_img = love.graphics.newImage(a_data)
	local d_img = distort(img, distortion)
	distorted = love.graphics.newImage(d_img)
	stars = love.graphics.newImage(generate_stars(img, 1))
	colored = love.graphics.newImage(colorized(d_img, s1, s2, s3, s4))
	return 
end

function get_color(x, y, seed)
	local e = 0
	e = e + noise(x, y, seed, 1.5)
	e = e + noise(x, y, seed, 3)
	e = e + noise(x, y, seed, 5)
	e = math.pow(e, 3)
	return e
end

function colorized(img, s1, s2, s3, s4)
	local width = img:getWidth()
	local height = img:getHeight()
	local color = love.image.newImageData(size, size)
	for x=0, width-1 do
		for y=0, height-1 do
			local x_pos = x/width
			local y_pos = y/width
			local r = get_color(x_pos, y_pos, s1)
			local g = get_color(x_pos, y_pos, s2)
			local b = get_color(x_pos, y_pos, s3)
			local _,_,_,a = img:getPixel(x, y)
			color:setPixel(x, y, r, g, b, a)
		end
	end
	return color
end

function distort(img, amount)
	local width = img:getWidth()
	local height = img:getHeight()
	local dw, dh = width * amount, height * amount
	local distorted = love.image.newImageData(size, size)
	for x=0, width-1 do
		for y=0, height-1 do
			local r,g,b,a = img:getPixel(x, y)
			dx = math.min(math.max(0,x + dw*(r-0.5)),width -1)
			dy = math.min(math.max(0,y + dh*(g-0.5)),height -1)
			local r,g  = img:getPixel(dx,dy)
			distorted:setPixel(x, y, r, r, r, g)
		end
	end
	return distorted
end

function generate_stars(img, check, limit)
	local width = img:getWidth()
	local height = img:getHeight()
	local stars = love.image.newImageData(size, size)
	for x=0, width-1 do
		for y=0, height-1 do
			local sum = 0
			local max = 0
			for dx=x-check,x+check do
				for dy=y-check,y+check do
					if (dx >= 0 and dx < width) and (dy >= 0 and dy < height) then
						local _, _, b, _ = img:getPixel(dx, dy)
						if b > max then
							max = b
						end
					end
				end
			end
			local r, g, b, a = img:getPixel(dx, dy)
			if b == max then
				stars:setPixel(x, y, 1, 1, 1, 1)
			end
		end
	end
	return stars
end

function noise(x,y,seed,freq, div)
	div = div or freq
	return (1/div) * love.math.noise(freq * (x + seed), freq * (y + seed))
end