function percentage_activeROIsInEachEvent = CalculateROIsActiveInEachEvent(allEventsTable)
    
    % input of function: allEventsTable
    % output of function: array with length = eventsCount. in each cell in
    % the array there will be a percentage which is
    % #roisActiveInThisEvent/totalROIs
    eventsCount = size(allEventsTable, 1);
    percentage_activeROIsInEachEvent = zeros(1, eventsCount);
    for eventIndex = 1:eventsCount
        currRoisEvent = cell2mat(allEventsTable.roisEvent(eventIndex));
        percentage_activeROIsInEachEvent(eventIndex) = sum(currRoisEvent)/length(currRoisEvent);
    end

end