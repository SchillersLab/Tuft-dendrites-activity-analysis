figure;
nexttile; hold on;
c1 = [74, 204, 167]/255; c2 = [64, 151, 255]/255; c3 = [36, 29, 169]/255;
histogram(amplitudesPerLearningStageAllMice.beginner, 'Normalization', 'probability', BinWidth=0.05, FaceColor=c1);
figure;
nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.beginner, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c1);
ylim([0 4]); xlim([0 3]);
title("Histogram of all mice - beginner");
xlabel("DF/F"); ylabel("Probability density");
nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.middle, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c2);
ylim([0 4]); xlim([0 3]);
title("Histogram of all mice - middle");
xlabel("DF/F"); ylabel("Probability density");
nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.expert, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c3);
ylim([0 4]); xlim([0 3]);
title("Histogram of all mice - expert");
xlabel("DF/F"); ylabel("Probability density");
meanAllEventsAllMiceAllStages

meanAllEventsAllMiceAllStages =

    0.3726

nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.beginner, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c1);
ylim([0 4]); xlim([meanAllEventsAllMiceAllStages 3]);
title("Histogram of all mice - beginner - large events");
xlabel("DF/F"); ylabel("Probability density");
ylim([0 1]);
nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.middle, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c2);
ylim([0 4]); xlim([meanAllEventsAllMiceAllStages 3]);
title("Histogram of all mice - middle - large events");
xlabel("DF/F"); ylabel("Probability density");
ylim([0 1]);
nexttile; hold on;
histogram(amplitudesPerLearningStageAllMice.expert, 'Normalization', 'PDF', BinWidth=0.05, FaceColor=c3);
ylim([0 4]); xlim([meanAllEventsAllMiceAllStages 3]);
title("Histogram of all mice - expert - large events");
xlabel("DF/F"); ylabel("Probability density");
ylim([0 1]);