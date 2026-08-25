local loadModule = VFS and VFS.Include or dofile
local ReplayContext = loadModule("LuaUI/Include/bar_replay_coach/replay_context.lua")
local HistoryBuffer = loadModule("LuaUI/Include/bar_replay_coach/history_buffer.lua")
local EnergyStall = loadModule("LuaUI/Include/bar_replay_coach/energy_stall.lua")
local EnergyIntervalTracker = loadModule("LuaUI/Include/bar_replay_coach/energy_interval_tracker.lua")
local EnergyShortageSummary = loadModule("LuaUI/Include/bar_replay_coach/energy_shortage_summary.lua")
local EnergyPracticeGoal = loadModule("LuaUI/Include/bar_replay_coach/energy_practice_goal.lua")
local ReplayReport = loadModule("LuaUI/Include/bar_replay_coach/replay_report.lua")
local ReplayReportPresentation = loadModule("LuaUI/Include/bar_replay_coach/replay_report_presentation.lua")
local ReplaySession = loadModule("LuaUI/Include/bar_replay_coach/replay_session.lua")
local fixturePath = VFS and "LuaUI/Include/bar_replay_coach/tests/replay_fixtures.lua" or "tests/replay_fixtures.lua"
local Fixtures = loadModule(fixturePath)
local context = ReplayContext.get()

local function newSession()
	return ReplaySession.new(context, {
		HistoryBuffer = HistoryBuffer,
		EnergyStall = EnergyStall,
		EnergyIntervalTracker = EnergyIntervalTracker,
		EnergyShortageSummary = EnergyShortageSummary,
		EnergyPracticeGoal = EnergyPracticeGoal,
		ReplayReport = ReplayReport,
	})
end

describe("replay analysis", function()
	it("reports a confirmed prolonged energy shortage", function()
		local session = newSession()
		session:record(Fixtures.observation(0, { energy = Fixtures.badEnergy() }))
		session:record(Fixtures.observation(20, { energy = Fixtures.badEnergy() }))
		session:record(Fixtures.observation(30, { energy = Fixtures.badEnergy() }))
		local report = session:finish("Player")
		assert.are.equal("complete", report.status)
		assert.are.equal(1, #report.confirmedIntervals)
		assert(report.energyShortage.mostSignificantInterval.duration >= 20)
		assert(report.practiceGoal:find("energy shortages", 1, true) ~= nil)
	end)

	it("does not turn short fluctuations into a confirmed shortage", function()
		local session = newSession()
		session:record(Fixtures.observation(0, { energy = Fixtures.badEnergy() }))
		session:record(Fixtures.observation(10, { energy = Fixtures.goodEnergy() }))
		session:record(Fixtures.observation(20, { energy = Fixtures.goodEnergy() }))
		local report = session:finish("Player")
		assert.are.equal("no_shortage", report.status)
		assert.is_nil(report.energyShortage)
	end)

	it("reports insufficient data when energy is unavailable", function()
		local session = newSession()
		session:record(Fixtures.observation(0, { energy = false }))
		session:record(Fixtures.observation(10, { energy = false }))
		session:record(Fixtures.observation(20, { energy = false }))
		local report = session:finish("Player")
		assert.are.equal("insufficient_data", report.status)
		assert.are.equal(3, session:state().unknownSamples)
		assert.are.equal(3, #report.limitations)
	end)

	it("resets evidence when the selected team changes", function()
		local session = newSession()
		session:record(Fixtures.observation(0, { energy = Fixtures.badEnergy() }))
		local state = session:record(Fixtures.observation(5, { teamID = 2 }))
		assert.are.equal("team_changed", state.lastResetReason)
		assert.are.equal(1, state.sampleCount)
	end)

	it("resets evidence after a replay rewind", function()
		local session = newSession()
		session:record(Fixtures.observation(30))
		local state = session:record(Fixtures.observation(10))
		assert.are.equal("rewind", state.lastResetReason)
		assert.are.equal(1, state.sampleCount)
	end)

	it("ranks at most three energy intervals by duration", function()
		local energySummary = EnergyShortageSummary.build({
			{ type = "energy_stall", confidence = "confirmed", startedAt = 0, endedAt = 10, duration = 10 },
			{ type = "energy_stall", confidence = "confirmed", startedAt = 20, endedAt = 60, duration = 40 },
			{ type = "energy_stall", confidence = "confirmed", startedAt = 70, endedAt = 100, duration = 30 },
			{ type = "energy_stall", confidence = "confirmed", startedAt = 110, endedAt = 130, duration = 20 },
		})
		assert.are.equal(3, #energySummary.confirmedIntervals)
		assert.are.equal(40, energySummary.shortage.mostSignificantInterval.duration)
	end)

	it("presents one energy result and one practice task", function()
		local lines = ReplayReportPresentation.lines({
			playerName = "Player",
			mapName = "Any Map",
			summary = "A prolonged energy shortage was confirmed.",
			confirmedIntervals = {
				{ type = "energy_stall", startedAt = 60, endedAt = 90, duration = 30 },
			},
			practiceGoal = "Keep it shorter.",
			limitations = {},
		})
		local text = table.concat(lines, "\n")
		assert(text:find("01:00%-01:30") ~= nil)
		assert(text:find("Keep it shorter.", 1, true) ~= nil)
	end)
end)
