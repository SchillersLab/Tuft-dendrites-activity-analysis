function ETL_Analysis_CNO_updated

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\ETL Analysis CNO\';
    runnerNumber = 'Run1';
    excelPath = 'ETL CNO.xlsx';
    excelPath_hemi = 'ETL_HemiTrees.xlsx';
    Fields = ["CtrlTuft" "CtrlApicals" "CNOTuft" "CNOApicals"];
    framesPerTrial = 125;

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


    % get apical indexes
    fromIdx = excelTable.Apical1;
    toIdx = excelTable.Apical2;
    ApicalsIndexes = [fromIdx, toIdx];

    for animalIndex = 1:animalsCount
        animalField = string(animalsNames(animalIndex)); animalField = strrep(animalField, "-", "_");
        AnimalsFields(animalIndex) = animalField;
        for expIndex = 1:length(Fields)
            expField = char(Fields(expIndex));
            TPA_DataPerMousePerExp.(animalField).(expField) = [];
            TPA_DataPerMousePerExp_minusBaseline.(animalField).(expField) = [];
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
            else
                if ApicalsIndexes(animalIndex, 1)~=ApicalsIndexes(animalIndex, 2)
                    currNeuronIndexes = [ApicalsIndexes(animalIndex, 1),ApicalsIndexes(animalIndex, 2)];
                else
                    currNeuronIndexes = ApicalsIndexes(animalIndex, 1);
                end
            end

            currTPAData = dataMatrix(currNeuronIndexes, :, :);

            % filtered
            currTPADataFiltered = ETL_highpassfilter (currTPAData);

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
            avgOverROIs_smoothed = smoothdata(avgOverROIs, 2, 'movmedian', 7);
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


    %% do the fraction of activation
    for animalIndex = 1:animalsCount
        animalField = AnimalsFields(animalIndex);
        for groupIdx = 1:size(FieldsGroups, 2)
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
                FractionsOFActivations = ETL_FractionOfApicalActivation(allEventsTable, matchedEvents, FieldsBar);
            else
                FractionsOFActivations = nan(1, 5);
            end

            if groupIdx == 1
                matrix_control_fractions(animalIndex, :) = FractionsOFActivations;
            else
                matrix_cno_fractions(animalIndex, :) = FractionsOFActivations;
            end

        end
    end
    
    close all;
    save(fullfile(folderPath, 'workspace.mat'));


end