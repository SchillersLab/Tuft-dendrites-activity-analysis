function MantelPerEvent_MultipleAnimals
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Mantel Per Event\';
    runnerNumber = 'Run20 - control mice good';
    excelPath = 'control mice - mantel per event.xlsx';
    excelPathSR = 'control mice for mantel per event - SR.xlsx';
    doBoxPlots = true; % to do box plots (if all experiments have fixed learning stages
    padForMissingExpert = false; % if some experiments (for CNO) don't have expert

    clrscount = 4; strt = 2; 
    if contains(runnerNumber, "CNO")
        isCNO = true; % if it's CNO -> for the color matrix
        xLabels = ["beginner" "CNO" "middle" "expert"];
        comparisonMatrixStatisticsShuffle = [1 2; 3 2; 4 2; 3 1; 4 1; 4 3]; % for statistics
        clrscount = 5; % if it's CNO then we need colors 2-5
    else
        isCNO = false;
        xLabels = ["beginner" "middle" "expert"];
        comparisonMatrixStatisticsShuffle = [2 1; 3 1; 3 2];
    end

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);
    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end)); 
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    experimentsSRPercentage = string(cellfun(@(x) [num2str(x*100) '%'], num2cell(experimentsSR), 'UniformOutput', false));
    animalsNames = table2array(tableSummaryResults(:, 1));
    animalsCount = length(animalsNames);
    learningStagesCount = size(experimentsDirectories, 2);
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);

    animalsCount = size(experimentsDirectories, 1);
    numColorsNeeded = size(experimentsDirectories, 2);
    c = createColorsMatrix(numColorsNeeded, isCNO); % rgb matrix of colors to use

    % find mean amplitudes out of all experiments per mouse (out of all
    % experiments of the relevant mouse and not out of all mice's
    % experiments). will be later used for small/large amplitudes
    % THE MEAN AMP IS FROM AMPLITUDES_MINUSBASELINE
    meanAmpPerMouse = MeanAmplitudePerMouse_AllExperiments(experimentsDirectories);
    save(fullfile(folderPath, 'meanAmpPerMouse.mat'));
    

    expCountPerMouse = zeros(1, animalsCount);
    for animalIndex = 1:animalsCount
        currDirectories = experimentsDirectories(animalIndex, :);
        expCountPerMoucse(animalIndex) = sum(~cellfun('isempty', currDirectories));
    end
    
    for i=1:animalsCount
        currField = string(animalsNames(i)); currField = strrep(currField, "-", "_");
        
        % for normal AllEventsTable
        count_eventsPerTrial.(char(currField)) = [];
        mantel_perc_sig01.(char(currField)) = [];
        mantel_countPerTrial_sig01.(char(currField)) = [];
        mantel_values_All_avg.(char(currField)) = [];
        mantel_values_Sig01_avg.(char(currField)) = [];
        mantel_perc_sig05.(char(currField)) = [];
        mantel_countPerTrial_sig05.(char(currField)) = [];
        mantel_values_Sig05_avg.(char(currField)) = [];

        % for AllEventsTable_withoutNeg
        count_eventsPerTrial_withoutNeg.(char(currField)) = [];
        mantel_perc_sig01_withoutNeg.(char(currField)) = [];
        mantel_countPerTrial_sig01_withoutNeg.(char(currField)) = [];
        mantel_values_All_avg_withoutNeg.(char(currField)) = [];
        mantel_values_Sig01_avg_withoutNeg.(char(currField)) = [];

        % for AllEventsTable_NegIsZero
        count_eventsPerTrial_NegIsZero.(char(currField)) = [];
        mantel_perc_sig01_NegIsZero.(char(currField)) = [];
        mantel_countPerTrial_sig01_NegIsZero.(char(currField)) = [];
        mantel_values_All_avg_NegIsZero.(char(currField)) = [];
        mantel_values_Sig01_avg_NegIsZero.(char(currField)) = [];
        
        mantel_perc_sig01_LargeEvents.(char(currField)) = [];
        mantel_countPerTrial_sig01_LargeEvents.(char(currField)) = [];
        mantel_values_All_avg_LargeEvents.(char(currField)) = [];

        mantel_perc_sig01_SmallEvents.(char(currField)) = [];
        mantel_countPerTrial_sig01_SmallEvents.(char(currField)) = [];
        mantel_values_All_avg_SmallEvents.(char(currField)) = [];

        % save % events with 0 participation one side
        ZeroParticipationEventsPercentagePerMousePerDay.(currField) = [];
        % to save % of events that one side was 0 participation and had
        % significant mantel value
        ZeroParticipationSig01MantelEventsPercentagePerMousePerDay.(currField) = [];
        ZeroParticipationSig05MantelEventsPercentagePerMousePerDay.(currField) = [];
        % save the amplitude
        ZeroParticipationAvgEventsAmpPerMousePerDay.(currField) = [];
        ZeroParticipationAvgOtherSideParticipationPerMousePerDay.(currField) = [];

        fields(i) = currField;

        if doBoxPlots
            for learningStageIndex = 1:length(xLabels)
                ZeroParticipationAllOtherSideParticipationPerMousePerDay.(currField).(char(xLabels(learningStageIndex))) = [];
                SigEventsAmplitudePerMousePerDay01.(currField).(char(xLabels(learningStageIndex))) = [];
                SigEventsAmplitudePerMousePerDay05.(currField).(char(xLabels(learningStageIndex))) = [];
            end
        end
    end

    if doBoxPlots
        for learningStageIndex = 1:length(xLabels)
            PercSidesMinusPerLearningStageAllMice.(char(xLabels(learningStageIndex))) = [];
            PercSidesMinusPerLearningStageAllMiceSigEvents.(char(xLabels(learningStageIndex))) = [];
            ZeroParticipationAllOtherSideParticipationAllMicePerDay.(char(xLabels(learningStageIndex))) = [];
            SigEventsAmplitudePerDayAllMice.(char(xLabels(learningStageIndex))) = [];
        end

        matrix_percSig01MantelOutOfSmallEvents = nan(animalsCount, learningStagesCount);
    end
    
    % regular AllEventsTable
    f_percentages_mantel01 = figure('Position', [100, 100, 2500, 1500]);
    f_percentages_mantel05 = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel01 = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel05 = figure('Position', [100, 100, 2500, 1500]);
    f_percentages_mantel_ylim = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel_ylim = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_all = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_sig01 = figure('Position', [100, 100, 2500, 1500]);
    f_events_count = figure('Position', [100, 100, 2500, 1500]);
    maxmantelspercentage = 0; maxmantelcount = 0; maxeventscount = 0;

    % AllEventsTable_withoutNeg
    f_percentages_mantel_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_percentages_mantel_ylim_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel_ylim_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_all_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_sig01_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    f_events_count_withoutNeg = figure('Position', [100, 100, 2500, 1500]);
    maxmantelspercentage_withoutNeg = 0; maxmantelcount_withoutNeg = 0; maxeventscount_withoutNeg = 0;

    % AllEventsTable_NegIsZero
    f_percentages_mantel_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_percentages_mantel_ylim_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel_ylim_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_all_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_sig01_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    f_events_count_NegIsZero = figure('Position', [100, 100, 2500, 1500]);
    maxmantelspercentage_NegIsZero = 0; maxmantelcount_NegIsZero = 0; maxeventscount_NegIsZero = 0;
    
    figureWidth = 2500; figureHeight = 1500;

    for animalIndex = 1:animalsCount
        currDirectories = experimentsDirectories(animalIndex, :);
        % check how many experiments we have for this mouse
        currCountExp = sum(~cellfun('isempty', currDirectories));

        mantel_perc_sig01.(char(fields(animalIndex))) = nan(1, currCountExp);
        mantel_countPerTrial_sig01.(char(fields(animalIndex))) = nan(1, currCountExp);
        mantel_perc_sig05.(char(fields(animalIndex))) = nan(1, currCountExp);
        mantel_countPerTrial_sig05.(char(fields(animalIndex))) = nan(1, currCountExp);

        animalField = char(fields(animalIndex));
        
        f_histograms_0participationOtherSideParticipation = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("ROI recruitment of only active side - ", animalField);
        f_histograms_SigMantelEventsAmplitude01 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("Amplitudes of sig (0.01) mantel events of ", animalField);
        f_histograms_SigMantelEventsAmplitude05 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("Amplitudes of sig (0.05) mantel events of ", animalField);

        for expIndex = 1:currCountExp
            currDirectory = currDirectories(expIndex);
            dayField = char(experimentsLabels(expIndex));

            % AllEventsTable
            load(fullfile(char(currDirectory), 'allEventsTable.mat'));
            totalEvents = size(allEventsTable, 1);
            trialsCount = countTrialsInFolder(char(currDirectory));
            count_eventsPerTrial.(animalField)(expIndex) = totalEvents/trialsCount;
            currSigEvents01 = allEventsTable(allEventsTable.MantelPval<=0.01, :);
            mantel_sig01_count = size(currSigEvents01, 1);
            mantel_perc_sig01.(animalField)(expIndex) = mantel_sig01_count/totalEvents;
            mantel_countPerTrial_sig01.(animalField)(expIndex) = mantel_sig01_count/trialsCount;
            mantel_values_All_avg.(animalField)(expIndex) = mean(allEventsTable.MantelOut);
            mantel_values_Sig01_avg.(animalField)(expIndex) = mean(currSigEvents01.MantelOut);
            
            baselineToMinus = CalculateBaselineFromRunner(char(currDirectory));
            currEventsAmpSigMantel01 = currSigEvents01.H-baselineToMinus;
            SigEventsAmplitudePerMousePerDay01.(animalField).(dayField) = currEventsAmpSigMantel01;

            
            % for mantel 0.05
            currSigEvents05 = allEventsTable(allEventsTable.MantelPval<=0.05, :);
            mantel_sig05_count = size(currSigEvents05, 1);
            mantel_perc_sig05.(animalField)(expIndex) = mantel_sig05_count/totalEvents;
            mantel_countPerTrial_sig05.(animalField)(expIndex) = mantel_sig05_count/trialsCount;
            mantel_values_Sig05_avg.(animalField)(expIndex) = mean(currSigEvents05.MantelOut);
            currEventsAmpSigMantel05 = currSigEvents05.H-baselineToMinus;
            SigEventsAmplitudePerMousePerDay05.(animalField).(dayField) = currEventsAmpSigMantel05;


            % AllEventsTable_withoutNeg
            allEventsTable_withoutNeg = allEventsTable;
            allEventsTable_withoutNeg(allEventsTable_withoutNeg.MantelOut<0, :) = [];
            totalEvents_withoutNeg = size(allEventsTable_withoutNeg, 1);
            count_eventsPerTrial_withoutNeg.(animalField)(expIndex) = totalEvents_withoutNeg/trialsCount;
            currSigEvents_withoutNeg = allEventsTable_withoutNeg(allEventsTable_withoutNeg.MantelPval<=0.01, :);
            mantel_sig01_count_withoutNeg = size(currSigEvents_withoutNeg, 1);
            mantel_perc_sig01_withoutNeg.(animalField)(expIndex) = mantel_sig01_count_withoutNeg/totalEvents_withoutNeg;
            mantel_countPerTrial_sig01_withoutNeg.(animalField)(expIndex) = mantel_sig01_count_withoutNeg/trialsCount;
            mantel_values_All_avg_withoutNeg.(animalField)(expIndex) = mean(allEventsTable_withoutNeg.MantelOut);
            mantel_values_Sig01_avg_withoutNeg.(animalField)(expIndex) = mean(currSigEvents_withoutNeg.MantelOut);

            % AllEventsTable_NegIsZero
            allEventsTable_NegIsZero = allEventsTable;
            allEventsTable_NegIsZero.MantelPval(allEventsTable_NegIsZero.MantelOut<0, :) = 10;
            allEventsTable_NegIsZero.MantelOut(allEventsTable_NegIsZero.MantelOut<0, :) = 0;
            totalEvents_NegIsZero = size(allEventsTable_NegIsZero, 1);
            count_eventsPerTrial_NegIsZero.(animalField)(expIndex) = totalEvents_NegIsZero/trialsCount;
            currSigEvents_NegIsZero = allEventsTable_NegIsZero(allEventsTable_NegIsZero.MantelPval<=0.01, :);
            mantel_sig01_count_NegIsZero = size(currSigEvents_NegIsZero, 1);
            mantel_perc_sig01_NegIsZero.(animalField)(expIndex) = mantel_sig01_count_NegIsZero/totalEvents_NegIsZero;
            mantel_countPerTrial_sig01_NegIsZero.(animalField)(expIndex) = mantel_sig01_count_NegIsZero/trialsCount;
            mantel_values_All_avg_NegIsZero.(animalField)(expIndex) = mean(allEventsTable_NegIsZero.MantelOut);
            mantel_values_Sig01_avg_NegIsZero.(animalField)(expIndex) = mean(currSigEvents_NegIsZero.MantelOut);
            
            % get the experiment date as a label
            dir_txt = char(currDirectory);
            slash_positions = strfind(dir_txt, '\'); % find the \ in the directory
            start_index = slash_positions(8) + 1;
            experimentsDates(animalIndex, expIndex) =  string(dir_txt(start_index : start_index + 7));
    
            currLargeEventsTable = allEventsTable(allEventsTable.H>meanAmpPerMouse(animalIndex), :);
            currLargeEventsCount = size(currLargeEventsTable, 1);
            currSigEventsLargeEvents01 = currLargeEventsTable(currLargeEventsTable.MantelPval<=0.01, :);
            currSigEventsLargeEvents05 = currLargeEventsTable(currLargeEventsTable.MantelPval<=0.05, :);
            mantel_sig01_count_LargeEvents = size(currSigEventsLargeEvents01, 1);
            mantel_sig05_count_LargeEvents = size(currSigEventsLargeEvents05, 1);
            if mantel_sig01_count_LargeEvents==0 %because 0/0 gives NAN which is incorrect, it's 0
                mantel_perc_sig01_LargeEvents.(animalField)(expIndex) = 0;
                mantel_countPerTrial_sig01_LargeEvents.(animalField)(expIndex) = 0;
            else
                mantel_perc_sig01_LargeEvents.(animalField)(expIndex) = mantel_sig01_count_LargeEvents/currLargeEventsCount;
                mantel_countPerTrial_sig01_LargeEvents.(animalField)(expIndex) = mantel_sig01_count_LargeEvents/trialsCount;
            end
            if mantel_sig05_count_LargeEvents ==0
                mantel_perc_sig05_LargeEvents.(animalField)(expIndex) =  0;
                mantel_countPerTrial_sig05_LargeEvents.(animalField)(expIndex) = 0;
            else
                mantel_perc_sig05_LargeEvents.(animalField)(expIndex) = mantel_sig05_count_LargeEvents/currLargeEventsCount;
                mantel_countPerTrial_sig05_LargeEvents.(animalField)(expIndex) = mantel_sig05_count_LargeEvents/trialsCount;
            end
            mantel_values_All_avg_LargeEvents.(animalField)(expIndex) = mean(currLargeEventsTable.MantelOut);

            % same but for small events
            currSmallEventsTable = allEventsTable(allEventsTable.H<=meanAmpPerMouse(animalIndex), :);
            currSmallEventsCount = size(currSmallEventsTable, 1);
            currSigEventsSmallEvents01 = currSmallEventsTable(currSmallEventsTable.MantelPval<=0.01, :);
            mantel_sig01_count_SmallEvents = size(currSigEventsSmallEvents01, 1);
            if mantel_sig01_count_SmallEvents==0 % cause 0/0 gives NAN
                mantel_perc_sig01_SmallEvents.(animalField)(expIndex) = 0;
                mantel_countPerTrial_sig01_SmallEvents.(animalField)(expIndex) = 0;
            else
                mantel_perc_sig01_SmallEvents.(animalField)(expIndex) = mantel_sig01_count_SmallEvents/currSmallEventsCount;
                mantel_countPerTrial_sig01_SmallEvents.(animalField)(expIndex) = mantel_sig01_count_SmallEvents/trialsCount;
            end
            
            currSigEventsSmallEvents05 = currSmallEventsTable(currSmallEventsTable.MantelPval<=0.05, :);
            mantel_sig05_count_SmallEvents = size(currSigEventsSmallEvents05, 1);
            if mantel_sig05_count_SmallEvents==0
                mantel_perc_sig05_SmallEvents.(animalField)(expIndex) = 0;
                mantel_countPerTrial_sig05_SmallEvents.(animalField)(expIndex) = 0;
            else
                mantel_perc_sig05_SmallEvents.(animalField)(expIndex) = mantel_sig05_count_SmallEvents/currSmallEventsCount;
                mantel_countPerTrial_sig05_SmallEvents.(animalField)(expIndex) = mantel_sig05_count_SmallEvents/trialsCount;
            end
            mantel_values_All_avg_SmallEvents.(animalField)(expIndex) = mean(currSmallEventsTable.MantelOut);

            % for events that had one side that didn't participate at all
            % get table with all events with 0 participation
            currEventsTableOneSideZeroParticipation = allEventsTable(allEventsTable.roiPrecantageSide1==0 | allEventsTable.roiPrecantageSide2==0 , :);
            % count how many events like that we have
            currCountOneSideZeroParticipation = size(currEventsTableOneSideZeroParticipation, 1);
            ZeroParticipationEventsPercentagePerMousePerDay.(animalField)(expIndex) = currCountOneSideZeroParticipation/totalEvents;
            % get table with significant mantel with 0 partic. in 1 side
            currEventsSigMantel01OneSizeZeroParticipation = currEventsTableOneSideZeroParticipation(currEventsTableOneSideZeroParticipation.MantelPval<=0.01, :);
            currEventsSigMantel05OneSizeZeroParticipation = currEventsTableOneSideZeroParticipation(currEventsTableOneSideZeroParticipation.MantelPval<=0.05, :);
            % count how many events like that we have
            currCountSig01MantelOneSideZeroParticipation = size(currEventsSigMantel01OneSizeZeroParticipation, 1);
            currCountSig05MantelOneSideZeroParticipation = size(currEventsSigMantel05OneSizeZeroParticipation, 1);
            % what is the percentage of sig mantel events out of all events
            % that had 0 participation of one side?
            currPercSigMantel01OneSideZeroParticipation = currCountSig01MantelOneSideZeroParticipation/currCountOneSideZeroParticipation;
            currPercSigMantel05OneSideZeroParticipation = currCountSig05MantelOneSideZeroParticipation/currCountOneSideZeroParticipation;
            % save this for all mice
            ZeroParticipationSig01MantelEventsPercentagePerMousePerDay.(animalField)(expIndex) = currPercSigMantel01OneSideZeroParticipation;
            ZeroParticipationSig05MantelEventsPercentagePerMousePerDay.(animalField)(expIndex) = currPercSigMantel05OneSideZeroParticipation;
            
            % save the amplitude
            zeroParticipationEventsAmp_minusBaseline = currEventsTableOneSideZeroParticipation.H-baselineToMinus;
            currAvgAmpZeroParticipationOneSide = mean(zeroParticipationEventsAmp_minusBaseline);
            % what is the avg amplitudes of events that had 0 participation
            % from one side?
            ZeroParticipationAvgEventsAmpPerMousePerDay.(animalField)(expIndex) = currAvgAmpZeroParticipationOneSide;
            % what about other side participation for events that had 0 in
            % one side?
            currAllOtherSideParticipation = max(currEventsTableOneSideZeroParticipation.roiPrecantageSide1, currEventsTableOneSideZeroParticipation.roiPrecantageSide2);
            ZeroParticipationAllOtherSideParticipationPerMousePerDay.(animalField).(dayField) = currAllOtherSideParticipation;

            currAvgOtherSideParticipation = mean(currAllOtherSideParticipation);
            ZeroParticipationAvgOtherSideParticipationPerMousePerDay.(char(fields(animalIndex)))(expIndex) = currAvgOtherSideParticipation;

            if (doBoxPlots) % adding these values to a struct that will have all mice for each learning stage
                % only revelant if we have 3-4 learning stages to compare
                % between these days across animals
                currMinus = abs(allEventsTable.roiPrecantageSide1-allEventsTable.roiPrecantageSide2);
                currMinusSig = abs(currSigEvents01.roiPrecantageSide1-currSigEvents01.roiPrecantageSide2);
                PercSidesMinusPerLearningStageAllMice.(char(xLabels(expIndex))) = [PercSidesMinusPerLearningStageAllMice.(char(xLabels(expIndex))); currMinus];
                PercSidesMinusPerLearningStageAllMiceSigEvents.(char(xLabels(expIndex))) = [PercSidesMinusPerLearningStageAllMiceSigEvents.(char(xLabels(expIndex))); currMinusSig];
                
                currMeanAmp = meanAmpPerMouse(animalIndex);
                currSmallEventsTable = allEventsTable(allEventsTable.H<=meanAmpPerMouse(animalIndex), :);
                currSmallEventsCount = size(currSmallEventsTable, 1);
                currSigEventsSmallEvents01 = currSmallEventsTable(currSmallEventsTable.MantelPval<=0.01, :);
                currCountSmallEventsSig = size(currSigEventsSmallEvents01, 1);
                matrix_percSig01MantelOutOfSmallEvents(animalIndex, expIndex) = currCountSmallEventsSig/currSmallEventsCount;
                
                % save all amps of significant mantel events for all mice
                % together, per day
                SigEventsAmplitudePerDayAllMice.(char(xLabels(expIndex))) = [SigEventsAmplitudePerDayAllMice.(char(xLabels(expIndex))); currEventsAmpSigMantel01];
                
                % save per learning stage all participation (ROI
                % recruitment) for all mice together, for events that the
                % other side didn't participate in
                ZeroParticipationAllOtherSideParticipationAllMicePerDay.(char(xLabels(expIndex))) = [ZeroParticipationAllOtherSideParticipationAllMicePerDay.(char(xLabels(expIndex))); currAllOtherSideParticipation];
            end

            figure(f_histograms_0participationOtherSideParticipation); nexttile; hold on;
            titleP = [animalsNames(animalIndex)+ " - day " + expIndex];
            histogram(currAllOtherSideParticipation, 'Normalization','probability', BinWidth=0.05, FaceColor=c(expIndex,:));
            xlabel('ROI recruitment of the only active side'); ylabel('Probability'); title(titleP);
%             ylim([0 0.7]); 

            figure(f_histograms_SigMantelEventsAmplitude01); nexttile; hold on;
            titleP = [animalsNames(animalIndex)+ " - day " + expIndex];
            histogram(currEventsAmpSigMantel01, 'Normalization','probability', BinWidth=0.05, FaceColor=c(expIndex,:));
            xlabel('Events Amplitudes of Sig Mantel Events 0.01'); ylabel('Probability'); title(titleP);
%             ylim([0 0.7]); 

            figure(f_histograms_SigMantelEventsAmplitude05); nexttile; hold on;
            titleP = [animalsNames(animalIndex)+ " - day " + expIndex];
            histogram(currEventsAmpSigMantel05, 'Normalization','probability', BinWidth=0.05, FaceColor=c(expIndex,:));
            xlabel('Events Amplitudes of Sig Mantel Events 0.05'); ylabel('Probability'); title(titleP);
%             ylim([0 0.7]); 

        
            clear 'allEventsTable';
        end
        
        currSR = string(experimentsSRPercentage(animalIndex , :));
        xlabel_fig = strcat(currSR(1:currCountExp)', repmat(" - ", numel(currSR(1:currCountExp)), 1), experimentsDates(animalIndex, [1:currCountExp])');
        xlabel_fig = strrep(xlabel_fig, '_', '-');
        
        x_data = experimentsSR(animalIndex, :);
        x_data = x_data(~isnan(x_data));
        xtitle = "Success rates %";
        titleP = animalsNames(animalIndex);

        %% regular AllEventsTable
        % #events/trial
        figure(f_events_count); nexttile; hold on;
        y_data = count_eventsPerTrial.(char(fields(animalIndex)));
        ytitle = "# Events Per Trial";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
       
        % percentage of significant mantel events (pval<0.01)
        figure(f_percentages_mantel01); nexttile; hold on;
        y_data = mantel_perc_sig01.(char(fields(animalIndex)));
        ytitle = "% mantel sig 0.01";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

         % percentage of significant mantel events (pval<0.05)
        figure(f_percentages_mantel05); nexttile; hold on;
        y_data = mantel_perc_sig05.(char(fields(animalIndex)));
        ytitle = "% mantel sig 0.05";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
       
        figure(f_percentages_mantel_ylim); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max percentage for later use in ylim in figures
        if max(y_data)>maxmantelspercentage
            maxmantelspercentage = max(y_data);
        end

        % percentage of significant mantel events (pval<0.01)
        figure(f_count_mantel01); nexttile; hold on;
        y_data = mantel_countPerTrial_sig01.(char(fields(animalIndex)));
        ytitle = "# mantel sig 0.01 per trial";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_count_mantel05); nexttile; hold on;
        y_data = mantel_countPerTrial_sig05.(char(fields(animalIndex)));
        ytitle = "# mantel sig 0.05 per trial";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
        
        figure(f_count_mantel_ylim); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max count for later use in ylim in figures
        if max(y_data)>maxmantelcount
            maxmantelcount = max(y_data);
        end
        
        figure(f_values_mantel_all); nexttile; hold on;
        y_data = mantel_values_All_avg.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - all";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_values_mantel_sig01); nexttile; hold on;
        y_data = mantel_values_Sig01_avg.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - sig01 only";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        %% AllEventsTable_withoutNeg
        % #events/trial
        figure(f_events_count_withoutNeg); nexttile; hold on;
        y_data = count_eventsPerTrial_withoutNeg.(char(fields(animalIndex)));
        ytitle = "# Events Per Trial - without negative mantel events";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);


        % percentage of significant mantel events (pval<0.01)
        figure(f_percentages_mantel_withoutNeg); nexttile; hold on;
        y_data = mantel_perc_sig01_withoutNeg.(char(fields(animalIndex)));
        ytitle = "% mantel sig 0.01 - withoutNeg";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
       
        figure(f_percentages_mantel_ylim_withoutNeg); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max percentage for later use in ylim in figures
        if max(y_data)>maxmantelspercentage_withoutNeg
            maxmantelspercentage_withoutNeg = max(y_data);
        end

        % percentage of significant mantel events (pval<0.01)
        figure(f_count_mantel_withoutNeg); nexttile; hold on;
        y_data = mantel_countPerTrial_sig01_withoutNeg.(char(fields(animalIndex)));
        ytitle = "# mantel sig 0.01 per trial - withoutNeg";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
        
        figure(f_count_mantel_ylim_withoutNeg); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max count for later use in ylim in figures
        if max(y_data)>maxmantelcount_withoutNeg
            maxmantelcount_withoutNeg = max(y_data);
        end
        
        figure(f_values_mantel_all_withoutNeg); nexttile; hold on;
        y_data = mantel_values_All_avg_withoutNeg.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - all - withoutNeg";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_values_mantel_sig01_withoutNeg); nexttile; hold on;
        y_data = mantel_values_Sig01_avg_withoutNeg.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - sig01 only - withoutNeg";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        
        %% AllEventsTable_NegIsZero
        % percentage of significant mantel events (pval<0.01)
        figure(f_percentages_mantel_NegIsZero); nexttile; hold on;
        y_data = mantel_perc_sig01_NegIsZero.(char(fields(animalIndex)));
        ytitle = "% mantel sig 0.01 - NegIsZero";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
       
        figure(f_percentages_mantel_ylim_NegIsZero); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max percentage for later use in ylim in figures
        if max(y_data)>maxmantelspercentage_NegIsZero
            maxmantelspercentage_NegIsZero = max(y_data);
        end

        % percentage of significant mantel events (pval<0.01)
        figure(f_count_mantel_NegIsZero); nexttile; hold on;
        y_data = mantel_countPerTrial_sig01_NegIsZero.(char(fields(animalIndex)));
        ytitle = "# mantel sig 0.01 per trial - NegIsZero";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
        
        figure(f_count_mantel_ylim_NegIsZero); nexttile; hold on;
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        % save the max count for later use in ylim in figures
        if max(y_data)>maxmantelcount_NegIsZero
            maxmantelcount_NegIsZero = max(y_data);
        end
        
        figure(f_values_mantel_all_NegIsZero); nexttile; hold on;
        y_data = mantel_values_All_avg_NegIsZero.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - all - NegIsZero";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_values_mantel_sig01_NegIsZero); nexttile; hold on;
        y_data = mantel_values_Sig01_avg_NegIsZero.(char(fields(animalIndex)));
        ytitle = "Mantel per event - average values - sig01 only - NegIsZero";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);


        figure(f_histograms_0participationOtherSideParticipation); 
        titleS = char(["\" + animalField + "_histograms_recruitment0otherside"]);
        mysave(f_histograms_0participationOtherSideParticipation, [folderPath, titleS]);
        close(f_histograms_0participationOtherSideParticipation);

        figure(f_histograms_SigMantelEventsAmplitude01); 
        titleS = char(["\" + animalField + "_histograms_amplitudesSigMantelEvents01"]);
        mysave(f_histograms_SigMantelEventsAmplitude01, [folderPath, titleS]);
        close(f_histograms_SigMantelEventsAmplitude01);

        figure(f_histograms_SigMantelEventsAmplitude05); 
        titleS = char(["\" + animalField + "_histograms_amplitudesSigMantelEvents05"]);
        mysave(f_histograms_SigMantelEventsAmplitude05, [folderPath, titleS]);
        close(f_histograms_SigMantelEventsAmplitude05);

        

        clear 'xlabel_fig';
    end

    for i=1:animalsCount
        figure(f_percentages_mantel_ylim); nexttile(i);
        ylim([0 maxmantelspercentage]);

        figure(f_count_mantel_ylim); nexttile(i);
        ylim([0 maxmantelcount]);
      
    end
  
    % save the AllEventsTable figures
    mysave(f_percentages_mantel01, [folderPath, '/f_percentages_mantel_sig01']);
    mysave(f_percentages_mantel05, [folderPath, '/f_percentages_mantel_sig05']);
    mysave(f_count_mantel01, [folderPath, '/f_count_mantel_sig01']);
    mysave(f_count_mantel05, [folderPath, '/f_count_mantel_sig05']);
    mysave(f_percentages_mantel_ylim, [folderPath, '/f_percentages_mantel_sig01_ylim']);
    mysave(f_count_mantel_ylim, [folderPath, '/f_count_mantel_sig01_ylim']);
    mysave(f_values_mantel_all, [folderPath, '/f_values_mantel_all']);
    mysave(f_values_mantel_sig01, [folderPath, '/f_values_mantel_sig01']);
    mysave(f_events_count, [folderPath, '/f_events_count']);
    
    % save the AllEventsTable_withoutNeg figures
    mysave(f_percentages_mantel_withoutNeg, [folderPath, '/f_percentages_mantel_sig01_withoutNeg']);
    mysave(f_count_mantel_withoutNeg, [folderPath, '/f_count_mantel_sig01_withoutNeg']);
    mysave(f_percentages_mantel_ylim_withoutNeg, [folderPath, '/f_percentages_mantel_sig01_ylim_withoutNeg']);
    mysave(f_count_mantel_ylim_withoutNeg, [folderPath, '/f_count_mantel_sig01_ylim_withoutNeg']);
    mysave(f_values_mantel_all_withoutNeg, [folderPath, '/f_values_mantel_all_withoutNeg']);
    mysave(f_values_mantel_sig01_withoutNeg, [folderPath, '/f_values_mantel_sig01_withoutNeg']);
    mysave(f_events_count_withoutNeg, [folderPath, '/f_events_count_withoutNeg']);


    % save the AllEventsTable_NegIsZero figures
    mysave(f_percentages_mantel_NegIsZero, [folderPath, '/f_percentages_mantel_sig01_NegIsZero']);
    mysave(f_count_mantel_NegIsZero, [folderPath, '/f_count_mantel_sig01_NegIsZero']);
    mysave(f_percentages_mantel_ylim_NegIsZero, [folderPath, '/f_percentages_mantel_sig01_ylim_NegIsZero']);
    mysave(f_count_mantel_ylim_NegIsZero, [folderPath, '/f_count_mantel_sig01_ylim_NegIsZero']);
    mysave(f_values_mantel_all_NegIsZero, [folderPath, '/f_values_mantel_all_NegIsZero']);
    mysave(f_values_mantel_sig01_NegIsZero, [folderPath, '/f_values_mantel_sig01_NegIsZero']);
    
    close all;

    save(fullfile(folderPath, 'workspace.mat'));
    
    if (doBoxPlots)

        if (padForMissingExpert)
            %pad the missing cells with NaN
            for animalIndex = 1:animalsCount
                if length(mantel_perc_sig01.(char(fields(animalIndex))))<4
                    mantel_perc_sig01.(char(fields(animalIndex)))(4) = nan;
                    mantel_perc_sig05.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig01.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig05.(char(fields(animalIndex)))(4) = nan;
                    count_eventsPerTrial.(char(fields(animalIndex)))(4) = nan;
                    mantel_values_All_avg.(char(fields(animalIndex)))(4) = nan;
                    mantel_values_Sig01_avg.(char(fields(animalIndex)))(4) = nan;
                    mantel_values_Sig05_avg.(char(fields(animalIndex)))(4) = nan;
                    mantel_perc_sig01_LargeEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig01_LargeEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_perc_sig05_LargeEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig05_LargeEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_values_All_avg_LargeEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_perc_sig01_SmallEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig01_SmallEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_perc_sig05_SmallEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_countPerTrial_sig05_SmallEvents.(char(fields(animalIndex)))(4) = nan;
                    mantel_values_All_avg_SmallEvents.(char(fields(animalIndex)))(4) = nan;
                    ZeroParticipationAvgOtherSideParticipationPerMousePerDay.(char(fields(animalIndex)))(4) = nan;
                    ZeroParticipationEventsPercentagePerMousePerDay.(char(fields(animalIndex)))(4) = nan;
                    ZeroParticipationSig01MantelEventsPercentagePerMousePerDay.(char(fields(animalIndex)))(4) = nan;
                    ZeroParticipationSig05MantelEventsPercentagePerMousePerDay.(char(fields(animalIndex)))(4) = nan;
                    ZeroParticipationAvgEventsAmpPerMousePerDay.(char(fields(animalIndex)))(4) = nan;
                end
            end
        end
        
        
        
        if isCNO
            clrscount = 5;
            strt = 2;
        else
            clrscount = 4;
            strt = 2;
        end
        c = createColorsMatrix(clrscount, isCNO);
        currColors = c([strt:clrscount], :);

        save(fullfile(folderPath, 'workspace.mat'));
        
        f_boxplots_mantelCountPerc = figure('Position', [100, 100, 2500, 1500]);
        f_boxplots_mantelCountPerc_withlines = figure('Position', [100, 100, 2500, 1500]);

        % percentage of significant mantel events pval<=0.01 & normalized
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        perc_mantel_sig01_matrix = cell2mat(struct2cell(mantel_perc_sig01));
        titleP = "% of sig mantel events p<0.01";
        coloredBoxTile(perc_mantel_sig01_matrix*100, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig01_matrix*100, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        perc_mantel_sig01_matrix_normalized = perc_mantel_sig01_matrix ./ perc_mantel_sig01_matrix(:,1);
        titleP = "ratio of change of % of sig mantel events p<0.01";
        coloredBoxTile(perc_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);

        % percentage of significant mantel events pval<=0.05 & normalized
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        perc_mantel_sig05_matrix = cell2mat(struct2cell(mantel_perc_sig05));
        titleP = "% of sig mantel events p<0.05";
        coloredBoxTile(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        perc_mantel_sig05_matrix_normalized = perc_mantel_sig05_matrix ./ perc_mantel_sig05_matrix(:,1);
        titleP = "ratio of change of % of sig mantel events p<0.05";
        coloredBoxTile(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
        
        % count/trial of significant mantel events pval<=0.01 & normalized
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        count_mantel_sig01_matrix = cell2mat(struct2cell(mantel_countPerTrial_sig01));
        titleP = "# sig mantel events p<0.01 per trial";
        coloredBoxTile(count_mantel_sig01_matrix, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig01_matrix, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        count_mantel_sig01_matrix_normalized = count_mantel_sig01_matrix ./ count_mantel_sig01_matrix(:,1);
        titleP = "ratio of change of # sig mantel events p<0.01 per trial";
        coloredBoxTile(count_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);

        % count/trial of significant mantel events pval<=0.05 & normalized
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        count_mantel_sig05_matrix = cell2mat(struct2cell(mantel_countPerTrial_sig05));
        titleP = "# sig mantel events p<0.05 per trial";
        coloredBoxTile(count_mantel_sig05_matrix, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig05_matrix, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc);
        nexttile; hold on;
        count_mantel_sig05_matrix_normalized = count_mantel_sig05_matrix ./ count_mantel_sig05_matrix(:,1);
        titleP = "ratio of change of # sig mantel events p<0.05 per trial";
        coloredBoxTile(count_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
        figure(f_boxplots_mantelCountPerc_withlines);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
        
        mysave(f_boxplots_mantelCountPerc, [folderPath, '/f_boxplots_mantelCountPerc_AllMice']);
        mysave(f_boxplots_mantelCountPerc_withlines, [folderPath, '/f_boxplots_mantelCountPerc_withlines_AllMice']);

        f_boxplots_mantelValues = figure('Position', [100, 100, 2500, 1500]);

        nexttile; hold on;
        count_eventsPerTrial_matrix = cell2mat(struct2cell(count_eventsPerTrial));
        titleP = "# events per trial";
        coloredBoxTile(count_eventsPerTrial_matrix, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(count_eventsPerTrial_matrix, currColors, xLabels, titleP);

        nexttile; hold on;
        mantel_values_All_avg_matrix = cell2mat(struct2cell(mantel_values_All_avg));
        titleP = "average mantel value - all events";
        coloredBoxTile(mantel_values_All_avg_matrix, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(mantel_values_All_avg_matrix, currColors, xLabels, titleP);

        nexttile; hold on;
        mantel_values_Sig01_avg_matrix = cell2mat(struct2cell(mantel_values_Sig01_avg));
        titleP = "average mantel value - sig events 0.01";
        coloredBoxTile(mantel_values_Sig01_avg_matrix, currColors, xLabels, titleP);

        nexttile; hold on;
        mantel_values_Sig05_avg_matrix = cell2mat(struct2cell(mantel_values_Sig05_avg));
        titleP = "average mantel value - sig events 0.05";
        coloredBoxTile(mantel_values_Sig05_avg_matrix, currColors, xLabels, titleP);
        
        mysave(f_boxplots_mantelValues, [folderPath, '/f_boxplots_mantelValues']);

        close all;
        save(fullfile(folderPath, 'workspace.mat'));

        %% large events figures
        % with and without lines
        f_boxplots_mantelLargeEvents = figure('Position', [100, 100, 2500, 1500]);
        nexttile; hold on;
        perc_mantel_sig01_matrix_largeEvents = cell2mat(struct2cell(mantel_perc_sig01_LargeEvents));
        titleP = "% of sig mantel events p<0.01 out of large events";
        coloredBoxTile(perc_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);

        nexttile; hold on;
        count_mantel_sig01_matrix_largeEvents = cell2mat(struct2cell(mantel_countPerTrial_sig01_LargeEvents));
        titleP = "# large sig mantel events p<0.01 per trial";
        coloredBoxTile(count_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);

        nexttile; hold on;
        perc_mantel_sig05_matrix_largeEvents = cell2mat(struct2cell(mantel_perc_sig05_LargeEvents));
        titleP = "% of sig mantel events p<0.05 out of large events";
        coloredBoxTile(perc_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);

        nexttile; hold on;
        count_mantel_sig05_matrix_largeEvents = cell2mat(struct2cell(mantel_countPerTrial_sig05_LargeEvents));
        titleP = "# large sig mantel events p<0.05 per trial";
        coloredBoxTile(count_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);

        nexttile; hold on;
        mantel_values_All_avg_matrix_largeEvents = cell2mat(struct2cell(mantel_values_All_avg_LargeEvents));
        titleP = "average mantel value - large events";
        coloredBoxTile(mantel_values_All_avg_matrix_largeEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(mantel_values_All_avg_matrix_largeEvents, currColors, xLabels, titleP);

        mysave(f_boxplots_mantelLargeEvents, [folderPath, '/f_boxplots_mantelLargeEvents']);

        %% same but for small events
        f_boxplots_mantelSmallEvents = figure('Position', [100, 100, 2500, 1500]);
        % mantel sig 0.01
        % percentage
        nexttile; hold on;
        perc_mantel_sig01_matrix_smallEvents = cell2mat(struct2cell(mantel_perc_sig01_SmallEvents));
        titleP = "% of sig mantel events p<0.01 out of small events";
        coloredBoxTile(perc_mantel_sig01_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig01_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        % count/trial
        count_mantel_sig01_matrix_smallEvents = cell2mat(struct2cell(mantel_countPerTrial_sig01_SmallEvents));
        titleP = "# small sig mantel events p<0.01 per trial";
        coloredBoxTile(count_mantel_sig01_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig01_matrix_smallEvents, currColors, xLabels, titleP);

        % mantel sig 0.05
        % percentage
        nexttile; hold on;
        perc_mantel_sig05_matrix_smallEvents = cell2mat(struct2cell(mantel_perc_sig05_SmallEvents));
        titleP = "% of sig mantel events p<0.05 out of small events";
        coloredBoxTile(perc_mantel_sig05_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(perc_mantel_sig05_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        % count/trial
        count_mantel_sig05_matrix_smallEvents = cell2mat(struct2cell(mantel_countPerTrial_sig05_SmallEvents));
        titleP = "# small sig mantel events p<0.05 per trial";
        coloredBoxTile(count_mantel_sig05_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(count_mantel_sig05_matrix_smallEvents, currColors, xLabels, titleP);

        nexttile; hold on;
        mantel_values_All_avg_matrix_smallEvents = cell2mat(struct2cell(mantel_values_All_avg_SmallEvents));
        titleP = "average mantel value - small events";
        coloredBoxTile(mantel_values_All_avg_matrix_smallEvents, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(mantel_values_All_avg_matrix_smallEvents, currColors, xLabels, titleP);

        
       
        mysave(f_boxplots_mantelSmallEvents, [folderPath, '/f_boxplots_mantelSmallEvents']);
        
        close all;
        save(fullfile(folderPath, 'workspace.mat'));


        % histograms
        f_histograms_sigMantelEventsAmpsAllMice = figure('Position', [100, 100, 2500, 1500]);
        f_histograms_EventsWith0ParticionOneSide_AllMice = figure('Position', [100, 100, 2500, 1500]);

        % per each learning stage
        for learningStageIndex = 1:learningStagesCount

            currField = char(xLabels(learningStageIndex));

            figure(f_histograms_EventsWith0ParticionOneSide_AllMice);
            nexttile; hold on;
            histogram(ZeroParticipationAllOtherSideParticipationAllMicePerDay.(currField), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(learningStageIndex,:));
            titleF = ['ROI recruitment of 0 participation events one side - ', currField]; title(titleF);
            ylabel('% ROI recruitment'); xlabel('Probability');

            figure(f_histograms_sigMantelEventsAmpsAllMice);
            nexttile; hold on;
            histogram(SigEventsAmplitudePerDayAllMice.(currField), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(learningStageIndex,:));
            titleF = ['Significant Mantel Events Amplitudes - ', currField]; title(titleF); 
            xlabel('DF/F'); ylabel('Probability');

        end

        numFields = length(xLabels);
        f_shuffling_PercSig01 = figure('Position', [100, 100, 2500, 1500]);
        f_shuffling_CountSig01 = figure('Position', [100, 100, 2500, 1500]);
        f_shuffling_AvgMantelVal = figure('Position', [100, 100, 2500, 1500]);
       
        pvalue_shuffledMatrix.PercSig01 = nan(numFields, numFields);
        pvalue_shuffledMatrix.CountSig01 = nan(numFields, numFields);
        pvalue_shuffledMatrix.AvgMantelVal = nan(numFields, numFields);

        % for comparisons
        for rowIdx = 1:size(comparisonMatrixStatisticsShuffle, 1)
            field1 = comparisonMatrixStatisticsShuffle(rowIdx, 1);
            field1_char = char(xLabels(field1));
            field2 = comparisonMatrixStatisticsShuffle(rowIdx, 2);
            field2_char = char(xLabels(field2));

            figure(f_histograms_sigMantelEventsAmpsAllMice); nexttile; hold on;
            histogram(SigEventsAmplitudePerDayAllMice.(field1_char), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1,:));
            histogram(SigEventsAmplitudePerDayAllMice.(field2_char), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2,:));
            titleF = ['Significant Mantel Events Amplitudes - ', field1_char, ' vs ', field2_char];
            legend(field1_char, field2_char); title(titleF); 
            xlabel('DF/F'); ylabel('Probability');

            figure(f_histograms_EventsWith0ParticionOneSide_AllMice); nexttile; hold on;
            histogram(ZeroParticipationAllOtherSideParticipationAllMicePerDay.(field1_char), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field1,:));
            histogram(ZeroParticipationAllOtherSideParticipationAllMicePerDay.(field2_char), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field2,:));
            titleF = ['ROI recruitment of 0 participation events one side - ', field1_char, ' vs ', field2_char];
            legend(field1_char, field2_char); title(titleF);
            ylabel('% ROI recruitment'); xlabel('Probability');

            figure(f_shuffling_PercSig01)
            titleF = ['% mantel events sig pval<0.01 - ', field1_char, ' vs ', field2_char];
            pvalue_shuffledMatrix.PercSig01(field2, field1) = amplitudePermTestingWithFig(perc_mantel_sig01_matrix(:, [field2 field1]), f_shuffling_PercSig01, titleF);
            
            figure(f_shuffling_CountSig01)
            titleF = ['# per trial mantel events sig pval<0.01 - ', field1_char, ' vs ', field2_char];
            pvalue_shuffledMatrix.CountSig01(field2, field1) = amplitudePermTestingWithFig(count_mantel_sig01_matrix(:, [field2 field1]), f_shuffling_CountSig01, titleF);
            
            figure(f_shuffling_AvgMantelVal)
            titleF = ['Mantel per event average value for all events - ', field1_char, ' vs ', field2_char];
            pvalue_shuffledMatrix.AvgMantelVal(field2, field1) = amplitudePermTestingWithFig(mantel_values_All_avg_matrix(:, [field2 field1]), f_shuffling_AvgMantelVal, titleF);            
        
        end

        figure(f_histograms_EventsWith0ParticionOneSide_AllMice);
        nexttile; hold on;
        matrix_avgRecruitmentOtherSide0 = cell2mat(struct2cell(ZeroParticipationAvgOtherSideParticipationPerMousePerDay));
        titleP = "Avg Recruitment of ROIs in events with 0 participation in other side";
        coloredBoxTile(matrix_avgRecruitmentOtherSide0, currColors, xLabels, titleP);
        nexttile; hold on;
        coloredBoxTile_withLines(matrix_avgRecruitmentOtherSide0, currColors, xLabels, titleP);
        
        %% zero participation figures
        f_boxplots_ZeroParticipation = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
        % % of events with 0 participation in one side or the other
        nexttile; hold on;
        matrix_zeroParticipationPerc = cell2mat(struct2cell(ZeroParticipationEventsPercentagePerMousePerDay));
        titleP = "% of events with 0 participation in one side";
        coloredBoxTile(matrix_zeroParticipationPerc, currColors, xLabels, titleP);
        % how many of them were significant 0.01 or 0.05?
        % [zero participation sig mantel / zero participation]
        nexttile; hold on;
        matrix_zeroParticipationSigMantel01Perc = cell2mat(struct2cell(ZeroParticipationSig01MantelEventsPercentagePerMousePerDay));
        titleP = "% of sig mantel events 0.01 out of all events with 0 participation in one side";
        coloredBoxTile(matrix_zeroParticipationSigMantel01Perc, currColors, xLabels, titleP);
         nexttile; hold on;
        matrix_zeroParticipationSigMantel05Perc = cell2mat(struct2cell(ZeroParticipationSig05MantelEventsPercentagePerMousePerDay));
        titleP = "% of sig mantel events 0.05 out of all events with 0 participation in one side";
        coloredBoxTile(matrix_zeroParticipationSigMantel05Perc, currColors, xLabels, titleP);
        nexttile; hold on;
        titleP = "Avg Recruitment of ROIs in events with 0 participation in other side";
        coloredBoxTile(matrix_avgRecruitmentOtherSide0, currColors, xLabels, titleP);
        nexttile; hold on;
        matrix_zeroParticipationAvgEventsAmp = cell2mat(struct2cell(ZeroParticipationAvgEventsAmpPerMousePerDay));
        titleP = "Avg amplitudes of all events with 0 participation in one side";
        coloredBoxTile(matrix_zeroParticipationAvgEventsAmp, currColors, xLabels, titleP);
        mysave(f_boxplots_ZeroParticipation, [folderPath, '/f_boxplots_ZeroParticipation']);

        %% same but with lines
        f_boxplots_ZeroParticipation_withlines = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
        nexttile; hold on;
        titleP = "% of events with 0 participation in one side";
        coloredBoxTile_withLines(matrix_zeroParticipationPerc, currColors, xLabels, titleP);
        nexttile; hold on;
        titleP = "% of sig mantel events out of all events with 0 participation in one side";
        coloredBoxTile_withLines(matrix_zeroParticipationSigMantel01Perc, currColors, xLabels, titleP);
        nexttile; hold on;
        titleP = "Avg Recruitment of ROIs in events with 0 participation in other side";
        coloredBoxTile_withLines(matrix_avgRecruitmentOtherSide0, currColors, xLabels, titleP);
        nexttile; hold on;
        titleP = "Avg amplitudes of all events with 0 participation in one side";
        coloredBoxTile_withLines(matrix_zeroParticipationAvgEventsAmp, currColors, xLabels, titleP);
        mysave(f_boxplots_ZeroParticipation_withlines, [folderPath, '/f_boxplots_ZeroParticipation_withlines']);


        mysave(f_histograms_sigMantelEventsAmpsAllMice, [folderPath, '/f_histograms_sigMantelEventsAmpsAllMice']);
        mysave(f_histograms_EventsWith0ParticionOneSide_AllMice, [folderPath, '/f_histograms_EventsWith0ParticionOneSide_AllMice']);
        mysave(f_shuffling_PercSig01, [folderPath, '/f_shuffling_PercSig01']);
        mysave(f_shuffling_CountSig01, [folderPath, '/f_shuffling_CountSig01']);
        mysave(f_shuffling_AvgMantelVal, [folderPath, '/f_shuffling_AvgMantelVal']);

        close all;
    end

    close all;
    save(fullfile(folderPath, 'workspace.mat'));

end