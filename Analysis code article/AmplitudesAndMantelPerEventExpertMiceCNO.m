clear; clc; close all;

load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figure 7 - expert\V01\Amplitudes\Run34 - Expert - CNO local - 7 cells\workspace.mat')
close all;

xLabels = ["Control", "CNO"];
SuccessRatesTable = readtable('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figure 7 - expert\V01\Success rates\CNO local expert 3\CtrlVsCNOLocalSuccessRates.xlsx');
SuccessRatesMatrix = table2array(SuccessRatesTable(:, [1 2]));
currColors = [50 102 168; 228 127 87]/250;
figure; 
nexttile; 
coloredBoxTile(SuccessRatesMatrix, currColors, xLabels, "Success Rates, Expert - Control vs. CNO");
meanAmpPerMouse = MeanAmplitudePerMouse_AllExperiments(experimentsDirectories);
largeEventsPercMatrix = nan(currAnimalsCount, 2);

for animalIndex = 1:currAnimalsCount
    currCtrl = allAmplitudeValuesPerExp_minusBaseline{animalIndex, 1};
    currCNO = allAmplitudeValuesPerExp_minusBaseline{animalIndex, 2};
    largeEventsPercMatrix(animalIndex, 1) = sum(currCtrl > meanAmpPerMouse(animalIndex))/length(currCtrl);
    largeEventsPercMatrix(animalIndex, 2) = sum(currCNO > meanAmpPerMouse(animalIndex))/length(currCNO);
end

nexttile; hold on;
histogram(allAmplitudeValues_minusBaseline.ExpertControl, 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(1,:));
histogram(allAmplitudeValues_minusBaseline.ExpertCNOLocal, 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(2,:));
xlim([0 1.2]);
title('All Events Distribution');
xlabel('DF/F');
ylabel('Probability');
% zoom in
nexttile; hold on;
allamps = [allAmplitudeValues_minusBaseline.ExpertControl, allAmplitudeValues_minusBaseline.ExpertCNOLocal];
meanAmpAll = mean(allamps);
histogram(allAmplitudeValues_minusBaseline.ExpertControl, 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(1,:));
histogram(allAmplitudeValues_minusBaseline.ExpertCNOLocal, 'Normalization', 'probability', BinWidth=0.05, FaceColor=currColors(2,:));
xlim([meanAmpAll 1.2]); ylim([0 0.15]);
title('Large Events Distribution');
xlabel('DF/F');
ylabel('Probability');

nexttile; 
coloredBoxTile(largeEventsPercMatrix, currColors, xLabels, "% Large Events");
nexttile;
coloredBoxTile(avgROIsActivePerExp, currColors, xLabels, "Average ROIs Active In Each Event");


% Number of learning stages
numStages = size(largeEventsPercMatrix, 2);
pValues_largeEvents = zeros(numStages);
% Loop through each pair of learning stages
for i = 1:numStages
    for j = i+1:numStages
        % Perform paired t-test between stage i and stage j
        [~, p] = ttest(largeEventsPercMatrix(:, i), largeEventsPercMatrix(:, j));
        pValues_largeEvents(i, j) = p;  % Store the p-value
        pValues_largeEvents(j, i) = p;  % Since it's paired, it's symmetric
    end
end

% Display the p-values
disp('P-values for paired t-tests between learning stages:');
disp(pValues_largeEvents);

pValues_recruitment = zeros(numStages);
% Loop through each pair of learning stages
for i = 1:numStages
    for j = i+1:numStages
        % Perform paired t-test between stage i and stage j
        [~, p] = ttest(avgROIsActivePerExp(:, i), avgROIsActivePerExp(:, j));
        pValues_recruitment(i, j) = p;  % Store the p-value
        pValues_recruitment(j, i) = p;  % Since it's paired, it's symmetric
    end
end

% Display the p-values
disp('P-values for paired t-tests between learning stages:');
disp(pValues_recruitment);
