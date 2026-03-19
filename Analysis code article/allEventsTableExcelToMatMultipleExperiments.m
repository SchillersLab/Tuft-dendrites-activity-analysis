function allEventsTableExcelToMatMultipleExperiments

directoriesExcel = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT35\Analysis Summary\N2\2023-02-02\Run1';
excelName = 'CT35 - Experiments To Summarize N2.xlsx';
experiments = readtable(fullfile(directoriesExcel, excelName));

    for expIndex = 1:size(experiments, 1)
        folderDirectory = char(experiments.directory(expIndex));
        
        directoryExcel = fullfile(folderDirectory, 'eventsCaSummary.csv');
        directoryExcel = string(directoryExcel);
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


end