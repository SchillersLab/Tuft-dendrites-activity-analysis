function Deepethogram_BehavioralAnalysis_CompareAnimals
    clear; clc; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Behavioral\';
    runnerNumber = 'Run10 - control mice - with 8 features - fixed - additional';
    excelPath = 'control mice - behavior.xlsx';
    excelPathSR = 'control mice - behavior - SR.xlsx';
    padForMissingExpert = false; % if some experiments (for CNO) don't have expert
    start_index = 801; % the start index of after tone

    % do we have 3 or 4 fixed stages that we want to compare and do
    % boxplots?
    doBoxPlots = true; % to do box plots (if all experiments have fixed learning stages
        
    % if it's a control exp then we need 3 colors and we need colors 2-4
    clrscount = 4; strt = 2; 
    isCNO = false; xLabels = ["beginner" "middle" "expert"];
    if contains(runnerNumber, "CNO")
        isCNO = true; % to add the CNO color to the color matrix
        clrscount = 5; % if it's CNO then we need colors 2-5
        xLabels = ["beginner" "CNO" "middle" "expert"];
        % which days to compare in the histograms if it's CNO
        % beginner vs CNO; beginner vs expert ; CNO vs middle ;
        % CNO vs expert
        comparisonMatrix = [1 2; 1 4; 2 3; 2 4; 3 4];
        comparisonMatrixStatisticsShuffle = [1 2; 3 2; 4 2; 3 1; 4 1; 4 3];
    else
        % which days to compare in the histograms if it's control
        % beginner vs middle; beginner vs expert ; middle vs expert
        comparisonMatrix = [1 2; 1 3; 2 3]; 
        comparisonMatrixStatisticsShuffle = [2 1; 3 1; 3 2];
    end



    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath = fullfile(folderPath, excelPath);
    excelPathSR = fullfile(folderPath, excelPathSR);

    tableSummaryResults = readtable(excelPath);
    tableSummarySR = readtable(excelPathSR);

    experimentsDirectories = table2array(tableSummaryResults(:, 2:end));
    experimentsSR = table2array(tableSummarySR(:, 2:end));
    % make the SR in percentages instead of 0. (to use in figures)
    experimentsSRPercentage = string(cellfun(@(x) [num2str(x*100) '%'], num2cell(experimentsSR), 'UniformOutput', false));
    experimentsLabels = tableSummaryResults.Properties.VariableNames(2:end);
    animalsNames = table2array(tableSummaryResults(:, 1));

    animalsCount = size(experimentsDirectories, 1);
    numColorsNeeded = size(experimentsDirectories, 2); % for each animal will do a PDF function with a different color for each day
    c = createColorsMatrix(numColorsNeeded+1, isCNO); % rgb matrix of colors to use
    c = c(strt:end, :);
    fields = experimentsLabels;
    learningStagesCount = size(experimentsDirectories, 2);
    relevantEvents = {'Lift', 'Reach', 'Grab_nonPellet', 'Grab', 'AtMouth', 'AtMouth_nonPellet', 'BackPerch'};
    relevantEventsFigure = {'Lift', 'Reach', 'GrabNoPellet', 'Grab', 'AtMouthSuccess', 'AtMouthNoPellet', 'BackPerch'};
    
    feature_BehavioralEventsPercentagesPerMouse3DMatrix = zeros(length(relevantEvents), learningStagesCount, animalsCount);

    % define features of structs. for each feature, we will have a struc
    % where each row is an animal and each col is a learning stage.
    % each element has an *array* of #events in *each trial*
    feature_AllLiftsCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllLiftsCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllBackToCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllBackToCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllGrabsNonPelletCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllGrabsNonPelletCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllGrabsPelletCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllGrabsPelletCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllAtMouthNonPelletCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllAtMouthNonPelletCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllAtMouthSuccessCountPerTrialPerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllAtMouthSuccessCountPerTrial_AfterTone_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllToneToLiftTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllToneToAtMouthSTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_FinalLiftToGrabTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_FinalGrabToAtMouthSTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllLiftToGrabTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);
    feature_AllGrabToAtMouthTimePerMousePerTrial_PerExpStruct = cell(animalsCount, learningStagesCount);


    % define features of matrixes. for each feature, we will have a matrix
    % where each row is an animal and each col is a learning stage.
    % each element has the *average* of #event in *all trials*
    % this is like the previous set of features but averages array instead
    feature_behavioralEventsPercentagesMatrix = zeros(animalsCount, learningStagesCount);
    feature_AvgLiftsCountPerTrialExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgLiftsCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgBackToCountPerTrialExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgBackToCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgGrabsPelletCountPerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAtMouthNonPelletCountPerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAtMouthNonPelletCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAtMouthSuccessCountPerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAtMouthSuccessCount_AfterTone_PerTrialPerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgToneToLiftTimePerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgToneToAtMouthSuccessTimePerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgFinalLiftToGrabTimePerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgFinalGrabToAtMouthSTimePerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAllLiftToGrabTimePerExpMatrix = nan(animalsCount, learningStagesCount);
    feature_AvgAllGrabToAtMouthTimePerExpMatrix = nan(animalsCount, learningStagesCount);

    matrix_transitions_PerMousePerLearningStage = nan(animalsCount, learningStagesCount);
    matrix_transitions_PerMousePerLearningStage_PerTrial = nan(animalsCount, learningStagesCount);

    for learningStageIndex = 1:learningStagesCount
        % here we save the tone to lift time for all mice together per
        % learning stage to compare all learning stages between all mice as
        % a batch
        feature_AllToneToLiftAllMicePerLearningStage.(char(fields(learningStageIndex))) = [];
        % same thing but for at mouth success
        feature_AllToneToAtMouthSuccessAllMicePerLearningStage.(char(fields(learningStageIndex))) = [];
    end

    for learningStageIndex = 1:learningStagesCount
        for animalIndex = 1:animalsCount
            currDirectory = cell2mat(experimentsDirectories(animalIndex, learningStageIndex));
            curr_all_files = GetAllBehaveData(currDirectory);
            
            if ~isempty(curr_all_files)
                % Initialize an array to hold transition counts for this animal and stage
                transitionCounts = [];
    
                currMouse_tonetolifttimes = []; % this will be used to average per mouse later on, and put into feature_AvgToneToLiftTimePerExpMatrix
                currMouse_tonetoatmouthStimes = []; % this will be used to average per mouse later on, and put into feature_AvgToneToAtMouthSuccessTimePerExpMatrix
                currMouse_lifttograbtimes = []; % this will be used to average per mouse later on, and put into feature_AllLiftToGrabTimePerMousePerTrial_PerExpStruct
                currMouse_grabtoatmouthStimes = []; % this will be used to average per mouse later on, and put into feature_AllGrabToAtMouthSTimePerMousePerTrial_PerExpStruct
                currMouse_AvgAllifttograbtimes = []; % this will be used to average per mouse later on, and put into feature_AllLiftToGrabTimePerMousePerTrial_PerExpStruct
                currMouse_AvgAllgrabtoatmouthtimes = []; % this will be used to average per mouse later on, and put into feature_AllGrabToAtMouthSTimePerMousePerTrial_PerExpStruct
                
                for trialIndex = 1:length(curr_all_files)
                    currTrialFile = curr_all_files{1, trialIndex};
                    % find the frame of when the lift starts, after the tone
                    currIndexToneToLift =  find(currTrialFile.Lift(start_index:end) == 1, 1) + start_index - 1;

                    % find the time from lift->grab in the last grab that
                    % lead to success, and the time from grab->atmouth
                    % success. this only takes into account successful
                    % atmouth and goes back and finds the time between the
                    % last grab, same for lift. if the events dont exist
                    % then its nan.
                    if (animalIndex==4&&learningStageIndex==1&&trialIndex==18) || (animalIndex==10&&learningStageIndex==1&&trialIndex==18)
                        currMouse_lifttograbtimes = nan;
                        currMouse_grabtoatmouthStimes = nan;
                    else
                        [liftToGrab grabToAtMouth] = Behavioral_CalculateMovementTimes (currTrialFile, learningStageIndex, animalIndex, trialIndex);
                        currMouse_lifttograbtimes = [currMouse_lifttograbtimes, liftToGrab];
                        currMouse_grabtoatmouthStimes = [currMouse_grabtoatmouthStimes, grabToAtMouth];
                    end

                    % calculate average time of *all* lift->grab(S/F) and
                    % grab->atmouth(S/F).
                    [AvgLiftGrabTimes, AvgGrabAtMouthTimes] = computeAvgBehaviorTimes(currTrialFile);
                    currMouse_AvgAllifttograbtimes = [currMouse_AvgAllifttograbtimes, AvgLiftGrabTimes]; 
                    currMouse_AvgAllgrabtoatmouthtimes = [currMouse_AvgAllgrabtoatmouthtimes, AvgGrabAtMouthTimes]; 

                    if ~isempty(currIndexToneToLift)   
                        currToneToLift = currIndexToneToLift - start_index;
                        feature_AllToneToLiftAllMicePerLearningStage.(char(fields(learningStageIndex))) = [feature_AllToneToLiftAllMicePerLearningStage.(char(fields(learningStageIndex))), currToneToLift];
                        currMouse_tonetolifttimes = [currMouse_tonetolifttimes, currToneToLift];
                    else
                        currMouse_tonetolifttimes = [currMouse_tonetolifttimes, NaN];
                    end
                    currIndexToneToAtMouthSuccess =  find(currTrialFile.AtMouth(start_index:end) == 1, 1) + start_index - 1;
                    if ~isempty(currIndexToneToAtMouthSuccess)   
                        currToneToAtMouthS = currIndexToneToAtMouthSuccess - start_index;
                        feature_AllToneToAtMouthSuccessAllMicePerLearningStage.(char(fields(learningStageIndex))) = [feature_AllToneToAtMouthSuccessAllMicePerLearningStage.(char(fields(learningStageIndex))), currToneToAtMouthS];
                        currMouse_tonetoatmouthStimes = [currMouse_tonetoatmouthStimes, currToneToAtMouthS];
                    else
                        currMouse_tonetoatmouthStimes = [currMouse_tonetoatmouthStimes, NaN];
                    end
    
                     % Track transitions for each event sequence (e.g., Lift, Reach, etc.)
                    behaviorLabels = [currTrialFile.Lift, currTrialFile.Reach, currTrialFile.Grab_nonPellet, currTrialFile.Grab, currTrialFile.AtMouth, currTrialFile.AtMouth_nonPellet, currTrialFile.BackPerch];
                    % Count transitions for this trial
                    transitionCount = countBehaviorTransitions(behaviorLabels);
                    transitionCounts = [transitionCounts, transitionCount];  % Store transition count for this trial
    
                    % start features for each event type
                    % use function PutArrayIntoCellMatrix to update the cell
                    % element in each loop and to add to the double array the
                    % current count. 
                    feature_AllLiftsCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Lift, 1, feature_AllLiftsCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllLiftsCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Lift, 800, feature_AllLiftsCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    feature_AllBackToCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.BackPerch, 1, feature_AllBackToCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllBackToCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.BackPerch, 800, feature_AllBackToCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    feature_AllGrabsNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Grab_nonPellet, 1, feature_AllGrabsNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllGrabsNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Grab_nonPellet, 800, feature_AllGrabsNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    feature_AllGrabsPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Grab, 1, feature_AllGrabsPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllGrabsPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.Grab, 800, feature_AllGrabsPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    feature_AllAtMouthNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.AtMouth_nonPellet, 1, feature_AllAtMouthNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllAtMouthNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.AtMouth_nonPellet, 800, feature_AllAtMouthNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    feature_AllAtMouthSuccessCountPerTrialPerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.AtMouth, 1, feature_AllAtMouthSuccessCountPerTrialPerExpStruct{animalIndex, learningStageIndex});
                    feature_AllAtMouthSuccessCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex} = PutArrayIntoCellMatrix(currTrialFile.AtMouth, 800, feature_AllAtMouthSuccessCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
                    
                end
    
                % Calculate the average transition count for the current mouse and learning stage
                avgTransitionCount = mean(transitionCounts, 'omitnan');  % Ignore NaN values in the transition count
                avgTransitionCount_perTrial = avgTransitionCount/length(curr_all_files);
    
                % Store average transition count per learning stage
    %             feature_AllTransitionCountsAllMicePerLearningStage.(char(fields(learningStageIndex))) = ...
    %                 [feature_AllTransitionCountsAllMicePerLearningStage.(char(fields(learningStageIndex))), avgTransitionCount];
                
                matrix_transitions_PerMousePerLearningStage(animalIndex, learningStageIndex) = avgTransitionCount;
                matrix_transitions_PerMousePerLearningStage_PerTrial(animalIndex, learningStageIndex) = avgTransitionCount_perTrial;
    
                feature_AllToneToLiftTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_tonetolifttimes;
                feature_AllToneToAtMouthSTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_tonetolifttimes;
                feature_FinalLiftToGrabTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_lifttograbtimes;
                feature_FinalGrabToAtMouthSTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_grabtoatmouthStimes;
                feature_AllLiftToGrabTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_AvgAllifttograbtimes;
                feature_AllGrabToAtMouthTimePerMousePerTrial_PerExpStruct{animalIndex, learningStageIndex} = currMouse_AvgAllgrabtoatmouthtimes;

                feature_AvgToneToLiftTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_tonetolifttimes, 'omitnan');
                feature_AvgToneToAtMouthSuccessTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_tonetoatmouthStimes, 'omitnan');
                feature_AvgFinalLiftToGrabTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_lifttograbtimes, 'omitnan');
                feature_AvgFinalGrabToAtMouthSTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_grabtoatmouthStimes, 'omitnan');
                feature_AvgAllLiftToGrabTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_AvgAllifttograbtimes, 'omitnan');
                feature_AvgAllGrabToAtMouthTimePerExpMatrix(animalIndex, learningStageIndex) = mean(currMouse_AvgAllgrabtoatmouthtimes, 'omitnan');

                % now insert the avg of the structs features into the matrices
                % features
%                 feature_AvgLiftsCountPerTrialExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllLiftsCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgLiftsCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllLiftsCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgBackToCountPerTrialExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllBackToCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgBackToCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllBackToCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllGrabsNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllGrabsNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgGrabsPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllGrabsPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllGrabsPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex});
%                 feature_AvgAtMouthNonPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllAtMouthNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgAtMouthNonPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllAtMouthNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgAtMouthSuccessCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllAtMouthSuccessCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
%                 feature_AvgAtMouthSuccessCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = mean(feature_AllAtMouthSuccessCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
    
                % features
                feature_AvgLiftsCountPerTrialExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllLiftsCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgLiftsCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllLiftsCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgBackToCountPerTrialExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllBackToCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgBackToCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllBackToCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllGrabsNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllGrabsNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgGrabsPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllGrabsPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllGrabsPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgAtMouthNonPelletCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllAtMouthNonPelletCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgAtMouthNonPelletCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllAtMouthNonPelletCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgAtMouthSuccessCountPerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllAtMouthSuccessCountPerTrialPerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);
                feature_AvgAtMouthSuccessCount_AfterTone_PerTrialPerExpMatrix(animalIndex, learningStageIndex) = sum(feature_AllAtMouthSuccessCountPerTrial_AfterTone_PerExpStruct{animalIndex, learningStageIndex})/length(curr_all_files);

                % now calculate the % of time for each event
                all_trials_big_table = vertcat(curr_all_files{:}); % this puts all the trials data in one big table
                totalFrames = size(all_trials_big_table, 1);
                for behavioralEventIndex = 1:length(relevantEvents)
                    currEvent = relevantEvents(behavioralEventIndex); 
                    currColumn = all_trials_big_table.(char(currEvent)); % get the 0,1 column for this event in all of the trials
                    currFramesPercentage = sum(currColumn)/totalFrames;
                    feature_BehavioralEventsPercentagesPerMouse3DMatrix(behavioralEventIndex, learningStageIndex, animalIndex) = currFramesPercentage;
                end

            end
        end
        
    end
    
    save(fullfile(folderPath, 'workspace.mat'));

    f_toneToFigure = figure('Position', [100, 100, 2500, 1500]);

    nexttile; hold on;
    feature_AllMiceToneToLiftAllTrials_matrix = structToMatrixBoxPlot(feature_AllToneToLiftAllMicePerLearningStage);
    coloredBoxTile(feature_AllMiceToneToLiftAllTrials_matrix, c, xLabels, 'All Mice Tone To Lift All Trials');
    
    nexttile; hold on;
    coloredBoxTile(feature_AvgToneToLiftTimePerExpMatrix, c, xLabels, 'Average Per Mouse Tone To Lift Of All Trials');

    nexttile; hold on;
    feature_AllMiceToneToAtMouthAllTrials_matrix = structToMatrixBoxPlot(feature_AllToneToAtMouthSuccessAllMicePerLearningStage);
    coloredBoxTile(feature_AllMiceToneToAtMouthAllTrials_matrix, c, xLabels, 'All Mice Tone To At Mouth Success All Trials');
    
    nexttile; hold on;
    coloredBoxTile(feature_AvgToneToAtMouthSuccessTimePerExpMatrix, c, xLabels, 'Average Per Mouse Tone To At Mouth Success Of All Trials');

    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgToneToLiftTimePerExpMatrix, c, xLabels, 'Average Per Mouse Tone To Lift Of All Trials');
    
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgToneToAtMouthSuccessTimePerExpMatrix, c, xLabels, 'Average Per Mouse Tone To At Mouth Success Of All Trials');



    f_toneToFigure_seconds = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    coloredBoxTile(feature_AllMiceToneToLiftAllTrials_matrix/200, c, xLabels, 'All Mice Tone To Lift All Trials');
    nexttile; hold on;
    coloredBoxTile(feature_AvgToneToLiftTimePerExpMatrix/200, c, xLabels, 'Average Per Mouse Tone To Lift Of All Trials');
    nexttile; hold on;
    coloredBoxTile(feature_AllMiceToneToAtMouthAllTrials_matrix/200, c, xLabels, 'All Mice Tone To At Mouth Success All Trials');
    nexttile; hold on;
    coloredBoxTile(feature_AvgToneToAtMouthSuccessTimePerExpMatrix/200, c, xLabels, 'Average Per Mouse Tone To At Mouth Success Of All Trials');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgToneToLiftTimePerExpMatrix/200, c, xLabels, 'Average Per Mouse Tone To Lift Of All Trials');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgToneToAtMouthSuccessTimePerExpMatrix/200, c, xLabels, 'Average Per Mouse Tone To At Mouth Success Of All Trials');
     nexttile; hold on;
    coloredBoxTile_filled(feature_AvgFinalLiftToGrabTimePerExpMatrix, c, xLabels, 'Average Per Mouse successful [Lift->Grab] Of All Trials');
    nexttile; hold on;
    coloredBoxTile_filled(feature_AvgFinalGrabToAtMouthSTimePerExpMatrix, c, xLabels, 'Average Per Mouse successful [Grab->AtMouthPellet] Of All Trials');  
    nexttile; hold on;
    feature_AvgLiftToAtMouthSTimePerExpMatrix = feature_AvgFinalLiftToGrabTimePerExpMatrix+feature_AvgFinalGrabToAtMouthSTimePerExpMatrix;
    coloredBoxTile_filled(feature_AvgLiftToAtMouthSTimePerExpMatrix, c, xLabels, 'Average Per Mouse successful [Lift->AtMouthPellet] Of All Trials');
    nexttile; hold on;
    coloredBoxTile_filled(feature_AvgAllLiftToGrabTimePerExpMatrix, c, xLabels, 'Average Per Mouse ALL [lift->grab] Of All Trials');  
    nexttile; hold on;
    coloredBoxTile_filled(feature_AvgAllGrabToAtMouthTimePerExpMatrix, c, xLabels, 'Average Per Mouse ALL [grab->at mouth] Of All Trials');  
    mysave(f_toneToFigure_seconds, [folderPath, '/f_toneToFigure_seconds']);

    
    mysave(f_toneToFigure, [folderPath, '/f_toneToFigure']);
    
    f_eventsCount = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    coloredBoxTile(feature_AvgLiftsCountPerTrialExpMatrix, c, xLabels, 'Average per mouse # lifts per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgLiftsCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # lifts per exp - after tone');
    nexttile; hold on;
    coloredBoxTile(feature_AvgBackToCountPerTrialExpMatrix, c, xLabels, 'Average per mouse # BackTo per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgBackToCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # BackTo per exp - after tone');
    nexttile; hold on;
    coloredBoxTile(feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-nonpellet per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-nonpellet per exp - after tone');
    nexttile; hold on;
    coloredBoxTile(feature_AvgGrabsPelletCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-success per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix , c, xLabels, 'Average per mouse # grabs-success per exp - after tone');
    nexttile; hold on;
    coloredBoxTile(feature_AvgAtMouthNonPelletCountPerTrialPerExpMatrix  , c, xLabels, 'Average per mouse # atmouth-nonpellet per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgAtMouthNonPelletCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-nonpellet per exp - after tone');
    nexttile; hold on;
    coloredBoxTile(feature_AvgAtMouthSuccessCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-success per exp - all trial');
    nexttile; hold on;
    coloredBoxTile(feature_AvgAtMouthSuccessCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-success per exp - after tone');

    mysave(f_eventsCount, [folderPath, '/f_eventsCount']);
    
    f_eventsCount_grabs = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    feature_AvgAllGrabsCountPerTrialPerExpMatrix = feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix + feature_AvgGrabsPelletCountPerTrialPerExpMatrix;
    coloredBoxTile_filled(feature_AvgAllGrabsCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # all grabs');
    nexttile; hold on;
    feature_AvgAllGrabsCount_AfterTone_PerTrialPerExpMatrix = feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix + feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix;
    coloredBoxTile_filled(feature_AvgAllGrabsCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # all grabs - after tone');
    mysave(f_eventsCount_grabs, [folderPath, '/f_eventsCount-AllGrabs']);



    f_eventsCount_withlines = figure('Position', [100, 100, 2500, 1500]);
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgLiftsCountPerTrialExpMatrix, c, xLabels, 'Average per mouse # lifts per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgLiftsCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # lifts per exp - after tone');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgBackToCountPerTrialExpMatrix, c, xLabels, 'Average per mouse # BackTo per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgBackToCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # BackTo per exp - after tone');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgGrabsNonPelletCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-nonpellet per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgGrabsNonPelletCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-nonpellet per exp - after tone');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgGrabsPelletCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # grabs-success per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgGrabsPelletCount_AfterTone_PerTrialPerExpMatrix , c, xLabels, 'Average per mouse # grabs-success per exp - after tone');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgAtMouthNonPelletCountPerTrialPerExpMatrix  , c, xLabels, 'Average per mouse # atmouth-nonpellet per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgAtMouthNonPelletCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-nonpellet per exp - after tone');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgAtMouthSuccessCountPerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-success per exp - all trial');
    nexttile; hold on;
    coloredBoxTile_withLines(feature_AvgAtMouthSuccessCount_AfterTone_PerTrialPerExpMatrix, c, xLabels, 'Average per mouse # atmouth-success per exp - after tone');

    mysave(f_eventsCount_withlines, [folderPath, '/f_eventsCount_withlines']);


    
    colors = lines(length(relevantEventsFigure)); % Generates distinct colors for each row
    f_eventsPercentagesPerMouse = figure('Position', [100, 100, 2500, 1500]);
    for animalIndex = 1:animalsCount
        nexttile; hold on;
        currMouseEventsPercentagesMatrix = feature_BehavioralEventsPercentagesPerMouse3DMatrix(:, :, animalIndex);
        for eventIndex = 1:length(relevantEventsFigure)
            lineHandles(eventIndex) = plot(currMouseEventsPercentagesMatrix(eventIndex, :), 'Color', colors(eventIndex, :), 'LineWidth', 2, 'DisplayName', sprintf('Row %d', eventIndex));
            plot(currMouseEventsPercentagesMatrix(eventIndex, :), 'o', 'Color', colors(eventIndex, :), 'MarkerSize', 6, 'DisplayName', sprintf('Points Row %d', eventIndex));
        end
        legend(lineHandles, relevantEventsFigure, 'Location', 'NorthWest');
        title(animalsNames(animalIndex), 'behavioral events %');
    end
    mysave(f_eventsPercentagesPerMouse, [folderPath, '/f_eventsPercentagesPerMouse']);

    f_eventsPercentagesBoxPlots = figure('Position', [100, 100, 2500, 1500]);
    f_eventsPercentagesBoxPlotsWithLines = figure('Position', [100, 100, 2500, 1500]);
    for eventIndex = 1:length(relevantEventsFigure)
        currEventsPercentagesAllMice = squeeze(feature_BehavioralEventsPercentagesPerMouse3DMatrix(eventIndex, :, :))';
        titleP = ["% event percentage all mice - "+ relevantEventsFigure(eventIndex)];
        figure(f_eventsPercentagesBoxPlots);
        nexttile; hold on;
        coloredBoxTile(currEventsPercentagesAllMice, c, xLabels, titleP);
        figure(f_eventsPercentagesBoxPlotsWithLines);
        nexttile; hold on;
        coloredBoxTile_withLines(currEventsPercentagesAllMice, c, xLabels, titleP);
        
    end
    mysave(f_eventsPercentagesBoxPlots, [folderPath, '/f_eventsPercentagesBoxPlots']);
    mysave(f_eventsPercentagesBoxPlotsWithLines, [folderPath, '/f_eventsPercentagesBoxPlotsWithLines']);

    
    close all;
    save(fullfile(folderPath, 'workspace.mat'));

    f_SR = figure('WindowState', 'maximized');
    nexttile; hold on;
    coloredBoxTile(experimentsSR*100, c, xLabels, "Success Rates Across Days");
    nexttile; hold on;
    coloredBoxTile_filled(experimentsSR*100, c, xLabels, "Success Rates Across Days");
    mysave(f_SR, [folderPath, '/f_SR']);
    save(fullfile(folderPath, 'workspace.mat'));
    
    % success rate box plot
    colorBeg = [234, 185, 50] / 255;    % For 0 <= y < 0.2
    colorMid = [106, 183, 193] / 255;    % For 0.2 <= y < 0.4
    colorExp = [75, 109, 51] / 255;    % For y >= 0.4
    currcolors = [colorBeg; colorMid; colorExp];
    f = figure; nexttile; hold on;
    coloredBoxTile(experimentsSR, currcolors,xLabels, "Success Rates Across Days");
    nexttile; hold on;
    coloredBoxTile_filled(experimentsSR, currcolors,xLabels, "Success Rates Across Days");
    mysave(f, [folderPath, '/f_SuccessRatesBoxPlot']);
    close all;
    save(fullfile(folderPath, 'workspace.mat'));


   

    % do the classifier
    Deepethogram_Behavioral_FeaturesClassifier;
    
    
end