function AllEventsTableFromROIActivityComb

   % Prompt the user to select a folder
    mainFolder = uigetdir('Select the main folder');

    % Load the 'roiActivity_comb' MATLAB file from the selected folder
    load(fullfile(mainFolder, 'roiActivity_comb.mat'), 'allEventsTable');

    % Save the 'allEventsTable' as a separate MAT file in the same folder
    outputFilePath = fullfile(mainFolder, 'allEventsTable.mat');
    save(outputFilePath, 'allEventsTable');

    disp('File saved successfully.');


end