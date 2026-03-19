function plotAvgTraceWithSEM(currTPAData, plotTitle, rgb, folderPath)
    % currTPAData: [ROIs x Frames x Trials]
    % plotTitle: string, used for figure title and filename
    % rgb: 1x3 color vector
    % folderPath: string for folder to save figure

    % Compute average across ROIs (dim 1)
    meanPerTrial = squeeze(mean(currTPAData, 1));  % [nFrames x nTrials]

    % Mean and SEM across trials
    avgTrace = mean(meanPerTrial, 2);             % [nFrames x 1]
    semTrace = std(meanPerTrial, 0, 2) / sqrt(size(meanPerTrial, 2));

    % Time axis
    nFrames = size(currTPAData, 2);
    frameRate = 10.4;
    time = (0:nFrames-1) / frameRate;

    % Plot
    f = figure('Name', plotTitle); hold on;

    % Shaded SEM
    fill([time, fliplr(time)], ...
         [avgTrace' + semTrace', fliplr(avgTrace' - semTrace')], ...
         rgb, 'EdgeColor', 'none', 'FaceAlpha', 0.3);

    % Mean trace
    plot(time, avgTrace, 'Color', rgb, 'LineWidth', 2);

    xlabel('Time (s)');
    ylabel('Average \DeltaF/F');
    title(plotTitle);
    grid on;

    % Save
    filename = fullfile(folderPath, plotTitle);
    mysave(f, char(filename));
    close all;
end
