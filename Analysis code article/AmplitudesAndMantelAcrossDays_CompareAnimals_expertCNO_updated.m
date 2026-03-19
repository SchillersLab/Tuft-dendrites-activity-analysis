function AmplitudesAndMantelAcrossDays_CompareAnimals_expertCNO_updated
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run82B - expert CNO, N=8, Mice = 7 - colors';
    excelPath = 'expert control CNO local comparisons.xlsx';
    excelPathSR = 'expert control CNO local comparisons - SR.xlsx';
    % small cells indexes, so they are not taken into consideration in
    % mantel analysis
    % CT113-N1, CT113-N3, CT113-N5, CT118-N1
%     cellsIndexesToIgnoreInMantel = [6:8, 10];
    cellsIndexesToIgnoreInMantel = [100 101]; % if there are no cells5rbhto remove
    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);
    data_figure1HistogramsCompare = [1 2]; % which fields to compare in histogram figure 
    comparisonMatrix = [1 2]; 
    mkNewFolder(folderPath);
    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    experimentsSRPercentage = string(cellfun(@(x) [num2str(x*100) '%'], num2cell(experimentsSR), 'UniformOutput', false));

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);
    animalsNames = table2array(tableSummaryResults(:, 1));
    animalsCount = size(experimentsDirectories, 1);
 
    
    if contains(runnerNumber, 'CNO')
        expert_color = [36 95 155]/250;
        CNO_color = [181 45 0]/250;c
        currColors = [expert_color; CNO_color];
        xLabels = ["ExpertControl", "ExpertCNOLocal"];
    else
        expert_color = [0.4660 0.6740 0.1880];
        ringer_color = [90 130 126]/250;
        currColors = [expert_color; ringer_color];
        xLabels = ["ExpertControl", "ExpertRinger"];
    end
    

    titleP = "Success rates across days";
    f_SR = figure; nexttile; hold on; 
    coloredBoxTile_filled(experimentsSR*100, currColors, xLabels, titleP);
    ylabel("Success Rate (%)"); ylim([0 100]); xtickangle(0)
    mysave(f_SR, [folderPath, char(["\f_SR"])]);

    expCount = size(experimentsDirectories, 1);
    learningStagesCount = length(experimentsLabels);

    % get the mean amplitude per mouse for these experiments (to later use
    % in large and small events)
    meanAmpPerMouse = MeanAmplitudePerMouse_AllExperiments(experimentsDirectories);
    f_avg_amp = figure('Position', [100, 100, 2500, 1500]);
    f_AUC = figure('Position', [100, 100, 2500, 1500]);
    f_AUC_ROIRecruitment = figure('Position', [100, 100, 2500, 1500]);
    f_perc_large = figure('Position', [100, 100, 2500, 1500]);
    f_countPerTrial_large = figure('Position', [100, 100, 2500, 1500]);
    f_countPerTrial_events = figure('Position', [100, 100, 2500, 1500]);
    f_perc_small = figure('Position', [100, 100, 2500, 1500]);
    f_countPerTrial_small = figure('Position', [100, 100, 2500, 1500]);
    f_avg_percRecruitment = figure('Position', [100, 100, 2500, 1500]);
    f_zeroSidePerc = figure('Position', [100, 100, 2500, 1500]);
    f_zeroSideAvg = figure('Position', [100, 100, 2500, 1500]);

    % for events count
    f_eventsCount = figure('Position', [100, 100, 2500, 1500]);

    % for mantel
    f_percentages_mantel01 = figure('Position', [100, 100, 2500, 1500]);
    f_percentages_mantel05 = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel01 = figure('Position', [100, 100, 2500, 1500]);
    f_count_mantel05 = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_all = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_sig01 = figure('Position', [100, 100, 2500, 1500]);
    f_values_mantel_sig05 = figure('Position', [100, 100, 2500, 1500]);

    pdfValueX = 0:0.05:3; % will be equivalent to df/f
    pdfValueXROIRecruitment = 0:0.025:1; % will be % of ROIs recruited per event

    for learningStageIndex = 1:length(xLabels)
            amplitudesPerLearningStageAllMice.(char(xLabels(learningStageIndex))) = [];
            avgROIsActivePerLearningStageAllMice.(char(xLabels(learningStageIndex))) = [];
           
    end
    eventsCount_matrix = nan(animalsCount, length(xLabels));

    for animalIndex = 1:animalsCount
        for dayIndex = 1:learningStagesCount
            animalField = string(animalsNames(animalIndex)); animalField = strrep(animalField, "-", "_");
            dayField = char(experimentsLabels(dayIndex));
            
            % define structs to save amplitude values (per mouse per day)
            allAmpValuesPerMousePerDay.(animalField).(dayField) = [];
            allAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = [];
            % will have the values of large events for each animal for each
            % day (array for each day)
            largeAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = [];
            % will have the % of large events for each animal (array) (one
            % value per day, an array per animal)
            largeAmpPercPerMousePerDay_MinusBaseline.(animalField) = [];
            % #per trial of large events per mouse per training day
            largeAmpCountPerMousePerDay_MinusBaseline.(animalField) = [];
            % frequency of large events (#large events/time)
            largeAmpFreqPerMousePerDay_MinusBaseline.(animalField) = [];
            % same as before but for small events
            smallAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = [];
            smallAmpPercPerMousePerDay_MinusBaseline.(animalField) = [];
            smallAmpCountPerMousePerDay_MinusBaseline.(animalField) = [];
            smallAmpFreqPerMousePerDay_MinusBaseline.(animalField) = [];
            % AUC per animal per day (array per animal, one val per day)
            AUCPerMousePerDay_MinusBaseline.(animalField) = [];
            % AVG amplitude per animal per day (array per animal, one val per day)
            AvgPerMousePerDay_MinusBaseline.(animalField) = [];

            % percentage of ROIs active in each event in each day per
            % mouse (mouse.day.array of % of ROIs active)
            percentageROIsActiveInEachDay.(animalField).(dayField) = [];
            % average of previous --> for each mouse [] array of average
            % ROI recruitment per day, one array for all experiments
            percentageROIsActiveInEachDayAvg.(animalField) = [];

            countEventsPerExperimentPerMouse.(animalField) = [];

            % define struct to save y value of PDF for each day (df/f)
            pdfValuesY_minusBaseline.(animalField).(dayField) = nan(1, length(pdfValueX));
        
            % define struct to save y value for PDF for ROI recruitment per
            % event 
            pdfValuesY_ROIRecruitment.(animalField).(dayField) = nan(1, length(pdfValueXROIRecruitment));
            % AUC for ROI recruitment
            AUCPerMousePerDay_ROIRecruitment.(animalField) = [];

            % to save % of events that one side was 0 participation
            ZeroParticipationEventsPercentagePerMousePerDay.(animalField) = [];
            % save the amplitude
            ZeroParticipationEventsAmplitudePerMousePerDay.(animalField) = [];

            wholeHemiAllPercOtherSide.(animalField).(dayField) = [];
            wholeHemiAvgPercOtherSide.(animalField) = [];
            wholeHemiAvgAmp.(animalField) = [];

            classifier_allEventsDataPerMousePerDay_MinusBaseline.(animalField).(dayField) = [];

            % if this animal is included in mantel analysis
            if ~ismember(animalIndex, cellsIndexesToIgnoreInMantel) 
                SigEventsAmplitudePerMousePerDay01.(animalField).(dayField) = [];
                SigEventsAmplitudePerMousePerDay05.(animalField).(dayField) = [];
            end
        end

        % for mantel
        if ~ismember(animalIndex, cellsIndexesToIgnoreInMantel) 
            count_eventsPerTrial.(char(animalField)) = [];
            mantel_perc_sig01.(char(animalField)) = [];
            mantel_countPerTrial_sig01.(char(animalField)) = [];
            mantel_values_All_avg.(char(animalField)) = [];
            mantel_values_Sig01_avg.(char(animalField)) = [];
            mantel_perc_sig05.(char(animalField)) = [];
            mantel_countPerTrial_sig05.(char(animalField)) = [];
            mantel_values_Sig05_avg.(char(animalField)) = [];

            mantel_perc_sig05_wilson.(char(animalField)) = [];
    
            % for large events
            mantel_perc_sig01_LargeEvents.(char(animalField)) = [];
            mantel_countPerTrial_sig01_LargeEvents.(char(animalField)) = [];
            mantel_values_All_avg_LargeEvents.(char(animalField)) = [];
            % for small events
            mantel_perc_sig01_SmallEvents.(char(animalField)) = [];
            mantel_countPerTrial_sig01_SmallEvents.(char(animalField)) = [];
            mantel_values_All_avg_SmallEvents.(char(animalField)) = [];
        end
        
        fields(animalIndex) = animalField;

    end

    
    
    figureWidth = 2500; figureHeight = 1500;
    f_pdfs_all = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; 
    
    for animalIndex = 1:animalsCount
        
        currDirectories = experimentsDirectories(animalIndex, :);
        currMeanAmp = meanAmpPerMouse(animalIndex); 
        animalField = string(animalsNames(animalIndex));
        animalField = strrep(animalField, "-", "_");
        animalsFields(animalIndex) = animalField;

        % check how many experiments we have for this mouse
        currCountExp = sum(~cellfun('isempty', currDirectories));
         
        figure (f_pdfs_all); nexttile; hold on; title("PDF of ", animalField);

        f_pdf_mouse_dff = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("PDF of ", animalField);
        f_pdf_mouse_ROIRecruitment = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("PDF of ", animalField);
        f_histogram_mouse_dff = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("PDF of ", animalField);
        f_histogram_mouse_ROIRecruitment = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("PDF of ", animalField);

        if ~ismember(animalIndex, cellsIndexesToIgnoreInMantel) 
            mantel_perc_sig01.(char(fields(animalIndex))) = nan(1, length(xLabels));
            mantel_countPerTrial_sig01.(char(fields(animalIndex))) = nan(1, length(xLabels));
            mantel_perc_sig05.(char(fields(animalIndex))) = nan(1, length(xLabels));
            mantel_countPerTrial_sig05.(char(fields(animalIndex))) = nan(1, length(xLabels));
        end

        f_histograms_SigMantelEventsAmplitude01 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("Amplitudes of sig (0.01) mantel events of ", animalField);
        f_histograms_SigMantelEventsAmplitude05 = figure('Position', [100, 100, figureWidth, figureHeight]); hold on; title("Amplitudes of sig (0.05) mantel events of ", animalField);


        for dayIndex = 1:learningStagesCount
            
            dayField = char(experimentsLabels(dayIndex));
            currDirectory = currDirectories(dayIndex);
            load(fullfile(char(currDirectory), 'allEventsTable.mat'));
            currExpAmplitudes = allEventsTable.H;
            % save how many events/trial each mouse had in each experiment
            currCountEvents = length(currExpAmplitudes);
            currTrialCount = countTrialsInFolder(char(currDirectory));
            currEventsPerTrial = currCountEvents/currTrialCount;
            countEventsPerExperimentPerMouse.(animalField) = [countEventsPerExperimentPerMouse.(animalField), currEventsPerTrial];


            allAmpValuesPerMousePerDay.(animalField).(dayField) = currExpAmplitudes;
            baselineToMinus = CalculateBaselineFromRunner(char(currDirectory));
            currExpAmplitudes_minusBaseline = currExpAmplitudes - baselineToMinus;
            allAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = currExpAmplitudes_minusBaseline;
            currPercROIsActive = CalculateROIsActiveInEachEvent(allEventsTable);
            percentageROIsActiveInEachDay.(animalField).(dayField) = currPercROIsActive;
            percentageROIsActiveInEachDayAvg.(animalField) = [percentageROIsActiveInEachDayAvg.(animalField), mean(currPercROIsActive)];
            
            % fill in the classifier data
            classifier_allEventsDataPerMousePerDay_MinusBaseline.(animalField).(dayField).H = currExpAmplitudes_minusBaseline;
            classifier_allEventsDataPerMousePerDay_MinusBaseline.(animalField).(dayField).Length = allEventsTable.event_end-allEventsTable.start;
            classifier_allEventsDataPerMousePerDay_MinusBaseline.(animalField).(dayField).Recruitment = currPercROIsActive;
            
            amplitudesPerLearningStageAllMice.(char(xLabels(dayIndex))) = [amplitudesPerLearningStageAllMice.(char(xLabels(dayIndex))); currExpAmplitudes_minusBaseline];
            avgROIsActivePerLearningStageAllMice.(char(xLabels(dayIndex))) = [avgROIsActivePerLearningStageAllMice.(char(xLabels(dayIndex))), currPercROIsActive];
            eventsCount_matrix(animalIndex, dayIndex) = currEventsPerTrial;

            figure (f_histogram_mouse_dff); nexttile; hold on
            titleP = [animalsNames(animalIndex)+ " - day " + dayIndex];
            histogram(currExpAmplitudes_minusBaseline, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(dayIndex,:));
            xlabel('DF/F'); ylabel('Probability'); title(titleP);
            xlim([0 3.5]); ylim([0 0.6]);

            % average amplitude of all events of this experiment
            AvgPerMousePerDay_MinusBaseline.(animalField) = [AvgPerMousePerDay_MinusBaseline.(animalField), mean(currExpAmplitudes_minusBaseline)];

            % large and small amplitudes values based on <>mean amp
            currLargeAmplitudes = currExpAmplitudes_minusBaseline(currExpAmplitudes_minusBaseline>=currMeanAmp);
            currSmallAmplitudes = currExpAmplitudes_minusBaseline(currExpAmplitudes_minusBaseline<currMeanAmp);

            currTime = currTrialCount*12;
            largeAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = currLargeAmplitudes;
            largeAmpPercPerMousePerDay_MinusBaseline.(animalField) = [largeAmpPercPerMousePerDay_MinusBaseline.(animalField), length(currLargeAmplitudes)/currCountEvents];
            largeAmpCountPerMousePerDay_MinusBaseline.(animalField) = [largeAmpCountPerMousePerDay_MinusBaseline.(animalField), length(currLargeAmplitudes)/currTrialCount];
            largeAmpFreqPerMousePerDay_MinusBaseline.(animalField) = [largeAmpFreqPerMousePerDay_MinusBaseline.(animalField), length(currLargeAmplitudes)/currTime];
            smallAmpValuesPerMousePerDay_MinusBaseline.(animalField).(dayField) = currSmallAmplitudes;
            smallAmpPercPerMousePerDay_MinusBaseline.(animalField) = [smallAmpPercPerMousePerDay_MinusBaseline.(animalField), length(currSmallAmplitudes)/currCountEvents];
            smallAmpCountPerMousePerDay_MinusBaseline.(animalField) = [smallAmpCountPerMousePerDay_MinusBaseline.(animalField), length(currSmallAmplitudes)/currTrialCount];
            smallAmpFreqPerMousePerDay_MinusBaseline.(animalField) = [smallAmpFreqPerMousePerDay_MinusBaseline.(animalField), length(currSmallAmplitudes)/currTime];
            
            figure(f_histogram_mouse_ROIRecruitment); nexttile; hold on;
            titleP = [animalsNames(animalIndex)+ " - day " + dayIndex];
            histogram(currPercROIsActive, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(dayIndex,:));
            xlabel('ROI recruitment (% ROIs active in each event'); ylabel('Probability'); title(titleP);
            ylim([0 0.7]); 

            % calculate the pdf for this experiment and save the values
            % in y1
            pd1 = fitdist(currExpAmplitudes_minusBaseline,'Kernel','Width', 0.05);
            % find the index in pdfValueX array that seperates small from large events according to meanAmp
            index = find(pdfValueX > currMeanAmp, 1); 
            y1 = pdf(pd1,pdfValueX);
            pdfValuesY_minusBaseline.(animalField).(dayField) = y1;
            figure (f_pdfs_all);
            plot(pdfValueX, y1, 'Color', currColors(dayIndex,:), 'LineWidth', 1.5);
            xlabel('df/f'); ylabel('PDF kernel');

            figure (f_pdf_mouse_dff);
            plot(pdfValueX, y1, 'Color', currColors(dayIndex,:), 'LineWidth', 1.5);
            xlabel('df/f'); ylabel('PDF kernel');

            % calculate area under the curve for the PDF function
            % starting from meanAmp+
            currAUC = trapz(pdfValueX(index:end), y1(index:end));
            AUCPerMousePerDay_MinusBaseline.(animalField) = [AUCPerMousePerDay_MinusBaseline.(animalField), currAUC];

            % same as before but for ROI recruitment
            pd1_recruitment = fitdist(currPercROIsActive','Kernel','Width', 0.01);
            y1_recruitment = pdf(pd1_recruitment,pdfValueXROIRecruitment);
            pdfValuesY_ROIRecruitment.(animalField).(dayField) = y1_recruitment;
            figure (f_pdf_mouse_ROIRecruitment);
            plot(pdfValueXROIRecruitment, y1_recruitment, 'Color', currColors(dayIndex,:), 'LineWidth', 1.5);
            xlabel('% ROIs active in each event (ROI recruitment)'); ylabel('PDF kernel');
            
            % check area under the curve above 50% recruitment
            index = find(pdfValueXROIRecruitment >= 0.5, 1);
            currAUC_ROIRecruitment = trapz(pdfValueXROIRecruitment(index:end), y1_recruitment(index:end));
            AUCPerMousePerDay_ROIRecruitment.(animalField) = [AUCPerMousePerDay_ROIRecruitment.(animalField), currAUC_ROIRecruitment];
        
            % get the experiment date as a label for later use in the
            % figure
            dir_txt = char(currDirectory);
            slash_positions = strfind(dir_txt, '\'); % find the \ in the directory
            start_index = slash_positions(8) + 1;
            experimentsDates(animalIndex, dayIndex) =  string(dir_txt(start_index : start_index + 7));
    
            % find the rows where one side or the other = 0
            rowIndexes = find(allEventsTable.roiPrecantageSide1 == 0 | allEventsTable.roiPrecantageSide2 == 0);
            ZeroParticipationEventsPercentagePerMousePerDay.(animalField) = [ZeroParticipationEventsPercentagePerMousePerDay.(animalField), length(rowIndexes)/size(allEventsTable, 1)];
            % save the amplitude
            ZeroParticipationEventsAmplitudePerMousePerDay.(animalField) = [ZeroParticipationEventsAmplitudePerMousePerDay.(animalField), mean(currExpAmplitudes_minusBaseline(rowIndexes))];

            % find rows where one side or the other = 1
            indexes1 = find(allEventsTable.roiPrecantageSide1==1 | allEventsTable.roiPrecantageSide2==1);
            % find percentage of other side for these events
            percval1 = min(allEventsTable.roiPrecantageSide1(indexes1), allEventsTable.roiPrecantageSide2(indexes1));
            % save all the percentages
            wholeHemiAllPercOtherSide.(animalField).(dayField) = percval1;
            % avg the percentages
            wholeHemiAvgPercOtherSide.(animalField) = [wholeHemiAvgPercOtherSide.(animalField) mean(percval1)];
            % save the average amplitudes
            wholeHemiAvgAmp.(animalField) = [wholeHemiAvgAmp.(animalField) mean(currExpAmplitudes_minusBaseline(indexes1))];
        
            %% mantel things
            if ~ismember(animalIndex, cellsIndexesToIgnoreInMantel) 
                % mantel pval<=0.01
                currSigEvents01 = allEventsTable(allEventsTable.MantelPval<=0.01, :);
                mantel_sig01_count = size(currSigEvents01, 1);
                mantel_perc_sig01.(animalField)(dayIndex) = mantel_sig01_count/currCountEvents;
                mantel_countPerTrial_sig01.(animalField)(dayIndex) = mantel_sig01_count/currTrialCount;
                mantel_values_Sig01_avg.(animalField)(dayIndex) = mean(currSigEvents01.MantelOut);
                currEventsAmpSigMantel01 = currSigEvents01.H-baselineToMinus;
                SigEventsAmplitudePerMousePerDay01.(animalField).(dayField) = currEventsAmpSigMantel01;
                % mantel pval<=0.05
                currSigEvents05 = allEventsTable(allEventsTable.MantelPval<=0.05, :);
                mantel_sig05_count = size(currSigEvents05, 1);
                mantel_perc_sig05.(animalField)(dayIndex) = mantel_sig05_count/currCountEvents;
                mantel_countPerTrial_sig05.(animalField)(dayIndex) = mantel_sig05_count/currTrialCount;
                mantel_values_Sig05_avg.(animalField)(dayIndex) = mean(currSigEvents05.MantelOut);
                currEventsAmpSigMantel05 = currSigEvents05.H-baselineToMinus;
                SigEventsAmplitudePerMousePerDay05.(animalField).(dayField) = currEventsAmpSigMantel05;
                % all mantel values, doesn't matter if significant or not
                mantel_values_All_avg.(animalField)(dayIndex) = mean(allEventsTable.MantelOut);
    

                % p_wilson - Wilson-adjusted estimated proportions
                z = 1.96;  % for 95% confidence
                z2 = z^2;
                
                % Make sure inputs are column vectors
                k = mantel_sig05_count(:);
                n = currCountEvents(:);
                
                % Wilson adjusted estimate (center of interval)
                p_wilson = (k + z2/2) ./ (n + z2);
                mantel_perc_sig05_wilson.(animalField)(dayIndex) = p_wilson;

                % significancy of large events
                currLargeEventsTable = allEventsTable(allEventsTable.H>meanAmpPerMouse(animalIndex), :);
                currLargeEventsCount = size(currLargeEventsTable, 1);
                currSigEventsLargeEvents01 = currLargeEventsTable(currLargeEventsTable.MantelPval<=0.01, :);
                currSigEventsLargeEvents05 = currLargeEventsTable(currLargeEventsTable.MantelPval<=0.05, :);
                mantel_sig01_count_LargeEvents = size(currSigEventsLargeEvents01, 1);
                mantel_sig05_count_LargeEvents = size(currSigEventsLargeEvents05, 1);
                if mantel_sig01_count_LargeEvents==0 %because 0/0 gives NAN which is incorrect, it's 0
                    mantel_perc_sig01_LargeEvents.(animalField)(dayIndex) = 0;
                    mantel_countPerTrial_sig01_LargeEvents.(animalField)(dayIndex) = 0;
                else
                    mantel_perc_sig01_LargeEvents.(animalField)(dayIndex) = mantel_sig01_count_LargeEvents/currLargeEventsCount;
                    mantel_countPerTrial_sig01_LargeEvents.(animalField)(dayIndex) = mantel_sig01_count_LargeEvents/currTrialCount;
                end
                if mantel_sig05_count_LargeEvents ==0
                    mantel_perc_sig05_LargeEvents.(animalField)(dayIndex) =  0;
                    mantel_countPerTrial_sig05_LargeEvents.(animalField)(dayIndex) = 0;
                else
                    mantel_perc_sig05_LargeEvents.(animalField)(dayIndex) = mantel_sig05_count_LargeEvents/currLargeEventsCount;
                    mantel_countPerTrial_sig05_LargeEvents.(animalField)(dayIndex) = mantel_sig05_count_LargeEvents/currTrialCount;
                end
                mantel_values_All_avg_LargeEvents.(animalField)(dayIndex) = mean(currLargeEventsTable.MantelOut);
    
                % same but for small events
                currSmallEventsTable = allEventsTable(allEventsTable.H<=meanAmpPerMouse(animalIndex), :);
                currSmallEventsCount = size(currSmallEventsTable, 1);
                currSigEventsSmallEvents01 = currSmallEventsTable(currSmallEventsTable.MantelPval<=0.01, :);
                mantel_sig01_count_SmallEvents = size(currSigEventsSmallEvents01, 1);
                if mantel_sig01_count_SmallEvents==0 % cause 0/0 gives NAN
                    mantel_perc_sig01_SmallEvents.(animalField)(dayIndex) = 0;
                    mantel_countPerTrial_sig01_SmallEvents.(animalField)(dayIndex) = 0;
                else
                    mantel_perc_sig01_SmallEvents.(animalField)(dayIndex) = mantel_sig01_count_SmallEvents/currSmallEventsCount;
                    mantel_countPerTrial_sig01_SmallEvents.(animalField)(dayIndex) = mantel_sig01_count_SmallEvents/currTrialCount;
                end
                
                currSigEventsSmallEvents05 = currSmallEventsTable(currSmallEventsTable.MantelPval<=0.05, :);
                mantel_sig05_count_SmallEvents = size(currSigEventsSmallEvents05, 1);
                if mantel_sig05_count_SmallEvents==0
                    mantel_perc_sig05_SmallEvents.(animalField)(dayIndex) = 0;
                    mantel_countPerTrial_sig05_SmallEvents.(animalField)(dayIndex) = 0;
                else
                    mantel_perc_sig05_SmallEvents.(animalField)(dayIndex) = mantel_sig05_count_SmallEvents/currSmallEventsCount;
                    mantel_countPerTrial_sig05_SmallEvents.(animalField)(dayIndex) = mantel_sig05_count_SmallEvents/currTrialCount;
                end
                mantel_values_All_avg_SmallEvents.(animalField)(dayIndex) = mean(currSmallEventsTable.MantelOut);
    
                figure(f_histograms_SigMantelEventsAmplitude01); nexttile; hold on;
                titleP = [animalsNames(animalIndex)+ " - day " + dayIndex];
                histogram(currEventsAmpSigMantel01, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(dayIndex,:));
                xlabel('Events Amplitudes of Sig Mantel Events 0.01'); ylabel('Probability'); title(titleP);
    %             ylim([0 0.7]); 
    
                figure(f_histograms_SigMantelEventsAmplitude05); nexttile; hold on;
                titleP = [animalsNames(animalIndex)+ " - day " + dayIndex];
                histogram(currEventsAmpSigMantel05, 'Normalization','probability', BinWidth=0.05, FaceColor=currColors(dayIndex,:));
                xlabel('Events Amplitudes of Sig Mantel Events 0.05'); ylabel('Probability'); title(titleP);
    %             ylim([0 0.7]); 
            end

            %% done for mantel

            clear 'allEventsTable.mat';
        
        end
        figure (f_pdf_mouse_dff); legend(experimentsLabels,'FontSize',22);
        titleS = char(["\" + animalField + "_PDFs"]);
        mysave(f_pdf_mouse_dff, [folderPath, titleS]);
        close(f_pdf_mouse_dff);

        figure (f_pdfs_all); legend(experimentsLabels);
    
        figure (f_pdf_mouse_ROIRecruitment); legend(experimentsLabels,'FontSize',22);
        titleS = char(["\" + animalField + "_PDFs_ROIRecruitment"]);
        mysave(f_pdf_mouse_ROIRecruitment, [folderPath, titleS]);
        close(f_pdf_mouse_ROIRecruitment);

        figure(f_histogram_mouse_dff); 
        titleS = char(["\" + animalField + "_histograms_dff"]);
        mysave(f_histogram_mouse_dff, [folderPath, titleS]);
        close(f_histogram_mouse_dff);

        figure(f_histogram_mouse_ROIRecruitment); 
        titleS = char(["\" + animalField + "_histograms_ROIRecruitment"]);
        mysave(f_histogram_mouse_ROIRecruitment, [folderPath, titleS]);
        close(f_histogram_mouse_ROIRecruitment);

        % do plots

        % create data points labels that include SR% and date of exp
        currSR = string(experimentsSRPercentage(animalIndex , :));
        xlabel_fig = strcat(currSR(1:currCountExp)', repmat(" - ", numel(currSR(1:currCountExp)), 1), experimentsDates(animalIndex, [1:currCountExp])');
        xlabel_fig = strrep(xlabel_fig, '_', '-');
        
        x_data = experimentsSR(animalIndex, :);
        x_data = x_data(~isnan(x_data));
        xtitle = "Success rates %";
        titleP = animalsNames(animalIndex);

        figure(f_avg_amp); nexttile; hold on;
        y_data = AvgPerMousePerDay_MinusBaseline.(animalField);
        ytitle = "Average ampltiude of all events per mouse";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_AUC); nexttile; hold on;
        y_data = AUCPerMousePerDay_MinusBaseline.(animalField);
        ytitle = "AUC large events per mouse";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_AUC_ROIRecruitment); nexttile; hold on;
        y_data = AUCPerMousePerDay_ROIRecruitment.(animalField);
        ytitle = "AUC of above 50% ROI recruitment per mouse";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_avg_percRecruitment); nexttile; hold on;
        y_data = percentageROIsActiveInEachDayAvg.(animalField);
        ytitle = {'Average ROI recruitment','for all events per mouse'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_perc_large); nexttile; hold on;
        y_data = largeAmpPercPerMousePerDay_MinusBaseline.(animalField);
        ytitle = {'% large events out of','all events per mouse'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_countPerTrial_large); nexttile; hold on;
        y_data = largeAmpCountPerMousePerDay_MinusBaseline.(animalField);
        ytitle = {'# large events per trial','all events per mouse'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_perc_small); nexttile; hold on;
        y_data = smallAmpPercPerMousePerDay_MinusBaseline.(animalField);
        ytitle = {'% small events out of','all events per mouse'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_countPerTrial_small); nexttile; hold on;
        y_data = smallAmpCountPerMousePerDay_MinusBaseline.(animalField);
        ytitle = {'# small events per trial','all events per mouse'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_zeroSidePerc); nexttile; hold on;
        y_data = ZeroParticipationEventsPercentagePerMousePerDay.(animalField);
        ytitle = {'% of events with 0','participation in either side'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_zeroSideAvg); nexttile; hold on;
        y_data = ZeroParticipationEventsAmplitudePerMousePerDay.(animalField);
        ytitle = {'avg amplitude of events with','0 participation in either side'};
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        figure(f_eventsCount); nexttile; hold on;
        y_data = countEventsPerExperimentPerMouse.(animalField);
        ytitle = "Events Count Per Trial Per Mouse";
        PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);

        %% for mantel
        if ~ismember(animalIndex, cellsIndexesToIgnoreInMantel) 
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
           
            % percentage of significant mantel events (pval<0.01)
            figure(f_count_mantel01); nexttile; hold on;
            y_data = mantel_countPerTrial_sig01.(char(fields(animalIndex)));
            ytitle = "# mantel sig 0.01 per trial";
            PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
    
            figure(f_count_mantel05); nexttile; hold on;
            y_data = mantel_countPerTrial_sig05.(char(fields(animalIndex)));
            ytitle = "# mantel sig 0.05 per trial";
            PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
    
          
            figure(f_values_mantel_all); nexttile; hold on;
            y_data = mantel_values_All_avg.(char(fields(animalIndex)));
            ytitle = "Mantel per event - average values - all";
            PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
    
            figure(f_values_mantel_sig01); nexttile; hold on;
            y_data = mantel_values_Sig01_avg.(char(fields(animalIndex)));
            ytitle = "Mantel per event - average values - sig01 only";
            PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
    
            figure(f_values_mantel_sig05); nexttile; hold on;
            y_data = mantel_values_Sig05_avg.(char(fields(animalIndex)));
            ytitle = "Mantel per event - average values - sig05 only";
            PlotSRAndYdata(x_data, y_data, xlabel_fig, xtitle, ytitle, titleP);
        end


    end
    
    mysave(f_avg_amp, [folderPath, char(["\allMiceAvgAmp"])]);
    mysave(f_AUC, [folderPath, char(["\allMiceAUC"])]);
    mysave(f_AUC_ROIRecruitment, [folderPath, char(["\allMiceAUCROIRecruitment"])]);
    mysave(f_perc_large, [folderPath, char(["\allPercLarge"])]);
    mysave(f_perc_small, [folderPath, char(["\allPercSmall"])]);
    mysave(f_avg_percRecruitment, [folderPath, char(["\allMiceAvgRecruitment"])]);
    mysave(f_pdfs_all, [folderPath, char(["\allMicePDFs"])]);
    mysave(f_zeroSidePerc, [folderPath, char(["\f_zeroSidePerc"])]);
    mysave(f_zeroSideAvg, [folderPath, char(["\f_zeroSideAvg"])]);
    mysave(f_eventsCount, [folderPath, char(["\f_eventsCount"])]);
    mysave(f_percentages_mantel01, [folderPath, char(["\f_percentages_mantel01"])]);
    mysave(f_percentages_mantel05, [folderPath, char(["\f_percentages_mantel05"])]);
    mysave(f_count_mantel01, [folderPath, char(["\f_count_mantel01"])]);
    mysave(f_count_mantel05, [folderPath, char(["\f_count_mantel05"])]);
    mysave(f_values_mantel_all, [folderPath, char(["\f_values_mantel_all"])]);
    mysave(f_values_mantel_sig01, [folderPath, char(["\f_values_mantel_sig01"])]);
    mysave(f_values_mantel_sig05, [folderPath, char(["\f_values_mantel_sig01"])]);
    
    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    f_boxplots = figure('Position', [100, 100, 2500, 1500]);

    nexttile; hold on;
    AvgPerMousePerDay_matrix = cell2mat(struct2cell(AvgPerMousePerDay_MinusBaseline));
    titleP = "Avg amplitude of all events across days";
    coloredBoxTile_filled(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    AUCPerMousePerDay_matrix = cell2mat(struct2cell(AUCPerMousePerDay_MinusBaseline));
    titleP = "AUC large events of all events across days";
    coloredBoxTile_filled(AUCPerMousePerDay_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    AUCROIRecruitment_matrix = cell2mat(struct2cell(AUCPerMousePerDay_ROIRecruitment));
    titleP = "AUC ROI recruitment > 50% of all events across days";
    coloredBoxTile_filled(AUCROIRecruitment_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    percROIActiveInEvent_matrix = cell2mat(struct2cell(percentageROIsActiveInEachDayAvg));
    titleP = "% of active ROIs in each event - avg per mouse";
    coloredBoxTile_filled(percROIActiveInEvent_matrix*100, currColors, xLabels, titleP);

    nexttile; hold on;
    largeEventsPercentage_matrix = cell2mat(struct2cell(largeAmpPercPerMousePerDay_MinusBaseline));
    titleP = "% of large events across days";
    coloredBoxTile_filled(largeEventsPercentage_matrix*100, currColors, xLabels, titleP);

    nexttile; hold on;
    smallEventsPercentage_matrix = cell2mat(struct2cell(smallAmpPercPerMousePerDay_MinusBaseline));
    titleP = "% of small events across days";
    coloredBoxTile_filled(smallEventsPercentage_matrix, currColors, xLabels, titleP);
    
    mysave(f_boxplots, [folderPath, char(["\allMiceBoxPlots"])]);

    f_barplots = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "Avg amplitude of all events across days";
    coloredBarDataPoints(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    titleP = "% of large events across days";
    coloredBarDataPoints(largeEventsPercentage_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(largeEventsPercentage_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    titleP = "% of active ROIs in each event - avg per mouse";
    coloredBarDataPoints(percROIActiveInEvent_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(percROIActiveInEvent_matrix*100, currColors, xLabels, titleP);
    mysave(f_barplots, [folderPath, char(["\allMiceBarPlots"])]);

    f_boxplots_filled = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "Avg amplitude of all events across days";
    coloredBoxTile_filled(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    titleP = "% of large events across days";
    coloredBoxTile_filled(largeEventsPercentage_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(largeEventsPercentage_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    titleP = "% of active ROIs in each event - avg per mouse";
    coloredBoxTile_filled(percROIActiveInEvent_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(percROIActiveInEvent_matrix*100, currColors, xLabels, titleP);
    mysave(f_boxplots_filled, [folderPath, char(["\allMiceBoxPlotsFilled"])]);


    % count of small and large events
    f_boxplots_eventsCount_smallandlarge = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    largeEventsCount_matrix = cell2mat(struct2cell(largeAmpCountPerMousePerDay_MinusBaseline));
    titleP = "# of large events per trial, across days";
    coloredBoxTile_filled(largeEventsCount_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    smallEventsCount_matrix = cell2mat(struct2cell(smallAmpCountPerMousePerDay_MinusBaseline));
    titleP = "# of small events per trial, across days";
    coloredBoxTile_filled(smallEventsCount_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    largeEventsFreq_matrix = cell2mat(struct2cell(largeAmpFreqPerMousePerDay_MinusBaseline));
    titleP = "Frequency of large events / second, across days";
    coloredBoxTile_filled(largeEventsFreq_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    smallEventsFreq_matrix = cell2mat(struct2cell(smallAmpFreqPerMousePerDay_MinusBaseline));
    titleP = "Frequency of small events / second, across days";
    coloredBoxTile_filled(smallEventsFreq_matrix, currColors, xLabels, titleP);
    
    mysave(f_boxplots_eventsCount_smallandlarge, [folderPath, char(["\f_boxplots_eventsCount_smallandlarge"])]);


    f_boxplots_eventsCount = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "# events / trial";
    coloredBoxTile(eventsCount_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(eventsCount_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_filled(eventsCount_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(eventsCount_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints(eventsCount_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(eventsCount_matrix, currColors, xLabels, titleP);
    
    mysave(f_boxplots_eventsCount, [folderPath, char(["\f_boxplots_eventsCount"])]);

    % same but with lines
    
    f_boxplots_withlines = figure('Position', [100, 100, 2500, 1500]);
 
    nexttile; hold on;
    AvgPerMousePerDay_matrix = cell2mat(struct2cell(AvgPerMousePerDay_MinusBaseline));
    titleP = "Avg amplitude of all events across days";
    coloredBoxTile_withLines(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    AUCPerMousePerDay_matrix = cell2mat(struct2cell(AUCPerMousePerDay_MinusBaseline));
    titleP = "AUC large events of all events across days";
    coloredBoxTile_withLines(AUCPerMousePerDay_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    AUCROIRecruitment_matrix = cell2mat(struct2cell(AUCPerMousePerDay_ROIRecruitment));
    titleP = "AUC ROI recruitment > 50% of all events across days";
    coloredBoxTile_withLines(AUCROIRecruitment_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    percROIActiveInEvent_matrix = cell2mat(struct2cell(percentageROIsActiveInEachDayAvg));
    titleP = "% of active ROIs in each event - avg per mouse";
    coloredBoxTile_withLines(percROIActiveInEvent_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    largeEventsPercentage_matrix = cell2mat(struct2cell(largeAmpPercPerMousePerDay_MinusBaseline));
    titleP = "% of large events across days";
    coloredBoxTile_withLines(largeEventsPercentage_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    smallEventsPercentage_matrix = cell2mat(struct2cell(smallAmpPercPerMousePerDay_MinusBaseline));
    titleP = "% of small events across days";
    coloredBoxTile_withLines(smallEventsPercentage_matrix, currColors, xLabels, titleP);
    
    mysave(f_boxplots_withlines, [folderPath, char(["\allMiceBoxPlots_withlines"])]);

    save(fullfile(folderPath, 'workspace.mat'));

    % normalization of data figures
    f_box_normalized = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "Avg amplitude of all events across days";
    coloredBoxTile_filled(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    f_box_normalized_withLines = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    coloredBoxTile_withLines(AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    
    figure(f_box_normalized);
    nexttile; hold on;
    titleP = "% of large events across days";
    coloredBoxTile_filled(largeEventsPercentage_matrix, currColors, xLabels, titleP);

    figure(f_box_normalized_withLines);
    nexttile; hold on;
    coloredBoxTile_withLines(largeEventsPercentage_matrix, currColors, xLabels, titleP);
 
    figure(f_box_normalized);
    nexttile; hold on;
    meanVals = mean(AvgPerMousePerDay_matrix, 2); % Mean of each row
    stdVals = std(AvgPerMousePerDay_matrix, 0, 2); % Standard deviation of each row
    % Avoid division by zero
    stdVals(stdVals == 0) = 1;
    normalizedZscore_AvgPerMousePerDay_matrix = (AvgPerMousePerDay_matrix - meanVals) ./ stdVals;
    titleP = "Avg amplitude of all events - normalized z score";
    coloredBoxTile_filled(normalizedZscore_AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    figure(f_box_normalized_withLines);
    nexttile; hold on;
    coloredBoxTile_withLines(normalizedZscore_AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    figure(f_box_normalized);
    nexttile; hold on;
    normalizedBeg1_AvgPerMousePerDay_matrix = AvgPerMousePerDay_matrix ./ AvgPerMousePerDay_matrix(:,1);
    titleP = "Avg amplitude of all events - ratio of change from beginner";
    coloredBoxTile_filled(normalizedBeg1_AvgPerMousePerDay_matrix, currColors, xLabels, titleP);
    
    figure(f_box_normalized_withLines);
    nexttile; hold on;
    coloredBoxTile_withLines(normalizedBeg1_AvgPerMousePerDay_matrix, currColors, xLabels, titleP);

    mysave(f_box_normalized, [folderPath, char(["\allmice_boxplots_normalized"])]);
    mysave(f_box_normalized_withLines, [folderPath, char(["\allmice_boxplots_normalized_withLines"])]);

    save(fullfile(folderPath, 'workspace.mat'));

    %%
    % normalize events amplitudes to have z-score comparison in
    % histograms
    % Get all learning stage names dynamically from the first mouse
    % Normalize event amplitudes to have z-score comparison in histograms
    normalizedAmpValues_PerLearningStage = z_score_Amplitudes(allAmpValuesPerMousePerDay_MinusBaseline);
    % Get all mouse IDs
    mouseIDs = fieldnames(normalizedAmpValues_PerLearningStage);
    numMice = numel(mouseIDs);
   
    % Get all learning stage names dynamically from the first mouse
    stageNames = fieldnames(normalizedAmpValues_PerLearningStage.(mouseIDs{1}));
    numStages = numel(stageNames);
    
    % Initialize a struct to store concatenated amplitudes for each stage
    amplitudes_allStages_zscore = struct();
    for j = 1:numStages
        stageName = stageNames{j};
        amplitudes_allStages_zscore.(stageName) = []; % Initialize empty array
    end
    
    % Loop through each mouse and concatenate normalized values for each stage
    for i = 1:numMice
        mouseName = mouseIDs{i}; % Get the mouse field name
        
        for j = 1:numStages
            stageName = stageNames{j}; % Get stage name
            % Check if the stage exists for this mouse before adding data
            if isfield(normalizedAmpValues_PerLearningStage.(mouseName), stageName)
                amplitudes_allStages_zscore.(stageName) = [ ...
                    amplitudes_allStages_zscore.(stageName); ...
                    normalizedAmpValues_PerLearningStage.(mouseName).(stageName)];
            end
        end
    end

    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    %% histograms
    
    % calculate the average mean amplitude of matrix
    % if we do regular mean then it will either average by rows or by
    % columns and then this will give us different numbers
    % instead we calculate the sum of all the elements in the array and
    % then divide by #elements and this way we average across both rows
    % and columns
    sum_without_nan = nansum(AvgPerMousePerDay_matrix(:));
    non_nan_mask = ~isnan(AvgPerMousePerDay_matrix);
    num_non_nan_elements = sum(non_nan_mask(:));
    meanAllEventsAllMiceAllStages = sum_without_nan/num_non_nan_elements;
    save(fullfile(folderPath, 'workspace.mat'));

    %% sides
    allmice_boxplots_sides = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    allPercSideZeroPerMousePerDay_matrix = cell2mat(struct2cell(ZeroParticipationEventsPercentagePerMousePerDay));
    titleP = "% of events with 0 participation in either side";
    coloredBoxTile_filled(allPercSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(allPercSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    allAvgAmpSideZeroPerMousePerDay_matrix = cell2mat(struct2cell(ZeroParticipationEventsAmplitudePerMousePerDay));
    titleP = "Amplitude of events with 0 participation in either side";
    coloredBoxTile_filled(allAvgAmpSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(allAvgAmpSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    % normalize amplitudes
    meanVals = mean(allAvgAmpSideZeroPerMousePerDay_matrix, 2); % Mean of each row
    stdVals = std(allAvgAmpSideZeroPerMousePerDay_matrix, 0, 2); % Standard deviation of each row
    % Avoid division by zero
    stdVals(stdVals == 0) = 1;
    normalizedZscore_allAvgAmpSideZeroPerMousePerDay_matrix = (allAvgAmpSideZeroPerMousePerDay_matrix - meanVals) ./ stdVals;
    nexttile; hold on;
    titleP = "Amplitude of events with 0 participation in either side - zscore";
    coloredBoxTile_filled(normalizedZscore_allAvgAmpSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(normalizedZscore_allAvgAmpSideZeroPerMousePerDay_matrix, currColors, xLabels, titleP);
    mysave(allmice_boxplots_sides, [folderPath, char(["\allmice_boxplots_sides"])]);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));
   

    %% figures for plots and histograms
    
    f_PDFS = figure('Position', [100, 100, 2500, 1500]);
    f_Recruitment = figure('Position', [100, 100, 2500, 1500]);
    
    clear 'y1';
    % calculate mean amplitude for all events for each learning stage
    meansAmplitudesPerStage = nan(1, length(xLabels));
    for learningStageIndex = 1:length(xLabels)
        currField = char(xLabels(learningStageIndex));
        meansAmplitudesPerStage(learningStageIndex) = mean(amplitudesPerLearningStageAllMice.(currField));
        
        figure(f_PDFS);
        nexttile(learningStageIndex); hold on;
        % calculate the pdf for each learning stage
        pd1 = fitdist(amplitudesPerLearningStageAllMice.(currField),'Kernel','Width', 0.05);
        y1.(currField) = [];
        y1.(currField) = pdf(pd1,pdfValueX);
        plot(pdfValueX, y1.(currField), 'Color', currColors(learningStageIndex,:), 'LineWidth', 1.5);
        xlabel('DF/F'); ylabel('PDF'); title('All Events Of All Mice - PDF Kernel Distribution'); legend(currField);
    
        % overlay all PDFs
        nexttile(length(xLabels)+1); hold on;
        plot(pdfValueX, y1.(currField), 'Color', currColors(learningStageIndex,:), 'LineWidth', 1.5);
        xlabel('DF/F'); ylabel('PDF'); title('All Events Of All Mice - PDF Kernel Distribution');
        
        % overlay all PDFs, same as before but will later zoom in for
        % above mean amplitude threshold
        nexttile(length(xLabels)+2); hold on;
        plot(pdfValueX, y1.(currField), 'Color', currColors(learningStageIndex,:), 'LineWidth', 1.5);
        xlabel('DF/F'); ylabel('PDF'); title('All Events Of All Mice - PDF Kernel Distribution, large events');
    
        % ROIs recruitment figure
        figure(f_Recruitment);
        nexttile(learningStageIndex); hold on;
        histogram(avgROIsActivePerLearningStageAllMice.(currField), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(learningStageIndex,:));
        title('histogram of ROIs recruitment of all mice - ', xLabels(dayIndex)); xlabel('% ROIs active'); ylabel('Probability');

        
    end
  
   
    figure(f_PDFS);
    nexttile(length(xLabels)+1); legend(xLabels);
    nexttile(length(xLabels)+2); legend(xLabels);

    % calculate the average mean amplitude of matrix
    % if we do regular mean then it will either average by rows or by
    % columns and then this will give us different numbers
    % instead we calculate the sum of all the elements in the array and
    % then divide by #elements and this way we average across both rows
    % and columns
    sum_without_nan = nansum(AvgPerMousePerDay_matrix(:));
    non_nan_mask = ~isnan(AvgPerMousePerDay_matrix);
    num_non_nan_elements = sum(non_nan_mask(:));
    meanAllEventsAllMiceAllStages = sum_without_nan/num_non_nan_elements;
    
    figure(f_PDFS);
    nexttile(length(xLabels)+2); legend(xLabels);
    xlim([meanAllEventsAllMiceAllStages 3]);

    % start comparison figures
    f_histograms =  figure('Position', [100, 100, 2500, 1500]);
    f_histogramsAndPDFs =   figure('Position', [100, 100, 2500, 1500]);
    f_histograms_normalized =   figure('Position', [100, 100, 2500, 1500]);

    f_normalized_01 =  figure('Position', [100, 100, 2500, 1500]);
    % normalization all values 0->1
    % normalize the amplitudes so the values are all between 0, 1, PER
    % MOUSE
    allAmpValuesNormalized01PerMousePerDay = Normalization_amplitudes01(allAmpValuesPerMousePerDay_MinusBaseline);
    % create a matrix with their avg to plot a boxplot
    avgAmpValuesNormalized01_matrix = structToMatrixBoxPlotSubstructs(allAmpValuesNormalized01PerMousePerDay);
    nexttile; hold on;
    titleP = "Avg amplitude of all events - normalized 0->1";
    coloredBoxTile_filled(avgAmpValuesNormalized01_matrix, currColors, xLabels, titleP);
    % now do histograms. combine all data from all mice for each
    % learning stage
    [allAmpValuesNormalized01Combined, overallMean] = combineStructSubfields(allAmpValuesNormalized01PerMousePerDay);
  

    xlabelTitle = 'df/f'; ylabelTitle = 'Probability';
    for rowIndex = 1:size(comparisonMatrix, 1)
            field1_idx = comparisonMatrix(rowIndex, 1);
            field1_chr = char(xLabels(field1_idx));
            field2_idx = comparisonMatrix(rowIndex, 2);
            field2_chr = char(xLabels(field2_idx));

            figure(f_histograms);
            nexttile; hold on;
            histogram(amplitudesPerLearningStageAllMice.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx, :));
            histogram(amplitudesPerLearningStageAllMice.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx, :));
            title(['Histogram of all events of all mice - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([0 2.2]);
%                 if ~isCNO
%                     ylim([0 0.6]); % for control the amps are higher
%                 else
%                     ylim([0 0.45]);
%                 end
            % zoom in for above mean of all
            nexttile; hold on;
            histogram(amplitudesPerLearningStageAllMice.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx, :));
            histogram(amplitudesPerLearningStageAllMice.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx, :));
            title(['above mean of all events all stages - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([meanAllEventsAllMiceAllStages 2.2]);               
            ylim([0 0.06]);

            figure(f_PDFS);
            nexttile; hold on;
            plot(pdfValueX, y1.(field1_chr), 'Color', currColors(field1_idx,:), 'LineWidth', 1.5);
            plot(pdfValueX, y1.(field2_chr), 'Color', currColors(field2_idx,:), 'LineWidth', 1.5);
            title(['PDFs of all events of all mice - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([0 2.2]);
%                 if ~isCNO
%                     ylim([0 5]);
%                 else
%                     ylim([0 4.1]);
%                 end
            % zoom in for above mean of all
            plot(pdfValueX, y1.(field1_chr), 'Color', currColors(field1_idx,:), 'LineWidth', 1.5);
            plot(pdfValueX, y1.(field2_chr), 'Color', currColors(field2_idx,:), 'LineWidth', 1.5);
            title(['above mean PDFs of all events of all mice - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([meanAllEventsAllMiceAllStages 2.2]);
%                 if ~isCNO
%                     ylim([0 2]);
%                 else
%                     ylim([0 1.7]);
%                 end
            
            figure(f_histogramsAndPDFs);
            nexttile; hold on;
            histogram(amplitudesPerLearningStageAllMice.(field1_chr), 'Normalization', 'pdf', BinWidth=0.05, FaceColor=currColors(field1_idx, :));
            histogram(amplitudesPerLearningStageAllMice.(field2_chr), 'Normalization', 'pdf', BinWidth=0.05, FaceColor=currColors(field2_idx, :));
            plot(pdfValueX, y1.(field1_chr), 'Color', currColors(field1_idx,:)*0.9, 'LineWidth', 1.5);
            plot(pdfValueX, y1.(field2_chr), 'Color', currColors(field2_idx,:)*0.9, 'LineWidth', 1.5);
            title(['Histograms and PDFs of all events of all mice - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([0 2.2]);
            ylim([0 8]);
            figure(f_histogramsAndPDFs);
            % zoom in
            nexttile; hold on;
            histogram(amplitudesPerLearningStageAllMice.(field1_chr), 'Normalization', 'pdf', BinWidth=0.05, FaceColor=currColors(field1_idx, :));
            histogram(amplitudesPerLearningStageAllMice.(field2_chr), 'Normalization', 'pdf', BinWidth=0.05, FaceColor=currColors(field2_idx, :));
            plot(pdfValueX, y1.(field1_chr), 'Color', currColors(field1_idx,:)*0.9, 'LineWidth', 1.5);
            plot(pdfValueX, y1.(field2_chr), 'Color', currColors(field2_idx,:)*0.9, 'LineWidth', 1.5);
            title(['Histograms and PDFs of all events of all mice - ', field1_chr, ' vs. ', field2_chr]);
            xlabel(xlabelTitle); ylabel(ylabelTitle); 
            legend({field1_chr, field2_chr});
            xlim([meanAllEventsAllMiceAllStages 2.2]);
            ylim([0 1.1]);


            figure(f_Recruitment);
            nexttile; hold on;
            histogram(avgROIsActivePerLearningStageAllMice.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx,:));
            histogram(avgROIsActivePerLearningStageAllMice.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx,:));
            title(['Histogram of ROIs recruitment of all mice - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('% ROIs active'); ylabel('Probability');
            
            nexttile; hold on;
            histogram(avgROIsActivePerLearningStageAllMice.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx,:));
            histogram(avgROIsActivePerLearningStageAllMice.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx,:));
            title(['50% < histogram of ROIs recruitment of all mice - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('% ROIs active'); ylabel('Probability');
            xlim([0.5 1]);

            figure(f_histograms_normalized);
            nexttile; hold on;
            histogram(amplitudes_allStages_zscore.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx,:));
            histogram(amplitudes_allStages_zscore.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx,:));
            title(['z score events histogram comparison - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('DF/F (z score)'); ylabel('Probability');
          
            % zoom in
            nexttile; hold on;
            histogram(amplitudes_allStages_zscore.(field1_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field1_idx,:));
            histogram(amplitudes_allStages_zscore.(field2_chr), 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(field2_idx,:));
            title(['z score events histogram comparison - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('DF/F (z score)'); ylabel('Probability');
            xlim([0 7]);

            figure(f_normalized_01);
            nexttile; hold on;
            histogram(allAmpValuesNormalized01Combined.(field1_chr), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field1_idx,:));
            histogram(allAmpValuesNormalized01Combined.(field2_chr), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field2_idx,:));
            title(['0->1 events histogram comparison - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('DF/F (0->1)'); ylabel('Probability');
            
            nexttile; hold on;
            histogram(allAmpValuesNormalized01Combined.(field1_chr), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field1_idx,:));
            histogram(allAmpValuesNormalized01Combined.(field2_chr), 'Normalization', 'probability', BinWidth=0.025, FaceColor=currColors(field2_idx,:));
            title(['0->1 events histogram comparison - '], [xLabels(field1_idx) + ' vs. ' + xLabels(field2_idx)]);
            xlabel('DF/F (0->1)'); ylabel('Probability');
            xlim([overallMean 1]); ylim([0 0.2]);
    
    end

    % do PDFs for ROI recruitment
    figure(f_Recruitment);
    tileIdx = length(xLabels)+size(comparisonMatrix, 1)*2+1;
    for learningStageIndex = 1:length(xLabels)
        currField = char(xLabels(learningStageIndex));
    
        pd1_recruitment = fitdist(avgROIsActivePerLearningStageAllMice.(currField)','Kernel','Width', 0.01);
        y1_recruitment_all.(currField) = [];
        y1_recruitment_all.(currField) = pdf(pd1_recruitment,pdfValueXROIRecruitment);

        % pdfs
        nexttile(tileIdx); hold on;
        plot(pdfValueXROIRecruitment, y1_recruitment_all.(currField), 'Color', currColors(learningStageIndex,:), 'LineWidth', 1.5);
        title('PDFs of ROIs recruitment of all mice all stages'); xlabel('% ROIs active'); ylabel('Kernel density');

        % overlay pdfs and zoom in
        nexttile(tileIdx+1); hold on;
        plot(pdfValueXROIRecruitment, y1_recruitment_all.(currField), 'Color', currColors(learningStageIndex,:), 'LineWidth', 1.5);
        xlim([0.5 1]);
        title({'PDFs of ROIs recruitment of all mice all stages','above 50% recruitment'});
        xlabel('% ROIs active'); ylabel('Probability');
    end
    
    figure(f_Recruitment);
    nexttile; hold on;
    titleP = "AUC ROI recruitment > 50% of all events across days";
    coloredBoxTile_filled(AUCROIRecruitment_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    titleP = "% of active ROIs in each event - avg per mouse";
    coloredBoxTile_filled(percROIActiveInEvent_matrix, currColors, xLabels, titleP);


    figure(f_histograms);
    % tile for average mean amplitude of each stage and for all
    nexttile; hold on;
    coloredBarTile(meansAmplitudesPerStage, currColors, xLabels, 'Average amplitude', 'Average amplitude of all events of all mice');
    yline(meanAllEventsAllMiceAllStages,'--k', 'Mean Value');

   
    mysave(f_histograms, [folderPath, char(["\allMiceHistograms"])]);
    mysave(f_PDFS, [folderPath, char(["\allMicePDFs"])]);
    mysave(f_histogramsAndPDFs, [folderPath, char(["\allMiceHistogramsPDFs"])]);
    mysave(f_Recruitment, [folderPath, char(["\allMiceRecruitment"])]);
    mysave(f_histograms_normalized, [folderPath, char(["\allMiceHistogramsZscore"])]);
    mysave(f_normalized_01, [folderPath, char(["\allMiceHistograms01"])]);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    f_boxplots_mantelCountPerc = figure('Position', [100, 100, 2500, 1500]);
    f_boxplots_mantelCountPerc_withlines = figure('Position', [100, 100, 2500, 1500]);

    % percentage of significant mantel events pval<=0.01 & normalized
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    perc_mantel_sig01_matrix = cell2mat(struct2cell(mantel_perc_sig01));
    titleP = "% of sig mantel events p<0.01";
    coloredBoxTile_filled(perc_mantel_sig01_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig01_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    perc_mantel_sig01_matrix_normalized = perc_mantel_sig01_matrix ./ perc_mantel_sig01_matrix(:,1);
    titleP = "ratio of change of % of sig mantel events p<0.01";
    coloredBoxTile_filled(perc_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);


    % percentage of significant mantel events pval<=0.05 & normalized
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    perc_mantel_sig05_matrix = cell2mat(struct2cell(mantel_perc_sig05));
    titleP = "% of sig mantel events p<0.05";
    coloredBoxTile_filled(perc_mantel_sig05_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig05_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    perc_mantel_sig05_matrix_normalized = perc_mantel_sig05_matrix ./ perc_mantel_sig05_matrix(:,1);
    titleP = "ratio of change of % of sig mantel events p<0.05";
    coloredBoxTile_filled(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    
    % percentage of significant mantel events pval<=0.05 & normalized bar
    % plot
    f_barplots_mantelCountPerc = figure('Position', [100, 100, 2500, 1500]);
    figure(f_barplots_mantelCountPerc);
    nexttile; hold on;
    titleP = "% of sig mantel events p<0.05";
    coloredBarDataPoints(perc_mantel_sig05_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(perc_mantel_sig05_matrix, currColors, xLabels, titleP);
    titleP = "ratio of change of % of sig mantel events p<0.05";
    nexttile; hold on;
    coloredBarDataPoints(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBar_withSD(perc_mantel_sig05_matrix, currColors, xLabels, titleP);
    mysave(f_barplots_mantelCountPerc, [folderPath, '/f_barplots_mantelCountPerc']);

    % percentage of significant mantel events pval<=0.05
    f_boxplot_mantelCountPerc_filled = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "% of sig mantel events p<0.05";
    coloredBoxTile_filled(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(perc_mantel_sig05_matrix*100, currColors, xLabels, titleP);
    mysave(f_boxplot_mantelCountPerc_filled, [folderPath, '/f_boxplot_mantelCountPerc_filled']);
    
    %ratio of change options mantel sig pval<0.05
    f_boxplot_mantelCountPerc_filled_normalized = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    titleP = "ratio of change % of sig mantel events p<0.05";
    coloredBoxTile_filled(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTileFilled_withMean(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBarDataPoints_withlines(perc_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    mysave(f_boxplot_mantelCountPerc_filled_normalized, [folderPath, '/f_boxplot_mantelCountPerc_filled_normalized']);
    
    % count/trial of significant mantel events pval<=0.01 & normalized
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    count_mantel_sig01_matrix = cell2mat(struct2cell(mantel_countPerTrial_sig01));
    titleP = "# sig mantel events p<0.01 per trial";
    coloredBoxTile_filled(count_mantel_sig01_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig01_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    count_mantel_sig01_matrix_normalized = count_mantel_sig01_matrix ./ count_mantel_sig01_matrix(:,1);
    titleP = "ratio of change of # sig mantel events p<0.01 per trial";
    coloredBoxTile_filled(count_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig01_matrix_normalized, currColors, xLabels, titleP);

     % count/trial of significant mantel events pval<=0.05 & normalized
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    count_mantel_sig05_matrix = cell2mat(struct2cell(mantel_countPerTrial_sig05));
    titleP = "# sig mantel events p<0.05 per trial";
    coloredBoxTile_filled(count_mantel_sig05_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig05_matrix, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc);
    nexttile; hold on;
    count_mantel_sig05_matrix_normalized = count_mantel_sig05_matrix ./ count_mantel_sig05_matrix(:,1);
    titleP = "ratio of change of # sig mantel events p<0.05 per trial";
    coloredBoxTile_filled(count_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);
    figure(f_boxplots_mantelCountPerc_withlines);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig05_matrix_normalized, currColors, xLabels, titleP);

    mysave(f_boxplots_mantelCountPerc, [folderPath, '/f_boxplots_mantelCountPerc_AllMice']);
    mysave(f_boxplots_mantelCountPerc_withlines, [folderPath, '/f_boxplots_mantelCountPerc_withlines_AllMice']);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    f_boxplots_mantelValues = figure('Position', [100, 100, 2500, 1500]);

    nexttile; hold on;
    mantel_values_All_avg_matrix = cell2mat(struct2cell(mantel_values_All_avg));
    titleP = "average mantel value - all events";
    coloredBoxTile_filled(mantel_values_All_avg_matrix, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(mantel_values_All_avg_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    mantel_values_Sig01_avg_matrix = cell2mat(struct2cell(mantel_values_Sig01_avg));
    titleP = "average mantel value - sig events 0.01";
    coloredBoxTile_filled(mantel_values_Sig01_avg_matrix, currColors, xLabels, titleP);

    nexttile; hold on;
    mantel_values_Sig05_avg_matrix = cell2mat(struct2cell(mantel_values_Sig05_avg));
    titleP = "average mantel value - sig events 0.05";
    coloredBoxTile_filled(mantel_values_Sig05_avg_matrix, currColors, xLabels, titleP);
    
    mysave(f_boxplots_mantelValues, [folderPath, '/f_boxplots_mantelValues']);

    %% large events figures
    % with and without lines
    f_boxplots_mantelLargeEvents = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    perc_mantel_sig01_matrix_largeEvents = cell2mat(struct2cell(mantel_perc_sig01_LargeEvents));
    titleP = "% of sig mantel events p<0.01 out of large events";
    coloredBoxTile_filled(perc_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);

    nexttile; hold on;
    count_mantel_sig01_matrix_largeEvents = cell2mat(struct2cell(mantel_countPerTrial_sig01_LargeEvents));
    titleP = "# large sig mantel events p<0.01 per trial";
    coloredBoxTile_filled(count_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig01_matrix_largeEvents, currColors, xLabels, titleP);

    nexttile; hold on;
    perc_mantel_sig05_matrix_largeEvents = cell2mat(struct2cell(mantel_perc_sig05_LargeEvents));
    titleP = "% of sig mantel events p<0.05 out of large events";
    coloredBoxTile_filled(perc_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(perc_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);

    nexttile; hold on;
    count_mantel_sig05_matrix_largeEvents = cell2mat(struct2cell(mantel_countPerTrial_sig05_LargeEvents));
    titleP = "# large sig mantel events p<0.05 per trial";
    coloredBoxTile_filled(count_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(count_mantel_sig05_matrix_largeEvents, currColors, xLabels, titleP);

    nexttile; hold on;
    mantel_values_All_avg_matrix_largeEvents = cell2mat(struct2cell(mantel_values_All_avg_LargeEvents));
    titleP = "average mantel value - large events";
    coloredBoxTile_filled(mantel_values_All_avg_matrix_largeEvents, currColors, xLabels, titleP);
    nexttile; hold on;
    coloredBoxTile_withLines(mantel_values_All_avg_matrix_largeEvents, currColors, xLabels, titleP);

    mysave(f_boxplots_mantelLargeEvents, [folderPath, '/f_boxplots_mantelLargeEvents']);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));
    
end