function Behavioral_PercentagesOfEachEventPerAnimal
    
    clear; clc; close all;
    mainFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Videos\CT71\Behavioral Analysis\';
    runnerNumber = 'Run1';
    excelname = 'CT71.xlsx';
    excelPath = fullfile(mainFolder, runnerNumber, excelname);
    savepath = fullfile(mainFolder ,runnerNumber);
    directoriesTable = readtable(excelPath);
    experimentsDirectories = table2array(directoriesTable(1, :));
    learningStagesCount = size(experimentsDirectories, 2);
    relevantEvents = {'Lift', 'Reach', 'Grab_nonPellet', 'Grab', 'AtMouth', 'AtMouth_nonPellet', 'BackPerch'};
    relevantEventsFigure = {'Lift', 'Reach', 'GrabNoPellet', 'Grab', 'AtMouthSuccess', 'AtMouthNoPellet', 'BackPerch'};
    behavioralEventsPercentagesMatrix = zeros(length(relevantEvents), learningStagesCount);
    fields = ["beginner" "middle" "expert"];
    start_index = 801; % for lift after tone

    for learningStageIndex = 1:learningStagesCount
        currDirectory = cell2mat(experimentsDirectories(1, learningStageIndex));
        curr_all_files = GetAllBehaveData(currDirectory);
        toneToLift.(char(fields(learningStageIndex))) = nan(1, length(curr_all_files));

        for trialIndex = 1:length(curr_all_files)
            currIndex =  find(curr_all_files{1, trialIndex}.Lift(start_index:end) == 1, 1) + start_index - 1;
            if ~isempty(currIndex)   
                currToneToLift = currIndex - start_index;
                toneToLift.(char(fields(learningStageIndex)))(trialIndex) = currToneToLift;
            end
        end

        all_trials_big_table = vertcat(curr_all_files{:});
        totalFrames = size(all_trials_big_table, 1);
        
        for behavioralEventIndex = 1:length(relevantEvents)
            currEvent = relevantEvents(behavioralEventIndex); 
            currColumn = all_trials_big_table.(char(currEvent)); % get the 0,1 column for this event in all of the trials
            currFramesPercentage = sum(currColumn)/totalFrames;
            behavioralEventsPercentagesMatrix(behavioralEventIndex, learningStageIndex) = currFramesPercentage;
        end

    end
    
    maxlength = max([length(toneToLift.beginner), length(toneToLift.middle), length(toneToLift.expert)]);
    toneToLiftBoxPlotData = nan(maxlength, learningStagesCount);
    for learningStageIndex = 1:learningStagesCount
        curr = toneToLift.(char(fields(learningStageIndex)));
        toneToLiftBoxPlotData(1:length(curr), learningStageIndex) = curr;
    end
    c = createColorsMatrix(learningStagesCount, 0);
    f_tonetolift = figure; hold on; nexttile;
    coloredBoxTile(toneToLiftBoxPlotData, c, fields, "frames from tone to lift");

    x_values = 1:3;
    f_all = figure; hold on;

    for i = 1:size(behavioralEventsPercentagesMatrix, 1)
        y_values = behavioralEventsPercentagesMatrix(i, :);
        plot(x_values, y_values, 'o-', 'MarkerFaceColor', 'none');
    end
    
    xticks(1:3); xticklabels(["beginner" "middle" "expert"]);
    ylabel('% of each event out of all the trials');
    title('Multiple Plots on One Figure');
    legend(relevantEventsFigure);
    
    mysave(f_all, [savepath, '/f_eventsPercentages']);
    mysave(f_tonetolift, [savepath, '/f_tonetolift']);
    close all;
    save(fullfile(savepath, 'workspace.mat'));
    

end