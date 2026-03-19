function fractionPassed = ETL_SpecificCategory (allEventsTableSpecificCategory, matchedEvents)
    %% Parameters
    peakTol_check = 5; % tolerance in frames
    
    tblTuftsCat = allEventsTableSpecificCategory; % subset of tuft events
    tblApicals  = matchedEvents;                  % matched apical events
    
    numTotal = height(tblTuftsCat);
    numMatched = 0;
    
    for t = 1:numTotal
        pkTuft = tblTuftsCat.pks(t);
    
        % Check if any apical event matches within tolerance
        if ismember('Peak_Avg', tblApicals.Properties.VariableNames)
            peakVals = tblApicals.Peak_Avg;
        else
            peakVals = tblApicals.pks;
        end
        
        if any(abs(peakVals - pkTuft) <= peakTol_check)
            numMatched = numMatched + 1;
        end

    end
    
    fractionPassed = numMatched / numTotal;

end