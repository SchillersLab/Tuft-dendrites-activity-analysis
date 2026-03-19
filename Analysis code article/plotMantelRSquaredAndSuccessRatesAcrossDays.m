function plotMantelRSquaredAndSuccessRatesAcrossDays 
    
    close; clc; clear;
    
    % details of relevant experiment 
    mainFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis';
    animalName = '\CT51';
    neuronNumber = 'N1';
    runnerDate = '2023-02-02';
    runnerNumber = 'Run11-fixedSamplingRate-reclustered-3clusters';
    
    cluster = 3;
    mantelCluster = sprintf('MantelCluster%d_clustering_ByH.fig', cluster);
    rSquaredCluster = sprintf('rSquaredCluster%d_clustering_ByH.fig', cluster);
    outputSaveName = sprintf('SR-MantelRSquaredCluster%d', cluster);

    % run
    outputSave = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber,outputSaveName);
    mkNewFolder(outputSave);
        
    % File paths for the figures
    figure1Path = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber, 'SuccessRatesAcrossDays.fig');
    figure2Path = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber, 'Mantel Across Days', mantelCluster);
    figure3Path = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber, 'R squared pearson test across days', rSquaredCluster);

    % Load the figures
    figure1 = openfig(figure1Path);
    figure2 = openfig(figure2Path);
    figure3 = openfig(figure3Path);
    
   % Extract x-axis labels from the first figure
    figure1Axes = findobj(figure1, 'Type', 'axes');
    xTickLabels1 = cellstr(get(figure1Axes, 'XTickLabel'));

    % Extract y-axis data from the first figure
    lineObjects1 = findobj(figure1Axes, 'Type', 'line');
    SR_data = cell(length(lineObjects1), 1);
    for i = 1:length(lineObjects1)
        SR_data{i} = get(lineObjects1(i), 'YData')';
    end
    
    % Extract y-axis data from the second figure
    figure2Axes = findobj(figure2, 'Type', 'axes');
    lineObjects2 = findobj(figure2Axes, 'Type', 'line');
    mantel_data = cell(length(lineObjects2), 1);
    for i = 1:length(lineObjects2)
        mantel_data{i} = get(lineObjects2(i), 'YData')';
    end

    % Extract y-axis data from the second figure
    figure3Axes = findobj(figure3, 'Type', 'axes');
    lineObjects3 = findobj(figure3Axes, 'Type', 'line');
    rsquared_data = cell(length(lineObjects3), 1);
    for i = 1:length(lineObjects3)
        rsquared_data{i} = get(lineObjects3(i), 'YData')';
    end
    
    % Transpose the arrays
    xTickLabels1 = xTickLabels1';
    SR_data = cell2mat(SR_data)';
    mantel_data = cell2mat(mantel_data)';
    rsquared_data = cell2mat(rsquared_data)';
    numDataPoints = length(xTickLabels1);

    % Close the figures
    close(figure1);
    close(figure2);
    close(figure3);

    f1 = figure;
    set(f1, 'Position', [100, 100, 1900, 1300]); % Adjust the figure size as needed
    [ax, h1, h2] = plotyy(1:numDataPoints, SR_data, 1:numDataPoints, mantel_data);
    set(ax(1), 'XTick', 1:numDataPoints, 'XTickLabel', xTickLabels1);
    set(ax(1), 'YColor', get(h1(1), 'Color')); % Set color for the left y-axis
    set(ax(2), 'YColor', get(h2(1), 'Color')); % Set color for the right y-axis
    
    % Customize plot
    xlabel('training days');
    ylabel(ax(1), 'success rates');
    ylabel(ax(2), 'mantel');
    title('success rates and mantel across days', outputSaveName);
    
    % Set thicker lines
    set(h1, 'LineWidth', 1.5);
    set(h2, 'LineWidth', 1.5);
    
    % Set circular markers
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', 'o');
    
    % Enable gridlines
    grid on;
    
    % Adjust font size
    set(gca, 'FontSize', 12); % Change the font size as needed

    mysave(f1, [outputSave, '/SR_Mantel_AcrossDays']);
    close;

    f2 = figure;
    set(f2, 'Position', [100, 100, 1900, 1300]); % Adjust the figure size as needed
    [ax, h1, h2] = plotyy(1:numDataPoints, SR_data, 1:numDataPoints, mantel_data);
    set(ax(1), 'XTick', 1:numDataPoints, 'XTickLabel', xTickLabels1);
    set(ax(1), 'YColor', get(h1(1), 'Color')); % Set color for the left y-axis
    set(ax(2), 'YColor', get(h2(1), 'Color')); % Set color for the right y-axis
    
    % Customize plot
%     xlabel('training days');
    xtickangle(25);
    ylabel(ax(1), 'success rates');
    ylabel(ax(2), 'mantel');
    title('success rates and mantel across days', outputSaveName);
    
    % Set thicker lines
    set(h1, 'LineWidth', 1.5);
    set(h2, 'LineWidth', 1.5);
    
    % Set circular markers
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', 'o');
    
    % Enable gridlines
    grid on;
    
    % Adjust font size
    set(gca, 'FontSize', 10); % Change the font size as needed

    % Set y-axis limits
    minLeft = min(SR_data)*0.9;
    maxLeft = max(SR_data)*1.1;
    minRight = min(mantel_data)*0.9;
    maxRight = max(mantel_data)*1.1;
    ylim(ax(1), [minLeft, maxLeft]);
    ylim(ax(2), [minRight, maxRight]);

    % Set y-axis tick labels
    yticks(ax(1), minLeft:0.1:maxLeft);
    yticks(ax(2), minRight:0.1:maxRight);
    yticklabels(ax(1), minLeft:0.1:maxLeft);
    yticklabels(ax(2), minRight:0.1:maxRight);

    mysave(f2, [outputSave, '/SR_Mantel_AcrossDays_ylim']);
    close;


    f3 = figure;
    set(f3, 'Position', [100, 100, 1900, 1300]); % Adjust the figure size as needed
    [ax, h1, h2] = plotyy(1:numDataPoints, SR_data, 1:numDataPoints, rsquared_data);
    set(ax(1), 'XTick', 1:numDataPoints, 'XTickLabel', xTickLabels1);
    set(ax(1), 'YColor', get(h1(1), 'Color')); % Set color for the left y-axis
    set(ax(2), 'YColor', get(h2(1), 'Color')); % Set color for the right y-axis
    
    % Customize plot
    xlabel('training days');
    ylabel(ax(1), 'success rates');
    ylabel(ax(2), 'pearson r squared');
    title('success rates and pearson r^2 across days', outputSaveName);
    
    % Set thicker lines
    set(h1, 'LineWidth', 1.5);
    set(h2, 'LineWidth', 1.5);
    
    % Set circular markers
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', 'o');
    
    % Enable gridlines
    grid on;
    
    % Adjust font size
    set(gca, 'FontSize', 12); % Change the font size as needed

    mysave(f3, [outputSave, '/SR_Pearson_AcrossDays']);
    close;

    f4 = figure;
    set(f4, 'Position', [100, 100, 1900, 1300]); % Adjust the figure size as needed
    [ax, h1, h2] = plotyy(1:numDataPoints, SR_data, 1:numDataPoints, rsquared_data);
    set(ax(1), 'XTick', 1:numDataPoints, 'XTickLabel', xTickLabels1);
    set(ax(1), 'YColor', get(h1(1), 'Color')); % Set color for the left y-axis
    set(ax(2), 'YColor', get(h2(1), 'Color')); % Set color for the right y-axis
    
    % Customize plot
%     xlabel('training days');
    xtickangle(25);
    ylabel(ax(1), 'success rates');
    ylabel(ax(2), 'pearson r squared');
    title('success rates and pearson across days', outputSaveName);
    
    % Set thicker lines
    set(h1, 'LineWidth', 1.5);
    set(h2, 'LineWidth', 1.5);
    
    % Set circular markers
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', 'o');
    
    % Enable gridlines
    grid on;
    
    % Adjust font size
    set(gca, 'FontSize', 10); % Change the font size as needed

    % Set y-axis limits
    minLeft = min(SR_data)*0.9;
    maxLeft = max(SR_data)*1.1;
    minRight = min(rsquared_data)*0.9;
    maxRight = max(rsquared_data)*1.1;
    ylim(ax(1), [minLeft, maxLeft]);
    ylim(ax(2), [minRight, maxRight]);

    % Set y-axis tick labels
    yticks(ax(1), minLeft:0.1:maxLeft);
    yticks(ax(2), minRight:0.1:maxRight);
    yticklabels(ax(1), minLeft:0.1:maxLeft);
    yticklabels(ax(2), minRight:0.1:maxRight);

    mysave(f4, [outputSave, '/SR_Pearson_AcrossDays_ylim']);

    save([fullfile(outputSave, '\SR_Mantel_Pearson.mat')], 'xTickLabels1', 'SR_data', 'mantel_data', 'rsquared_data');
    close all;
end