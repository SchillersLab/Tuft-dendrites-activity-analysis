function ETL_CNOAnalysis_FractionOfActivation

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\ETL Analysis CNO\';
    runnerNumber = 'Run10 - N=7';
    excelPath = 'ETL CNO.xlsx';
    excelPath_hemi = 'ETL_HemiTrees.xlsx';
    Fields = ["CtrlTuft" "CtrlApicals" "CNOTuft" "CNOApicals"];
    mainFields = ["Control", "CNO"];
    framesPerTrial = 125;
    groupCount = 2; % tuft + apicals = 2
    comparisons = [1 2; 3 4];

    % for % of somatic activation
    FieldsGroups = ["CtrlTuft" "CtrlApicals"; "CNOTuft" "CNOApicals"];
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

    animalsNames = excelTable.Animal;
    animalsCount = length(animalsNames);

    activationFractionMatrix = nan(animalsCount, 2); % first col will be ctrl and second col will be CNO


    % get apical indexes
    fromIdx = excelTable.Apical1;
    toIdx = excelTable.Apical2;
    ApicalsIndexes = [fromIdx, toIdx];

     for animalIndex = 1:animalsCount

        for expIndex = 1:groupCount
            tuftExpIndex = comparisons(expIndex, 1);
            apicalsExpIndex = comparisons(expIndex, 2);

            % get apicals indeces
             if ApicalsIndexes(animalIndex, 1)~=ApicalsIndexes(animalIndex, 2)
                    currNeuronIndexes = [ApicalsIndexes(animalIndex, 1):ApicalsIndexes(animalIndex, 2)];
                else
                    currNeuronIndexes = ApicalsIndexes(animalIndex, 1);
             end

            % load tuft and apicals data
            curr_eventsTable_directory_tuft = char(eventsTableDirectories(animalIndex, tuftExpIndex));
            load(fullfile(char(curr_eventsTable_directory_tuft), 'allEventsTable.mat'));

            curr_eventsTable_directory_apicals = char(eventsTableDirectories(animalIndex, apicalsExpIndex));
            load(fullfile(char(curr_eventsTable_directory_apicals), 'SessionEventsPerROIs.mat'));
            currEvents = eventsTables(currNeuronIndexes);

            if length(currEvents)>1
    %             % if we want only to get the events that were seen in all
    %             % apicals
    %             [matchedEventsTable] = ETL_MatchApicals_Multiple(currEvents);
                
                % if we want to get all events that reached any apical
                combinedEvents = ETL_combineUniqueApicalsEvents(currEvents);
            else
                combinedEvents = currEvents{1, 1};
            end
            
            % find events that show up both in tuft and apicals
            if ~isempty(combinedEvents)
                PairedEventsTable = ETL_FindTuftApicalPairs(allEventsTable, combinedEvents);
                currFraction = size(PairedEventsTable, 1)/size(allEventsTable, 1);
            else
                currFraction = 0;
            end

            activationFractionMatrix(animalIndex, expIndex) = currFraction;
        end

     end

     savepath = fullfile(folderPath, '\Fraction of activation');
     mkNewFolder(savepath);
    
     f_fractionOfActivation = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);  
     twocolors = [color_ctrl_apicals; color_CNO_apicals];
     twofields = ["Control" "CNO"];
     coloredBoxTile_filled(activationFractionMatrix, twocolors, twofields, "Fraction of Apicals Activation");
     mysave(f_fractionOfActivation, [savepath, char(["\f_fractionOfActivation"])]);

     
     p_wilcoxon = signrank(activationFractionMatrix(:, 1), activationFractionMatrix(:, 2));

     close all;
      save(fullfile(savepath, 'workspace.mat'));

        

end