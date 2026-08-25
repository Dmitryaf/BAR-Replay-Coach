local ReplayReportPresentation = {}

local function formatTime(seconds)
	if type(seconds) ~= "number" then
		return "unknown"
	end
	local rounded = math.max(0, math.floor(seconds + 0.5))
	return string.format("%02d:%02d", math.floor(rounded / 60), rounded % 60)
end

function ReplayReportPresentation.lines(report)
	if type(report) ~= "table" then
		return { "BAR Replay Coach", "Report unavailable." }
	end
	local lines = {
		"BAR Replay Coach",
		"Player: " .. tostring(report.playerName or "not selected"),
		"Map: " .. tostring(report.mapName or "unknown"),
		"",
		"Energy analysis",
		tostring(report.summary or "Not enough data."),
	}

	if type(report.confirmedIntervals) == "table" and #report.confirmedIntervals > 0 then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "Confirmed intervals"
		for i = 1, math.min(3, #report.confirmedIntervals) do
			local interval = report.confirmedIntervals[i]
			local significance = i == 1 and " (most significant)" or ""
			lines[#lines + 1] = formatTime(interval.startedAt)
				.. "-" .. formatTime(interval.endedAt)
				.. " - energy shortage" .. significance .. ", "
				.. tostring(math.floor((interval.duration or 0) + 0.5)) .. " sec"
		end
	end

	if type(report.explanation) == "string" then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "What it means"
		lines[#lines + 1] = report.explanation
	end
	if type(report.practiceGoal) == "string" then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "Next practice"
		lines[#lines + 1] = report.practiceGoal
	end
	if type(report.limitations) == "table" then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "Limitations"
		for i = 1, #report.limitations do
			lines[#lines + 1] = "- " .. report.limitations[i]
		end
	end
	return lines
end

return ReplayReportPresentation
