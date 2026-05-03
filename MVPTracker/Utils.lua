-- initialize
local ADDON_NAME, NS = ...

-- localize stuff
local ipairs                                      = _G.ipairs
local issecretvalue                               = _G.issecretvalue
local tsort                                       = _G.table.sort

-- sort table by columns / criteria
function NS:SortTableByColumns(data, criteria)
	-- check for secrets
	for _, criterion in ipairs(criteria) do
		-- secret value?
		local field = criterion.field
		if (issecretvalue(data[field])) then
			-- finished
			return
		end
	end

	-- sort table
	tsort(data, function(a, b)
		-- process all criteria
		for _, criterion in ipairs(criteria) do
			-- check if field is different
			local field = criterion.field
			local order = criterion.order or "ASC"
			if a[field] ~= b[field] then
				-- descending?
				if order == "DESC" then
					return a[field] > b[field]
				else
					return a[field] < b[field]
				end
			end
		end

		-- all equal
		return false
	end)
end

-- sort table by column
function NS:SortTableByColumn(data, column, order)
	-- sort table by columns / criteria
	local criteria = { field = column, order = order and "ASC" or "DESC" }
	NS:SortTableByColumns(data, {criteria})
end
