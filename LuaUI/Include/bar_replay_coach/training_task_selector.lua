local TrainingTaskSelector = {}

function TrainingTaskSelector.select(primaryIssue, context)
	if type(primaryIssue) ~= "table"
		or type(context) ~= "table"
		or type(context.thresholds) ~= "table"
	then
		return nil
	end
	if primaryIssue.type == "energy_stall" then
		return "In the next practice match, keep confirmed energy shortages under "
			.. tostring(context.thresholds.energyEpisodeDuration) .. " seconds."
	elseif primaryIssue.type == "factory_idle" then
		return "In the next practice match, keep the first Bot Lab idle for less than "
			.. tostring(context.thresholds.factoryIdleDuration) .. " seconds."
	elseif primaryIssue.type == "late_expansion" then
		return "In the next practice match, start the first expansion as soon as T1 production is established."
	end
	return nil
end

return TrainingTaskSelector
