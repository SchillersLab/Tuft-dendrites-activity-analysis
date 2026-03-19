function matchedEvents = ETL_MatchApicals(tbl1, tbl2)

     %% Parameters
    peakTol = 2;          % tolerance for peak matching in frames
    minOverlapFrames = 1; % min frames of overlap to count as same event
    
    
    %% Prepare output storage
    matches = [];
    
    %% Loop over each event in apical 1
    for i = 1:height(tbl1)
        pks1 = tbl1.pks(i);
        start1 = tbl1.start(i);
        end1 = tbl1.event_end(i);
    
        % Find candidate events in apical 2 with peak within tolerance
        peakDiff = abs(tbl2.pks - pks1);
        candidateIdx = find(peakDiff <= peakTol);
    
        for j = candidateIdx'
            start2 = tbl2.start(j);
            end2 = tbl2.event_end(j);
    
            % Compute overlap in frames
            overlap = max(0, min(end1, end2) - max(start1, start2));
    
            if overlap >= minOverlapFrames
                % Calculate averages
                ampAvg = mean([tbl1.H(i), tbl2.H(j)]);
                peakAvg = floor(mean([pks1, tbl2.pks(j)]));
    
                % Store match details
                matches = [matches; ...
                    i, j, pks1, tbl1.H(i), tbl2.pks(j), tbl2.H(j), ...
                    peakDiff(j), overlap, ampAvg, peakAvg];
            end
        end
    end
    
    %% Convert matches to table
    if ~isempty(matches)
        matchedEvents = array2table(matches, ...
        'VariableNames', {'Idx_Apical1', 'Idx_Apical2', ...
        'Peak_Apical1', 'Amp_Apical1', 'Peak_Apical2', 'Amp_Apical2', ...
        'Peak_Diff_Frames', 'Overlap_Frames', 'Amp_Avg', 'Peak_Avg'});
    else
        matchedEvents = [];
    end
            
end