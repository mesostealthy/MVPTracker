-- initialize
local ADDON_NAME, NS = ...

-- load libaries
local LEM = LibStub:GetLibrary("LibEditMode")
local SM = LibStub:GetLibrary("LibSharedMedia-3.0")

-- initialize
NS.layoutName = nil
NS.isTestMode = false

-- constant values
NS.Constants = {
	AmountWidth = 45,
	BarHeight = 20,
	FrameWidth = 250,
	HeaderHeight = 30,
	NameWidth = 200,
	TopDamage = {
		HeaderText = "Top Damage",
		SortColumn = "damageDone",
	},
	TopHealing = {
		HeaderText = "Top Healing",
		SortColumn = "healingDone",
	},
	TopKillingBlows = {
		HeaderText = "Top Killing Blows",
		SortColumn = "killingBlows",
	},
	TopDeaths = {
		HeaderText = "Top Deaths",
		SortColumn = "deaths",
	},
}

-- global defaults
NS.GlobalDefaults = {
	-- global
	global = {
		EditMode = {
			TopDamage = {
				Anchored = true,
				NumPlayers = 10,
				faction = 0,
				point = "TOPLEFT",
				x = -(NS.Constants.FrameWidth + 5),
				y = 0,
			},
			TopHealing = {
				Anchored = true,
				NumPlayers = 10,
				faction = 0,
				point = "TOPRIGHT",
				x = (NS.Constants.FrameWidth + 5),
				y = 0,
			},
			TopKillingBlows = {
				Anchored = true,
				NumPlayers = 10,
				faction = 0,
				point = "TOPLEFT",
				x = -(NS.Constants.FrameWidth + 5),
				y = -(NS.Constants.HeaderHeight + (NS.Constants.BarHeight * 10) + 5),
			},
			TopDeaths = {
				Anchored = true,
				NumPlayers = 10,
				faction = 1,
				point = "TOPRIGHT",
				x = (NS.Constants.FrameWidth + 5),
				y = -(NS.Constants.HeaderHeight + (NS.Constants.BarHeight * 10) + 5),
			},
		},
	}
}

-- load settings
function NS:MVPTracker_Load_Settings()
	-- not initialized?
	NS.layoutName = LEM:GetActiveLayoutName()
	if (not NS.layoutName) then
		-- finished
		return
	end
end
