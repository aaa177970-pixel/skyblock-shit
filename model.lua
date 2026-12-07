local grid = require(script.Parent["grid_module"])
local blocks = require(script.Parent["block_module"])

local model_module = {}

model_module.models = {}
model_module.metamodels = {}

model_module.metamodels.__index = setmetatable(
    model_module.models,
    {__index = blocks}
)

model_module.byPart = {}

model_module.New = function(args)
    local self = setmetatable({}, model_module.metamodels)

    local clone = args.Model:Clone()
    clone.Parent = args.Parent or game["Environment"]
    clone.Position = args.Position or Vector3.New(0, 0, 0)
    clone.Name = args.Name or "Model"

    local anchored = args.Anchored
    if anchored == nil then anchored = true end

    local can_collide = args.CanCollide
    if can_collide == nil then can_collide = true end

    local transparency = args.Transparency
    if transparency == nil then transparency = 0 end

    local color = args.Color or Color.FromRGB(255, 255, 255)

    for _, object in ipairs(clone:GetDescendants()) do
        if object:IsA("Part") then
            object.Anchored = anchored
            object.CanCollide = can_collide
            object.Transparency = transparency
            object.Color = color
        end
    end

    self.model = clone

    return self
end

return model_module