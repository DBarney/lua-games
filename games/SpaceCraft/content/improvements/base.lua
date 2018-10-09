return {
	description = "base",
	storage = {
		energy = 100,
		metallic = 10,
		Fe = 1,
		Cu = 1
	},
	produces = {
		metallic = 0.1
	},
	show = {
		"energy",
		"Fe",
		"Cu",
		"metallic"
	},
	center = {25, 25},
	children = {
		{25, 0,  0},
		{25, 50, math.pi},
		{0,  25, math.pi/2},
		{50, 25, math.pi*1.5}
	}
}
