function CompareEventsRiseDecayControlCNO 
    
    close all; clc; clear;
    excelDirectory = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT47\Events Comparisons\Run1';
    excelName = 'comparisons.xlsx';
    excelDataTable = readtable(fullfile(excelDirectory, excelName));
    excelData = table2array(excelDataTable);
    control_expCount = sum(contains(excelData(:, 1), "Maisan"));
    CNO_expCount = sum(contains(excelData(:, 2), "Maisan"));
    expsCounts = [control_expCount CNO_expCount];
    
    eventsExcelName = '/eventsCaSummary.csv';
    
    labelsGroups = ["control" "CNO"];

    allEventsBothGroups.control = [];
    allEventsBothGroups.CNO = [];

    for groupIndex = 1:length(expsCounts)
        
        currGroup = labelsGroups(groupIndex);
        groupField = char(currGroup);

        for expIndex = 1:expsCounts(groupIndex)
            
         filePatternExcel = fullfile(char(excelData(expIndex, groupIndex)), eventsExcelName);
         theFilesExcel = dir(filePatternExcel);
         fullFileNameExcel = fullfile(theFilesExcel(1).folder, theFilesExcel(1).name);
         allEventsTable = readtable(fullFileNameExcel);
         currAllEvents = allEventsTable(:,["event_name" "start" "event_end" "tr_index" "pks"]);
         newColumn = (zeros(size(currAllEvents, 1),1) + expIndex);
         currAllEvents = addvars(currAllEvents, newColumn, 'After', 'tr_index', 'NewVariableNames', 'ExperimentIndex');
         durationColumn = currAllEvents.event_end - currAllEvents.start;
         currAllEvents = addvars(currAllEvents, durationColumn, 'After', 'event_end', 'NewVariableNames', 'event_duration');
         riseColumn = currAllEvents.pks - currAllEvents.start;
         decayColumn = currAllEvents.event_end - currAllEvents.pks;
         currAllEvents = addvars(currAllEvents, riseColumn, 'After', 'event_end', 'NewVariableNames', 'rise_duration');
         currAllEvents = addvars(currAllEvents, decayColumn, 'After', 'rise_duration', 'NewVariableNames', 'decay_duration');
         allEventsBothGroups.(groupField) = [allEventsBothGroups.(groupField); currAllEvents];
        
            
        end
        
    end
    
    f1 = tiledlayout(1,3);

    % Tile 1
    nexttile
    b_1 = allEventsBothGroups.control.rise_duration';
    b_2 = allEventsBothGroups.CNO.rise_duration';
    B = [b_1 b_2];
    grp = [zeros(1,length(b_1)),ones(1,length(b_2))];
    boxplot(B,grp, Labels=["control" "CNO"]);
    title("Rise duration comparison between control and CNO experiment");

    % Tile 2
    nexttile
    b_1 = allEventsBothGroups.control.decay_duration';
    b_2 = allEventsBothGroups.CNO.decay_duration';
    B = [b_1 b_2];
    grp = [zeros(1,length(b_1)),ones(1,length(b_2))];
    boxplot(B,grp, Labels=["control" "CNO"]);
    title("Decay duration comparison between control and CNO experiment");

    % Tile 3
    nexttile
    b_1 = allEventsBothGroups.control.event_duration';
    b_2 = allEventsBothGroups.CNO.event_duration';
    B = [b_1 b_2];
    grp = [zeros(1,length(b_1)),ones(1,length(b_2))];
    boxplot(B,grp, Labels=["control" "CNO"]);
    title("Event duration comparison between control and CNO experiment");


end