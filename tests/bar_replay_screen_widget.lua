local widget = widget

local MODULE_ROOT = "LuaUI/Include/bar_replay_coach/"
local CONFIG_PATH = "LuaUI/Config/bar_replay_coach.lua"
local ReplayCollector = VFS.Include(MODULE_ROOT .. "replay_collector.lua")
local ReplayContext = VFS.Include(MODULE_ROOT .. "replay_context.lua")
local ReplayObservation = VFS.Include(MODULE_ROOT .. "replay_observation.lua")

local CHECKPOINTS = { 120, 300, 600 }
local context = ReplayContext.get()
local collector = nil
local nextCheckpoint = 1
local elapsedAfterFinal = 0
local initialSkipElapsed = 0
local skipRequested = false

function widget:GetInfo()
	return {
		name = "BAR Replay Coach Replay Screen",
		desc = "Checks energy data at fixed replay checkpoints",
		author = "Dmitry Afonasenko",
		date = "2026-08-25",
		license = "GPL-2.0-or-later",
		layer = 2,
		enabled = true,
	}
end

local function printCheckpoint(checkpoint)
	local gameTime = Spring.GetGameSeconds()
	local raw = collector:collect(gameTime, Spring.GetGameFrame())
	local observation = ReplayObservation.normalize(context, raw, { mapName = Game.mapName })
	local energy = observation.energy or {}
	Spring.Echo(string.format(
		"[BAR Replay Coach Screen] checkpoint=%d gameTime=%.1f map=%s energyKnown=%s energyCurrent=%s energyStorage=%s energyIncome=%s energyPull=%s",
		checkpoint,
		gameTime,
		tostring(Game.mapName),
		tostring(observation.energy ~= nil),
		tostring(energy.current),
		tostring(energy.storage),
		tostring(energy.income),
		tostring(energy.pull)
	))
end

function widget:Initialize()
	local ok, config = pcall(VFS.Include, CONFIG_PATH)
	if not ok or type(config) ~= "table" or type(config.targetTeamID) ~= "number" then
		Spring.Echo("[BAR Replay Coach Screen] unavailable: targetTeamID is not configured")
		Spring.SendCommands("quitforce")
		return
	end
	collector = ReplayCollector.new(Spring, config.targetTeamID)
	Spring.SendCommands("setspeed 10")
end

function widget:Update(dt)
	if collector == nil then return end
	local gameTime = Spring.GetGameSeconds()
	local checkpoint = CHECKPOINTS[nextCheckpoint]
	if not skipRequested and checkpoint ~= nil and gameTime > 0 and gameTime < checkpoint then
		initialSkipElapsed = initialSkipElapsed + (dt or 0)
		if initialSkipElapsed >= 1 then
			skipRequested = true
			Spring.SendCommands("skip " .. tostring(checkpoint))
		end
	end
	if checkpoint ~= nil and gameTime >= checkpoint then
		printCheckpoint(checkpoint)
		nextCheckpoint = nextCheckpoint + 1
		skipRequested = false
		initialSkipElapsed = 0
	end
	if CHECKPOINTS[nextCheckpoint] == nil then
		elapsedAfterFinal = elapsedAfterFinal + (dt or 0)
		if elapsedAfterFinal >= 1 then Spring.SendCommands("quitforce") end
	end
end
