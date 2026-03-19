
control_color = [22, 64, 77]/255;
CNO_color = [177 44 0]/255;

load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\transition_data_expert_cno.mat')

% remove indexes if mice are duplicated
removeMice = [1, 5];
transitions(:,:, removeMice) = [];

[~, numTransitions, numMice] = size(transitions);

spacing = 3;
positions = [];
data = [];
group = [];
groupCount = 1;

ctrlCNO_raw = {}; % for scatter data: {transition}{1=ctrl, 2=cno}

for t = 1:numTransitions
    ctrl_vals = squeeze(transitions(1, t, :));
    cno_vals  = squeeze(transitions(2, t, :));
    
    data = [data; ctrl_vals; cno_vals];
    
    group = [group; repmat(groupCount, numMice, 1); repmat(groupCount+1, numMice, 1)];
    
    base_pos = (t - 1) * spacing;
    positions = [positions, base_pos + 1, base_pos + 2];
    
    ctrlCNO_raw{t, 1} = ctrl_vals;
    ctrlCNO_raw{t, 2} = cno_vals;
    
    groupCount = groupCount + 2;
end

% Plot boxplot
figure;
hold on;
boxplot(data, group, 'Positions', positions, 'Colors', 'k', 'Symbol', '');

% X-ticks in the middle of each Control–CNO pair
xticks(mean(reshape(positions, 2, [])', 2));
xticklabels({...
    'lift-reach', 'reach-grab', 'grab-supinate', ...
    'sup-atmouth(S)', 'sup-atmouth(F)', 'atmouth-backperch'});
xtickangle(20);
ylabel('# Transitions');
title('# Of Specific Transitions (Boxplot)');

% Color the boxes
boxes = findall(gca, 'Tag', 'Box');
boxes = flipud(boxes); % match plotting order

for k = 1:length(boxes)
    if mod(k, 2) == 1
        c = control_color;
    else
        c = CNO_color;
    end
    patch(get(boxes(k), 'XData'), get(boxes(k), 'YData'), c, ...
        'FaceAlpha', 0.7, 'EdgeColor', 'k');
end

% Add scatter points with no jitter and black edges
for t = 1:numTransitions
    % Control group
    x_ctrl = positions(2*(t-1)+1);
    y_ctrl = ctrlCNO_raw{t, 1};
    scatter(repmat(x_ctrl, numMice, 1), y_ctrl, 36, ...
        'MarkerFaceColor', control_color, 'MarkerEdgeColor', 'k', ...
        'LineWidth', 0.8);

    % CNO group
    x_cno = positions(2*(t-1)+2);
    y_cno = ctrlCNO_raw{t, 2};
    scatter(repmat(x_cno, numMice, 1), y_cno, 36, ...
        'MarkerFaceColor', CNO_color, 'MarkerEdgeColor', 'k', ...
        'LineWidth', 0.8);
end

hold off;
legend({'Expert-Ctrl' 'Expert-CNO'});

fprintf('P-values from permutation test (Control vs. CNO):\n');

for t = 1:numTransitions
    ctrl_vals = squeeze(transitions(1, t, :));
    cno_vals  = squeeze(transitions(2, t, :));

    pval = permutation_paired(ctrl_vals, cno_vals);

    fprintf('Transition %d: p = %.4f\n', t, pval);
end
