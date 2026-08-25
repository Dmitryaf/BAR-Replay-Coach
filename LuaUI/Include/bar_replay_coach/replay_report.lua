local ReplayReport = {}

local EXPLANATIONS = {
	energy_stall = "The prolonged energy shortage coincided with lost production momentum.",
	factory_idle = "The first Bot Lab remained idle beyond the reference duration and produced no units.",
	late_expansion = "The first expansion completed after the reference time for the supported scenario.",
}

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

function ReplayReport.build(context, state, ranking, trainingTask, playerName)
	state = type(state) == "table" and state or {}
	ranking = type(ranking) == "table" and ranking or {}
	local supportedSamples = type(state.supportedSamples) == "number" and state.supportedSamples or 0
	local unknownSamples = type(state.unknownSamples) == "number" and state.unknownSamples or 0
	local primaryIssue = ranking.primaryIssue
	local status = "complete"
	local summary = primaryIssue and primaryIssue.summary or "No significant confirmed issue was selected."
	if state.contextStatus == "unsupported" then
		status = "unsupported"
		summary = "This replay is outside the supported context."
	elseif state.contextStatus ~= "supported" then
		status = "insufficient_data"
		summary = "Not enough data to determine whether the replay matches the supported context."
	elseif supportedSamples < context.thresholds.minimumSupportedSamples then
		status = "insufficient_data"
		summary = "Not enough confirmed observations: at least "
			.. tostring(context.thresholds.minimumSupportedSamples) .. " are required."
	elseif primaryIssue == nil then
		status = "no_significant_issue"
	end

	local limitations = {
		"The report applies to the selected player and supported context.",
		"The conclusion is based on confirmed episodes from this replay.",
	}
	if unknownSamples > 0 then
		limitations[#limitations + 1] = "Some observations were excluded because BAR data was incomplete."
	end

	return {
		kind = "replay_coaching_report",
		status = status,
		playerName = playerName or (state.teamID and ("Team " .. tostring(state.teamID)) or "No player selected"),
		teamID = state.teamID,
		mapName = context.mapName,
		faction = context.faction,
		primaryIssue = copy(primaryIssue),
		summary = summary,
		supportingEpisodes = copy(ranking.supportingEpisodes or {}),
		explanation = primaryIssue and EXPLANATIONS[primaryIssue.type] or nil,
		trainingTask = primaryIssue and trainingTask or nil,
		limitations = limitations,
		generatedAtGameTime = state.lastGameTime,
	}
end

return ReplayReport
