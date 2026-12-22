local submodules = {
	"mini",
}

for _, dir in ipairs(submodules) do
	require("plugins." .. dir).setup()
end
