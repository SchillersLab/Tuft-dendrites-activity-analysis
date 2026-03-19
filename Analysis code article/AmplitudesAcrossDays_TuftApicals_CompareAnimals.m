function AmplitudesAcrossDays_TuftApicals_CompareAnimals
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run37B - ETL - tuft, control CNO - event per roi';
    excelPath = 'ETL tuft control CNO.xlsx';
    ampThr = 0.4;
    ampThr_minusBaseline = 0.3;
    data_figure1HistogramsCompare = [1 2];

    isCNO = false;
    if contains(runnerNumber, "CNO")
        isCNO = true; % to add the CNO color to the color matrix
    end

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);

    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);
    animalsNames = table2array(tableSummaryResults(:, 1));

    % Number of colors needed, maximum number, so we'd have an rgb color
    % mix for every experiment / animal 
    numColorsNeeded = max(size(experimentsDirectories, 1), size(experimentsDirectories, 2));
    c = createColorsMatrixExpertCNO(numColorsNeeded); % rgb matrix of colors to use

    expCount = size(experimentsDirectories, 1);
    learningStagesCount = length(experimentsLabels);

    % define pdf function parameters
    pdfValueX = 0:0.05:3; % will be equivalent to df/f
    indxAmpThr = ampThr/0.05 + 1;
    indxAmpThr_minusBaseline = ampThr_minusBaseline / 0.05 + 1;
    pdfValuesX_aboveThr = pdfValueX(indxAmpThr:end);
    pdfValuesX_aboveThr_minusBaseline = pdfValueX(indxAmpThr_minusBaseline:end);

    % defining the all_values_mantel_abovethr struct to store the mantel
    % values that are above 0.2 (considered good mantel)
    % also defining the allAmplitudeValues to save each learning stage
    % amplitude
    for i=1:length(experimentsLabels)
        allAmplitudeValues.(char(experimentsLabels(i))) = [];
        allAmplitudeValues_minusBaseline.(char(experimentsLabels(i))) = [];
    end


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

         
    pdfValuesY = nan(expCount, learningStagesCount, length(pdfValueX)); 
    pdfValuesY_minusBaseline = nan(expCount, learningStagesCount, length(pdfValueX));
    pdfValuesY_aboveThr = nan(expCount, learningStagesCount, length(pdfValuesX_aboveThr));
    pdfValuesY_aboveThr_minusBaseline = nan(expCount, learningStagesCount, length(pdfValuesX_aboveThr_minusBaseline));
    AUC_aboveThr_minusBaseline = nan(expCount, learningStagesCount);
    AUC_aboveThr_histogram_minusBaseline = nan(expCount, learningStagesCount);
    AUC_aboveThr = nan(expCount, learningStagesCount);
    AUC_aboveThr_histogram = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_normalizedByTC = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_minusBaseline = nan(expCount, learningStagesCount);
    count_values_amplitude_abovethramp_minusBaseline_normalizedByTC = nan(expCount, learningStagesCount);
    percentage_values_amplitude_abovethramp_minusBaseline = nan(expCount, learningStagesCount);
    totalEvents = nan(expCount, learningStagesCount);
    totalEvents_normalizedByTC = nan(expCount, learningStagesCount);
    allAmplitudeValuesPerExp_minusBaseline = cell(expCount, learningStagesCount);

    
    for learningStageIndex = 1:learningStagesCount

        figure(f1_amplitudesAll);
        nexttile;
      
        figure(f1_amplitudesAll_minusBaseline);
        nexttile;


        figure(f1_amplitudesAll_aboveThr);
        nexttile;

        figure(f1_amplitudesAll_aboveThr_minusBaseline)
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
             
                % total events across days for each animal
                totalEvents(expIndex, learningStageIndex) = eventsCount;
                totalEvents_normalizedByTC(expIndex, learningStageIndex) = eventsCount/trialsCount;

        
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
          
          
    end



     figure(f2_amplitudesMean);
    title('mean amplitude across all animals');
    legend(experimentsLabels);
  
    figure(f2_amplitudesMean_minusBaseline);
    title('mean amplitude across all animals minus baseline value');
    legend(experimentsLabels);

    mysave(f1_amplitudesAll, [folderPath, '/amplitudes_eachAnimal']);
    mysave(f2_amplitudesMean, [folderPath, '/amplitudes_meanAll']);
    mysave(f3_amplitudesMeanSEM, [folderPath, '/amplitudes_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed, [folderPath, '/amplitudes_meanAllSEM_overlayed']);
    close(f1_amplitudesAll); close(f2_amplitudesMean); close(f3_amplitudesMeanSEM),close(f4_amplitudesMeanSEM_overlayed);
   
    mysave(f1_amplitudesAll_minusBaseline, [folderPath, '/amplitudes_minusBaseline_eachAnimal']);
    mysave(f2_amplitudesMean_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAll']);
    mysave(f3_amplitudesMeanSEM_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAllSEM']);
    mysave(f4_amplitudesMeanSEM_overlayed_minusBaseline, [folderPath, '/amplitudes_minusBaseline_meanAllSEM_overlayed']);
    close(f1_amplitudesAll_minusBaseline); close(f2_amplitudesMean_minusBaseline); close(f3_amplitudesMeanSEM_minusBaseline); close(f4_amplitudesMeanSEM_overlayed_minusBaseline);
    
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
            alphaValue = 0.6; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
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
            alphaValue = 0.6; % Set the desired opacity (0 = fully transparent, 1 = fully opaque)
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
        % to flip the overlay order because the light grey cannot be seen
        % behind the purple
        h = get(gca,'Children');
        set(gca,'Children',[h(2) h(1)]);
        nexttile(tileCount + 2); hold on; 
        ylim([0 max(max_zoomIn)*1.02]); legend(experimentsLabels(currCompare)); title(experimentsLabels(currCompare), "zoom in");
        % to flip the overlay order because the light grey cannot be seen
        % behind the purple
        h = get(gca,'Children');
        set(gca,'Children',[h(2) h(1)]);

        tileCount = tileCount + 2;
    end

    nexttile; hold on;
    coloredBoxTile(AUC_aboveThr_histogram_minusBaseline, c(order, :), experimentsLabels(order), "AUC of histogram above threshold amplitude");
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
    ylim([0 2]);
    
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

    % save all variables so far
    save(fullfile(folderPath, 'workspace.mat'));
    




end