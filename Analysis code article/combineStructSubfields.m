function [structCombined, overallMean] = combineStructSubfields(x_struct)
    % Get all mouse IDs (fields of the struct)
    mouseIDs = fieldnames(x_struct);
    numMice = numel(mouseIDs);
    
    % Get the learning stage names dynamically from the first mouse
    firstMouseName = mouseIDs{1};
    stageNames = fieldnames(x_struct.(firstMouseName)); 
    numStages = numel(stageNames);

    % Initialize output struct with empty arrays for each learning stage
    structCombined = struct();
    allCombinedValues = [];  % This will store all values across stages and mice
    
    for j = 1:numStages
        stageName = stageNames{j};
        structCombined.(stageName) = []; % Start with an empty array
    end

    % Loop through each mouse and append its data to the corresponding stage
    for i = 1:numMice
        mouseName = mouseIDs{i}; % Get mouse name
        
        for j = 1:numStages
            stageName = stageNames{j}; % Get stage name (e.g., beginner, middle, expert)
            if isfield(x_struct.(mouseName), stageName) % some CNO mice have no expert
                stageEvents = x_struct.(mouseName).(stageName); % Extract data
                % Append to the corresponding field in structCombined
                structCombined.(stageName) = [structCombined.(stageName); stageEvents];
                % Append data to allCombinedValues for overall mean calculation
                allCombinedValues = [allCombinedValues; stageEvents];
            end
            
            
            
            
            
        end
    end
    
    % Compute the overall mean of all combined values
    overallMean = mean(allCombinedValues);
end
