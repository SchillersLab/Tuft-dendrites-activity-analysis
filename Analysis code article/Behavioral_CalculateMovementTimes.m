function [liftToGrab grabToAtMouth] = Behavioral_CalculateMovementTimes (currTrialFile, learningStageIndex, animalIndex, trialIndex)

    % Extract vectors
    liftVec    = currTrialFile.Lift;
    grabVec    = currTrialFile.Grab;
    atMouthVec = currTrialFile.AtMouth;
    
    frameRate = 200; % Hz
    
    % =========================================
    % 1. FIRST AtMouth frame
    % =========================================
    firstAtMouthFrame = find(atMouthVec == 1, 1, 'first');
    
    if isempty(firstAtMouthFrame)
        liftToGrab = nan;
        grabToAtMouth = nan;
    else
         % =========================================
        % 2. LAST Grab before this AtMouth
        % =========================================
        grabBeforeAtMouth = grabVec(1:firstAtMouthFrame-1);
        lastGrabFrame = find(grabBeforeAtMouth == 1, 1, 'last');
        
        if isempty(lastGrabFrame)
%            error('No Grab found before this AtMouth.');
            liftToGrab = nan;
            grabToAtMouth = nan;
            return;
        end
        
        % =========================================
        % 3. START of that Grab bout
        % =========================================
        grabStartFrame = lastGrabFrame;
        while grabStartFrame > 1 && grabVec(grabStartFrame-1) == 1
            grabStartFrame = grabStartFrame - 1;
        end
        
        % =========================================
        % 4. LAST Lift before this Grab
        % =========================================
        liftBeforeGrab = liftVec(1:grabStartFrame-1);
        lastLiftFrame = find(liftBeforeGrab == 1, 1, 'last');
        
        if isempty(lastLiftFrame)
%             error('No Lift found before this Grab.');
            liftToGrab = nan;
            grabToAtMouth = nan;
            return;
        end
        
        % =========================================
        % 5. START of that Lift bout
        % =========================================
        liftStartFrame = lastLiftFrame;
        while liftStartFrame > 1 && liftVec(liftStartFrame-1) == 1
            liftStartFrame = liftStartFrame - 1;
        end
        
        % =========================================
        % 6. FRAME CALCULATIONS
        % =========================================
        frames_Lift_to_Grab    = grabStartFrame     - liftStartFrame;
        frames_Grab_to_AtMouth = firstAtMouthFrame  - grabStartFrame;
        
        % =========================================
        % 7. TIME CONVERSION (ms)
        % =========================================
        liftToGrab    = (frames_Lift_to_Grab    / frameRate);
        grabToAtMouth = (frames_Grab_to_AtMouth / frameRate);
%         
%         % =========================================
%         % 8. DISPLAY
%         % =========================================
%         fprintf('Lift start frame:      %d\n', liftStartFrame);
%         fprintf('Grab start frame:      %d\n', grabStartFrame);
%         fprintf('AtMouth start frame:   %d\n\n', firstAtMouthFrame);
%         
%         fprintf('Frames Lift → Grab:    %d frames (%.2f ms)\n', ...
%                 frames_Lift_to_Grab, time_Lift_to_Grab_ms);
%         
%         fprintf('Frames Grab → AtMouth: %d frames (%.2f ms)\n', ...
%                 frames_Grab_to_AtMouth, time_Grab_to_AtMouth_ms);

    end
    
   

end