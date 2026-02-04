% Full Camera Calibration & Export Script for AacroracerZ
% Date: 04-Feb-2026 | Target: MATLAB R2025b

%% 1. Define Images to Process
imageFileNames = {'C:\Users\Admin\Documents\MATLAB\Image1.png',...
    'C:\Users\Admin\Documents\MATLAB\Image2.png',...
    'C:\Users\Admin\Documents\MATLAB\Image3.png',...
    'C:\Users\Admin\Documents\MATLAB\Image4.png',...
    'C:\Users\Admin\Documents\MATLAB\Image5.png',...
    'C:\Users\Admin\Documents\MATLAB\Image6.png',...
    'C:\Users\Admin\Documents\MATLAB\Image7.png',...
    'C:\Users\Admin\Documents\MATLAB\Image8.png',...
    'C:\Users\Admin\Documents\MATLAB\Image9.png',...
    'C:\Users\Admin\Documents\MATLAB\Image10.png',...
    'C:\Users\Admin\Documents\MATLAB\Image11.png',...
    'C:\Users\Admin\Documents\MATLAB\Image12.png',...
    'C:\Users\Admin\Documents\MATLAB\Image13.png',...
    'C:\Users\Admin\Documents\MATLAB\Image14.png',...
    'C:\Users\Admin\Documents\MATLAB\Image15.png',...
    'C:\Users\Admin\Documents\MATLAB\Image16.png',...
    'C:\Users\Admin\Documents\MATLAB\Image17.png',...
    'C:\Users\Admin\Documents\MATLAB\Image18.png',...
    'C:\Users\Admin\Documents\MATLAB\Image19.png',...
    'C:\Users\Admin\Documents\MATLAB\Image20.png',...
    };

%% 2. Detect Calibration Pattern
detector = vision.calibration.monocular.CheckerboardDetector();
minCornerMetric = 0.150000;
[imagePoints, imagesUsed] = detectPatternPoints(detector, imageFileNames, 'MinCornerMetric', minCornerMetric);
imageFileNames = imageFileNames(imagesUsed);

% Read first image for metadata
originalImage = imread(imageFileNames{1});
[mrows, ncols, ~] = size(originalImage);

% Define 3D World Points (30mm square size)
squareSize = 30.000000; 
worldPoints = generateWorldPoints(detector, 'SquareSize', squareSize);

%% 3. Calibrate the Camera
[cameraParams, imagesUsed, estimationErrors] = estimateCameraParameters(imagePoints, worldPoints, ...
    'EstimateSkew', false, 'EstimateTangentialDistortion', false, ...
    'NumRadialDistortionCoefficients', 2, 'WorldUnits', 'millimeters', ...
    'InitialIntrinsicMatrix', [], 'InitialRadialDistortion', [], ...
    'ImageSize', [mrows, ncols]);

%% 4. Setup Export Directory
desktopPath = fullfile(char(java.lang.System.getProperty('user.home')), 'Desktop', 'AacroracerZ_Calibration');
if ~exist(desktopPath, 'dir')
    mkdir(desktopPath);
end

%% 5. Extract Data (R2025b rigidtform3d Support)
% Extract Intrinsics and transpose to Row-Major (Standard K)
K_matlab = cameraParams.Intrinsics.IntrinsicMatrix;
K_standard = K_matlab'; 

% Radial Distortion [k1, k2, p1, p2, k3]
D_coeffs = [cameraParams.Intrinsics.RadialDistortion, 0, 0, 0];

% Extract Extrinsics (Loop through rigidtform3d array)
numUsed = length(cameraParams.PatternExtrinsics);
rotMatrices = zeros(3, 3, numUsed);
transVectors = zeros(numUsed, 3);

for i = 1:numUsed
    tform = cameraParams.PatternExtrinsics(i);
    rotMatrices(:,:,i) = tform.R;
    transVectors(i,:) = tform.Translation;
end

% Save binary data for MATLAB/Unity
save(fullfile(desktopPath, 'calibration_data.mat'), ...
    'K_standard', 'D_coeffs', 'rotMatrices', 'transVectors', 'cameraParams');

%% 6. Generate Validated YAML (ROS2/OpenCV Format)
yamlFileName = fullfile(desktopPath, 'camera_info.yaml');
fid = fopen(yamlFileName, 'w');

fprintf(fid, 'image_width: %d\n', ncols);
fprintf(fid, 'image_height: %d\n', mrows);
fprintf(fid, 'camera_name: "baja_camera"\n');

% Camera Matrix (Row-Major: fx, 0, cx, 0, fy, cy, 0, 0, 1)
fprintf(fid, 'camera_matrix:\n  rows: 3\n  cols: 3\n  data: [%.10f, %.10f, %.10f, %.10f, %.10f, %.10f, %.10f, %.10f, %.10f]\n', ...
    K_standard(1,1), K_standard(1,2), K_standard(1,3), ...
    K_standard(2,1), K_standard(2,2), K_standard(2,3), ...
    K_standard(3,1), K_standard(3,2), K_standard(3,3));

fprintf(fid, 'distortion_model: "plumb_bob"\n');
fprintf(fid, 'distortion_coefficients:\n  rows: 1\n  cols: 5\n  data: [%.10f, %.10f, %.10f, %.10f, %.10f]\n', D_coeffs);

% Rectification Matrix (Identity)
fprintf(fid, 'rectification_matrix:\n  rows: 3\n  cols: 3\n  data: [1, 0, 0, 0, 1, 0, 0, 0, 1]\n');

% Projection Matrix [K | 0]
fprintf(fid, 'projection_matrix:\n  rows: 3\n  cols: 4\n  data: [%.10f, %.10f, %.10f, 0, %.10f, %.10f, %.10f, 0, %.10f, %.10f, %.10f, 0]\n', ...
    K_standard(1,1), K_standard(1,2), K_standard(1,3), ...
    K_standard(2,1), K_standard(2,2), K_standard(2,3), ...
    K_standard(3,1), K_standard(3,2), K_standard(3,3));

fclose(fid);

%% 7. Export Visuals
% Save Sample Rectified Image
undistorted = undistortImage(originalImage, cameraParams);
imwrite(undistorted, fullfile(desktopPath, 'rectified_sample.png'));

% Save Plot Images
h1 = figure('Visible', 'off'); showReprojectionErrors(cameraParams);
saveas(h1, fullfile(desktopPath, 'reprojection_errors.png'));

h2 = figure('Visible', 'off'); showExtrinsics(cameraParams, 'CameraCentric');
saveas(h2, fullfile(desktopPath, 'extrinsics_3d.png'));

fprintf('--- Export Complete ---\n');
fprintf('Location: %s\n', desktopPath);
fprintf('Mean Reprojection Error: %.4f pixels\n', cameraParams.MeanReprojectionError);