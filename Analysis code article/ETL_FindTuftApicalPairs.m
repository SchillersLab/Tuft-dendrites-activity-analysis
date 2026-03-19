function PairedEventsTable = ETL_FindTuftApicalPairs(allEventsTable, combinedEvents)
% ETL_FindTuftApicalPairs pairs tuft events with apical events (combined)
% 
% INPUTS:
%   allEventsTable - table of tuft events (with .start, .event_end, .pks, .H)
%   combinedEvents - table of apical events (from ETL_combineUniqueApicalsEvents)
%
% OUTPUT:
%   PairedEventsTable - table with tuft events that have apical counterparts
%       includes:
%         - all columns from allEventsTable
%         - Idx_AllEventsTable
%         - Idx_CombinedEvents
%         - Amp_Avg_Apicals (from combinedEvents.H)
%
% Matching criteria:
%   - abs(Peak_tuft - Peak_apical) <= peakTol
%   - overlap >= minOverlapFrames
%
% If multiple apicals match one tuft:
%   - pick the one with smallest ΔPeak
%   - if tie, pick higher amplitude (H)
%   - each apical can be used only once

    %% Parameters
    peakTol = 5;          % tolerance in frames for peak match
    minOverlapFrames = 1; % minimum frame overlap

    %% Initialize
    usedApicalIdx = false(height(combinedEvents), 1);
    matchedRows = [];

    %% Loop over each tuft event
    for i = 1:height(allEventsTable)
        pk_tuft = allEventsTable.pks(i);
        st_tuft = allEventsTable.start(i);
        en_tuft = allEventsTable.event_end(i);

        % Compute peak differences & overlap
        peakDiff = abs(combinedEvents.pks - pk_tuft);
        overlap = max(0, min(en_tuft, combinedEvents.event_end) - max(st_tuft, combinedEvents.start));

        % Candidate apical events (within tolerance and not used)
        candidateIdx = find(peakDiff <= peakTol & overlap >= minOverlapFrames & ~usedApicalIdx);

        if ~isempty(candidateIdx)
            % Select best candidate
            [~, bestIdx] = min(peakDiff(candidateIdx));
            bestApicalIdx = candidateIdx(bestIdx);

            % Handle tie by amplitude
            tiedIdx = candidateIdx(peakDiff(candidateIdx) == peakDiff(bestIdx));
            if numel(tiedIdx) > 1
                [~, hiAmpIdx] = max(combinedEvents.H(tiedIdx));
                bestApicalIdx = tiedIdx(hiAmpIdx);
            end

            % Mark apical as used
            usedApicalIdx(bestApicalIdx) = true;

            % Store match info
            matchedRows = [matchedRows; ...
                table(i, bestApicalIdx, combinedEvents.H(bestApicalIdx), ...
                'VariableNames', {'Idx_AllEventsTable', 'Idx_CombinedEvents', 'Amp_Avg_Apicals'})];
        end
    end

    %% Build PairedEventsTable
    if isempty(matchedRows)
        PairedEventsTable = table(); % no matches
        return;
    end

    % Keep only matched tuft rows
    PairedEventsTable = allEventsTable(matchedRows.Idx_AllEventsTable, :);

    % Add new metadata columns
    PairedEventsTable.Idx_AllEventsTable = matchedRows.Idx_AllEventsTable;
    PairedEventsTable.Idx_CombinedEvents = matchedRows.Idx_CombinedEvents;
    PairedEventsTable.Amp_Avg_Apicals   = matchedRows.Amp_Avg_Apicals;

end
