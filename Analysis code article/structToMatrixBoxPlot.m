function boxplotMatrix = structToMatrixBoxPlot (struct_x)

    % this function takes a struct with variable lengths of arrays inside each
    % field and creates a matrix where each col is a field, and if the lengths
    % are not similar between the fields then it adds nan
   
    fieldNames = fieldnames(struct_x);
    % Determine the maximum length of the arrays
    maxLength = 0;
    for i = 1:numel(fieldNames)
        fieldLength = length(struct_x.(fieldNames{i}));
        if fieldLength > maxLength
            maxLength = fieldLength;
        end
    end
    
    boxplotMatrix = NaN(maxLength, numel(fieldNames));
    
    % Fill the matrix with the data from the struct
    for i = 1:numel(fieldNames)
        currentField = struct_x.(fieldNames{i});
        boxplotMatrix(1:length(currentField), i) = currentField;
    end
  
end