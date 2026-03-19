% Prompt the user to select a multi-page TIF file
[tifFile, tifPath] = uigetfile('*.tif', 'Select the TIF file containing the image stack');
if isequal(tifFile, 0)
    error('No file selected.');
end
tifFilePath = fullfile(tifPath, tifFile);

% Read the multi-page TIF file into a 3D array
info = imfinfo(tifFilePath);
numSlices = numel(info);
imageHeight = info(1).Height;
imageWidth = info(1).Width;
imageStack = zeros(imageHeight, imageWidth, numSlices, 'like', imread(tifFilePath, 1));

for i = 1:numSlices
    imageStack(:, :, i) = imread(tifFilePath, i);
end

% Define the spacing between slices (in microns)
sliceSpacing = 200; % Adjust as necessary

% Create the figure
figure;
hold on;
axis equal;
colormap gray;
set(gca, 'Color', 'k'); % Set background color to black
view(3); % Set to a 3D view

% Loop through the slices and plot them
for i = 1:numSlices
    % Get the current slice and normalize it
    sliceImage = mat2gray(imageStack(:, :, i));
    
    % Determine the Z-coordinate for this slice
    zCoord = (i - 1) * sliceSpacing;
    
    % Create the surface plot for the slice
    surface('XData', [1, imageWidth; 1, imageWidth], ...
            'YData', [1, 1; imageHeight, imageHeight], ...
            'ZData', zCoord * ones(2), ...
            'CData', sliceImage, ...
            'FaceColor', 'texturemap', ...
            'EdgeColor', 'none');
end

% % Add labels and scale bar
% xlabel('X (pixels)');
% ylabel('Y (pixels)');
% zlabel('Depth (\mum)');
set(gca, 'ZDir', 'reverse'); % Reverse Z-axis for pia-to-depth direction
% text(-20, -20, 0, 'pia', 'Color', 'white', 'FontSize', 12); % Label for pia
% line([10, 10], [10, 10], [0, numSlices * sliceSpacing], 'Color', 'white', 'LineWidth', 2); % Scale bar
% text(20, 20, numSlices * sliceSpacing / 2, ...
%     sprintf('%d \\mum', numSlices * sliceSpacing), ...
%     'Color', 'white', 'FontSize', 10); % Scale bar label

% Adjust figure appearance
axis off;
hold off;
