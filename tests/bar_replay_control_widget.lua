local widget = widget

local CONFIG_PATH = "LuaUI/Config/bar_replay_coach_runtime.lua"

local function loadConfig()
	local ok, config = pcall(VFS.Include, CONFIG_PATH)
	if not ok or type(config) ~= "table" then
		return { maxGameTime = 30 }
	end
	return config
end

function widget:GetInfo()
	return {
		name = "BAR Replay Coach Runtime Control",
		desc = "Keeps research replay playback at 1x and clears the initial pause",
		author = "Dmitry Afonasenko",
		date = "2026-07-23",
		license = "GPL-2.0-or-later",
		layer = 1,
		enabled = true,
	}
end

local elapsed = 0
local config = loadConfig()
local coachRequested = false
local reportRequested = false
local speedRequested = false
local postReportElapsed = 0
local skipRequested = false
local intervalStarted = config.startGameTime == nil

function widget:Update(dt)
	elapsed = elapsed + (dt or 0)
	if elapsed < 1 then
		return
	end
	local gameTime = type(Spring.GetGameSeconds) == "function" and Spring.GetGameSeconds() or nil
	if not intervalStarted then
		if type(gameTime) == "number" and gameTime > 0 and not skipRequested then
			skipRequested = true
			Spring.SendCommands("skip " .. tostring(config.startGameTime))
		end
		if type(gameTime) ~= "number" or gameTime < config.startGameTime then
			return
		end
		intervalStarted = true
		Spring.Echo("[BAR Replay Coach Runtime Control] interval started at " .. tostring(gameTime))
	end

	if not coachRequested and type(Spring.SendCommands) == "function" then
		coachRequested = true
		Spring.SendCommands("luaui enablewidget BAR Replay Coach")
		Spring.Echo("[BAR Replay Coach Runtime Control] coach enable requested")
	end

	if not speedRequested and type(Spring.SendCommands) == "function" then
		speedRequested = true
		local speed = config.speed or 10
		Spring.SendCommands("setspeed " .. tostring(speed))
		Spring.Echo("[BAR Replay Coach Runtime Control] speed=" .. tostring(speed) .. " requested")
	end

	if reportRequested then
		postReportElapsed = postReportElapsed + (dt or 0)
		if postReportElapsed >= 2 and type(Spring.SendCommands) == "function" then
			Spring.SendCommands("quitforce")
		end
		return
	end

	if not reportRequested
		and type(gameTime) == "number"
		and gameTime >= (config.maxGameTime or 30)
		and type(Spring.SendCommands) == "function"
	then
		reportRequested = true
		Spring.SendCommands("luaui replaycoach report")
		Spring.Echo("[BAR Replay Coach Runtime Control] report requested")
	end
end
