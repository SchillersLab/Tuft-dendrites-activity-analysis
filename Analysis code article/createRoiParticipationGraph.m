% Function to create a graph of ROI participation from events
function roiGraph = createRoiParticipationGraph(allEventsTable, swcData)
    % Initialize an empty graph
    roiGraph = graph();
    
    % For each event, identify which ROIs participated and create edges
    for j = 1:height(allEventsTable)
        event = allEventsTable(j, :);
        
        % Identify participating ROIs (where roisEvent is 1)
        participatingROIs = find(event.roisEvent{:} == 1);
        
        % Create edges between ROIs that participate in the same event
        for k = 1:length(participatingROIs)
            for l = k+1:length(participatingROIs)
                roiGraph = addedge(roiGraph, participatingROIs(k), participatingROIs(l));
            end
        end
    end
end