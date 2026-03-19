
clear; clc; close all;
% load data
load('C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figures from Yonatan\within_between_correlation.mat')

% between_color = [22 48 32]/250;
% between_color = [125 141 134]/250;
between_color = [39 63 79]/250;
% within_color = [182 196 182]/250;
% within_color = [188 168 141]/250;
within_color = [215 215 215]/250;

f = figure('Units', 'normalized', 'OuterPosition', [0 0 1 1]); hold on;

% box plot

% Initialize arrays to collect everything
allData = [];
groupLabels = {};
positions = [];

% Start at position 1
posCounter = 1;

% Helper to add data from a given stage
stages = {'Beginner', 'Middle', 'Expert'};
dataStages = {beginner, middle, expert};

for s = 1:3
    data = dataStages{s};
    label = stages{s};
    nRows = size(data, 1);

    % First column: within
    allData = [allData; data(:,1)];
    groupLabels = [groupLabels; repmat({[label ' - Within']}, nRows, 1)];
    positions = [positions; posCounter];

    % Second column: between
    allData = [allData; data(:,2)];
    groupLabels = [groupLabels; repmat({[label ' - Between']}, nRows, 1)];
    positions = [positions; posCounter + 1];

    % Add space before next group
    posCounter = posCounter + 3; % 1 for within, 1 for between, 1 space
end

% Create boxplot
nexttile; hold on;
boxplot(allData, groupLabels, 'Positions', positions, 'Widths', 0.6, 'Colors', 'k');

% Color patches with transparency
h = findobj(gca, 'Tag', 'Box');
colors = repmat({between_color, within_color}, 1, 3); % for 3 stages
colors = colors(end:-1:1); % reverse for MATLAB order

for i = 1:length(h)
    patch(get(h(i), 'XData'), get(h(i), 'YData'), colors{i}, ...
        'FaceAlpha', 0.4, 'EdgeColor', 'k');
end

% Adjust axes
set(gca, 'XTick', [1.5, 4.5, 7.5], 'XTickLabel', stages);
xlim([0, posCounter]);
ylabel('Value');
box on;
% Add data points as black filled dots (no jitter)
uniqueGroups = unique(groupLabels, 'stable');

for i = 1:length(uniqueGroups)
    xpos = positions(i);  % X position of current box
    thisGroup = strcmp(groupLabels, uniqueGroups{i});
    y = allData(thisGroup);  % Y values of data in this group

    scatter(ones(size(y)) * xpos, y, 20, 'k', 'filled', 'MarkerFaceAlpha', 0.6);
end
legend({'Within' 'Between'});

%% do box plots with lines
% Initialize arrays to collect everything
allData = [];
groupLabels = {};
positions = [];

% Start at position 1
posCounter = 1;

% Define stages and data
stages = {'Beginner', 'Middle', 'Expert'};
dataStages = {beginner, middle, expert};

% Store position indices for within/between to draw connecting lines later
posIndices = zeros(3,2); % each row: [withinPos betweenPos]

for s = 1:3
    data = dataStages{s};
    label = stages{s};
    nRows = size(data, 1);

    % Save x positions
    posIndices(s, :) = [posCounter, posCounter + 1];

    % First column: within
    allData = [allData; data(:,1)];
    groupLabels = [groupLabels; repmat({[label ' - Within']}, nRows, 1)];
    positions = [positions; posCounter];

    % Second column: between
    allData = [allData; data(:,2)];
    groupLabels = [groupLabels; repmat({[label ' - Between']}, nRows, 1)];
    positions = [positions; posCounter + 1];

    % Add space before next group
    posCounter = posCounter + 3;
end

% Create boxplot
nexttile; hold on;
boxplot(allData, groupLabels, 'Positions', positions, 'Widths', 0.6, 'Colors', 'k');

% Color patches with transparency
h = findobj(gca, 'Tag', 'Box');
colors = repmat({between_color, within_color}, 1, 3); % 3 stages × 2
colors = colors(end:-1:1);  % Reverse for MATLAB order

for i = 1:length(h)
    patch(get(h(i), 'XData'), get(h(i), 'YData'), colors{i}, ...
        'FaceAlpha', 0.4, 'EdgeColor', 'k');
end

% Add data points as black filled dots (no jitter)
uniqueGroups = unique(groupLabels, 'stable');

for i = 1:length(uniqueGroups)
    xpos = positions(i);  % X position of current box
    thisGroup = strcmp(groupLabels, uniqueGroups{i});
    y = allData(thisGroup);  % Y values of data in this group

    scatter(ones(size(y)) * xpos, y, 20, 'k', 'filled', 'MarkerFaceAlpha', 0.6);
end

% Add connecting lines between paired points
for s = 1:3
    data = dataStages{s};
    x1 = posIndices(s,1); % within
    x2 = posIndices(s,2); % between

    for i = 1:size(data,1)
        y = [data(i,1), data(i,2)];
        plot([x1, x2], y, '-', 'Color', [0 0 0 0.3]);
    end
end

% Final axis tweaks
set(gca, 'XTick', mean(posIndices, 2), 'XTickLabel', stages);
xlim([0, posCounter]);
ylabel('Value');
box on;

% Optional legend
legend({'Within', 'Between'}, 'Location', 'best');


%% do bar plots
% Example color inputs (replace with your RGB arrays)
% within_color = [0.2, 0.6, 0.9];
% between_color = [0.9, 0.4, 0.4];

% Initialize containers
means = [];
errors = [];
positions = [];
allData = [];
groupLabels = {};

% Position counter
posCounter = 1;
stages = {'Beginner', 'Middle', 'Expert'};
dataStages = {beginner, middle, expert};

for s = 1:3
    data = dataStages{s};
    label = stages{s};

    % First column: within
    means(end+1) = mean(data(:,1));
    errors(end+1) = std(data(:,1)) / sqrt(size(data,1));
    positions(end+1) = posCounter;
    allData = [allData; data(:,1)];
    groupLabels = [groupLabels; repmat({[label ' - Within']}, size(data,1), 1)];

    % Second column: between
    means(end+1) = mean(data(:,2));
    errors(end+1) = std(data(:,2)) / sqrt(size(data,1));
    positions(end+1) = posCounter + 1;
    allData = [allData; data(:,2)];
    groupLabels = [groupLabels; repmat({[label ' - Between']}, size(data,1), 1)];

    % Advance position (leave a gap between stages)
    posCounter = posCounter + 3;
end

% Create figure and plot bars
nexttile; hold on;
barHandles = bar(positions, means, 'FaceColor', 'flat', 'BarWidth', 0.6);
% Set bar colors
barColors = repmat([between_color; within_color], 3, 1);
barHandles.CData = barColors;
alpha(barHandles, 0.4);  % Set opacity

% Add error bars
errorbar(positions, means, errors, 'k', 'LineStyle', 'none', 'LineWidth', 1);

% Add individual data points (black dots)
uniqueGroups = unique(groupLabels, 'stable');
for i = 1:length(uniqueGroups)
    xpos = positions(i);
    y = allData(strcmp(groupLabels, uniqueGroups{i}));
    scatter(ones(size(y)) * xpos, y, 20, 'k', 'filled', 'MarkerFaceAlpha', 0.6);
end

% Adjust axes
set(gca, 'XTick', [1.5, 4.5, 7.5], 'XTickLabel', stages);
xlim([0, posCounter]);
ylabel('Value');
box on;

% do bar plots with lines
% Initialize containers
means = [];
errors = [];
positions = [];
allData = [];
groupLabels = {};

% Position counter
posCounter = 1;
stages = {'Beginner', 'Middle', 'Expert'};
dataStages = {beginner, middle, expert};

for s = 1:3
    data = dataStages{s};
    label = stages{s};

    % First column: within
    means(end+1) = mean(data(:,1));
    errors(end+1) = std(data(:,1)) / sqrt(size(data,1));
    positions(end+1) = posCounter;
    allData = [allData; data(:,1)];
    groupLabels = [groupLabels; repmat({[label ' - Within']}, size(data,1), 1)];

    % Second column: between
    means(end+1) = mean(data(:,2));
    errors(end+1) = std(data(:,2)) / sqrt(size(data,1));
    positions(end+1) = posCounter + 1;
    allData = [allData; data(:,2)];
    groupLabels = [groupLabels; repmat({[label ' - Between']}, size(data,1), 1)];

    % Advance position (leave a gap between stages)
    posCounter = posCounter + 3;
end

% Create figure and plot b6ars
nexttile; hold on;
barHandles = bar(positions, means, 'FaceColor', 'flat', 'BarWidth', 0.6);
% Set bar colors
barColors = repmat([between_color; within_color], 3, 1);
barHandles.CData = barColors;
alpha(barHandles, 0.4);  % Set opacity

% Add error bars
errorbar(positions, means, errors, 'k', 'LineStyle', 'none', 'LineWidth', 1);

% Add individual data points (black dots)
uniqueGroups = unique(groupLabels, 'stable');
for i = 1:length(uniqueGroups)
    xpos = positions(i);
    y = allData(strcmp(groupLabels, uniqueGroups{i}));
    scatter(ones(size(y)) * xpos, y, 20, 'k', 'filled', 'MarkerFaceAlpha', 0.6);
end
% Add connecting lines between paired data points for each stage
posIndices = [1, 2; 4, 5; 7, 8]; % x positions for within & between for each stage

for s = 1:3
    data = dataStages{s};
    pos1 = posIndices(s,1); % position of "within"
    pos2 = posIndices(s,2); % position of "between"
    n = size(data,1);       % number of paired samples

    for i = 1:n
        x = [pos1, pos2];
        y = [data(i,1), data(i,2)];
        plot(x, y, '-', 'Color', [0 0 0 0.3]); % semi-transparent black line
    end
end

% Adjust axes
set(gca, 'XTick', [1.5, 4.5, 7.5], 'XTickLabel', stages);
xlim([0, posCounter]);
ylabel('Value');
box on;
