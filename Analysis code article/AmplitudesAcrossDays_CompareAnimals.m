function AmplitudesAcrossDays_CompareAnimals

    clc; clear; close all;
    
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run4-3 stages';
    excelPath = 'control animals comparisons.xlsx';

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);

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

    % Set the desired figure width and height in pixels
    figureWidth = 2000;
    figureHeight = 1500;

    % create figures for future use in for loop
    f1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;


    for learningStageIndex = 1:size(experimentsDirectories, 2)

        figure(f1);
        nexttile;

        currExpCount = 0; % for the SEM later on

        for expIndex = 1:size(experimentsDirectories, 1)
            
            currentFolder = char(experimentsDirectories(expIndex, learningStageIndex));

            if ~isempty(currentFolder) % some animals don't have baselines
                
                currExpCount = currExpCount + 1; % to use sqrt(currExpCount) for the SEM

                eventsTable = load(fullfile(currentFolder, 'allEventsTable.mat'));
    
                figure(f1);
                hold on;
                pd1 = fitdist(eventsTable.allEventsTable.H,'Kernel','Width', 0.05);
                y1 = pdf(pd1,pdfValueX);
                plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
                pdfValuesY(expIndex, learningStageIndex, :) = y1;

            end
        end

        % make new tile for next learning stage
        figure(f1);
        title(experimentsLabels(learningStageIndex));
        legend(animalsNames,'FontSize', 20);

        figure (f2);
        nexttile;
        currpdfValuesY = squeeze(pdfValuesY(:, learningStageIndex, :));

        % Calculate the mean and standard deviation along the rows (axis 2)
        meanValues = mean(currpdfValuesY, 1, 'omitnan');
        stdValues = std(currpdfValuesY, 0, 1, 'omitnan'); % Use 0 for population standard deviation, 1 for sample standard deviation
        plot(pdfValueX, meanValues, 'Color', c(learningStageIndex,:), 'LineWidth', 2); hold on;
        % Calculate the Standard Error of the Mean (SEM)
        sem = stdValues / sqrt(currExpCount);

        % store the mean amplitude values for each learning stage in the data matrix
        amplitudeData(:, learningStageIndex) = meanValues;

        % data after peak value only, to compare the decays
        [maxVal,indexMax] = max(meanValues);
        dataAfterPeak(:, learningStageIndex) = meanValues(indexMax:end);

    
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

       
    end

    figure(f3);
    legend(experimentsLabels,'FontSize', 20);
    title('mean and SEM for all animals');

    figure(f4);
    legend(experimentsLabels,'FontSize', 20);
    title('mean for all animals');

    mysave(f1, [folderPath, '/eachAnimalAcrossDays']);
    mysave(f2, [folderPath, '/allAnimalsAcrossDaysSEM']);
    mysave(f3, [folderPath, '/allAnimalsAcrossDaysSEM_overlayed']);
    mysave(f4, [folderPath, '/allAnimalsAcrossDaysMean_overlayed']);

    
    close all;
    
end

