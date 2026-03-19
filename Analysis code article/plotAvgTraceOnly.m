function plotAvgTraceOnly(currTPAData, plotTitle, rgb, folderPath)
    % currTPAData: [ROIs x Frames x Trials]
    % plotTitle: string, used for figure title and filename
    % rgb: 1x3 color vector
    % folderPath: string for folder to save figure

    % Compute average across ROIs (dim 1)
    meanPerTrial = squeeze(mean(currTPAData, 1));  % [nFrames x nTrials]

    % Mean across trials
    avgTrace = mean(meanPerTrial, 2);             % [nFrames x 1]

    % Time axis
    nFrames = size(currTPAData, 2);
    frameRate = 10.4;
    time = (0:nFrames-1) / frameRate;

    % Plot
    f = figure('Name', plotTitle); hold on;

    % Mean trace only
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
