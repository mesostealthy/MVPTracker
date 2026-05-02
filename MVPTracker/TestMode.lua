-- initialize
local ADDON_NAME, NS = ...

-- load libaries
local LEM = LibStub:GetLibrary("LibEditMode")
local SM = LibStub:GetLibrary("LibSharedMedia-3.0")

-- local variables
local MVPTFrame = nil
local prevSort = "name"
local hasTooltip = false
local sortAscending = true
local isAbbreviated = true
local useAlternateColor = false

-- get player data
local function TestMode_Get_Player_Data(...)
	-- return player data
	local index = ...
	return NS.Players[index]
end

-- build roster
function NS:TestMode_Build_Roster()
	-- create fake roster
	local name, damageDone, healingDone, killingBlows, deaths
	for i = 1, 40 do
		-- create ally
		deaths = math.random(0, 25)
		killingBlows = math.random(0, 50)
		name = "Ally" .. i .. "-Realm" .. i
		damageDone = math.random(0, 200000000)
		healingDone = math.random(0, 200000000)
		tinsert(NS.Players, { faction = 0, name = name, damageDone = tonumber(damageDone), healingDone = tonumber(healingDone), killingBlows = killingBlows, deaths = deaths })

		-- create enemy
		deaths = math.random(0, 25)
		killingBlows = math.random(0, 50)
		name = "Enemy" .. i .. "-Realm" .. i
		damageDone = math.random(0, 200000000)
		healingDone = math.random(0, 200000000)
		tinsert(NS.Players, { faction = 1, name = name, damageDone = tonumber(damageDone), healingDone = tonumber(healingDone), killingBlows = killingBlows, deaths = deaths })
	end
end

-- get frame
function NS:TestMode_Get_Frame()
	-- return MVPTFrame
	return MVPTFrame
end

-- refresh content
function NS:TestMode_Refresh_Content()
	-- sort by name
	sortAscending = true
	local tabID = MVPTFrame.selectedTab
	NS.Players = NS:SortTableByColumn(NS.Players, MVPTFrame.sortType, sortAscending)
	local dataProvider = CreateDataProvider()
	for index, info in pairs(NS.Players) do
		-- all?
		if (tabID == 1) then
			-- insert
			dataProvider:Insert({index=index})
		-- alliance only?
		elseif (tabID == 2) then
			-- alliance faction?
			if (info.faction == 1) then
				-- insert
				dataProvider:Insert({index=index})
			end
		-- horde only?
		elseif (tabID == 3) then
			-- horde faction?
			if (info.faction == 0) then
				-- insert
				dataProvider:Insert({index=index})
			end
		end
	end

	-- finalize
	MVPTFrame.scrollBox:SetDataProvider(dataProvider, ScrollBoxConstants.RetainScrollPosition)
	sortAscending = not sortAscending
	prevSort = MVPTFrame.sortType
end

-- create frame
function NS:TestMode_Create_Frame()
	-- already created?
	if (MVPTFrame) then
		-- finished
		return
	end

	-- create match result frames
	NS:PVPMatchResults_Create_Frames()

	-- build roster
	NS:TestMode_Build_Roster()

	-- create frame
	MVPTFrame = MVPTFrame or CreateFrame("Frame", nil, UIParent)
	MVPTFrame:EnableMouse(true)
	MVPTFrame:SetFrameStrata("HIGH")
	MVPTFrame:SetPoint("CENTER")
	MVPTFrame:SetSize(1024, 620)
	MVPTFrame:SetToplevel(true)
	MVPTFrame:Hide()

	-- setup close button
	MVPTFrame.CloseButton = MVPTFrame.CloseButton or CreateFrame("Button", nil, MVPTFrame, "UIPanelCloseButton")
	MVPTFrame.CloseButton:SetPoint("TOPRIGHT", 3.6, 3)
	UIPanelCloseButton_SetBorderAtlas(MVPTFrame.CloseButton, "UI-Frame-GenericMetal-ExitButtonBorder", -1, 1)

	-- has ElvUI?
	if (ElvUI) then
		-- skin close button
		local E, L, V, P, G = unpack(ElvUI)
		local S = E:GetModule('Skins')
		S:HandleCloseButton(MVPTFrame.CloseButton)
	end

	-- create frame background texture
	MVPTFrame.background = MVPTFrame.background or MVPTFrame:CreateTexture(nil, "BACKGROUND")
	MVPTFrame.background:SetAllPoints()
	MVPTFrame.background:SetAtlas("groupfinder-background", true)

	-- create content frame
	MVPTFrame.content = MVPTFrame.content or CreateFrame("Frame", nil, MVPTFrame)
	MVPTFrame.content:SetPoint("TOPLEFT", 30, -90)
	MVPTFrame.content:SetPoint("BOTTOMRIGHT", -30, 97)
	MVPTFrame.content.background = MVPTFrame.content.background or MVPTFrame.content:CreateTexture(nil, "BACKGROUND")
	MVPTFrame.content.background:SetAllPoints()
	MVPTFrame.content.background:SetAtlas("pvpscoreboard-background")

	-- create categories frame
	MVPTFrame.content.scrollCategories = MVPTFrame.content.scrollCategories or CreateFrame("Frame", nil, MVPTFrame.content)
	MVPTFrame.content.scrollCategories:SetHeight(50)
	MVPTFrame.content.scrollCategories:SetPoint("TOPLEFT", 3, -3)
	MVPTFrame.content.scrollCategories:SetPoint("TOPRIGHT", -25, -3)

	-- create scroll box frame
	MVPTFrame.content.scrollBox = MVPTFrame.content.scrollBox or CreateFrame("Frame", nil, MVPTFrame.content, "WowScrollBoxList")
	MVPTFrame.content.scrollBox:SetHeight(256)
	MVPTFrame.content.scrollBox:SetPoint("TOPLEFT", MVPTFrame.content.scrollCategories, "BOTTOMLEFT")
	MVPTFrame.content.scrollBox:SetPoint("TOPRIGHT", MVPTFrame.content.scrollCategories, "BOTTOMRIGHT")

	-- create scroll bar frame
	MVPTFrame.content.scrollBar = MVPTFrame.content.scrollBar or CreateFrame("EventFrame", nil, MVPTFrame.content, "MinimalScrollBar")
	MVPTFrame.content.scrollBar:SetPoint("TOPLEFT", MVPTFrame.content, "TOPRIGHT", -17, -8)
	MVPTFrame.content.scrollBar:SetPoint("BOTTOMLEFT", MVPTFrame.content, "BOTTOMRIGHT", -17, 128)

	-- create tab container frame
	MVPTFrame.content.tabContainer = MVPTFrame.content.tabContainer or CreateFrame("Frame", nil, MVPTFrame.content)
	MVPTFrame.content.tabContainer:SetHeight(42)
	MVPTFrame.content.tabContainer:SetPoint("TOP", MVPTFrame.content.scrollBox, "BOTTOM")
	MVPTFrame.content.tabContainer:SetPoint("LEFT", MVPTFrame.content, "BOTTOMLEFT")
	MVPTFrame.content.tabContainer:SetPoint("TOPRIGHT")

	-- create match making text string
	MVPTFrame.content.tabContainer.matchmakingText = MVPTFrame.content.tabContainer.matchmakingText or MVPTFrame.content.tabContainer:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	MVPTFrame.content.tabContainer.matchmakingText:SetJustifyH("RIGHT")
	MVPTFrame.content.tabContainer.matchmakingText:SetPoint("RIGHT", -10, 0)

	-- create tab group frame
	MVPTFrame.content.tabContainer.tabGroup = MVPTFrame.content.tabContainer.tabGroup or CreateFrame("Frame", nil, MVPTFrame.content.tabContainer)
	MVPTFrame.content.tabContainer.tabGroup:SetSize(1, 1)
	MVPTFrame.content.tabContainer.tabGroup:SetPoint("TOPLEFT", 10, -50)

	-- create tab grouip buttons
	MVPTFrame.content.tabContainer.tabGroup.tab1 = MVPTFrame.content.tabContainer.tabGroup.tab1 or CreateFrame("Button", nil, MVPTFrame.content.tabContainer.tabGroup, "PanelTabButtonTemplate")
	MVPTFrame.content.tabContainer.tabGroup.tab1:SetID(1)
	MVPTFrame.content.tabContainer.tabGroup.tab1:SetPoint("TOPLEFT", 0, 46)
	MVPTFrame.content.tabContainer.tabGroup.tab2 = MVPTFrame.content.tabContainer.tabGroup.tab2 or CreateFrame("Button", nil, MVPTFrame.content.tabContainer.tabGroup, "PanelTabButtonTemplate")
	MVPTFrame.content.tabContainer.tabGroup.tab2:SetID(2)
	MVPTFrame.content.tabContainer.tabGroup.tab3 = MVPTFrame.content.tabContainer.tabGroup.tab3 or CreateFrame("Button", nil, MVPTFrame.content.tabContainer.tabGroup, "PanelTabButtonTemplate")
	MVPTFrame.content.tabContainer.tabGroup.tab3:SetID(3)

	-- create header string
	MVPTFrame.header = MVPTFrame.header or MVPTFrame:CreateFontString(nil, "ARTWORK", "Game42Font")
	MVPTFrame.header:SetJustifyH("CENTER")
	MVPTFrame.header:SetJustifyV("MIDDLE")
	MVPTFrame.header:SetPoint("TOP", 0, -25)
	MVPTFrame.header:SetPoint("BOTTOM", MVPTFrame.content, "TOP")
	MVPTFrame.header:SetShadowOffset(1, -1)
	MVPTFrame.header:SetText(PVP_SCOREBOARD_MATCH_COMPLETE)

	-- create glow top texture
	MVPTFrame.glowTop = MVPTFrame.glowTop or MVPTFrame:CreateTexture(nil, "BORDER")
	MVPTFrame.glowTop:SetAtlas("pvpscoreboard-header-glow", true)
	MVPTFrame.glowTop:SetBlendMode("ADD")
	MVPTFrame.glowTop:SetPoint("TOP", MVPTFrame.content, "TOP", 0, 108)

	-- on tab group changed
	function MVPTFrame:OnTabGroupClicked(frame)
		-- sort by column
		local tabID = frame:GetID()
		PanelTemplates_SetTab(MVPTFrame, tabID)
		NS.Players = NS:SortTableByColumn(NS.Players, "name", true)
		local dataProvider = CreateDataProvider()
		for index, info in pairs(NS.Players) do
			-- all?
			if (tabID == 1) then
				-- insert
				dataProvider:Insert({index=index})
			-- alliance only?
			elseif (tabID == 2) then
				-- alliance faction?
				if (info.faction == 1) then
					-- insert
					dataProvider:Insert({index=index})
				end
			-- horde only?
			elseif (tabID == 3) then
				-- horde faction?
				if (info.faction == 0) then
					-- insert
					dataProvider:Insert({index=index})
				end
			end
		end

		-- finalize
		MVPTFrame.scrollBox:SetDataProvider(dataProvider, ScrollBoxConstants.RetainScrollPosition)
		MVPTFrame.selectedTab = tabID
		sortAscending = true
		prevSort = "name"
	end

	-- finalize tabs / quick access
	MVPTFrame.scrollBox = MVPTFrame.content.scrollBox
	MVPTFrame.scrollBar = MVPTFrame.content.scrollBar
	MVPTFrame.scrollCategories = MVPTFrame.content.scrollCategories
	MVPTFrame.tabGroup = MVPTFrame.content.tabContainer.tabGroup
	MVPTFrame.tab1 = MVPTFrame.tabGroup.tab1
	MVPTFrame.tab2 = MVPTFrame.tabGroup.tab2
	MVPTFrame.tab3 = MVPTFrame.tabGroup.tab3
	MVPTFrame.Tabs = {MVPTFrame.tab1, MVPTFrame.tab2, MVPTFrame.tab3}
	PanelTemplates_SetNumTabs(MVPTFrame, #MVPTFrame.Tabs)
	for k, tab in pairs(MVPTFrame.Tabs) do
		-- setup on click
		tab:SetScript("OnClick", function()
			-- on tab grouop clicked
			MVPTFrame:OnTabGroupClicked(tab)
		end)
	end
	PanelTemplates_SetTab(MVPTFrame, 1)
	MVPTFrame.tab1:SetText(ALL)
	MVPTFrame.tab2:SetText(PVP_TAB_FILTER_COUNTED:format(FACTION_ALLIANCE, 40))
	MVPTFrame.tab3:SetText(PVP_TAB_FILTER_COUNTED:format(FACTION_HORDE, 40))

	-- create data provider / add columns
	MVPTFrame.tableBuilder = CreateTableBuilder()
	MVPTFrame.tableBuilder:SetHeaderContainer(MVPTFrame.scrollCategories)
	MVPTFrame.tableBuilder:Reset()
	MVPTFrame.tableBuilder:SetDataProvider(TestMode_Get_Player_Data)
	MVPTFrame.tableBuilder:SetTableMargins(5)
	MVPTFrame.tableBuilder:SetHeaderContainer(MVPTFrame.scrollCategories)
	local column = MVPTFrame.tableBuilder:AddColumn()
	column:ConstructHeader("BUTTON", "TestModeHeaderStringTemplate", NAME, "LEFT", "name")
	column:ConstructCells("BUTTON", "TestModeCellNameTemplate", useAlternateColor)
	column:SetFillConstraints(1.0, 4)
	column = MVPTFrame.tableBuilder:AddColumn()
	column:ConstructHeader("BUTTON", "TestModeHeaderStringTemplate", SCORE_KILLING_BLOWS, "CENTER", "killingBlows", KILLING_BLOW_TOOLTIP_TITLE, KILLING_BLOW_TOOLTIP)
	column:ConstrainToHeader(15)
	column:ConstructCells("FRAME", "TestModeCellStringTemplate", "killingBlows", useAlternateColor)
	column = MVPTFrame.tableBuilder:AddColumn()
	column:ConstructHeader("BUTTON", "TestModeHeaderStringTemplate", DEATHS, "CENTER", "deaths", DEATHS_TOOLTIP_TITLE, DEATHS_TOOLTIP)
	column:ConstrainToHeader(15)
	column:ConstructCells("FRAME", "TestModeCellStringTemplate", "deaths", useAlternateColor)
	column = MVPTFrame.tableBuilder:AddColumn()
	column:ConstructHeader("BUTTON", "TestModeHeaderStringTemplate", SCORE_DAMAGE_DONE, "CENTER", "damageDone", DAMAGE_DONE_TOOLTIP_TITLE, DAMAGE_DONE_TOOLTIP)
	column:ConstrainToHeader(15)
	column:ConstructCells("FRAME", "TestModeCellStringTemplate", "damageDone", useAlternateColor, isAbbreviated, hasTooltip)
	column = MVPTFrame.tableBuilder:AddColumn()
	column:ConstructHeader("BUTTON", "TestModeHeaderStringTemplate", SCORE_HEALING_DONE, "CENTER", "healingDone", HEALING_DONE_TOOLTIP_TITLE, HEALING_DONE_TOOLTIP)
	column:ConstrainToHeader(15)
	column:ConstructCells("FRAME", "TestModeCellStringTemplate", "healingDone", useAlternateColor, isAbbreviated, hasTooltip)
	local view = CreateScrollBoxListLinearView()
	view:SetElementInitializer("PVPTableRowTemplate", function(button, elementData) end)
	view:SetElementResetter(function(button) end)
	ScrollUtil.InitScrollBoxListWithScrollBar(MVPTFrame.scrollBox, MVPTFrame.scrollBar, view)
	local function ElementDataTranslator(elementData) return elementData.index end
	ScrollUtil.RegisterTableBuilder(MVPTFrame.scrollBox, MVPTFrame.tableBuilder, ElementDataTranslator)
	MVPTFrame.tableBuilder:Arrange()

	-- hook column headers
	local columns = MVPTFrame.tableBuilder:GetColumns()
	for k, column in pairs(columns) do
		-- get header frame
		local headerFrame = column:GetHeaderFrame()
		if (headerFrame) then
			-- set script
			headerFrame:SetScript("OnClick", function(frame)
				-- not same sort type?
				if (frame.sortType ~= prevSort) then
					-- name?
					if (frame.sortType == "name") then
						-- reset
						sortAscending = true
					else
						-- reset
						sortAscending = false
					end
				end

				-- sort by column
				local tabID = MVPTFrame.selectedTab
				NS.Players = NS:SortTableByColumn(NS.Players, frame.sortType, sortAscending)
				local dataProvider = CreateDataProvider()
				for index, info in pairs(NS.Players) do
					-- all?
					if (tabID == 1) then
						-- insert
						dataProvider:Insert({index=index, useAlternateColor=useAlternateColor})
					-- alliance only?
					elseif (tabID == 2) then
						-- alliance faction?
						if (info.faction == 1) then
							-- insert
							dataProvider:Insert({index=index, useAlternateColor=useAlternateColor})
						end
					-- horde only?
					elseif (tabID == 3) then
						-- horde faction?
						if (info.faction == 0) then
							-- insert
							dataProvider:Insert({index=index, useAlternateColor=useAlternateColor})
						end
					end
				end

				-- finalize
				MVPTFrame.scrollBox:SetDataProvider(dataProvider, ScrollBoxConstants.RetainScrollPosition)
				sortAscending = not sortAscending
				prevSort = frame.sortType
			end)
		end
	end

	-- on hide
	MVPTFrame:HookScript("OnHide", function()
		-- process all
		NS.isTestMode = false
		for name, frame in pairs(NS.Frames) do
			-- hide
			frame:Hide()
		end
	end)

	-- on show
	MVPTFrame:HookScript("OnShow", function()
		-- process all
		NS.isTestMode = true
		for name, frame in pairs(NS.Frames) do
			-- show
			frame:Show()
		end
	end)

	-- initialize settings
	MVPTFrame.sortType = "name"
	MVPTFrame.selectedTab = 1

	-- refresh content
	NS:TestMode_Refresh_Content()
end

-- toggle frame
function NS:Toggle_TestMode_Frame()
	-- not shown
	if (not MVPTFrame:IsShown()) then
		-- refresh content
		NS:PVPMatchResults_Refresh_Content()

		-- show
		MVPTFrame:Show()
	else
		-- hide
		MVPTFrame:Hide()
	end
end
