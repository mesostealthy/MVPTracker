-- initialize
local ADDON_NAME, NS = ...

-- localize stuff
local tsort                                       = _G.table.sort

-- sort table by column
function NS:SortTableByColumn(tbl, column, ascending)
	-- secret value?
	if (issecretvalue(tbl[column])) then
		-- failed
		return nil
	end

	-- create keys
	local keys = {}
	for k,v in pairs(tbl) do
		tinsert(keys, k)
	end

	-- ascending?
	if (ascending) then
		-- sort keys
		tsort(keys, function(a, b)
			if (type(a) ~= type(b)) then
				return 0
			elseif (not tbl[a][column]) then
				return -1
			elseif (not tbl[b][column]) then
				return 1
			end
			return tbl[a][column] < tbl[b][column]
		end)
	else
		-- sort keys
		tsort(keys, function(a, b)
			if (type(a) ~= type(b)) then
				return 0
			elseif (not tbl[a][column]) then
				return -1
			elseif (not tbl[b][column]) then
				return 1
			end
			return tbl[a][column] > tbl[b][column]
		end)
	end

	-- create list
	local list = {}
	for _,k in pairs(keys) do
		-- insert
		tinsert(list, tbl[k])
	end

	-- return list
	return list
end
