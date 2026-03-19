function curr_diff_activeROIsInEachHemiEachEvent = CalculateActiveROIsDifferenceInEachHemiEachEvent(allEventsTable)
    
    % input of function: allEventsTable
    % output of function: array with length = eventsCount. in each cell in
    % the array there will be a |rois percentage active from hemi1 - rois
    % percentage active from hemi2|
    eventsCount = size(allEventsTable, 1);
    curr_diff_activeROIsInEachHemiEachEvent = zeros(1, eventsCount);
    for eventIndex = 1:eventsCount
        side1 = allEventsTable.roiPrecantageSide1(eventIndex);
        side2 = allEventsTable.roiPrecantageSide2(eventIndex);
        curr_diff_activeROIsInEachHemiEachEvent(eventIndex) = abs(side1-side2);
    end

end