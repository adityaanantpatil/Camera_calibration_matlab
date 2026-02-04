📸 Camera Calibration Showcase (MATLAB R2025b)
This project demonstrates the process of calculating precise camera intrinsics and extrinsics using MATLAB. Accurate calibration is the foundation for tasks like 3D reconstruction, undistorting images, and object tracking.
🛠 Project Components

Calibration Pattern: Checkerboard generated via Calib.io
Source Media: High-resolution images and demonstration video (stored via Git LFS)
Software: Developed and tested on MATLAB R2025b
Output: cameraParams.mat containing the focal length, principal point, and radial distortion coefficients

📖 The Calibration Workflow
Follow these steps to replicate the results or perform your own calibration.
1️⃣ Pattern Generation
Before capturing data, you need a flat, high-contrast pattern.

Visit: Calib.io Checkerboard Generator
Specifications: Ensure the squares are perfectly square. Measure the physical size of one square (in mm) after printing.

2️⃣ Data Acquisition
Proper image capture is critical for a low reprojection error.

Quantity: Capture between 10 to 20 images
Angles: Tilt the board along the X, Y, and Z axes
Coverage: Ensure the checkerboard appears in the corners and edges of the frame to map lens distortion accurately

3️⃣ Processing in MATLAB R2025b

Launch the App: Type cameraCalibrator in the MATLAB Command Window or find it in the Apps tab
Import: Click "Add Images" and select the files from the /images folder in this repo
Define Geometry: Enter the square size (e.g., 25 mm) when prompted
Compute: Click the "Calibrate" button
Refine: Observe the "Reprojection Error" chart. Drag the red bar to remove images with high error and re-run the calibration for a "Mean Error" ideally below 0.5 pixels
Export: Click "Export Parameters" to save your results

📂 Repository Structure
Folder/FileDescription📁 images/Contains the raw chessboard images used for this project📁 video/A demonstration video showing the capture process📁 results/Exported cameraParams.mat and undistorted image samples📄 requirements.mdDetailed installation steps for MATLAB 2025b📄 README.mdThis file
🚀 Getting Started
To view the requirements and setup instructions:

[!IMPORTANT]
Make sure you have the Computer Vision Toolbox installed. Detailed instructions are available in the requirements.md file.

🤝 Contribution
If you have questions about the parameters or the setup used in this project, feel free to open an Issue or reach out!