function ROIsActivityAcrossDays_eventsPerROI_CompareAnimals_new

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\';
    analysisFolder = 'ROIs Activity Across Days';
    runnerNumber = 'Run15 - CNO mice - N = 8';
    CT36TrialsCount = [50, 47, 50];
    excelPath = 'CNO mice ROIs activity across days.xlsx';

    isCNO = false; experimentsLabels = ["beginner" "middle" "expert"];
    clrscount = 4; strt = 2;
    if contains(runnerNumber, "CNO")
         experimentsLabels = ["beginner" "CNO" "middle" "expert"];
         clrscount = 5; % if it's CNO then we need colors 2-5
         isCNO = true;
    end
    c = createColorsMatrix(clrscount, isCNO);
    currColors = c([strt:clrscount], :);

    % do we want to minus baseline?
    doMinusBaseline = false; 

    folderPath = fullfile(mainFolder, analysisFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    tableSummaryResults = readtable(excelPath);
    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    animalsNames = string(table2array(tableSummaryResults(:, 1)));
    animalsNamesFields = strrep(strrep(animalsNames, ' ', ''), '-', '');
    animalsCount = size(experimentsDirectories, 1);
    learningStagesCount = length(experimentsLabels);
    matrix_largeEventsPercentagePerMouse = nan(animalsCount, learningStagesCount);
    matrix_avgAmpAllROIsAllEventsPerMouse = nan(animalsCount, learningStagesCount);
    matrix_countAvgEventsPerTrialAllROIsPerMouse = nan(animalsCount, learningStagesCount);

    for animalIndex = 1:animalsCount
        for learningStageIndex = 1:learningStagesCount
            currAnimalField = animalsNamesFields(animalIndex);
            currLearningField = experimentsLabels(learningStageIndex);

            perMouse_allEventsPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = [];
            perMouse_allEventsAmpPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = [];
            perMouse_allEventsAmpAllROIsPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = [];
            perMouse_avgEventsAmplitudePerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = [];

            % for events counts
            perMouse_countEventsPerTrialPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = [];
        end

        perMouse_allEventsAmpAllROIsAllStagesCombined.(char(currAnimalField)) = [];
    end

    meanAmplitudePerMouse = nan(1, animalsCount);

    expCountPerMouse = zeros(1, animalsCount);
    for animalIndex = 1:animalsCount
        currDirectories = experimentsDirectories(animalIndex, :);
        expCountPerMouse(animalIndex) = sum(~cellfun('isempty', currDirectories));
    end

    for animalIndex = 1:animalsCount
        currAnimalField = animalsNamesFields(animalIndex);

        % save all events to calculate mean amp for later use in % large
        allEventsPerAnimal = [];

        for learningStageIndex = 1:expCountPerMouse(animalIndex)
            currLearningField = experimentsLabels(learningStageIndex);
            currDirectory = char(experimentsDirectories(animalIndex, learningStageIndex));
            load(fullfile(currDirectory, 'SessionEventsPerROIs.mat')); 
            % save all the events details per roi per mouse per learning
            % stage
            perMouse_allEventsPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = eventsTables;
            % same but only save amplitude (H)
            currEventsAmp = cellfun(@(tbl) tbl.H, eventsTables, 'UniformOutput', false);
            if doMinusBaseline % if we want to minus the baseline, bottom 10%
                % we need to do minus baseline for each ROI!
                % some ROIs are more noisy than others, that's why we need
                % to do it seperately for each one
                currEventsAmp_minusBaseline = MinusBaselinePerROI(currEventsAmp);
                currEventsAmp = currEventsAmp_minusBaseline;
            end
            
            perMouse_allEventsAmpPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = currEventsAmp;
            % now only save the average of all events per ROI
            H_avg = cellfun(@(tbl) mean(tbl.H, 'omitnan'), eventsTables);
            perMouse_avgEventsAmplitudePerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = H_avg;
            matrix_avgAmpAllROIsAllEventsPerMouse(animalIndex, learningStageIndex) = mean(H_avg, 'omitnan');
            currAllEvents = vertcat(currEventsAmp{:});
            perMouse_allEventsAmpAllROIsPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = currAllEvents;
            allEventsPerAnimal = [allEventsPerAnimal; currAllEvents];

            % there's a problem in CT36 cause TPA are not in the same
            % folder so the function can't calculate it using # TPA
            if currAnimalField == "CT36N1"
                trialsCount = CT36TrialsCount(learningStageIndex);
            else
                trialsCount = countTrialsInFolder(currDirectory);
            end

            currEventsCountPerROIPerTrial = cellfun(@(x) size(x, 1), eventsTables)/trialsCount;
            perMouse_countEventsPerTrialPerROIPerLearningStage.(char(currAnimalField)).(char(currLearningField)) = currEventsCountPerROIPerTrial;
            matrix_countAvgEventsPerTrialAllROIsPerMouse(animalIndex, learningStageIndex) = mean(currEventsCountPerROIPerTrial);

            clear 'SessionEventsPerROIs.mat';
        end

        % calculate the mean amp then clear the all events array
        meanAmplitudePerMouse(animalIndex) = mean(allEventsPerAnimal);
        perMouse_allEventsAmpAllROIsAllStagesCombined.(char(currAnimalField)) = allEventsPerAnimal;
        
    end
    save(fullfile(folderPath, 'workspace.mat'));

    f_boxplots = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile; hold on;
    titleP = "events avg amplitude per mouse throughout learning (events per ROI)";
    coloredBoxTile(matrix_avgAmpAllROIsAllEventsPerMouse, currColors, experimentsLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(matrix_avgAmpAllROIsAllEventsPerMouse, currColors, experimentsLabels, titleP);

    matrix_largeEventPercentage = calculateLargeEventPercentage(perMouse_allEventsAmpAllROIsPerLearningStage, meanAmplitudePerMouse, animalsCount, learningStagesCount, animalsNamesFields, experimentsLabels);
    nexttile; hold on;
    titleP = "% of large events";
    coloredBoxTile(matrix_largeEventPercentage, currColors, experimentsLabels, titleP);

    % now the same but instead of averaging all rois for each mouse
    % we do the avg for each roi and show all fo them
    perMouse_avgAmpPerROIPerLearningStage_Matrix = convertStructToMatrix_ROIs(perMouse_avgEventsAmplitudePerROIPerLearningStage);
    nexttile; hold on;
    titleP = "events avg amplitude per ROI throughout learning (events per ROI)";
    coloredBoxTile(perMouse_avgAmpPerROIPerLearningStage_Matrix, currColors, experimentsLabels, titleP);
    nexttile; hold on;
    titleP = "events avg amplitude per ROI throughout learning (events per ROI)";
    plotMeanSEM(perMouse_avgAmpPerROIPerLearningStage_Matrix, experimentsLabels, titleP);
    
    nexttile; hold on;
    titleP = "#events/trial avg per mouse all ROIs throughout learning";
    coloredBoxTile(matrix_countAvgEventsPerTrialAllROIsPerMouse, currColors, experimentsLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(matrix_countAvgEventsPerTrialAllROIsPerMouse, currColors, experimentsLabels, titleP);

    
    f_ROIsTrendsFigure = figure('Position', [100, 100, 2500, 2000]); hold on;
    plotROIActivityChanges_ScatterPlot2(perMouse_allEventsAmpPerROIPerLearningStage, experimentsLabels, folderPath);

    
%     plotROIActivityTrends(perMouse_avgAmpPerROIPerLearningStage_Matrix);

    mysave(f_boxplots, [folderPath, '/f_boxplots']);
    mysave(f_ROIsTrendsFigure, [folderPath, '/f_ROIsTrendsFigure']);
    close all;

    save(fullfile(folderPath, 'workspace.mat'));
end