function ROIsActivityAcrossDays_eventsPerROI_CompareAnimals

    % function explanation:
    % input: excel folder with analysis directories of mice, after ROIsActivityAcrossDays_eventsPerROI
    % was run. from it we will get workspace that has the details that we
    % want to import in this function
    % output: we get many figures
    % 1. f_histograms: histograms of events per ROI, for all learning
    % stages
    % 2. f_ratios_change: the change in ratio of average activity per ROI
    % in expert vs beginner
    % 3. f_percentages: dividing the events to >mean amplitude and <mean
    % amplitude and then checking the % of small or large events throughout
    % the learning stages, to see what changes we see
    % 4. f1_eventsCountAmpPerROI: the #events per ROI per trial throughout
    % learning stages, and amplitude change (but for amplitude other
    % figures are better)
    % 5. f_allmice_eventsCount_Hemi and f_allmice_eventsAmp_Hemi same as
    % before but for hemi trees
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\';
    analysisFolder = 'ROIs Activity Across Days';
    runnerNumber = 'Run14 - control mice - N=10';
    excelPath = 'control mice ROIs activity across days.xlsx';
    experimentsLabels = ["beginner" "middle" "expert"];
    folderPath = fullfile(mainFolder, analysisFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    c = createColorsMatrix(4, false); currColors = c(2:end, :);
    learningStagesCount = length(experimentsLabels);
    tableSummaryResults = readtable(excelPath);
    experimentsDirectories = table2array(tableSummaryResults(:, 2));
    hemiTreesROIsIndexes = table2array(tableSummaryResults(:, 3:4));
    animalsNames = string(table2array(tableSummaryResults(:, 1)));
    animalsNamesFields = strrep(strrep(animalsNames, ' ', ''), '-', '');
    animalsCount = size(experimentsDirectories, 1);
    matrix_largeEventsPercentagePerMouse = nan(animalsCount, learningStagesCount);
    matrix_avgAmpAllROIsAllEventsPerMouse = nan(animalsCount, learningStagesCount);

    for fieldIndex = 1:learningStagesCount
        currField = char(experimentsLabels(fieldIndex));
        allMice_ROIsEventsPerTrial.(currField) = [];
        allMice_ROIsEventsAvgAmplitudes.(currField) = [];
        allMice_ROIsEventsAllAmplitudesPerROI.(currField) = [];
        allMice_ROIsEventsAllAmplitudesAllROIs.(currField) = [];

        for animalIndex = 1:length(animalsNames)
            animalField = strrep(animalsNames(animalIndex),' ','');
            animalField = strrep(animalField, '-', '');
            perMouse_ROIsEventsAvgAmplitudes.(char(animalsNamesFields(animalIndex))).(currField) = [];
            perMouse_ROIsEventsAmplitudesPerLearningStage.(char(animalsNamesFields(animalIndex))).(currField) = [];
        end
    end
   
    for animalIndex = 1:length(experimentsDirectories)
        animalField = strrep(animalsNames(animalIndex),' ','');
        animalField = strrep(animalField, '-', '');
        allEventsAmplitudesAllStagesPerMouse.(animalField) = [];
    end

    for animalIndex = 1:length(experimentsDirectories)
        currFolder = char(experimentsDirectories(animalIndex));
        currAnimalField = animalsNamesFields(animalIndex);
        % now we load:
        % 1. matrix_eventsCountAllPerTrial: each col is a learning stage,
        % each row is an ROI, each cell contains #events/trial per this ROI
        % 2. matrix_eventsCountAllPerTrial: same but for average amp for
        % all events per each ROI
        % 3. eventsAllAmplitudesPerROI which has 3 substructs (for each
        % learning stage) and in each we have a struct with tables, each
        % cell will have a table with all the events' details for this ROI
        % 4. eventsAllAmplitudesPerAnimal_AllROIs for each learning stage we have *all* the events amplitude for all the ROIs  
        load(fullfile(currFolder, 'workspace.mat'), 'matrix_eventsCountAllPerTrial', 'matrix_eventsAmplitudesAverageAll', 'roiActivityNames', 'eventsAllAmplitudesPerROI', 'eventsAllAmplitudesPerAnimal_AllROIs');
        close all;
        allEventsPerCurrMouse = []; % save all events per mouse to later normalize
        for learningStageIndex = 1:learningStagesCount
            currField = char(experimentsLabels(learningStageIndex));
            curAnimalEventsCurrLearningStage = eventsAllAmplitudesPerAnimal_AllROIs.(currField);
            perMouse_ROIsEventsAmplitudesPerLearningStage.(currAnimalField).(currField) = eventsAllAmplitudesPerAnimal_AllROIs.(currField);
            allMice_ROIsEventsPerTrial.(currField) = ...
                [allMice_ROIsEventsPerTrial.(currField); matrix_eventsCountAllPerTrial(:, learningStageIndex)];
            allMice_ROIsEventsAvgAmplitudes.(currField) = ... 
                [allMice_ROIsEventsAvgAmplitudes.(currField); matrix_eventsAmplitudesAverageAll(:, learningStageIndex)];
            perMouse_ROIsEventsAvgAmplitudes.(char(animalsNamesFields(animalIndex))).(currField) = matrix_eventsAmplitudesAverageAll(:, learningStageIndex);
            allMice_ROIsEventsAllAmplitudesPerROI.(currField) = [allMice_ROIsEventsAllAmplitudesPerROI.(currField), eventsAllAmplitudesPerROI.(currField)];
            allMice_ROIsEventsAllAmplitudesAllROIs.(currField) = [allMice_ROIsEventsAllAmplitudesAllROIs.(currField); eventsAllAmplitudesPerAnimal_AllROIs.(currField)];
            allEventsPerCurrMouse = [allEventsPerCurrMouse; curAnimalEventsCurrLearningStage];
            matrix_avgAmpAllROIsAllEventsPerMouse(animalIndex, learningStageIndex) = mean(curAnimalEventsCurrLearningStage)
        end

        % save all events for all stages per mouse, for later use
        allEventsAmplitudesAllStagesPerMouse.(currAnimalField) = allEventsPerCurrMouse;
        currMeanAmpPerMouse = mean(allEventsPerCurrMouse);
        for learningStageIndex = 1:learningStagesCount
            currField = char(experimentsLabels(learningStageIndex));
            currAllEvents = perMouse_ROIsEventsAmplitudesPerLearningStage.(currAnimalField).(currField);
            largeEventsCount = sum(currAllEvents>currMeanAmpPerMouse);
            largeEventsPerc = largeEventsCount/length(currAllEvents); 
            matrix_largeEventsPercentagePerMouse(animalIndex, learningStageIndex) = largeEventsPerc;
        end
    end
 
    f_boxplots = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile; hold on;
    titleP = "large events % throughout learning (events per ROI)";
    coloredBoxTile(matrix_largeEventsPercentagePerMouse, currColors, experimentsLabels, titleP);
    mysave(f_boxplots, [folderPath, '/f_boxplots']); 

    % plot histograms of events' amplitude per ROI - all ROIs
    f_histograms = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.beginner, 'Normalization','probability',FaceColor=currColors(1, :), BinWidth=0.05);
    title("beginner events all ROIs all events"); xlabel("df/f"); ylabel("probability");
    nexttile;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.middle, 'Normalization','probability',FaceColor=currColors(2, :), BinWidth=0.05);
    title("middle events all ROIs all events"); xlabel("df/f"); ylabel("probability");
    nexttile;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.expert, 'Normalization','probability',FaceColor=currColors(3, :), BinWidth=0.05);
    title("expert events all ROIs all events"); xlabel("df/f"); ylabel("probability");
    nexttile; hold on;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.beginner, 'Normalization','probability',FaceColor=currColors(1, :), BinWidth=0.05);
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.middle, 'Normalization','probability',FaceColor=currColors(2, :), BinWidth=0.05);
    title("beginner vs middle events all ROIs all events"); xlabel("df/f"); ylabel("probability");
    legend(["beginner" "middle"]);
    nexttile; hold on;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.beginner, 'Normalization','probability',FaceColor=currColors(1, :), BinWidth=0.05);
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.expert, 'Normalization','probability',FaceColor=currColors(3, :), BinWidth=0.05);
    title("beginner vs expert events all ROIs all events"); xlabel("df/f"); ylabel("probability");
    legend(["beginner" "expert"]);
    
    allAmplitudes = [allMice_ROIsEventsAllAmplitudesAllROIs.beginner; allMice_ROIsEventsAllAmplitudesAllROIs.middle; allMice_ROIsEventsAllAmplitudesAllROIs.expert];
    meanAmp = mean(allAmplitudes);
    nexttile; hold on;
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.beginner, 'Normalization','probability',FaceColor=currColors(1, :), BinWidth=0.05);
    histogram(allMice_ROIsEventsAllAmplitudesAllROIs.expert, 'Normalization','probability',FaceColor=currColors(3, :), BinWidth=0.05);
    title("beginner vs expert events all ROIs all events > mean amplitude"); xlabel("df/f"); ylabel("probability");
    legend(["beginner" "expert"]);
    xlim([meanAmp max(allAmplitudes)]);
    ylim([0 0.04]);

    percentage_aboveMeanAmp(1) = sum(allMice_ROIsEventsAllAmplitudesAllROIs.beginner>meanAmp)/length(allMice_ROIsEventsAllAmplitudesAllROIs.beginner);
    percentage_aboveMeanAmp(2) = sum(allMice_ROIsEventsAllAmplitudesAllROIs.middle>meanAmp)/length(allMice_ROIsEventsAllAmplitudesAllROIs.middle);
    percentage_aboveMeanAmp(3) = sum(allMice_ROIsEventsAllAmplitudesAllROIs.expert>meanAmp)/length(allMice_ROIsEventsAllAmplitudesAllROIs.expert);
    nexttile;
    coloredBarTile(percentage_aboveMeanAmp, currColors, experimentsLabels, "% events > mean amp", "% of events above mean amplitude");
    ylim([0 0.5]);
   
    ROIsCount = length(allMice_ROIsEventsAllAmplitudesPerROI.beginner);
    percentages_above_meanAmp = nan(learningStagesCount, ROIsCount);
    for ROIIndex = 1:ROIsCount
        for learningStageIndex = 1:learningStagesCount
            currField = char(experimentsLabels(learningStageIndex));
            events.(currField) = [];
            events.(currField) = cell2mat(allMice_ROIsEventsAllAmplitudesPerROI.(currField)(ROIIndex));
            percentages_above_meanAmp(learningStageIndex, ROIIndex) = sum(events.(currField)>meanAmp)/length(events.(currField));
        end
        [h p(ROIIndex)] = ttest2(events.beginner, events.expert);
    end
    nexttile; hold on;
    coloredBoxTile_noDataLabels(percentages_above_meanAmp', currColors, experimentsLabels, "% of events per ROI > mean amplitude");
    [h,p] = ttest(percentages_above_meanAmp(1, :), percentages_above_meanAmp(3, :)); 

    mysave(f_histograms, [folderPath, '/f_histograms']); close all;

    % check how many ROIs increased/decreased their average activity
    % (average of all events) and to what ratio. 
    % the _sig only keeps the ROIs with *significant* change in overall
    % activity of all events.
    increase_ratios = nan(1, ROIsCount);
    decrease_ratios = nan(1, ROIsCount);
    increase_ratios_sig = nan(1, ROIsCount);
    decrease_ratios_sig = nan(1, ROIsCount);
    nochange_ratios_sig = nan(1, ROIsCount);

    for ROIIndex = 1:ROIsCount
        events_beginner = cell2mat(allMice_ROIsEventsAllAmplitudesPerROI.beginner(ROIIndex));
        events_expert = cell2mat(allMice_ROIsEventsAllAmplitudesPerROI.expert(ROIIndex));
        meanAmp_beginner = mean(events_beginner);
        meanAmp_expert = mean(events_expert);
        if meanAmp_beginner>meanAmp_expert
            decrease_ratios(ROIIndex) = meanAmp_expert/meanAmp_beginner;
        elseif meanAmp_beginner<meanAmp_expert
            increase_ratios(ROIIndex) = meanAmp_expert/meanAmp_beginner;
        end
        [h p] = ttest2(events_beginner, events_expert);
        if h %if the difference is significant
            if meanAmp_beginner>meanAmp_expert
                decrease_ratios_sig(ROIIndex) = meanAmp_expert/meanAmp_beginner;
            elseif meanAmp_beginner<meanAmp_expert
                increase_ratios_sig(ROIIndex) = meanAmp_expert/meanAmp_beginner;
            end
        else % else if the change was not significant save this ratio for later use
            nochange_ratios_sig(ROIIndex) = meanAmp_expert/meanAmp_beginner;
        end
    end
    

    %% plot the increased/decreased ratios for ROIs with significant chane
    % in events' amplitudes
    color_increase = [153 217 234]/250;
    color_decrease = [195 195 195]/250;
    color_nochange = [239 228 176]/250;
    allcolors = [color_increase; color_decrease; color_nochange];
    f_ratioschange = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile; hold on;
    dataBox = nan(ROIsCount, 2);
    dataBox(:, 1) = increase_ratios_sig';
    dataBox(:, 2) = decrease_ratios_sig';
    dataBox(:, 3) = nochange_ratios_sig';
    boxplot(dataBox, 'Widths', 0.5);
    % color the box plots based on the colors for
    % increase,decrease,nochange
    h = findobj(gca, 'Tag', 'Box');
    xData = cell2mat(get(h, 'XData'));
    [~, sortIdx] = sort(xData);
    for i = 1:numel(h)
        patch(get(h(sortIdx(i)), 'XData'), get(h(sortIdx(i)), 'YData'), allcolors(i, :), 'FaceAlpha', 0.6);
    end
    increase_count_sig = sum(isfinite(increase_ratios_sig));
    decrease_count_sig = sum(isfinite(decrease_ratios_sig));
    nochange_count_sig = ROIsCount - increase_count_sig - decrease_count_sig;
    y = [increase_count_sig/ROIsCount decrease_count_sig/ROIsCount nochange_count_sig/ROIsCount];
    % Create a stacked bar plot (multicolor bar)
    ba = bar(4, y,'stacked', 'FaceColor','flat');
    ba(1).CData = color_increase;
    ba(2).CData = color_decrease;
    ba(3).CData = color_nochange;
    xticks(1:4); 
    xlabel1 = string(sprintf('increase #ROIs = %d', increase_count_sig));
    xlabel2 = string(sprintf('decrease #ROIs = %d', decrease_count_sig));
    xlabel3 = string(sprintf('no change #ROIs = %d', nochange_count_sig));
    xlabel4 = "ratios";
    xticklabels({xlabel1, xlabel2, xlabel3, xlabel4});
    title(["ratios of increase / decrease average amplitude of all events per ROI", "only showing significant changes"]);
    ylabel('ratio'); 
    xlim([0 5]);
    nexttile; hold on;
    bar(1, mean(increase_ratios_sig, 'omitnan'), 'FaceColor', color_increase, 'EdgeColor', 'b');
    scatter(1, increase_ratios_sig,'k', 'o');
    bar(2, mean(decrease_ratios_sig, 'omitnan'), 'FaceColor', color_decrease, 'EdgeColor', 'b');
    scatter(2, decrease_ratios_sig,'k', 'o');
    bar(3, mean(nochange_ratios_sig, 'omitnan'), 'FaceColor', color_nochange, 'EdgeColor', 'b');
    scatter(3, nochange_ratios_sig,'k', 'o');
    ba = bar(4, y,'stacked', 'FaceColor','flat');
    ba(1).CData = color_increase;
    ba(2).CData = color_decrease;
    ba(3).CData = color_nochange;
    xticks(1:4); 
    xlabel1 = string(sprintf('increase #ROIs = %d', increase_count_sig));
    xlabel2 = string(sprintf('decrease #ROIs = %d', decrease_count_sig));
    xlabel3 = string(sprintf('no change #ROIs = %d', nochange_count_sig));
    xlabel4 = "ratios";
    xticklabels({xlabel1, xlabel2, xlabel3, xlabel4});
    title(["ratios of increase / decrease average amplitude of all events per ROI", "only showing significant changes"]);
    ylabel('ratio'); 
    xlim([0 5]);
    nexttile; hold on;
    boxplot(dataBox, 'Widths', 0.5);
    h = findobj(gca, 'Tag', 'Box');
    % Get the X-coordinates of the boxes
    xData = cell2mat(get(h, 'XData'));
    % Sort the handles based on X-coordinates
    [~, sortIdx] = sort(xData);
    % Set the fill color of the boxes in the correct order
    for i = 1:numel(h)
        patch(get(h(sortIdx(i)), 'XData'), get(h(sortIdx(i)), 'YData'), allcolors(i, :), 'FaceAlpha', 0.6);
    end
    xticklabels({xlabel1, xlabel2, xlabel3}); 
    nexttile; hold on;
    ba = bar(4, y,'stacked', 'FaceColor','flat');
    ba(1).CData = color_increase;
    ba(2).CData = color_decrease;
    ba(3).CData = color_nochange;
    ylim([0 1.1]);
    nexttile; hold on;
    bar(1, mean(increase_ratios_sig, 'omitnan'), 'FaceColor', color_increase, 'EdgeColor', 'b');
    scatter(1, increase_ratios_sig,'k', 'o');
    bar(2, mean(decrease_ratios_sig, 'omitnan'), 'FaceColor', color_decrease, 'EdgeColor', 'b');
    scatter(2, decrease_ratios_sig,'k', 'o');
    bar(3, mean(nochange_ratios_sig, 'omitnan'), 'FaceColor', color_nochange, 'EdgeColor', 'b');
    scatter(3, nochange_ratios_sig,'k', 'o');
    xticks(1:3); 
    xticklabels({xlabel1, xlabel2, xlabel3}); 
    mysave(f_ratioschange, [folderPath, '/f_ratios_change']); close all;
    close all;

    % find mean amplitude to divide the data to two halfs
    meanAmplitude = mean(allAmplitudes);
    color_small = [0.78 0.78 0.78]; 
    color_large = [0.704 0.656 0.884]; 

    eventsClusters = ["small" "large"];
    % here we save for each kind of event the percentage of occurance in
    % each ROI in each training session. the rows are the training sessions
    % and the columns are the ROIs
    % so each cell will have the percentage of small/medium/large events
    % that a specific ROI had in this training session
    eventsPercentagesMatrices.small = nan(learningStagesCount, ROIsCount);
    eventsPercentagesMatrices.large = nan(learningStagesCount, ROIsCount);
    sig_ratio_change.small = nan(1, ROIsCount);
    sig_ratio_change.large = nan(1, ROIsCount);
    oneSided_ratio_change.small = nan(1, ROIsCount);
    oneSided_ratio_change.large = nan(1, ROIsCount);

    f_eventsPercentages = figure('Position', [100, 100, 1500, 1000]); hold on;
    hold on;
    % in order to color each of the bars in a different color based on the
    % clustering (small,medium,large) and still be able to do normalization
    % with probability i used the NaN fillers
    nexttile; hold on;
    fitted_smallEvents = nan(1, length(allAmplitudes));
    fitted_smallEvents(1:sum(allAmplitudes<=meanAmplitude)) = allAmplitudes(allAmplitudes<=meanAmplitude);
    fitted_largeEvents = nan(1, length(allAmplitudes));
    fitted_largeEvents(1:sum(allAmplitudes>meanAmplitude)) = allAmplitudes(allAmplitudes>meanAmplitude);
    histogram(fitted_smallEvents, 'Normalization', 'probability', FaceColor=color_small, BinWidth=0.05);
    histogram(fitted_largeEvents, 'Normalization', 'probability', FaceColor=color_large, BinWidth=0.05);
    titleP = ["histogram of all events for all ROIs divided", "by < mean, > mean"];
    title(titleP); xlabel("df/f"); ylabel("probability");
    legend(eventsClusters);

    for ROIIndex = 1:ROIsCount
        currSmall.beginner = [];
        currSmall.middle = [];
        currSmall.expert = [];
        currLarge.beginner = [];
        currLarge.middle = [];
        currLarge.expert = [];

        for learningStageIndex = 1:learningStagesCount
            currField = char(experimentsLabels(learningStageIndex));
            currEvents = cell2mat(allMice_ROIsEventsAllAmplitudesPerROI.(currField)(ROIIndex));
            currSmall.(currField) = currEvents(currEvents<=meanAmplitude);
            currLarge.(currField) = currEvents(currEvents>meanAmplitude);
            eventsPercentagesMatrices.small(learningStageIndex, ROIIndex) = length(currSmall.(currField))/length(currEvents);
            eventsPercentagesMatrices.large(learningStageIndex, ROIIndex) = length(currLarge.(currField))/length(currEvents);
        end

        % compare the *change* in ratio of small events if the difference
        % between them is significant
        if ~isempty(currSmall.beginner) && ~isempty(currSmall.expert)
            [h p] = ttest2(currSmall.beginner, currSmall.expert);
            if h==1 % if the difference in the events is significant
                % add the ratio of *change in ratio* of small events to a
                % matrice
                sig_ratio_change.small(ROIIndex) = eventsPercentagesMatrices.small(3, ROIIndex)/eventsPercentagesMatrices.small(1, ROIIndex);
%             else
%                 sig_ratio_change.small(ROIIndex) = -1;
            end
        % if the expert has events but the beginner doesn't, save the expert ratio in this array
        elseif isempty(currSmall.beginner) && ~isempty(currSmall.expert) 
            oneSided_ratio_change.small(ROIIndex) = eventsPercentagesMatrices.small(3, ROIIndex);
        % if the beginner has events but the expert doesn't, save the
        % minus value of the ratio of the beginner in this array so we know
        % when is the ratio a result of beginner events and when it is a
        % result of expert events (positive vs negative values of ratios)
        elseif ~isempty(currSmall.beginner) && isempty(currSmall.expert)
            oneSided_ratio_change.small(ROIIndex) = -eventsPercentagesMatrices.small(1, ROIIndex);
        end
        

        if ~isempty(currLarge.beginner) && ~isempty(currLarge.expert)
            [h p] = ttest2(currLarge.beginner, currLarge.expert);
            if h==1 % if the difference in the events is significant
                % add the ratio of *change in ratio* of small events to a
                % matrice
                sig_ratio_change.large(ROIIndex) = eventsPercentagesMatrices.large(3, ROIIndex)/eventsPercentagesMatrices.large(1, ROIIndex);
%             else
%                 sig_ratio_change.large(ROIIndex) = -1;
            end
        elseif isempty(currSmall.beginner) && ~isempty(currSmall.expert) 
            oneSided_ratio_change.large(ROIIndex) = eventsPercentagesMatrices.large(3, ROIIndex);
        elseif ~isempty(currSmall.beginner) && isempty(currSmall.expert)
            oneSided_ratio_change.large(ROIIndex) = -eventsPercentagesMatrices.large(1, ROIIndex);
     
        end    
    end

    nexttile; hold on;
    data = nan(ROIsCount, 2);
    data(:, 1) = sig_ratio_change.small';
    data(:, 2) = sig_ratio_change.large';
    titleP = ["ratio of change in ratio of events for each cluster per ROI", "only showing changes per ROI that had a significant difference", "in the amplitude of all events belonging to the specific cluster", "beginner vs expert"];
    coloredBoxTile_withMean(data, [color_small;color_large], eventsClusters, titleP);
    nexttile; hold on;
    coloredBoxTile_noDataLabels_withMean(data, [color_small;color_large], eventsClusters, titleP);

    % in these 3 figures we see the change in percentage of each type of
    % event (small,medium,large) for each ROI throughout sessions.
    xdata = 1:learningStagesCount;
    nexttile; hold on;
    meandata = mean(eventsPercentagesMatrices.small, 2)';
    plotMeanWithSEM(eventsPercentagesMatrices.small', xdata, meandata, color_small, ROIsCount, "% small events", []);
    ylim([0.25 0.75]); xticks(1:3); xticklabels(experimentsLabels); xlim([1 3]);
    nexttile; hold on;
    meandata = mean(eventsPercentagesMatrices.large, 2)';
    plotMeanWithSEM(eventsPercentagesMatrices.large', xdata, meandata, color_large, ROIsCount, "% large events", []);
    ylim([0.25 0.75]); xticks(1:3); xticklabels(experimentsLabels); xlim([1 3]);

    mysave(f_eventsPercentages, [folderPath, '/f_percentages']); close all;
    close all;

    save(fullfile(folderPath, 'workspace.mat'));



    for learningStageIndex = 1:learningStagesCount
        dataBox_eventsCount(:, learningStageIndex) = allMice_ROIsEventsPerTrial.(char(experimentsLabels(learningStageIndex)));
        dataBox_eventsAmp(:, learningStageIndex) = allMice_ROIsEventsAvgAmplitudes.(char(experimentsLabels(learningStageIndex)));
    end

    f1 = figure('Position', [100, 100, 1250, 800]);
    nexttile; hold on;
    titleP = "# events per ROI across days, all animals";
    coloredBoxTile_noDataLabels(dataBox_eventsCount, currColors, experimentsLabels, titleP);
    nexttile; hold on;
    titleP = "events average amplitude per ROI across days, all animals";
    coloredBoxTile_noDataLabels(dataBox_eventsAmp, currColors, experimentsLabels, titleP);
   
    eventsCountIncrease = 0; eventsCountDecrease = 0;
    ampCountIncrease = 0; ampCountDecrease = 0;
    roisCount = size(dataBox_eventsCount, 1);
    for roiIndex = 1:roisCount
        if dataBox_eventsCount(roiIndex, 3) > dataBox_eventsCount(roiIndex, 1)
            eventsCountIncrease = eventsCountIncrease + 1;
        else
            eventsCountDecrease = eventsCountDecrease + 1;
        end
        if dataBox_eventsAmp(roiIndex, 3) > dataBox_eventsAmp(roiIndex, 1)
            ampCountIncrease = ampCountIncrease + 1;
        else
            ampCountDecrease = ampCountDecrease + 1;
        end
    end

    f2 = figure; 
    nexttile; 
    dataBar_count = [eventsCountIncrease/roisCount, eventsCountDecrease/roisCount];
    bar(dataBar_count);
    title("% of ROIs with change in # events per trial - beginner vs expert");
    xticks(1:2);
    xticklabels({'% increased', '% decreased'});
    nexttile; 
    dataBar_amp = [ampCountIncrease/roisCount, ampCountDecrease/roisCount];
    bar(dataBar_amp);
    title("% of ROIs with change in average amplitude per event - beginner vs expert");
    xticks(1:2);
    xticklabels({'% increased', '% decreased'});

    mysave(f1, [folderPath, '/f1_eventsCountAmpPerROI']);
    mysave(f2, [folderPath, '/f1_eventsChangePerROI']);

    f_allmice_eventsCount = figure('Position', [100, 100, 2500, 2000]); hold on;
    f_allmice_eventsAmp = figure('Position', [100, 100, 2500, 2000]); hold on;
    currROIIndex = 1; currRangeRight = 1; 
    for mouseIndex = 1:length(experimentsDirectories)
        % how many ROIs were in each hemi in this mouse?
        rightHemi = hemiTreesROIsIndexes(mouseIndex, 1);
        leftHemi = hemiTreesROIsIndexes(mouseIndex, 2);
        % what is the range in the total matrix of all ROIs that are
        % specific for these hemi trees in this mouse
        currRangeRight = [currROIIndex:currROIIndex+rightHemi-1];
        currRangeLeft = [max(currRangeRight)+1:max(currRangeRight)+leftHemi];
        for learningStageIndex = 1:learningStagesCount
            curr_right_dataBox_eventsCount(:, learningStageIndex) = dataBox_eventsCount(currRangeRight, learningStageIndex);
            curr_left_dataBox_eventsCount(:, learningStageIndex) = dataBox_eventsCount(currRangeLeft, learningStageIndex);
            curr_right_dataBox_eventsAmp(:, learningStageIndex) = dataBox_eventsAmp(currRangeRight, learningStageIndex);
            curr_left_dataBox_eventsAmp(:, learningStageIndex) = dataBox_eventsAmp(currRangeLeft, learningStageIndex);
        end
        currROIIndex = rightHemi + leftHemi + currROIIndex;
        
        maxAmps = max(max(curr_right_dataBox_eventsAmp(:)), max(curr_left_dataBox_eventsAmp(:)));
        maxEvents = max(max(curr_right_dataBox_eventsCount(:)), max(curr_left_dataBox_eventsCount(:)));

        figure(f_allmice_eventsCount);
        nexttile; hold on;
        titleP = sprintf("# events per ROI across days - right hemi - %s", animalsNames(mouseIndex));
        coloredBoxTile_noDataLabels(curr_right_dataBox_eventsCount, currColors, experimentsLabels, titleP);
        ylim([0 maxEvents*1.1]);
        nexttile; hold on;
        titleP = sprintf("# events per ROI across days - left hemi - %s", animalsNames(mouseIndex));
        coloredBoxTile_noDataLabels(curr_left_dataBox_eventsCount, currColors, experimentsLabels, titleP);
        ylim([0 maxEvents*1.1]);

        figure(f_allmice_eventsAmp);
        nexttile; hold on;
        titleP = sprintf("events average amplitude per ROI across days - right hemi - %s", animalsNames(mouseIndex));
        coloredBoxTile_noDataLabels(curr_right_dataBox_eventsAmp, currColors, experimentsLabels, titleP);
        ylim([0 maxAmps*1.1]);
        nexttile; hold on;
        titleP = sprintf("events average amplitude per ROI across days - left hemi - %s", animalsNames(mouseIndex));
        coloredBoxTile_noDataLabels(curr_left_dataBox_eventsAmp, currColors, experimentsLabels, titleP);
        ylim([0 maxAmps*1.1]);
        % do the plots
        clear('curr_right_dataBox_eventsCount'); clear('curr_left_dataBox_eventsCount'); 
        clear('curr_right_dataBox_eventsAmp'); clear('curr_left_dataBox_eventsAmp');
    end

    mysave(f_allmice_eventsCount, [folderPath, '/f_allmice_eventsCount_Hemi']);
    mysave(f_allmice_eventsAmp, [folderPath, '/f_allmice_eventsAmp_Hemi']);
    close all;

    save(fullfile(folderPath, 'workspace.mat'));



end