-- regression tests: voxelmanip writes don't touch the node metadata, stale metadata has to be removed explicitly

local mapblock_pos = {x=20, y=2, z=20}
local catalog_filename = minetest.get_worldpath() .. "/mapblocks/metadata_spec.zip"

mtt.emerge_area(mapblock_lib.get_mapblock_bounds_from_mapblock(mapblock_pos))

local function set_stale_meta(pos)
	minetest.set_node(pos, { name = "default:chest" })
	local meta = minetest.get_meta(pos)
	meta:set_string("stale", "yes")
	meta:get_inventory():set_stack("main", 1, "default:dirt 5")
end

mtt.register("clear_mapblock removes metadata", function(callback)
	local min, max = mapblock_lib.get_mapblock_bounds_from_mapblock(mapblock_pos)
	local pos = vector.add(min, {x=1, y=2, z=3})
	set_stale_meta(pos)
	assert(#minetest.find_nodes_with_meta(min, max) == 1)

	mapblock_lib.clear_mapblock(mapblock_pos)

	assert(minetest.get_node(pos).name == "air")
	assert(#minetest.find_nodes_with_meta(min, max) == 0)
	assert(minetest.get_meta(pos):get_string("stale") == "")
	callback()
end)

mtt.register("deserialize (replace) removes previous metadata", function(callback)
	local min, max = mapblock_lib.get_mapblock_bounds_from_mapblock(mapblock_pos)

	-- source mapblock: stone floor with a chest (with metadata) at another position
	mapblock_lib.clear_mapblock(mapblock_pos)
	local chest_pos = vector.add(min, {x=5, y=1, z=5})
	minetest.set_node(chest_pos, { name = "default:chest" })
	minetest.get_meta(chest_pos):set_string("kept", "yes")
	for x=0,15 do
		for z=0,15 do
			minetest.set_node(vector.add(min, {x=x, y=0, z=z}), { name = "default:stone" })
		end
	end

	local f = assert(io.open(catalog_filename, "wb"))
	local z = mtzip.zip(f)
	mapblock_lib.serialize_area_to_zip(z, mapblock_pos, mapblock_pos, { delay = 0 }):next(function()
		z:close()
		f:close()

		-- stale metadata on a floor node and on an air node
		local floor_pos = vector.add(min, {x=1, y=0, z=1})
		local air_pos = vector.add(min, {x=2, y=4, z=2})
		set_stale_meta(floor_pos)
		set_stale_meta(air_pos)

		local catalog = assert(mapblock_lib.get_catalog(catalog_filename))
		catalog:deserialize({x=0, y=0, z=0}, mapblock_pos)

		assert(minetest.get_node(floor_pos).name == "default:stone")
		assert(minetest.get_node(air_pos).name == "air")
		assert(minetest.get_meta(floor_pos):get_string("stale") == "")
		assert(minetest.get_meta(air_pos):get_string("stale") == "")
		-- serialized metadata is restored
		assert(minetest.get_meta(chest_pos):get_string("kept") == "yes")
		assert(#minetest.find_nodes_with_meta(min, max) == 1)

		os.remove(catalog_filename)
		callback()
	end):catch(function(err)
		minetest.log("error", "[mapblock_lib] metadata spec: " .. tostring(err))
		error(err)
	end)
end)
