function [AvgLiftGrabTimes, AvgGrabAtMouthTimes] = computeAvgBehaviorTimes(currTrialFile)
    % Computes average timing (seconds) across ALL valid transitions in a trial
    %
    % Outputs:
    %   AvgLiftGrabTimes     - mean time (s) from Lift -> Grab or Grab_nonPellet
    %   AvgGrabAtMouthTimes  - mean time (s) from Grab/Grab_nonPellet -> AtMouth/AtMouth_nonPellet
    
    % -----------------------------
    % Extract vectors
    % -----------------------------
    liftVec            = currTrialFile.Lift;
    grabVec            = currTrialFile.Grab;
    grabNPVec          = currTrialFile.Grab_nonPellet;
    atMouthVec         = currTrialFile.AtMouth;
    atMouthNPVec       = currTrialFile.AtMouth_nonPellet;
    frameRate = 200;
    
    nFrames = height(currTrialFile);
    
    % -----------------------------
    % Helper: find start frames of bouts
    % -----------------------------
    getBoutStarts = @(v) find(v == 1 & [0; v(1:end-1)] == 0);
    
    liftStarts      = getBoutStarts(liftVec);
    grabStarts      = getBoutStarts(grabVec);
    grabNPStarts    = getBoutStarts(grabNPVec);
    atMouthStarts   = getBoutStarts(atMouthVec);
    atMouthNPStarts = getBoutStarts(atMouthNPVec);
    
    % ==========================================================
    % 1. ALL Lift -> Grab / Grab_nonPellet transitions
    % ==========================================================
    liftToGrabTimes = [];
    
    allGrabStarts = [grabStarts; grabNPStarts];
    allGrabStarts = sort(allGrabStarts);
    
    for i = 1:numel(allGrabStarts)
        gStart = allGrabStarts(i);
    
        % Find most recent Lift before this Grab
        prevLiftIdx = find(liftStarts < gStart, 1, 'last');
    
        if ~isempty(prevLiftIdx)
            lStart = liftStarts(prevLiftIdx);
            liftToGrabTimes(end+1) = (gStart - lStart) / frameRate; %#ok<AGROW>
        end
    end
    
    if isempty(liftToGrabTimes)
        AvgLiftGrabTimes = NaN;
    else
        AvgLiftGrabTimes = mean(liftToGrabTimes);
    end
    
    % ==========================================================
    % 2. ALL Grab / Grab_nonPellet -> AtMouth / AtMouth_nonPellet
    % ==========================================================
    grabToAtMouthTimes = [];
    
    allAtMouthStarts = [atMouthStarts; atMouthNPStarts];
    allAtMouthStarts = sort(allAtMouthStarts);
    
    for i = 1:numel(allAtMouthStarts)
        aStart = allAtMouthStarts(i);
    
        % Find most recent Grab-type before this AtMouth
        prevGrab = allGrabStarts(allGrabStarts < aStart);
    
        if ~isempty(prevGrab)
            gStart = prevGrab(end);
            grabToAtMouthTimes(end+1) = (aStart - gStart) / frameRate; %#ok<AGROW>
        end
    end
    
    if isempty(grabToAtMouthTimes)
        AvgGrabAtMouthTimes = NaN;
    else
        AvgGrabAtMouthTimes = mean(grabToAtMouthTimes);
    end

end
