function [trialsCountForExp, expDirectoriesAllString] = CountTrialsInEachExperiment (globalParameters)

% input = experiments dates
% output = how many trials in each experiment
    for i = 1:length(globalParameters.experimentsDates)
        % we get the directories of all experiments
        expDirectoriesAll(i) = fullfile(globalParameters.mainFolder, globalParameters.animalName, ...
            '\', globalParameters.experimentsDates(i));
        expDirectoriesAllString(i) = strcat(expDirectoriesAll(i));
        getListForExp = dir(expDirectoriesAllString(i));
        % to count trials, we get all files in folder and count how many
        % contain "TPA"
        trialsCountForExp(i) = sum(contains(string({getListForExp.name}), "TPA"));
    end

end
