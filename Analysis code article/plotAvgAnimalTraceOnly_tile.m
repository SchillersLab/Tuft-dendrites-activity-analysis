function plotAvgAnimalTraceOnly_tile(animalMatrix, plotTitle, rgb)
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

    plot(time, avgTrace, 'Color', rgb, 'LineWidth', 2);

    xlabel('Time (s)');
    ylabel('Average \DeltaF/F');
    title(plotTitle);
    
end
