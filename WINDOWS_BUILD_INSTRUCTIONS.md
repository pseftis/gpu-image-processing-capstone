# Windows Build Instructions

## Prerequisites

You have an NVIDIA GPU (RTX 3050) with drivers installed, but you need to install the CUDA Toolkit to compile CUDA code.

## Step 1: Install CUDA Toolkit

1. **Download CUDA Toolkit**:
   - Visit: https://developer.nvidia.com/cuda-downloads
   - Select: Windows → x86_64 → 10/11 → exe (local)
   - Download the installer (approximately 3GB)

2. **Install CUDA Toolkit**:
   - Run the installer
   - Choose "Express Installation" (recommended)
   - Default installation path: `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.x`

3. **Verify Installation**:
   - Open a new PowerShell window (important: restart to get updated PATH)
   - Run: `nvcc --version`
   - You should see CUDA compiler version information

## Step 2: Install Build Tools

### Option A: Visual Studio Build Tools (Recommended)

1. Download Visual Studio Build Tools:
   - Visit: https://visualstudio.microsoft.com/downloads/
   - Download "Build Tools for Visual Studio"
   - During installation, select "Desktop development with C++"

### Option B: MinGW-w64

1. Download MinGW-w64:
   - Visit: https://www.mingw-w64.org/downloads/
   - Or use MSYS2: https://www.msys2.org/

## Step 3: Build the Project

### Using Make (if available)

If you have `make` installed (via MinGW, MSYS2, or WSL):

```powershell
make
```

### Using nvcc Directly

If `make` is not available, compile directly:

```powershell
nvcc -O3 -arch=sm_75 -std=c++11 -o image_processor.exe main.cu
```

**Note**: Change `sm_75` to match your GPU's compute capability:
- RTX 3050: sm_86 or sm_89 (Ampere architecture)
- Check your GPU's compute capability: https://developer.nvidia.com/cuda-gpus

### Using the Build Script

Run the provided build script:

```powershell
.\build.ps1
```

## Step 4: Verify Build

After building, you should have `image_processor.exe`. Test it:

```powershell
python create_test_image.py test_input.ppm
.\image_processor.exe test_input.ppm output.ppm grayscale
```

## Troubleshooting

### "nvcc not found" after installation

1. **Restart PowerShell/Command Prompt** - PATH changes require a new session
2. **Add to PATH manually**:
   - Add: `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.x\bin`
   - Add: `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.x\libnvvp`
   - System Properties → Environment Variables → Path

### "Cannot find compiler"

- Ensure Visual Studio Build Tools or MinGW is installed
- For Visual Studio, run from "Developer Command Prompt for VS"

### Compute Capability Mismatch

If you get architecture errors, update the Makefile or build command:
- Change `-arch=sm_60` to `-arch=sm_86` for RTX 3050
- Or use `-arch=sm_75` for broader compatibility

## Alternative: Using WSL (Windows Subsystem for Linux)

If you prefer a Linux-like environment:

1. Install WSL2: `wsl --install`
2. Install CUDA in WSL: Follow Linux CUDA installation
3. Use the Linux build instructions from README.md

