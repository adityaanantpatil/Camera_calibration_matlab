🛠 System Requirements & Setup
Project Environment: MATLAB R2025b
This document outlines the necessary software, toolboxes, and installation steps required to run the camera calibration scripts and view the results provided in this repository.


💻 Software Prerequisites
To ensure compatibility with the .mat files and the calibration app features used in this project, the following software is required:
SoftwareVersionPurposeMATLABR2025b (or newer)Core computation engineComputer Vision ToolboxLatestCamera Calibrator App & Intrinsics functionsImage Processing ToolboxLatestImage handling and preprocessing


⚙️ Installation Instructions
1. Install MATLAB R2025b
If you don't have it installed, download the installer from the MathWorks Portal.
2. Adding the Required Toolboxes
You can add the necessary toolboxes during the initial installation or after the fact:

Open MATLAB
On the Home tab, in the Environment section, click Add-Ons > Get Add-Ons
Search for "Computer Vision Toolbox"
Click Install


Note: This will automatically prompt you to install the Image Processing Toolbox if it is not already present.

3. Verification
After installation, verify your environment by typing the following in the MATLAB Command Window:
matlab% Check installed products
v = ver;
if any(strcmp({v.Name}, 'Computer Vision Toolbox'))
    fprintf('✅ Computer Vision Toolbox is ready!\n');
else
    fprintf('❌ Computer Vision Toolbox NOT found.\n');
end
📦 Hardware Requirements (Optional)
If you intend to run a new calibration using the steps in the README.md, we recommend:

Printer: For the Calib.io chessboard pattern
Flat Surface: A piece of glass or a rigid foam board to mount the pattern (any curvature in the pattern will ruin the calibration accuracy)


Camera: The specific sensor/lens combination you wish to characterize

📥 Git Large File Storage (LFS)
Because this repository contains a video and high-resolution images, you must have Git LFS installed to pull the full data files rather than just the pointers.
To install Git LFS on your machine:
bash# For macOS (using Homebrew)
brew install git-lfs

# For Windows
# Download from git-lfs.github.com and run the installer

# Once installed, run this in your local repo:
git lfs install
git lfs pull

[!TIP]
Why MATLAB R2025b?
The 2025b release includes updated algorithms for checkerboard detection and improved visualization for reprojection errors that may not be fully backward-compatible with older versions (like 2020a).
