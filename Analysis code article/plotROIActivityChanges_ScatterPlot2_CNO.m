function plotROIActivityChanges_ScatterPlot2_CNO(perMouse_allEventsAmpPerROIPerLearningStage, experimentsLabels, folderPath)
    % Ensure input is valid
    if isempty(perMouse_allEventsAmpPerROIPerLearningStage)
        error('Input structure is empty.');
    end

    % for later use in pie chart
    increaseColor = [6,173,187] / 255; % Cyan-like color
    decreaseColor = [244,160,77] / 250; % Orange color
    noChangeColor = [0.5 0.5 0.5]; % Grey
    
    % each row will be ROI
    % col1: ratio of mean amp between 2 stages
    % col2: 1[beginner->mid] or 2[mid->exp] or 3[beg->exp]
    insignificantROIsindexes = []; %save which ROIs are insignificant so later we can color them grey

    % same but per mouse
    insignificantROIsindexes_perMouse = []; %save which ROIs are insignificant so later we can color them grey

    % each row is an ROI
    % cols are beginner, middle, expert
    allROIsAvgAmp_matrix = [];

    % same but per mouse
    allROIsAvgAmp_matrix_perMouse = [];

    comparisons = {'Beginner to Middle', 'Middle to Expert', 'Beginner to Expert', 'Beginner to CNO', 'CNO to Middle', 'CNO to Expert'};
    
    % Loop over each mouse in the structure
    mouseNames = fieldnames(perMouse_allEventsAmpPerROIPerLearningStage);
    for m = 1:numel(mouseNames)
        mouseData = perMouse_allEventsAmpPerROIPerLearningStage.(mouseNames{m});
        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [];
        allROIsAvgAmp_matrix_perMouse.(char(mouseNames(m))) = [];
        mouseName = mouseNames{m};

        % Extract activity data and check for NaNs or invalid data
        if isfield(mouseData, 'beginner') && isfield(mouseData, 'CNO') && isfield(mouseData, 'middle') && isfield(mouseData, 'expert')
            beginnerData = mouseData.beginner; % Array of average activity for ROIs in Beginner
            CNOData = mouseData.CNO;
            middleData = mouseData.middle;    % Array of average activity for ROIs in Middle
            expertData = mouseData.expert;    % Array of average activity for ROIs in Expert
            
            % Ensure data arrays are of the same length
            if length(beginnerData) ~= length(middleData) || length(middleData) ~= length(expertData) || length(CNOData) ~= length(expertData)
                error('Data arrays for Beginner, CNO, Middle, and Expert must have the same length.');
            end
            
            % Run statistical tests for each comparison and track significant changes
            for roiIdx = 1:numel(beginnerData)
                data_beg = beginnerData{1, roiIdx};
                data_CNO = CNOData{1, roiIdx};
                data_mid = middleData{1, roiIdx};
                data_exp = expertData{1, roiIdx};
                if ~isempty(data_beg) && ~isempty(data_CNO) && ~isempty(data_mid) && ~isempty(data_exp) 
                    
%                     % Compare Beginner to Middle
%                     [h1, p1] = ttest2(data_beg, data_mid);
%                     % Compare Middle to Expert
%                     [h2, p2] = ttest2(data_mid, data_exp);
%                     % compare beginner to expert
%                     [h3, p3] = ttest2(data_beg, data_exp);
                    
                    % same but  Mann-Whitney U Test instead of ttest2
                    [p1, h1] = ranksum(data_beg, data_mid); % Beginner vs Middle
                    [p2, h2] = ranksum(data_mid, data_exp); % Middle vs Expert
                    [p3, h3] = ranksum(data_beg, data_exp); % Beginner vs Expert
                    [p4, h4] = ranksum(data_beg, data_CNO); % Beginner vs CNO
                    [p5, h5] = ranksum(data_mid, data_CNO); % Middle vs CNO
                    [p6, h6] = ranksum(data_exp, data_CNO); % Expert vs CNO

                    if h1 == 0 % save it if its insignificant
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 1];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 1];
                     end
                     if h2 == 0
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 2];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 2];

                     end 
                     if h3 == 0
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 3];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 3];

                     end
                     if h4 == 0
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 4];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 4];

                     end
                     if h5 == 0
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 5];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 5];

                     end
                     if h6 == 0
                        insignificantROIsindexes = [insignificantROIsindexes; roiIdx, 6];
                        insignificantROIsindexes_perMouse.(char(mouseNames(m))) = [insignificantROIsindexes_perMouse.(char(mouseNames(m))); roiIdx, 6];

                    end

                    % save all rois data avg amplitude in one matrix
                    allROIsAvgAmp_matrix = [allROIsAvgAmp_matrix; mean(data_beg), mean(data_CNO), mean(data_mid), mean(data_exp)];
                    allROIsAvgAmp_matrix_perMouse.(char(mouseNames(m))) = [allROIsAvgAmp_matrix_perMouse.(char(mouseNames(m))); mean(data_beg), mean(data_CNO), mean(data_mid), mean(data_exp)];
                end
            end
        end
    
        % figure for each mouse (pie chart)
        figure('Name', ['ROI Changes for ', mouseName], 'NumberTitle', 'off', ...
               'Units', 'normalized', 'OuterPosition', [0 0 1 1]); % Full-screen; 
        tiledlayout(4,3);
        
        %%
        xStages_row1 = [1, 3, 1]; % X-axis stages: Beginner, Middle, Beginner
        yStages_row1 = [3, 4, 4]; % Y-axis stages: Middle, Expert, Expert
        xStages_row2 = [2, 2, 2]; % X-axis stages: CNO, CNO, CNO
        yStages_row2 = [1, 3, 4]; % Y-axis stages: beginner, middle, expert

        curr_allROIsAvgAmp_matrix = allROIsAvgAmp_matrix_perMouse.(char(mouseNames(m)));
        curr_insignificantROIsindexes = insignificantROIsindexes_perMouse.(char(mouseNames(m)));
        numROIs = size(curr_allROIsAvgAmp_matrix,1); % Number of ROIs
        tileCount = 1;
        
        for i = 1:3
            x = curr_allROIsAvgAmp_matrix(:, xStages_row1(i));
            y = curr_allROIsAvgAmp_matrix(:, yStages_row1(i));
        
            % Initialize logical arrays
            isIncrease = false(numROIs, 1);
            isDecrease = false(numROIs, 1);
            isNoChange = false(numROIs, 1);
        
                % Check each ROI separately
                for roiIdx = 1:numROIs
                    if ismember([roiIdx, i], curr_insignificantROIsindexes, 'rows')
                        isNoChange(roiIdx) = true;
                    elseif y(roiIdx) > x(roiIdx)
                        isIncrease(roiIdx) = true;
                    elseif y(roiIdx) < x(roiIdx)
                        isDecrease(roiIdx) = true;
                    end
                end
            
                % Scatter Plot (Row 1: Tiles 1-3)
%                 nexttile(i);
                nexttile(tileCount);
                hold on;
                scatter(x(isIncrease), y(isIncrease), 20, increaseColor, 'filled'); % Increased ROIs
                scatter(x(isDecrease), y(isDecrease), 20, decreaseColor, 'filled'); % Decreased ROIs
                scatter(x(isNoChange), y(isNoChange), 20, noChangeColor, 'filled'); % No change ROIs
                plot(0:3, 0:3, 'k--', 'LineWidth', 1); % 1:1 line from (0,0) to (3,3)
                xlabel(experimentsLabels(xStages_row1(i)));
                ylabel(experimentsLabels(yStages_row1(i)));
                
                title([mouseName, ': ', comparisons{i}]);
                xlim([0 3]); ylim([0 3]);
                axis square;
                hold off;
            
                % Pie Chart (Row 2: Tiles 4-6)
%                 nexttile(i+3);
                nexttile(tileCount+3);
                totalROIs = length(x);
                numIncrease = sum(isIncrease) / totalROIs * 100;
                numDecrease = sum(isDecrease) / totalROIs * 100;
                numNoChange = sum(isNoChange) / totalROIs * 100;
                pie([numIncrease, numDecrease, numNoChange], { ...
                    sprintf('Increase (%.1f%%)', numIncrease), ...
                    sprintf('Decrease (%.1f%%)', numDecrease), ...
                    sprintf('No Change (%.1f%%)', numNoChange)});
                colormap([increaseColor; decreaseColor; noChangeColor]);
                title(['ROI Changes: ', comparisons{i}]);
                tileCount = tileCount+1;
        end
        
        tileCount = 7;
        for i = 1:3
            x = curr_allROIsAvgAmp_matrix(:, xStages_row2(i));
            y = curr_allROIsAvgAmp_matrix(:, yStages_row2(i));
        
            % Initialize logical arrays
            isIncrease = false(numROIs, 1);
            isDecrease = false(numROIs, 1);
            isNoChange = false(numROIs, 1);
        
                % Check each ROI separately
                for roiIdx = 1:numROIs
                    if ismember([roiIdx, i], curr_insignificantROIsindexes, 'rows')
                        isNoChange(roiIdx) = true;
                    elseif y(roiIdx) > x(roiIdx)
                        isIncrease(roiIdx) = true;
                    elseif y(roiIdx) < x(roiIdx)
                        isDecrease(roiIdx) = true;
                    end
                end
            
                % Scatter Plot (Row 1: Tiles 1-3)
                nexttile(tileCount);
                hold on;
                scatter(x(isIncrease), y(isIncrease), 20, increaseColor, 'filled'); % Increased ROIs
                scatter(x(isDecrease), y(isDecrease), 20, decreaseColor, 'filled'); % Decreased ROIs
                scatter(x(isNoChange), y(isNoChange), 20, noChangeColor, 'filled'); % No change ROIs
                plot(0:3, 0:3, 'k--', 'LineWidth', 1); % 1:1 line from (0,0) to (3,3)
                xlabel(experimentsLabels(xStages_row2(i)));
                ylabel(experimentsLabels(yStages_row2(i)));
                
                title([mouseName, ': ', comparisons{i+3}]);
                xlim([0 3]); ylim([0 3]);
                axis square;
                hold off;
            
                % Pie Chart (Row 2: Tiles 4-6)
                nexttile(tileCount+3);
                totalROIs = length(x);
                numIncrease = sum(isIncrease) / totalROIs * 100;
                numDecrease = sum(isDecrease) / totalROIs * 100;
                numNoChange = sum(isNoChange) / totalROIs * 100;
                pie([numIncrease, numDecrease, numNoChange], { ...
                    sprintf('Increase (%.1f%%)', numIncrease), ...
                    sprintf('Decrease (%.1f%%)', numDecrease), ...
                    sprintf('No Change (%.1f%%)', numNoChange)});
                colormap([increaseColor; decreaseColor; noChangeColor]);
                title(['ROI Changes: ', comparisons{i+3}]);

                tileCount = tileCount + 1;
        end

         % --- Save the figure ---
        mysave(gcf, fullfile(folderPath, [mouseName, '_ROI_Changes.png']));
        close(gcf); % Close the figure after saving to free memory

    end
    
    % Now we will create the plot
   % Create figure with 3 tiles
   % Define colors
increaseColor = [6,173,187] / 255; % Cyan-like color
decreaseColor = [244,160,77] / 250; % Orange color
noChangeColor = [0.5 0.5 0.5]; % Grey

tiledlayout(2,3); % 2 rows, 3 columns (scatter plots on row 1, pie charts on row 2)

comparisons = {'Beginner to Middle', 'Middle to Expert', 'Beginner to Expert'};
xStages_row1 = [1, 2, 1]; % X-axis stages: Beginner, Middle, Beginner
yStages_row1 = [2, 3, 3]; % Y-axis stages: Middle, Expert, Expert

numROIs = size(allROIsAvgAmp_matrix,1); % Number of ROIs

for i = 1:3
    x = allROIsAvgAmp_matrix(:, xStages_row1(i));
    y = allROIsAvgAmp_matrix(:, yStages_row1(i));

    % Initialize logical arrays
    isIncrease = false(numROIs, 1);
    isDecrease = false(numROIs, 1);
    isNoChange = false(numROIs, 1);

    % Check each ROI separately
    for roiIdx = 1:numROIs
        if ismember([roiIdx, i], insignificantROIsindexes, 'rows')
            isNoChange(roiIdx) = true;
        elseif y(roiIdx) > x(roiIdx)
            isIncrease(roiIdx) = true;
        elseif y(roiIdx) < x(roiIdx)
            isDecrease(roiIdx) = true;
        end
    end

    % Scatter Plot (Row 1: Tiles 1-3)
    nexttile(i);
    hold on;
    scatter(x(isIncrease), y(isIncrease), 20, increaseColor, 'filled'); % Increased ROIs
    scatter(x(isDecrease), y(isDecrease), 20, decreaseColor, 'filled'); % Decreased ROIs
    scatter(x(isNoChange), y(isNoChange), 20, noChangeColor, 'filled'); % No change ROIs
    plot(0:3, 0:3, 'k--', 'LineWidth', 1); % 1:1 line from (0,0) to (3,3)
    xlabel(experimentsLabels(xStages_row1(i)));
    ylabel(experimentsLabels(yStages_row1(i)));
%     xlabel(comparisons{i}(1:9));
%     ylabel(comparisons{i}(end-6:end));
    title(comparisons{i});
    xlim([0 3]); ylim([0 3]);
    axis square;
    hold off;

    % Pie Chart (Row 2: Tiles 4-6)
    nexttile(i+3);
    totalROIs = length(x);
    numIncrease = sum(isIncrease) / totalROIs * 100;
    numDecrease = sum(isDecrease) / totalROIs * 100;
    numNoChange = sum(isNoChange) / totalROIs * 100;
    pie([numIncrease, numDecrease, numNoChange], { ...
        sprintf('Increase (%.1f%%)', numIncrease), ...
        sprintf('Decrease (%.1f%%)', numDecrease), ...
        sprintf('No Change (%.1f%%)', numNoChange)});
    colormap([increaseColor; decreaseColor; noChangeColor]);
    title(['ROI Changes: ', comparisons{i}]);
end

% count how many ROIs we have
totalROICountAllMice = 0;

% Loop through each mouse and count rows
for i = 1:numel(mouseNames)
    currMatrix = allROIsAvgAmp_matrix_perMouse.(mouseNames{i});
    totalROICountAllMice = totalROICountAllMice + size(currMatrix, 1);
end


save(fullfile(folderPath, 'ROI_TrendsPerMouse.mat'), 'insignificantROIsindexes_perMouse', 'allROIsAvgAmp_matrix_perMouse', 'totalROICountAllMice');

end
