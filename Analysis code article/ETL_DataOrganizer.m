clear; clc;

% === 1) Load metadata tables ===
tableSummaryResults = readtable( ...
    '\\192.114.20.109\d\Kurtam\experiments\Results\Sessions for Event analysis\ETL Sessions\ETL Sessions.xlsx', ...
    'Sheet', 'test' );

AnimalNames = tableSummaryResults.Properties.VariableNames;

% === 2) Base path setup (new layout) ===
% Final paths will be:
% F:\kurtam_secondary\Analysis\<AnimalName>\ETL\<date>\Dendrites\Analysis\N1\Structural_VS_Functional\06_2025\Run1
% F:\kurtam_secondary\Analysis\<AnimalName>\ETL\<date>\Apicals  \Analysis\Structural_VS_Functional\EventsDetection\25_08_08\SessionEventsPerROIs.mat
baseRootDir = 'F:\kurtam_secondary\Analysis';

subPathOptions = {
    fullfile('Structural_VS_Functional', '06_2025', 'Run1'), ...
    fullfile('Structural_VS_Functional', '02_2025', 'Run2_PD')
};

% Preferred Apicals session subfolder (will fall back to newest available)
preferredApicalsSubfolder = '25_08_08';
apicalsEventsRelPath = fullfile('Analysis','Structural_VS_Functional','EventsDetection');

% === 3) Main loop ===
AllEvents_ETL = struct();
missingLog = {}; % {AnimalName, NeuronName, MissingDate, Reason}

for iAnimal = 1:numel(AnimalNames)
    AnimalName  = AnimalNames{iAnimal};
    rawDates    = tableSummaryResults{:,AnimalName};
    sessionDates= rawDates(~ismissing(rawDates));

    % --- Enumerate neuron folders from a Dendrites date (first available) ---
    neuronFolders = {};
    for iDate = 1:numel(sessionDates)
        checkPath = fullfile(baseRootDir, AnimalName, 'ETL', sessionDates{iDate}, 'Dendrites', 'Analysis');
        if isfolder(checkPath)
            neuronFolders = dir(fullfile(checkPath, 'N*'));
            break;
        end
    end
    if isempty(neuronFolders)
        warning('No neuron folders found for %s', AnimalName);
        continue;
    end

    % === Loop over neurons ===
    for iNeuron = 1:numel(neuronFolders)
        NeuronName = neuronFolders(iNeuron).name;   % e.g., 'N1'
        neuronIdx  = sscanf(NeuronName, 'N%d');     % 1, 2, ...

        skipNeuron = false;

        % === First pass: check dendrites allEventsTable exists for all sessions ===
        for iDate = 1:numel(sessionDates)
            thisDate    = sessionDates{iDate};
            analysisDir = fullfile(baseRootDir, AnimalName, 'ETL', thisDate, 'Dendrites', 'Analysis');

            runPath = '';
            for p = 1:numel(subPathOptions)
                candidatePath = fullfile(analysisDir, NeuronName, subPathOptions{p});
                if isfolder(candidatePath)
                    runPath = candidatePath;
                    break;
                end
            end
            if isempty(runPath), continue; end  % no run path for that date ? not counted as missing

            if ~isfile(fullfile(runPath,'allEventsTable.mat'))
                missingLog(end+1,:) = {AnimalName, NeuronName, thisDate, 'Missing allEventsTable.mat (Dendrites)'};
                skipNeuron = true;
                break; % remove neuron entirely as per requirement
            end
        end
        if skipNeuron, continue; end

        % === Second pass: load dendrites and apicals per date ===
        for iDate = 1:numel(sessionDates)
            thisDate = sessionDates{iDate};
            safeDate = matlab.lang.makeValidName(['d' thisDate]);

            %% -------------------------
            %  DENDRITES
            %% -------------------------
            analysisDir = fullfile(baseRootDir, AnimalName, 'ETL', thisDate, 'Dendrites', 'Analysis');

            runPath = '';
            for p = 1:numel(subPathOptions)
                candidatePath = fullfile(analysisDir, NeuronName, subPathOptions{p});
                if isfolder(candidatePath)
                    runPath = candidatePath;
                    break;
                end
            end

            if ~isempty(runPath)
                try
                    evt = load(fullfile(runPath, 'allEventsTable.mat'));
                    allEventsTable = evt.allEventsTable;
                    N = height(allEventsTable);

                    % 1) Shortest-path Mantel matrix
                    corrData = load(fullfile(runPath, 'mantelPerEventTest_ShortestPath.mat'));
                    allEventsTable.ShortestPathMantelMatrix = cell(N,1);
                    for k = 1:N
                        allEventsTable.ShortestPathMantelMatrix{k} = ...
                            squeeze(corrData.curEventPearson(k,:,:));
                    end

                    % 2) Amplitude per ROI (optional)
                    ampFile = fullfile(runPath, 'eventsAmplitudePerROITable.mat');
                    if isfile(ampFile)
                        ampData = load(ampFile);
                        allEventsTable.AmplitudePerROI = mat2cell( ...
                            ampData.eventsAmplitudePerROITable, ...
                            ones(N,1), ...
                            size(ampData.eventsAmplitudePerROITable,2) ...
                        );
                    else
                        warning('Missing amplitude file for %s %s %s', AnimalName, thisDate, NeuronName);
                        allEventsTable.AmplitudePerROI = repmat({[]}, N, 1);
                    end

                    % 3) ROI names
                    rawData = load(fullfile(runPath, 'roiActivityRawData.mat'));
                    roiNames = rawData.roiActivityNames;
                    allEventsTable.roiNames = repmat({roiNames}, N, 1);

                    % 4) Structural distances
                    graphData = load(fullfile(runPath, 'GraphAsMatrix.mat'));
                    sessionROIs = roiNames;
                    pointLabels = cellstr(graphData.points_name);
                    [tf, loc] = ismember(sessionROIs, pointLabels);
                    if any(~tf)
                        warning('%d/%d ROI names not found in graph for %s %s %s.', ...
                            sum(~tf), numel(sessionROIs), AnimalName, thisDate, NeuronName);
                    end
                    roiIdx = loc(tf);
                    roiDistanceMatrix = graphData.matrixForSP(roiIdx, roiIdx);
                    roiDistanceMatrix = roiDistanceMatrix + roiDistanceMatrix';

                    % 5) Pearson correlation distances (optional)
                    pearsonFile = fullfile(runPath,'All','savedPearsonCorrelation.mat');
                    if isfile(pearsonFile)
                        tmp = load(pearsonFile, 'roiActivityDistanceMatrixByH');
                        roiActivityDistanceMatrixByH = tmp.roiActivityDistanceMatrixByH;
                    else
                        warning('Missing Pearson correlation matrix for %s %s %s', AnimalName, thisDate, NeuronName);
                        roiActivityDistanceMatrixByH = [];
                    end

                    % Store Dendrites under date
                    AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Dendrites.allEventsTable = allEventsTable;
                    AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Dendrites.roiDistanceMatrix = roiDistanceMatrix;
                    AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Dendrites.roiActivityDistanceMatrixByH = roiActivityDistanceMatrixByH;

                catch ME
                    warning('Error processing dendrites for %s %s %s: %s', ...
                        AnimalName, thisDate, NeuronName, ME.message);
                end
            end

            %% -------------------------
            %  APICALS
            %% -------------------------
            eventsDetRoot = fullfile(baseRootDir, AnimalName, 'ETL', thisDate, 'Apicals', apicalsEventsRelPath);

            apicalFile = '';
            % Try preferred subfolder first
            preferredPath = fullfile(eventsDetRoot, preferredApicalsSubfolder, 'SessionEventsPerROIs.mat');
            if isfile(preferredPath)
                apicalFile = preferredPath;
            else
                % Otherwise, search immediate subfolders for SessionEventsPerROIs.mat and pick the newest
                if isfolder(eventsDetRoot)
                    d = dir(eventsDetRoot);
                    d = d([d.isdir]);
                    d = d(~ismember({d.name},{'.','..'}));
                    candidates = struct('folder',{},'datenum',{});
                    for ii = 1:numel(d)
                        f = fullfile(d(ii).folder, d(ii).name, 'SessionEventsPerROIs.mat');
                        if isfile(f)
                            s = dir(f);
                            candidates(end+1).folder  = d(ii).name; %#ok<AGROW>
                            candidates(end).datenum   = s.datenum;   %#ok<AGROW>
                        end
                    end
                    if ~isempty(candidates)
                        [~, idxNewest] = max([candidates.datenum]);
                        apicalFile = fullfile(eventsDetRoot, candidates(idxNewest).folder, 'SessionEventsPerROIs.mat');
                    end
                end
            end

            if ~isempty(apicalFile) && isfile(apicalFile)
                try
                    apicalData = load(apicalFile, 'eventsTables');
                    if neuronIdx >= 1 && neuronIdx <= numel(apicalData.eventsTables)
                        apicalTable = apicalData.eventsTables{neuronIdx};
                        if ~isempty(apicalTable)
                            AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Apicals.allEventsTable = apicalTable;
                        else
                            % Explicitly mark as "no events" with empty struct
                            AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Apicals = struct();
                        end
                    else
                        warning('Neuron index %d exceeds Apicals eventsTables size for %s %s', neuronIdx, AnimalName, thisDate);
                        AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Apicals = struct();
                    end
                catch ME
                    warning('Error loading Apicals for %s %s %s: %s', ...
                        AnimalName, thisDate, NeuronName, ME.message);
                    AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Apicals = struct();
                end
            else
                warning('Missing Apicals SessionEventsPerROIs.mat for %s %s', AnimalName, thisDate);
                AllEvents_ETL.(AnimalName).(NeuronName).(safeDate).Apicals = struct();
            end
        end
    end
end

% === 4) Save results ===
save('AllEvents_ETL.mat','AllEvents_ETL','-v7.3');

% === 5) Save missing neuron log ===
if ~isempty(missingLog)
    missingTable = cell2table(missingLog, ...
        'VariableNames',{'AnimalName','NeuronName','MissingDate','Reason'});
    writetable(missingTable,'MissingNeurons.csv');
end
