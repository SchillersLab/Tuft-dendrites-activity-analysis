function [toneToLift, fractionTestBeginner, fractionTestMiddle, fractionTestExpert] = ...
Deepethogram_BehavioralAnalysis_NatureComm(beginner_all_files, middle_all_files, expert_all_files)

start_index = 801;

stages = {beginner_all_files, middle_all_files, expert_all_files};
stageNames = {'beginner','middle','expert'};

featuresAll = struct;

for stageIndex = 1:3

    curr_files = stages{stageIndex};
    nTrials = length(curr_files);

    toneToLiftTimes = nan(1,nTrials);
    toneToAtMouthTimes = nan(1,nTrials);

    AtMouth_nonPellet = nan(1,nTrials);
    AtMouth_success   = nan(1,nTrials);
    Grab_nonPellet    = nan(1,nTrials);
    Grab_success      = nan(1,nTrials);
    Lift              = nan(1,nTrials);
    BackPerch         = nan(1,nTrials);

    for trialIndex = 1:nTrials

        currTrial = curr_files{trialIndex};

        % events after tone
        AtMouth_nonPellet(trialIndex) = sum(currTrial.AtMouth_nonPellet(start_index:end));
        AtMouth_success(trialIndex)   = sum(currTrial.AtMouth(start_index:end));

        Grab_nonPellet(trialIndex) = sum(currTrial.Grab_nonPellet(start_index:end));
        Grab_success(trialIndex)   = sum(currTrial.Grab(start_index:end));

        Lift(trialIndex)      = sum(currTrial.Lift(start_index:end));
        BackPerch(trialIndex) = sum(currTrial.BackPerch(start_index:end));

        % tone → lift
        idxLift = find(currTrial.Lift(start_index:end)==1,1);
        if ~isempty(idxLift)
            toneToLiftTimes(trialIndex) = idxLift;
        end

        % tone → mouth success
        idxMouth = find(currTrial.AtMouth(start_index:end)==1,1);
        if ~isempty(idxMouth)
            toneToAtMouthTimes(trialIndex) = idxMouth;
        end

    end

    toneToLift.(stageNames{stageIndex}) = toneToLiftTimes;

    % feature matrix (features x trials)
    currX = [
        AtMouth_nonPellet;
        AtMouth_success;
        Grab_nonPellet;
        Grab_success;
        Lift;
        BackPerch;
        toneToLiftTimes;
        toneToAtMouthTimes
        ];

    % remove trials containing NaNs (critical for classifier)
    validTrials = ~any(isnan(currX),1);
    currX = currX(:,validTrials);

    featuresAll.(stageNames{stageIndex}) = currX;

end

%% ---------------- CLASSIFIER ----------------

beginnerData = featuresAll.beginner;
middleData   = featuresAll.middle;
expertData   = featuresAll.expert;

nBeginner = size(beginnerData,2);
nMiddle   = size(middleData,2);
nExpert   = size(expertData,2);

% training data
currMouse_X_train = cat(2, beginnerData, expertData);
currMouse_Y_train = [zeros(1,nBeginner) ones(1,nExpert)];

% test data
currMouse_X_test = cat(2, beginnerData, expertData, middleData);

% run classifier
[~,~,predictions] = Hadas_logistic_regression_allStages( ...
    currMouse_X_train, currMouse_Y_train, currMouse_X_test);

%% ---------------- RESULTS ----------------

predBeginner = predictions(1:nBeginner);
predExpert   = predictions(nBeginner+1:nBeginner+nExpert);
predMiddle   = predictions(nBeginner+nExpert+1:end);

fractionTestBeginner = sum(predBeginner==1)/nBeginner;
fractionTestExpert   = sum(predExpert==1)/nExpert;
fractionTestMiddle   = sum(predMiddle==1)/nMiddle;

end