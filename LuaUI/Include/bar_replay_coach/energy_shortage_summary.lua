local EnergyShortageSummary = {}

function EnergyShortageSummary.build(observedIntervals)
	local intervals = {}
	for i = 1, #(observedIntervals or {}) do
		local interval = observedIntervals[i]
		if interval.confidence == "confirmed" then
			intervals[#intervals + 1] = interval
		end
	end
	if #intervals == 0 then
		return { shortage = nil, confirmedIntervals = {} }
	end
	table.sort(intervals, function(a, b)
		if a.duration ~= b.duration then
			return a.duration > b.duration
		end
		return a.startedAt < b.startedAt
	end)
	local totalDuration = 0
	for i = 1, #intervals do
		totalDuration = totalDuration + (intervals[i].duration or 0)
	end
	local confirmedIntervals = {}
	for i = 1, math.min(3, #intervals) do
		confirmedIntervals[i] = intervals[i]
	end
	return {
		shortage = {
			confidence = "confirmed",
			intervalCount = #intervals,
			totalDuration = totalDuration,
			mostSignificantInterval = intervals[1],
		},
		confirmedIntervals = confirmedIntervals,
	}
end

return EnergyShortageSummary
