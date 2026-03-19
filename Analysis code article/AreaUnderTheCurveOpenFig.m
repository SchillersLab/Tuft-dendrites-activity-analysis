% Open the figure
fig_path = 'E:\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\CT92\23_05_12 HR ETL 2. ringer - lower left field (zoomed out)\Average Activities\TuftMeanActivity_MinusBaseline.fig';  % Replace 'your_figure.fig' with the path to your figure
openfig(fig_path);
framesPerTrial = 125;

% Get the folder path of the figure
fig_folder = fileparts(fig_path);

% Get the current axes from the figure
ax = gca;

% Get the x and y data of the curve
x_data = ax.Children.XData;
y_data = ax.Children.YData;

% Find the minimum value and its index within the first range (1:framesPerTrial/3)
[minBeforeTone, minIndex] = min(y_data(1:(framesPerTrial/12) * 4));

% Calculate the start index and end index
start_index = 1;
end_index = framesPerTrial;
if minIndex > 0 && minIndex <= ((framesPerTrial/12) * 4)
    end_index = minIndex;
end

% Trim the data to the specified range
x_roi = x_data(start_index:end_index);
y_roi = y_data(start_index:end_index);

% Calculate the absolute value of the area under the curve within the specified range
area = abs(trapz(x_roi, y_roi));

% Save the area in an Excel file in the same folder as the figure
filename = fullfile(fig_folder, 'area_result.xlsx');
sheet = 1;  % Specify the sheet number to write the data (default is 1)
xlswrite(filename, area, sheet);

disp(['Absolute value of the area under the curve (x = ' num2str(x_roi(1)) ':' num2str(x_roi(end)) '): ' num2str(area)]);
disp(['Area saved in file: ' filename]);