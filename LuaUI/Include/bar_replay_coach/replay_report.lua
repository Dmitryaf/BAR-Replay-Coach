local ReplayReport = {}

local EXPLANATION = "The replay shows sustained low energy while demand exceeded income."

local function copy(value)
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, item in pairs(value) do
		result[key] = copy(item)
	end
	return result
end

function ReplayReport.build(context, state, energySummary, practiceGoal, playerName)
	state = type(state) == "table" and state or {}
	energySummary = type(energySummary) == "table" and energySummary or {}
	local supportedSamples = type(state.supportedSamples) == "number" and state.supportedSamples or 0
	local unknownSamples = type(state.unknownSamples) == "number" and state.unknownSamples or 0
	local usableSamples = math.max(0, supportedSamples - unknownSamples)
	local shortage = energySummary.shortage
	local status = "complete"
	local summary = shortage and "A prolonged energy shortage was confirmed."
		or "No prolonged energy shortage was confirmed."
	if state.contextStatus == "unsupported" then
		status = "unsupported"
		summary = "Energy analysis is unavailable for this replay."
	elseif state.contextStatus ~= "supported" then
		status = "insufficient_data"
		summary = "Not enough replay data is available for energy analysis."
	elseif usableSamples < context.thresholds.minimumSupportedSamples then
		status = "insufficient_data"
		summary = "Not enough usable energy observations: at least "
			.. tostring(context.thresholds.minimumSupportedSamples) .. " are required."
	elseif shortage == nil then
		status = "no_shortage"
	end

	local limitations = {
		"The report analyzes energy management for the selected player only.",
		"It does not evaluate other parts of the match.",
	}
	if unknownSamples > 0 then
		limitations[#limitations + 1] = "Some observations were excluded because BAR data was incomplete."
	end
	return {
		kind = "energy_replay_report",
		status = status,
		playerName = playerName or (state.teamID and ("Team " .. tostring(state.teamID)) or "No player selected"),
		teamID = state.teamID,
		mapName = state.mapName or "Unknown map",
		energyShortage = copy(shortage),
		summary = summary,
		confirmedIntervals = copy(energySummary.confirmedIntervals or {}),
		explanation = shortage and EXPLANATION or nil,
		practiceGoal = shortage and practiceGoal or nil,
		limitations = limitations,
		generatedAtGameTime = state.lastGameTime,
	}
end

return ReplayReport
