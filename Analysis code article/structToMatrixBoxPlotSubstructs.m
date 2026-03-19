function boxplotMatrix = structToMatrixBoxPlotSubstructs(struct_x)
    % input 
    % takes a struct with 2 subfields
    % example: allAmpValuesPerMousePerDay.animalname.stage
    % and averages for each mouse the values found in each learning stage
    % in the end we get a matrix where each row is a mouse, each column
    % is a learning stage and each element is an average value 
    % used in: AmplitudesAcrossDays_AllExperimentsPerMouse.m
    
    % Get all mouse IDs (fields of the struct)
    mouseIDs = fieldnames(struct_x);
    numMice = numel(mouseIDs);
    
    % Get the learning stage names dynamically from the first mouse
    firstMouseName = mouseIDs{1};
    stageNames = fieldnames(struct_x.(firstMouseName)); 
    numStages = numel(stageNames); % Number of learning stages
    
    % Initialize matrix to store average values (rows: mice, cols: learning stages)
    boxplotMatrix = zeros(numMice, numStages);
    
    % Loop through each mouse
    for i = 1:numMice
        mouseName = mouseIDs{i}; % Get the mouse field name
        
        % Loop through each learning stage dynamically
        for j = 1:numStages
            stageName = stageNames{j}; % Get stage name (e.g., beginner, middle, expert)
            if isfield(struct_x.(mouseName), stageName)
                stageEvents = struct_x.(mouseName).(stageName); % Extract event amplitudes
                % Compute mean amplitude for this stage
                boxplotMatrix(i, j) = mean(stageEvents);
            else
                boxplotMatrix(i, j) = nan;
            end
            
           
        end
    end
end
