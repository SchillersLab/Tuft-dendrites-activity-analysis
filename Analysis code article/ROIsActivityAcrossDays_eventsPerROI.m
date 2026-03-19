function ROIsActivityAcrossDays_eventsPerROI
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\';
    animalName = 'CT51';
    analysisFolder = 'ROIs Activity Across Days';
    neuronNumber = 'N2';
    runnerNumber = 'Run1';
    excelPath = 'CT51 data N2.xlsx';
    folderPath = fullfile(mainFolder, animalName, analysisFolder, runnerNumber, neuronNumber);
    excelPath = fullfile(folderPath, excelPath);
    c = createColorsMatrix(4, false); currColors = c(2:end, :);

    tableSummaryResults = readtable(excelPath);
    experimentsDirectories = table2array(tableSummaryResults);
    experimentsLabels = tableSummaryResults.Properties.VariableNames;
    learningStagesCount = length(experimentsLabels);
    fields = string(experimentsLabels);
    
    for learningStageIndex = 1:learningStagesCount
        currFolder =  char(experimentsDirectories(learningStageIndex));
        load(fullfile(currFolder, '\SessionEventsPerROIs.mat'));
        % calculate the # events in each ROI in this learning stage and
        % return and array where each cell is an ROI and each cell contains
        % a number of total events for this ROI in this experiment
        currExperimentEvents = calculateEventsPerROIsFromTable(eventsTables);
        trialsCount = countTrialsInFolder(currFolder);
        currField = char(fields(learningStageIndex));
        eventsCountPerROI.(currField) = currExperimentEvents;
        % normalize it by trial count to get events per ROI per trial
        eventsCountPerROIPerTrial.(char(fields(learningStageIndex))) = currExperimentEvents/trialsCount;
        % calculate the average amplitude of events per ROI
        currAverageAmplitudes = calculateAverageAmplitudeOfAllEventsPerROIFromTable(eventsTables);
        eventsAverageAmplitudePerROI.(currField) = currAverageAmplitudes;
        % currAllAmplitudesPerROI: save the amplitudes of all events for each ROI for later use
        % currAllAmplitudes: save the amplitudes of all events for all ROIs
        % together
        [currAllAmplitudesPerROI currAllAmplitudes] = SaveAllAmplitudesFromEventsTable(eventsTables);
        eventsAllAmplitudesPerROI.(currField) = currAllAmplitudesPerROI;
        eventsAllAmplitudesPerAnimal_AllROIs.(currField) = currAllAmplitudes;
    end
    
    f_histograms = figure('Position', [100, 100, 2500, 2000]);
    nexttile; hold on;     
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.beginner, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(1, :));
    title("beginner events for all ROIs"); xlabel("df/f"); ylabel("probability");
    nexttile; hold on;     
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.middle, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(2, :));
    title("middle events for all ROIs"); xlabel("df/f"); ylabel("probability");
    nexttile; hold on;  
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.expert, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(3, :));
    title("expert events for all ROIs"); xlabel("df/f"); ylabel("probability");
    nexttile; hold on;
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.beginner, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(1, :));
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.middle, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(2, :));
    title("beginner middle events for all ROIs"); xlabel("df/f"); ylabel("probability");
    legend(["beginner" "middle"]);
    nexttile; hold on;
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.beginner, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(1, :));
    histogram(eventsAllAmplitudesPerAnimal_AllROIs.expert, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(3, :));
    title("beginner expert events for all ROIs"); xlabel("df/f"); ylabel("probability");
    legend(["beginner" "expert"]);
    mysave(f_histograms, [folderPath, '/f_histograms']);

%     maxLength = max([length(eventsAllAmplitudesPerAnimal_AllROIs.beginner); length(eventsAllAmplitudesPerAnimal_AllROIs.middle); length(eventsAllAmplitudesPerAnimal_AllROIs.expert)]);
%     normalized_beginner = nan(1, maxLength); normalized_beginner(1:length(eventsAllAmplitudesPerAnimal_AllROIs.beginner)) = eventsAllAmplitudesPerAnimal_AllROIs.beginner;
%     normalized_middle = nan(1, maxLength); normalized_middle(1:length(eventsAllAmplitudesPerAnimal_AllROIs.middle)) = eventsAllAmplitudesPerAnimal_AllROIs.middle;
%     normalized_expert = nan(1, maxLength); normalized_expert(1:length(eventsAllAmplitudesPerAnimal_AllROIs.expert)) = eventsAllAmplitudesPerAnimal_AllROIs.expert;
%     f_histograms = figure; 
%     nexttile; hold on; 
%     histogram(eventsAllAmplitudesPerAnimal_AllROIs.beginner, 'Normalization','probability', BinWidth=0.05);
%     nexttile; hold on;
%     histogram(normalized_middle, 'Normalization','probability', BinWidth=0.05);
    
%     histogram(normalized_beginner, 'Normalization','probability', BinWidth=0.05);
%     histogram(normalized_middle, 'Normalization','probability', BinWidth=0.05);
%     histogram(normalized_expert, 'Normalization','probability', BinWidth=0.05);
%     legend(fields);
        
    allamplitudes = [eventsAllAmplitudesPerAnimal_AllROIs.beginner; eventsAllAmplitudesPerAnimal_AllROIs.middle; eventsAllAmplitudesPerAnimal_AllROIs.expert];
    meanAmp = mean(allamplitudes);
    perc_large_beginner = sum(eventsAllAmplitudesPerAnimal_AllROIs.beginner>meanAmp)/length(eventsAllAmplitudesPerAnimal_AllROIs.beginner);
    perc_large_expert = sum(eventsAllAmplitudesPerAnimal_AllROIs.expert>meanAmp)/length(eventsAllAmplitudesPerAnimal_AllROIs.expert);
    avg_large_beginner = mean(eventsAllAmplitudesPerAnimal_AllROIs.beginner(eventsAllAmplitudesPerAnimal_AllROIs.beginner>meanAmp));
    avg_large_expert = mean(eventsAllAmplitudesPerAnimal_AllROIs.expert(eventsAllAmplitudesPerAnimal_AllROIs.expert>meanAmp));

    roisCount = length(eventsCountPerROI.(char(fields(1))));
    matrix_eventsCountAll = nan(roisCount, length(fields));
    matrix_eventsCountAllPerTrial = nan(roisCount, length(fields));
    matrix_eventsAmplitudesAverageAll = nan(roisCount, length(fields));

    for fieldIndex = 1:length(fields)
        matrix_eventsCountAll(:, fieldIndex) = eventsCountPerROI.(char(fields(fieldIndex)))';
        matrix_eventsCountAllPerTrial(:, fieldIndex) = eventsCountPerROIPerTrial.(char(fields(fieldIndex)))';
        matrix_eventsAmplitudesAverageAll(:, fieldIndex) = eventsAverageAmplitudePerROI.(char(fields(fieldIndex)))';
    end

    f1 = figure('Position', [100, 100, 1250, 800]);
    nexttile; hold on;
    titleP = "# events per ROI";
    coloredBoxTile_noDataLabels(matrix_eventsCountAll, currColors, fields, titleP);
    nexttile; hold on;
    titleP = "# events per ROI per trial";
    coloredBoxTile_noDataLabels(matrix_eventsCountAllPerTrial, currColors, fields, titleP);
    nexttile; hold on;
    titleP = "average amplitude per event per ROI";
    coloredBoxTile_noDataLabels(matrix_eventsAmplitudesAverageAll, currColors, fields, titleP);
    mysave(f1, [folderPath, '/f1_eventsPerROI']);

    count_decreaseEvents = 0; count_increaseEvents = 0; count_variableEvents = 0;
    amplitude_decreaseEvents = 0; amplitude_increaseEvents = 0; amplitude_variableEvents = 0;
   
    for ROIIndex = 1:roisCount

        increasingCount = true; decreasingCount = true;
        increasingAmp = true; decreasingAmp = true;
        currArrayCount = matrix_eventsCountAllPerTrial(ROIIndex, :);
        currArrayAmp = matrix_eventsAmplitudesAverageAll(ROIIndex, :);
        for fieldIndex = 1:(length(fields)-1)
            if currArrayCount(fieldIndex) > currArrayCount(fieldIndex+1)
                increasingCount = false; % Values are not increasing
            elseif currArrayCount(fieldIndex) < currArrayCount(fieldIndex+1)
                decreasingCount = false; % Values are not decreasing
            end
            if currArrayAmp(fieldIndex) > currArrayAmp(fieldIndex+1)
                increasingAmp = false; % Values are not increasing
            elseif currArrayAmp(fieldIndex) < currArrayAmp(fieldIndex+1)
                decreasingAmp = false; % Values are not decreasing
            end
        end

        if increasingCount && decreasingCount
            fprintf('The values in currArrayCount are variable (sometimes increasing and sometimes decreasing).\n');
            count_variableEvents = count_variableEvents + 1;
        elseif increasingCount
            fprintf('The values in currArrayCount are increasing.\n');
            count_increaseEvents = count_increaseEvents + 1;
        elseif decreasingCount
            fprintf('The values in currArrayCount are decreasing.\n');
            count_decreaseEvents = count_decreaseEvents + 1;
        else
            fprintf('The values in the currArrayCount are neither strictly increasing nor strictly decreasing.\n');
            count_variableEvents = count_variableEvents + 1;
        end

        if increasingAmp && decreasingAmp
            fprintf('The values in currArrayAmp are variable (sometimes increasing and sometimes decreasing).\n');
            amplitude_variableEvents = amplitude_variableEvents + 1;
        elseif increasingAmp
            fprintf('The values in currArrayAmp are increasing.\n');
            amplitude_increaseEvents = amplitude_increaseEvents + 1;
        elseif decreasingAmp
            fprintf('The values in currArrayAmp are decreasing.\n');
            amplitude_decreaseEvents = amplitude_decreaseEvents + 1;
        else
            fprintf('The values in the currArrayAmp are neither strictly increasing nor strictly decreasing.\n');
            amplitude_variableEvents = amplitude_variableEvents + 1;
        end
            
        
    end
        
    dataBar_count = [count_increaseEvents/roisCount, count_decreaseEvents/roisCount, count_variableEvents/roisCount];
    f2 = figure; bar(dataBar_count);
    title("% of ROIs with change in # events per trial");
    xticks(1:3);
    xticklabels({'% increased', '% decreased', '% variable'});  
    mysave(f2, [folderPath, '/f2_percentageEventsROIsChange']);

    dataBar_amplitude = [amplitude_increaseEvents/roisCount, amplitude_decreaseEvents/roisCount, amplitude_variableEvents/roisCount];
    f3 = figure; bar(dataBar_amplitude);
    title("% of ROIs with change in events' amplitudes");
    xticks(1:3);
    xticklabels({'% increased', '% decreased', '% variable'}); 
    mysave(f3, [folderPath, '/f3_amplitudeEventsROIsChange']);
    
    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    
    
    % next, write code to check which percentage of rois decreased
    % activity, decreased events etc











    
end