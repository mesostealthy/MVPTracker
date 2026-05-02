-- initialize
local ADDON_NAME, NS = ...
local LibStub = LibStub
MVPTracker = LibStub("AceAddon-3.0"):NewAddon(ADDON_NAME, "AceConsole-3.0", "AceEvent-3.0", "AceHook-3.0", "AceTimer-3.0")
MVPTracker.NS = NS

-- load libaries
local LEM = LibStub:GetLibrary("LibEditMode")
local SM = LibStub:GetLibrary("LibSharedMedia-3.0")

-- local variables
local layoutName = nil

-- initialize
function MVPTracker:OnInitialize()
	-- initialize database
	NS.db = LibStub("AceDB-3.0"):New("MVPTrackerDB", NS.GlobalDefaults)
end

-- player entering world
function MVPTracker:PLAYER_ENTERING_WORLD(event, ...)
	local isInitialLogin, isReloadingUi = ...

	-- load settings
	NS:MVPTracker_Load_Settings()

	-- create test mode frame
	NS:TestMode_Create_Frame()
end

-- register events
MVPTracker:RegisterEvent("PLAYER_ENTERING_WORLD")

-- slash command
local function Slash_Command(text)
	-- process commands
	local lower = strlower(text)
	NS:Toggle_TestMode_Frame()
end

-- register slash command
MVPTracker:RegisterChatCommand("mvpt", Slash_Command)
