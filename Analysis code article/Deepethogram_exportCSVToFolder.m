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
fileList = dir(fullfile(mainFolder, '**', '*predictions*.csv'));

for i = 1:length(fileList)
    sourceFile = fullfile(fileList(i).folder, fileList(i).name);
    targetFile = fullfile(targetFolder, fileList(i).name);
    
    % Copy the CSV file
    copyfile(sourceFile, targetFile);
    
    % Read the copied CSV file
    data = readtable(targetFile ,'FileType', 'spreadsheet');
    
    % some projects have " before perch and after table because when the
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
