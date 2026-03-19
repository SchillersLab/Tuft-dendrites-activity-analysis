function combineFigures
    
   
    % Get handles to the two figures
fig1 = figure(1);
fig2 = figure(2);

% Get the current axis of the first figure
ax1 = get(fig1, 'CurrentAxes');

% Switch to the second figure and get its current axis
figure(fig2);
ax2 = get(gcf, 'CurrentAxes');

% Switch back to the first figure and activate its axis
figure(fig1);
axes(ax1);

% Plot the first data set
x1 = 0:0.1:pi;
y1 = sin(x1);
plot(x1, y1, 'r');

% Activate the axis of the second figure and plot the second data set
figure(fig2);
axes(ax2);
x2 = 0:0.1:pi;
y2 = cos(x2);
plot(x2, y2, 'b');

% Switch back to the first figure and add a legend
figure(fig1);
legend('sin(x)', 'cos(x)');


        

end