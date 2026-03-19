function combinedEvents = ETL_combineUniqueApicalsEvents(currEvents)

% For each event in every apical:
% 1. Check if it already matches an event previously added (within a tolerance).
% 2. If yes → merge it (e.g., average amplitude, average peak, union start/end).
% 3. If not → add it as a new unique event.

% ETL_combineUniqueApicalsEvents combines all apical events into one table,
% keeping only unique events (duplicates merged).
%
% Input:
%   currEvents - cell array of tables (each with .start, .event_end, .pks, .H)
%
% Output:
%   combinedEvents - table with all unique events (merged across apicals)

    %% Parameters
    peakTol = 2;          % tolerance for matching peaks in frames
    minOverlapFrames = 1; % minimum overlap to be considered same event

    %% Initialize combined table
    combined = table([], [], [], [], cell(0,1), ...
        'VariableNames', {'start', 'event_end', 'pks', 'H', 'SourceApicals'});

    %% Iterate through each apical table
    for t = 1:numel(currEvents)
        tbl = currEvents{t};

        for i = 1:height(tbl)
            pk = tbl.pks(i);
            st = tbl.start(i);
            en = tbl.event_end(i);
            amp = tbl.H(i);

            % Check for matches in existing combined events
            isMatch = false;
            if ~isempty(combined)
                peakDiff = abs(combined.pks - pk);
                overlap = max(0, min(en, combined.event_end) - max(st, combined.start));
                matchIdx = find((peakDiff <= peakTol) & (overlap >= minOverlapFrames), 1);

                if ~isempty(matchIdx)
                    % Merge with existing event
                    combined.start(matchIdx)     = min(combined.start(matchIdx), st);
                    combined.event_end(matchIdx) = max(combined.event_end(matchIdx), en);
                    combined.pks(matchIdx)       = floor(mean([combined.pks(matchIdx), pk]));
                    combined.H(matchIdx)         = mean([combined.H(matchIdx), amp]);

                    % Append apical index (cell array)
                    prevSources = combined.SourceApicals{matchIdx};
                    if ~ismember(t, prevSources)
                        combined.SourceApicals{matchIdx} = [prevSources, t];
                    end
                    isMatch = true;
                end
            end

            % Add new unique event if no match found
            if ~isMatch
                newRow = {st, en, pk, amp, t};
                combined = [combined; newRow];
            end
        end
    end

    %% Final output
    combinedEvents = combined;
end
