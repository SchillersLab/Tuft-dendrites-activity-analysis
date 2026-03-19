function TuftApicalsAllEventsTable

    allEventsDirectory = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\CT107\23_06_30 baseline table ETL\Analysis\Structural_VS_Functional\03.10.2022\Run1\';
    load(fullfile(allEventsDirectory, 'allEventsTable.mat'));
    roisToIncludeTuft = [1:109];
    roisToIncludeApicals = [127:139];
    
   % Get the roisEvent column
    roisEventColumn = allEventsTable.roisEvent;
    
    % Initialize new tables for apicals and tufts
    allEventsTableApicals = allEventsTable;
    allEventsTableTuft = allEventsTable;
    
    % Initialize empty arrays to store rows to keep
    rowsToKeepApicals = [];
    rowsToKeepTuft = [];
    
    % Update each cell in the roisEvent column for apicals and tufts
    for row = 1:size(roisEventColumn, 1)
        % Get the double array from the cell
        roiArray = roisEventColumn{row};
        
        % Filter ROIs for apicals and check if any ones exist
        roisToExcludeApicals = setdiff(1:length(roiArray), roisToIncludeApicals);
        roiArrayApicals = roiArray;
        roiArrayApicals(roisToExcludeApicals) = [];
        if any(roiArrayApicals)
            allEventsTableApicals.roisEvent{row} = roiArrayApicals;
            rowsToKeepApicals = [rowsToKeepApicals, row];
        end
        
        % Filter ROIs for tufts and check if any ones exist
        roisToExcludeTuft = setdiff(1:length(roiArray), roisToIncludeTuft);
        roiArrayTuft = roiArray;
        roiArrayTuft(roisToExcludeTuft) = [];
        if any(roiArrayTuft)
            allEventsTableTuft.roisEvent{row} = roiArrayTuft;
            rowsToKeepTuft = [rowsToKeepTuft, row];
        end
    end
    
    % Remove rows where roisEvent only contains zeros
    allEventsTableApicals = allEventsTableApicals(rowsToKeepApicals, :);
    allEventsTableTuft = allEventsTableTuft(rowsToKeepTuft, :);
    
    save([allEventsDirectory, '\allEventsTableTuft.mat'], 'allEventsTableTuft');
    save([allEventsDirectory, '\allEventsTableApicals.mat'], 'allEventsTableApicals');

end
