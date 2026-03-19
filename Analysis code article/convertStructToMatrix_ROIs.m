function roiMatrix = convertStructToMatrix(x_struct)
    miceNames = fieldnames(x_struct);  % Extract mouse names (X fields)
    learningStages = fieldnames(x_struct.(miceNames{1}));  % Extract learning stage names (Y fields)

    % Determine total number of ROIs across all mice
    totalROIs = sum(cellfun(@(mouse) length(x_struct.(mouse).(learningStages{1})), miceNames));

    % Initialize output matrix (rows: all ROIs, cols: learning stages)
    roiMatrix = nan(totalROIs, length(learningStages));  

    rowIdx = 1;  % Keeps track of the row index for insertion

    % Loop through each mouse
    for mouseIdx = 1:length(miceNames)
        mouseName = miceNames{mouseIdx};

        % Determine number of ROIs for this mouse (same across learning stages)
        numROIs = length(x_struct.(mouseName).(learningStages{1}));

        % Loop through each learning stage and fill the matrix
        for colIdx = 1:length(learningStages)
            stageName = learningStages{colIdx};
            roiMatrix(rowIdx:rowIdx+numROIs-1, colIdx) = x_struct.(mouseName).(stageName);
        end

        % Move to next set of ROIs
        rowIdx = rowIdx + numROIs;
    end
end
