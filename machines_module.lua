local grid = require(script.Parent["grid_module"])
local blocks = require(script.Parent["block_module"])
local models = require(script.Parent["model_module"])

local machine_module = {}

machine_module.machines = {}
machine_module.metamodels = {}

machine_module.metamodels.__index = setmetatable(
    machine_module.machines,
    {__index = models.models}
)

machine_module.byPart = {}

machine_module.New = function(args)
    local self = setmetatable({}, machine_module.metamodels)

    return self
end

return machine_module