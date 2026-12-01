-- Header bar: your Starship prompt (first line: directory + git pills)
require("starship"):setup()

-- Git status signs next to each file in the file list
require("git"):setup({ order = 1500 })
