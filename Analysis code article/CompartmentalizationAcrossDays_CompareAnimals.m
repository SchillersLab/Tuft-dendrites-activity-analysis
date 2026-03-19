function CompartmentalizationAcrossDays_CompareAnimals
   
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Compartmentalization\';
    runnerNumber = 'Run15 - from mantel per event run 20';
    excelPath = 'control mice - mantel per event.xlsx';
    excelPathSR = 'control mice for mantel per event - SR.xlsx';
    clustersCount = 4;
    clusters = ["cluster1" "cluster2" "cluster3" "cluster4" "all"];

    % mantel data found in each directory in:
    templateMantel = "/Mantel/Reg/PerClusterMantelTable_ByH.csv";

    isCNO = false; isBaseline = false; isCNOExpert = false; isOpto = false;
    if contains(runnerNumber, "expert")
        isCNOExpert = true;
    elseif contains(runnerNumber, "CNO") 
        isCNO = true; % to add the CNO color to the color matrix
    elseif contains(runnerNumber, "opto") 
        isCNO = true; % to add the CNO color to the color matrix
    elseif contains(runnerNumber, "baseline")
        isBaseline = true; 
    end
     
    

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);

    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);

    % getting the directories starting from column 3 because first col is
    % mouse name and second column is #cluster
    experimentsDirectories = table2array(tableSummaryResults(:, 3:end)); 
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(3:end);
    animalsNames = table2array(tableSummaryResults(:, 1));

    % Number of colors needed, maximum number, so we'd have an rgb color
    % mix for every experiment / animal 
    numColorsNeeded = max(size(experimentsDirectories, 1), size(experimentsDirectories, 2));
    if (isBaseline)
        c = createColorsMatrixBaselines(numColorsNeeded);
    elseif(isCNOExpert)
         c = createColorsMatrixExpertCNO(numColorsNeeded); % rgb matrix of colors to use
    else
        c = createColorsMatrix(numColorsNeeded, isCNO); % rgb matrix of colors to use
    end


    expCount = size(experimentsDirectories, 1);
    learningStagesCount = length(experimentsLabels);

    for learningStageIndex = 1:learningStagesCount
        for clusterindex = 1:length(clusters)
            mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterindex))) = [];
            mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterindex))) = [];
        end
    end

    % what cluster is the suitable one for each mouse:
    relevantClusterForEachMouse = table2array(tableSummaryResults(:, 2));

    mantelForAllMice_PerCluster = nan(expCount, learningStagesCount);
    % mantel val per chosen cluster * (#cluster events / #total events)
    mantelForAllMice_PerCluster_WeightedByEventsPercentageOfAllEvents = nan(expCount, learningStagesCount);
    % mantel val per chosen cluster * (#cluster events / #trial count)
    mantelForAllMice_PerCluster_WeightedByEventsPerTrial = nan(expCount, learningStagesCount);

    eventsPercentagesPerCluster3DMatrix = nan(expCount, learningStagesCount, clustersCount);
    eventsPerTrialPerCluster3DMatrix = nan(expCount, learningStagesCount, clustersCount);

    % what is the percentage of events that had a significant mantel value
    % out of all the events belonging to the specific cluster
    mantelPerEvent_percentageSigRlvntClstrOfRlvntClstr = nan(expCount, learningStagesCount);
    % what is the percentage of events that had a significant mantel value
    % out of all the events belonging to the specific cluster
    mantelPerEvent_percentageSigRlvntClstrOfAll = nan(expCount, learningStagesCount);
    % what is the count of events that had a significant mantel value per
    % the relevant cluster, normalized by trial count
    mantelPerEvent_CountPerTrialSigPerRelevantCluster = nan(expCount, learningStagesCount);
    mantelPerEvent_significantPercentage = nan(expCount, learningStagesCount);
    mantelPerEvent_CountPerTrialSig = nan(expCount, learningStagesCount);

    eventsCountAllMice = nan(expCount, learningStagesCount);
    trialsCountAllMice = nan(expCount, learningStagesCount);

    for learningStageIndex = 1:learningStagesCount
        for expIndex = 1:expCount
            currFolder = experimentsDirectories(expIndex, learningStageIndex);
            if ~isempty(char(currFolder)) % in case some animals don't have directories for all learning stages
                getMantelTableDirectory = fullfile(currFolder, templateMantel);
                currTablesMatrix = readtable(getMantelTableDirectory);
                currMantelValCluster = table2array(currTablesMatrix(relevantClusterForEachMouse(expIndex)+1, 2));
                mantelForAllMice_PerCluster(expIndex, learningStageIndex) = currMantelValCluster;
                eventsTable = load(fullfile(char(currFolder), 'allEventsTable.mat'));
                eventsCount = size(eventsTable.allEventsTable, 1);
                eventsCountAllMice(expIndex, learningStageIndex) = eventsCount;
                trialsCount = countTrialsInFolder(char(currFolder));
                trialsCountAllMice(expIndex, learningStageIndex) = trialsCount;
                currSigMantelPValEvents = eventsTable.allEventsTable(eventsTable.allEventsTable.MantelPval<=0.01, :);
                for clusterIndex = 1:clustersCount
                    eventsClusterCount =  sum(eventsTable.allEventsTable.clusterByH==clusterIndex);
                    eventsPercentagesPerCluster3DMatrix(expIndex, learningStageIndex, clusterIndex) = eventsClusterCount/eventsCount;
                    eventsPerTrialPerCluster3DMatrix(expIndex, learningStageIndex, clusterIndex) = eventsClusterCount/trialsCount;

                    % save the mantel values for later use
                    mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex))) = [mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex))); eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByH==clusterIndex)];
                    % save the mantel values of the significant pval events
                    mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex))) = [mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex))); currSigMantelPValEvents.MantelOut(currSigMantelPValEvents.clusterByH==clusterIndex)];

                end

                mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).all = [mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).all; eventsTable.allEventsTable.MantelOut(:)];
                mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).all = [mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).all; currSigMantelPValEvents.MantelOut(:)];
                currRelevantCluster = relevantClusterForEachMouse(expIndex);
                currRelevantEvents = eventsTable.allEventsTable(eventsTable.allEventsTable.clusterByH==currRelevantCluster, :);
                currRelevantClusterEventsCount = size(currRelevantEvents, 1);
                relevantEventsCountAllMice(expIndex, learningStageIndex) = currRelevantClusterEventsCount;
                sigMantelValEvents = sum(currRelevantEvents.MantelPval<=0.01);
                mantelPerEvent_percentageSigRlvntClstrOfRlvntClstr(expIndex, learningStageIndex) = sigMantelValEvents/currRelevantClusterEventsCount;
                mantelPerEvent_percentageSigRlvntClstrOfAll(expIndex, learningStageIndex) = sigMantelValEvents/eventsCount;
                mantelPerEvent_CountPerTrialSigPerRelevantCluster(expIndex, learningStageIndex) = sigMantelValEvents/trialsCount;
                percentage_sigMantelValEvents_All = sum(eventsTable.allEventsTable.MantelPval<=0.01)/eventsCount;
                mantelPerEvent_significantPercentage(expIndex, learningStageIndex) = percentage_sigMantelValEvents_All;
                mantelPerEvent_CountPerTrialSig(expIndex, learningStageIndex) = sum(eventsTable.allEventsTable.MantelPval<=0.01)/trialsCount;
           
                mantelForAllMice_PerCluster_WeightedByEventsPercentageOfAllEvents(expIndex, learningStageIndex) = currMantelValCluster*(currRelevantClusterEventsCount/eventsCount);
                mantelForAllMice_PerCluster_WeightedByEventsPerTrial(expIndex, learningStageIndex) = currMantelValCluster*(currRelevantClusterEventsCount/trialsCount);

            end
        end
    end
    
    figureWidth = 2000;
    figureHeight = 1000;
    if (isBaseline) || (isCNOExpert)
        currColors = c(1:2, :);
    else
        currColors = c(2:(length(experimentsLabels)+1), :);
    end

    f_histograms = figure('Position', [100, 100, figureWidth, figureHeight]);
    title("mantel per event - values for all mice");
    for clusterIndex = 1:length(clusters)
        nexttile; hold on;
        for learningStageIndex = 1:learningStagesCount
            currData = mantelValuesPerEvent_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex)));
            histogram(currData, 'Normalization','probability', BinWidth=0.01, FaceColor=currColors(learningStageIndex, :));
        end
        legend(experimentsLabels); title(clusters(clusterIndex));
    end
    mysave(f_histograms, [folderPath, '/mantelPerEventValuesAllMice']);

    f_histograms_significant = figure('Position', [100, 100, figureWidth, figureHeight]);
    title("mantel per event - values for all mice - sig events only");
    for clusterIndex = 1:length(clusters)
        nexttile; hold on;
        for learningStageIndex = 1:learningStagesCount
            currData = mantelValuesPerEvent_sigEvents_allMice.(char(experimentsLabels(learningStageIndex))).(char(clusters(clusterIndex)));
            histogram(currData, 'Normalization','probability', BinWidth=0.01, FaceColor=currColors(learningStageIndex, :));
        end
        legend(experimentsLabels); title(clusters(clusterIndex));
    end
    
    mysave(f_histograms_significant, [folderPath, '/mantelPerEventValuesAllMice_sigEvents']);


    f = figure('Position', [100, 100, figureWidth, figureHeight]);
    
    nexttile; hold on;
    titleP = "Success rates";
    coloredBoxTile(experimentsSR, currColors, experimentsLabels, titleP);
    
    nexttile; hold on;
    titleP = "Mantel Value Across Days (Comparmentalization)";
    coloredBoxTile(mantelForAllMice_PerCluster, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Value Across Days (Comparmentalization) weighted by #clusterEvents/#allEvents";
    coloredBoxTile(mantelForAllMice_PerCluster_WeightedByEventsPercentageOfAllEven, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Value Across Days (Comparmentalization) weighted by #clusterEvents/#trialCount";
    coloredBoxTile(mantelForAllMice_PerCluster_WeightedByEventsPerTrial, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Per Event - % significant events out of all events";
    coloredBoxTile(mantelPerEvent_significantPercentage, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Per Event - # significant events per trial";
    coloredBoxTile(mantelPerEvent_CountPerTrialSig, currColors, experimentsLabels, titleP);


    nexttile; hold on;
    titleP = "Mantel Per Event - % significant chosen cluster pval<0.01 out of chosen cluster events";
    coloredBoxTile(mantelPerEvent_percentageSigRlvntClstrOfRlvntClstr, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Per Event - % significant chosen cluster pval<0.01 out of all events";
    coloredBoxTile(mantelPerEvent_percentageSigRlvntClstrOfAll, currColors, experimentsLabels, titleP);

    nexttile; hold on;
    titleP = "Mantel Per Event - # significant pval<0.01 out of chosen cluster events per trial";
    coloredBoxTile(mantelPerEvent_CountPerTrialSigPerRelevantCluster, currColors, experimentsLabels, titleP);

    mysave(f, [folderPath, '/mantelVariationsAllFigure']);

    p_values_matrix.mantelPerCluster =  nan(learningStagesCount, learningStagesCount);

    if (isCNO)
        titleF = 'mantel values per cluster - beginner vs CNO';
        p_values_matrix.mantelPerCluster(2, 1) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [2 1]), f, titleF);
    
        titleF = 'mantel values per cluster - middle vs CNO';
        p_values_matrix.mantelPerCluster(2, 3) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [2 3]), f, titleF);
        

        titleF = 'mantel values per cluster - expert vs CNO';
        p_values_matrix.mantelPerCluster(2, 4) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [2 4]), f, titleF);
   
        titleF = 'mantel values per cluster - beginner vs middle';
        p_values_matrix.mantelPerCluster(1, 3) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 3]), f, titleF);

        titleF = 'mantel values per cluster - beginner vs expert';
        p_values_matrix.mantelPerCluster(1, 4) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 4]), f, titleF);

        titleF = 'mantel values per cluster - middle vs expert';
        p_values_matrix.mantelPerCluster(3, 4) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [3 4]), f, titleF);

    elseif (isBaseline)
        titleF = 'mantel values per cluster - baseline before vs baseline after learning';
        p_values_matrix.mantelPerCluster(1, 2) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 2]), f, titleF);
    elseif (isCNOExpert)
        titleF = 'mantel values per cluster - control expert vs CNO expert';
        p_values_matrix.mantelPerCluster(1, 2) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 2]), f, titleF);
    else
        titleF = 'mantel values per cluster - beginner vs middle';
        p_values_matrix.mantelPerCluster(1, 2) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 2]), f, titleF);
    
        titleF = 'mantel values per cluster - beginner vs expert';
        p_values_matrix.mantelPerCluster(1, 3) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [1 3]), f, titleF);
        
        titleF = 'mantel values per cluster - middle vs expert';
        p_values_matrix.mantelPerCluster(2, 3) = amplitudePermTestingWithFig(mantelForAllMice_PerCluster(:, [2 3]), f, titleF);

    end
    mysave(f, [folderPath, '/mantelVariationsAllFigure']);
    save([folderPath, '\allMantelData.mat'], 'mantelForAllMice_PerCluster');
    save([folderPath, '\pValsShuffled.mat'], 'p_values_matrix');


    f_clustersPercentages = figure('Position', [100, 100, 1500, 1000]); hold on;
    labelsFig = ["cluster1", "cluster2", "cluster3", "cluster4"];
    for clusterIndex = 1:clustersCount
        nexttile; hold on;
        titleP = ["events percentages for cluster ", clusterIndex];
        currData = eventsPercentagesPerCluster3DMatrix(:, :, clusterIndex);
        coloredBoxTile(currData, c(2:(length(experimentsLabels)+1), :), experimentsLabels, titleP);
%         meanCurrData = mean(currData, 1, 'omitnan');
%         x_data = [1:learningStagesCount];
%         plotMeanWithSEM(currData, x_data, meanCurrData, c(clusterIndex,:), ...
%             10, titleP, labelsFig);
    end
    mysave(f_clustersPercentages, [folderPath, '/clusterPercentagesEvents']);
    save(sprintf('%s/eventsPercentagesMatrix.mat', folderPath), 'eventsPercentagesPerCluster3DMatrix');

    f_clustersPerTrial =  figure('Position', [100, 100, 1500, 1000]); hold on;
    labelsFig = ["cluster1", "cluster2", "cluster3", "cluster4"];
    for clusterIndex = 1:clustersCount
        nexttile; hold on;
        titleP = ["events per trial for cluster ", clusterIndex];
        currData = eventsPerTrialPerCluster3DMatrix(:, :, clusterIndex);
        coloredBoxTile(currData, c(2:(length(experimentsLabels)+1), :), experimentsLabels, titleP);
%         
%         meanCurrData = mean(currData, 1, 'omitnan');
%         x_data = [1:learningStagesCount];
%         plotMeanWithSEM(currData, x_data, meanCurrData, c(clusterIndex,:), ...
%             10, titleP, labelsFig);
    end
    mysave(f_clustersPerTrial, [folderPath, '/clusterPerTrialEvents']);
    save(sprintf('%s/eventsPerTrialMatrix.mat', folderPath), 'eventsPerTrialPerCluster3DMatrix');

    % normalize per max in each mouse
    mantelForAllMice_normalized = nan(expCount, learningStagesCount);
    for expIndex = 1:expCount
        findmax = max(mantelForAllMice_PerCluster(expIndex, :));
        mantelForAllMice_normalized(expIndex, :) = mantelForAllMice_PerCluster(expIndex, :) / findmax;
    end
    figure; nexttile; hold on;
    coloredBoxTile(mantelForAllMice_normalized, currColors, experimentsLabels, titleP);
    
    save(fullfile(folderPath, 'workspace.mat'));

    close all;
    

end