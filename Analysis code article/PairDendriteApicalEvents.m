function [Pairs, idxA_unmatched] = PairDendriteApicalEvents(dTbl, aTbl, tolFrames, padFrames)
% PairDendriteApicalEvents (index-only)
% -----------------------------------------------------------
% For each dendritic event, pick ONE apical event whose peak:
%   1) lies within [start_d - padFrames, end_d + padFrames]
%   2) and |pks_a - pks_d| <= tolFrames
% If multiple qualify: smallest |?pks| ? larger H (if available) ? smaller apical index.
% One-to-one: apical events used at most once.
% Output Pairs has only indices: idxDend, idxApic. Unpaired dendrites are discarded.

if nargin < 3 || isempty(tolFrames), tolFrames = 5; end
if nargin < 4 || isempty(padFrames), padFrames = 2; end

% Empty handling
if isempty(dTbl) || height(dTbl)==0
    Pairs = table('Size',[0 2],'VariableTypes',{'double','double'}, ...
                  'VariableNames',{'idxDend','idxApic'});
    idxA_unmatched = (1:height(aTbl))';
    return;
end
if isempty(aTbl) || height(aTbl)==0
    Pairs = table('Size',[0 2],'VariableTypes',{'double','double'}, ...
                  'VariableNames',{'idxDend','idxApic'});
    idxA_unmatched = [];
    return;
end

% Required columns
needCols = {'start','event_end','pks'};
for c = 1:numel(needCols)
    assert(any(strcmp(needCols{c}, dTbl.Properties.VariableNames)), 'Dendrites table missing %s', needCols{c});
    assert(any(strcmp(needCols{c}, aTbl.Properties.VariableNames)), 'Apicals table missing %s',   needCols{c});
end

% Extract
pksD = dTbl.pks(:);   sD = dTbl.start(:);   eD = dTbl.event_end(:);
pksA = aTbl.pks(:);   sA = aTbl.start(:);   eA = aTbl.event_end(:);

% Optional amplitude for tie-breaker
Hd = []; Ha = [];
if any(strcmp('H', dTbl.Properties.VariableNames)), Hd = dTbl.H(:); end %#ok<NASGU>
if any(strcmp('H', aTbl.Properties.VariableNames)), Ha = aTbl.H(:); end

nD = numel(pksD); nA = numel(pksA);
usedA = false(nA,1);
pairs = []; % [iD iA]

for iD = 1:nD
    % Candidate apicals: peak inside padded dendritic window
    inWin = (pksA >= (sD(iD) - padFrames)) & (pksA <= (eD(iD) + padFrames));
    cand = find(inWin & ~usedA);
    if isempty(cand), continue; end

    % Peak proximity filter
    dpk = abs(pksA(cand) - pksD(iD));
    cand = cand(dpk <= tolFrames);
    if isempty(cand), continue; end

    % Choose candidate:
    % 1) min |?pks|
    dpk = abs(pksA(cand) - pksD(iD));
    minD = min(dpk);
    cand_best = cand(dpk == minD);

    % 2) higher apical amplitude H (if available)
    if numel(cand_best) > 1 && ~isempty(Ha)
        HaCand = Ha(cand_best);
        if ~isempty(HaCand)
            maxH = max(HaCand);
            cand_best = cand_best(HaCand == maxH);
        end
    end

    % 3) earliest index if still tied
    iA = cand_best(1);

    % Record and mark apical as used
    pairs(end+1,:) = [iD, iA]; %#ok<AGROW>
    usedA(iA) = true;
end

% Outputs
if isempty(pairs)
    Pairs = table('Size',[0 2],'VariableTypes',{'double','double'}, ...
                  'VariableNames',{'idxDend','idxApic'});
else
    Pairs = table(pairs(:,1), pairs(:,2), 'VariableNames', {'idxDend','idxApic'});
end
idxA_unmatched = find(~usedA);
end
