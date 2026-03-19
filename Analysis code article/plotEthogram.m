function plotEthogram()

    % Prompt user to select folder containing CSV files
    folderName = uigetdir(pwd, 'Select Folder with CSV Files');
    if folderName == 0
        return; % User canceled
    end

    % Get a list of CSV files in the selected folder
    files = dir(fullfile(folderName, '*.csv'));
    numTrials = length(files);
    
    % Define custom colors for motifs
    customColors = [
        255, 255, 255;
        255, 255, 255;
        255, 201, 14;  % Motif 1
        0, 162, 232;   % Motif 2
        255, 127, 39;  % Motif 3
        163, 73, 164;  % Motif 4
        200, 191, 231; % Motif 5
        34, 177, 76;   % Motif 6
        182, 14, 22;   % Motif 7
        195, 195, 195;  % Motif 8
        255, 255, 255
    ] / 255; % Normalize to [0, 1] range

    % Initialize figure for ethogram
    f_ethogram = figure('Position', [100, 100, 2500, 1500]);
    hold on;
    title('Ethogram');
    xlabel('Time (s)');
    ylabel('Trials');
    xlim([-4 8]);
    ylim([0 numTrials]);
    
    % Process each CSV file
    for trialIdx = 1:numTrials
        % Read CSV file
        filePath = fullfile(folderName, files(trialIdx).name);
        % Read the data including headers
        data = readtable(filePath); % Reads CSV data into a table

        % Get the number of motifs from the headers
        motifNames = data.Properties.VariableNames;
        numMotifs = length(motifNames);

        % Extract frame numbers from 'Var1'
        frameNumbers = data.Var1; % Assuming 'Var1' contains frame numbers

        % Loop through each behavioral motif (column)
        for motifIdx = 2:numMotifs % Start from 2 assuming Var1 is the first column
            motifData = table2array(data(:, motifIdx)); % Convert column to array
            % Find indices where motif occurs
            motifIndices = find(motifData == 1);
            
            % Plot rectangles for the motif
            for index = motifIndices'
                % Get the corresponding frame number
                frame = frameNumbers(index);
                % Calculate position for the rectangle
                xPos = (frame - 1) / 200 - 4; % Convert frame to seconds and adjust for -4s offset
                yPos = trialIdx - 0.5;         % Position in the trial space
                rectWidth = 1 / 200;            % Width of the rectangle in seconds
                rectHeight = 1;                 % Height of the rectangle
                
                % Determine color based on motif name
                if any(strcmp(motifNames{motifIdx}, {'background', 'Perch', 'Table'}))
                    color = [1, 1, 1]; % White for specific motifs
                else
                    color = customColors(min(motifIdx-1, size(customColors, 1)), :); % Get custom color
                end

                    rectangle('Position', [xPos, yPos, rectWidth, rectHeight], ...
                  'FaceColor', color, ... % Use determined color
                  'EdgeColor', 'none');      % Set transparency to 70%

            end
        end
    end

    % Adjust the Y-axis ticks to represent trial numbers (1 to numTrials)
    set(gca, 'YTick', 1:numTrials, 'YTickLabel', 1:numTrials);

    % Create legend with color patches
    legendHandles = gobjects(numMotifs-1, 1); % Preallocate legend handles
    for motifIdx = 2:numMotifs
        % Determine color for legend
        if any(strcmp(motifNames{motifIdx}, {'background', 'Perch', 'Table'}))
            legendColor = [1, 1, 1]; % White for specific motifs
        else
            legendColor = customColors(min(motifIdx-1, size(customColors, 1)), :); % Get custom color
        end
        legendHandles(motifIdx-1) = patch(nan, nan, legendColor); % Create a patch for legend
    end
    
    % Create legend with motif names
    legend(legendHandles, motifNames(2:end), 'Location', 'eastoutside', 'Orientation', 'vertical');
    
    hold off;

    mysave(f_ethogram, [folderName, '/f_ethogram']);
    
    close all;
end
