function matchedEvents = ETL_MatchApicals_Multiple(currEvents)
% ETL_MatchApicals finds events common to all apical branches
%
% Input:
%   currEvents - cell array of tables (each with .start, .event_end, .pks, .H)
%
% Output:
%   matchedEvents - table of events seen in all apicals
%
% Example:
%   matchedEvents = ETL_MatchApicals({tbl1, tbl2, tbl3});

    %% Parameters
    peakTol = 2;          % tolerance for peak matching in frames
    minOverlapFrames = 1; % min overlap frames to count as same event

    %% Base case — if only one apical, just return it
    if numel(currEvents) == 1
        matchedEvents = currEvents{1};
        return;
    end

    %% Initialize matches with first table
    baseTbl = currEvents{1};
    matches = table((1:height(baseTbl))', baseTbl.pks, baseTbl.H, ...
        'VariableNames', {'Idx_1', 'Peak_1', 'Amp_1'});

    %% Iteratively match with subsequent tables
    for t = 2:numel(currEvents)
        newTbl = currEvents{t};
        newMatches = [];

        for i = 1:height(matches)
            pkRef = matches.Peak_1(i);
            startRef = baseTbl.start(matches.Idx_1(i));
            endRef = baseTbl.event_end(matches.Idx_1(i));

            % Find candidates in new table based on peak tolerance
            peakDiff = abs(newTbl.pks - pkRef);
            candidateIdx = find(peakDiff <= peakTol);

            validFound = false;

            for j = candidateIdx'
                overlap = max(0, min(endRef, newTbl.event_end(j)) - max(startRef, newTbl.start(j)));
                if overlap >= minOverlapFrames
                    % If valid, store match info
                    validFound = true;
                    newMatches = [newMatches; ...
                        [table(i, pkRef, baseTbl.H(matches.Idx_1(i)), ...
                        'VariableNames', {'Idx_1', 'Peak_1', 'Amp_1'}), ...
                        table(j, newTbl.pks(j), newTbl.H(j), ...
                        'VariableNames', {['Idx_' num2str(t)], ['Peak_' num2str(t)], ['Amp_' num2str(t)]})]];
                    break; % one match per event
                end
            end

            % Skip if no valid overlap found
            if ~validFound
                continue
            end
        end

        % Remove events that didn’t match in this iteration
        if isempty(newMatches)
            matchedEvents = table(); % none survived
            return;
        end

        % Merge results for next iteration
        matches = newMatches;
    end

    %% Compute averages across all apicals
    peakCols = matches(:, startsWith(matches.Properties.VariableNames, 'Peak_'));
    ampCols  = matches(:, startsWith(matches.Properties.VariableNames, 'Amp_'));

    peakVals = table2array(peakCols);
    ampVals  = table2array(ampCols);

    Peak_Avg = floor(mean(peakVals, 2));
    Amp_Avg  = mean(ampVals, 2);

    %% Combine all into output
    matchedEvents = [matches, table(Amp_Avg, Peak_Avg)];

end
