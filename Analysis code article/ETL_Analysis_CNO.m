function ETL_Analysis_CNO

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\ETL Analysis CNO\';
    runnerNumber = 'Run10 - N=7';
    excelPath = 'ETL CNO.xlsx';
    excelPath_hemi = 'ETL_HemiTrees.xlsx';
    Fields = ["CtrlTuft" "CtrlApicals" "CNOTuft" "CNOApicals"];
    mainFields = ["Control", "CNO"];
    framesPerTrial = 125;
    numBaselineFrames = 1:20;

    % for % of somatic activation
    FieldsGroups = ["CtrlTuft" "CtrlApicals"; "CNOTuft" "CNOApicals"];
    FieldsBar = ["Whole Tree" "High-High" "High-Low" "High 0" "Low-Low" "Low 0"];

    % to minus baseline if we want
    doMinusBaseline = true;
    baselineDuration = 2; % seconds
    frameRate = 10.4;

    % df_f_timeTrace is your 1D trace: [1 x nFrames] or [nFrames x 1]
    windowSize = round(0.5 * 10.4);  % e.g., 0.5 sec smoothing window @10.4 Hz → ~5 frames
   
    color_ctrl_tuft = [0, 18, 83]/255;
    color_ctrl_apicals = [62, 109, 156]/255;
    color_CNO_tuft = [225, 77, 42]/255;
    color_CNO_apicals = [253, 132, 31]/255;
    currColors = [color_ctrl_tuft; color_ctrl_apicals; color_CNO_tuft; color_CNO_apicals];

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelTable = readtable(excelPath);
    experimentsDirectories = table2array(excelTable(:, 2:9));
    eventsTableDirectories = experimentsDirectories(:, 1:2:end);
    TPADirectories = experimentsDirectories(:, 2:2:end);
    
    excelPath_hemi = fullfile(folderPath, excelPath_hemi);
    excelTable_hemi = readtable(excelPath_hemi);
    excelMatrix_hemi = table2array(excelTable_hemi(:, 2:end));

    animalsNames = excelTable.Animal;
    animalsCount = length(animalsNames);

    matrix_control_fractions = nan(animalsCount, length(FieldsBar));
    matrix_cno_fractions = nan(animalsCount, length(FieldsBar));

    recruitment_pairedevents.(char(mainFields(1))) = [];
    recruitment_pairedevents.(char(mainFields(2))) = [];
    recruitment_Avg_matrices.(char(mainFields(1))) = nan(1, animalsCount);
    recruitment_Avg_matrices.(char(mainFields(2))) = nan(1, animalsCount);

    % get apical indexes
    fromIdx = excelTable.Apical1;
    toIdx = excelTable.Apical2;
    ApicalsIndexes = [fromIdx, toIdx];

    baselinePerMouse = BaselineToMinusFromTPA (TPADirectories, folderPath,excelMatrix_hemi, ApicalsIndexes);


    for animalIndex = 1:animalsCount
        animalField = string(animalsNames(animalIndex)); animalField = strrep(animalField, "-", "_");
        AnimalsFields(animalIndex) = animalField;
        for expIndex = 1:length(Fields)
            expField = char(Fields(expIndex));
            TPA_DataPerMousePerExp.(animalField).(expField) = [];
            TPA_DataPerMousePerExp_minusBaseline.(animalField).(expField) = [];
            TPA_DataPerMousePerExp_minusBaselineGood.(animalField).(expField) = [];
        end
    end

    for expIndex = 1:length(Fields)
        expField = char(Fields(expIndex));
        for animalIndex = 1:animalsCount
            TPADataPerFieldAllMice.(expField) = []; 
            TPADataPerFieldAllMiceFiltered.(expField) = []; 
            TPADataPerFieldAllMiceFilteredSmoothed.(expField) = []; 
            TPADataPerFieldAllMice_minusBaseline.(expField) = []; 
            TPADataPerFieldAllMice_minusBaseline_smoothed.(expField) = [];
            TPADataPerFieldAllMice_minusBaseline_zscorecleaned.(expField) = [];
            TPADataPerFieldAllMice_minusBaseline_smootheddata.(expField) = [];
            TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.(expField) = [];
            TPADataPerFieldAllMice_minusBaselineGood.(expField) = []; 
            TPADataPerFieldAllMiceFilteredSmoothedAsLS.(expField) = []; 
        end
    end

    matrix_eventsCount = nan(animalsCount, length(Fields));
    matrix_evensAvgAmplitude = zeros(animalsCount, length(Fields));
    matrix_TPAAvgValues = nan(animalsCount, length(Fields));
    matrix_TPA_cleaned = nan(animalsCount, framesPerTrial);
    matrix_TPAAvgValues_filterd = nan(animalsCount, length(Fields));

    for animalIndex = 1:animalsCount
        animalField = AnimalsFields(animalIndex);

        for expIndex = 1:length(Fields)
            currExpField = char(Fields(expIndex));
            curr_eventsTable_directory = char(eventsTableDirectories(animalIndex, expIndex));
            curr_TPA_directory = char(TPADirectories(animalIndex, expIndex));
            
            % work with TPA DATA
            load(fullfile(char(curr_TPA_directory), 'TPADataMatrix.mat'));
            
            if contains(currExpField, 'Tuft')
                currHemiRIndexes = [excelMatrix_hemi(animalIndex, 1):excelMatrix_hemi(animalIndex, 2)];
                currHemiLIndexes = [excelMatrix_hemi(animalIndex, 3):excelMatrix_hemi(animalIndex, 4)];
                currNeuronIndexes = [excelMatrix_hemi(animalIndex, 5):excelMatrix_hemi(animalIndex, 6)];
                if contains(currExpField, 'Ctrl') % only minus from control
                    baselineToMinus = baselinePerMouse(animalIndex, 1); % col1 is tuft
                else
                    baselineToMinus = 0;
                end
            else % if tuft
                if contains(currExpField, 'Ctrl')
                        baselineToMinus = baselinePerMouse(animalIndex, 2); % col2 is apicals
                else
                    baselineToMinus = 0;
                end

                if ApicalsIndexes(animalIndex, 1)~=ApicalsIndexes(animalIndex, 2)
                    currNeuronIndexes = [ApicalsIndexes(animalIndex, 1),ApicalsIndexes(animalIndex, 2)];
                else
                    currNeuronIndexes = ApicalsIndexes(animalIndex, 1);
                end
            end

            currTPAData = dataMatrix(currNeuronIndexes, :, :);

            % filtered
            currTPADataFiltered = ETL_highpassfilter (currTPAData);
            currTPADataFiltered_minusBaselineGood = currTPADataFiltered-baselineToMinus;
            TPA_DataPerMousePerExp_minusBaselineGood.(animalField).(currExpField) = currTPADataFiltered_minusBaselineGood;
            avgOverROIs = mean(currTPADataFiltered_minusBaselineGood, 1);
            avgOverROIsAndTrials = mean(avgOverROIs, 3);
            df_f_timeTrace = squeeze(avgOverROIsAndTrials);
            TPADataPerFieldAllMice_minusBaselineGood.(currExpField) = [TPADataPerFieldAllMice_minusBaselineGood.(currExpField); df_f_timeTrace];

            % minus baseline
            currTPAData_minusBaseline = subtractBaseline(currTPAData, frameRate, baselineDuration);

            TPA_DataPerMousePerExp.(animalField).(currExpField) = currTPAData;
            TPA_DataPerMousePerExp_minusBaseline.(animalField).(currExpField) = currTPAData_minusBaseline;

            % save for later, averaged, to compare all mice together
            avgOverROIs = mean(currTPAData, 1);
            avgOverROIsAndTrials = mean(avgOverROIs, 3);
            df_f_timeTrace = squeeze(avgOverROIsAndTrials);
            TPADataPerFieldAllMice.(currExpField) = [TPADataPerFieldAllMice.(currExpField); df_f_timeTrace];

            % filtered with high pass filter
            avgOverROIs = mean(currTPADataFiltered, 1);
            avgOverROIsAndTrials = mean(avgOverROIs, 3);
            df_f_timeTrace = squeeze(avgOverROIsAndTrials);
            TPADataPerFieldAllMiceFiltered.(currExpField) = [TPADataPerFieldAllMiceFiltered.(currExpField); df_f_timeTrace];

            % smoothed with smoothdata function
            avgOverROIs = squeeze(avgOverROIs)';
            avgOverROIs_smoothed = smoothdata(avgOverROIs, 2, 'movmedian', 11);
            avgOverROIs_smoothed_mean = mean(avgOverROIs_smoothed, 1);
            TPADataPerFieldAllMiceFilteredSmoothed.(currExpField) = [TPADataPerFieldAllMiceFilteredSmoothed.(currExpField); avgOverROIs_smoothed_mean];

            % same but for minus baseline
            avgOverROIs = mean(currTPAData_minusBaseline, 1);
            avgOverROIsAndTrials = mean(avgOverROIs, 3);
            df_f_timeTrace = squeeze(avgOverROIsAndTrials);
            smoothedTrace = movmean(df_f_timeTrace, windowSize);
            TPADataPerFieldAllMice_minusBaseline.(currExpField) = [TPADataPerFieldAllMice_minusBaseline.(currExpField); df_f_timeTrace];
            
            % smoothed with moving average           
            TPADataPerFieldAllMice_minusBaseline_smoothed.(currExpField) = [TPADataPerFieldAllMice_minusBaseline_smoothed.(currExpField); smoothedTrace];
            
            % smoothed with smoothdata function
            avgOverROIs = squeeze(avgOverROIs)';
            avgOverROIs_smoothed = smoothdata(avgOverROIs, 2, 'movmedian', 11);
            avgOverROIs_smoothed_mean = mean(avgOverROIs_smoothed, 1);
            TPADataPerFieldAllMice_minusBaseline_smootheddata.(currExpField) = [TPADataPerFieldAllMice_minusBaseline_smootheddata.(currExpField); avgOverROIs_smoothed_mean];

            %% do the z-score data handling
            % Average across ROIs (dimension 1)
            avgAcrossROIs = squeeze(mean(currTPAData_minusBaseline, 1))';
            smoothedAvg = movmean(avgAcrossROIs, 3, 2);  % 3-frame window, smooth along columns
            cleanedAvg = ZscoreCleanedAverage(smoothedAvg);
            TPADataPerFieldAllMice_minusBaseline_zscorecleaned.(currExpField) = [TPADataPerFieldAllMice_minusBaseline_zscorecleaned.(currExpField); mean(cleanedAvg, 1)];

            plotTitle = [animalField+"_"+currExpField];
%             plotAvgTraceOnly(currTPAData, plotTitle, currColors(expIndex, :), folderPath);
            plotTitle = [animalField+"_"+currExpField+"_SEM"];
%             plotAvgTraceWithSEM(currTPAData, plotTitle, currColors(expIndex, :), folderPath);
            
            matrix_TPAAvgValues_filterd(animalIndex, expIndex) = mean(currTPADataFiltered(:));
            matrix_TPAAvgValues(animalIndex, expIndex) = mean(currTPAData(:));

            % work with dataTable and EventDetection
            
            if contains(currExpField, 'Tuft')
                load(fullfile(char(curr_eventsTable_directory), 'allEventsTable.mat'));
                matrix_eventsCount(animalIndex, expIndex) = size(allEventsTable, 1);
                matrix_evensAvgAmplitude(animalIndex, expIndex) = mean(allEventsTable.H);
            else
                load(fullfile(char(curr_eventsTable_directory), 'SessionEventsPerROIs.mat'));
                currEvents = eventsTables(currNeuronIndexes);
                % calculate how many rows we have in the events tables of these apicals 
                nRows = cellfun(@(t) size(t,1), currEvents);
                % average for all apicals
                avgRows = mean(nRows);
                matrix_eventsCount(animalIndex, expIndex) = avgRows;
                % get average amplitude
                allEvents = vertcat(currEvents{:});
                matrix_evensAvgAmplitude(animalIndex, expIndex) = mean(allEvents.H);
            end

        end

    end

    save(fullfile(folderPath, 'workspace.mat'));

    %% MAIN FIGURE
    
    % from chatgpt conversation "Df/F correction methods - AsLS"
    Fs = 10.4;
    S = struct('Fs',Fs, 'isDFF',true, ...
           'dropInitialSec',0, ...
           'eventWinSec',[0:12], ...
           'preBaseWinSec',[0 0], ...
           'asls_lambda',1e6, 'asls_p',0.01, ...
           'F0_percentile',10);


    for expIndex = 1:length(Fields)
        currExpField = char(Fields(expIndex));
        currAllAnimalsData = TPADataPerFieldAllMiceFilteredSmoothed.(currExpField);
        for animalIndex = 1:animalsCount
            corrected = correctTrialDFF(currAllAnimalsData(animalIndex,:), S);
            dff_clean = corrected.dff;
            TPADataPerFieldAllMiceFilteredSmoothedAsLS.(currExpField)(animalIndex,:) = dff_clean;

        end
    end

    f_mainETLFigure = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);  

    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlTuft, "AvgAllMiceTuftAsLS", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOTuft, "AvgAllMiceTuftAsLS", color_CNO_tuft);
    legend({"Control", "CNO"});
    xlim([1 12]); ylim([-0.01 0.1]);
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlApicals, "AvgAllMiceApicalsAsLS", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOApicals, "AvgAllMiceApicalsAsLS", color_CNO_apicals);
    legend({"Control", "CNO"});
    xlim([1 12]); ylim([-0.01 0.1]);

    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlTuft, "AvgAllMiceTuftAsLS", color_ctrl_tuft);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOTuft, "AvgAllMiceTuftAsLS", color_CNO_tuft);
    legend({"SEM", "Control", "SEM" "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlApicals, "AvgAllMiceApicalsAsLS", color_ctrl_apicals);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOApicals, "AvgAllMiceApicalsAsLS", color_CNO_apicals);
    legend({"SEM", "Control", "SEM" "CNO"});
    ylim([-0.02 0.14]);


    matrix_PeakResponse = nan(animalsCount, 4);
    matrix_PeakResponse(:, 1) = max(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlTuft, [], 2);
    matrix_PeakResponse(:, 2) = max(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOTuft, [], 2);
    matrix_PeakResponse(:, 3) = max(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlApicals, [], 2);
    matrix_PeakResponse(:, 4) = max(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOApicals, [], 2);
    nexttile; hold on;
    currLabels = ["CtrlTuft" "CNOTuft" "CtrlApicals" "CNOApicals"];
    colors = [color_ctrl_tuft; color_CNO_tuft; color_ctrl_apicals; color_CNO_apicals];
    coloredBoxTile_filled(matrix_PeakResponse, colors, currLabels, "Peak DF/F Amplitude");
    nexttile; hold on;
    coloredBarDataPoints(matrix_PeakResponse, colors, currLabels, "Peak DF/F Amplitude");
    
    fraction1 = matrix_eventsCount(:,2) ./ matrix_eventsCount(:,1);
    fraction2 = matrix_eventsCount(:,4) ./ matrix_eventsCount(:,3);
    % Combine into new matrix [Y x 2]
    matrix_ActiviationFraction = [fraction1, fraction2];
    nexttile; hold on;
    twocolors = [color_ctrl_apicals; color_CNO_apicals];
    twofields = ["Control" "CNO"];
    coloredBoxTile_filled(matrix_ActiviationFraction, twocolors, twofields, "Fraction of Apicals Activation");
    nexttile; hold on;
    coloredBarDataPoints_withlines(matrix_ActiviationFraction, twocolors, twofields, "Fraction of Apicals Activation");

    mysave(f_mainETLFigure, [folderPath, char(["\f_mainETLFigure"])]);

    close all;
    save(fullfile(folderPath, 'workspace.mat'));


    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CtrlTuft, "AvgAllMiceTuftAsLS", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothedAsLS.CNOTuft, "AvgAllMiceTuftAsLS", color_CNO_tuft);
    legend({"Control", "CNO"});
    xlim([1 12]);

    f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);    
    nexttile; hold on;
    coloredBoxTile_filled(matrix_TPAAvgValues, currColors, Fields, "Average DF/F Trace");
    nexttile; hold on;
    coloredBoxTile_filled(matrix_TPAAvgValues_filterd, currColors, Fields, "Average DF/F Trace _ Filtered");
    
    
    fraction1 = matrix_eventsCount(:,2) ./ matrix_eventsCount(:,1);
    fraction2 = matrix_eventsCount(:,4) ./ matrix_eventsCount(:,3);
    % Combine into new matrix [Y x 2]
    matrix_ActiviationFraction = [fraction1, fraction2];
    nexttile; hold on;
    twocolors = [color_ctrl_apicals; color_CNO_apicals];
    twofields = ["Control" "CNO"];
    coloredBoxTile_filled(matrix_ActiviationFraction, twocolors, twofields, "Fraction of Apicals Activation");
    nexttile; hold on;
    coloredBarDataPoints_withlines(matrix_ActiviationFraction, twocolors, twofields, "Fraction of Apicals Activation");

    [TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft] = adjustByOffset(TPADataPerFieldAllMiceFilteredSmoothed.CtrlTuft, TPADataPerFieldAllMiceFilteredSmoothed.CNOTuft, numBaselineFrames);
    [TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals] = adjustByOffset(TPADataPerFieldAllMiceFilteredSmoothed.CtrlApicals, TPADataPerFieldAllMiceFilteredSmoothed.CNOApicals, numBaselineFrames);
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, "AvgAllMiceTuftFiltered", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft, "AvgAllMiceTuftFiltered", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, "AvgAllMiceApicalsFiltered", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals, "AvgAllMiceApicalsSmoothedFiltered", color_CNO_apicals);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, "AvgAllMiceTuftSmoothed", color_ctrl_tuft);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft, "AvgAllMiceTuftSmoothed", color_CNO_tuft);
    legend({"SEM", "Control", "SEM" "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals, "AvgAllMiceApicalsSmoothedSmoothed", color_CNO_apicals);
    legend({"SEM", "Control", "SEM" "CNO"});

    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft(:, 42:73), "AvgAllMiceTuftFiltered", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft(:, 42:73), "AvgAllMiceTuftFiltered", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals(:, 42:73), "AvgAllMiceApicalsFiltered", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals(:, 42:73), "AvgAllMiceApicalsSmoothedFiltered", color_CNO_apicals);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft(:, 42:73), "AvgAllMiceTuftSmoothed", color_ctrl_tuft);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft(:, 42:73), "AvgAllMiceTuftSmoothed", color_CNO_tuft);
    legend({"SEM", "Control", "SEM" "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals(:, 42:73), "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals(:, 42:73), "AvgAllMiceApicalsSmoothedSmoothed", color_CNO_apicals);
    legend({"SEM", "Control", "SEM" "CNO"});

    matrix_PeakResponse = nan(animalsCount, 4);
    matrix_PeakResponse(:, 1) = max(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, [], 2);
    matrix_PeakResponse(:, 2) = max(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft, [], 2);
    matrix_PeakResponse(:, 3) = max(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, [], 2);
    matrix_PeakResponse(:, 4) = max(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals, [], 2);
    nexttile; hold on;
    currLabels = ["CtrlTuft" "CNOTuft" "CtrlApicals" "CNOApicals"];
    colors = [color_ctrl_tuft; color_CNO_tuft; color_ctrl_apicals; color_CNO_apicals];
    coloredBoxTile_filled(matrix_PeakResponse, colors, currLabels, "Peak DF/F Amplitude");

    mysave(f, [folderPath, char(["\allMiceBigFigure"])]);
    
    close all;

    f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);    
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, "AvgAllMiceTuftFiltered", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft, "AvgAllMiceTuftFiltered", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, "AvgAllMiceApicalsFiltered", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals, "AvgAllMiceApicalsSmoothedFiltered", color_CNO_apicals);
    legend({"Control", "CNO"});
    nexttile; hold on; 
    coloredBoxTile_filled(matrix_PeakResponse, colors, currLabels, "Peak DF/F Amplitude");
    

    [TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft] = adjustByOffsetWithStartEnd(TPADataPerFieldAllMiceFilteredSmoothed.CtrlTuft, TPADataPerFieldAllMiceFilteredSmoothed.CNOTuft, numBaselineFrames);
    [TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals] = adjustByOffsetWithStartEnd(TPADataPerFieldAllMiceFilteredSmoothed.CtrlApicals, TPADataPerFieldAllMiceFilteredSmoothed.CNOApicals, numBaselineFrames);

    
    matrix_avgDFFGood = nan(animalsCount, 4);
    matrix_avgDFFGood(:, 1) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft, 2);
    matrix_avgDFFGood(:, 2) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft, 2);
    matrix_avgDFFGood(:, 3) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals, 2);
    matrix_avgDFFGood(:, 4) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals, 2);
    nexttile; hold on;
    currLabels = ["CtrlTuft" "CNOTuft" "CtrlApicals" "CNOApicals"];
    colors = [color_ctrl_tuft; color_CNO_tuft; color_ctrl_apicals; color_CNO_apicals];
    coloredBoxTile_filled(matrix_avgDFFGood, colors, currLabels, "Average DF/F Trace Good");

    matrix_avgDFFGood = nan(animalsCount, 4);
    matrix_avgDFFGood(:, 1) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlTuft(:, 42:73), 2);
    matrix_avgDFFGood(:, 2) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOTuft(:, 42:73), 2);
    matrix_avgDFFGood(:, 3) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CtrlApicals(:, 42:73), 2);
    matrix_avgDFFGood(:, 4) = mean(TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood.CNOApicals(:, 42:73), 2);
    nexttile; hold on;
    currLabels = ["CtrlTuft" "CNOTuft" "CtrlApicals" "CNOApicals"];
    colors = [color_ctrl_tuft; color_CNO_tuft; color_ctrl_apicals; color_CNO_apicals];
    coloredBoxTile_filled(matrix_avgDFFGood, colors, currLabels, "Average DF/F Trace Good");
    
     



%     TPADataPerFieldAllMiceFilteredSmoothed_minusBaselineGood

    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFiltered.CtrlTuft, "AvgAllMiceTuftFiltered", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFiltered.CNOTuft, "AvgAllMiceTuftFiltered", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFiltered.CtrlApicals, "AvgAllMiceApicalsFiltered", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFiltered.CNOApicals, "AvgAllMiceApicalsSmoothedFiltered", color_CNO_apicals);
    legend({"Control", "CNO"});

    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed.CtrlTuft, "AvgAllMiceTuftSmoothed", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed.CNOTuft, "AvgAllMiceTuftSmoothed", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed.CtrlApicals, "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMiceFilteredSmoothed.CNOApicals, "AvgAllMiceApicalsSmoothedSmoothed", color_CNO_apicals);
    legend({"Control", "CNO"});

    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed.CtrlTuft, "AvgAllMiceTuftSmoothed", color_ctrl_tuft);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed.CNOTuft, "AvgAllMiceTuftSmoothed", color_CNO_tuft);
    legend({"SEM", "Control", "SEM" "CNO"});
    nexttile; hold on;
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed.CtrlApicals, "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgTraceWithSEM_tile(TPADataPerFieldAllMiceFilteredSmoothed.CNOApicals, "AvgAllMiceApicalsSmoothedSmoothed", color_CNO_apicals);
    legend({"SEM", "Control", "SEM" "CNO"});



    mysave(f, [folderPath, char(["\allMiceBigPlot"])]);

    f2 = figure;
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice.CtrlApicals, "AvgAllMiceApicals", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice.CNOApicals, "AvgAllMiceApicals", color_CNO_apicals);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlApicals, "AvgAllMiceApicals", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOApicals, "AvgAllMiceApicals", color_CNO_apicals);
    legend({"Control", "CNO"});
    mysave(f2, [folderPath, char(["\DFFTracesAll"])]);

    f3 = figure;
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlApicals, "AvgAllMiceApicals", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOApicals, "AvgAllMiceApicals", color_CNO_apicals);
    legend({"Control", "CNO"});
    mysave(f3, [folderPath, char(["\DFFTraces_MinusBaseline"])]);

    
    f3 = figure;
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CtrlApicals, "AvgAllMiceApicals", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline.CNOApicals, "AvgAllMiceApicals", color_CNO_apicals);
    legend({"Control", "CNO"});
    mysave(f3, [folderPath, char(["\DFFTraces_MinusBaseline"])]);
    
    f4 = figure;
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smoothed.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smoothed.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smoothed.CtrlApicals, "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smoothed.CNOApicals, "AvgAllMiceApicalsSmoothed", color_CNO_apicals);
    legend({"Control", "CNO"});
    mysave(f4, [folderPath, char(["\DFFTraces_MinusBaseline_smoothed"])]);


    f5 = figure;
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smootheddata.CtrlTuft, "AvgAllMiceTuft", color_ctrl_tuft);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smootheddata.CNOTuft, "AvgAllMiceTuft", color_CNO_tuft);
    legend({"Control", "CNO"});
    nexttile; hold on;
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smootheddata.CtrlApicals, "AvgAllMiceApicalsSmoothed", color_ctrl_apicals);
    plotAvgAnimalTraceOnly_tile(TPADataPerFieldAllMice_minusBaseline_smootheddata.CNOApicals, "AvgAllMiceApicalsSmoothed", color_CNO_apicals);
    legend({"Control", "CNO"});
    mysave(f4, [folderPath, char(["\DFFTraces_MinusBaseline_smoothed"])]);


    close all;

    %% do the fraction of activation
    for animalIndex = 1:animalsCount
        animalField = AnimalsFields(animalIndex);
        for groupIdx = 1:size(FieldsGroups, 2)
            mainField = char(mainFields(groupIdx));
            cols = (groupIdx-1)*2 + (1:2); 
            tuftDirectory = eventsTableDirectories(animalIndex, cols(1));
            apicalsDirectory = eventsTableDirectories(animalIndex, cols(2));
            load(fullfile(char(tuftDirectory), 'allEventsTable.mat'));
            load(fullfile(char(apicalsDirectory), 'SessionEventsPerROIs.mat'));
            if ApicalsIndexes(animalIndex, 1)~=ApicalsIndexes(animalIndex, 2)
                currApicalsIndexes = [ApicalsIndexes(animalIndex, 1),ApicalsIndexes(animalIndex, 2)];
            else
                currApicalsIndexes = ApicalsIndexes(animalIndex, 1);
            end
            
            if (length(currApicalsIndexes)>1) % if we have more than one apical, we need to match events
                tbl1 = eventsTables{1, currApicalsIndexes(1)};
                tbl2 = eventsTables{1, currApicalsIndexes(2)};
                % match events between the two apicals, returns one table
                % of the common events between the two apicals
                matchedEvents = ETL_MatchApicals(tbl1, tbl2); 
            else
                matchedEvents = eventsTables{1, currApicalsIndexes};
            end

            

            if ~isempty(matchedEvents)
%                 FractionsOFActivations = ETL_FractionOfApicalActivation(allEventsTable, matchedEvents, FieldsBar);
                EventsInApicalsTable = getEventsInApicalsTable(matchedEvents, allEventsTable, 5);
                currRecruitment = EventsInApicalsTable.roiPrecantage';
                recruitment_pairedevents.(mainField) = [recruitment_pairedevents.(mainField), currRecruitment];
                recruitment_Avg_matrices.(mainField)(animalIndex) = mean(currRecruitment);
            else
%                 FractionsOFActivations = nan(1, 5);
            end

%             if groupIdx == 1
%                 matrix_control_fractions(animalIndex, :) = FractionsOFActivations;
%             else
%                 matrix_cno_fractions(animalIndex, :) = FractionsOFActivations;
%             end

        end
    end
    save(fullfile(folderPath, 'workspace.mat'));

    close all;
    save(fullfile(folderPath, 'workspace.mat'));


end