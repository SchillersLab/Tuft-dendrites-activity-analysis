function plotFigureWithShade(averageActivityForAllMice, miceCount, imagingFrequency)
    
        meanAvg = mean(averageActivityForAllMice);    
        stdAvg = std(averageActivityForAllMice);

        %figure
        f = figure; hold on;
        plot(1:360,meanAvg,'b')
%         xticks(1:360);
        %title('successrate (%)')
       
        
        % shaded area here is SEM that's why we divide std/n
        % awesome video on this: https://youtu.be/3UPYpOLeRJg
        up_Avg= meanAvg + stdAvg/sqrt(miceCount);
        down_Avg= meanAvg - stdAvg/sqrt(miceCount);
        x2=[1:360,fliplr(1:360)];
        inbetween=[up_Avg, fliplr(down_Avg)];
        h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        %set(h,'LineStyle','none')
        
    
end