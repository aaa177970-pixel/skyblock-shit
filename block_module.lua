local grid_module = require(script.Parent["grid_module"]) -- adjust path to your grid module

local block_module = {}


block_module.blocks = {}
block_module.metablocks = {}
block_module.metablocks.__index = block_module.blocks

block_module.partRegistry = {} -- Maps Polytoria Part -> Lua block object

block_module.New = function(args)
    local self = setmetatable({}, block_module.metablocks)

    if args.premade_key and not args.recursion then
        return self:Make(args.premade_key, args) -- returns the actual premade block created inside Make
    end

    self.hp = args.hp or 1
    self.position = args.position or Vector3.New(0, 0, 0)
    self.interactionAllowed = (args.interactionAllowed ~= nil) and args.interactionAllowed or true

    -- Create the Polytoria engine Part
    local part = Instance.New("Part")
    part.Name = args.name or "Block"
    part.Size = args.size or Vector3.New(2.5, 2.5, 2.5)
    part.Position = args.position or Vector3.New(0, 0, 0)
    part.Anchored = args.anchored or true
    part.Parent = args.parent or game["Environment"]
    part.Transparency = args.transparency or 0
    part.CanCollide = args.canCollide or true

    -- Snap to grid and sync positions
    self.position = grid_module.snap(part) or vector3.New(0, 0, 0)
    self.part = part

    -- map the engine Part back to this Lua object
    block_module.partRegistry[part] = self

    return self
end

-- Example method shared by all blocks via metatable
function block_module.blocks:Damage(amount)
    self.hp -= amount
    if self.hp <= 0 then
        self:Destroy()
    end
end

function block_module.blocks:Destroy()
    if self.part then
        grid_module.unregisterFromGrid(self.part)
        block_module.byPart[self.part] = nil
        self.part:Destroy()
        self.part = nil
    end
end

function block_module.blocks:Make(premade_key, args)  -- turns the block into a premade
    if premade[premade_key] then

        local premade_data = table.clone(premade[premade_key])
        if args then
            for k, v in pairs(args) do
                if premade_data[k] == nil then
                    premade_data[k] = v
                end
            end
        end
        premade_data.recursion = true -- prevent infinite recursion

        if self.part then
            self.part.Name = premade_data.name
            self.hp = premade_data.hp
            return self
        end

        return block_module.New(premade_data)

    else
        print("Premade key not found: " .. tostring(premade_key))
    end

end

function block_module.blocks:RotateVector3(rotation, object) -- 0 degrees = 0, 90 degrees = 1, 180 degrees = 2, 270 degrees = 3 and so on

    rotation = Vector3.New(
        math.abs(rotation.x * 90),
        math.abs(rotation.y * 90),
        math.abs(rotation.z * 90)
    )
    object.Rotation = Vector3.New(rotation.x, rotation.y, rotation.z)

end

function block_module.blocks:RotateY(rotation, object)

    object.Rotation = Vector3.New(object.Rotation.x, math.abs(rotation*90), object.Rotation.z)

end

return block_module