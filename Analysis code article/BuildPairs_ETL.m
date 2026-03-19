function Pairs_ETL = BuildPairs_ETL(AllEvents_ETL, tolFrames, padFrames)
% BuildPairs_ETL
% -----------------------------------------------------------
% Creates a NEW structure Pairs_ETL with the same hierarchy
% (animal ? neuron ? date), storing only pairing results.
%
% Pairs_ETL.(animal).(neuron).(date) has fields:
%   .pairs            (table: idxDend, idxApic)
%   .idxApicUnmatched (vector)
%   .params           (struct with tolFrames, padFrames)

if nargin < 2 || isempty(tolFrames), tolFrames = 5; end
if nargin < 3 || isempty(padFrames), padFrames = 2; end

Pairs_ETL = struct();
animals = fieldnames(AllEvents_ETL);

for ia = 1:numel(animals)
    a = animals{ia};
    neurons = fieldnames(AllEvents_ETL.(a));
    for in = 1:numel(neurons)
        n = neurons{in};
        dates = fieldnames(AllEvents_ETL.(a).(n));
        for id = 1:numel(dates)
            d = dates{id};
            node = AllEvents_ETL.(a).(n).(d);

            % Fetch tables
            dTbl = [];
            aTbl = [];
            if isfield(node,'Dendrites') && isfield(node.Dendrites,'allEventsTable') && ~isempty(node.Dendrites.allEventsTable)
                dTbl = node.Dendrites.allEventsTable;
            end
            if isfield(node,'Apicals') && isfield(node.Apicals,'allEventsTable') && ~isempty(node.Apicals.allEventsTable)
                aTbl = node.Apicals.allEventsTable;
            else
                aTbl = []; % treat as no apical events
            end

            % Pair
            [Pairs, idxA_un] = PairDendriteApicalEvents(dTbl, aTbl, tolFrames, padFrames);

            % Save in NEW structure
            Pairs_ETL.(a).(n).(d).pairs = Pairs;
            Pairs_ETL.(a).(n).(d).idxApicUnmatched = idxA_un;
            Pairs_ETL.(a).(n).(d).params = struct('tolFrames', tolFrames, 'padFrames', padFrames);
        end
    end
end
end
