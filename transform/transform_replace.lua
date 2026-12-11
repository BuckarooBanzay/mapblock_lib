-- returns the node name an alias points to or the name itself
local function resolve_alias(name)
	return minetest.registered_aliases[name] or name
end

-- replaces node-ids in the mapblock according to the replacement map (nodename -> replacement-nodename)
-- aliases are resolved on both sides: a source name in the replacement map also matches the stored
-- (legacy) names that are aliased to it and the other way around
function mapblock_lib.replace(replacement_map, node_mapping, mapblock)
	-- resolved-source-name -> replacement-name
	local resolved_replacement_map = {}
	for src, dst in pairs(replacement_map) do
		resolved_replacement_map[resolve_alias(src)] = dst
	end

	-- collect the names first, node_mapping is modified below
	local names = {}
	for name in pairs(node_mapping) do
		table.insert(names, name)
	end

	-- old-id -> new-id
	local nodeid_replacement_map = {}
	local next_id = -1

	for _, src in ipairs(names) do
		local dst = replacement_map[src] or resolved_replacement_map[resolve_alias(src)]
		if dst and dst ~= src then
			-- swap node-id
			local old_node_id = node_mapping[src]
			local new_id = node_mapping[dst]
			if not new_id then
				-- assign new id
				new_id = next_id
				next_id = next_id - 1
			end

			nodeid_replacement_map[old_node_id] = new_id

			node_mapping[dst] = new_id
			node_mapping[src] = nil
		end
	end
	for i, node_id in ipairs(mapblock.node_ids) do
		if nodeid_replacement_map[node_id] then
			mapblock.node_ids[i] = nodeid_replacement_map[node_id]
		end
	end
end
