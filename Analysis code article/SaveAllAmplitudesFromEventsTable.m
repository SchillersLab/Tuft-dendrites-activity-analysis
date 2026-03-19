function [currAllAmplitudesPerROI currAllAmplitudes] = SaveAllAmplitudesFromEventsTable(eventsTables)

    currAllAmplitudes = [];
    for ROI_index = 1:length(eventsTables)
        currData = table2array(eventsTables{1, ROI_index});
        if ~isempty(currData)
            currAllAmplitudesPerROI{ROI_index} = currData(:, 4); % get the peak
            currAllAmplitudes = [currAllAmplitudes;currData(:, 4)];
        else
            currAllAmplitudesPerROI{ROI_index} = nan;
        end
    end

end