clc; clear; close all;

% Define file paths and parameters
mainFolder = 'C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figure 1 - methods\V06\success rates figure\';
runnerNumber = 'Run3';
excelPath = 'control group success rates.xlsx';
titleP = "Success rates for control group across days";

color_group = [0.3010 0.7450 0.9330]; % Color for the original shading
colorBeg = [234, 185, 50] / 255;    % For 0 <= y < 0.2
colorMid = [106, 183, 193] / 255;    % For 0.2 <= y < 0.4
colorExp = [75, 109, 51] / 255;    % For y >= 0.4

folderPath = fullfile(mainFolder, runnerNumber);
excelPath = fullfile(folderPath, excelPath);

% Read the data
SR_table = readtable(excelPath);
SR_matrix = table2array(SR_table(:, 2:end)); % Exclude the first column (assuming it's day/mouse identifiers)

% Data processing
x_data = 1:size(SR_matrix, 2); % Days
mean_group = mean(SR_matrix, 1, 'omitnan'); % Mean success rate
sem_group = std(SR_matrix, 0, 1, 'omitnan') ./ sqrt(size(SR_matrix, 1)); % SEM

%% Figure 1: Original Shading with One Color
f1 = figure; hold on;
title([titleP, ' (Original Shading)']);
xlabel('Training day');
ylabel('Success rate (%)');

% Plot mean with SEM as shaded area (original shading)
fill([x_data, fliplr(x_data)], ...
    [mean_group + sem_group, fliplr(mean_group - sem_group)], ...
    color_group, 'FaceAlpha', 0.2, 'EdgeColor', 'k', 'LineWidth', 1);

% Plot mean with -o
plot(x_data, mean_group, '-o', 'Color', 'k', 'LineWidth', 1.5, 'MarkerFaceColor', 'k');

% Save figure
legend('SEM', 'Mean success rate');
mysave(f1, fullfile(folderPath, 'SR_original_shading'));

% Figure 2: Shading with Changing Colors
f2 = figure; hold on;
title([titleP, ' (Conditional Shading)']);
xlabel('Training day');
ylabel('Success rate (%)');

% Array to store handles for the legend
legend_handles = [];
legend_labels = {};

% Loop through x_data to plot SEM for each segment
for i = 1:(length(x_data) - 1)
    % Define the segment for shading
    x_segment = [x_data(i), x_data(i + 1), x_data(i + 1), x_data(i)];
    y_upper = [mean_group(i) + sem_group(i), mean_group(i + 1) + sem_group(i + 1)];
    y_lower = [mean_group(i) - sem_group(i), mean_group(i + 1) - sem_group(i + 1)];
    y_segment = [y_upper, fliplr(y_lower)];
    
    % Determine color based on the average y value in the segment
    mean_y = mean([mean_group(i), mean_group(i + 1)]);
    if mean_y < 0.2
        fill_color = colorBeg;
        if isempty(find(strcmp(legend_labels, 'Beginner'), 1)) % Add legend handle once
            h = fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
            legend_handles = [legend_handles, h];
            legend_labels = [legend_labels, 'Beginner'];
        else
            fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
        end
    elseif mean_y < 0.4
        fill_color = colorMid;
        if isempty(find(strcmp(legend_labels, 'Middle'), 1))
            h = fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
            legend_handles = [legend_handles, h];
            legend_labels = [legend_labels, 'Middle'];
        else
            fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
        end
    else
        fill_color = colorExp;
        if isempty(find(strcmp(legend_labels, 'Expert'), 1))
            h = fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
            legend_handles = [legend_handles, h];
            legend_labels = [legend_labels, 'Expert'];
        else
            fill(x_segment, y_segment, fill_color, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
        end
    end

    % Add strokes to the top and bottom of the shaded region
    plot(x_data(i:i+1), y_upper, 'k', 'LineWidth', 1); % Top edge
    plot(x_data(i:i+1), y_lower, 'k', 'LineWidth', 1); % Bottom edge
end

% Plot mean line
h_mean = plot(x_data, mean_group, '-o', 'Color', 'k', 'LineWidth', 1.5, 'MarkerFaceColor', 'k');
legend_handles = [legend_handles, h_mean];
legend_labels = [legend_labels, 'Mean'];

% Add the legend
legend(legend_handles, legend_labels, 'Location', 'northwest');

% Save the figure
mysave(f2, fullfile(folderPath, 'SR_conditional_shading'));
close all;

%% Repeated-measures ANOVA: effect of Day (single group)

    % SR_matrix: nMice x nDays
    numDays  = size(SR_matrix, 2);
    numMice  = size(SR_matrix, 1);
    
    % Create table for fitrm
    T = array2table(SR_matrix, ...
        'VariableNames', strcat('Day', string(1:numDays)));
    
    % Mouse ID (required for repeated measures)
    T.Mouse = (1:numMice)';
    
    % Within-subject design
    within = table((1:numDays)', 'VariableNames', {'Day'});
    
    % Fit repeated-measures model
    formulaStr = sprintf('Day1-Day%d ~ 1', numDays); % no between-subject factor
    rm = fitrm(T, formulaStr, 'WithinDesign', within);
    
    % Run repeated-measures ANOVA
    anovaTbl = ranova(rm, 'WithinModel', 'Day');
    disp('Repeated-measures ANOVA: effect of Day');
    disp(anovaTbl);
    
    % Optional: post-hoc pairwise comparisons between days
    posthoc = multcompare(rm, 'Day', 'ComparisonType', 'tukey-kramer');
    disp('Post-hoc comparisons between days');
    disp(posthoc);


save(fullfile(folderPath, 'workspace.mat'));
