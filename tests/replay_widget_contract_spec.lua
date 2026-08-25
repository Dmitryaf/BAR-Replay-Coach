local WIDGET_PATH = "LuaUI/Widgets/bar_replay_coach.lua"

local function loadWidget(environment)
	environment.VFS = environment.VFS or {
		Include = function(path)
			return dofile(path)
		end,
	}
	setmetatable(environment, { __index = getfenv() })
	if VFS and VFS.Include then
		VFS.Include(WIDGET_PATH, environment)
	else
		local chunk = assert(loadfile(WIDGET_PATH))
		setfenv(chunk, environment)
		chunk()
	end
	return environment.widget
end

describe("replay widget contract", function()
	it("stays disabled by default and stops before team reads outside replay", function()
		local teamListCalled = false
		local rendered = {}
		local replayWidget = loadWidget({
			widget = {},
			Spring = {
				IsReplay = function() return false end,
				GetTeamList = function()
					teamListCalled = true
					return { 0 }
				end,
			},
			Game = { mapName = "Ravaged Remake v1.2" },
			UnitDefs = {},
			gl = {
				Color = function() end,
				Rect = function() end,
				Text = function(line) rendered[#rendered + 1] = line end,
			},
		})

		assert.are.equal(false, replayWidget:GetInfo().enabled)
		replayWidget:SetConfigData({
			lastReport = {
				playerName = "Old replay",
				mapName = "Old map",
				faction = "Cortex",
				summary = "SAVED_REPORT_MUST_NOT_RENDER_LIVE",
			},
		})
		replayWidget:Initialize()
		replayWidget:DrawScreen()
		assert.are.equal(false, teamListCalled)
		assert.is_nil(table.concat(rendered, "\n"):find("SAVED_REPORT_MUST_NOT_RENDER_LIVE", 1, true))
	end)

	it("can hide and show the panel without requiring an analysis session", function()
		local echoed = {}
		local replayWidget = loadWidget({
			widget = {},
			Spring = {
				IsReplay = function() return false end,
				Echo = function(line) echoed[#echoed + 1] = line end,
			},
			Game = {},
			UnitDefs = {},
			gl = {},
		})

		assert.are.equal(true, replayWidget:TextCommand("replaycoach hide"))
		assert.are.equal(true, replayWidget:TextCommand("replaycoach show"))
		replayWidget:TextCommand("replaycoach report")
		assert.is_false(table.concat(echoed, "\n"):find("report unavailable", 1, true) == nil)
	end)

	it("starts analysis when replay data becomes available after initialization", function()
		local replayReady = false
		local teamListArgument = "not called"
		local echoed = {}
		local replayWidget = loadWidget({
			widget = {},
			Spring = {
				IsReplay = function() return replayReady end,
				GetTeamList = function(argument)
					teamListArgument = argument
					return { 0, 1, 2 }
				end,
				GetGaiaTeamID = function() return 2 end,
				GetPlayerList = function(teamID)
					return teamID == 0 and { 0 } or {}
				end,
				GetPlayerInfo = function()
					return "Replay Player", true, false, 0
				end,
				GetGameSeconds = function() return 0 end,
				GetGameFrame = function() return 0 end,
				Echo = function(line) echoed[#echoed + 1] = line end,
			},
			Game = { mapName = "Ravaged Remake v1.2" },
			UnitDefs = {},
			gl = {},
		})

		replayWidget:Initialize()
		replayReady = true
		replayWidget:Update(1)
		replayWidget:TextCommand("replaycoach report")

		assert.is_nil(teamListArgument)
		assert.is_false(table.concat(echoed, "\n"):find("report generated", 1, true) == nil)
	end)
end)
