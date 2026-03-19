function combineRoisEvents
    
    inputFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT61';
    % Create the full path to the 'directories.xlsx' file
    inputFile = fullfile(inputFolder, 'directories.xlsx');

   % Read the data from the input Excel file containing directories
    [~, sheets] = xlsfinfo(inputFile);
    data = cell(0);
    for sheetIdx = 1:numel(sheets)
        [~, ~, sheetData] = xlsread(inputFile, sheets{sheetIdx});
        data = [data; sheetData];
    end

    % Find directories in the first column
    directories = data(:, 1);

    % Process each directory
    for dirIdx = 1:size(directories, 1)
        directory = directories{dirIdx};

        % Load the 'eventsCaSummary.csv' file from the current directory
        filePath = fullfile(directory, 'eventsCaSummary.csv');
        eventData = readtable(filePath);

        % Find columns with labels containing 'roisEvent_'
        roisEventColumns = eventData.Properties.VariableNames(contains(eventData.Properties.VariableNames, 'roisEvent_'));

        % Combine data for each row into a cell array
        allEventsTable = cell(size(eventData, 1), 1);
        for row = 1:size(eventData, 1)
            rowData = eventData{row, roisEventColumns};
            tempData = cellfun(@string, rowData, 'UniformOutput', false); % Convert each element to a string
            combinedData = strjoin(tempData, ' ');
            allEventsTable{row} = combinedData;
        end

        % Create the new table with a single column 'roisEvent'
        newTable = table(allEventsTable, 'VariableNames', {'roisEvent'});

        % Save the allEventsTable as a .mat file in the current directory
        outputMatFile = fullfile(directory, 'allEventsTable.mat');
        save(outputMatFile, 'newTable');
    end
end