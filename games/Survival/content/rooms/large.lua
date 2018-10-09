return {
	name = "sleeping quarters",
	size = {200, 100},
	obstacles = {
		-- {
		-- 	0,0,
		-- 	name = "bed"
		-- },
		-- {
		-- 	200,5,
		-- 	name = "desk"
		-- }
	},
	vertexes = {
		{5,5},
		{5,95},
		{195,95},
		{195,5}
	},
	doors = {
		{
			50,0,
			angle = math.pi
		},
		{
			50,100,
			angle = 0
		},
		{
			150,100,
			angle = 0
		}
	}
}
