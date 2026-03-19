function [allfigures] = plotFiguresEventsAllMiceWithShade (allfigures, daysCount, allMiceEvents, miceLabels, daysLabels, currClusterBy, clusterIndex, outputpath)


    eventsLabels = ["eventsAmount" "eventsAmountNormalizedByTC" "eventsPercentage"];

    for figureIndex = 1:length(allfigures)

        set(0, 'CurrentFigure', allfigures(figureIndex));
        meanEvents.control = mean(allMiceEvents.control.(char(eventsLabels(figureIndex))), 'omitnan');    
        stdEvents.control = std(allMiceEvents.control.(char(eventsLabels(figureIndex))), 'omitnan');
        plot(meanEvents.control,'r')
        up_Events = meanEvents.control + stdEvents.control/sqrt(length(miceLabels.control));
        down_Events = meanEvents.control - stdEvents.control/sqrt(length(miceLabels.control));
        x2=[1:daysCount,fliplr(1:daysCount)];
        inbetween=[up_Events, fliplr(down_Events)];
        h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        meanEvents.CNO = mean(allMiceEvents.CNO.(char(eventsLabels(figureIndex))), 'omitnan');    
        stdEvents.CNO = std(allMiceEvents.CNO.(char(eventsLabels(figureIndex))), 'omitnan');
        plot(meanEvents.CNO,'b')
        up_Events = meanEvents.CNO + stdEvents.CNO/sqrt(length(miceLabels.CNO));
        down_Events = meanEvents.CNO - stdEvents.CNO/sqrt(length(miceLabels.CNO));
        x3=[1:daysCount,fliplr(1:daysCount)];
        inbetween=[up_Events, fliplr(down_Events)];
        fill(x3,inbetween,'b','facealpha',0.3,'EdgeColor', 'w');
        xticklabels(daysLabels);
        legend('control', 'control SEM', 'CNO', 'CNO SEM');
        titlePlot1 = "Clustering " + currClusterBy + " - cluster " + clusterIndex;
        titlePlot2 = eventsLabels(figureIndex);
        title({titlePlot1, titlePlot2}); % breaking title to multiple lines
        savetitle = sprintf('/AllMiceAvg_Clustering_%s_Cluster_%d_%s_acrossDays',  currClusterBy, clusterIndex, eventsLabels(figureIndex));
        mysave(allfigures(figureIndex), [outputpath, savetitle]);

    end






end