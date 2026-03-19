function MantelPerEventAcrossDays

    clc; clear; close all;
    
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\';
    animalName = '\CT93';
    neuronNumber = 'N1';
    runnerDate = '2023-02-02';
    runnerNumber = 'Run5';
    excelPath = 'CT93 - N1 - Experiments To Summarize.xlsx';
    doMantel = true;
        
    folderPath = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    outputpath = fullfile(folderPath, 'Amplitudes Across Days');
    mkNewFolder(outputpath);

    tableSummaryResults = readtable(excelPath);

    experimentsDates = table2array(tableSummaryResults(:,1));
    experimentsLabels = table2array(tableSummaryResults(:,2));
    experimentsSR = table2array(tableSummaryResults(:,3));
    SR_word = {'% SR'};
    inBetween = {' - '};
    textLabels = strcat(experimentsDates, inBetween, experimentsLabels, ...
    inBetween, strtrim(cellstr(num2str(experimentsSR*100))), SR_word);

    clustersColor(1,:) = [0.6350 0.0780 0.1840];
    clustersColor(2,:) = [0.4660 0.6740 0.1880];
    clustersColor(3,:) = [0 0.4470 0.7410];
    clustersColor(4,:) = [0.9290 0.6940 0.1250];
    
    allEventsH = [];
    allEventsMantel = [];
    allEventsClusterH = [];
    allEventsP = [];
    allEventsClusterP = [];
 
    meanMantelH = [];
    pass03MantelH = [];
    meanMantelP = [];
    pass03MantelP = [];
    
    pdfValueX = 0:0.05:3;
    pdfValuesY = [];

    % Set the desired figure width and height in pixels
    figureWidth = 2000;
    figureHeight = 1500;

    % Create a figure with the specified size
    f1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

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
    
    % Number of colors needed
    numColorsNeeded = size(tableSummaryResults, 1);
    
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


    for expIndex = 1:size(tableSummaryResults, 1)
        currentFolder = tableSummaryResults.directory{expIndex};
        eventsTable = load(fullfile(currentFolder, 'allEventsTable.mat'));
    
        if (doMantel)
            figure(f1);
            nexttile;
            hold on;
            for k = 1:4
                meanMantelH(expIndex,k) = mean(eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByH == k));
                pass03MantelH(expIndex,k) = sum(eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByH == k) >= 0.3);
                scatter(eventsTable.allEventsTable.H(eventsTable.allEventsTable.clusterByH == k), eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByH == k), 'filled', 'MarkerFaceColor', clustersColor(k,:), 'MarkerEdgeColor', clustersColor(k,:));
            end
            
            xlabel('df/f');
            ylabel('mantel')
            ylim([0,1]);
            title(textLabels(expIndex))
          
            figure(f2);
            nexttile;
            hold on;
            for k = 1:4
                meanMantelP(expIndex,k) = mean(eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByRoiPrecantage == k));
                pass03MantelP(expIndex,k) = sum(eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByRoiPrecantage == k) >= 0.3);
                scatter(eventsTable.allEventsTable.roiPrecantage(eventsTable.allEventsTable.clusterByRoiPrecantage == k), eventsTable.allEventsTable.MantelOut(eventsTable.allEventsTable.clusterByRoiPrecantage == k), 'filled', 'MarkerFaceColor', clustersColor(k,:), 'MarkerEdgeColor', clustersColor(k,:));
            end
            
            xlabel('Precentage of activation');
            ylabel('mantel')
            ylim([0,1]);
            title(textLabels(expIndex))
    
            allEventsClusterH(end+1:end+length(eventsTable.allEventsTable.clusterByH)) =  eventsTable.allEventsTable.clusterByH;
            allEventsH(end+1:end+length(eventsTable.allEventsTable.H)) =  eventsTable.allEventsTable.H;
            allEventsClusterP(end+1:end+length(eventsTable.allEventsTable.clusterByRoiPrecantage)) =  eventsTable.allEventsTable.clusterByRoiPrecantage;
            allEventsP(end+1:end+length(eventsTable.allEventsTable.roiPrecantage)) =  eventsTable.allEventsTable.roiPrecantage;
            allEventsMantel(end+1:end+length(eventsTable.allEventsTable.MantelOut)) =  eventsTable.allEventsTable.MantelOut;
        end
        figure(f3);
        nexttile;
        hold on;
        pd1 = fitdist(eventsTable.allEventsTable.MantelOut,'Kernel','Width', 0.05);
        y1 = pdf(pd1,pdfValueX);
        plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
        title(textLabels(expIndex))
        xlim([0 1]);
        
         pdfValuesY(expIndex, :) = y1;
        
         figure(f4);
         hold on;
         plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
         xlim([0 1]);   
    
    end

    figure(f4);
    legend(textLabels, 'FontSize', 20);


    mysave(f1, [outputpath, '/df_fAndMantel']);
    mysave(f2, [outputpath, '/PercentageAndMantel']);
    mysave(f3, [outputpath, '/Amplitudes_all']);
    mysave(f4, [outputpath, '/Amplitudes_all_overlayed']);

    close all;
    
end

