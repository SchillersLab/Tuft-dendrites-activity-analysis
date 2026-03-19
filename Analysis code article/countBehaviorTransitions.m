function transitions = countBehaviorTransitions(behaviorColumn)
    transitions = 0;
    prevBehavior = behaviorColumn(1);  % First behavior (initialize)
    for i = 2:length(behaviorColumn)
        currentBehavior = behaviorColumn(i);
        if currentBehavior ~= prevBehavior  % A transition occurred
            transitions = transitions + 1;
            prevBehavior = currentBehavior;  % Update the previous behavior
        end
    end
end
