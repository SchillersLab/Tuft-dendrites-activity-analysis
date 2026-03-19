function currExperimentEvents = calculateEventsPerROIsFromTable(eventsTables)
    currExperimentEvents = zeros(1, length(eventsTables));
    for ROI_index = 1:length(currExperimentEvents)
        if ~isempty(eventsTables(1, ROI_index))
            currExperimentEvents(ROI_index) = size(eventsTables{1, ROI_index}, 1);
        end
    end
end