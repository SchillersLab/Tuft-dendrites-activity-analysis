function plotAvgTraceWithSEM_tile(animalMatrix, plotTitle, rgb)
    % animalMatrix: [nAnimals x nFrames]
    % plotTitle: string for title and filename
    % rgb: 1x3 color for line

    % Step 1: Compute average and SEM
    avgTrace = mean(animalMatrix, 1, 'omitnan');  % [1 x nFrames]
    semTrace = std(animalMatrix, 0, 1, 'omitnan') ./ sqrt(sum(~isnan(animalMatrix), 1));

    % Step 2: Time axis
    nFrames = size(animalMatrix, 2);
    frameRate = 10.4;
    time = (0:nFrames-1) / frameRate;

    % Step 3: Plot average with SEM shaded area
    hold on;
    fill([time, fliplr(time)], ...
         [avgTrace + semTrace, fliplr(avgTrace - semTrace)], ...
         rgb, 'FaceAlpha', 0.2, 'EdgeColor', 'none'); % Shaded SEM
    plot(time, avgTrace, 'Color', rgb, 'LineWidth', 2);

    % Step 4: Labels
    xlabel('Time (s)');
    ylabel('Average \DeltaF/F');
    title(plotTitle);
end
