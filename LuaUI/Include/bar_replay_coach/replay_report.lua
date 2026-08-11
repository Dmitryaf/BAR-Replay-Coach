local ReplayReport = {}

local EXPLANATIONS = {
	energy_stall = "Длительный дефицит энергии совпал с потерей темпа производства.",
	factory_idle = "Первая Bot Lab простаивала дольше контрольного времени и не выпускала юнитов.",
	late_expansion = "Первое расширение завершилось позднее контрольного времени поддерживаемого сценария.",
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
	local summary = primaryIssue and primaryIssue.summary or "Значимая подтверждённая проблема не выбрана."
	if state.contextStatus == "unsupported" then
		status = "unsupported"
		summary = "Replay не относится к поддерживаемому контексту."
	elseif state.contextStatus ~= "supported" then
		status = "insufficient_data"
		summary = "Недостаточно данных для определения поддерживаемого сценария."
	elseif supportedSamples < context.thresholds.minimumSupportedSamples then
		status = "insufficient_data"
		summary = "Недостаточно подтверждённых наблюдений: нужно не менее "
			.. tostring(context.thresholds.minimumSupportedSamples) .. "."
	elseif primaryIssue == nil then
		status = "no_significant_issue"
	end

	local limitations = {
		"Отчёт относится к выбранному игроку и поддерживаемому сценарию.",
		"Вывод основан на подтверждённых эпизодах этого реплея.",
	}
	if unknownSamples > 0 then
		limitations[#limitations + 1] = "Часть наблюдений исключена из-за неполных данных BAR."
	end

	return {
		kind = "replay_coaching_report",
		status = status,
		playerName = playerName or (state.teamID and ("Команда " .. tostring(state.teamID)) or "Игрок не выбран"),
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
