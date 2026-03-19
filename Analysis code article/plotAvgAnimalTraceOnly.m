function plotAvgAnimalTraceOnly(animalMatrix, plotTitle, rgb, folderPath)
    % animalMatrix: [nAnimals x nFrames]
    % plotTitle: string for title and filename
    % rgb: 1x3 color for line
    % folderPath: where to save

    % Step 1: Compute average across animals
    avgTrace = mean(animalMatrix, 1);  % [1 x nFrames]

    % Step 2: Time axis
    nFrames = size(animalMatrix, 2);
    frameRate = 10.4;
    time = (0:nFrames-1) / frameRate;

    % Step 3: Plot
    f = figure('Name', plotTitle); hold on;

    plot(time, avgTrace, 'Color', rgb, 'LineWidth', 2);

    xlabel('Time (s)');
    ylabel('Average \DeltaF/F');
    title(plotTitle);
    grid on;

    % Save
    filename = fullfile(folderPath, plotTitle);
    mysave(f, char(filename));
end
