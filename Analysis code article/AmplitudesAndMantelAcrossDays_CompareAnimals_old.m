function AmplitudesAndMantelAcrossDays_CompareAnimals_old

    clc; clear; close all;
    
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run8-4 stages';
    excelPath = 'control animals comparisons.xlsx';
    decayTo = 0.37;
    mantelThr = 0.2;

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);

    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);
    animalsNames = table2array(tableSummaryResults(:, 1));

    % RGB values
    rgbValues = [
        0.0000 0.4470 0.7410;
        0.8500 0.3250 0.0980;
        0.9290 0.6940 0.1250;
        0.4940 0.1840 0.5560;
        0.4660 0.6740 0.1880;
        0.3010 0.7450 0.9330;
        0.6350 0.0780 0.1840;
        0.7800 0.7800 0.7800;
        0.8280 0.9560 0.4360;
        0.8000 0.7640 0.9240;
        0.9800 0.5400 0.5600
    ];
    
    % Number of colors needed, maximum number, so we'd have an rgb color
    % mix for every experiment / animal 
    numColorsNeeded = max(size(experimentsDirectories, 1), size(experimentsDirectories, 2));
    
    % Initialize color array
    c = zeros(numColorsNeeded, 3);
    
    % Assign RGB values based on the given array and fill the rest with random colors
    for i = 1:numColorsNeeded
        if i <= size(rgbValues, 1)
            c(i, :) = rgbValues(i, :);
        else
            c(i, :) = rand(1, 3);
        end
    end

    % define pdf function parameters
    pdfValueX = 0:0.05:3;
    pdfValuesY = [];
    pdfValuesY_latecomponent = [];

    for i=1:length(experimentsLabels)
        all_values_mantel_abovethr.(char(experimentsLabels(i))) = [];
    end

    count_values_mantel_abovethr = zeros(length(experimentsDirectories), length(experimentsLabels));
    count_values_amplitude_abovethrdecay = zeros(length(experimentsDirectories), length(experimentsLabels));

    count_values_mantel_sig05 = zeros(length(experimentsDirectories), length(experimentsLabels));
    count_values_mantel_sig01 = zeros(length(experimentsDirectories), length(experimentsLabels));
    count_values_mantel_sig01_normalizedByTC = zeros(length(experimentsDirectories), length(experimentsLabels));
    percentage_values_mantel_sig01 = zeros(length(experimentsDirectories), length(experimentsLabels));
    totalEvents = zeros(length(experimentsDirectories), length(experimentsLabels));

    allDataAfterDecay = zeros(size(experimentsDirectories, 1), size(experimentsDirectories, 2),length(pdfValueX));
    AUC_lateComponent = zeros(size(experimentsDirectories, 1), size(experimentsDirectories, 2));

    % Set the desired figure width and height in pixels
    figureWidth = 2000;
    figureHeight = 1500;

    % create figures for future use in for loop - amplitudes
    f1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

    % create figures for future use in for loop - mantel
    f1_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4_mantel = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

    f_afterDecay_mean = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f_barsAfterDecay_mean = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f1_afterDecay_all = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

    f_mantel_abovethr_mean = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f_mantel_boxplot = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    
    testfigure = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

    for learningStageIndex = 1:size(experimentsDirectories, 2)

        figure(f1);
        nexttile;

        figure(f1_afterDecay_all);
        nexttile;

        figure(f1_mantel);
        nexttile;

        currExpCount = zeros(size(experimentsDirectories, 1), 1); % for the SEM and figure legends later on

        for expIndex = 1:size(experimentsDirectories, 1)
            
            currentFolder = char(experimentsDirectories(expIndex, learningStageIndex));

            if ~isempty(currentFolder) % some animals don't have baselines
                
                currExpCount(expIndex) = 1; % to use sqrt(currExpCount) for the SEM

                eventsTable = load(fullfile(currentFolder, 'allEventsTable.mat'));
    
                figure(f1);
                hold on;
                pd1 = fitdist(eventsTable.allEventsTable.H,'Kernel','Width', 0.05);
                y1 = pdf(pd1,pdfValueX);
                plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
                pdfValuesY(expIndex, learningStageIndex, :) = y1;

                % find when the peak decays to 0.37
                [maxVal,indexMax] = max(y1);
                thr_decay = maxVal * decayTo;
                firstIndex_after_threshold = find(y1(indexMax:end) < thr_decay, 1) + indexMax - 1;
                lateComponentY1 = y1(firstIndex_after_threshold:end);
                AUC_lateComponent(expIndex, learningStageIndex) = trapz(lateComponentY1);

                paddedArray = nan(1, length(y1));
                paddedArray(firstIndex_after_threshold:end) = lateComponentY1;
                pdfValuesY_latecomponent(expIndex, learningStageIndex, :) = paddedArray;

                figure(f1_afterDecay_all);
                hold on;
                plot(pdfValueX, paddedArray, 'Color', c(expIndex,:), 'LineWidth', 1.5);

                currValuesAboveThrDecay = eventsTable.allEventsTable.H;
                % find the index where for the first time after the peak we
                % have decayed to less than the thr (meaning that the
                % amplitude is higher than this thr df/f)
                index_below_threshold = find(y1(indexMax:end) < thr_decay, 1) + indexMax - 1;
                % then find the value of df/f of this index
                thrValDF = pdfValueX(index_below_threshold);
                % then keep in the currValuesAboveThrDecay only the values
                % of events that have a peak higher than the decayed
                currValuesAboveThrDecay = currValuesAboveThrDecay(currValuesAboveThrDecay>thrValDF);
                % count how many of those events we have in each mouse 
                count_values_amplitude_abovethrdecay(expIndex, learningStageIndex) = length(currValuesAboveThrDecay);

                
                figure(f1_mantel);
                hold on;
                pd1_mantel = fitdist(eventsTable.allEventsTable.MantelOut,'Kernel','Width', 0.05);
                y1_mantel = pdf(pd1_mantel,pdfValueX);
                plot(pdfValueX, y1_mantel, 'Color', c(expIndex,:), 'LineWidth', 1.5);
                pdfValuesY_mantel(expIndex, learningStageIndex, :) = y1_mantel;

                % mantel above threshold
                values_mantel_all = eventsTable.allEventsTable.MantelOut;

                % mantel above threshold
                values_mantel_abovethr = values_mantel_all(values_mantel_all>mantelThr);
                all_values_mantel_abovethr.(char(experimentsLabels(learningStageIndex))) = ...
                 [all_values_mantel_abovethr.(char(experimentsLabels(learningStageIndex))), values_mantel_abovethr(:).'];
                count_values_mantel_abovethr(expIndex, learningStageIndex) = length(values_mantel_abovethr);

                % # significant mantel events above pval<0.05
                values_mantel_abovesig05 = values_mantel_all(eventsTable.allEventsTable.MantelPval<0.05);
                count_values_mantel_sig05(expIndex, learningStageIndex) = length(values_mantel_abovesig05);

                % # significant mantel events above pval<0.05
                values_mantel_abovesig01 = values_mantel_all(eventsTable.allEventsTable.MantelPval<0.01);
                count_values_mantel_sig01(expIndex, learningStageIndex) = length(values_mantel_abovesig01);

                % mantel normalized by trial count
                trialsCount = countTrialsInFolder(currentFolder);
                count_values_mantel_sig01_normalizedByTC(expIndex, learningStageIndex) = count_values_mantel_sig01(expIndex, learningStageIndex)/trialsCount;

                % mantel percentage out of all events
                eventsCount = size(eventsTable.allEventsTable, 1);
                percentage_values_mantel_sig01(expIndex, learningStageIndex) = count_values_mantel_sig01(expIndex, learningStageIndex)/eventsCount;
                
                totalEvents(expIndex, learningStageIndex) = eventsCount;

                all_values_mantel_abovethr.(char(experimentsLabels(learningStageIndex))) = ...
                 [all_values_mantel_abovethr.(char(experimentsLabels(learningStageIndex))), values_mantel_abovethr(:).'];
                count_values_mantel_abovethr(expIndex, learningStageIndex) = length(values_mantel_abovethr);

            else
                AUC_lateComponent(expIndex, learningStageIndex) = nan;
                count_values_mantel_abovethr(expIndex, learningStageIndex) = nan;
                count_values_mantel_sig01(expIndex, learningStageIndex) = nan;
                count_values_mantel_sig01_normalizedByTC(expIndex, learningStageIndex) = nan;
                percentage_values_mantel_sig01(expIndex, learningStageIndex) = nan;
                count_values_mantel_abovethr(expIndex, learningStageIndex) = nan;
                totalEvents(expIndex, learningStageIndex) = nan;
                pdfValuesY_latecomponent(expIndex, learningStageIndex, :) = nan;
            end

        end

        % include in the figure legends only the animals that had a
        % directory for this learning stage
        relevantAnimalsNames = animalsNames(currExpCount==1); 

        % make new tile for next learning stage
        figure(f1);
        title(strcat("amplitudes - ", experimentsLabels(learningStageIndex)));
        legend(relevantAnimalsNames,'FontSize', 20);

        figure(f1_afterDecay_all);
        titleString = strcat("Amplitudes after ", num2str(decayTo), " decay of peak - ", experimentsLabels(learningStageIndex));
        title(titleString);
        legend(relevantAnimalsNames,'FontSize', 20);

        figure(f1_mantel);
        title(strcat("mantel - ", experimentsLabels(learningStageIndex)));
        legend(relevantAnimalsNames,'FontSize', 20);
        xlim([0 1]);

        figure (f2);
        nexttile;
        currpdfValuesY = squeeze(pdfValuesY(:, learningStageIndex, :));
        
        % Calculate the mean and standard deviation along the rows (axis 2)
        meanValues = mean(currpdfValuesY, 1, 'omitnan');
        stdValues = std(currpdfValuesY, 0, 1, 'omitnan'); % Use 0 for population standard deviation, 1 for sample standard deviation
        plot(pdfValueX, meanValues, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        % Calculate the Standard Error of the Mean (SEM)
        sem = stdValues / sqrt(sum(currExpCount));

        
        % data after peak value only, to compare the decays
        [maxVal,indexMax] = max(meanValues);

    
        % Create a shaded region representing the Standard Error of the Mean
        hold on; % To overlay the fill plot on the same figure
        
        % Ensure that pdfValueX, meanValues + sem, and meanValues - sem have the same length
        if numel(pdfValueX) ~= numel(meanValues + sem) || numel(pdfValueX) ~= numel(meanValues - sem)
            % If pdfValueX has different length, adjust or interpolate it to match the other vectors
            pdfValueX = linspace(min(pdfValueX), max(pdfValueX), numel(meanValues));
        end
        
        x2 = [pdfValueX, fliplr(pdfValueX)];
        inbetween = [meanValues + sem, fliplr(meanValues - sem)];
        colorRGB = c(learningStageIndex, :);

        fill(x2, inbetween, colorRGB, 'FaceAlpha', 0.3);
        ylim([0 max(currpdfValuesY(:))]);
        title(experimentsLabels(learningStageIndex));
        
        figure(f3);
        plot(pdfValueX, meanValues, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        hold on; % To overlay the fill plot on the same figure
        % the handle visibility is for later to not need to label the filled area in the legend
        % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
        fill(x2, inbetween, colorRGB, 'FaceAlpha', 0.3,'HandleVisibility','off'); 
        ylim([0 max(currpdfValuesY(:))]);

        figure(f4);
        plot(pdfValueX, meanValues, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        

        % find the data after the graph has decayed to 0.37 of the peak
        % value
        currpdfValuesY_latecomponent = squeeze(pdfValuesY_latecomponent(:, learningStageIndex, :));
        mean_latecomponent = mean(currpdfValuesY_latecomponent, 'omitnan');
        figure(testfigure);
        title('mean_latecomponent new figure');
        plot(pdfValueX, mean_latecomponent, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;

        thr_decay = maxVal * 0.37;
        indices_below_threshold = find(meanValues(indexMax+1:end) < thr_decay);
        currStartingIndexDecay = indices_below_threshold(1)+indexMax;
        meanStartingIndexDecay(learningStageIndex) = currStartingIndexDecay;
        meanDataAfterDecay037.(char(experimentsLabels(learningStageIndex))) = meanValues(currStartingIndexDecay:end);
        
        figure(f_afterDecay_mean);
        plot(pdfValueX(currStartingIndexDecay:end), meanDataAfterDecay037.(char(experimentsLabels(learningStageIndex))), 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;

        figure (f2_mantel);
        nexttile;
        currpdfValuesY_mantel = squeeze(pdfValuesY_mantel(:, learningStageIndex, :));

        % Calculate the mean and standard deviation along the rows (axis 2)
        meanValues_mantel = mean(currpdfValuesY_mantel, 1, 'omitnan');
        stdValues_mantel = std(currpdfValuesY_mantel, 0, 1, 'omitnan'); % Use 0 for population standard deviation, 1 for sample standard deviation
        plot(pdfValueX, meanValues_mantel, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        % Calculate the Standard Error of the Mean (SEM)
        sem_mantel = stdValues_mantel / sqrt(sum(currExpCount));

        % Create a shaded region representing the Standard Error of the Mean
        hold on; 
        % Ensure that pdfValueX, meanValues + sem, and meanValues - sem have the same length
        if numel(pdfValueX) ~= numel(meanValues + sem_mantel) || numel(pdfValueX) ~= numel(meanValues - sem_mantel)
            % If pdfValueX has different length, adjust or interpolate it to match the other vectors
            pdfValueX = linspace(min(pdfValueX), max(pdfValueX), numel(meanValues_mantel));
        end
        
        x2 = [pdfValueX, fliplr(pdfValueX)];
        inbetween_mantel = [meanValues_mantel + sem_mantel, fliplr(meanValues_mantel - sem_mantel)];
        colorRGB = c(learningStageIndex, :);

        fill(x2, inbetween_mantel, colorRGB, 'FaceAlpha', 0.3);
        ylim([0 max(currpdfValuesY_mantel(:))]);
        title(experimentsLabels(learningStageIndex));
        xlim([0 1]);
        
        figure(f3_mantel);
        plot(pdfValueX, meanValues_mantel, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        hold on; % To overlay the fill plot on the same figure
        % the handle visibility is for later to not need to label the filled area in the legend
        % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
        fill(x2, inbetween_mantel, colorRGB, 'FaceAlpha', 0.3,'HandleVisibility','off'); 
        ylim([0 max(currpdfValuesY_mantel(:))]);
        xlim([0 1]);

        figure(f4_mantel);
        plot(pdfValueX, meanValues_mantel, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        xlim([0 1]);
       
    end

    figure(f3);
    legend(experimentsLabels,'FontSize', 20);
    title('mean and SEM for all animals - amplitudes');

    figure(f4);
    legend(experimentsLabels,'FontSize', 20);
    title('mean for all animals - amplitudes');

    figure(f3_mantel);
    legend(experimentsLabels,'FontSize', 20);
    title('mean and SEM for all animals - mantel');

    figure(f4_mantel);
    legend(experimentsLabels,'FontSize', 20);
    title('mean for all animals - mantel');

    figure(f_afterDecay_mean);
    legend(experimentsLabels,'FontSize', 20);
    titleString = strcat("Amplitude decay for all animals - after ", num2str(decayTo), " of the peak");
    title(titleString);

    %% area under the curve for the decay 
    % Step 1: Calculate the area under the curve for each field
    fields = fieldnames(meanDataAfterDecay037);
    numFields = numel(fields);
    areas = zeros(numFields, 1);
    
    for i = 1:numFields
        fieldData = meanDataAfterDecay037.(fields{i});
        areas(i) = trapz(fieldData);
    end
    
    


    figure; hold on;
    for i=1:4
        curr = squeeze(pdfValuesY_latecomponent(:, i, :));
        for j=1:size(curr, 1)
            % Replace NaN with zeros
            data_with_zeros = curr(j, :);
            data_with_zeros(isnan(data_with_zeros)) = 0;
            
            % Calculate the area under the curve using trapz
            areasNew(j, i) = trapz(data_with_zeros);
        end
    end

    bp = boxplot(areasNew, 'Labels', experimentsLabels, 'Widths', 0.6);
    ylabel('Area under the curve');
    title('Area under the curve after peak for all animals - pdfValuesY_latecomponent');
    
    numBoxes = size(areasNew, 2);
    
    hold on;
    for i = 1:numBoxes
        boxColorsIdx = i; % Index for selecting box color
        scatter(ones(size(areasNew, 1), 1) * i, areasNew(:, i), 30, c(i, :), 'filled');
    end
    hold off;
    
    % Customize the box plot colors
    for i = 1:numBoxes
        set(bp(:, i), 'Color', c(i, :));
    end
    




       

    f_BoxPlotAfterDecay_all = figure;

    bp = boxplot(AUC_lateComponent, 'Labels', experimentsLabels, 'Widths', 0.6);
    xlabel('Learning stage');
    ylabel('Area under the curve');
    title('Area under the curve after peak for all animals');
    
    numBoxes = size(AUC_lateComponent, 2);
    
    hold on;
    for i = 1:numBoxes
        boxColorsIdx = i; % Index for selecting box color
        scatter(ones(size(AUC_lateComponent, 1), 1) * i, AUC_lateComponent(:, i), 30, c(i, :), 'filled');
    end
    hold off;
    
    % Customize the box plot colors
    for i = 1:numBoxes
        set(bp(:, i), 'Color', c(i, :));
    end
    
    
    f_BoxPlotAfterDecay_all_mean = figure;

    bp = boxplot(AUC_lateComponent, 'Labels', experimentsLabels, 'Widths', 0.6);
    ylabel('Area under the curve');
    title('Area under the curve [late component] for all animals - mean instead of median');
    
    numBoxes = size(AUC_lateComponent, 2);
    
    hold on;
    for i = 1:numBoxes
        boxColorsIdx = i; % Index for selecting box color
        scatter(ones(size(AUC_lateComponent, 1), 1) * i, AUC_lateComponent(:, i), 30, c(i, :), 'filled');
    end
    
    % Hide median lines
    h = findobj(gca, 'Tag', 'Median');
    set(h, 'Visible', 'off');
    
    % Calculate means with 'omitnan'
    means = mean(AUC_lateComponent, 'omitnan');
    x_positions = 1:numBoxes;
    positions = x_positions;
    
    % Plot means as black horizontal lines within each box
    for i = 1:numBoxes
        boxLower = quantile(AUC_lateComponent(:, i), 0.25);
        boxUpper = quantile(AUC_lateComponent(:, i), 0.75);
        line([x_positions(i) - 0.2, x_positions(i) + 0.2], [means(i), means(i)], 'Color', 'k', 'LineWidth', 2);
        line([x_positions(i), x_positions(i)], [boxLower, boxUpper], 'Color', c(i, :), 'LineWidth', 2);
    end
    
    hold off;
    
    set(gca, 'XTick', positions);
    set(gca, 'XTickLabel', experimentsLabels);
    
    % Customize the box plot colors
    for i = 1:numBoxes
        set(bp(:, i), 'Color', c(i, :));
    end

    
    numFields = size(AUC_lateComponent, 2);
    p_values_matrix = zeros(numFields, numFields);
    
    for i = 1:numFields
        for j = 1:numFields
            if i == j
                % Diagonal elements, set to NaN since you're comparing the same field
                p_values_matrix(i, j) = NaN;
            else
                % Perform the Mann-Whitney U test for different fields
                [p_mannwhitney, h_mannwhitney, stats_mannwhitney] = ranksum(AUC_lateComponent(:, i), AUC_lateComponent(:, j));
                p_values_matrix(i, j) = p_mannwhitney;
            end
        end
    end

    disp('Matrix of p-values from Mann-Whitney U test:');
    disp(p_values_matrix);
    

    % Get the field names of the structure "all_values_mantel_abovethr"
    fieldNames = fieldnames(all_values_mantel_abovethr);
    
    % Create a figure for the box plots
    f_boxMantel = figure;
    
    % Initialize a cell array to store data points for each field
    dataPoints = cell(1, length(fieldNames));
    
    % Draw box plots for each field and store data points
    for i = 1:length(fieldNames)
        data = all_values_mantel_abovethr.(fieldNames{i});
        numDataPoints = length(data);
        
        % Create a vector of indices for grouping the boxes
        groupIndices = repmat(i, 1, numDataPoints);
        
        % Draw a box plot for the current field with custom color
        bp = boxplot(data, groupIndices, 'Positions', i, 'Colors', c(i, :), 'Widths', 0.5, 'Symbol', 'r+');
        
        % Customize the appearance of the box plot
        set(bp, 'LineWidth', 1.5);
        
        % Store data points for the current field
        dataPoints{i} = data;
        
        % Add some space between each box plot
        hold on;
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values above 0.2');
    ylabel('mantel values');


    % with data points
    f_boxMantel_datapoints = figure;
    
    % Initialize a cell array to store data points for each field
    dataPoints = cell(1, length(fieldNames));
    
    % Draw box plots for each field and store data points
    for i = 1:length(fieldNames)
        data = all_values_mantel_abovethr.(fieldNames{i});
        numDataPoints = length(data);
        
        % Create a vector of indices for grouping the boxes
        groupIndices = repmat(i, 1, numDataPoints);
        
        % Draw a box plot for the current field with custom color
        bp = boxplot(data, groupIndices, 'Positions', i, 'Colors', c(i, :), 'Widths', 0.5, 'Symbol', 'r+');
        
        % Customize the appearance of the box plot
        set(bp, 'LineWidth', 1.5);
        
        % Store data points for the current field
        dataPoints{i} = data;
        
        % Add some space between each box plot
        hold on;
    end
    % Add data points on top of the box plots
    for i = 1:length(fieldNames)
        data = dataPoints{i};
        numDataPoints = length(data);
        positions = repmat(i, 1, numDataPoints);
        
        scatter(positions, data, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(i, :), 'SizeData', 25);
    end
    
    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values above 0.2');
    ylabel('mantel value');

    % Adjust the figure layout
    box off;

    % Create a figure for the box plots
    f_boxMantelWidths = figure;
    
    % Calculate the maximum number of data points among all fields
    maxDataPoints = max(cellfun(@numel, struct2cell(all_values_mantel_abovethr)));
    
    % Initialize a cell array to store data points for each field
    dataPoints = cell(1, length(fieldNames));
    
    % Draw box plots for each field and store data points
    for i = 1:length(fieldNames)
        data = all_values_mantel_abovethr.(fieldNames{i});
        numDataPoints = length(data);
        
        % Create a vector of indices for grouping the boxes
        groupIndices = repmat(i, 1, numDataPoints);
        
        % Adjust the box width based on the number of data points
        boxWidth = 0.8 * (numDataPoints / maxDataPoints);
        
        % Draw a box plot for the current field with custom color
        bp = boxplot(data, groupIndices, 'Positions', i, 'Colors', c(i, :), 'Widths', boxWidth, 'Symbol', 'r+');
        
        % Customize the appearance of the box plot
        set(bp, 'LineWidth', 1.5);
        
        % Store data points for the current field
        dataPoints{i} = data;
        
        % Add some space between each box plot
        hold on;
    end
    

     % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values above 0.2 - widths according to #mantel>thr');
    ylabel('mantel value');

     % Create a figure for the box plot
    f_countMantel = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_mantel_abovethr, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values above 0.2 - #count for each mouse');
    ylabel('#mantel>0.2');

    % Create a figure for the box plot
    f_countMantel_datapoints = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_mantel_abovethr, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    % Add labels and titles to the plot
    xticks(1:size(count_values_mantel_abovethr, 2));
    xticklabels(cellstr(num2str((1:size(count_values_mantel_abovethr, 2))')));
    xtickangle(45);
    title('mantel values above 0.2 - #count for each mouse');
    ylabel('#mantel>0.2');
    
    % Hold on to keep the existing plot
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_mantel_abovethr, 2)
        columnData = count_values_mantel_abovethr(:, col);
        positions = repmat(col, size(columnData));
        
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values above 0.2 - #count for each mouse');
    ylabel('#mantel>0.2');
    
    
    f_countMantel_sig01 = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_mantel_sig01, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    % Add labels and titles to the plot
    xticks(1:size(count_values_mantel_sig01, 2));
    xticklabels(cellstr(num2str((1:size(count_values_mantel_sig01, 2))')));
    xtickangle(45);
    title('mantel values above 0.2 - #count for each mouse');
    ylabel('#mantel>0.2');
    
    % Hold on to keep the existing plot
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_mantel_sig01, 2)
        columnData = count_values_mantel_sig01(:, col);
        positions = repmat(col, size(columnData));
        
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values sig 0.01 - #count for each mouse');
    ylabel('#mantel pval<0.01');
    

    f_countMantel_sig01_normalizedByTC = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_mantel_sig01_normalizedByTC, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    % Add labels and titles to the plot
    xticks(1:size(count_values_mantel_sig01_normalizedByTC, 2));
    xticklabels(cellstr(num2str((1:size(count_values_mantel_sig01_normalizedByTC, 2))')));
    xtickangle(45);
    title('mantel values sig 0.01 - #count for each mouse - normalized by TC');
    ylabel('#mantel>0.2');

    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_mantel_sig01_normalizedByTC, 2)
        columnData = count_values_mantel_sig01_normalizedByTC(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);    
    title('mantel values sig 0.01 - #count for each mouse - normalized by TC');
    ylabel('#mantel pval<0.01 / trialCount');


    f_percentage_values_mantel_sig01 = figure;  
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(percentage_values_mantel_sig01, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(percentage_values_mantel_sig01, 2)
        columnData = percentage_values_mantel_sig01(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);    
    title('mantel values sig 0.01 - % out of all events, for each mouse');
    ylabel('% mantel pval<0.01 / totalEvents');


    f_totalEvents = figure;  
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(totalEvents , 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(totalEvents , 2)
        columnData = totalEvents (:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);    
    title('total events for each mouse');
    ylabel('# total events');





    f_countMantel_sig05 = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_mantel_sig05, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);

    % Hold on to keep the existing plot
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_mantel_sig05, 2)
        columnData = count_values_mantel_sig05(:, col);
        positions = repmat(col, size(columnData));
        
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('mantel values sig 0.05 - #count for each mouse');
    ylabel('#mantel pval<0.05');





    

    % Create a figure for the box plot
    f_countAboveThrDecayAmplitude = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_amplitude_abovethrdecay, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);

    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse');
    ylabel('#amplitude>thrDecay');


    % Create a figure for the box plot
    f_countAboveThrDecayAmplitude_datapoints = figure;
    
    % Draw a box plot for each column with custom colors
    bp = boxplot(count_values_amplitude_abovethrdecay, 'Colors', c, 'Widths', 0.5, 'Symbol', 'r+');
    
    % Customize the appearance of the box plot
    set(bp, 'LineWidth', 1.5);
    
    % Add labels and titles to the plot
    xticks(1:length(fieldNames));
    xticklabels(fieldNames);
    xtickangle(45);
    title('amplitudes above thr decay - #count for each mouse');
    ylabel('#amplitude>thrDecay');
    
    % Hold on to keep the existing plot
    hold on;
    
    % Add data points to the box plot using scatter
    for col = 1:size(count_values_amplitude_abovethrdecay, 2)
        columnData = count_values_amplitude_abovethrdecay(:, col);
        positions = repmat(col, size(columnData));
        
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', c(col, :), 'SizeData', 25);
    end

    mysave(f1, [folderPath, '/eachAnimalAcrossDays_amplitudes']);
    mysave(f2, [folderPath, '/allAnimalsAcrossDaysSEM_amplitudes']);
    mysave(f3, [folderPath, '/allAnimalsAcrossDaysSEM_overlayed_amplitudes']);
    mysave(f4, [folderPath, '/allAnimalsAcrossDaysMean_overlayed_amplitudes']);
    mysave(f1_mantel, [folderPath, '/eachAnimalAcrossDays_mantel']);
    mysave(f2_mantel, [folderPath, '/allAnimalsAcrossDaysSEM_mantel']);
    mysave(f3_mantel, [folderPath, '/allAnimalsAcrossDaysSEM_overlayed_mantel']);
    mysave(f4_mantel, [folderPath, '/allAnimalsAcrossDaysMean_overlayed_mantel']);
    mysave(f_afterDecay_mean, [folderPath, '/decay_meanAmplitude']);
    mysave(f_barsAfterDecay_mean, [folderPath, '/decay_meanAmplitudeBars']);
    mysave(f1_afterDecay_all, [folderPath, '/decay_allAnimalsAcrossDaysAmplitude']);
    mysave(f_BoxPlotAfterDecay_all, [folderPath, '/decay_allAnimalsAcrossDaysBoxPlot']);
    mysave(f_countMantel, [folderPath, '/MantelCount_allAnimalsAcrossDaysBoxPlot']);
    mysave(f_countMantel_datapoints, [folderPath, '/MantelCount_allAnimalsAcrossDaysBoxPlot_datapoints']);
    mysave(f_countMantel_sig01, [folderPath, '/MantelCountSig01_allAnimalsAcrossDaysBoxPlot_datapoints']);
    mysave(f_countMantel_sig01_normalizedByTC, [folderPath, '/MantelCountSig01_allAnimalsAcrossDaysBoxPlot_datapoints_normalizedByTC']);
    mysave(f_countMantel_sig05, [folderPath, '/MantelCountSig05_allAnimalsAcrossDaysBoxPlot_datapoints']);
    mysave(f_boxMantelWidths, [folderPath, '/MantelValues_allAnimalsAcrossDaysBoxPlot_width']);
    mysave(f_boxMantel_datapoints, [folderPath, '/MantelValues_allAnimalsAcrossDaysBoxPlot_datapoints']);
    mysave(f_boxMantel, [folderPath, '/MantelValues_allAnimalsAcrossDaysBoxPlot_regular']);
    mysave(f_countAboveThrDecayAmplitude, [folderPath, '/AmplitudeCountAboveThrDecay_allAnimalsAcrossDaysBoxPlot']);
    mysave(f_countAboveThrDecayAmplitude_datapoints, [folderPath, '/AmplitudeCountAboveThrDecay_allAnimalsAcrossDaysBoxPlot_datapoints']);
    
    
    
    
    save([fullfile(folderPath, '\p_values_matrix.mat')], 'p_values_matrix');
    
    close all;
    
end

