local EnergyPracticeGoal = {}

function EnergyPracticeGoal.select(shortage, context)
	if type(shortage) ~= "table"
		or type(context) ~= "table"
		or type(context.thresholds) ~= "table"
	then
		return nil
	end
	return "In the next practice match, keep confirmed energy shortages under "
		.. tostring(context.thresholds.shortageIntervalDuration) .. " seconds."
end

return EnergyPracticeGoal
