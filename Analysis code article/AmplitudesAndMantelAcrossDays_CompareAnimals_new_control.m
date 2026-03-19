function AmplitudesAndMantelAcrossDays_CompareAnimals_new_control
    
    clc; clear; close all;
    %% CONTINUE FROM LINE 1348 
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes';
    runnerNumber = 'Run46B - control mice - post all checkup without CT36, CT60, CT71 - original matlab function';
    excelPath = 'control mice - all.xlsx';
    excelPathSR = 'control mice - all - SR.xlsx';
    decayTo = 0.37;
    mantelThr = 0.2;
    ampThr = 0.4;
    ampThr_minusBaseline = 0.3;
    data_figure1HistogramsCompare = [2 3 ; 2 4 ; 3 4]; % which fields to compare in histogram figure 
    data_figure1AmpsAndMantelCompare = [1:5]; % which fields to compare in box plots in amplitudes and mantel figures
    doFigBaseline = false; % do we want to also compare baseline before and after?
    if (doFigBaseline)
        data_figure2HistogramsCompare = [1 5];
        data_figure2AmpsAndMantelCompare = [1 5];
    end
%     histogramCompare = [1, 5 ; 2, 4 ; 3, 4]; % what to compare with what in the histogram figure
%     doStatistics = true; % this is statistics for specific comparisons defined in the dostatistics part of the code
    
    isCNO = false;
    if contains(runnerNumber, "CNO")
        isCNO = true; % to add the CNO color to the color matrix
    end

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);

    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);
    animalsNames = table2array(tableSummaryResults(:, 1));
    
    % Number of colors needed, maximum number, so we'd have an rgb color
    % mix for every experiment / animal 
    numColorsNeeded = max(size(experimentsDirectories, 1), size(experimentsDirectories, 2));
    c = createColorsMatrix(numColorsNeeded, isCNO); % rgb matrix of colors to use

    expCount = size(experimentsDirectories, 1);
    learningStagesCount = length(experimentsLabels);

    % define pdf function parameters
    pdfValueX = 0:0.05:3; % will be equivalent to df/f
    indxAmpThr = ampThr/0.05 + 1;
    indxAmpThr_minusBaseline = ampThr_minusBaseline / 0.05 + 1;
    pdfValuesX_aboveThr = pdfValueX(indxAmpThr:end);
    pdfValuesX_aboveThr_minusBaseline = pdfValueX(indxAmpThr_minusBaseline:end);
    pdfValueX_mantel = 0:0.01:1; % will be equivalent to mantel values

    % defining the all_values_mantel_abovethr struct to store the mantel
    % values that are above 0.2 (considered good mantel)
    % also defining the allAmplitudeValues to save each learning stage
    % amplitude
    for i=1:length(experimentsLabels)
        allMantelValues.(char(experimentsLabels(i))) = [];
        allMantelValuesAboveThr.(char(experimentsLabels(i))) = [];
        allMantelValuesSig01.(char(experimentsLabels(i))) = [];
        allMantelValuesSig05.(char(experimentsLabels(i))) = [];
        allAmplitudeValues.(char(experimentsLabels(i))) = [];
        allAmplitudeValues_withoutCluster1.(char(experimentsLabels(i))) = [];
        allAmplitudeValues_minusBaseline.(char(experimentsLabels(i))) = [];
        allROIsActiveInEachLearningStage.(char(experimentsLabels(i))) = [];
        allSide1MinusSide2ActiveInEachLearningStage.(char(experimentsLabels(i))) = [];
        allPercentagesSide1Side2BelowThrAmp.(char(experimentsLabels(i))) = [];
        allAmplitudesBelowThrAmp.(char(experimentsLabels(i))) = [];
    end

   count_values_mantel_abovethr = zeros(expCount, learningStagesCount); % to count the number of mantel values above thr
   count_values_amplitude_abovethrdecay = zeros(expCount, learningStagesCount); % to count the number of events with amplitude above thr
   count_values_mantel_sig05 = zeros(expCount, learningStagesCount); % to count mantel values with significance of pval<0.05
   count_values_mantel_sig01 = zeros(expCount, learningStagesCount); % to count mantel values with significance of pval<0.01
   count_values_mantel_sig01_normalizedByTC = zeros(expCount, learningStagesCount);  % to count mantel values with significance of pval<0.01 normalized by #trials in each exp (to account for different trial count)
   percentage_values_mantel_sig01 = zeros(expCount, learningStagesCount); %  to get the percentage of events with mantel with significance of pval<0.01 out of all events in each exp
   totalEvents = zeros(expCount, learningStagesCount); % to count the number of events in each exp   
   totalEvents_normalizedByTC = zeros(expCount, learningStagesCount); % to count the number of events in each exp normalized by trial count
   

    % Set the desired figure width and height in pixels
    figureWidth = 2000;
    figureHeight = 1500;

    % create figures for future use in for loop - amplitudes
    f1_amplitudesAll = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

    % create figures for future use in for loop - amplitudes
    f1_amplitudesAll_lateComponent = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_lateComponent = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_lateComponent = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_lateComponent = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

    % create figures for future use in for loop - amplitudes
    f1_amplitudesAll_minusMin = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_minusMin = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_minusMin = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_minusMin = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

     % create figures for future use in for loop - amplitudes
    f1_amplitudesAll_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

    % create figures for future use in for loop - amplitudes
    f1_amplitudesAll_aboveThr = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_aboveThr = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_aboveThr = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_aboveThr = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

    f1_amplitudesAll_aboveThr_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_aboveThr_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_aboveThr_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_aboveThr_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title('all amplitudes SEM');

    f1_amplitudesAll_withoutCluster1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f2_amplitudesMean_withoutCluster1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f3_amplitudesMeanSEM_withoutCluster1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    f4_amplitudesMeanSEM_overlayed_withoutCluster1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 

    % create figures for future use in for loop - mantel
    f1_mantelAll = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2_mantelMean = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3_mantelMeanSEM = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4_mantelMeanSEM_overlayed = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
            
    pdfValuesY = nan(expCount, learningStagesCount, length(pdfValueX)); 
    pdfValuesY_minusMin = nan(expCount, learningStagesCount, length(pdfValueX));
    pdfValuesY_minusBaseline = nan(expCount, learningStagesCount, length(pdfValueX));
    pdfValuesY_latecomponent = nan(expCount, learningStagesCount, length(pdfValueX));
    pdfValuesY_aboveThr = nan(expCount, learningStagesCount, length(pdfValuesX_aboveThr));
    pdfValuesY_aboveThr_minusBaseline = nan(expCount, learningStagesCount, length(pdfValuesX_aboveThr_minusBaseline));
    pdfValuesY_withoutCluster1 = nan(expCount, learningStagesCount, length(pdfValueX));
    pdfValuesY_mantel = nan(expCount, learningStagesCount, length(pdfValueX_mantel));
    AUC_lateComponent = nan(expCount, learningStagesCount);
    AUC_withoutCluster1 = nan(expCount, learningStagesCount);
    AUC_aboveThr_minusBaseline = nan(expCount, learningStagesCount);
    AUC_aboveThr_histogram_minusBaseline = nan(expCount, learningStagesCount);
    AUC_aboveThr = nan(expCount, learningStagesCount);
    AUC_aboveThr_histogram = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethrdecay = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethrdecay_normalizedByTC = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_normalizedByTC = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_minusBaseline = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_minusBaseline_normalizedByTC = nan(expCount, learningStagesCount);
    percentage_values_amplitude_abovethramp_minusBaseline = nan(expCount, learningStagesCount);
    count_values_amplitude_withoutCluster1 = nan(expCount, learningStagesCount);
    count_values_amplitude_withoutCluster1_normalizedByTC = nan(expCount, learningStagesCount);
    count_values_mantel_abovethr = nan(expCount, learningStagesCount);
    count_values_mantel_sig05 = nan(expCount, learningStagesCount);
    count_values_mantel_sig01 = nan(expCount, learningStagesCount);
    count_values_mantel_sig01_normalizedByTC = nan(expCount, learningStagesCount);
    percentage_values_mantel_sig01 = nan(expCount, learningStagesCount);
    totalEvents = nan(expCount, learningStagesCount);
    totalEvents_normalizedByTC = nan(expCount, learningStagesCount);
    meanAmplitudeValues_latecomponent_all = nan(learningStagesCount, length(pdfValueX));
    allROIsActiveInEachEvent = cell(expCount, learningStagesCount);
    allPercentageSide1MinusSide2PerExp = cell(expCount, learningStagesCount);
    allAmplitudeValuesPerExp_minusBaseline = cell(expCount, learningStagesCount);

    minAmp = nan(expCount, learningStagesCount);
    medianAmp = nan(expCount, learningStagesCount);
    maxAmp = nan(expCount, learningStagesCount);
    avgAmp = nan(expCount, learningStagesCount);

    for learningStageIndex = 1:learningStagesCount

        figure(f1_amplitudesAll);
        nexttile;

        figure(f1_amplitudesAll_minusMin);
        nexttile;

        figure(f1_amplitudesAll_minusBaseline);
        nexttile;

        figure(f1_amplitudesAll_lateComponent);
        nexttile;

        figure(f1_amplitudesAll_aboveThr);
        nexttile;

        figure(f1_amplitudesAll_aboveThr_minusBaseline)
        nexttile;

        figure(f1_amplitudesAll_withoutCluster1);
        nexttile;

        figure(f1_mantelAll);
        nexttile;
        
        f_histograms_all = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
        titleP = ['histograms of each animal - all amplitudes - ', char(experimentsLabels(learningStageIndex))];
        title(titleP);

        f_histograms_all_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
        titleP = ['histograms of each animal - all amplitudes minus baseline - ', char(experimentsLabels(learningStageIndex))];
        title(titleP);

        currExpCount = zeros(expCount, 1); % to check for each animal if it has this stage of learning (1) or not (0)
        for expIndex = 1:expCount

            currentFolder = char(experimentsDirectories(expIndex, learningStageIndex));

            if ~isempty(currentFolder) % some animals don't have all the stages of learning so there will be no directory for them
                 
                currExpCount(expIndex) = 1; % to use sqrt(sum(currExpCount)) for the SEM
                trialsCount = countTrialsInFolder(currentFolder);
                % input: current folder. output: value for the lowest 10%
                % of activity from the roiActivityRawData (our "baseline")
                baselineToMinus(expIndex, learningStageIndex) = CalculateBaselineFromRunner(currentFolder);

                eventsTable = load(fullfile(currentFolder, 'allEventsTable.mat'));
                currAmplitudeValues = eventsTable.allEventsTable.H;
                eventsCount = size(eventsTable.allEventsTable, 1);
                figure(f_histograms_all); nexttile; hold on; currColor = c(learningStageIndex, :);
                auc = calculateAUCFromHistogram(currAmplitudeValues, ampThr, currColor);
                title(animalsNames(expIndex)); legend(experimentsLabels(learningStageIndex));
                AUC_aboveThr_histogram(expIndex, learningStageIndex) = auc;

                % minus baseline
                currAmplitudeValues_minusBaseline = currAmplitudeValues -  baselineToMinus(expIndex, learningStageIndex);
                figure(f_histograms_all_minusBaseline); nexttile; hold on; currColor = c(learningStageIndex, :);
                auc_minusBaseline = calculateAUCFromHistogram(currAmplitudeValues_minusBaseline, ampThr_minusBaseline, currColor);
                title(animalsNames(expIndex)); legend(experimentsLabels(learningStageIndex));
                AUC_aboveThr_histogram_minusBaseline(expIndex, learningStageIndex) = auc_minusBaseline;
                allAmplitudeValuesPerExp_minusBaseline(expIndex, learningStageIndex) = {currAmplitudeValues_minusBaseline};

                minAmp(expIndex, learningStageIndex) = min(currAmplitudeValues);
                medianAmp(expIndex, learningStageIndex) = median(currAmplitudeValues);
                maxAmp(expIndex, learningStageIndex) = max(currAmplitudeValues);
                meanAmp(expIndex, learningStageIndex) = mean(currAmplitudeValues);

                % minus the min value because of the shift in df/f values
                % from old animals vs new animals 
                % after romina's visit she re-calibrated the system so the
                % new animals have a different set of values
                currAmplitudeValues_minusMin = currAmplitudeValues -  minAmp(expIndex, learningStageIndex);
                

                % calculate the pdf for this experiment and save the values
                % in y1
                pd1 = fitdist(currAmplitudeValues,'Kernel','Width', 0.05);
                y1 = pdf(pd1,pdfValueX);
                % save y1 in a 3D array to later have all the data for all
                % mice
                pdfValuesY(expIndex, learningStageIndex, :) = y1;

                figure(f1_amplitudesAll); % for the pdf amplitudes for all animals
                hold on;
                plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);

                pd1_minusBaseline = fitdist(currAmplitudeValues_minusBaseline,'Kernel','Width', 0.05);
                y1_minusBaseline = pdf(pd1_minusBaseline,pdfValueX);
                pdfValuesY_minusBaseline(expIndex, learningStageIndex, :) = y1_minusBaseline;
                figure(f1_amplitudesAll_minusBaseline); % for the pdf amplitudes for all animals
                hold on;
                plot(pdfValueX, y1_minusBaseline, 'Color', c(expIndex,:), 'LineWidth', 1.5);

                % find when the peak of the pdf decays to 0.37
                % in other words: the peak shows the most common value of
                % df/f. we want to find the values above the threshold
                % (late component values)
                [maxVal,indexMax] = max(y1); % find the peak
                thr_decay = maxVal * decayTo; % find the value of the "decay"
                % find the index from where we want to take into account
                % the late component for this specific pdf for this mouse
                % for this exp
                firstIndex_after_threshold = find(y1(indexMax:end) < thr_decay, 1) + indexMax - 1;
                % save the values of the late component in lateComponentY1
                lateComponentY1 = y1(firstIndex_after_threshold:end);
                
                % component and save in AUC_lateComponent
                 % because the length of lateComponentY1 will be different
                % for each mouse (depending on the starting index of the
                % decay) we need to pad it with NaNs in the beginning so
                % they are the same length all of them (which will also be
                % the length of the pdfValueX, and the NaNs will be for the
                % df/f in the beginning before the late component)
                % save the late component values of y1 for future use
                pdfValuesY_latecomponent(expIndex, learningStageIndex, firstIndex_after_threshold:end) = lateComponentY1;
                % calculate the area under the curve for this late
                AUC_lateComponent(expIndex, learningStageIndex) = trapz(pdfValueX(firstIndex_after_threshold: end), lateComponentY1);
               
                
                figure(f1_amplitudesAll_lateComponent); % plotting the late component only, for each mouse
                hold on;
                plot(pdfValueX, squeeze(pdfValuesY_latecomponent(expIndex, learningStageIndex, :)), 'Color', c(expIndex,:), 'LineWidth', 1.5);

                % find the index where for the first time after the peak we
                % have decayed to less than the thr (meaning that the
                % amplitude is higher than this thr df/f)
                % then find the value of df/f of this index
                thrValDF = pdfValueX(firstIndex_after_threshold);
                % then keep in the currValuesAboveThrDecay only the values
                % of events that have a peak higher than the decayed
                currValuesAboveThrDecay = currAmplitudeValues(currAmplitudeValues>thrValDF);
                % count how many of those events we have in each mouse 
                count_values_amplitude_abovethrdecay(expIndex, learningStageIndex) = length(currValuesAboveThrDecay);
                count_values_amplitude_abovethrdecay_normalizedByTC(expIndex, learningStageIndex) = length(currValuesAboveThrDecay)/trialsCount;
                
                % save amplitude values above ampThr    
                currValuesAboveAmpThr = currAmplitudeValues(currAmplitudeValues>ampThr);
                % count how many of those events we have in each mouse 
                count_values_amplitude_abovethramp(expIndex, learningStageIndex) = length(currValuesAboveAmpThr);
                count_values_amplitude_abovethramp_normalizedByTC(expIndex, learningStageIndex) = length(currValuesAboveAmpThr)/trialsCount;

                % save the amplitude value for later on use with the
                % histogram and bins
                allAmplitudeValues.(char(experimentsLabels(learningStageIndex))) = ...
                 [allAmplitudeValues.(char(experimentsLabels(learningStageIndex))), currAmplitudeValues(:).'];

                %% same but for the minus baseline
                currValuesAboveAmpThr_minusBaseline = currAmplitudeValues_minusBaseline(currAmplitudeValues_minusBaseline>ampThr_minusBaseline);
                % count how many of those events we have in each mouse 
                count_values_amplitude_abovethramp_minusBaseline(expIndex, learningStageIndex) = length(currValuesAboveAmpThr_minusBaseline);
                count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(expIndex, learningStageIndex) = length(currValuesAboveAmpThr_minusBaseline)/trialsCount;
                 allAmplitudeValues_minusBaseline.(char(experimentsLabels(learningStageIndex))) = ...
                 [allAmplitudeValues_minusBaseline.(char(experimentsLabels(learningStageIndex))), currAmplitudeValues_minusBaseline(:).'];
                percentage_values_amplitude_abovethramp_minusBaseline(expIndex, learningStageIndex) = length(currValuesAboveAmpThr_minusBaseline)/eventsCount;

                %% values above df/f = ampThr
                curr_pdfValuesY_aboveThr = y1(indxAmpThr:end);
                pdfValuesY_aboveThr(expIndex, learningStageIndex, :) = curr_pdfValuesY_aboveThr;
                AUC_aboveThr(expIndex, learningStageIndex) = trapz(pdfValuesX_aboveThr, curr_pdfValuesY_aboveThr);
                figure(f1_amplitudesAll_aboveThr); % plotting the above threshold amplitudes, for each mouse
                hold on;
                plot(pdfValuesX_aboveThr, squeeze(pdfValuesY_aboveThr(expIndex, learningStageIndex, :)), 'Color', c(expIndex,:), 'LineWidth', 1.5);
                
                %% values above df/f = ampThr but for the minus baseline
                curr_pdfValuesY_aboveThr_minusBaseline = y1_minusBaseline(indxAmpThr_minusBaseline:end);
                pdfValuesY_aboveThr_minusBaseline(expIndex, learningStageIndex, :) = curr_pdfValuesY_aboveThr_minusBaseline;
                AUC_aboveThr_minusBaseline(expIndex, learningStageIndex) = trapz(pdfValuesX_aboveThr_minusBaseline, curr_pdfValuesY_aboveThr_minusBaseline);
                figure(f1_amplitudesAll_aboveThr_minusBaseline); % plotting the above threshold amplitudes, for each mouse
                hold on;
                plot(pdfValuesX_aboveThr_minusBaseline, squeeze(pdfValuesY_aboveThr_minusBaseline(expIndex, learningStageIndex, :)), 'Color', c(expIndex,:), 'LineWidth', 1.5);
                

                %% values without cluster 1
%                 _withoutCluster1
                eventsAmplitudes_withoutCluster1 = currAmplitudeValues(eventsTable.allEventsTable.clusterByH ~= 1);
                pd1 = fitdist(eventsAmplitudes_withoutCluster1,'Kernel','Width', 0.05);
                y1_withoutCluster1 = pdf(pd1,pdfValueX);
                pdfValuesY_withoutCluster1(expIndex, learningStageIndex, :) = y1_withoutCluster1;
                figure(f1_amplitudesAll_withoutCluster1); % for the pdf amplitudes for all animals
                hold on;
                plot(pdfValueX, y1_withoutCluster1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
                count_values_amplitude_withoutCluster1(expIndex, learningStageIndex) = length(eventsAmplitudes_withoutCluster1);
                count_values_amplitude_withoutCluster1_normalizedByTC(expIndex, learningStageIndex) = length(eventsAmplitudes_withoutCluster1) / trialsCount;
                AUC_withoutCluster1(expIndex, learningStageIndex) = trapz(pdfValueX, y1_withoutCluster1);
                allAmplitudeValues_withoutCluster1.(char(experimentsLabels(learningStageIndex))) = ...
                 [allAmplitudeValues_withoutCluster1.(char(experimentsLabels(learningStageIndex))), eventsAmplitudes_withoutCluster1(:).'];
            
                %% values minus the min
%                 currAmplitudeValues_minusMin
                pd1_minusMin = fitdist(currAmplitudeValues_minusMin,'Kernel','Width', 0.05);
                y1_minusMin = pdf(pd1_minusMin,pdfValueX);
                % save y1 in a 3D array to later have all the data for all
                % mice
                pdfValuesY_minusMin(expIndex, learningStageIndex, :) = y1_minusMin;

                figure(f1_amplitudesAll_minusMin); % for the pdf amplitudes for all animals
                hold on;
                plot(pdfValueX, y1_minusMin, 'Color', c(expIndex,:), 'LineWidth', 1.5);


                %% MANTEL
                pd1_mantel = fitdist(eventsTable.allEventsTable.MantelOut,'Kernel','Width', 0.05);
                y1_mantel = pdf(pd1_mantel,pdfValueX_mantel);
                pdfValuesY_mantel(expIndex, learningStageIndex, :) = y1_mantel;

                figure(f1_mantelAll); % mantel values in each mouse
                hold on;
                plot(pdfValueX_mantel, y1_mantel, 'Color', c(expIndex,:), 'LineWidth', 1.5);
                

                values_mantel_all = eventsTable.allEventsTable.MantelOut;

                % save mantel values above threshold and count them
                values_mantel_abovethr = values_mantel_all(values_mantel_all>mantelThr);
                count_values_mantel_abovethr(expIndex, learningStageIndex) = length(values_mantel_abovethr);
                % save all the mantel values for all mice together under
                % the learning stage field
                allMantelValuesAboveThr.(char(experimentsLabels(learningStageIndex))) = ...
                 [allMantelValuesAboveThr.(char(experimentsLabels(learningStageIndex))), values_mantel_abovethr(:).'];
                
                
                 allMantelValues.(char(experimentsLabels(learningStageIndex))) = ...
                 [allMantelValues.(char(experimentsLabels(learningStageIndex))), values_mantel_all(:).'];
                

                % # significant mantel events above pval<0.05
                values_mantel_abovesig05 = values_mantel_all(eventsTable.allEventsTable.MantelPval<0.05);
                count_values_mantel_sig05(expIndex, learningStageIndex) = length(values_mantel_abovesig05);
                allMantelValuesSig05.(char(experimentsLabels(learningStageIndex))) = ...
                 [allMantelValuesSig05.(char(experimentsLabels(learningStageIndex))), values_mantel_abovesig05(:).'];
                

                % # significant mantel events above pval<0.05
                values_mantel_abovesig01 = values_mantel_all(eventsTable.allEventsTable.MantelPval<0.01);
                count_values_mantel_sig01(expIndex, learningStageIndex) = length(values_mantel_abovesig01);
                allMantelValuesSig01.(char(experimentsLabels(learningStageIndex))) = ...
                 [allMantelValuesSig01.(char(experimentsLabels(learningStageIndex))), values_mantel_abovesig01(:).'];
 

                % mantel normalized by trial count
                count_values_mantel_sig01_normalizedByTC(expIndex, learningStageIndex) = count_values_mantel_sig01(expIndex, learningStageIndex)/trialsCount;

                % mantel percentage out of all events
                percentage_values_mantel_sig01(expIndex, learningStageIndex) = count_values_mantel_sig01(expIndex, learningStageIndex)/eventsCount;
                
                % total events across days for each animal
                totalEvents(expIndex, learningStageIndex) = eventsCount;
                totalEvents_normalizedByTC(expIndex, learningStageIndex) = eventsCount/trialsCount;

                % ROIs recruitment in each event
                curr_percentage_activeROIsInEachEvent = CalculateROIsActiveInEachEvent(eventsTable.allEventsTable);
                % save for each mouse in a cell
                allROIsActiveInEachEvent(expIndex, learningStageIndex) = {curr_percentage_activeROIsInEachEvent}; 
                % save for all this learning stage together
                allROIsActiveInEachLearningStage.(char(experimentsLabels(learningStageIndex))) = ...
                 [allROIsActiveInEachLearningStage.(char(experimentsLabels(learningStageIndex))), curr_percentage_activeROIsInEachEvent(:).'];
                
                curr_diff_activeROIsInEachHemiEachEvent = CalculateActiveROIsDifferenceInEachHemiEachEvent(eventsTable.allEventsTable);
                allPercentageSide1MinusSide2PerExp(expIndex, learningStageIndex) = {curr_diff_activeROIsInEachHemiEachEvent}; 
                allSide1MinusSide2ActiveInEachLearningStage.(char(experimentsLabels(learningStageIndex))) = ...
                 [allSide1MinusSide2ActiveInEachLearningStage.(char(experimentsLabels(learningStageIndex))), curr_diff_activeROIsInEachHemiEachEvent(:).'];
                
        
            end
        end
            
            figure(f_histograms_all);
            titleS = ['/histograms_eachAnimal_', char(experimentsLabels(learningStageIndex))];
            mysave(f_histograms_all, [folderPath, titleS]);
            close(f_histograms_all);

            figure(f_histograms_all_minusBaseline);
            titleS = ['/histograms_eachAnimal_minusBaseline_', char(experimentsLabels(learningStageIndex))];
            mysave(f_histograms_all_minusBaseline, [folderPath, titleS]);
            close(f_histograms_all_minusBaseline);

            % include in the figure legends only the animals that had a
            % directory for this learning stage
            relevantAnimalsNames = animalsNames(currExpCount==1); 

            % calculate how many animals had an experiment for the current
            % learning stage
            currAnimalsCount = sum(currExpCount);
            expAnimalsCount(learningStageIndex) = sum(currExpCount); % save how many animals were in each exp for later use

            %% FIGURES FOR AMPLITUDES - ALL
            % make new tile for next learning stage
            figure(f1_amplitudesAll);
            title(strcat("amplitudes - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean); 
            currpdfValuesY = squeeze(pdfValuesY(:, learningStageIndex, :));
            meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues, 'Color', c(learningStageIndex,:), 'LineWidth', 2); 
            
            figure(f3_amplitudesMeanSEM); nexttile; hold on;
            titleP = strcat("mean amplitudes and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);
        
            figure(f4_amplitudesMeanSEM_overlayed); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


            %% FIGURES FOR AMPLITUDES ALL - MINUS MIN
            % make new tile for next learning stage
            figure(f1_amplitudesAll_minusMin);
            title(strcat("amplitudes minusMin - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_minusMin); 
            currpdfValuesY_minusMin = squeeze(pdfValuesY_minusMin(:, learningStageIndex, :));
            meanAmplitudeValues_minusMin = mean(currpdfValuesY_minusMin, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues_minusMin, 'Color', c(learningStageIndex,:), 'LineWidth', 2); 
            
            figure(f3_amplitudesMeanSEM_minusMin); nexttile; hold on;
            titleP = strcat("mean amplitudes [minusMin] and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_minusMin, pdfValueX, meanAmplitudeValues_minusMin, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);
           
            figure(f4_amplitudesMeanSEM_overlayed_minusMin); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


            %% FIGURES FOR AMPLITUDES ALL - MINUS BASELINE
            % make new tile for next learning stage
            figure(f1_amplitudesAll_minusBaseline);
            title(strcat("amplitudes minusBaseline - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_minusBaseline); 
            currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, learningStageIndex, :));
            meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(learningStageIndex,:), 'LineWidth', 2); 
            
            figure(f3_amplitudesMeanSEM_minusBaseline); nexttile; hold on;
            titleP = strcat("mean amplitudes [minusBaseline] and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_minusBaseline, pdfValueX, meanAmplitudeValues_minusBaseline, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);
      
            figure(f4_amplitudesMeanSEM_overlayed_minusBaseline); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


            %% FIGURES FOR AMPLITUDES - LATE COMPONENT
            % make new tile for next learning stage
            figure(f1_amplitudesAll_lateComponent);
            title(strcat("late component amplitudes - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_lateComponent); 
            currpdfValuesY_latecomponent = squeeze(pdfValuesY_latecomponent(:, learningStageIndex, :));
            meanAmplitudeValues_latecomponent = mean(currpdfValuesY_latecomponent, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues_latecomponent, 'Color', c(learningStageIndex,:), 'LineWidth', 2);
            meanAmplitudeValues_latecomponent_all(learningStageIndex, :) = meanAmplitudeValues_latecomponent;
            legend(experimentsLabels);

            figure(f3_amplitudesMeanSEM_lateComponent); nexttile; hold on;
            stdAmplitudeValues_latecomponent = std(currpdfValuesY_latecomponent, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues_latecomponent, 'Color', c(learningStageIndex,:), 'LineWidth', 2); 
            up_std_latecomponent = meanAmplitudeValues_latecomponent + stdAmplitudeValues_latecomponent/sqrt(currAnimalsCount);
            down_std_latecomponent = meanAmplitudeValues_latecomponent - stdAmplitudeValues_latecomponent/sqrt(currAnimalsCount);
            colorRGB = c(learningStageIndex, :); % get rgb color
            % because the currpdfValuesY_latecomponent includes nan values
            % in the beginning, the polygon formed by the points in the
            % fill function will not be closed and the shaded area will not
            % be shaded unless we close it. here's how:
            y_fill_latecomponent = [up_std_latecomponent, fliplr(down_std_latecomponent)];
            firstNonNaNIndex = find(~isnan(y_fill_latecomponent), 1, 'first');
            x_fill_latecomponent = [pdfValueX(firstNonNaNIndex:end), fliplr(pdfValueX(firstNonNaNIndex:end)), pdfValueX(firstNonNaNIndex)];
            % Create y-values for the fill polygon, starting from the firstNonNaNIndex
            y_fill_latecomponent = [up_std_latecomponent(firstNonNaNIndex:end), fliplr(down_std_latecomponent(firstNonNaNIndex:end)), up_std_latecomponent(firstNonNaNIndex)];
            % Perform the fill operation
            fill(x_fill_latecomponent, y_fill_latecomponent, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
            % Make sure the fill is the last plotting operation before updating figure settings
            ylim([0 max(currpdfValuesY_latecomponent(:))]);
            title(strcat("late component mean amplitudes and SEM - ", experimentsLabels(learningStageIndex)));
            legend(experimentsLabels);

            figure(f4_amplitudesMeanSEM_overlayed_lateComponent); hold on;
            plot(pdfValueX, meanAmplitudeValues_latecomponent, 'Color', c(learningStageIndex,:), 'LineWidth', 2); 
            fill(x_fill_latecomponent, y_fill_latecomponent, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
            title('late component amplitudes - mean with SEM - overlayed');
            legend(experimentsLabels);
            
            %% FIGURES FOR ABOVE THRESHOLD AMPLITUDE
            % make new tile for next learning stage
            figure(f1_amplitudesAll_aboveThr);
            title(strcat("above threshold amplitudes - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_aboveThr); 
            currpdfValuesY_aboveThr = squeeze(pdfValuesY_aboveThr(:, learningStageIndex, :));
            meanAmplitudeValues_aboveThr = mean(currpdfValuesY_aboveThr, 1, 'omitnan');
            plot(pdfValuesX_aboveThr, meanAmplitudeValues_aboveThr, 'Color', c(learningStageIndex,:), 'LineWidth', 2);
            meanAmplitudeValues_aboveThr_all(learningStageIndex, :) = meanAmplitudeValues_aboveThr;
            legend(experimentsLabels);
            title('amplitudes above threshold amplitude');

            figure(f3_amplitudesMeanSEM_aboveThr); nexttile; hold on;
            titleP = strcat("above threshold amplitude mean amplitudes and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_aboveThr, pdfValuesX_aboveThr, meanAmplitudeValues_aboveThr, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);

            figure(f4_amplitudesMeanSEM_overlayed_aboveThr); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


            %% FIGURES FOR ABOVE THRESHOLD AMPLITUDE - MINUS BASELINE
            % make new tile for next learning stage
            figure(f1_amplitudesAll_aboveThr_minusBaseline);
            title(strcat("above threshold amplitudes minusBaseline - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_aboveThr_minusBaseline); 
            currpdfValuesY_aboveThr_minusBaseline = squeeze(pdfValuesY_aboveThr_minusBaseline(:, learningStageIndex, :));
            meanAmplitudeValues_aboveThr_minusBaseline = mean(currpdfValuesY_aboveThr_minusBaseline, 1, 'omitnan');
            plot(pdfValuesX_aboveThr_minusBaseline, meanAmplitudeValues_aboveThr_minusBaseline, 'Color', c(learningStageIndex,:), 'LineWidth', 2);
            meanAmplitudeValues_aboveThr_all_minusBaseline(learningStageIndex, :) = meanAmplitudeValues_aboveThr_minusBaseline;
            legend(experimentsLabels);
            title('amplitudes above threshold amplitude');

            figure(f3_amplitudesMeanSEM_aboveThr_minusBaseline); nexttile; hold on;
            titleP = strcat("above threshold amplitude mean amplitudes and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_aboveThr_minusBaseline, pdfValuesX_aboveThr_minusBaseline, meanAmplitudeValues_aboveThr_minusBaseline, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);

            figure(f4_amplitudesMeanSEM_overlayed_aboveThr_minusBaseline); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);

            
            %% figures for amplitudes without cluster1
            figure(f1_amplitudesAll_withoutCluster1);
            title(strcat("amplitudes without cluster1 - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);

            figure (f2_amplitudesMean_withoutCluster1); 
            currpdfValuesY_withoutCluster1 = squeeze(pdfValuesY_withoutCluster1(:, learningStageIndex, :));
            meanAmplitudeValues_withoutCluster1 = mean(currpdfValuesY_withoutCluster1, 1, 'omitnan');
            plot(pdfValueX, meanAmplitudeValues_withoutCluster1, 'Color', c(learningStageIndex,:), 'LineWidth', 2);
            meanAmplitudeValues_withoutCluster1_all(learningStageIndex, :) = meanAmplitudeValues_withoutCluster1;
            legend(experimentsLabels);
            
            figure(f3_amplitudesMeanSEM_withoutCluster1); nexttile; hold on;
            titleP = strcat("mean amplitudes and SEM without cluster 1 - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_withoutCluster1, pdfValueX, meanAmplitudeValues_withoutCluster1, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);

            figure(f4_amplitudesMeanSEM_overlayed_withoutCluster1); hold on;
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


            %% FIGURES FOR MANTEL
            figure(f1_mantelAll);
            title(strcat("mantel - ", experimentsLabels(learningStageIndex)));
            legend(relevantAnimalsNames,'FontSize', 20);
            xlim([0 1]);
            
            figure(f2_mantelMean);
            currpdfValuesY_mantel = squeeze(pdfValuesY_mantel(:, learningStageIndex, :));
            meanValues_mantel = mean(currpdfValuesY_mantel, 1, 'omitnan');
            plot(pdfValueX_mantel, meanValues_mantel, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
            xlim([0 1]);
            legend(experimentsLabels);

            figure (f3_mantelMeanSEM); nexttile; hold on;
            titleP = strcat("mean amplitudes and SEM - ", experimentsLabels(learningStageIndex));
            plotMeanWithSEM(currpdfValuesY_mantel, pdfValueX_mantel, meanValues_mantel, ...
                c(learningStageIndex,:), currAnimalsCount, titleP, experimentsLabels);
    
            figure (f4_mantelMeanSEM_overlayed); hold on; 
            plotMeanWithSEM(currpdfValuesY, pdfValueX, meanAmplitudeValues, c(learningStageIndex,:), ...
                currAnimalsCount, titleP, experimentsLabels);


    end


    figure(f2_amplitudesMean);
    title('mean amplitude across all animals');
    legend(experimentsLabels);

    figure(f2_amplitudesMean_minusMin);
    title('mean amplitude across all animals minus min value');
    legend(experimentsLabels);

    figure(f2_amplitudesMean_minusBaseline);
    title('mean amplitude across all animals minus baseline value');
    legend(experimentsLabels);


    figure(f2_amplitudesMean_lateComponent);
    title('mean late component amplitude across all animals');
    legend(experimentsLabels);

    figure(f2_mantelMean);
    title('mean mantel across all animals');
    legend(experimentsLabels);

    mysave(f1_amplitudesAll, [folderPath, '/amplitudes_eachAnimal']);
    mysave(f2_amplitudesMean, [folderPath, '/amplitudes_meanAll']);
    mysave(f3_amplitudesMeanSEM, [folderPath, '/amplitudes_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed, [folderPath, '/amplitudes_meanAllSEM_overlayed']);
    close(f1_amplitudesAll); close(f2_amplitudesMean); close(f3_amplitudesMeanSEM),close(f4_amplitudesMeanSEM_overlayed);
    
    mysave(f1_amplitudesAll_lateComponent, [folderPath, '/amplitudes_lateComponent_eachAnimal']);
    mysave(f2_amplitudesMean_lateComponent, [folderPath, '/amplitudes_lateComponent_meanAll']);
    mysave(f3_amplitudesMeanSEM_lateComponent, [folderPath, '/amplitudes_lateComponent_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_lateComponent, [folderPath, '/amplitudes_lateComponent_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_lateComponent); close(f2_amplitudesMean_lateComponent); close(f3_amplitudesMeanSEM_lateComponent); close(f4_amplitudesMeanSEM_overlayed_lateComponent);

    mysave(f1_amplitudesAll_minusBaseline, [folderPath, '/amplitudes_minusBaseline_eachAnimal']);
    mysave(f2_amplitudesMean_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAll']);
    mysave(f3_amplitudesMeanSEM_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_minusBaseline); close(f2_amplitudesMean_minusBaseline); close(f3_amplitudesMeanSEM_minusBaseline); close(f4_amplitudesMeanSEM_overlayed_minusBaseline);
    
    mysave(f1_amplitudesAll_minusMin, [folderPath, '/amplitudes_minusMin_eachAnimal']);
    mysave(f2_amplitudesMean_minusMin, [folderPath, '/amplitudes_minusMin_meanAll']);
    mysave(f3_amplitudesMeanSEM_minusMin, [folderPath, '/amplitudes_minusMin_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_minusMin, [folderPath, '/amplitudes_minusMin_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_minusMin); close(f2_amplitudesMean_minusMin); close(f3_amplitudesMeanSEM_minusMin); close(f4_amplitudesMeanSEM_overlayed_minusMin);
   
    mysave(f1_amplitudesAll_aboveThr, [folderPath, '/amplitudes_aboveThr_eachAnimal']);
    mysave(f2_amplitudesMean_aboveThr, [folderPath, '/amplitudes_aboveThr_meanAll']);
    mysave(f3_amplitudesMeanSEM_aboveThr, [folderPath, '/amplitudes_aboveThr_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_aboveThr, [folderPath, '/amplitudes_aboveThr_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_aboveThr); close(f2_amplitudesMean_aboveThr); close(f3_amplitudesMeanSEM_aboveThr); close(f4_amplitudesMeanSEM_overlayed_aboveThr);

    mysave(f1_amplitudesAll_aboveThr_minusBaseline, [folderPath, '/amplitudes_aboveThr_minusBaseline_eachAnimal']);
    mysave(f2_amplitudesMean_aboveThr_minusBaseline, [folderPath, '/amplitudes_aboveThr_minusBaseline_meanAll']);
    mysave(f3_amplitudesMeanSEM_aboveThr_minusBaseline, [folderPath, '/amplitudes_aboveThr_minusBaseline_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_aboveThr_minusBaseline, [folderPath, '/amplitudes_aboveThr_minusBaseline_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_aboveThr_minusBaseline); close(f2_amplitudesMean_aboveThr_minusBaseline); close(f3_amplitudesMeanSEM_aboveThr_minusBaseline); close(f4_amplitudesMeanSEM_overlayed_aboveThr_minusBaseline);

    mysave(f1_amplitudesAll_withoutCluster1, [folderPath, '/amplitudes_withoutCluster1_eachAnimal']);
    mysave(f2_amplitudesMean_withoutCluster1, [folderPath, '/amplitudes_withoutCluster1_meanAll']);
    mysave(f3_amplitudesMeanSEM_withoutCluster1, [folderPath, '/amplitudes_withoutCluster1_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_withoutCluster1, [folderPath, '/amplitudes_withoutCluster1_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_withoutCluster1); close(f2_amplitudesMean_withoutCluster1); close(f3_amplitudesMeanSEM_withoutCluster1); close(f4_amplitudesMeanSEM_overlayed_withoutCluster1);


    mysave(f1_mantelAll, [folderPath, '/mantel_eachAnimal']);
    mysave(f2_mantelMean, [folderPath, '/mantel_meanAll']);
    mysave(f3_mantelMeanSEM, [folderPath, '/mantel_meanAllSEM']);
    mysave(f4_mantelMeanSEM_overlayed, [folderPath, '/mantel_meanAllSEM_overlayed']);
    close(f1_mantelAll); close(f2_mantelMean); close(f3_mantelMeanSEM); close(f4_mantelMeanSEM_overlayed);

    save(fullfile(folderPath, 'workspace.mat'));
    
% data_figure1HistogramsCompare = [1 3 ; 2 3 ; 4 3 ; 5 3 ; 5 2] % which fields to compare in histogram figure 
%     data_figure1AmpsAndMantelCompare = [1:5]; % which fields to compare in box plots in amplitudes and mantel figures
  
    %% FIGURE 1
    numFields = size(experimentsLabels, 2);
    p_values_matrix = [];
    figureWidth = 2500;
    f_shufflingAll = figure;
    

    f1_histograms = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    
    order = unique(data_figure1HistogramsCompare); % which learning stages to plot histogram for
    tileCount = 0;
    figure(f1_histograms);
    % histograms all
    for histogramIndex = 1:length(order)
        nexttile; hold on; tileCount = tileCount + 1;
        getfield = experimentsLabels(order(histogramIndex)); 
        currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.05);
        currHistogram.FaceColor = c(order(histogramIndex), :);
        alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
        currHistogram.FaceAlpha = alphaValue; % Set the opacity
        legend(experimentsLabels(order(histogramIndex)));
        title(experimentsLabels(order(histogramIndex)));
        ylim([0 max(currHistogram.Values)*1.02]);
        xlim([0 3]);
        xlabel("df/f");
        ylabel("probability");
    end

    % histograms comparisons
    for compareIndex = 1:size(data_figure1HistogramsCompare, 1)
        nexttile(tileCount + 1); hold on;
        nexttile(tileCount + 2); hold on;
        max_zoomOut = [];
        max_zoomIn = [];
        currCompare = data_figure1HistogramsCompare(compareIndex, :);
        for currCompareIndex = 1:length(currCompare)
            % zoom out overlay
            nexttile(tileCount + 1); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.05);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            max_zoomOut(currCompareIndex) = max(currHistogram.Values);
            xlim([0 3]);
            xlabel("df/f");
            ylabel("probability");

            % zoom in overlay
            nexttile(tileCount + 2); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.05);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            legend(experimentsLabels(currCompare(currCompareIndex)));
            title(experimentsLabels(currCompare(currCompareIndex)));
            [counts, edges] = histcounts(allAmplitudeValues_minusBaseline.(char(getfield)), 'BinWidth', 0.05);
            % find the bin index that includes our ampThr so we can find
            % the max value for the y-axis in this section only
            binThrIndex = find(edges > ampThr_minusBaseline); binThrIndex = binThrIndex(1);
            max_zoomIn(currCompareIndex) = max(currHistogram.Values(binThrIndex:end));
            xlim([ampThr_minusBaseline 2.2]);
            xlabel("df/f");
            ylabel("probability");

        end
        
        nexttile(tileCount + 1); hold on; 
        ylim([0 max(max_zoomOut)*1.02]); legend(experimentsLabels(currCompare)); title(experimentsLabels(currCompare));
        nexttile(tileCount + 2); hold on; 
        ylim([0 max(max_zoomIn)*1.02]); legend(experimentsLabels(currCompare)); title(experimentsLabels(currCompare), "zoom in");

        tileCount = tileCount + 2;
    end

    nexttile; hold on;
    coloredBoxTile(AUC_aboveThr_histogram_minusBaseline(:, order), c(order, :), experimentsLabels(order), "AUC of histogram above threshold amplitude");
    
    nexttile; hold on;
    coloredBoxTile_withLines(AUC_aboveThr_histogram_minusBaseline(:, order), c(order, :), experimentsLabels(order), "AUC of histogram above threshold amplitude");
    
    mysave(f1_histograms, [folderPath, '/f1_histograms']);

    figure(f_shufflingAll);
    p_values_matrix.AUC_aboveThr_histogram_minusBaseline_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.AUCAmpThrShuffle(i, j) = NaN;
            else
                titleF = ['AUC histogram > thr amplitude - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.AUC_aboveThr_histogram_minusBaseline_shuffle(i, j) = amplitudePermTestingWithFig(AUC_aboveThr_histogram_minusBaseline(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    
    mysave(f_shufflingAll, [folderPath, '/f1_histograms_shuffling']); close(f_shufflingAll);

    %% next figure, PDF and comparisons
    f1_pdf = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    tileCount = 0; areasMean = zeros(1, length(order));
    % pdf values
    for learningStageIndex = 1:length(experimentsLabels(1, [order]))
        nexttile(tileCount+1); hold on;
        currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), :));
        meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
        plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
        maxMean(learningStageIndex) = max(meanAmplitudeValues_minusBaseline);

        nexttile(tileCount+2); hold on;
        titleP = 'amplitudes minus baseline throughout the learning stages';
        plotMeanWithSEM(currpdfValuesY_minusBaseline, pdfValueX, meanAmplitudeValues_minusBaseline, ...
            c(order(learningStageIndex),:), expAnimalsCount(learningStageIndex), titleP, []);
        maxMeanSEM(learningStageIndex) = max(currpdfValuesY_minusBaseline(:));

        nexttile(tileCount+3); hold on;
        % only draw the above amp threshold
        currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), indxAmpThr_minusBaseline:end));
        meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
        plot(pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
        maxMeanThrAmp(learningStageIndex) = max(meanAmplitudeValues_minusBaseline(indxAmpThr_minusBaseline:end));

        nexttile(tileCount+4); hold on;
        currMean = meanAmplitudeValues_aboveThr_all_minusBaseline(learningStageIndex, :);
        areasMean(learningStageIndex) = trapz(pdfValueX(indxAmpThr_minusBaseline:end), currMean);
        color = c(order(learningStageIndex), :);
        bar(learningStageIndex, areasMean(learningStageIndex), 'FaceColor', color, 'EdgeColor', 'none');

        nexttile(tileCount+5); hold on;
        titleP = 'amplitudes > ampThr minus baseline throughout the learning stages';
        plotMeanWithSEM(currpdfValuesY_minusBaseline, pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, ...
            c(order(learningStageIndex),:), expAnimalsCount(learningStageIndex), titleP, []);
        maxMeanSEMThrAmp(learningStageIndex) = max(currpdfValuesY_minusBaseline(indxAmpThr_minusBaseline:end));

    end
    figure(f1_pdf);
    nexttile(tileCount+1); legend(experimentsLabels(order));
    title('amplitudes minus baseline throughout the learning stages');
    xlabel("df/f"); ylabel("kernel probability density function");
    nexttile(tileCount+2); legend(experimentsLabels(order)); 
    title('amplitudes minus baseline throughout the learning stages'); 
    xlabel("df/f"); ylabel("kernel probability density function");
    nexttile(tileCount+3); legend(experimentsLabels(order)); 
    title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
    xlim([ampThr_minusBaseline 3]); xlabel("df/f"); ylabel("kernel probability density function");
    nexttile(tileCount+4);
    xticks(1:length(areasMean));
    xticklabels(experimentsLabels(order));  
    ylim([0 max(areasMean)*1.05]);
    title("AUC of amplitude > thr amplitude, mean of all mice");
    nexttile(tileCount+5); legend(experimentsLabels(order)); title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
    xlim([ampThr_minusBaseline 3]); xlabel("df/f"); ylabel("kernel probability density function");
    ylim([0 1.2]);
    
    tileCount = tileCount + 5;
    currentColors = c(order, :);
    currExpLabels = experimentsLabels(order);

    titleP = 'AUC of above threshold amplitudes minusBaseline';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(AUC_aboveThr_minusBaseline(:, order), currentColors, currExpLabels, titleP);

    titleP = '# events with amp > threshold amplitudes [minusBaseline] per trial';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, order), currentColors, currExpLabels, titleP);
    
    titleP = '% events with amp > threshold amplitudes [minusBaseline] of all events per exp';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(percentage_values_amplitude_abovethramp_minusBaseline(:, order), currentColors, currExpLabels, titleP);

    titleP = '# events per trial';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(totalEvents_normalizedByTC(:, order), currentColors, currExpLabels, titleP);

    mysave(f1_pdf, [folderPath, '/f1_PDFs']);
    close(f1_pdf);

    f_shufflingAll = figure;
    p_values_matrix.AUC_aboveThr_minusBaseline_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.AUC_aboveThr_minusBaseline_shuffle(i, j) = NaN;
            else
                titleF = ['AUC PDF > thr amplitude - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.AUC_aboveThr_minusBaseline_shuffle(i, j) = amplitudePermTestingWithFig(AUC_aboveThr_minusBaseline(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_AUC']);
    close(f_shufflingAll);

    f_shufflingAll = figure;
    p_values_matrix.count_values_amplitude_abovethramp_minusBaseline_normalizedByTC_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.count_values_amplitude_abovethramp_minusBaseline_normalizedByTC_shuffle(i, j) = NaN;
            else
                titleF = ['# events amplitude > thr amplitude - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j)), ' per trial'];
                p_values_matrix.count_values_amplitude_abovethramp_minusBaseline_normalizedByTC_shuffle(i, j) = ...
                    amplitudePermTestingWithFig(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_countAmplitudesAboveThr']);
    close(f_shufflingAll);

    f_shufflingAll = figure;
    p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline_shuffle(i, j) = NaN;
            else
                titleF = ['% events amplitude > thr amplitude - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline_shuffle(i, j) = ...
                    amplitudePermTestingWithFig(percentage_values_amplitude_abovethramp_minusBaseline(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_percentageAmplitudesAboveThr']);
    close(f_shufflingAll);

    f_shufflingAll = figure;
    p_values_matrix.totalEvents_normalizedByTC_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j)
                p_values_matrix.totalEvents_normalizedByTC_shuffle(i, j) = NaN;
            else
                titleF = ['# events per trial - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.totalEvents_normalizedByTC_shuffle(i, j) = ...
                    amplitudePermTestingWithFig(totalEvents_normalizedByTC(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_totalEvents']);
    close(f_shufflingAll);

    %% next figure, MANTEL and comparisons
    
    f1_histograms_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    order = unique(data_figure1HistogramsCompare); % which learning stages to plot histogram for
    tileCount = 0;
    figure(f1_histograms_mantel);
    % histograms all
    for histogramIndex = 1:length(order)
        nexttile; hold on; tileCount = tileCount + 1;
        getfield = experimentsLabels(order(histogramIndex)); 
        currHistogram = histogram(allMantelValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.02);
        currHistogram.FaceColor = c(order(histogramIndex), :);
        alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
        currHistogram.FaceAlpha = alphaValue; % Set the opacity
        legend(experimentsLabels(order(histogramIndex)));
        title(experimentsLabels(order(histogramIndex)));
        ylim([0 max(currHistogram.Values)*1.1]);
        xlim([0 1]); xlabel("mantel"); ylabel("probability");
    end

    % histograms mantel comparisons
    for compareIndex = 1:size(data_figure1HistogramsCompare, 1)
        nexttile(tileCount + 1); hold on;
        nexttile(tileCount + 2); hold on;
        max_zoomOut = [];
        max_zoomIn = [];
        currCompare = data_figure1HistogramsCompare(compareIndex, :);
        for currCompareIndex = 1:length(currCompare)
            % zoom out overlay
            nexttile(tileCount + 1); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allMantelValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.02);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            max_zoomOut(currCompareIndex) = max(currHistogram.Values);
            xlim([0 1]);
            xlabel('mantel');
            ylabel('probability');

            % zoom in overlay
            nexttile(tileCount + 2); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allMantelValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.02);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            legend(experimentsLabels(currCompare(currCompareIndex)));
            title(experimentsLabels(currCompare(currCompareIndex)));
            [counts, edges] = histcounts(allMantelValues.(char(getfield)), 'BinWidth', 0.02);
            % find the bin index that includes our ampThr so we can find
            % the max value for the y-axis in this section only
            binThrIndex = find(edges > mantelThr); binThrIndex = binThrIndex(1);
            max_zoomIn(currCompareIndex) = max(currHistogram.Values(binThrIndex:end));
            xlim([mantelThr 1]);
            xlabel('mantel');
            ylabel('probability');

        end
        
        nexttile(tileCount + 1); hold on; 
        ylim([0 max(max_zoomOut)*1.1]); legend(experimentsLabels(currCompare)); title(experimentsLabels(currCompare));
        nexttile(tileCount + 2); hold on; 
        ylim([0 max(max_zoomIn)*1.1]); legend(experimentsLabels(currCompare)); title(experimentsLabels(currCompare), "zoom in");

        tileCount = tileCount + 2;
    end

    mysave(f1_histograms_mantel, [folderPath, '/f1_histograms_mantel']);
    close(f1_histograms_mantel);

    f1_pdf_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    tileCount = 0; areasMean = zeros(1, length(order));
    % pdf values
    for learningStageIndex = 1:length(experimentsLabels(1, [order]))
        nexttile(tileCount+1); hold on;
        currpdfValuesY = squeeze(pdfValuesY_mantel(:, order(learningStageIndex), :));
        meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
        plot(pdfValueX_mantel, meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
        maxMean(learningStageIndex) = max(meanAmplitudeValues);

        nexttile(tileCount+2); hold on;
        titleP = 'mantel across learning stages';
        plotMeanWithSEM(currpdfValuesY, pdfValueX_mantel, meanAmplitudeValues, ...
            c(order(learningStageIndex),:), expAnimalsCount(learningStageIndex), titleP, []);
        maxMeanSEM(learningStageIndex) = max(currpdfValuesY(:));

    end
    nexttile(tileCount+1); legend(experimentsLabels(order));
    title('mantel throughout the learning stages');
    xlabel("mantel"); ylabel("kernel probability density function");
%     ylim([0 max(maxMean)*1.02]);
    nexttile(tileCount+2); legend(experimentsLabels(order)); 
    title('mantel throughout the learning stages'); 
    xlabel("mantel"); ylabel("kernel probability density function");
%     ylim([0 max(maxMeanSEM)*1.02]);
    tileCount = tileCount + 2;
    
    titleP = '# mantel sig pval<0.01 per trial';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(count_values_mantel_sig01_normalizedByTC(:, order), currentColors, currExpLabels, titleP);

    titleP = '% mantel sig pval<0.01';
    nexttile; hold on; tileCount = tileCount + 1;
    coloredBoxTile(percentage_values_mantel_sig01(:, order), currentColors, currExpLabels, titleP);

    mysave(f1_pdf_mantel, [folderPath, '/f1_pdfs_mantel']);
    close(f1_pdf_mantel);

    f_shufflingAll = figure;
    p_values_matrix.count_values_mantel_sig01_normalizedByTC_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.count_values_mantel_sig01_normalizedByTC_shuffle(i, j) = NaN;
            else
                titleF = ['# mantel sig pval<0.01 per trial - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.count_values_mantel_sig01_normalizedByTC_shuffle(i, j) = ...
                    amplitudePermTestingWithFig(count_values_mantel_sig01_normalizedByTC(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_countSigMantel']);
    close(f_shufflingAll);

    f_shufflingAll = figure;
    p_values_matrix.percentage_values_mantel_sig01_shuffle =  nan(numFields, numFields);
    for i = 1:length(order)
        for j=1:length(order)
            % don't compare when:
            % 1. i == j: same field
            % 2. j == 3: CNO is lower than all, so doesn't make sense to
            % check if it is higher than all
            % 3. j==4 && i==5: no need to see if middle > expert
            % 4. (j==2 && i>3) 1st > mid or expert = no need
            % 5. (j==1 && i ~= 3) : only check if baseline>CNO
            if (i==j || j==3 || (j==4&&i==5) || (j==2 && i>3) || (j==1 && i ~= 3))
                p_values_matrix.percentage_values_mantel_sig01_shuffle(i, j) = NaN;
            else
                titleF = ['# events per trial - ', experimentsLabels(order(i)), ' vs ', experimentsLabels(order(j))];
                p_values_matrix.percentage_values_mantel_sig01_shuffle(i, j) = ...
                    amplitudePermTestingWithFig(percentage_values_mantel_sig01(:, [i j]), f_shufflingAll, titleF);
            end
        end
    end
    mysave(f_shufflingAll, [folderPath, '/shuffle1_PDFs_totalEvents']);
    close(f_shufflingAll);


    % AUC_aboveThr_histogram_minusBaseline
    p_values_matrix.AUC_aboveThr_histogram_minusBaseline = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.AUC_aboveThr_histogram_minusBaseline(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr_histogram_minusBaseline(:, i), AUC_aboveThr_histogram_minusBaseline(:, j));
                p_values_matrix.AUC_aboveThr_histogram_minusBaseline(i, j) = p_ttest;
            end
        end
    end

    % AUC_aboveThr_minusBaseline
    p_values_matrix.AUC_aboveThr_minusBaseline = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.AUC_aboveThr_minusBaseline(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr_minusBaseline(:, i), AUC_aboveThr_minusBaseline(:, j));
                p_values_matrix.AUC_aboveThr_minusBaseline(i, j) = p_ttest;
            end
        end
    end

    % count_values_amplitude_abovethramp_minusBaseline_normalizedByTC
    p_values_matrix.AUC_aboveThr_minusBaseline = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, i), ...
                    count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, j));
                p_values_matrix.count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(i, j) = p_ttest;
            end
        end
    end

    % percentage_values_amplitude_abovethramp_minusBaseline
    p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(percentage_values_amplitude_abovethramp_minusBaseline(:, i), ...
                    percentage_values_amplitude_abovethramp_minusBaseline(:, j));
                p_values_matrix.percentage_values_amplitude_abovethramp_minusBaseline(i, j) = p_ttest;
            end
        end
    end
    
    % totalEvents_normalizedByTC
    p_values_matrix.totalEvents_normalizedByTC = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.totalEvents_normalizedByTC(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(totalEvents_normalizedByTC(:, i), ...
                    totalEvents_normalizedByTC(:, j));
                p_values_matrix.totalEvents_normalizedByTC(i, j) = p_ttest;
            end
        end
    end
    
    % count_values_mantel_sig01_normalizedByTC
    p_values_matrix.count_values_mantel_sig01_normalizedByTC = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.count_values_mantel_sig01_normalizedByTC(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(count_values_mantel_sig01_normalizedByTC(:, i), ...
                    count_values_mantel_sig01_normalizedByTC(:, j));
                p_values_matrix.count_values_mantel_sig01_normalizedByTC(i, j) = p_ttest;
            end
        end
    end

    % count_values_mantel_sig01_normalizedByTC
    p_values_matrix.percentage_values_mantel_sig01 = nan(numFields, numFields);
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix.percentage_values_mantel_sig01(i, j) = NaN;
            else
                % Perform the t-test for different fields
                [h_ttest, p_ttest, ~, stats_ttest] = ttest(percentage_values_mantel_sig01(:, i), ...
                    percentage_values_mantel_sig01(:, j));
                p_values_matrix.percentage_values_mantel_sig01(i, j) = p_ttest;
            end
        end
    end
    
    % save all variables so far
    save(fullfile(folderPath, 'workspace.mat'));    

    f1_histograms_roiRecruitment = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    binwidthH = 0.025;
    tileCount = 0;
    figure(f1_histograms_roiRecruitment);
    % histograms all
    for histogramIndex = 1:length(order)
        nexttile; hold on; tileCount = tileCount + 1;
        getfield = experimentsLabels(order(histogramIndex)); 
        currHistogram = histogram(allROIsActiveInEachLearningStage.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', binwidthH);
        currHistogram.FaceColor = c(order(histogramIndex), :);
        alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
        currHistogram.FaceAlpha = alphaValue; % Set the opacity
        legend(experimentsLabels(order(histogramIndex)));
        title(experimentsLabels(order(histogramIndex)));
        ylim([0 max(currHistogram.Values)*1.02]);
        xlim([0 1]);
        xlabel("% rois active in events");
        ylabel("probability");
    end

    % histograms comparisons
    for compareIndex = 1:size(data_figure1HistogramsCompare, 1)
        nexttile(tileCount + 1); hold on;
        nexttile(tileCount + 2); hold on;
        max_zoomOut = [];
        max_zoomIn = [];
        currCompare = data_figure1HistogramsCompare(compareIndex, :);
        for currCompareIndex = 1:length(currCompare)
            % zoom out overlay
            nexttile(tileCount + 1); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allROIsActiveInEachLearningStage.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', binwidthH);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            max_zoomOut(currCompareIndex) = max(currHistogram.Values);
            xlim([0 1]);
            xlabel("% rois active in events");
            ylabel("probability");

%             zoom in overlay
            nexttile(tileCount + 2); hold on; 
            getfield = experimentsLabels(currCompare(currCompareIndex));
            currHistogram = histogram(allROIsActiveInEachLearningStage.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', binwidthH);
            currHistogram.FaceColor = c(currCompare(currCompareIndex), :);
            alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
            currHistogram.FaceAlpha = alphaValue; % Set the opacity
            legend(experimentsLabels(currCompare(currCompareIndex)));
            title(experimentsLabels(currCompare(currCompareIndex)));
            [counts, edges] = histcounts(allROIsActiveInEachLearningStage.(char(getfield)), 'BinWidth', binwidthH);
            % find the bin index that includes our ampThr so we can find
            % the max value for the y-axis in this section only
            xlim([0.5 1]); xlabel("% rois active in events");
            ylim([0 0.15]); ylabel("probability");
            title("% rois active in events, above 50% recruitment")
        
        end

        tileCount = tileCount + 2;

    end

    % to get this figure
    % 1. get for each mouse for each experiment for each event the
    % percentage of rois that were active in this event
    % 2. average for each mouse for each experiment for all the events the
    % percentage total
    % 3. from 1+2 we get a expCountXlearningStagesCount matrix were each
    % cell will be the average recruitment of ROIs for the events in the
    % specific experiment
    % then we do box plot that takes each learning stage and compares the
    % recruitment across al mice in each learning stage
    avgROIsActivePerExp = zeros(expCount, length(order));
    for learningStageIndex = 1:length(order)
        for expIndex = 1:expCount
            currPercentages = cell2mat(allROIsActiveInEachEvent(expIndex, order(learningStageIndex)));
            avgROIsActivePerExp(expIndex, learningStageIndex) = mean(currPercentages);     
        end
    end
    nexttile; hold on; tileCount = tileCount + 1; titleP = "average rois active in each event";
    coloredBoxTile(avgROIsActivePerExp(:, :), currentColors, currExpLabels, titleP);
    
    mysave(f1_histograms_roiRecruitment, [folderPath, '/f1_histograms_ROIsrecruitment']);
    close(f1_histograms_roiRecruitment);

    close all;
    % save all variables so far
    save(fullfile(folderPath, 'workspace.mat'));

    %% CONTINUE FROM HERE
    figure; hold on;
    avgdiffPerExp = nan(expCount, learningStagesCount);
    avgdiffPerExp_BelowAmpThr = nan(expCount, learningStagesCount);
    avgdiffPerExp_BelowAmpThr_Above50Perc = nan(expCount, learningStagesCount);
    for learningStageIndex = 1:learningStagesCount
        for expIndex = 1:expCount
            currPercentages = cell2mat(allPercentageSide1MinusSide2PerExp(expIndex, learningStageIndex));
            if sum(currPercentages(:))>0
                avgdiffPerExp(expIndex, learningStageIndex) = mean(currPercentages);   
                currAmplitudes = cell2mat(allAmplitudeValuesPerExp_minusBaseline(expIndex, learningStageIndex));
                indexeBelowAmpThr = find(currAmplitudes<ampThr_minusBaseline);
                currPercentagesBelowAmpThr = currPercentages(indexeBelowAmpThr);
                avgdiffPerExp_BelowAmpThr(expIndex, learningStageIndex) = mean(currPercentagesBelowAmpThr);
                indexeAbove50BelowThr = find(currPercentagesBelowAmpThr>0.5);
                currPercentagesBelowAmpThrAbove50 = currPercentagesBelowAmpThr(indexeAbove50BelowThr);
                avgdiffPerExp_BelowAmpThr_Above50Perc(expIndex, learningStageIndex) = mean(currPercentagesBelowAmpThrAbove50);
            end
        end
    end
    titleP = "|side 1 activation percentage - side 2 activation percentage|";
    coloredBoxTile(avgdiffPerExp(:, :), currentColors, currExpLabels, titleP);
    figure; hold on;
    titleP = "|side 1 activation percentage - side 2 activation percentage| - only small events";
    coloredBoxTile(avgdiffPerExp_BelowAmpThr(:, :), currentColors, currExpLabels, titleP);
    figure; hold on;
    titleP = "|side 1 activation percentage - side 2 activation percentage| \newline - only small events, above 50% difference";
    coloredBoxTile(avgdiffPerExp_BelowAmpThr_Above50Perc(:, :), currentColors, currExpLabels, titleP);

    
%     mysave(f1_histograms_roiRecruitment, [folderPath, '/f1_histograms_ROIsrecruitment']);
%     close(f1_histograms_roiRecruitment);

    f1_percentagesDFF_each = figure; hold on;
    f2_percentagesDFFSmallEvents_each = figure; hold on;
    f3_percentagesDFF_all_overlay = figure; hold on;
    f4_percentagesDFFSmallEvents_tiled = figure; hold on;
    for learningStageIndex = 1:learningStagesCount
        figure(f1_percentagesDFF_each); 
        nexttile; hold on;
        figure(f2_percentagesDFFSmallEvents_each); nexttile; hold on;
        relevantAnimals = zeros(1, expCount);
        for expIndex = 1:expCount
            currAmpValues_minusBaseline = allAmplitudeValuesPerExp_minusBaseline{expIndex, learningStageIndex}';
            currSide1MinusSide2 = allPercentageSide1MinusSide2PerExp{expIndex, learningStageIndex}; 
            if sum(currAmpValues_minusBaseline(:))~=0
                relevantAnimals(expIndex) = 1; % if this mouse has an experiment for this date (for later use for the legend)
                figure(f1_percentagesDFF_each);
                scatter(currSide1MinusSide2, currAmpValues_minusBaseline, ...
                    20, c(expIndex, :), 'filled');                
                figure(f2_percentagesDFFSmallEvents_each);
                scatter(currSide1MinusSide2, currAmpValues_minusBaseline, ...
                    20, c(expIndex, :), 'filled');
                figure(f3_percentagesDFF_all_overlay); hold on;
                scatter(currSide1MinusSide2, currAmpValues_minusBaseline, ...
                    40, c(learningStageIndex, :), 'filled');
                
                % what happens with small events? below thr_amp
                indexesBelowThrAmp = find(currAmpValues_minusBaseline<ampThr_minusBaseline);

                currAmpBelowThr = currAmpValues_minusBaseline(indexesBelowThrAmp);
                allAmplitudesBelowThrAmp.(char(experimentsLabels(learningStageIndex))) = ...
                 [allAmplitudesBelowThrAmp.(char(experimentsLabels(learningStageIndex))), currAmpBelowThr(:).'];
               
                currPercAmpBelowThr = currSide1MinusSide2(indexesBelowThrAmp);
                allPercentagesSide1Side2BelowThrAmp.(char(experimentsLabels(learningStageIndex))) = ...
                 [allPercentagesSide1Side2BelowThrAmp.(char(experimentsLabels(learningStageIndex))), currPercAmpBelowThr(:).'];
                              
            end
        end

        figure(f1_percentagesDFF_each);
        xlabel("side1-side2 percentage"); ylabel("df/f");
        legend(animalsNames(relevantAnimals==1));
        title(experimentsLabels(learningStageIndex));
        figure(f2_percentagesDFFSmallEvents_each);
        xlabel("side1-side2 percentage"); ylabel("df/f");
        ylim([0 ampThr_minusBaseline]);
        legend(animalsNames(relevantAnimals==1));
        title(experimentsLabels(learningStageIndex));
        figure(f4_percentagesDFFSmallEvents_tiled); nexttile; hold on;
        x_percentage = allPercentagesSide1Side2BelowThrAmp.(char(experimentsLabels(learningStageIndex)));
        y_df = allAmplitudesBelowThrAmp.(char(experimentsLabels(learningStageIndex)));
        scatter(x_percentage, y_df, 40, c(learningStageIndex, :), 'filled');
        ylabel("df/f"); xlabel("side1 percentage - side2 percentage"); xlim([0 1]);
        
    end
    
    figure(f3_percentagesDFF_all_overlay);
    xlabel("side1-side2 percentage"); ylabel("df/f");
%     ylim([0 ampThr_minusBaseline]); xlim([0.5 1]);
    legend(experimentsLabels);



    %% late component figures
    
    f_barsAUC_LateComponent = figure;
    areasMean = zeros(1, learningStagesCount);

    f_boxplotAUC_LateComponent = figure;
    bp = boxplot(AUC_lateComponent, 'Labels', experimentsLabels, 'Widths', 0.6);
    xlabel('Learning stage');
    ylabel('Area under the curve');
    title('Area under the curve late component for all animals');
    
    f_boxplotAUC_LateComponent_MeanNotMedian = figure; % same box plot but with mean instead of median
    ylabel('Area under the curve');
    title('Area under the curve late component for all animals - mean instead of median');
    bp2 = boxplot(AUC_lateComponent, 'Labels', experimentsLabels, 'Widths', 0.6);

    for learningStageIndex = 1:learningStagesCount
        figure(f_barsAUC_LateComponent);
        currMean = meanAmplitudeValues_latecomponent_all(learningStageIndex, :);
        validCurrMean = currMean(~isnan(currMean));
        firstindex = length(pdfValueX) - length(validCurrMean) + 1;
        areasMean(learningStageIndex) = trapz(pdfValueX(firstindex:end), validCurrMean);
        color = c(learningStageIndex, :);
        bar(learningStageIndex, areasMean(learningStageIndex), 'FaceColor', color, 'EdgeColor', 'none');
        hold on;
  
        figure(f_boxplotAUC_LateComponent); hold on;
        scatter(ones(size(AUC_lateComponent, 1), 1) * learningStageIndex, AUC_lateComponent(:, learningStageIndex), 30, c(learningStageIndex, :), 'filled');
        set(bp(:, learningStageIndex), 'Color', c(learningStageIndex, :));

        figure(f_boxplotAUC_LateComponent_MeanNotMedian); hold on;
        scatter(ones(size(AUC_lateComponent, 1), 1) * learningStageIndex, AUC_lateComponent(:, learningStageIndex), 30, c(learningStageIndex, :), 'filled');
        set(bp2(:, learningStageIndex), 'Color', c(learningStageIndex, :));
    end

    figure(f_barsAUC_LateComponent);
    hold off;
    ylabelString = strcat("Area under the curve mean - late component");
    ylabel(ylabelString);
    title('Comparison of Area under the curve across learning stages - mean of all mice');
    xticks(1:length(areasMean));
    xticklabels(experimentsLabels);
    % Set the color of the x-axis tick labels to match the bars
    ax = gca;
    ax.XTickLabelRotation = 45;
    ax.TickLabelInterpreter = 'none';
    ax.XAxis.Color = 'k'; % Set x-axis label color to black
    % Adjust the figure size and position (optional)
    figPos = get(gcf, 'Position');
    figPos(3) = 800; % Adjust the width of the figure based on the number of fields
    figPos(4) = 500; % Adjust the height of the figure as needed
    set(gcf, 'Position', figPos);
    
    % remove the  median line and add the mean instead in the box plots
    figure(f_boxplotAUC_LateComponent_MeanNotMedian); hold on;
    % Hide median lines
    h = findobj(gca, 'Tag', 'Median');
    set(h, 'Visible', 'off');
    % Calculate means with 'omitnan'
    means = mean(AUC_lateComponent, 'omitnan');
    x_positions = 1:learningStagesCount;
    positions = x_positions;
    % Plot means as black horizontal lines within each box
    for i = 1:learningStagesCount
        boxLower = quantile(AUC_lateComponent(:, i), 0.25);
        boxUpper = quantile(AUC_lateComponent(:, i), 0.75);
        line([x_positions(i) - 0.2, x_positions(i) + 0.2], [means(i), means(i)], 'Color', 'k', 'LineWidth', 2);
        line([x_positions(i), x_positions(i)], [boxLower, boxUpper], 'Color', c(i, :), 'LineWidth', 2);
    end
    hold off;
    set(gca, 'XTick', positions);
    set(gca, 'XTickLabel', experimentsLabels);
    title('Comparison of Area under the curve across learning stages \n mean of all mice - mean instead of median');
    
    % Create a figure for the box plot
    f_countLateComponentEvents = figure; hold on;
    bp = boxplot(count_values_amplitude_abovethrdecay, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse');
    ylabel('#amplitude>thrDecay');

    f_countLateComponentEvents_normalizedbyTC = figure; hold on;
    bp2 = boxplot(count_values_amplitude_abovethrdecay_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse, normalized by trial count');
    ylabel('#amplitude>thrDecay / trialsCount');

    f_countLateComponentEvents_datapoints = figure; hold on;
    bp = boxplot(count_values_amplitude_abovethrdecay, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse');
    ylabel('#amplitude>thrDecay');

    f_countLateComponentEvents_normalizedbyTC_datapoints = figure; hold on;
    bp2 = boxplot(count_values_amplitude_abovethrdecay_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse, normalized by trial count');
    ylabel('#amplitude>thrDecay / trialsCount');
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_amplitude_abovethrdecay, 2)
        figure(f_countLateComponentEvents_datapoints);
        columnData = count_values_amplitude_abovethrdecay(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);

        figure(f_countLateComponentEvents_normalizedbyTC_datapoints);
        columnData_TC = count_values_amplitude_abovethrdecay_normalizedByTC(:, col);
        positions_TC = repmat(col, size(columnData));
        scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end
    

    %% FIGURES AMPLITUDES ABOVE THR DEFINED IN THE BEGINNING

    f_barsAUC_aboveThr = figure;
    areasMean = zeros(1, learningStagesCount);
    
    f_boxplotAUC_aboveThr = figure;
    bp = boxplot(AUC_aboveThr, 'Labels', experimentsLabels, 'Widths', 0.6);
    xlabel('Learning stage');
    ylabel('Area under the curve');
    title('Area under the curve amplitude above threshold for all animals');
    
    f_boxplotAUC_aboveThr_MeanNotMedian = figure; % same box plot but with mean instead of median
    ylabel('Area under the curve');
    title('Area under the curve amplitude above threshold for all animals - mean instead of median');
    bp2 = boxplot(AUC_aboveThr, 'Labels', experimentsLabels, 'Widths', 0.6);
    
    for learningStageIndex = 1:learningStagesCount
        figure(f_barsAUC_aboveThr);
        currMean = meanAmplitudeValues_aboveThr_all(learningStageIndex, :);
        validCurrMean = currMean(~isnan(currMean));
        areasMean(learningStageIndex) = trapz(pdfValuesX_aboveThr, validCurrMean);
        color = c(learningStageIndex, :);
        bar(learningStageIndex, areasMean(learningStageIndex), 'FaceColor', color, 'EdgeColor', 'none');
        hold on;
    
        figure(f_boxplotAUC_aboveThr); hold on;
        scatter(ones(size(AUC_aboveThr, 1), 1) * learningStageIndex, AUC_aboveThr(:, learningStageIndex), 30, c(learningStageIndex, :), 'filled');
        set(bp(:, learningStageIndex), 'Color', c(learningStageIndex, :));
    
        figure(f_boxplotAUC_aboveThr_MeanNotMedian); hold on;
        scatter(ones(size(AUC_aboveThr, 1), 1) * learningStageIndex, AUC_aboveThr(:, learningStageIndex), 30, c(learningStageIndex, :), 'filled');
        set(bp2(:, learningStageIndex), 'Color', c(learningStageIndex, :));
    end
    
    figure(f_barsAUC_aboveThr);
    hold off;
    ylabelString = strcat("Area under the curve mean - amplitude above threshold");
    ylabel(ylabelString);
    title('Comparison of Area under the curve across learning stages - mean of all mice');
    xticks(1:length(areasMean));
    xticklabels(experimentsLabels);
    % Set the color of the x-axis tick labels to match the bars
    ax = gca;
    ax.XTickLabelRotation = 45;
    ax.TickLabelInterpreter = 'none';
    ax.XAxis.Color = 'k'; % Set x-axis label color to black
    % Adjust the figure size and position (optional)
    figPos = get(gcf, 'Position');
    figPos(3) = 800; % Adjust the width of the figure based on the number of fields
    figPos(4) = 500; % Adjust the height of the figure as needed
    set(gcf, 'Position', figPos);
    
    % remove the median line and add the mean instead in the box plots
    figure(f_boxplotAUC_aboveThr_MeanNotMedian); hold on;
    % Hide median lines
    h = findobj(gca, 'Tag', 'Median');
    set(h, 'Visible', 'off');
    % Calculate means with 'omitnan'
    means = mean(AUC_aboveThr, 'omitnan');
    x_positions = 1:learningStagesCount;
    positions = x_positions;
    % Plot means as black horizontal lines within each box
    for i = 1:learningStagesCount
        boxLower = quantile(AUC_aboveThr(:, i), 0.25);
        boxUpper = quantile(AUC_aboveThr(:, i), 0.75);
        line([x_positions(i) - 0.2, x_positions(i) + 0.2], [means(i), means(i)], 'Color', 'k', 'LineWidth', 2);
        line([x_positions(i), x_positions(i)], [boxLower, boxUpper], 'Color', c(i, :), 'LineWidth', 2);
    end
    hold off;
    set(gca, 'XTick', positions);
    set(gca, 'XTickLabel', experimentsLabels);
    title('Comparison of Area under the curve across learning stages \n mean of all mice - mean instead of median');
    
    % Create a figure for the box plot
    f_countAboveThrEvents = figure; hold on;
    bp = boxplot(count_values_amplitude_abovethramp, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above threshold amplitude - #count for each mouse');
    ylabel('#amplitude > threshold amplitude');
    
    f_countAboveThrEvents_normalizedbyTC = figure; hold on;
    bp2 = boxplot(count_values_amplitude_abovethramp_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above threshold amplitude - #count for each mouse, normalized by trial count');
    ylabel('#amplitude > threshold amplitude / trialsCount');
    
    f_countAboveThrEvents_datapoints = figure; hold on;
    bp = boxplot(count_values_amplitude_abovethramp, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above threshold amplitude - #count for each mouse');
    ylabel('#amplitude > threshold amplitude');
    
    f_countAboveThrEvents_normalizedbyTC_datapoints = figure; hold on;
    bp2 = boxplot(count_values_amplitude_abovethramp_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes above threshold amplitude - #count for each mouse, normalized by trial count');
    ylabel('#amplitude > threshold amplitude / trialsCount');
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_amplitude_abovethramp, 2)
        figure(f_countAboveThrEvents_datapoints);
        columnData = count_values_amplitude_abovethramp(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    
        figure(f_countAboveThrEvents_normalizedbyTC_datapoints);
        columnData_TC = count_values_amplitude_abovethramp_normalizedByTC(:, col);
        positions_TC = repmat(col, size(columnData));
        scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end


    %% FIGURES FOR ALL AMPLITUDES EXCEPT EVENTS THAT ARE CLUSTER 1
    
    % Create a figure for the box plot
    f_count_withoutCluster1Events = figure; hold on;
    bp = boxplot(count_values_amplitude_withoutCluster1, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes _withoutCluster1 - #count for each mouse');
    ylabel('#amplitude _withoutCluster1');
    
    f_count_withoutCluster1Events_normalizedbyTC = figure; hold on;
    bp2 = boxplot(count_values_amplitude_withoutCluster1_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes _withoutCluster1 - #count for each mouse, normalized by trial count');
    ylabel('#amplitude _withoutCluster1 / trialsCount');
    
    f_count_withoutCluster1Events_datapoints = figure; hold on;
    bp = boxplot(count_values_amplitude_withoutCluster1, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes _withoutCluster1 - #count for each mouse');
    ylabel('#amplitude _withoutCluster1');
    
    f_count_withoutCluster1Events_normalizedbyTC_datapoints = figure; hold on;
    bp2 = boxplot(count_values_amplitude_withoutCluster1_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);
    title('amplitudes _withoutCluster1 - #count for each mouse, normalized by trial count');
    ylabel('#amplitude _withoutCluster1 / trialsCount');
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_amplitude_withoutCluster1, 2)
        figure(f_count_withoutCluster1Events_datapoints);
        columnData = count_values_amplitude_withoutCluster1(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    
        figure(f_count_withoutCluster1Events_normalizedbyTC_datapoints);
        columnData_TC = count_values_amplitude_withoutCluster1_normalizedByTC(:, col);
        positions_TC = repmat(col, size(columnData));
        scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    %% events, total

    f_totalEvents = figure; hold on;
    bp = boxplot(totalEvents , 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    title('total events across days for all mice');
    
    hold on;
    f_totalEvents_normalizedbyTC = figure; hold on;
    bp2 = boxplot(totalEvents_normalizedByTC , 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    title('total events across days for all mice - normalized by trial count');

    % Add data points to the box plot using scatter
    for col = 1:size(totalEvents , 2)
        figure(f_totalEvents);
        columnData = totalEvents(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        
        figure(f_totalEvents_normalizedbyTC);
        columnData_TC = totalEvents_normalizedByTC(:, col);
        positions = repmat(col, size(columnData_TC));
        scatter(positions, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);

    end
    
    figure(f_totalEvents);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);    
    ylabel('# total events');

    figure(f_totalEvents_normalizedbyTC);
    xticks(1:learningStagesCount);
    xticklabels(experimentsLabels);
    xtickangle(45);    
    ylabel('# total events normalized by trial count');
   
    
    %% MANTEL FIGURES

    f_mantelAbovethr_count = figure; hold on;
    bp1 = boxplot(count_values_mantel_abovethr, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp1, 'LineWidth', 1.5);
    title('# events with mantel above thr');
    ylabel('# mantel > thr');

    f_mantelSig05_count = figure; hold on;
    bp2 = boxplot(count_values_mantel_sig05, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp2, 'LineWidth', 1.5);
    title('# events with mantel sig pval<0.05');
    ylabel('# mantel sig pval<0.05');

    f_mantelSig01_count = figure; hold on;
    bp3 = boxplot(count_values_mantel_sig01, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp3, 'LineWidth', 1.5);
    title('# events with mantel sig pval<0.01');
    ylabel('# mantel sig pval<0.01');

    f_mantelSig01_percentage = figure; hold on;
    bp4 = boxplot(percentage_values_mantel_sig01, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp4, 'LineWidth', 1.5);
    title('% events with mantel sig pval<0.01 (from all events)');
    ylabel('% mantel sig pval<0.01');

    f_mantelSig01_normalizedbyTC = figure; hold on;
    bp5 = boxplot(count_values_mantel_sig01_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp5, 'LineWidth', 1.5);
    title('# events with mantel sig pval<0.01 / trialsCount');
    ylabel('# mantel sig pval<0.01 / trialsCount');

    f_mantelValues_widths = figure; hold on;
    % Calculate the maximum number of data points among all fields
    maxDataPoints = max(cellfun(@numel, struct2cell(allMantelValuesAboveThr)));
    % Initialize a cell array to store data points for each field
    dataPoints = cell(1, learningStagesCount);
    fieldNames = fieldnames(allMantelValuesAboveThr);
    title('mantel values above 0.2 - widths according to #mantel>thr');
    
    % Add data points to the box plot using scatter
    for col = 1:learningStagesCount
        figure(f_mantelAbovethr_count);
        columnData1 = count_values_mantel_abovethr(:, col);
        positions1 = repmat(col, size(columnData1));
        scatter(positions1, columnData1, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        xticks(1:learningStagesCount);
        xticklabels(experimentsLabels);
        xtickangle(45);

        figure(f_mantelSig05_count);
        columnData2 = count_values_mantel_sig05(:, col);
        positions2 = repmat(col, size(columnData2));
        scatter(positions2, columnData2, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        xticks(1:learningStagesCount);
        xticklabels(experimentsLabels);
        xtickangle(45);

        figure(f_mantelSig01_count);
        columnData3 = count_values_mantel_sig01(:, col);
        positions3 = repmat(col, size(columnData3));
        scatter(positions3, columnData3, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        xticks(1:learningStagesCount);
        xticklabels(experimentsLabels);
        xtickangle(45);
        
        figure(f_mantelSig01_percentage);
        columnData4 = percentage_values_mantel_sig01(:, col);
        positions4 = repmat(col, size(columnData4));
        scatter(positions4, columnData4, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        xticks(1:learningStagesCount);
        xticklabels(experimentsLabels);
        xtickangle(45);
        
        figure(f_mantelSig01_normalizedbyTC);
        columnData5 = count_values_mantel_sig01_normalizedByTC(:, col);
        positions5 = repmat(col, size(columnData5));
        scatter(positions5, columnData5, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
        xticks(1:learningStagesCount);
        xticklabels(experimentsLabels);
        xtickangle(45);

        figure(f_mantelValues_widths); hold on;
        data = allMantelValuesAboveThr.(fieldNames{col});
        numDataPoints = length(data);
        % Create a vector of indices for grouping the boxes
        groupIndices = repmat(col, 1, numDataPoints);
        % Adjust the box width based on the number of data points
        boxWidth = 0.8 * (numDataPoints / maxDataPoints);
        % Draw a box plot for the current field with custom color
        bp6 = boxplot(data, groupIndices, 'Positions', col, 'Colors', c(col, :), 'Widths', boxWidth, 'Symbol', 'r+');
        % Customize the appearance of the box plot
        set(bp6, 'LineWidth', 1.5);
        % Store data points for the current field
        dataPoints{col} = data;
        % Add some space between each box plot
        hold on;
        xticks(1:length(fieldNames));
        xticklabels(fieldNames);
        xtickangle(45);
        
    end
    
        %% HISTOGRAM FIGURES
        % compare amplitudes between what was decided in the beginning
        f_histogramsComparison = figure; hold on;
        for histogramIndex = 1:size(histogramCompare, 1)
            nexttile;
            compareFields = histogramCompare(histogramIndex, :);
            compareFields = compareFields(~isnan(compareFields));
            for comparisonIndex = 1:length(compareFields)
                fieldIndex = compareFields(comparisonIndex);
                getfield = experimentsLabels(fieldIndex); 
                currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'Baseline before', 'BinWidth', 0.03);
                currHistogram.FaceColor = c(fieldIndex, :);
                alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                currHistogram.FaceAlpha = alphaValue; % Set the opacity
                hold on;
            end
            legend(experimentsLabels(compareFields));
            title(experimentsLabels(compareFields));
        end
        mysave(f_histogramsComparison, [folderPath, '/amplitudes_histogramComparison']);
        
        % compare amplitudes of all events that are not cluster1
        f_histogramsEachStage = figure; hold on;
        for histogramIndex = 1:length(experimentsLabels)
                nexttile;
                getfield = experimentsLabels(histogramIndex); 
                currHistogram = histogram(allAmplitudeValues_withoutCluster1.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.03);
                currHistogram.FaceColor = c(histogramIndex, :);
                alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                currHistogram.FaceAlpha = alphaValue; % Set the opacity
                legend(experimentsLabels(histogramIndex));
                title(experimentsLabels(histogramIndex));
        end

        %% statistics
        if (doStatistics)

            %% 1. count_values_amplitude_abovethramp_normalizedByTC
            % check if data is normally distributed for the ttest
                isNormal = isNormalData(count_values_amplitude_abovethramp_normalizedByTC);
                
                if (isNormal)
                    numFields = size(count_values_amplitude_abovethramp_normalizedByTC, 2);
                    p_values_matrix = zeros(numFields, numFields);
                    
                    for i = 1:numFields
                        for j = 1:numFields
                            if i == j
                                % Diagonal elements, set to NaN since you're comparing the same field
                                p_values_matrix(i, j) = NaN;
                            else
                                % Perform the t-test for different fields
                                [h_ttest, p_ttest, ~, stats_ttest] = ttest(count_values_amplitude_abovethramp_normalizedByTC(:, i), count_values_amplitude_abovethramp_normalizedByTC(:, j));
                                p_values_matrix(i, j) = p_ttest;
                            end
                        end
                    end
                    disp('Matrix of p-values from t-test for beginner, middle, expert: count_values_amplitude_abovethramp_normalizedByTC');
                    disp(p_values_matrix);
                end

                f1 = figure('Position', [100, 100, 2000, 1000]); nexttile; hold on;
                currentColors2 = c([1, 5], :);
                currExpLabels2 = experimentsLabels(1, [1,5]); 
                countAmpAboveThrBaselines_normalizedByTC = count_values_amplitude_abovethramp_normalizedByTC(:, [1, 5]);
                hold on;
                bp = boxplot(countAmpAboveThrBaselines_normalizedByTC, 'Colors', currentColors2, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels2);
                xtickangle(45);
                title('amplitudes above threshold amplitude - #count for each mouse, normalized by trial count');
                ylabel('#amplitude > threshold amplitude / trialsCount');
                % Add data points to the box plot using scatter
                for col = 1:size(countAmpAboveThrBaselines_normalizedByTC, 2)
                    columnData_TC = countAmpAboveThrBaselines_normalizedByTC(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors2(col, :), 'SizeData', 25);
                end

                nexttile; hold on;
                currentColors1 = c([2:4], :);
                currExpLabels1 = experimentsLabels(2:4); 
                countAmpAboveThrBegMedExp_normalizedByTC = count_values_amplitude_abovethramp_normalizedByTC(:, [2:4]);
                bp = boxplot(countAmpAboveThrBegMedExp_normalizedByTC, 'Colors', currentColors1, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels1);
                xtickangle(45);
                title('amplitudes above threshold amplitude - #count for each mouse, normalized by trial count');
                ylabel('#amplitude > threshold amplitude / trialsCount');
                % Add data points to the box plot using scatter
                for col = 1:size(countAmpAboveThrBegMedExp_normalizedByTC, 2)
                    columnData_TC = countAmpAboveThrBegMedExp_normalizedByTC(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors1(col, :), 'SizeData', 25);
                end
                
%                % Tile 3: Display matrix values as text
%                 nexttile;
%                 uitableWidth = 0.3;
%                 uitableHeight = 0.3;
%                 uitablePosition = [1 - uitableWidth, 0, uitableWidth, uitableHeight]; % Bottom right corner
%                 uit = uitable(f1, 'Units', 'normalized', 'Position', uitablePosition, 'Data', p_values_matrix);

                %% AUC
                isNormal = isNormalData(AUC_aboveThr);
                
                if (isNormal)
                    numFields = size(AUC_aboveThr, 2);
                    p_values_matrix = zeros(numFields, numFields);
                    
                    for i = 1:numFields
                        for j = 1:numFields
                            if i == j
                                % Diagonal elements, set to NaN since you're comparing the same field
                                p_values_matrix(i, j) = NaN;
                            else
                                % Perform the t-test for different fields
                                [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr(:, i), AUC_aboveThr(:, j));
                                p_values_matrix(i, j) = p_ttest;
                            end
                        end
                    end
                    disp('Matrix of p-values from t-test for beginner, middle, expert: AUC_aboveThr');
                    disp(p_values_matrix);
                end

                f2 = figure('Position', [100, 100, 2000, 1000]); nexttile; hold on;
                currentColors2 = c([1, 5], :);
                currExpLabels2 = experimentsLabels(1, [1,5]); 
                AUC_aboveThrBaselines = AUC_aboveThr(:, [1, 5]);
                hold on;
                bp = boxplot(AUC_aboveThrBaselines, 'Colors', currentColors2, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels2);
                xtickangle(45);
                title('AUC_aboveThr');
                ylabel('AUC_aboveThr');
                % Add data points to the box plot using scatter
                for col = 1:size(AUC_aboveThrBaselines, 2)
                    columnData_TC = AUC_aboveThrBaselines(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors2(col, :), 'SizeData', 25);
                end

                nexttile; hold on;
                currentColors1 = c([2:4], :);
                currExpLabels1 = experimentsLabels(2:4); 
                AUC_aboveThrBegMedExp = AUC_aboveThr(:, [2:4]);
                bp = boxplot(AUC_aboveThrBegMedExp, 'Colors', currentColors1, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels1);
                xtickangle(45);
                title('AUC_aboveThr');
                ylabel('AUC_aboveThr');
                % Add data points to the box plot using scatter
                for col = 1:size(AUC_aboveThrBegMedExp, 2)
                    columnData_TC = AUC_aboveThrBegMedExp(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors1(col, :), 'SizeData', 25);
                end
%                 
%                % Tile 3: Display matrix values as text
%                 nexttile;
%                 uitableWidth = 0.3;
%                 uitableHeight = 0.3;
%                 uitablePosition = [1 - uitableWidth, 0, uitableWidth, uitableHeight]; % Bottom right corner
%                 uit = uitable(f1, 'Units', 'normalized', 'Position', uitablePosition, 'Data', p_values_matrix);


                
                %% mantel sig 0.01
                isNormal = isNormalData(count_values_mantel_sig01_normalizedByTC);
                
                if (isNormal)
                    numFields = size(AUC_aboveThr, 2);
                    p_values_matrix = zeros(numFields, numFields);
                    
                    for i = 1:numFields
                        for j = 1:numFields
                            if i == j
                                % Diagonal elements, set to NaN since you're comparing the same field
                                p_values_matrix(i, j) = NaN;
                            else
                                % Perform the t-test for different fields
                                [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr(:, i), AUC_aboveThr(:, j));
                                p_values_matrix(i, j) = p_ttest;
                            end
                        end
                    end
                    disp('Matrix of p-values from t-test for beginner, middle, expert: mantel');
                    disp(p_values_matrix);
                end


                f3 = figure('Position', [100, 100, 2000, 1000]); nexttile; hold on;
                currentColors2 = c([1, 5], :);
                currExpLabels2 = experimentsLabels(1, [1,5]); 
                mantelBaselines = count_values_mantel_sig01_normalizedByTC(:, [1, 5]);
                hold on;
                bp = boxplot(mantelBaselines, 'Colors', currentColors2, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels2);
                xtickangle(45);
                title('# mantel sig 0.01 / trial count');
                ylabel('# mantel sig 0.01 / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(mantelBaselines, 2)
                    columnData_TC = mantelBaselines(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors2(col, :), 'SizeData', 25);
                end

                nexttile; hold on;
                currentColors1 = c([2:4], :);
                currExpLabels1 = experimentsLabels(2:4); 
                mantelBegMedExp = count_values_mantel_sig01_normalizedByTC(:, [2:4]);
                bp = boxplot(mantelBegMedExp, 'Colors', currentColors1, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:learningStagesCount);
                xticklabels(currExpLabels1);
                xtickangle(45);
                title('# mantel sig 0.01 / trial count');
                ylabel('# mantel sig 0.01 / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(mantelBegMedExp, 2)
                    columnData_TC = mantelBegMedExp(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors1(col, :), 'SizeData', 25);
                end
%                 
%                % Tile 3: Display matrix values as text
%                 nexttile;
%                 uitableWidth = 0.3;
%                 uitableHeight = 0.3;
%                 uitablePosition = [1 - uitableWidth, 0, uitableWidth, uitableHeight]; % Bottom right corner
%                 uit = uitable(f1, 'Units', 'normalized', 'Position', uitablePosition, 'Data', p_values_matrix);
% 

                %% pvalmatrix 
                numFields = size(AUC_aboveThr, 2);
                p_values_matrix = [];
               

                figureWidth = 2500;    
                %% figures for beginner, middle, expert, all figures
                f_learningall = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
                f_shufflingAll = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
%                 order = [2, 3, 4];
                order = [2:5];
                tileCount = 0;
                currentColors = c(order, :);
                currExpLabels = experimentsLabels(1, order); 

                figure(f_learningall);
                % starting with success rates
                nexttile; hold on; tileCount = tileCount + 1;
                bp = boxplot(experimentsSR, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('success rates throughout the learning stages');
                ylabel('success rates throughout the learning stages');
                % Add data points to the box plot using scatter
                for col = 1:size(experimentsSR, 2)
                    columnData = experimentsSR(:, col);
                    positions = repmat(col, size(columnData));
                    scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end

                figure(f_learningall);
                % histograms all
                for histogramIndex = 1:length(order)
                    nexttile; hold on; tileCount = tileCount + 1;
                    getfield = experimentsLabels(order(histogramIndex)); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(order(histogramIndex), :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    legend(experimentsLabels(order(histogramIndex)));
                    title(experimentsLabels(order(histogramIndex)));
                    ylim([0 0.18]);
                    xlim([0 3]);
                end

                figure(f_learningall);
                % histograms all minus baseline
                for histogramIndex = 1:length(order)
                    nexttile; hold on; tileCount = tileCount + 1;
                    getfield = experimentsLabels(order(histogramIndex)); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(order(histogramIndex), :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    legend(experimentsLabels(order(histogramIndex)));
                    title(experimentsLabels(order(histogramIndex)), "minus baseline");
                    ylim([0 0.24]);
                    xlim([0 3]);
                end
                
                figure(f_learningall);
                % compare histograms between two stages of learning
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [2, 4];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    ylim([0 0.18]);
                    xlim([0 3]);
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title(experimentsLabels(compareFields));
                
                figure(f_learningall);
                % compare histograms between two stages of learning -
                % amplitudes above ampThr
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [2, 4];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title("above thr amplitude zoom in");
                ylim([0 0.06]);
                xlim([ampThr 2.8]);

                % minus baseline
                figure(f_learningall);
                % compare histograms between two stages of learning
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [2, 4];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    ylim([0 0.18]);
                    xlim([0 3]);
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title(experimentsLabels(compareFields), "minus baseline");
                
                figure(f_learningall);
                % compare histograms between two stages of learning -
                % amplitudes above ampThr
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [2, 4];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title("above thr amplitude (minus baseline) zoom in");
                ylim([0 0.04]);
                xlim([ampThr_minusBaseline   2.8]);

                figure(f_learningall);
                % 1. pdf values
                for learningStageIndex = 1:length(experimentsLabels(1, [order]))
                    nexttile(tileCount+1); hold on;
                    currpdfValuesY = squeeze(pdfValuesY(:, order(learningStageIndex), :));
                    meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 

                    nexttile(tileCount+2); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanAmplitudeValues + stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    down_std = meanAmplitudeValues - stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX, fliplr(pdfValueX)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    
                    nexttile(tileCount+3); hold on;
                    % only draw the above amp threshold
                    currpdfValuesY = squeeze(pdfValuesY(:, order(learningStageIndex), indxAmpThr:end));
                    meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr:end), meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    
                    nexttile(tileCount+4); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr:end), meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanAmplitudeValues + stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    down_std = meanAmplitudeValues - stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX(indxAmpThr:end), fliplr(pdfValueX(indxAmpThr:end))]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');

                    nexttile(tileCount+5); hold on;
                    currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), :));
                    meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 

                    nexttile(tileCount+6); hold on;
                    stdAmplitudeValues_minusBaseline = std(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std_minusBaseline = meanAmplitudeValues_minusBaseline + stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    down_std_minusBaseline = meanAmplitudeValues_minusBaseline - stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX, fliplr(pdfValueX)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill_minusBaseline = [up_std_minusBaseline, fliplr(down_std_minusBaseline)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill_minusBaseline, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    
                    nexttile(tileCount+7); hold on;
                    % only draw the above amp threshold
                    currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), indxAmpThr_minusBaseline:end));
                    meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    
                    nexttile(tileCount+8); hold on;
                    stdAmplitudeValues_minusBaseline = std(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std_minusBaseline = meanAmplitudeValues_minusBaseline + stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    down_std_minusBaseline = meanAmplitudeValues_minusBaseline - stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX(indxAmpThr_minusBaseline:end), fliplr(pdfValueX(indxAmpThr_minusBaseline:end))]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill_minusBaseline = [up_std_minusBaseline, fliplr(down_std_minusBaseline)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill_minusBaseline, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');

                end
                figure(f_learningall);
                nexttile(tileCount+1); legend(experimentsLabels(order)); title('amplitudes throughout the learning stages');
                ylim([0 3]);
                nexttile(tileCount+2); legend(experimentsLabels(order)); title('amplitudes throughout the learning stages'); 
                ylim([0 3]);
                nexttile(tileCount+3); legend(experimentsLabels(order)); title('amplitudes above threshold amplitude throughout the learning stages');
                xlim([ampThr 3]); ylim([0 2]);
                nexttile(tileCount+4); legend(experimentsLabels(order)); title('amplitudes above threshold amplitude throughout the learning stages');
                xlim([ampThr 3]); ylim([0 2]);
                nexttile(tileCount+5); legend(experimentsLabels(order)); title('amplitudes minus baseline throughout the learning stages');
                ylim([0 4]);
                nexttile(tileCount+6); legend(experimentsLabels(order)); title('amplitudes minus baseline throughout the learning stages'); 
                ylim([0 4]);
                nexttile(tileCount+7); legend(experimentsLabels(order)); title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
                xlim([ampThr_minusBaseline 3]); ylim([0 1.5]);
                nexttile(tileCount+8); legend(experimentsLabels(order)); title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
                xlim([ampThr_minusBaseline 3]); ylim([0 1.5]);
                
                tileCount = tileCount + 8;

                figure(f_learningall);
                nexttile; hold on;
                currAUC_aboveThr = AUC_aboveThr(:, order);
                bp = boxplot(currAUC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('AUC of above threshold amplitudes');
                ylabel('AUC of above threshold amplitudes');
                % Add data points to the box plot using scatter
                for col = 1:size(currAUC_aboveThr, 2)
                    columnData_TC = currAUC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount+1;
                
                figure(f_shufflingAll);
                p_values_matrix.AUCAmpThrShuffle =  nan(numFields, numFields);
                p_values_matrix.AUCAmpThrShuffle =  nan(numFields, numFields);
                titleF = 'AUC > thr amplitude - beginner vs expert';
                p_values_matrix.AUCAmpThrShuffle(2, 4) = amplitudePermTestingWithFig(AUC_aboveThr(:, [2 4]), f_shufflingAll, titleF);
                titleF = 'AUC > thr amplitude - beginner vs middle';
                p_values_matrix.AUCAmpThrShuffle(2, 3) = amplitudePermTestingWithFig(AUC_aboveThr(:, [2 3]), f_shufflingAll, titleF);
                
                currentColors = c(order, :);
                currExpLabels = experimentsLabels(order);
                figure(f_learningall);
                nexttile; hold on;
                currAUC_aboveThr_minusBaseline = AUC_aboveThr_minusBaseline(:, order);
                bp = boxplot(currAUC_aboveThr_minusBaseline, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('AUC of above threshold amplitudes minusBaseline');
                ylabel('AUC of above threshold amplitudes minusBaseline');
                % Add data points to the box plot using scatter
                for col = 1:size(currAUC_aboveThr_minusBaseline, 2)
                    columnData_TC = currAUC_aboveThr_minusBaseline(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount+1;

                figure(f_shufflingAll);
                p_values_matrix.AUCAmpAboveThrMinusBaselineShuffle =  nan(numFields, numFields);
                titleF = 'AUC minus baseline > thr amplitude - beginner vs expert';
                p_values_matrix.AUCAmpAboveThrMinusBaselineShuffle(2, 4) = amplitudePermTestingWithFig(AUC_aboveThr_minusBaseline(:, [2 4]), f_shufflingAll, titleF);
                titleF = 'AUC minus baseline > thr amplitude - beginner vs middle';
                p_values_matrix.AUCAmpAboveThrMinusBaselineShuffle(2, 3) = amplitudePermTestingWithFig(AUC_aboveThr_minusBaseline(:, [2 3]), f_shufflingAll, titleF);

                figure(f_learningall);
                nexttile; hold on;
                currCountAmplitudesTC_aboveThr = count_values_amplitude_abovethramp_normalizedByTC(:, order);
                bp = boxplot(currCountAmplitudesTC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# amplitudes above threshold amplitude normalized by trial count');
                ylabel('# amplitudes above threshold amplitude / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountAmplitudesTC_aboveThr, 2)
                    columnData_TC = currCountAmplitudesTC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount+1;

                figure(f_shufflingAll);
                p_values_matrix.countAmpAbovrThrShuffle =  nan(numFields, numFields);
                titleF = '# events with amp > thr amplitude - beginner vs expert';
                p_values_matrix.countAmpAbovrThrShuffle(2, 4) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_normalizedByTC(:, [2 4]), f_shufflingAll, titleF);
                titleF = '# events with amp > thr amplitude - beginner vs middle';
                p_values_matrix.countAmpAbovrThrShuffle(2, 3) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_normalizedByTC(:, [2 3]), f_shufflingAll, titleF);

                figure(f_learningall);
                nexttile; hold on;
                currCountAmplitudesTC_aboveThr_minusBaseline = count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, order);
                bp = boxplot(currCountAmplitudesTC_aboveThr_minusBaseline, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# amplitudes above threshold amplitude, minus baseline, normalized by trial count');
                ylabel('# amplitudes above threshold amplitude, minus baseline, / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountAmplitudesTC_aboveThr_minusBaseline, 2)
                    columnData_TC = currCountAmplitudesTC_aboveThr_minusBaseline(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;
                
                figure(f_shufflingAll);
                p_values_matrix.countAmpAbovrThrMinusBaselineShuffle =  nan(numFields, numFields);
                titleF = '# events with amp [minus baseline] > thr amplitude - beginner vs expert';
                p_values_matrix.countAmpAbovrThrMinusBaselineShuffle(2, 4) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, [2 4]), f_shufflingAll, titleF);
                titleF = '# events with amp [minus baseline] > thr amplitude - beginner vs middle';
                p_values_matrix.countAmpAbovrThrMinusBaselineShuffle(2, 3) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, [2 3]), f_shufflingAll, titleF);
                
                figure(f_learningall);
                % mantel 
                for learningStageIndex = 1:length(experimentsLabels(1, [order]))
                    nexttile(tileCount+1); hold on;
                    currpdfValuesY = squeeze(pdfValuesY_mantel(:, order(learningStageIndex), :));
                    meanMantelValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX_mantel, meanMantelValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    xlim([0 1]);
%                     upper_limit = max(meanMantelValues(:)) + 0.05 * range(meanMantelValues(:)); % You can adjust the factor (0.05) as needed
                    ylim([0, 5]);

                    nexttile(tileCount+2); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX_mantel, meanMantelValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanMantelValues + stdAmplitudeValues/sqrt(currAnimalsCount);
                    down_std = meanMantelValues - stdAmplitudeValues/sqrt(currAnimalsCount);
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX_mantel, fliplr(pdfValueX_mantel)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    xlim([0 1]);
%                     upper_limit = max(meanMantelValues(:)) + 0.05 * range(meanMantelValues(:)); % You can adjust the factor (0.05) as needed
                    ylim([0, 5]);
                end
                
                nexttile(tileCount+1); legend(experimentsLabels(order)); title('mantel values per event throughout the learning stages');
                nexttile(tileCount+2); legend(experimentsLabels(order)); title('mantel values per event throughout the learning stages');
                tileCount = tileCount+2;

                figure(f_learningall);
                nexttile; hold on;
                currCountMantelTC_aboveThr = count_values_mantel_sig01_normalizedByTC(:, order);
                bp = boxplot(currCountMantelTC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# mantel events pval<0.01 normalized by trial count');
                ylabel('# mantel events pval<0.01 / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountMantelTC_aboveThr, 2)
                    columnData_TC = currCountMantelTC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end

                figure(f_shufflingAll);
                p_values_matrix.countMantelSig01Shuffle =  nan(numFields, numFields);
                p_values_matrix.countMantelSig01Shuffle =  nan(numFields, numFields);
                titleF = '# events with mantel pval < 0.01 - beginner vs expert';
                p_values_matrix.countMantelSig01Shuffle(2, 4) = amplitudePermTestingWithFig(count_values_mantel_sig01_normalizedByTC(:, [2 4]), f_shufflingAll, titleF);

                figure(f_learningall);
                % mantel percentage of events significant pval<0.01
                nexttile; hold on;
                currPercentageMantel_aboveThr = percentage_values_mantel_sig01(:, order);
                bp = boxplot(currPercentageMantel_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('% mantel events pval<0.01 of all events');
                ylabel('% mantel events pval<0.01 of all events');
                % Add data points to the box plot using scatter
                for col = 1:size(currPercentageMantel_aboveThr, 2)
                    columnData_TC = currPercentageMantel_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                ylim([0 0.4]);

                figure(f_shufflingAll);
                p_values_matrix.percentageMantelSig01Shuffle =  nan(numFields, numFields);
                p_values_matrix.percentageMantelSig01Shuffle =  nan(numFields, numFields);
                titleF = '% events with mantel pval < 0.01 - beginner vs expert';
                p_values_matrix.percentageMantelSig01Shuffle(2, 4) = amplitudePermTestingWithFig(percentage_values_mantel_sig01(:, [2 4]), f_shufflingAll, titleF);

                figure(f_learningall);
                % total events normalized by trial count
                nexttile; hold on;
                currTotalEventsNormalized = totalEvents_normalizedByTC(:, order);
                bp2 = boxplot(currTotalEventsNormalized , 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp2, 'LineWidth', 1.5);
                title('total events across days for all mice - normalized by trial count');
            
                % Add data points to the box plot using scatter
                for col = 1:size(currTotalEventsNormalized , 2)
                    columnData_TC = currTotalEventsNormalized(:, col);
                    positions = repmat(col, size(columnData_TC));
                    scatter(positions, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end

                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);    
                ylabel('# total events normalized by trial count');
                ylim([0 8]);
                
                figure(f_shufflingAll);
                p_values_matrix.countTotalEventsShuffle =  nan(numFields, numFields);
                p_values_matrix.countTotalEventsShuffle =  nan(numFields, numFields);
                titleF = '# events per trial - beginner vs expert';
                p_values_matrix.countTotalEventsShuffle(2, 4) = amplitudePermTestingWithFig(totalEvents_normalizedByTC(:, [2 4]), f_shufflingAll, titleF);
                
                mysave(f_learningall, [folderPath, '/learning_figure_allpanels']);
                mysave(f_shufflingAll, [folderPath, '/learning_figure_allpanels_shuffle']);

                figure(f_learningall);
                deleteTiles = [2:4, 8, 9, 12:15, 20, 22];
                for i=1:length(deleteTiles)
                    delete(nexttile(deleteTiles(i)));
                end
                mysave(f_learningall, [folderPath, '/learning_figure_minusBaseline']);

                figure(f_shufflingAll);
                deleteTiles = [1:4, 9:12];
                for i=1:length(deleteTiles)
                    delete(nexttile(deleteTiles(i)));
                end
                mysave(f_shufflingAll, [folderPath, '/learning_figure_minusBaseline_shuffle']);

               close(f_learningall); close(f_shufflingAll);

                %% baselines figures
                f_baselinesall = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
                f_shufflingAll = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

                order = [1, 5];
                tileCount = 0;
                currentColors = c(order, :);
                currExpLabels = experimentsLabels(1, order); 

                figure(f_baselinesall); 
                
                % histograms all
                for histogramIndex = 1:length(order)
                    nexttile; hold on; tileCount = tileCount + 1;
                    getfield = experimentsLabels(order(histogramIndex)); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(order(histogramIndex), :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    legend(experimentsLabels(order(histogramIndex)));
                    title(experimentsLabels(order(histogramIndex)));
                    ylim([0 0.18]); xlim([0 2.5]);
                end

                figure(f_baselinesall);
                % histograms all minus baseline
                 for histogramIndex = 1:length(order)
                    nexttile; hold on; tileCount = tileCount + 1;
                    getfield = experimentsLabels(order(histogramIndex)); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'DisplayName', 'test', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(order(histogramIndex), :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    legend(experimentsLabels(order(histogramIndex)));
                    title(experimentsLabels(order(histogramIndex)), "minus baseline");
                    ylim([0 0.24]); xlim([0 2.5]);
                 end

                figure(f_baselinesall);
                % histograms comparison
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [1, 5];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title(experimentsLabels(compareFields));

                figure(f_baselinesall);
                % compare histograms between two stages of learning -
                % amplitudes above ampThr
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [1, 5];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    ylim([0 0.08]);
                    xlim([ampThr 2.5]);
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title("above thr amplitude zoom in");   
                
                %% same but with minus baseline
                figure(f_baselinesall);
                % histograms comparison
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [1, 5];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                title(experimentsLabels(compareFields), "minus baseline");

                figure(f_baselinesall);
                % compare histograms between two stages of learning -
                % amplitudes above ampThr
                nexttile; hold on; tileCount = tileCount + 1;
                compareFields = [1, 5];
                for comparisonIndex = 1:length(compareFields)
                    fieldIndex = compareFields(comparisonIndex);
                    getfield = experimentsLabels(fieldIndex); 
                    currHistogram = histogram(allAmplitudeValues_minusBaseline.(char(getfield)), 'Normalization', 'probability', 'BinWidth', 0.03);
                    currHistogram.FaceColor = c(fieldIndex, :);
                    alphaValue = 0.5; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
                    currHistogram.FaceAlpha = alphaValue; % Set the opacity
                    xlim([ampThr_minusBaseline 2.5]);
                    hold on;
                end
                legend(experimentsLabels(compareFields));
                ylim([0 0.025]);
                title("above thr amplitude zoom in, minus baseline");   
                
                figure(f_baselinesall);
                % 1. pdf values
                for learningStageIndex = 1:length(experimentsLabels(1, [order]))
                    nexttile(tileCount+1); hold on;
                    currpdfValuesY = squeeze(pdfValuesY(:, order(learningStageIndex), :));
                    meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 

                    nexttile(tileCount+2); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanAmplitudeValues + stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    down_std = meanAmplitudeValues - stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX, fliplr(pdfValueX)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    

                    nexttile(tileCount+3); hold on;
                    % only draw the above amp threshold
                    currpdfValuesY = squeeze(pdfValuesY(:, order(learningStageIndex), indxAmpThr:end));
                    meanAmplitudeValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr:end), meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    
                    nexttile(tileCount+4); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr:end), meanAmplitudeValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanAmplitudeValues + stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    down_std = meanAmplitudeValues - stdAmplitudeValues/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX(indxAmpThr:end), fliplr(pdfValueX(indxAmpThr:end))]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    
                    nexttile(tileCount+5); hold on;
                    currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), :));
                    meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 

                    nexttile(tileCount+6); hold on;
                    stdAmplitudeValues_minusBaseline = std(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX, meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std_minusBaseline = meanAmplitudeValues_minusBaseline + stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    down_std_minusBaseline = meanAmplitudeValues_minusBaseline - stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX, fliplr(pdfValueX)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill_minusBaseline = [up_std_minusBaseline, fliplr(down_std_minusBaseline)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill_minusBaseline, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    
                    nexttile(tileCount+7); hold on;
                    % only draw the above amp threshold
                    currpdfValuesY_minusBaseline = squeeze(pdfValuesY_minusBaseline(:, order(learningStageIndex), indxAmpThr_minusBaseline:end));
                    meanAmplitudeValues_minusBaseline = mean(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    
                    nexttile(tileCount+8); hold on;
                    stdAmplitudeValues_minusBaseline = std(currpdfValuesY_minusBaseline, 1, 'omitnan');
                    plot(pdfValueX(indxAmpThr_minusBaseline:end), meanAmplitudeValues_minusBaseline, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std_minusBaseline = meanAmplitudeValues_minusBaseline + stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    down_std_minusBaseline = meanAmplitudeValues_minusBaseline - stdAmplitudeValues_minusBaseline/sqrt(expAnimalsCount(learningStageIndex));
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX(indxAmpThr_minusBaseline:end), fliplr(pdfValueX(indxAmpThr_minusBaseline:end))]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill_minusBaseline = [up_std_minusBaseline, fliplr(down_std_minusBaseline)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill_minusBaseline, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                end

                nexttile(tileCount+1); legend(experimentsLabels(order)); title('amplitudes throughout the learning stages');
                ylim([0 4.5]);
                nexttile(tileCount+2); legend(experimentsLabels(order)); title('amplitudes throughout the learning stages'); 
                ylim([0 4.5]);
                nexttile(tileCount+3); legend(experimentsLabels(order)); title('amplitudes above threshold amplitude baseline before and after learning');
                ylim([0 2.5]); xlim([ampThr 3]);
                nexttile(tileCount+4); legend(experimentsLabels(order)); title('amplitudes above threshold amplitude baseline before and after learning');
                ylim([0 2.5]); xlim([ampThr 3]);

                nexttile(tileCount+5); legend(experimentsLabels(order)); title('amplitudes minus baseline throughout the learning stages');
                ylim([0 6]);
                nexttile(tileCount+6); legend(experimentsLabels(order)); title('amplitudes minus baseline throughout the learning stages'); 
                ylim([0 6]);
                nexttile(tileCount+7); legend(experimentsLabels(order)); title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
                xlim([ampThr_minusBaseline 3]); ylim([0 1]);
                nexttile(tileCount+8); legend(experimentsLabels(order)); title('amplitudes above threshold minus baseline amplitude throughout the learning stages');
                xlim([ampThr_minusBaseline 3]); ylim([0 1]);
                
                tileCount = tileCount + 8;
                
                figure(f_baselinesall);
                nexttile; hold on;
                currAUC_aboveThr = AUC_aboveThr(:, order);
                bp = boxplot(currAUC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('AUC of above threshold amplitudes');
                ylabel('AUC of above threshold amplitudes');
                % Add data points to the box plot using scatter
                for col = 1:size(currAUC_aboveThr, 2)
                    columnData_TC = currAUC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;

                figure(f_shufflingAll);
                p_values_matrix.AUCAmpThrShuffle =  nan(numFields, numFields);
                titleF = 'AUC events > threshold amplitude - baseline before and after';
                p_values_matrix.AUCAmpThrShuffle(1, 5) = amplitudePermTestingWithFig(AUC_aboveThr(:, [1 5]), f_shufflingAll, titleF);
         

                % minus baseline
                figure(f_baselinesall);
                nexttile; hold on;
                currAUC_aboveThr = AUC_aboveThr_minusBaseline(:, order);
                bp = boxplot(currAUC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('AUC of above threshold amplitudes - minus baseline');
                ylabel('AUC of above threshold amplitudes');
                % Add data points to the box plot using scatter
                for col = 1:size(currAUC_aboveThr, 2)
                    columnData_TC = currAUC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;

                figure(f_shufflingAll);
                p_values_matrix.AUCAmpAboveThrMinusBaselineShuffle =  nan(numFields, numFields);
                titleF = 'AUC events > threshold amplitude \newline minus baseline - baseline before and after';
                p_values_matrix.AUCAmpAboveThrMinusBaselineShuffle(1, 5) = amplitudePermTestingWithFig(AUC_aboveThr_minusBaseline(:, [1 5]), f_shufflingAll, titleF);

                figure(f_baselinesall);
                nexttile; hold on;
                currCountAmplitudesTC_aboveThr = count_values_amplitude_abovethramp_normalizedByTC(:, order);
                bp = boxplot(currCountAmplitudesTC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# amplitudes above threshold amplitude normalized by trial count');
                ylabel('# amplitudes above threshold amplitude / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountAmplitudesTC_aboveThr, 2)
                    columnData_TC = currCountAmplitudesTC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;

                figure(f_shufflingAll);
                p_values_matrix.countAmpAbovrThrShuffle =  nan(numFields, numFields);
                titleF = '# events > threshold amplitude - baseline before and after';
                p_values_matrix.AUCAmpThrShuffle(1, 5) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_normalizedByTC(:, [1 5]), f_shufflingAll, titleF);
         

                figure(f_baselinesall);
                % minus baseline
                nexttile; hold on;
                currCountAmplitudesTC_aboveThr = count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, order);
                bp = boxplot(currCountAmplitudesTC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# amplitudes above threshold amplitude [minus baseline] normalized by trial count');
                ylabel('# amplitudes above threshold amplitude / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountAmplitudesTC_aboveThr, 2)
                    columnData_TC = currCountAmplitudesTC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;

                figure(f_shufflingAll);
                p_values_matrix.countAmpAbovrThrMinusBaselineShuffle =  nan(numFields, numFields);
                titleF = '# events > threshold amplitude - \newline [minus baseline] baseline before and after';
                p_values_matrix.countAmpAbovrThrMinusBaselineShuffle(1, 5) = amplitudePermTestingWithFig(count_values_amplitude_abovethramp_minusBaseline_normalizedByTC(:, [1 5]), f_shufflingAll, titleF);
         
                figure(f_baselinesall);
                % mantel 
                for learningStageIndex = 1:length(experimentsLabels(1, [order]))
                    nexttile(tileCount+1); hold on;
                    currpdfValuesY = squeeze(pdfValuesY_mantel(:, order(learningStageIndex), :));
                    meanMantelValues = mean(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX_mantel, meanMantelValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    xlim([0 1]);
%                     upper_limit = max(meanMantelValues(:)) + 0.05 * range(meanMantelValues(:)); % You can adjust the factor (0.05) as needed
                    ylim([0, 5]);

                    nexttile(tileCount+2); hold on;
                    stdAmplitudeValues = std(currpdfValuesY, 1, 'omitnan');
                    plot(pdfValueX_mantel, meanMantelValues, 'Color', c(order(learningStageIndex),:), 'LineWidth', 2); 
                    up_std = meanMantelValues + stdAmplitudeValues/sqrt(currAnimalsCount);
                    down_std = meanMantelValues - stdAmplitudeValues/sqrt(currAnimalsCount);
                    colorRGB = c(order(learningStageIndex), :); % get rgb color
                    % Create x-values for the fill polygon
                    x_fill = [pdfValueX_mantel, fliplr(pdfValueX_mantel)]; % Ensure correct alignment for the fill
                    % Create y-values for the fill polygon
                    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
                    % the handle visibility is for later to not need to label the filled area in the legend
                    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
                    fill(x_fill, y_fill, colorRGB, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
                    xlim([0 1]);
%                     upper_limit = max(meanMantelValues(:)) + 0.05 * range(meanMantelValues(:)); % You can adjust the factor (0.05) as needed
                    ylim([0, 5]);
                end
                
                nexttile(tileCount+1); legend(experimentsLabels(order)); title('mantel values per event baseline before and after learning');
                nexttile(tileCount+2); legend(experimentsLabels(order)); title('mantel values per event baseline before and after learning');
                tileCount = tileCount + 2;

                figure(f_baselinesall);
                nexttile; hold on;
                currCountMantelTC_aboveThr = count_values_mantel_sig01_normalizedByTC(:, order);
                bp = boxplot(currCountMantelTC_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('# mantel events pval<0.01 normalized by trial count');
                ylabel('# mantel events pval<0.01 / trial count');
                % Add data points to the box plot using scatter
                for col = 1:size(currCountMantelTC_aboveThr, 2)
                    columnData_TC = currCountMantelTC_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                tileCount = tileCount + 1;

                figure(f_shufflingAll);
                p_values_matrix.countMantelSig01Shuffle =  nan(numFields, numFields);
                titleF = '# events with mantel pval<0.01 \newline baseline before and after';
                p_values_matrix.countMantelSig01Shuffle(1, 5) = amplitudePermTestingWithFig(count_values_mantel_sig01_normalizedByTC(:, [1 5]), f_shufflingAll, titleF);
         
                figure(f_baselinesall);
                % mantel percent significant pval<0.01
                nexttile; hold on;
                currPercentageMantel_aboveThr = percentage_values_mantel_sig01(:, order);
                bp = boxplot(currPercentageMantel_aboveThr, 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp, 'LineWidth', 1.5);
                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);
                title('% mantel events pval<0.01 of all events');
                ylabel('% mantel events pval<0.01 of all events');
                % Add data points to the box plot using scatter
                for col = 1:size(currPercentageMantel_aboveThr, 2)
                    columnData_TC = currPercentageMantel_aboveThr(:, col);
                    positions_TC = repmat(col, size(columnData));
                    scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end
                ylim([0 0.4]);

                figure(f_shufflingAll);
                p_values_matrix.percentageMantelSig01Shuffle =  nan(numFields, numFields);
                titleF = '% events with mantel pval<0.01 \newline baseline before and after';
                p_values_matrix.percentageMantelSig01Shuffle(1, 5) = amplitudePermTestingWithFig(percentage_values_mantel_sig01(:, [1 5]), f_shufflingAll, titleF);
         

                figure(f_baselinesall);
                % total events normalized by trial count
                nexttile; hold on;
                currTotalEventsNormalized = totalEvents_normalizedByTC(:, order);
                bp2 = boxplot(currTotalEventsNormalized , 'Colors', currentColors, 'Widths', 0.5, 'Symbol', 'r+');
                set(bp2, 'LineWidth', 1.5);
                title('total events across days for all mice - normalized by trial count');
            
                % Add data points to the box plot using scatter
                for col = 1:size(currTotalEventsNormalized , 2)
                    columnData_TC = currTotalEventsNormalized(:, col);
                    positions = repmat(col, size(columnData_TC));
                    scatter(positions, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', currentColors(col, :), 'SizeData', 25);
                end

                xticks(1:length(order));
                xticklabels(currExpLabels);
                xtickangle(45);    
                ylabel('# total events normalized by trial count');
                ylim([0 5]);

                figure(f_shufflingAll);
                p_values_matrix.countTotalEventsShuffle =  nan(numFields, numFields);
                titleF = '% events with mantel pval<0.01 \newline baseline before and after';
                p_values_matrix.countTotalEventsShuffle(1, 5) = amplitudePermTestingWithFig(totalEvents_normalizedByTC(:, [1 5]), f_shufflingAll, titleF);
         

                mysave(f_baselinesall, [folderPath, '/baselines_figure_allpanels']);
                mysave(f_shufflingAll, [folderPath, '/baselines_figure_allpanels_shuffling']);

                figure(f_baselinesall);
                deleteTiles = [1, 2, 5, 6, 9:12, 17, 19];
                for i=1:length(deleteTiles)
                    delete(nexttile(deleteTiles(i)));
                end
                figure(f_shufflingAll);
                deleteTiles = [1, 2, 5, 6];
                for i=1:length(deleteTiles)
                    delete(nexttile(deleteTiles(i)));
                end
                mysave(f_baselinesall, [folderPath, '/baselines_figure_withoutbaseline']);
                mysave(f_shufflingAll, [folderPath, '/baselines_figure_withoutbaseline_shuffling']);


                %% statistics and ttests 
                
               

                % AUC threshold
                p_values_matrix.AUCThr = nan(numFields, numFields);
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.AUCThr(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr(:, i), AUC_aboveThr(:, j));
                            p_values_matrix.AUCThr(i, j) = p_ttest;
                        end
                    end
                end

                % # amplitudes above threshold
                 p_values_matrix.ampAboveThr = nan(numFields, numFields);
                
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.ampAboveThr(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(count_values_amplitude_abovethramp_normalizedByTC(:, i), count_values_amplitude_abovethramp_normalizedByTC(:, j));
                            p_values_matrix.ampAboveThr(i, j) = p_ttest;
                        end
                    end
                end
                
                % mantel 
                p_values_matrix.mantelsig01 = nan(numFields, numFields);
                
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.mantelsig01(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(count_values_mantel_sig01_normalizedByTC(:, i), count_values_mantel_sig01_normalizedByTC(:, j));
                            p_values_matrix.mantelsig01(i, j) = p_ttest;
                        end
                    end
                end

                % events per trial 
                p_values_matrix.eventsPerTrial = nan(numFields, numFields);
                
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.eventsPerTrial(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(totalEvents_normalizedByTC(:, i), totalEvents_normalizedByTC(:, j));
                            p_values_matrix.eventsPerTrial(i, j) = p_ttest;
                        end
                    end
                end

                % AUC_aboveThr_histogram
                p_values_matrix.AUC_aboveThr_histogram = nan(numFields, numFields);
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.AUC_aboveThr_histogram(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(AUC_aboveThr_histogram(:, i), AUC_aboveThr_histogram(:, j));
                            p_values_matrix.AUC_aboveThr_histogram(i, j) = p_ttest;
                        end
                    end
                end

                % mantel percentage
                p_values_matrix.mantelPercentage = nan(numFields, numFields);
                for i = 1:numFields
                    for j = 1:numFields
                        if i == j
                            % Diagonal elements, set to NaN since you're comparing the same field
                            p_values_matrix.mantelPercentage(i, j) = NaN;
                        else
                            % Perform the t-test for different fields
                            [h_ttest, p_ttest, ~, stats_ttest] = ttest(percentage_values_mantel_sig01(:, i), percentage_values_mantel_sig01(:, j));
                            p_values_matrix.mantelPercentage(i, j) = p_ttest;
                        end
                    end
                end
                

               





        end

    close all;
        
end