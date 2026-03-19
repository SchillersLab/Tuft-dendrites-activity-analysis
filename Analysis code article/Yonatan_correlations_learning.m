
% load data r^2
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\corr_per_roi.mat')
colors = [221, 168, 83; 166, 205, 198; 22, 64, 77]/255;
xLabels = ["Beginner" "Middle" "Expert"];

beginner_data = corr_per_roi{1, 1}';
middle_data = corr_per_roi{1, 2}';
expert_data = corr_per_roi{1, 3}';

f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
nexttile; hold on;
histogram(beginner_data, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(1, :));
title('Beginner correlations'); ylim([0 0.16]); xlim([-0.2 1]);
xlabel('Correlation value'); ylabel('Probability');
nexttile; hold on;
histogram(middle_data, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(2, :));
title('Middle correlations');  ylim([0 0.16]); xlim([-0.2 1]);
xlabel('Correlation value'); ylabel('Probability');
nexttile; hold on;
histogram(expert_data, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(3, :));
title('Expert correlations'); ylim([0 0.16]); xlim([-0.2 1]);
xlabel('Correlation value'); ylabel('Probability');

maxlength = max([length(beginner_data), length(middle_data), length(expert_data)]);
correlation_matrix_boxplot = nan(maxlength, 3);
correlation_matrix_boxplot(1:length(beginner_data), 1) = beginner_data;
correlation_matrix_boxplot(1:length(middle_data), 2) = middle_data;
correlation_matrix_boxplot(1:length(expert_data), 3) = expert_data;

nexttile; hold on;
coloredBoxTile_filled_nodatapoints(correlation_matrix_boxplot, colors, xLabels, "Correlations");

% ttests
[h1, p1] = ttest2(beginner_data, middle_data);  % Test between beginner_data and middle_data
[h2, p2] = ttest2(beginner_data, expert_data);  % Test between beginner_data and expert_data
[h3, p3] = ttest2(middle_data, expert_data);    % Test between middle_data and expert_data

% Display results
fprintf('T-test between beginner_data and middle_data: h = %d, p = %.4f\n', h1, p1);
fprintf('T-test between beginner_data and expert_data: h = %d, p = %.4f\n', h2, p2);
fprintf('T-test between middle_data and expert_data: h = %d, p = %.4f\n', h3, p3);


