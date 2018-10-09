local overview = {
	groups = {},
	depth = 1
}

local selected = overview
local selected_id = 1
local parent = nil

function love.load()
	love.math.setRandomSeed(4325) -- just for testing
	-- lets create a galaxy with 400 billion stars :p
	-- the for loop for 400 billion take longer then a few mintues to run
	-- eventually the population of the galaxy is going to be around 10 billion * 10 billion.
	-- and that is assuming no one is living in space..... which could be a possibility.

	local max = 400
	for id = 1,max do
	overview.groups[id] = {
		name = "sector - " .. id, -- not soo useful right now
		id = id,
		depth = 2, -- this is the first entry in the tree
		is_group = true, -- this is a group and not a star
		
		seed = love.math.random(), -- store off the seed to use later when generating sub entries
		food = love.math.random(100),
		money = love.math.random(100),
		minerals = love.math.random(100),
	}
	end
end

function love.update(dt)
end

function love.keypressed(key)
print("got " ..key)
	if key == "return" then
		if not selected.groups[selected_id].is_group then
			return
		end
		parent = selected
		selected = selected.groups[selected_id]
		-- now we need to check to see if the new section needs to be generated
		generate(selected, parent)
		selected_id = 1
	elseif key == "escape" then
		-- only move the parent into focus if it exists.
		if parent == nil then
			return
		end
		selected = parent
		selected_id = parent.id
		parent = parent.parent
	elseif key == "up" then
		selected_id = math.max(1,selected_id - 1)
	elseif key == "down" then
		selected_id = math.min(#selected.groups,selected_id + 1)
	end
end

function love.draw()
	local item = selected.groups[selected_id]
	local type = "group"
	if not item.is_group then type = "star system" end
	local depth = 50 * item.depth 
	love.graphics.print("id:       "..selected_id,   depth)
	love.graphics.print("name:     "..item.name,     depth,10)
	love.graphics.print("depth:    "..item.depth,    depth,20)
	love.graphics.print("type:     "..type,          depth,30)
	love.graphics.print("food:     "..item.food,     depth,40)
	love.graphics.print("money:    "..item.money,    depth,50)	
	love.graphics.print("minerals: "..item.minerals, depth,60)
end

function generate(section, parent)
	if not section.is_group then
		return
	end
	print("generating")
	if not section.groups == nil then
		return -- if already generated
	end
	love.math.setRandomSeed(section.seed)
	section.groups = {}
	for id = 1,1000 do
		section.groups[id] = {
			name = "sector - " .. id, -- not soo useful right now
			id = id,
			depth = parent.depth+1,
			is_group = parent.depth > 2,

			seed = love.math.random(), -- store off the seed to use later when generating sub entries
			food = love.math.random(100),
			money = love.math.random(100),
			minerals = love.math.random(100),
			parent = parent
		}
		if not section.groups[id].is_group then
			-- generate planetry information here
			section.groups[id].planets = {}
		end
	end
end 