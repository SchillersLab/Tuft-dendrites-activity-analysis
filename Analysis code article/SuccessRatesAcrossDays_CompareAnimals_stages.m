clc; clear; close all;

% Define file paths and parameters
mainFolder = 'C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figure 1 - methods\V03\three stages success rates box plots\';
excelPath = 'control mice - good - SR.xlsx';
titleP = "Success rates for control group across stages";

colorBeg = [234, 185, 50] / 255;  
colorMid = [106, 183, 193] / 255;    
colorExp = [75, 109, 51] / 255;    
colors = [colorBeg;colorMid;colorExp];

excelPath = fullfile(mainFolder, excelPath);

% Read the data
SR_table = readtable(excelPath);
SR_matrix = table2array(SR_table(:, 2:end)); % Exclude the first column (assuming it's day/mouse identifiers)
xLabels = ["Beginner" "Middle" "Expert"];

% Create figure
f = figure; 

% Create the boxplot within a tiled layout
nexttile; hold on;
coloredBoxTile(SR_matrix, colors, xLabels, titleP);

% Add legend
legend(xLabels, 'Location', 'northwest');

% Save the figure using a custom function (ensure valid figure handle)
mysave(f, fullfile(mainFolder, 'SR_stages'));

