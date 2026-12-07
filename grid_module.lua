local grid_module = {}

local block_module = require(script.Parent["block_module"]) -- adjust path to the block module

grid_module.Grid = {
    X = {},
    Y = {},
    Z = {}
} -- Table to hold registered objects and their grid data


local MY_GRID_SIZE = 2.5 -- Default size of one block/cell in studs

grid_module.snapToGrid = function(value, grid_size)    -- takes a single dimension value (position) and adjusts it to the nearest grid point based on the specified grid size
    grid_size = grid_size or MY_GRID_SIZE
    return math.floor((value / grid_size) + 0.5) * grid_size
end

grid_module.snapVector3 = function(pos, grid_size)    -- calls snapToGrid for each dimension, returns vector3 with the adjusted values
    return Vector3.New(
        grid_module.snapToGrid(pos.x, grid_size),
        grid_module.snapToGrid(pos.y, grid_size),
        grid_module.snapToGrid(pos.z, grid_size)
    )
end

grid_module.registerToGrid = function(object) --inserts the object to the grid table with its snapped position values, so that it can be tracked and retrieved later
    grid_module.Grid.X[object] = grid_module.snapToGrid(object.Position.x)
    grid_module.Grid.Y[object] = grid_module.snapToGrid(object.Position.y)
    grid_module.Grid.Z[object] = grid_module.snapToGrid(object.Position.z)
end

grid_module.unregisterFromGrid = function(object) -- removes the object from the grid table
    grid_module.Grid.X[object] = nil
    grid_module.Grid.Y[object] = nil
    grid_module.Grid.Z[object] = nil
end

grid_module.updateRegistry = function(object) -- updates the object's position in the grid table
    grid_module.unregisterFromGrid(object)
    grid_module.registerToGrid(object)
end

grid_module.getObjectsInGrid = function(pos, grid_size) -- returns a list of all objects that are registered in the grid at the specified position
    local objects = {}
    local snapped_pos = grid_module.snapVector3(pos, grid_size)
    for object, _ in pairs(grid_module.Grid.X) do
        if grid_module.Grid.X[object] == snapped_pos.x and grid_module.Grid.Y[object] == snapped_pos.y and grid_module.Grid.Z[object] == snapped_pos.z then
            table.insert(objects, object)
        end
    end
    return objects
end

grid_module.rotateVector3 = function(rotation, object) -- 0 degrees = 0, 90 degrees = 1, 180 degrees = 2, 270 degrees = 3 and so on

    rotation = Vector3.New(
        math.floor(rotation.x * 90),
        math.floor(rotation.y * 90),
        math.floor(rotation.z * 90)
    )
    object.Rotation = Vector3.New(rotation.x, rotation.y, rotation.z)

end

grid_module.rotateY = function(rotation, object)

    object.Rotation = Vector3.New(object.Rotation.x, rotation*90, object.Rotation.z)

end

grid_module.getPositionInGrid = function(object)
    return Vector3.New(
        grid_module.Grid.X[object] or object.Position.x,
        grid_module.Grid.Y[object] or object.Position.y,
        grid_module.Grid.Z[object] or object.Position.z
    )
end

grid_module.snap = function(object, grid_size)    -- calls snapVector3 for the position of the CFrame, returns a new CFrame with the adjusted position and original rotation
    local snapped_position = grid_module.snapVector3(object.Position, grid_size)
    object.Position = snapped_position
    grid_module.registerToGrid(object, grid_size) -- Register the object to the grid
    return snapped_position
end

grid_module.volumeFromSize = function(size, grid_size)
    grid_size = grid_size or MY_GRID_SIZE
    return Vector3.New(
        math.max(1, math.ceil(size.x / grid_size)),
        math.max(1, math.ceil(size.y / grid_size)),
        math.max(1, math.ceil(size.z / grid_size))
    )
end

grid_module.volumeFromPart = function(part, grid_size)
    local size = part.Size
    grid_size = grid_size or MY_GRID_SIZE
    return grid_module.volumeFromSize(size, grid_size)
end

grid_module.gridModel = function(model, grid_size)
    grid_size = grid_size or MY_GRID_SIZE
    local a = grid_module.volumeFromPart(model, grid_size)

    local start = model.Position - Vector3.New(
        (a.X - 1) * grid_size / 2,
        (a.Y - 1) * grid_size / 2,
        (a.Z - 1) * grid_size / 2
    )

    for x = 1, a.X do
        for y = 1, a.Y do
            for z = 1, a.Z do

                local new = block_module.New({
                    premade_key = "invisible"
                })

                new.part.Position = start + Vector3.New(
                    (x - 1) * grid_size,
                    (y - 1) * grid_size,
                    (z - 1) * grid_size
                )

                grid_module.snap(new.part, grid_size)

            end
        end
    end
end

return grid_module