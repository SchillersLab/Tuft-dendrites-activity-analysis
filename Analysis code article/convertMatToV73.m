function convertMatToV73()

    % Select MAT file
    [file, path] = uigetfile('*.mat', 'Select MAT file to convert');

    if isequal(file,0)
        disp('User cancelled.');
        return
    end

    inputFile = fullfile(path,file);

    % Load variables
    S = load(inputFile);

    % Create new file name
    [~,name,~] = fileparts(file);
    outputFile = fullfile(path,[name '_v73.mat']);

    % Get variable names
    vars = fieldnames(S);

    % Save explicitly as v7.3
    save(outputFile, vars{:}, '-v7.3')

    fprintf('Saved as v7.3 file:\n%s\n',outputFile);

end