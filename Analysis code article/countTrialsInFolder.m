function trialsCount = countTrialsInFolder(currentFolder)

    % currentFolder_main will have the main analysis folder
    % (and not the runner itself) so we can get the trials
    % number
    keyword = 'Analysis';
    % because the main folder is called Analysis in the 2ph experiments and then for 
    % each experiment there is another "Analysis" folder inside
    occurrences = strfind(currentFolder, keyword);
    if numel(occurrences) >= 2
        secondOccurrence = occurrences(2);
        currentFolder_main = currentFolder(1:secondOccurrence - 1);
        currentFolder_main(end) = [];

    else
        currentFolder_main = currentFolder;
    end


    files = dir(fullfile(currentFolder_main, '*.*')); % Get all files in the directory
    keywords = {'TPA', 'Ch1'}; % Keywords to search for
    
    trialsCount = 0;
    for i = 1:numel(files)
        fileContainsKeywords = true;
        for j = 1:numel(keywords)
            if ~contains(files(i).name, keywords{j})
                fileContainsKeywords = false;
                break;
            end
        end
        if fileContainsKeywords
            trialsCount = trialsCount + 1;
        end
    end
end