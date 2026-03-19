function count = BehavioralEventCountInArray(arr, startIdx)
    count = 0; startIdx = startIdx+1;
    for i = startIdx:length(arr) % Start from the given index
        if arr(i) == 1 && arr(i-1) == 0
            count = count + 1; % Increment count on transition from 0 to 1
        end
    end
end