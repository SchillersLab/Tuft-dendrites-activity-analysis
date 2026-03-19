function roiActivity_comb_new_Save
    excelPath = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT51\Analysis Summary\N1\2023-02-02\Run5-reclustering\roisActivitySave.xlsx';
    outputPath = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT51\Analysis Summary\N1\2023-02-02\Run5-reclustering\roiActivityCombNewSave';
        [~, ~, data] = xlsread(excelPath);

    % Iterate over each row in the Excel file
    for i = 1:size(data, 1)
        directory = data{i, 1};
        dataValue = data{i, 2};
        
        % Get the parent directory
        parentDir = fileparts(directory);
        
        % Construct the EventsDetection folder path
        eventsDir = fullfile(parentDir, 'EventsDetection');
        
        % Construct the source file path
        sourceFile = fullfile(eventsDir, 'roiActivity_comb_new.mat');
        
        % Modify the date format
        dataValue = strrep(dataValue, '/', '-');
        
        % Add the data value to the source file name
        [~, fileName, fileExt] = fileparts(sourceFile);
        destinationFile = fullfile(outputPath, [fileName, '_', dataValue, fileExt]);
        
        % Copy the source file to the output path
        copyfile(sourceFile, destinationFile);
        
        % Delete the original roiActivity_comb_new.mat file
        delete(sourceFile);
    end
end
