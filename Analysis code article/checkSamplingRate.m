% Set the main folder directory
mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis';


% Initialize an array to store the directories
directoriesArray = {};

% Get the list of subfolders in the main folder
subfolders = dir(mainFolder);
subfolders = subfolders([subfolders.isdir]); % Keep only directories
subfolders = subfolders(~ismember({subfolders.name}, {'.', '..'})); % Exclude '.' and '..' directories

% Loop through the subfolders
for i = 1:numel(subfolders)
    currentFolder = fullfile(mainFolder, subfolders(i).name);
    
    % Check if the current subfolder is "Run1"
    if strcmp(subfolders(i).name, 'Run1')
        runParamsFile = fullfile(currentFolder, 'runParameters.mat');
        
        % Load the runParameters.mat file
        if exist(runParamsFile, 'file')
            runParams = load(runParamsFile);
            
            % Check if ImageSamplingRate equals 10
            if isfield(runParams.globalParameters, 'ImageSamplingRate') && runParams.globalParameters.ImageSamplingRate == 10
                % Add the directory to the array
                directoriesArray{end+1} = currentFolder;
            end
        end
    else
        % Loop to reach the sub-sub-sub-sub-sub-sub-folder
        for j = 1:6
            subsubfolders = dir(currentFolder);
            subsubfolders = subsubfolders([subsubfolders.isdir]); % Keep only directories
            subsubfolders = subsubfolders(~ismember({subsubfolders.name}, {'.', '..'})); % Exclude '.' and '..' directories
            
            % Check if there are sub-sub-sub-sub-sub-sub-folders available
            if ~isempty(subsubfolders)
                currentFolder = fullfile(currentFolder, subsubfolders(1).name);
            else
                break; % Break the loop if there are no more sub-sub-sub-sub-sub-sub-folders
            end
        end
        
        % Check if the current sub-sub-sub-sub-sub-sub-folder is "Run1"
        if strcmp(subsubfolders(1).name, 'Run1')
            runParamsFile = fullfile(currentFolder, 'runParameters.mat');
            
            % Load the runParameters.mat file
            if exist(runParamsFile, 'file')
                runParams = load(runParamsFile);
                
                % Check if ImageSamplingRate equals 10
                if isfield(runParams.globalParameters, 'ImageSamplingRate') && runParams.globalParameters.ImageSamplingRate == 10
                    % Add the directory to the array
                    directoriesArray{end+1} = currentFolder;
                end
            end
        end
    end
end

% Display the directories with ImageSamplingRate = 10
disp(directoriesArray);
