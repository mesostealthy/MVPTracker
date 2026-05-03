-- initialize
local ADDON_NAME, NS = ...

-- load libaries
local LEM = LibStub:GetLibrary("LibEditMode")
local SM = LibStub:GetLibrary("LibSharedMedia-3.0")

-- global tables
NS.Frames = {}
NS.Players = {}
NS.inInstance = nil
NS.instanceType = nil
NS.scoresLoaded = false

-- local variables
local framesCreated = false

-- get anchor frame
function NS:PVPMatchResults_Get_Anchor_Frame(name)
	-- sanity check
	local settings = NS.db.global.EditMode[name]
	if (settings) then
		-- no frame?
		if (not NS.Frames[name]) then
			-- delete
			NS.db.global.EditMode[name] = nil
		end

		-- anchored?
		if (settings.Anchored) then
			-- test mode enabled?
			if (NS.isTestMode) then
				-- use test mode frame
				return NS:TestMode_Get_Frame()
			else
				-- use PVPMatchResults
				return PVPMatchResults
			end
		end
	end

	-- use UIParent
	return UIParent
end

-- refresh content
function NS:PVPMatchResults_Refresh_Content()
	-- process all
	local settings = NS.db.global.EditMode
	local hR, hG, hB = PVPMatchStyle.PanelColors[1]:GetRGB()
	local aR, aG, aB = PVPMatchStyle.PanelColors[3]:GetRGB()
	for name, data in pairs(settings) do
		-- frame exists?
		if (NS.Frames[name]) then
			-- get anchoredTo
			local anchoredTo = NS:PVPMatchResults_Get_Anchor_Frame(name)
			if (anchoredTo) then
				-- update position / show
				NS.Frames[name]:ClearAllPoints()
				NS.Frames[name]:SetPoint(settings[name].point, anchoredTo, settings[name].point, settings[name].x, settings[name].y)
			end

			-- setup sort criteria
			local sortedPlayers = CopyTable(NS.Players)
			local sortColumn = NS.Constants[name].SortColumn
			local criteria = {
				{ field = "faction", order = "DESC" },
				{ field = sortColumn, order = "DESC" },
				{ field = "name", order = "ASC" }
			}

			-- sort table by columns
			NS:SortTableByColumns(sortedPlayers, criteria)
			if (sortedPlayers and (#sortedPlayers > 0)) then
				-- process all
				local index = 1
				for _, info in ipairs(sortedPlayers) do
					-- no bars?
					if (not NS.Frames[name].bars[index]) then
						-- finished
						break
					end

					-- horde only?
					if ((data.faction == 0) and (info.faction == 0)) then
						-- setup stuff
						NS.Frames[name].bars[index].bg:SetVertexColor(hR, hG, hB)
						NS.Frames[name].bars[index].name:SetText(info.name)
						NS.Frames[name].bars[index].amount:SetText(AbbreviateNumbers(info[sortColumn]))
						index = index + 1
					-- alliance only?
					elseif ((data.faction == 1) and (info.faction == 1)) then
						-- set text
						NS.Frames[name].bars[index].bg:SetVertexColor(aR, aG, aB)
						NS.Frames[name].bars[index].name:SetText(info.name)
						NS.Frames[name].bars[index].amount:SetText(AbbreviateNumbers(info[sortColumn]))
						index = index + 1
					-- all?
					elseif (data.faction == -1) then
						-- horde?
						if (info.faction == 0) then
							-- setup stuff
							NS.Frames[name].bars[index].bg:SetVertexColor(hR, hG, hB)
							NS.Frames[name].bars[index].name:SetText(info.name)
							NS.Frames[name].bars[index].amount:SetText(AbbreviateNumbers(info[sortColumn]))
							index = index + 1
						-- alliance
						elseif (info.faction == 1) then
							-- set text
							NS.Frames[name].bars[index].bg:SetVertexColor(aR, aG, aB)
							NS.Frames[name].bars[index].name:SetText(info.name)
							NS.Frames[name].bars[index].amount:SetText(AbbreviateNumbers(info[sortColumn]))
							index = index + 1
						end
					end
				end
			end
		end
	end
end

-- frame update
function NS:PVPMatchResults_Frame_Update(name)
	-- not battleground instance?
	if (NS.instanceType ~= "pvp") then
		-- finished
		return
	end

	-- sanity checks
	local settings = NS.db.global.EditMode[name]
	if (settings and NS.Frames[name]) then
		-- process all
		local frame = NS.Frames[name]
		for i = 1, 10 do
			-- shown?
			if (i <= settings.NumPlayers) then
				-- show
				frame.bars[i]:Show()
			else
				-- hide
				frame.bars[i]:Hide()
			end

			-- update size
			frame:SetSize(NS.Constants.FrameWidth, NS.Constants.HeaderHeight + (NS.Constants.BarHeight * settings.NumPlayers))

			-- get anchoredTo
			local anchoredTo = NS:PVPMatchResults_Get_Anchor_Frame(name)
			if (anchoredTo) then
				-- update position
				frame:ClearAllPoints()
				frame:SetPoint(settings.point, anchoredTo, settings.point, settings.x, settings.y)
			end
		end
	end
end


-- create frames
function NS:PVPMatchResults_Create_Frames()
	-- frames already created?
	if (framesCreated) then
		-- finished
		return
	end

	-- process all
	local settings = NS.db.global.EditMode
	for name, data in pairs(settings) do
		-- create frame
		NS.Frames[name] = NS.Frames[name] or CreateFrame("Frame", name, UIParent)
		if (NS.Frames[name]) then
			-- get panel colors
			local hR, hG, hB = PVPMatchStyle.PanelColors[1]:GetRGB()
			local aR, aG, aB = PVPMatchStyle.PanelColors[3]:GetRGB()

			-- setup frame
			NS.Frames[name].bars = {}
			NS.Frames[name]:SetSize(NS.Constants.FrameWidth, NS.Constants.HeaderHeight + (NS.Constants.BarHeight * 10))
			NS.Frames[name]:SetFrameStrata("HIGH")
			NS.Frames[name]:SetToplevel(true)
			NS.Frames[name]:Hide()

			-- get anchor
			local anchoredTo = NS:PVPMatchResults_Get_Anchor_Frame(name)
			if (anchoredTo) then
				-- update position
				NS.Frames[name]:ClearAllPoints()
				NS.Frames[name]:SetPoint(data.point, anchoredTo, data.point, data.x, data.y)
			end

			-- create header frame
			NS.Frames[name].header = NS.Frames[name].header or CreateFrame("Frame", nil, NS.Frames[name])
			NS.Frames[name].header:SetSize(NS.Constants.FrameWidth, NS.Constants.HeaderHeight)
			NS.Frames[name].header:SetPoint("TOPLEFT", NS.Frames[name], "TOPLEFT", 0, 0)
			NS.Frames[name].header.bg = NS.Frames[name].header.bg or NS.Frames[name].header:CreateTexture(nil, "BACKGROUND")
			NS.Frames[name].header.bg:SetAllPoints()
			NS.Frames[name].header.bg:SetColorTexture(0, 0, 0, 1)

			-- create header text string
			NS.Frames[name].header.text = NS.Frames[name].header.text or NS.Frames[name].header:CreateFontString(nil, "ARTWORK", "Game42Font")
			NS.Frames[name].header.text:SetSize(NS.Constants.FrameWidth, NS.Constants.HeaderHeight)
			NS.Frames[name].header.text:SetJustifyH("CENTER")
			NS.Frames[name].header.text:SetPoint("TOPLEFT", 0, -2)
			NS.Frames[name].header.text:SetTextColor(1, 1, 1, 1)
			NS.Frames[name].header.text:SetText(NS.Constants[name].HeaderText)

			-- create bar frames
			local posY = 0
			local alpha = 0.80
			for i = 1, 10 do
				-- create bar frame
				NS.Frames[name].bars[i] = NS.Frames[name].bars[i] or CreateFrame("Button", nil, NS.Frames[name])
				NS.Frames[name].bars[i]:SetAlpha(alpha)
				NS.Frames[name].bars[i]:SetSize(NS.Constants.FrameWidth, NS.Constants.BarHeight)
				NS.Frames[name].bars[i]:SetPoint("TOPLEFT", NS.Frames[name], "TOPLEFT", 0, posY - NS.Constants.HeaderHeight)
				NS.Frames[name].bars[i].bg = NS.Frames[name].bars[i].bg or NS.Frames[name].bars[i]:CreateTexture(nil, "BACKGROUND")
				NS.Frames[name].bars[i].bg:SetAllPoints()
				NS.Frames[name].bars[i].bg:SetTexture("Interface\\WorldStateFrame\\WorldStateFinalScore-Highlight")
				if (settings[name].faction == 0) then
					NS.Frames[name].bars[i].bg:SetVertexColor(hR, hG, hB)
				elseif (settings[name].faction == 1) then
					NS.Frames[name].bars[i].bg:SetVertexColor(aR, aG, aB)
				end

				-- create bar name string
				NS.Frames[name].bars[i].name = NS.Frames[name].bars[i].name or NS.Frames[name].bars[i]:CreateFontString(nil, "ARTWORK", "Game12Font")
				NS.Frames[name].bars[i].name:SetSize(NS.Constants.NameWidth, NS.Constants.BarHeight)
				NS.Frames[name].bars[i].name:SetPoint("TOPLEFT", NS.Frames[name].bars[i], "TOPLEFT", 5, 0)
				NS.Frames[name].bars[i].name:SetTextColor(1, 1, 1, 1)
				NS.Frames[name].bars[i].name:SetJustifyH("LEFT")

				-- create bar amount string
				NS.Frames[name].bars[i].amount = NS.Frames[name].bars[i].amount or NS.Frames[name].bars[i]:CreateFontString(nil, "ARTWORK", "Game12Font")
				NS.Frames[name].bars[i].amount:SetSize(NS.Constants.AmountWidth, NS.Constants.BarHeight)
				NS.Frames[name].bars[i].amount:SetPoint("TOPRIGHT", NS.Frames[name].bars[i], "TOPRIGHT", -5, 0)
				NS.Frames[name].bars[i].amount:SetTextColor(1, 1, 1, 1)
				NS.Frames[name].bars[i].amount:SetJustifyH("RIGHT")

				-- next
				if (alpha == 0.80) then alpha = 0.75 else alpha = 0.80 end
				posY = posY - NS.Constants.BarHeight
			end
		end
	end

	-- on hide
	PVPMatchResults:HookScript("OnHide", function()
		-- process all
		for name, frame in pairs(NS.Frames) do
			-- shown?
			if (frame:IsShown()) then
				-- hide
				frame:Hide()
			end
		end
	end)

	-- on show
	PVPMatchResults:HookScript("OnShow", function()
		-- not battleground instance?
		if (NS.instanceType ~= "pvp") then
			-- finished
			return
		end

		-- check PVPMatchResults selectedTab
		local selectedTab = PanelTemplates_GetSelectedTab(PVPMatchResults)
		if (selectedTab ~= 1) then
			-- set battlefield score faction to ALL
			SetBattlefieldScoreFaction(-1)
		else
			-- process all
			for name, frame in pairs(NS.Frames) do
				-- not shown?
				if (not frame:IsShown()) then
					-- show
					frame:Show()
				end
			end
		end
	end)

	-- register callbacks
	LEM:RegisterCallback("enter", function()
		-- TODO: Something extra when Edit Mode has been opened?
	end)
	LEM:RegisterCallback("exit", function()
		-- TODO: Something extra when Edit Mode has been closed?
	end)
	LEM:RegisterCallback("layout", function(layout)
		-- process all
		for name, frame in pairs(NS.Frames) do
			-- frame update
			NS:PVPMatchResults_Frame_Update(name)
		end
	end)

	-- position changed
	local function onPositionChanged(frame, layout, point, x, y)
		-- sanity check
		local name = frame:GetName()
		local settings = NS.db.global.EditMode[name]
		local defaults = NS.GlobalDefaults.global.EditMode[name]
		if (settings and defaults) then
			-- resetting?
			if (defaults and (defaults.point == point) and (defaults.x == x) and (defaults.y == y)) then
				-- anchored
				settings.Anchored = true
			else
				-- not achored
				settings.Anchored = false
			end

			-- update layout
			settings.point = point
			settings.x = x
			settings.y = y
			NS:PVPMatchResults_Frame_Update(name)
		end
	end

	-- add frame settings
	local function AddFrameSettings(frame, defaults)
		-- add number of players [slider]
		LEM:AddFrameSettings(frame, {
			{
				name = "Faction Data Used",
				kind = LEM.SettingType.Dropdown,
				default = defaults.faction,
				get = function(layout)
					--- sanity check
					local name = frame:GetName()
					local settings = NS.db.global.EditMode[name]
					if (not settings) then
						-- initialize
						NS.db.global.EditMode[name] = CopyTable(defaults)
						settings = NS.db.global.EditMode[name]
					end
					return settings.faction
				end,
				set = function(layout, value)
					-- sanity check
					local name = frame:GetName()
					local settings = NS.db.global.EditMode[name]
					if (not settings) then
						-- initialize
						NS.db.global.EditMode[name] = CopyTable(defaults)
						settings = NS.db.global.EditMode[name]
					end

					-- invalid faction
					if (not settings.faction or (settings.faction < -1) or (settings.faction > 1)) then
						-- reset
						value = defaults.faction
					end

					-- update
					settings.faction = value
					NS:PVPMatchResults_Frame_Update(name)
					NS:PVPMatchResults_Refresh_Content()
				end,
				values = {
					{ text = "All", value = -1 },
					{ text = "Horde", value = 0 },
					{ text = "Alliance", value = 1 },
				},
			},
			{
				name = "Number of Players",
				kind = LEM.SettingType.Slider,
				default = 10,
				get = function(layout)
					-- sanity check
					local name = frame:GetName()
					local settings = NS.db.global.EditMode[name]
					if (not settings) then
						-- initialize
						NS.db.global.EditMode[name] = CopyTable(defaults)
						settings = NS.db.global.EditMode[name]
					end

					-- invalid number of players?
					if (not settings.NumPlayers) then
						-- force default
						settings.NumPlayers = 10
					end
					return settings.NumPlayers
				end,
				set = function(layout, value)
					-- sanity check
					local name = frame:GetName()
					local settings = NS.db.global.EditMode[name]
					if (not settings) then
						-- initialize
						NS.db.global.EditMode[name] = CopyTable(defaults)
						settings = NS.db.global.EditMode[name]
					end

					-- invalid number of players?
					if ((settings.NumPlayers < 1) or (settings.NumPlayers > 10)) then
						-- reset
						settings.NumPlayers = 10
					end

					-- update
					settings.NumPlayers = value
					NS:PVPMatchResults_Frame_Update(name)
				end,
				minValue = 1,
				maxValue = 10,
				valueStep = 1,
				formatter = function(value)
					return value
				end,
			}
		})
	end

	-- process all
	local settings = NS.db.global.EditMode
	local defaults = NS.GlobalDefaults.global.EditMode
	for name, data in pairs(settings) do
		-- add frame / settings
		LEM:AddFrame(NS.Frames[name], onPositionChanged, defaults[name])
		AddFrameSettings(NS.Frames[name], defaults[name])
	end

	-- frames created
	framesCreated = true
end

-- event handler
local function OnEvent(self, event, ...)
	-- PLAYER_ENTERING_WORLD?
	if (event == "PLAYER_ENTERING_WORLD") then
		-- is in instance?
		NS.scoresLoaded = false
		NS.inInstance, NS.instanceType = IsInInstance()
	-- PLAYER_LEAVING_WORLD?
	elseif (event == "PLAYER_LEAVING_WORLD") then
		-- process all
		NS.scoresLoaded = false
		for name, frame in pairs(NS.Frames) do
			-- shown?
			if (frame:IsShown()) then
				-- hide
				frame:Hide()
			end
		end
	-- PVP_MATCH_COMPLETE?
	elseif (event == "PVP_MATCH_COMPLETE") then
		-- not battleground instance?
		if (NS.instanceType ~= "pvp") then
			-- finished
			return
		end

		-- check PVPMatchResults selectedTab
		NS.scoresLoaded = false
		local selectedTab = PanelTemplates_GetSelectedTab(PVPMatchResults)
		if (selectedTab ~= 1) then
			-- set battlefield score faction to ALL
			SetBattlefieldScoreFaction(-1)
		end
	-- UPDATE_BATTLEFIELD_SCORE?
	elseif (event == "UPDATE_BATTLEFIELD_SCORE") then
		-- not battleground instance?
		if (NS.instanceType ~= "pvp") then
			-- finished
			return
		end

		-- check match state
		local state = C_PvP.GetActiveMatchState()
		if (state == Enum.PvPMatchState.Complete) then
			-- scores not loaded  yet?
			if (not NS.scoresLoaded) then
				-- check PVPMatchResults selectedTab
				local selectedTab = PanelTemplates_GetSelectedTab(PVPMatchResults)
				if (selectedTab ~= 1) then
					-- set battlefield score faction to ALL
					SetBattlefieldScoreFaction(-1)
				else
					-- process all
					NS.Players = {}
					for i=1, GetNumBattlefieldScores() do
						-- get score info
						local info = C_PvP.GetScoreInfo(i)
						if (info and info.name) then
							-- insert
							tinsert(NS.Players, info)
						end
					end

					-- refresh content
					NS:PVPMatchResults_Refresh_Content()

					-- process all
					for name, frame in pairs(NS.Frames) do
						-- not shown?
						if (not frame:IsShown()) then
							-- show
							frame:Show()
						end
					end

					-- scores loaded
					NS.scoresLoaded = true
				end
			end
		end
	end
end

-- event frame
local f = CreateFrame("Frame", nil, UIParent)
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LEAVING_WORLD")
f:RegisterEvent("PVP_MATCH_ACTIVE")
f:RegisterEvent("UPDATE_BATTLEFIELD_SCORE")
f:SetScript("OnEvent", OnEvent)
