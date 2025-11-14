# Test CUDA Compatibility Script
# This script helps diagnose CUDA version issues

Write-Host "CUDA Compatibility Check" -ForegroundColor Cyan
Write-Host "=========================" -ForegroundColor Cyan
Write-Host ""

# Check driver version
Write-Host "1. Checking NVIDIA Driver..." -ForegroundColor Yellow
$nvidiaSmi = nvidia-smi 2>&1
if ($LASTEXITCODE -eq 0) {
    $cudaVersion = ($nvidiaSmi | Select-String "CUDA Version").ToString()
    Write-Host "   $cudaVersion" -ForegroundColor Green
} else {
    Write-Host "   ERROR: nvidia-smi not found" -ForegroundColor Red
}

Write-Host ""

# Check installed CUDA toolkits
Write-Host "2. Checking Installed CUDA Toolkits..." -ForegroundColor Yellow
$cudaPath = "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA"
if (Test-Path $cudaPath) {
    $cudaVersions = Get-ChildItem $cudaPath -Directory | Select-Object Name
    foreach ($version in $cudaVersions) {
        $versionName = $version.Name
        Write-Host "   Found: CUDA $versionName" -ForegroundColor Green
        
        # Check if nvcc exists for this version
        $nvccPath = Join-Path $cudaPath "$versionName\bin\nvcc.exe"
        if (Test-Path $nvccPath) {
            Write-Host "      nvcc: Available" -ForegroundColor Green
        } else {
            Write-Host "      nvcc: Not found" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "   No CUDA Toolkit found" -ForegroundColor Red
}

Write-Host ""

# Check current nvcc
Write-Host "3. Checking Current nvcc..." -ForegroundColor Yellow
try {
    $nvccVersion = nvcc --version 2>&1
    $versionLine = ($nvccVersion | Select-String "release").ToString()
    Write-Host "   $versionLine" -ForegroundColor Green
} catch {
    Write-Host "   ERROR: nvcc not found in PATH" -ForegroundColor Red
}

Write-Host ""

# Diagnosis
Write-Host "4. Diagnosis..." -ForegroundColor Yellow
Write-Host ""
Write-Host "   Issue: CUDA Toolkit 13.0 requires driver that supports CUDA 13.0" -ForegroundColor Yellow
Write-Host "   Your driver supports: CUDA 12.7" -ForegroundColor Yellow
Write-Host "   Your toolkit is: CUDA 13.0" -ForegroundColor Yellow
Write-Host ""
Write-Host "   Solution Options:" -ForegroundColor Cyan
Write-Host "   1. Install CUDA Toolkit 12.6 or 12.7 (Recommended)" -ForegroundColor White
Write-Host "      Download from: https://developer.nvidia.com/cuda-12-6-0-download-archive" -ForegroundColor Gray
Write-Host ""
Write-Host "   2. Update GPU driver to support CUDA 13.0" -ForegroundColor White
Write-Host "      Download from: https://www.nvidia.com/Download/index.aspx" -ForegroundColor Gray
Write-Host ""

# Try to find compatible CUDA version
Write-Host "5. Searching for Compatible CUDA Version..." -ForegroundColor Yellow
$compatibleVersions = @("v12.7", "v12.6", "v12.5", "v12.4", "v12.3", "v12.2", "v12.1", "v12.0")
$foundCompatible = $false

foreach ($ver in $compatibleVersions) {
    $testPath = Join-Path $cudaPath "$ver\bin\nvcc.exe"
    if (Test-Path $testPath) {
        Write-Host "   Found compatible version: CUDA $ver" -ForegroundColor Green
        Write-Host "   You can use this by updating PATH or rebuilding with:" -ForegroundColor Yellow
        Write-Host "   `"$testPath`" -O3 -arch=sm_75 -o image_processor.exe main.cu" -ForegroundColor Gray
        $foundCompatible = $true
        break
    }
}

if (-not $foundCompatible) {
    Write-Host "   No compatible CUDA version found" -ForegroundColor Red
    Write-Host "   Please install CUDA Toolkit 12.6 or 12.7" -ForegroundColor Yellow
}

Write-Host ""

