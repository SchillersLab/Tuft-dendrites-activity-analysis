clear; clc; close all;

expert_color  = [22, 64, 77]/255;
CNO_color = [177 44 0]/255;
currColors = [expert_color; CNO_color];
xLabels = ["Expert-Ctrl" "Expert-CNO"];


% remove indexes if mice are duplicated
removeMice = [1, 5];

% load data for trajectories speed DLC
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\traj_speed.mat');
CNO(removeMice) = [];
expert(removeMice) = [];
speed_DLC_matrix = nan(length(CNO), 2);
speed_DLC_matrix(:, 1) = expert;
speed_DLC_matrix(:, 2) = CNO;

permutation_paired(speed_DLC_matrix(:,1), speed_DLC_matrix(:, 2)) 
% 2 mice are duplicated here in this data


f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
nexttile; hold on;
coloredBoxTile_filled(speed_DLC_matrix, currColors, xLabels, "Speed of Movement");
ylim([0 10]); set(gca, 'XTickLabelRotation', 0);
nexttile; hold on;
coloredBoxTileFilled_withMean(speed_DLC_matrix, currColors, xLabels, "Speed of Movement");
ylim([0 10]); set(gca, 'XTickLabelRotation', 0);

clear 'expert'; clear 'CNO';

% load data for # transitions
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\number_of_good_transitions_CNO.mat');
CNO(removeMice) = [];
expert(removeMice) = [];
transitions_DLC_matrix = nan(length(CNO), 2);
transitions_DLC_matrix(:, 1) = expert;
transitions_DLC_matrix(:, 2) = CNO;
permutation_paired(transitions_DLC_matrix(:,1), transitions_DLC_matrix(:, 2)) 

nexttile; hold on;
coloredBoxTile_filled(transitions_DLC_matrix, currColors, xLabels, "# Good Transitions");
ylim([0 14]); set(gca, 'XTickLabelRotation', 0);
nexttile; hold on;
coloredBoxTileFilled_withMean(transitions_DLC_matrix, currColors, xLabels, "# Good Transitions");
ylim([0 14]); set(gca, 'XTickLabelRotation', 0);

clear 'expert'; clear 'CNO';

% load data for variance
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\traj_variance.mat');
CNO(removeMice) = [];
expert(removeMice) = [];
variance_DLC_matrix = nan(length(CNO), 2);
variance_DLC_matrix(:, 1) = expert;
variance_DLC_matrix(:, 2) = CNO;
permutation_paired(variance_DLC_matrix(:,1), variance_DLC_matrix(:, 2))  
nexttile; hold on;
coloredBoxTile_filled(variance_DLC_matrix, currColors, xLabels, "DLC Trajectories Variance");
ylim([0 50]); set(gca, 'XTickLabelRotation', 0);
nexttile; hold on;
coloredBoxTileFilled_withMean(variance_DLC_matrix, currColors, xLabels, "DLC Trajectories Variance");
ylim([0 50]); set(gca, 'XTickLabelRotation', 0);

% load data for R^2
f2 = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\expert_CNO_GLM_r2_score.mat');
expert_color  = [36 95 155]/255;
CNO_color = [177 44 0]/255;
currColors = [expert_color; CNO_color];
xLabels = ["Expert-Ctrl" "Expert-CNO"];
nexttile; hold on;
histogram(expert_R2, 'Normalization','probability', BinWidth=0.025, FaceColor=expert_color);
title("R^2 of Expert-Ctrl");
ylim([0 0.25]); ylabel('Probability'); xlabel('R^2');
nexttile; hold on;
histogram(CNO_R2, 'Normalization','probability', BinWidth=0.025, FaceColor=CNO_color);
title("R^2 of Expert-CNO"); ylim([0 0.25]); ylabel('Probability'); xlabel('R^2');
nexttile; hold on;
histogram(expert_R2, 'Normalization','probability', BinWidth=0.025, FaceColor=expert_color);
histogram(CNO_R2, 'Normalization','probability', BinWidth=0.025, FaceColor=CNO_color);
title("R^2 of Expert-Ctrl vs. Expert-CNO"); ylim([0 0.25]);
legend(xLabels); ylabel('Probability'); xlabel('R^2');

