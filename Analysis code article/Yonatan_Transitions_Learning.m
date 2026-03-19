clear; clc;

% load the data
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\number_good_transitions_learning.mat')

% colors
colors = [221, 168, 83; 166, 205, 198; 22, 64, 77]/255;
xLabels = ["Beginner" "Middle" "Expert"];
titleP = ["# Of Good Transitions"];

data = nan(length(beginner), 3);
data(:, 1) = beginner;
data(:, 2) = middle;
data(:, 3) = expert;

f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
nexttile; hold on;

coloredBoxTile_filled(data, colors, xLabels, titleP);

nexttile; hold on;
coloredBarDataPoints(data, colors, xLabels, titleP);

% statistics for the 2nd figure
% specific transitions
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\transition_data_learning.mat');
transition_LiftReach = squeeze(transitions(:, 1, :))';
transition_ReachGrab = squeeze(transitions(:, 2, :))';
transition_GrabSup = squeeze(transitions(:, 3, :))';
transition_SupAtMouthS = squeeze(transitions(:, 4, :))';
transition_SupAtMouthF = squeeze(transitions(:, 5, :))';
transition_AtMouthBackTo = squeeze(transitions(:, 6, :))';
experimentsLabels = xLabels;

% for the figure

% Inputs assumed available in workspace:
% transitions: 3 x 6 x 12 (stage x transition x mouse)
% colors:      3 x 3   (RGB rows in [0,1], e.g., [r g b; r g b; r g b])

% Basic sizes
[numStages, numTransitions, numMice] = size(transitions);

% Layout parameters
spacing = 4;              % gap between transition groups on x-axis
pairSpacing = 1;          % spacing between stages within a group
markerSize = 20;          % scatter SizeData (points^2); was 36
edgeColor = 'k';
faceAlpha = 0.7;

% Build data, group, and x positions
data = [];
group = [];
positions = [];
groupCount = 1;

% Store raw values for scatters per transition and stage
stage_raw = cell(numTransitions, numStages);  % {t, s} = vector length numMice

for t = 1:numTransitions
    base_pos = (t - 1) * spacing;
    for s = 1:numStages
        vals = squeeze(transitions(s, t, :));
        data = [data; vals]; %#ok<AGROW>
        group = [group; repmat(groupCount, numMice, 1)]; %#ok<AGROW>
        positions = [positions, base_pos + s*pairSpacing]; %#ok<AGROW>
        stage_raw{t, s} = vals;
        groupCount = groupCount + 1;
    end
end

% Create figure and boxplot
% Inputs assumed available in workspace:
% transitions: 3 x 6 x 12 (stage x transition x mouse)
% colors:      3 x 3   (RGB rows in [0,1])

[numStages, numTransitions, numMice] = size(transitions);

% Layout parameters
spacing = 4;               % gap between transition groups on x-axis
pairSpacing = 0.9;         % was 1; smaller packs boxes closer within each group
markerSize = 20;           % from previous step (points^2)
edgeColor = 'k';
faceAlpha = 0.7;

% Build data, group, and x positions
data = [];
group = [];
positions = [];
groupCount = 1;
stage_raw = cell(numTransitions, numStages);

for t = 1:numTransitions
    base_pos = (t - 1) * spacing;
    for s = 1:numStages
        vals = squeeze(transitions(s, t, :));
        data = [data; vals]; %#ok<AGROW>
        group = [group; repmat(groupCount, numMice, 1)]; %#ok<AGROW>
        positions = [positions, base_pos + s*pairSpacing]; %#ok<AGROW>
        stage_raw{t, s} = vals;
        groupCount = groupCount + 1;
    end
end

% Create figure and wider boxplot
figure;
hold on;
boxplot(data, group, ...
    'Positions', positions, ...
    'Colors', edgeColor, ...
    'Symbol', '', ...
    'Widths', 0.7);   % increase box width (0–1, relative to min spacing) [web:23]

% Center x-ticks per transition
positions_mat = reshape(positions, numStages, []).';
xticks(mean(positions_mat, 2));

xticklabels({ ...
    'lift-reach', 'reach-grab', 'grab-supinate', ...
    'sup-atmouth(S)', 'sup-atmouth(F)', 'atmouth-backperch' });
xtickangle(20);
ylabel('# Transitions');
title('# Of Specific Transitions (Boxplot)');

% Color the boxes
boxes = findall(gca, 'Tag', 'Box');
boxes = flipud(boxes);
k = 1;
for t = 1:numTransitions
    for s = 1:numStages
        c = colors(s, :);
        patch(get(boxes(k), 'XData'), get(boxes(k), 'YData'), c, ...
            'FaceAlpha', faceAlpha, 'EdgeColor', edgeColor);
        k = k + 1;
    end
end

% Overlay scatter points (smaller)
for t = 1:numTransitions
    for s = 1:numStages
        x_s = positions_mat(t, s);
        y_s = stage_raw{t, s};
        scatter(repmat(x_s, numMice, 1), y_s, markerSize, ...
            'MarkerFaceColor', colors(s, :), 'MarkerEdgeColor', edgeColor, ...
            'LineWidth', 0.8);
    end
end
hold off;

% Legend
hold on;
hLegend = gobjects(numStages,1);
stageNames = {'Beginner','Middle','Expert'};
for s = 1:numStages
    hLegend(s) = plot(nan, nan, 's', 'MarkerFaceColor', colors(s,:), ...
        'MarkerEdgeColor', edgeColor, 'LineWidth', 0.8, 'MarkerSize', 8);
end
legend(hLegend, stageNames, 'Location', 'best');
hold off;

% Stats (unchanged)
fprintf('Per-transition repeated-measures test across stages:\n');
for t = 1:numTransitions
    M = zeros(numMice, numStages);
    for s = 1:numStages, M(:, s) = stage_raw{t, s}; end
    p = friedman(M, 1, 'off');
    fprintf('Transition %d: Friedman p = %.4g\n', t, p);
    have_perm = exist('permutation_paired','file') == 2;
    if have_perm
        pairs = [1 2; 1 3; 2 3];
        pairNames = {'Beginner vs Middle','Beginner vs Expert','Middle vs Expert'};
        for pi = 1:size(pairs,1)
            a = M(:, pairs(pi,1)); b = M(:, pairs(pi,2));
            try
                pval = permutation_paired(a, b);
                fprintf('  %s: p = %.4g\n', pairNames{pi}, pval);
            catch
                fprintf('  %s: permutation_paired not applicable.\n', pairNames{pi});
            end
        end
    end
end
