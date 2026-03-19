function cellarray = PutArrayIntoCellMatrix(array_x, strtindx, currArray)
    % this function will take a cell element and update it to add elements
    % to the double array inside of it
    % used in the matlab main function
    % Deepethogram_BehavioralAnalysis_CompareAnimals.m
    currCount = BehavioralEventCountInArray(array_x, strtindx);
    % Append the new count
    if isempty(currArray)
        % If currentArray is empty, initialize it with currCount
        currArray = currCount;
    else
        % Otherwise, append currCount to the existing array
        currArray = [currArray, currCount];
    end
    cellarray = currArray;
end