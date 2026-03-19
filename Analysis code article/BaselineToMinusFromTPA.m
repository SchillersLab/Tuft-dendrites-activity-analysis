function baselinePerMouse = BaselineToMinusFromTPA (TPADirectories, folderPath,excelMatrix_hemi, ApicalsIndexes)
    
    animalsCount = size(TPADirectories, 1);
    % one column for tuft and one for apicals
    baselinePerMouse = nan(animalsCount, 2);
    % Number of baseline frames to use
    baselineFrames = 1:20;

    % the baseline is control-CNO in each, tuft and apicals, in the first 2
    % seconds

    for animalIndex = 1:animalsCount
        %% for tuft
        currTuftTPADirectory_control = char(TPADirectories(animalIndex, 1));
        currTuftTPADirectory_cno = char(TPADirectories(animalIndex, 3));
        currNeuronIndexes = [excelMatrix_hemi(animalIndex, 5):excelMatrix_hemi(animalIndex, 6)];
        % control
        load(fullfile(char(currTuftTPADirectory_control), 'TPADataMatrix.mat'));
        currTPATuftControl = dataMatrix(currNeuronIndexes, :, :);
        clear 'dataMatrix';
        % cno
        load(fullfile(char(currTuftTPADirectory_cno), 'TPADataMatrix.mat'));
        currTPATuftCNO = dataMatrix(currNeuronIndexes, :, :);
        clear 'dataMatrix';

        offset = mean(mean(currTPATuftControl(:,baselineFrames,:),[1 3],'omitnan'),'omitnan') ...
            - mean(mean(currTPATuftCNO(:,baselineFrames,:),[1 3],'omitnan'),'omitnan');

        baselinePerMouse(animalIndex, 1) = offset;


        %% for apicals
        currApicalsTPADirectory_control = char(TPADirectories(animalIndex, 2));
        currApicalsTPADirectory_cno = char(TPADirectories(animalIndex, 4));
        if ApicalsIndexes(animalIndex, 1)~=ApicalsIndexes(animalIndex, 2)
            currNeuronIndexes = [ApicalsIndexes(animalIndex, 1),ApicalsIndexes(animalIndex, 2)];
        else
            currNeuronIndexes = ApicalsIndexes(animalIndex, 1);
        end
        % control
        load(fullfile(char(currApicalsTPADirectory_control), 'TPADataMatrix.mat'));
        currTPAApicalsControl = dataMatrix(currNeuronIndexes, :, :);
        clear 'dataMatrix';
        % cno
        load(fullfile(char(currTuftTPADirectory_cno), 'TPADataMatrix.mat'));
        currTPAApicalsCNO = dataMatrix(currNeuronIndexes, :, :);
        clear 'dataMatrix';

        
        offset = mean(mean(currTPAApicalsControl(:,baselineFrames,:),[1 3],'omitnan'),'omitnan') ...
            - mean(mean(currTPAApicalsCNO(:,baselineFrames,:),[1 3],'omitnan'),'omitnan');
        
        baselinePerMouse(animalIndex, 2) = offset;

    end


end