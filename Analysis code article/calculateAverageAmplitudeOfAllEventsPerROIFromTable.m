function currAverageAmplitudes = calculateAverageAmplitudeOfAllEventsPerROIFromTable(eventsTables)

    currAverageAmplitudes = zeros(1, length(eventsTables));
    for ROI_index = 1:length(currAverageAmplitudes)
        currData = table2array(eventsTables{1, ROI_index});
        if ~isempty(currData)
            currAverageAmplitudes(ROI_index) = mean(currData(:, 4)); % average the peak
        else
            currAverageAmplitudes(ROI_index) = nan;
        end
    end

end