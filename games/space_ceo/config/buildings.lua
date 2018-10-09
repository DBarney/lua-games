return {
	station = {
		initial = {},
		consumes = {},
		produces = {
			energy = 3,
			metal = 0.1,
		}		
	},
	mine = {
		initial = {
			metal = 10
		},
		consumes = {
			energy = 5
		},
		produces = {
			metal = 1
		}
	},
	solar = {
		initial = {
			metal = 5,
			energy = 25
		},
		produces = {
			energy = 1
		}
	}
}