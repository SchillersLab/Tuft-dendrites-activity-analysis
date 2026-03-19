function eventsTable = deepethogram_RemoveMultipleOnes(eventsTable)

% if perch == 1 and any other field is also 1, make perch = 0
eventsTable.Perch(eventsTable.Perch == 1 & any(eventsTable{:, ~strcmpi('Perch', eventsTable.Properties.VariableNames)} == 1, 2)) = 0;

% same but for table
eventsTable.Table(eventsTable.Table == 1 & any(eventsTable{:, ~strcmpi('Table', eventsTable.Properties.VariableNames)} == 1, 2)) = 0;

end
