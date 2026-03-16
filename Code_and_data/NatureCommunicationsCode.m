function NatureCommunicationsCode
    
    beginnerColor = [74, 204, 167]/255;
    middleColor = [64, 151, 255]/255;
    expertColor = [36, 29, 169]/255;

    % loading all events table for each stage
    % events were calculated using MLSpike
    % ref: Otor et al., Science 2022
    Beginner_allEventsTable = load('Beginner_allEventsTable.mat');
    Beginner_allEventsTable = Beginner_allEventsTable.allEventsTable;  
    Middle_allEventsTable = load('Middle_allEventsTable.mat');
    Middle_allEventsTable = Middle_allEventsTable.allEventsTable;
    Expert_allEventsTable = load('Expert_allEventsTable.mat');
    Expert_allEventsTable = Expert_allEventsTable.allEventsTable;
   
    % correcting for baseline bias in imaging
    Beginner_roiActivityRawData = load('Beginner_roiActivityRawData.mat');
    Beginner_roiActivityRawData = Beginner_roiActivityRawData.roiActivity;
    Beginner_baselineToMinus = CalculateBaselineFromRunner(Beginner_roiActivityRawData);
    Middle_roiActivityRawData = load('Middle_roiActivityRawData.mat');
    Middle_roiActivityRawData = Middle_roiActivityRawData.roiActivity;
    Middle_baselineToMinus = CalculateBaselineFromRunner(Middle_roiActivityRawData);
    Expert_roiActivityRawData = load('Expert_roiActivityRawData.mat');
    Expert_roiActivityRawData = Expert_roiActivityRawData.roiActivity;
    Expert_baselineToMinus = CalculateBaselineFromRunner(Expert_roiActivityRawData);


    % getting events amplitudes for each stage
    Beginner_Amplitudes = Beginner_allEventsTable.H - Beginner_baselineToMinus;
    Middle_Amplitudes = Middle_allEventsTable.H - Middle_baselineToMinus;
    Expert_Amplitudes = Expert_allEventsTable.H - Expert_baselineToMinus;

    figure('units','normalized','outerposition',[0 0 1 1]);
    % beginner data
    nexttile; hold on;
    histogram(Beginner_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=beginnerColor);
    title("Beginner amplitudes");
    xlabel('DF/F');
    ylabel('Probability density');
    xlim([0 2.5]); ylim([0 6]);
    % middle data
    nexttile; hold on;
    histogram(Middle_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=middleColor);
    title("Intermediate amplitudes");
    xlabel('DF/F');
    ylabel('Probability density');
    xlim([0 2.5]); ylim([0 6]);
    % expert data
    nexttile; hold on;
    histogram(Expert_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=expertColor);
    title("Expert amplitudes");
    xlabel('DF/F');
    ylabel('Probability density');
    xlim([0 2.5]); ylim([0 6]);
    % overlay beginner vs. middle
    nexttile; hold on;
    histogram(Middle_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=middleColor);
    histogram(Beginner_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=beginnerColor);
    title("Beginner vs. intermediate amplitudes");
    xlabel('DF/F');
    ylabel('Probability density');
    legend(["Beginner", "Intermediate"]);
    xlim([0 2.5]); ylim([0 6]);
    % overlay middle vs. expert
    nexttile; hold on;
    histogram(Expert_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=expertColor);
    histogram(Beginner_Amplitudes, Normalization='PDF', BinWidth=0.05, FaceColor=beginnerColor);
    title("Beginner vs. expert amplitudes");
    xlabel('DF/F');
    ylabel('Probability density');
    legend(["Beginner", "Expert"]);
    xlim([0 2.5]); ylim([0 6]);
    % plot mean activity
    nexttile; hold on;
    beginner_mean = mean(Beginner_Amplitudes);
    middle_mean = mean(Middle_Amplitudes);
    expert_mean = mean(Expert_Amplitudes);   
    means = [beginner_mean, middle_mean, expert_mean];
    b = bar(means);
    b.FaceColor = 'flat';
    b.CData(1,:) = beginnerColor;
    b.CData(2,:) = middleColor;
    b.CData(3,:) = expertColor;
    set(gca, 'XTickLabel', {'Beginner','Intermediate','Expert'});
    xticks([1:3]);
    title('Average activity of all calcium events');
    xlabel('Learning stage');
    ylabel('Average activity');

end