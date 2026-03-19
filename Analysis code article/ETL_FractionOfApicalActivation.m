function FractionsOFActivations = ETL_FractionOfApicalActivation(allEventsTable, matchedEvents, FieldsBar)
    
    FractionsOFActivations = nan(1, length(FieldsBar));

    %  FieldsBar = ["Whole Tree" "High-High" "High-Low" "High 0" "Low-Low" "Low 0"];

    % Whole Tree
    indexes = find((allEventsTable.roiPrecantage == 1));
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(1) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);
   
    % High-High
    indexes = find(allEventsTable.roiPrecantageSide1 >= 0.5 & allEventsTable.roiPrecantageSide2 >= 0.5);
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(2) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);

    % High-Low
    indexes = find((allEventsTable.roiPrecantageSide1 >= 0.5 & allEventsTable.roiPrecantageSide2 <= 0.5)|(allEventsTable.roiPrecantageSide2 >= 0.5 & allEventsTable.roiPrecantageSide1 <= 0.5));
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(3) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);
    

    % High-0
    indexes = find((allEventsTable.roiPrecantageSide1 >= 0.5 & allEventsTable.roiPrecantageSide2 == 0)|(allEventsTable.roiPrecantageSide2 >= 0.5 & allEventsTable.roiPrecantageSide1 == 0));
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(4) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);

    % Low-Low
    indexes = find(allEventsTable.roiPrecantageSide1 < 0.5 & allEventsTable.roiPrecantageSide2 < 0.5);
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(5) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);

    % Low-0
    indexes = find((allEventsTable.roiPrecantageSide1 < 0.5 & allEventsTable.roiPrecantageSide2 == 0)|(allEventsTable.roiPrecantageSide2 < 0.5 & allEventsTable.roiPrecantageSide1 == 0));
    allEventsTableSpecificCategory = allEventsTable(indexes, :);
    FractionsOFActivations(6) = ETL_SpecificCategory(allEventsTableSpecificCategory, matchedEvents);


end