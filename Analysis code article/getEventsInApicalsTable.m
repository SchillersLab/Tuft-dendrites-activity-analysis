function EventsInApicalsTable = getEventsInApicalsTable(matchedEvents, allEventsTable, peakTol)
% getEventsInApicalsTable: Finds tuft events also present in matched apicals.
%
% Inputs:
%   matchedEvents  - Table of apical events (must have Peak_Avg or pks column)
%   allEventsTable - Table of tuft events (must have pks column)
%   peakTol        - Peak matching tolerance in frames (default: 5)
%
% Output:
%   EventsInApicalsTable - Table with same columns as allEventsTable, containing only matched events

    % Default tolerance if not given
    if nargin < 3
        peakTol = 5;
    end

    % Determine peak column in matchedEvents
    if ismember('Peak_Avg', matchedEvents.Properties.VariableNames)
        apicalPeaks = matchedEvents.Peak_Avg;
    elseif ismember('pks', matchedEvents.Properties.VariableNames)
        apicalPeaks = matchedEvents.pks;
    else
        error('matchedEvents must have either "Peak_Avg" or "pks" column.');
    end

    % Check that allEventsTable has pks column
    if ~ismember('pks', allEventsTable.Properties.VariableNames)
        error('allEventsTable must have a "pks" column.');
    end

    % Identify matched tuft event indices
    matchedTuftIdx = [];
    for t = 1:height(allEventsTable)
        pkTuft = allEventsTable.pks(t);
        if any(abs(apicalPeaks - pkTuft) <= peakTol)
            matchedTuftIdx(end+1) = t; %#ok<AGROW>
        end
    end

    % Build output table
    EventsInApicalsTable = allEventsTable(matchedTuftIdx, :);

end
