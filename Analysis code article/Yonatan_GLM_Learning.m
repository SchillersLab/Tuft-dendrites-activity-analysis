
% load data r^2
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\learning_GLM_r2_score.mat')
colors = [221, 168, 83; 166, 205, 198; 22, 64, 77]/255;
f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
nexttile; hold on;
histogram(beginner_R2_scores, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(1, :));
title("GLM - R^2 of Beginner");
ylabel('Probability'); xlabel('R^2');
ylim([0 0.16]);
xlim([ 0 0.95]);

nexttile; hold on;
histogram(middle_R2_scores, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(2, :));
ylim([0 0.16]);
title("GLM - R^2 of Middle");
ylabel('Probability'); xlabel('R^2');
xlim([ 0 0.95]);

nexttile; hold on;
histogram(expert_R2_scores, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(3, :));
ylim([0 0.16]);
title("GLM - R^2 of Expert");
ylabel('Probability'); xlabel('R^2');
xlim([ 0 0.95]);

nexttile; hold on;
histogram(expert_R2_scores, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(3, :));
histogram(beginner_R2_scores, 'Normalization','probability', BinWidth=0.05, FaceColor=colors(1, :));
title("GLM - R^2 - Beginner vs. Expert");
xlim([ 0 0.95]);
ylabel('Probability'); xlabel('R^2');
ylim([0 0.16]);
legend({'Beginner' 'Expert'});