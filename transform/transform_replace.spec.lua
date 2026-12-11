minetest.register_alias("mapblock_lib:legacy_stone", "default:stone")

mtt.register("mapblock_lib.replace", function(callback)
    local node_mapping = { ["air"] = 0, ["default:stone"] = 1, ["default:dirt"] = 2 }
    local mapblock = { node_ids = {0, 1, 2, 1} }

    mapblock_lib.replace({ ["default:stone"] = "default:gravel" }, node_mapping, mapblock)
    assert(node_mapping["default:stone"] == nil)
    local gravel_id = node_mapping["default:gravel"]
    assert(gravel_id)
    assert(mapblock.node_ids[1] == 0)
    assert(mapblock.node_ids[2] == gravel_id)
    assert(mapblock.node_ids[3] == 2)
    assert(mapblock.node_ids[4] == gravel_id)

    callback()
end)

mtt.register("mapblock_lib.replace (into existing node)", function(callback)
    local node_mapping = { ["air"] = 0, ["default:stone"] = 1 }
    local mapblock = { node_ids = {0, 1} }

    mapblock_lib.replace({ ["default:stone"] = "air" }, node_mapping, mapblock)
    assert(node_mapping["default:stone"] == nil)
    assert(node_mapping["air"] == 0)
    assert(mapblock.node_ids[1] == 0)
    assert(mapblock.node_ids[2] == 0)

    callback()
end)

mtt.register("mapblock_lib.replace (stored alias name)", function(callback)
    -- the stored name is an alias of the name in the replacement map
    local node_mapping = { ["air"] = 0, ["mapblock_lib:legacy_stone"] = 1 }
    local mapblock = { node_ids = {0, 1} }

    mapblock_lib.replace({ ["default:stone"] = "air" }, node_mapping, mapblock)
    assert(node_mapping["mapblock_lib:legacy_stone"] == nil)
    assert(mapblock.node_ids[2] == 0)

    callback()
end)

mtt.register("mapblock_lib.replace (alias in replacement map)", function(callback)
    -- the name in the replacement map is an alias of the stored name
    local node_mapping = { ["air"] = 0, ["default:stone"] = 1 }
    local mapblock = { node_ids = {0, 1} }

    mapblock_lib.replace({ ["mapblock_lib:legacy_stone"] = "air" }, node_mapping, mapblock)
    assert(node_mapping["default:stone"] == nil)
    assert(mapblock.node_ids[2] == 0)

    callback()
end)
