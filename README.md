# GPU Image Processing Capstone Project

## Overview

This project implements GPU-accelerated image processing operations using CUDA. It demonstrates parallel computing techniques for common image processing tasks including grayscale conversion, Gaussian blur, and edge detection using the Sobel operator.

## Features

- **Grayscale Conversion**: Converts RGB images to grayscale using the luminance formula
- **Gaussian Blur**: Applies a Gaussian blur filter for image smoothing
- **Edge Detection**: Implements Sobel edge detection operator for feature extraction

All operations are accelerated using CUDA kernels running on NVIDIA GPUs.

## Requirements

- NVIDIA GPU with CUDA support (Compute Capability 2.0 or higher)
- CUDA Toolkit (version 10.0 or higher)
- GCC compiler with C++ support
- Make utility

## Installation

### Prerequisites

1. **NVIDIA GPU** with CUDA support (Compute Capability 2.0 or higher)
2. **CUDA Toolkit** (version 10.0 or higher)
   - Download from: https://developer.nvidia.com/cuda-downloads
   - **Windows users**: See `QUICK_START_WINDOWS.md` for detailed instructions
3. **C++ Compiler**:
   - Linux/Mac: GCC
   - Windows: Visual Studio Build Tools or MinGW

### Verify CUDA Installation

```bash
nvcc --version
```

### Build the Project

**Linux/Mac:**
```bash
make
```

**Windows (PowerShell):**
```powershell
.\build.ps1
```

Or if `make` is available:
```powershell
make
```

Or build directly:
```powershell
nvcc -O3 -arch=sm_75 -std=c++11 -o image_processor.exe main.cu
```

**Note for Windows users**: If you get "nvcc not found", see `QUICK_START_WINDOWS.md` for installation instructions.

This will compile `main.cu` into an executable (`image_processor` on Linux/Mac, `image_processor.exe` on Windows).

## Usage

The program accepts command-line arguments in the following format:

```bash
./image_processor <input_image.ppm> <output_image.ppm> <operation>
```

### Arguments

- `input_image.ppm`: Path to the input image file (PPM P6 format)
- `output_image.ppm`: Path where the processed image will be saved
- `operation`: One of the following operations:
  - `grayscale`: Convert image to grayscale
  - `blur`: Apply Gaussian blur filter
  - `edge`: Apply edge detection (Sobel operator)

### Examples

```bash
# Convert image to grayscale
./image_processor input.ppm output_gray.ppm grayscale

# Apply blur filter
./image_processor input.ppm output_blur.ppm blur

# Detect edges
./image_processor input.ppm output_edges.ppm edge
```

### Using the run script

Alternatively, you can use the provided `run.sh` script:

```bash
./run.sh input.ppm output.ppm grayscale
```

## Image Format

The program currently supports PPM (Portable Pixmap) format in P6 binary mode. To convert images from other formats:

```bash
# Using ImageMagick
convert input.jpg -compress none output.ppm

# Using ffmpeg
ffmpeg -i input.jpg output.ppm
```

## Performance

The program reports GPU processing time for each operation. CUDA kernels are optimized for parallel execution across multiple threads, providing significant speedup compared to CPU-based implementations.

## Project Structure

```
.
├── main.cu          # Main CUDA source code
├── Makefile         # Build configuration
├── run.sh           # Execution script
├── README.md        # This file
└── PROJECT_DESCRIPTION.md  # Detailed project description
```

## Algorithms

### Grayscale Conversion
Uses the standard luminance formula:
```
Gray = 0.299*R + 0.587*G + 0.114*B
```

### Gaussian Blur
Applies a Gaussian filter with configurable radius. The kernel uses exponential weighting based on distance from the center pixel.

### Edge Detection
Implements the Sobel operator with 3x3 kernels for horizontal and vertical gradients. The final edge magnitude is computed as:
```
Magnitude = sqrt(Gx² + Gy²)
```

## GPU Implementation Details

- **Thread Block Size**: 16x16 threads per block
- **Grid Configuration**: Automatically calculated based on image dimensions
- **Memory Management**: Uses CUDA unified memory for efficient data transfer
- **Synchronization**: Proper CUDA event synchronization for accurate timing

## Troubleshooting

### CUDA errors
If you encounter CUDA errors, verify:
- GPU is detected: `nvidia-smi`
- CUDA is properly installed: `nvcc --version`
- Image file exists and is readable

### Compilation errors
- Ensure CUDA Toolkit is in your PATH
- Check that your GPU supports the required Compute Capability
- Verify GCC version compatibility

## References and Learning Resources

This project was developed as part of the GPU Specialization Capstone Project. The following resources were consulted for understanding CUDA best practices and project structure:

- GPU Programming Specialization Course Materials
- CUDA Programming Guide (NVIDIA Documentation)
- Various open-source CUDA image processing examples for learning purposes

**Note**: All code in this repository is original work. References were used for understanding concepts and best practices, not for direct code copying.

## License

This project is created for educational purposes as part of the GPU Specialization Capstone Project.

## Author

Created for the Coursera GPU Specialization Capstone Project.

