function plotFigureWithShadeBothGroups(averageActivityForAllMiceControl, miceCountControl, averageActivityForAllMiceCNO, miceCountCNO, imagingFrequency, titlePlot, savepath, savetitle)
    
        meanCNO = mean(averageActivityForAllMiceCNO, 'omitnan');
        meanControl = mean(averageActivityForAllMiceControl, 'omitnan');
        
        stdCNO = std(averageActivityForAllMiceCNO, 'omitnan');
        stdControl = std(averageActivityForAllMiceControl, 'omitnan');
        
               
        %figure
        f = figure;
        title(titlePlot);
        plot(meanCNO,'r')
%         xticks(1:360);
%         xticklabels(sessions);
        %title('successrate (%)')
        hold on
        plot(meanControl,'b')
        hold on
        
        % shaded area here is SEM that's why we divide std/n
        % awesome video on this: https://youtu.be/3UPYpOLeRJg
        up_CNO= meanCNO + stdCNO/sqrt(miceCountCNO);
        down_CNO= meanCNO - stdCNO/sqrt(miceCountCNO);
        x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_CNO, fliplr(down_CNO)];
        h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        %set(h,'LineStyle','none')
        
        up_Control= meanControl + stdControl/sqrt(miceCountControl);
        down_Control= meanControl - stdControl/sqrt(miceCountControl);
        x4=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_Control, fliplr(down_Control)];
        fill(x4,inbetween,'b','facealpha',0.3,'EdgeColor', 'w');
        xticks(0:30:360);
        xticklabels(0:12);
        legend('CNO group','Control group');
        xlim([0 imagingFrequency]);
        
        [convertStringsToChars(savepath), convertStringsToChars(savetitle)]
        mysave(f, [convertStringsToChars(savepath), convertStringsToChars(savetitle)]);

                      
end