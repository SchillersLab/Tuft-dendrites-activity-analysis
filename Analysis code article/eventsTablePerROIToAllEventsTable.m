function eventsTablePerROIToAllEventsTable

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run37 - ETL - apicals, control CNO - events per roi';
    excelPath = 'ETL apicals control CNO.xlsx';
    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);

    tableSummaryResults = readtable(excelPath);
    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    
    for animalIndex = 1:size(experimentsDirectories, 1)
        for learningStageIndex = 1:size(experimentsDirectories, 2)
            currentFolder = char(experimentsDirectories(animalIndex, learningStageIndex));
            arrayEvents = [];
            load(fullfile(char(currentFolder), '\SessionEventsPerROIs.mat'));
            roisCount = size(eventsTables, 2);
            for roiIndex = 1:roisCount
                if ~isempty(eventsTables(roiIndex))
                    currROIsEvents = eventsTables(roiIndex);
                    currPeaks = currROIsEvents{1, 1}.H; 
                    arrayEvents = [arrayEvents; currPeaks];
                end
            end
            allEventsTable.H = arrayEvents;
            save([currentFolder, '\allEventsTable.mat'], 'allEventsTable');
            clear('allEventsTable'); clear('arrayEvents');
        end
    end

%     arrayEvents = [];
%     roisCount = size(eventsTables, 2);
%     for roiIndex = 1:roisCount
%         if ~isempty(eventsTables(roiIndex))
%             currROIsEvents = eventsTables(roiIndex);
%             currPeaks = currROIsEvents{1, 1}.H; 
%             arrayEvents = [arrayEvents; currPeaks];
%         end
%     end
% 
%     allEventsTableB.H = arrayEvents;
end