function allEventsTableExcelToMat

folderDirectory = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT34\22_01_30\Analysis\N2\Structural_VS_Functional\03.10.2022\Run1';
directoryExcel = fullfile(folderDirectory, 'eventsCaSummary.csv');
allEventsTable = readtable(directoryExcel);

columnNames = allEventsTable.Properties.VariableNames;
matchingColumns = contains(columnNames, 'roisEvent_');

newColumn = cell(height(allEventsTable), 1);
% Convert the new column to a table
newTable = table(newColumn, 'VariableNames', {'roisEvent'});

% Insert the new column after 'clusterByThresholdRoiPrecantage'
allEventsTable = [allEventsTable(:, 1:end-1), newTable, allEventsTable(:, end)];

% Count the number of matching columns
countROIs = sum(matchingColumns);
eventsCount = size(allEventsTable, 1);

% Initialize a cell array to store roisEvent details for each event
roisEventDetails = cell(eventsCount, 1);

for eventIndex = 1:eventsCount
    currEvent = allEventsTable(eventIndex, :);
    
    % Find columns with 'roisEvent_'
    roisColumns = currEvent.Properties.VariableNames(startsWith(currEvent.Properties.VariableNames, 'roisEvent_'));
    
    % Extract data from roisColumns and store in roisEventDetails
    roisEventData = table2array(currEvent(:, roisColumns));
    roisEventDetails{eventIndex} = roisEventData;
end

allEventsTable.roisEvent = roisEventDetails;

% Find columns with 'roisEvent_'
roisColumns = allEventsTable.Properties.VariableNames(startsWith(allEventsTable.Properties.VariableNames, 'roisEvent_'));

% Remove the columns with 'roisEvent_'
allEventsTable = removevars(allEventsTable, roisColumns);

save([folderDirectory, '\allEventsTable.mat'], 'allEventsTable');

end