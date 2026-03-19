% Select the main folder
mainFolder = uigetdir('Select the main folder');

if mainFolder == 0
    error('No folder selected. Aborting.');
end

% Create the target folder for copied CSV files
targetFolder = fullfile(mainFolder, 'all trials predictions');
if ~exist(targetFolder, 'dir')
    mkdir(targetFolder);
end

% Search for CSV files in subfolders and copy them
fileListPredictions = dir(fullfile(mainFolder, '**', '*predictions.csv'));
fileListLabels = dir(fullfile(mainFolder, '**', '*labels.csv'));

% get which trials have manually labeled values
labeled_array = zeros(1, length(fileListPredictions));
namesArray = cell(numel(fileListLabels), 1); % Preallocate cell array
for i = 1:numel(fileListLabels)
    namesArray{i} = fileListLabels(i).name;
    numbers(i) = sscanf(namesArray{i}, 'trial%d_labels.csv');
end
labeled_array(numbers) = 1;
count_labeled = 1;
count_prediction = 1;

for i = 1:length(fileListPredictions)
    
    folderName = fileListPredictions(i).folder;
    if labeled_array(i) == 1 %if it already has a manually labeled excel, use it
        sourceFile = fullfile(fileListLabels(count_labeled).folder, fileListLabels(count_labeled).name);
        targetFile = fullfile(targetFolder, fileListLabels(count_labeled).name);
        count_labeled = count_labeled + 1;

    else
        sourceFile = fullfile(fileListPredictions(i).folder, fileListPredictions(i).name);
        targetFile = fullfile(targetFolder, fileListPredictions(i).name);
        
    end   
    
    % Copy the CSV file
    copyfile(sourceFile, targetFile);
    
    % Read the copied CSV file
    data = readtable(targetFile ,'FileType', 'spreadsheet');
    
    % Some projects have " before perch and after table because when the
    % project was created they were added to the behavioral motifs by
    % mistake so this is meant to remove them
    if ismember('x_Perch', data.Properties.VariableNames)
       data.Properties.VariableNames{'x_Perch'} = 'Perch';
    end
    if ismember('Table_', data.Properties.VariableNames)
       data.Properties.VariableNames{'Table_'} = 'Table';
    end
            
    % Write the modified data back to the CSV file
    writetable(data, targetFile);
end

disp('CSV files copied and modified successfully.');
