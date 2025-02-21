% This script can be used to read in efficiency maps. The rpm and torque
% ranges must be assigned manually.

clear close all clc;
addpath(genpath('C:\Users\lukas\Dateien\Desktop\Kennfelder E Maschinen\'))
% Load the image
image = imread(['PriusInverter.png']);

% Convert the image to L*a*b* color space for better color segmentation
labImage = rgb2lab(image);

% Extract the a* and b* channels (which contain the color information)
ab = double(labImage(:,:,2:3));
nrows = size(ab,1);
ncols = size(ab,2);
ab = reshape(ab,nrows*ncols,2);

% Perform k-means clustering to segment the image into regions based on color
nColors = 50; % Adjust the number of regions as needed
[clusterIdx, clusterCenter] = kmeans(ab, nColors, 'distance', 'sqEuclidean', 'Replicates', 3);

% Reshape the cluster indices to get the segmented image
pixelLabels = reshape(clusterIdx, nrows, ncols);

% Display the segmented image
figure;
imshow(label2rgb(pixelLabels));
title('Segmented Image');

% Initialize the cleaned segmented image
cleanSegmentedImage = zeros(size(pixelLabels));

% Remove small objects (noise) from each region
for k = 1:nColors
    regionMask = pixelLabels == k;
    cleanedRegion = bwareaopen(regionMask, 100); % Adjust the size threshold as needed
    cleanSegmentedImage(cleanedRegion) = k;
end

% Display the cleaned segmented image
figure;
imshow(label2rgb(cleanSegmentedImage));
title('Cleaned Segmented Image');

% Get the unique labels in the cleaned segmented image
uniqueLabels = unique(cleanSegmentedImage);
uniqueLabels(uniqueLabels == 0) = []; % Remove the background label

% Initialize an array to store efficiency values
efficiencyValues = zeros(1, max(uniqueLabels));

% Create a colormap for highlighting
cmap = lines(length(uniqueLabels));

% Loop to manually assign efficiency values
for idx = 1:length(uniqueLabels)
    label = uniqueLabels(idx);
    
    % Highlight the current region by overlaying a colored mask
    mask = cleanSegmentedImage == label;
    highlightImage = imoverlay(image, mask, cmap(idx, :), 0.8); % Adjust the alpha value for background transparency
    
    % Display the highlighted region
    figure;
    imshow(highlightImage);
    title(['Region ', num2str(label), ' - Assign Efficiency']);
    
    % Get user input for the efficiency value
    efficiencyValue = input(['Enter efficiency value for region ', num2str(label), ': ']);
    
    % Store the efficiency value
    efficiencyValues(label) = efficiencyValue;
    
    % Close the figure after input
    close;
end

% Create the efficiency map
efficiencyMap = zeros(size(cleanSegmentedImage));
for idx = 1:length(uniqueLabels)
    label = uniqueLabels(idx);
    efficiencyMap(cleanSegmentedImage == label) = efficiencyValues(label);
end

% Identify the pixels with 0 efficiency
[zeroRows, zeroCols] = find(efficiencyMap == 0);

% Identify the pixels with non-zero efficiency
[nonZeroRows, nonZeroCols] = find(efficiencyMap ~= 0);
nonZeroValues = efficiencyMap(efficiencyMap ~= 0);

% Interpolate the 0 efficiency values
interpolatedValues = griddata(nonZeroCols, nonZeroRows, nonZeroValues, zeroCols, zeroRows, 'natural');

% Assign the interpolated values to the efficiency map
for i = 1:length(zeroRows)
    efficiencyMap(zeroRows(i), zeroCols(i)) = interpolatedValues(i);
end

% Define RPM and Torque ranges
rpmRange = linspace(0, 12800, size(efficiencyMap, 2)); % X-axis corresponds to RPM
torqueRange = linspace(0, 200, size(efficiencyMap, 1)); % Y-axis corresponds to Torque

% Flip the efficiency map for contour plotting
flippedEfficiencyMap = flipud(efficiencyMap);

% Display the interpolated efficiency map with correct axes using contourf
figure;
contourf(rpmRange, torqueRange, flippedEfficiencyMap, [0.5 0.6 0.7 0.75 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99], 'ShowText', 'on');
colorbar;
title('Interpolated Efficiency Map');
xlabel('RPM');
ylabel('Torque (Nm)');

% Function to overlay mask on image with transparent background
function overlayedImage = imoverlay(image, mask, color, alpha)
    if nargin < 4
        alpha = 1; % Default alpha value if not provided
    end
    
    % Create an RGB image from the input image
    overlayedImage = im2double(image);
    
    % Create a transparent version of the image
    transparentImage = overlayedImage * (1 - alpha);
    
    % Find the indices of the mask
    idx = find(mask);
    
    % Apply the color to the mask region
    for i = 1:3
        channel = transparentImage(:,:,i);
        channel(idx) = color(i);
        overlayedImage(:,:,i) = channel;
    end
    
    % Blend the transparent image with the colored mask
    overlayedImage = transparentImage + overlayedImage * alpha;
end


