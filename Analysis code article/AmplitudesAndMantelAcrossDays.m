function AmplitudesAndMantelAcrossDays

    clc; clear; close all;
    
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\';
    animalName = '\CT107';
    neuronNumber = 'N2';
    runnerDate = '2023-02-02';
    runnerNumber = 'Run5';
    excelPath = 'CT107 - N2 - Experiments To Summarize.xlsx';
    doMantel = false;
    ampThr_minusBaseline = 0.3;
        
    folderPath = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    outputpath = fullfile(folderPath, 'PDF Across Days');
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
    indxAmpThr_minusBaseline = ampThr_minusBaseline / 0.05 + 1;
    pdfValuesX_aboveThr_minusBaseline = pdfValueX(indxAmpThr_minusBaseline:end);
    AUC_aboveThr_minusBaseline = nan(length(experimentsDates), 1);

    % Set the desired figure width and height in pixels
    figureWidth = 2000;
    figureHeight = 1500;

    % Create a figure with the specified size
    f1 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f2 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4_minusBaseline = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f3 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f4 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f5 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;
    f6 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on;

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
%         eventsTable.allEventsTable = eventsTable.allEventsTableApicals;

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
        pd1 = fitdist(eventsTable.allEventsTable.H,'Kernel','Width', 0.05);
        y1 = pdf(pd1,pdfValueX);
        plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
        title(textLabels(expIndex))
        
        pdfValuesY(expIndex, :) = y1;

        figure(f3_minusBaseline);
        nexttile;
        hold on;
        baselineToMinus = CalculateBaselineFromRunner(currentFolder);
        pd1_minusBaseline = fitdist(eventsTable.allEventsTable.H-baselineToMinus,'Kernel','Width', 0.05);
        y1_minusBaseline = pdf(pd1_minusBaseline,pdfValueX);
        plot(pdfValueX, y1_minusBaseline, 'Color', c(expIndex,:), 'LineWidth', 1.5);
        title(textLabels(expIndex))
        
        pdfValuesY_minusBaseline(expIndex, :) = y1_minusBaseline;

        curr_pdfValuesY_aboveThr_minusBaseline = y1_minusBaseline(indxAmpThr_minusBaseline:end);
        AUC_aboveThr_minusBaseline(expIndex) = trapz(pdfValuesX_aboveThr_minusBaseline, curr_pdfValuesY_aboveThr_minusBaseline);

        
         figure(f4);
         hold on;
         plot(pdfValueX, y1, 'Color', c(expIndex,:), 'LineWidth', 1.5);
         xlabel('df/f - per event');
         title('pdf distribution density for df/f - per event - minus baseline');

         figure(f4_minusBaseline);
         hold on;
         plot(pdfValueX, y1_minusBaseline, 'Color', c(expIndex,:), 'LineWidth', 1.5);
         xlabel('df/f - per event');
         title('pdf distribution density for df/f - per event - minus baseline');
        
         if (doMantel)
             % mantel
             figure(f5);
             nexttile;
             hold on;
             pd1_mantel = fitdist(eventsTable.allEventsTable.MantelOut,'Kernel','Width', 0.05);
             y1_mantel = pdf(pd1_mantel,pdfValueX);
             plot(pdfValueX, y1_mantel, 'Color', c(expIndex,:), 'LineWidth', 1.5);
             title(textLabels(expIndex))
             xlim([0 1]);
            
             pdfValuesY_mantel(expIndex, :) = y1_mantel;
            
             figure(f6);
             hold on;
             plot(pdfValueX, y1_mantel, 'Color', c(expIndex,:), 'LineWidth', 1.5);
             xlim([0 1]);
             xlabel('mantel - per event');
             title('pdf distribution density for mantel - per event');
         end

    end

    figure(f4);
    legend(textLabels, 'FontSize', 20);

    figure(f4_minusBaseline);
    legend(textLabels, 'FontSize', 20);

    figure(f6);
    legend(textLabels, 'FontSize', 20);


    mysave(f1, [outputpath, '/df_fAndMantel']);
    mysave(f2, [outputpath, '/PercentageAndMantel']);
    mysave(f3, [outputpath, '/Amplitudes_all']);
    mysave(f4, [outputpath, '/Amplitudes_all_overlayed']);
    mysave(f3_minusBaseline, [outputpath, '/Amplitudes_all_minusBaseline']);
    mysave(f4_minusBaseline, [outputpath, '/Amplitudes_all_overlayed_minusBaseline']);
    mysave(f5, [outputpath, '/Mantel_all']);
    mysave(f6, [outputpath, '/Mantel_all_overlayed']);

    save([outputpath, '\AUC_aboveThr_minusBaseline.mat'], 'AUC_aboveThr_minusBaseline');


    close all;
    
end

