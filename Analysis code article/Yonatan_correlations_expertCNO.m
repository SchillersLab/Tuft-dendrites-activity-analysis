% load data r^2
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\corr_per_roi-expertCNO.mat')
CNO_color = [177 44 0]/255;
expertCNO_data = corr_per_roi{1, 2}';

f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]);
nexttile; hold on;
histogram(expertCNO_data, 'Normalization','probability', BinWidth=0.05, FaceColor=CNO_color);
title('Expert-CNO correlations'); ylim([0 0.16]); xlim([-0.2 1]);
xlabel('Correlation value'); ylabel('Probability');