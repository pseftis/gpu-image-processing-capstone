# Quick Start Guide for Windows

## Your System Status

✅ **GPU Detected**: NVIDIA GeForce RTX 3050  
❌ **CUDA Toolkit**: Not installed (nvcc not found)

## Quick Fix: Install CUDA Toolkit

### Step 1: Download CUDA Toolkit

1. Go to: https://developer.nvidia.com/cuda-downloads
2. Select:
   - **OS**: Windows
   - **Architecture**: x86_64
   - **Version**: Windows 10/11
   - **Installer Type**: exe (local)
3. Click "Download" (file is ~3GB)

### Step 2: Install

1. Run the downloaded installer
2. Choose **"Express Installation"**
3. Wait for installation to complete (~10-15 minutes)

### Step 3: Restart PowerShell

**IMPORTANT**: Close and reopen PowerShell to update PATH environment variable.

### Step 4: Verify Installation

```powershell
nvcc --version
```

You should see something like:
```
nvcc: NVIDIA (R) Cuda compiler driver
Copyright (c) 2005-2024 NVIDIA Corporation
Built on ...
Cuda compilation tools, release 12.x, V12.x.x
```

### Step 5: Build the Project

**Option A: Use the PowerShell build script** (Recommended)
```powershell
.\build.ps1
```

**Option B: Use make** (if available)
```powershell
make
```

**Option C: Build directly with nvcc**
```powershell
nvcc -O3 -arch=sm_86 -std=c++11 -o image_processor.exe main.cu
```

### Step 6: Test the Program

```powershell
# Create a test image
python create_test_image.py test_input.ppm

# Run grayscale conversion
.\image_processor.exe test_input.ppm output_gray.ppm grayscale
```

## If You Don't Want to Install CUDA Toolkit

If you cannot install CUDA Toolkit, you have a few options:

1. **Use WSL2** (Windows Subsystem for Linux):
   - Install WSL2: `wsl --install`
   - Install CUDA in WSL (smaller download)
   - Build and run in Linux environment

2. **Use Cloud GPU**:
   - Google Colab (free GPU access)
   - AWS EC2 with GPU instances
   - Azure GPU VMs

3. **Use Alternative Framework**:
   - PyTorch with CUDA (if Python is available)
   - TensorFlow GPU
   - OpenCV with CUDA support

## Need Help?

- Check `WINDOWS_BUILD_INSTRUCTIONS.md` for detailed instructions
- Check `README.md` for general project information
- CUDA Installation Guide: https://docs.nvidia.com/cuda/cuda-installation-guide-microsoft-windows/

## Common Issues

### "nvcc not found" after installation
- **Solution**: Restart PowerShell/Command Prompt
- **Alternative**: Manually add to PATH (see WINDOWS_BUILD_INSTRUCTIONS.md)

### "Cannot find compiler"
- **Solution**: Install Visual Studio Build Tools
- Download: https://visualstudio.microsoft.com/downloads/
- Select "Desktop development with C++"

### Architecture errors
- **Solution**: Change `-arch=sm_60` to `-arch=sm_86` for RTX 3050
- Or use `-arch=sm_75` for broader compatibility

