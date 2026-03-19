function Behavioral_PercentagesOfEachEvent_CompareAnimals

    % run this code after running Behavioral_PercentagesOfEachEventPerAnimal
    % Behavioral_PercentagesOfEachEventPerAnimal takes the directories of
    % the experiments PER ANIMAL and creates a matrix of percentages per
    % event that we use here
    clear; clc; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Behavioral\Percentages of each event\';
    runnerNumber = 'Run1';
    outputpath = fullfile(mainFolder, runnerNumber);
    excelname = 'control mice.xlsx';
    learningStages = ["beginner" "middle" "expert"];
    learningStagesCount = length(learningStages); 
    excelPath = fullfile(mainFolder, runnerNumber, excelname);
    dataTable = readtable(excelPath);
    matricesDirectories = table2array(dataTable(:, 5));
    relevantEvents = {'Lift', 'Reach', 'Grab_nonPellet', 'Grab', 'AtMouth', 'AtMouth_nonPellet', 'BackPerch'};
    relevantEventsFigure = {'Lift', 'Reach', 'GrabNoPellet', 'Grab', 'AtMouthSuccess', 'AtMouthNoPellet', 'BackPerch'};
    
    for learningStageIndex = 1:learningStagesCount
        allMiceToneToLiftData.(char(learningStages(learningStageIndex))) = [];
    end

    for eventIndex=1:length(relevantEvents)
        boxPlotData.(char(relevantEvents(eventIndex))) = zeros(size(matricesDirectories, 1), learningStagesCount);
    end
    
    miceCount = size(matricesDirectories, 1);
    for mouseIndex = 1:miceCount
        currMatrixDirectory = cell2mat(matricesDirectories(mouseIndex));
        directoryPath = fullfile(currMatrixDirectory, 'workspace.mat');
        load(directoryPath);
        close all;
        % get all tone to lift frames for all stages for this mouse
        for learningStageIndex = 1:learningStagesCount
            currField = (char(learningStages(learningStageIndex)));
%             allMiceToneToLiftData.(currField){end+1} = toneToLiftBoxPlotData(:, learningStageIndex);
            allMiceToneToLiftData.(currField) = [allMiceToneToLiftData.(currField); toneToLiftBoxPlotData(:, learningStageIndex)];
        end
        % get all events % for this mouse
        for eventIndex = 1:length(relevantEvents)
            boxPlotData.(char(relevantEvents(eventIndex)))(mouseIndex, :) = behavioralEventsPercentagesMatrix(eventIndex, :); 
        end
        clear behavioralEventsPercentagesMatrix;
    end
    
    c = createColorsMatrix(3, false); % rgb matrix of colors to use
    f_all = figure('Position', [100, 100, 2500, 2000]); hold on;
    for behaveIndex = 1:length(relevantEvents)
        nexttile; hold on;
        titleF = ['% of ', char(relevantEventsFigure(behaveIndex))];
        currData = boxPlotData.(char(relevantEvents(behaveIndex)));
        coloredBoxTile(currData, c, learningStages, titleF);
        ylim([0 max(currData(:))*1.05]);
    end
   
    mysave(f_all, [outputpath, '/f_eventsPercentages']);

    ExpertDivBeginnerMatrix = nan(miceCount, length(relevantEvents));
    for eventIndex = 1:length(relevantEvents)
        ExpertDivBeginnerMatrix(:, eventIndex) = boxPlotData.(char(relevantEvents(eventIndex)))(:, 3)./boxPlotData.(char(relevantEvents(eventIndex)))(:, 1);
    
    
        % might be needed if there are cells with 0%
%         % Get the data for the current event
%         eventData = boxPlotData.(char(relevantEvents(eventIndex)));
%         % Calculate division only if the denominator is not zero
%         denominator = eventData(:, 1);
%         numerator = eventData(:, 3);
%         divisionResult = nan(size(denominator));
%         % Check for zero denominators
%         nonZeroDenominators = denominator ~= 0;
%         % Perform division only for non-zero denominators
%         divisionResult(nonZeroDenominators) = numerator(nonZeroDenominators) ./ denominator(nonZeroDenominators);
%         % Assign the division results to the matrix
%         ExpertDivBeginnerMatrix(:, eventIndex) = divisionResult;
    
    end

    % plotting the bar plot for all the behavioral events
    % shows the difference in % between beginner and expert
    f_barAll = figure; 
    meanData = mean(ExpertDivBeginnerMatrix);
    bar(meanData); hold on;
    numColumns = size(ExpertDivBeginnerMatrix, 2);
    for column = 1:numColumns
        % Generate x-coordinates for scatter points
        xCoords = column * ones(size(ExpertDivBeginnerMatrix(:, column)));
        % Plot scatter points with a little jitter for better visualization
        jitter = randn(size(xCoords)) * 0.1;
        scatter(xCoords + jitter, ExpertDivBeginnerMatrix(:, column), 'filled', 'MarkerEdgeColor', 'k');
    end
    xlabel('Behavioral Events');
    ylabel('% expert / % beginner');
    title('Ratio between % of behavioral events in expert/beginner');
    xticks(1:numColumns);
    xticklabels(relevantEventsFigure); 
    xtickangle(45);
    mysave(f_barAll, [outputpath, '/f_eventsPercentagesBarBeginnerVsExpert']);
    line([0, numColumns+1], [1, 1], 'Color', 'k', 'LineStyle', '--');
    mysave(f_barAll, [outputpath, '/f_eventsPercentagesBarBeginnerVsExpert_withline']);
    close all;
    
    f_toneToLift = figure; hold on;
    nexttile; coloredBoxTile(toneToLiftBoxPlotData, c, learningStages, "# tone to lift frames");
    mysave(f_toneToLift, [outputpath, '/f_toneToLift']);


    save(fullfile(outputpath, 'workspace.mat'));

end