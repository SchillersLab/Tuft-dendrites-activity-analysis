function CompartmentalizationAcrossDays_CompareAnimals_updated

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Compartmentalization\';
    runnerNumber = 'Run15 - from mantel per event run 20';
    excelPath = 'control mice - mantel per event.xlsx';
    excelPathSR = 'control mice for mantel per event - SR.xlsx';
    clustersCount = 4;
    clusters = ["cluster1" "cluster2" "cluster3" "cluster4" "all"];

    % mantel data found in each directory in:
    templateMantel = "/Mantel/Reg/PerClusterMantelTable_ByH.csv";

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);

    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);

    % getting the directories starting from column 3 because first col is
    % mouse name and second column is #cluster
    experimentsDirectories = table2array(tableSummaryResults(:, 2:end)); 
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    experimentsLabels = string(tableSummaryResults.Properties.VariableNames(2:end));
    animalsNames = table2array(tableSummaryResults(:, 1));
    animalsCount = length(animalsNames);
    learningStagesCount = length(experimentsLabels);

    clrscount = 4; strt = 2; 
    c = createColorsMatrix(clrscount, false);
    currColors = c([strt:clrscount], :);

    mantelValueAllClustersAllMiceMatrix = nan(animalsCount, learningStagesCount);

    for mouseIndex = 1:animalsCount
        for learningStageIndex = 1:learningStagesCount
             currFolder = experimentsDirectories(mouseIndex, learningStageIndex);
             getMantelTableDirectory = fullfile(currFolder, templateMantel);
             currMantelTable = readtable(getMantelTableDirectory);
             mantelAllVal = table2array(currMantelTable(1, 2)); % get mantel all
             mantelValueAllClustersAllMiceMatrix(mouseIndex, learningStageIndex) = mantelAllVal;
        end
    end

    figure; nexttile; hold on;
    coloredBoxTile(mantelValueAllClustersAllMiceMatrix, currColors, experimentsLabels, "Mantel - All Events");
    nexttile; hold on;
    coloredBcuoxTile_withLines(mantelValueAllClustersAllMiceMatrix, currColors, experimentsLabels, "Mantel - All Events");
end