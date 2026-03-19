function currTPADataFiltered = ETL_highpassfilter (currTPAData)

    % Example: currTPAData is ROIs x Frames x Trials
    [ROIs, Frames, Trials] = size(currTPAData);
    
    % Filter settings
    Fs = 10.4;              % sampling frequency in Hz
    cutoff = 0.5;           % high-pass cutoff in Hz
    [b,a] = butter(2, cutoff/(Fs/2), 'high'); % 2nd order Butterworth
    
    % Preallocate
    currTPADataFiltered = currTPAData;
    
    for trial = 1:Trials
        for roi = 1:ROIs
            % Extract first 20 frames for this ROI/trial
            segment = squeeze(currTPAData(roi, 1:20, trial));
    
            % Apply high-pass filter
            segment_hp = filtfilt(b, a, segment);
    
            % Align so that frame 20 matches original
            diff_last = currTPAData(roi, 20, trial) - segment_hp(end);
            segment_hp_aligned = segment_hp + diff_last;
    
            % Replace back
            currTPADataFiltered(roi, 1:20, trial) = segment_hp_aligned;
        end
    end
end