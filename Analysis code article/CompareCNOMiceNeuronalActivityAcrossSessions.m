function CompareCNOMiceNeuronalActivityAcrossSessions

    clc; clear all; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\CNO experiments comparison\';
    runnerNumber = 'Run2';
    excelPathAmp = 'CNO mice comparison - amplitudes.xlsx';
    excelPathMantel = 'CNO mice comparison - mantel per event.xlsx';
    maxCountAmplitudes = 12; % max experiments in any field
    maxCountMantel = 28;

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPathAmp = fullfile(folderPath, excelPathAmp);
    excelPathMantel = fullfile(folderPath, excelPathMantel);

    tableSummaryResultsAmp = readtable(excelPathAmp);
    tableSummaryResultsMantel = readtable(excelPathMantel);

    fieldsNames = tableSummaryResultsAmp.Properties.VariableNames([1:2:end]);
    fieldsNames = string(fieldsNames);
    fieldsCount = length(fieldsNames);

   
    CNO_chosen = [0.8500 0.3250 0.0980];
    CNO2 = [0.8500 0.3250 0.0980]*0.4;
    CNO3 = [0.8500 0.3250 0.0980]*0.6;
    CNO4 = [0.8500 0.3250 0.0980]*0.8;

%      for Run2 like
    currColors = [0.9290 0.6940 0.1250;
    CNO2; CNO3; CNO4; CNO_chosen;
    0.3010 0.7450 0.9330;
    0.4660 0.6740 0.1880;];
    comparisonMatrixStatisticsShuffle = [1 2; 1 3; 1 4; 1 5; 6 2; 7 2];

    % for 2 things = run3 like
%     currColors = [0.72 0.72 0.72; CNO4];
%     comparisonMatrixStatisticsShuffle = [2 1];

    

    for i=1:fieldsCount
        experimentsDirectoriesAmp.(fieldsNames(i)) = table2array(tableSummaryResultsAmp(:, i*2));
        experimentsDirectoriesMantel.(fieldsNames(i)) = table2array(tableSummaryResultsMantel(:, i*2));

        AmplitudesAllMicePerBehavior.(fieldsNames(i)) = [];
        AverageAmplitudePerMousePerBehavior.(fieldsNames(i)) = [];

        PercMantelSig01PerMousePerBehavior.(fieldsNames(i)) = [];
        CountMantelSig01PerMousePerBehavior.(fieldsNames(i)) = [];
        AverageAmplitudeMantelSig01PerBehavior.(fieldsNames(i)) = [];

    end

    maxloop = size(experimentsDirectoriesAmp.(fieldsNames(1)), 1);
    if size(experimentsDirectoriesMantel.(fieldsNames(1)), 1)>maxloop
        maxloop = size(experimentsDirectoriesMantel.(fieldsNames(1)), 1);
    end

    for expIndex = 1:maxloop
        for fieldIdx = 1:length(fieldsNames)
            clear 'allEventsTable.mat';
            if expIndex<=size(experimentsDirectoriesAmp.(fieldsNames(1)), 1)
                if contains((experimentsDirectoriesAmp.(fieldsNames(fieldIdx))(expIndex)), 'Analysis')
                    currDirectory = (experimentsDirectoriesAmp.(fieldsNames(fieldIdx))(expIndex));
                    load(fullfile(char(currDirectory), 'allEventsTable.mat'));
                    currExpAmplitudes = allEventsTable.H;
                    baselineToMinus = CalculateBaselineFromRunner(char(currDirectory));
                    currExpAmplitudes_minusBaseline = currExpAmplitudes - baselineToMinus;
                    AmplitudesAllMicePerBehavior.(fieldsNames(fieldIdx)) = [AmplitudesAllMicePerBehavior.(fieldsNames(fieldIdx)); currExpAmplitudes_minusBaseline];
                    curravg = mean(currExpAmplitudes_minusBaseline);
                    AverageAmplitudePerMousePerBehavior.(fieldsNames(fieldIdx)) = [AverageAmplitudePerMousePerBehavior.(fieldsNames(fieldIdx)); curravg];
                end
            end
            clear 'allEventsTable.mat';
            if expIndex<=size(experimentsDirectoriesMantel.(fieldsNames(1)), 1)
                if contains((experimentsDirectoriesMantel.(fieldsNames(fieldIdx))(expIndex)), 'Analysis')
                    currDirectory = (experimentsDirectoriesMantel.(fieldsNames(fieldIdx))(expIndex));
                    load(fullfile(char(currDirectory), 'allEventsTable.mat'));
                    totalEvents = size(allEventsTable, 1);
                    trialsCount = countTrialsInFolder(char(currDirectory));
                    currSigEvents = allEventsTable(allEventsTable.MantelPval<=0.01, :);
                    mantel_sig01_count = size(currSigEvents, 1);
                    mantel_perc_sig01 = mantel_sig01_count/totalEvents;
                    mantel_sig01_countpertrial = mantel_sig01_count/trialsCount;
                    CountMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx)) = [CountMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx)); mantel_sig01_countpertrial];
                    PercMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx)) = [PercMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx)); mantel_perc_sig01];
                    AverageAmplitudeMantelSig01PerBehavior.(fieldsNames(fieldIdx)) = [AverageAmplitudeMantelSig01PerBehavior.(fieldsNames(fieldIdx)); mean(allEventsTable.MantelOut)];
                end
            end
        end
    end
    
    
    f_histograms = figure('Position', [100, 100, 2500, 1500]);

    matrix_allAverages = nan(maxCountAmplitudes, length(fieldsNames));
    matrix_allperc_mantel = nan(maxCountMantel, length(fieldsNames));
    matrix_allcount_mantel = nan(maxCountMantel, length(fieldsNames));
    matrix_allavgval_mantel = nan(maxCountMantel, length(fieldsNames));

    for fieldIdx =1:length(fieldsNames)
        curr = AverageAmplitudePerMousePerBehavior.(fieldsNames(fieldIdx));
        matrix_allAverages(1:length(curr), fieldIdx) = curr;

        curr = [];
        curr = CountMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx));
        matrix_allcount_mantel(1:length(curr), fieldIdx) = curr;

        curr = [];
        curr = PercMantelSig01PerMousePerBehavior.(fieldsNames(fieldIdx));
        matrix_allperc_mantel(1:length(curr), fieldIdx) = curr;

        curr = [];
        curr = AverageAmplitudeMantelSig01PerBehavior.(fieldsNames(fieldIdx));
        matrix_allavgval_mantel(1:length(curr), fieldIdx) = curr;

        figure(f_histograms);
        nexttile; hold on;
        histogram(AmplitudesAllMicePerBehavior.(fieldsNames(fieldIdx)), 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(fieldIdx, :));
        title('histogram of all events - ', fieldsNames(fieldIdx));
    end

    f_all = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "Avg amplitude across days";
    coloredBoxTile(matrix_allAverages, currColors, fieldsNames, titleP);
    xLabels = fieldsNames;
    for rowIdx = 1:size(comparisonMatrixStatisticsShuffle, 1)
            field1 = comparisonMatrixStatisticsShuffle(rowIdx, 1);
            field1_char = char(xLabels(field1));
            field2 = comparisonMatrixStatisticsShuffle(rowIdx, 2);
            field2_char = char(xLabels(field2));
            
            figure(f_all)
            titleF = ['Average amplitude - ', field1_char, ' vs ', field2_char];
            pvalue_shuffledMatrix.AvgAmp(field2, field1) = amplitudePermTestingWithFig(matrix_allAverages(:, [field2 field1]), f_all, titleF);
            
            figure(f_histograms);
            nexttile; hold on;
            histogram(AmplitudesAllMicePerBehavior.(field1_char), 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(field1, :));
            histogram(AmplitudesAllMicePerBehavior.(field2_char), 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(field2, :));
            titleF = ['Histogram - ', field1_char, ' vs ', field2_char];
            legend(field1_char, field2_char);
    end

    figure(f_histograms); nexttile; hold on;
    titleP = "Avg amplitude across days";
    coloredBoxTile(matrix_allAverages, currColors, fieldsNames, titleP);

    mysave(f_all, [folderPath, char(["\f_shuffling_AvgAmp"])]);
    mysave(f_histograms, [folderPath, char(["\f_histograms"])]);

    f_mantel = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "% mantel sig";
    coloredBoxTile(matrix_allperc_mantel, currColors, fieldsNames, titleP);
    nexttile; hold on;
    titleP = "# mantel sig per trial";
    coloredBoxTile(matrix_allcount_mantel, currColors, fieldsNames, titleP);
    nexttile; hold on;
    titleP = "avg mantel value";
    coloredBoxTile(matrix_allavgval_mantel, currColors, fieldsNames, titleP);
    mysave(f_mantel, [folderPath, char(["\f_mantel"])]);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));
   
end