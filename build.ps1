# PowerShell build script for GPU Image Processing Project
# This script helps locate CUDA and build the project on Windows

Write-Host "GPU Image Processing - Build Script" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check for nvcc
$nvccPath = $null
$cudaPaths = @(
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.7\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.0\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.5\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.3\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.2\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.1\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.0\bin\nvcc.exe",
    "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v11.8\bin\nvcc.exe"
)

# Try to find nvcc - prioritize compatible versions first
$foundInPath = $false
try {
    $nvccCheck = Get-Command nvcc -ErrorAction Stop
    $nvccPathFromPath = $nvccCheck.Path
    Write-Host "Found nvcc in PATH: $nvccPathFromPath" -ForegroundColor Green
    $foundInPath = $true
} catch {
    Write-Host "nvcc not found in PATH, searching common locations..." -ForegroundColor Yellow
}

# Always check for compatible versions first (12.6, 12.7)
$compatibleFound = $false
foreach ($path in $cudaPaths) {
    if (Test-Path $path) {
        # Prefer CUDA 12.6 or 12.7 (compatible with most drivers)
        if ($path -match "v12\.(6|7)" -and -not $compatibleFound) {
            $nvccPath = $path
            Write-Host "Found compatible CUDA version at: $nvccPath" -ForegroundColor Green
            $compatibleFound = $true
            break
        }
    }
}

# If no compatible version found, use first available or PATH version
if (-not $compatibleFound) {
    if ($foundInPath) {
        $nvccPath = $nvccPathFromPath
        Write-Host "Using nvcc from PATH: $nvccPath" -ForegroundColor Yellow
        Write-Host "Note: If you get runtime errors, try installing CUDA 12.6 or 12.7" -ForegroundColor Yellow
    } else {
        foreach ($path in $cudaPaths) {
            if (Test-Path $path) {
                $nvccPath = $path
                Write-Host "Found nvcc at: $nvccPath" -ForegroundColor Green
                break
            }
        }
    }
}

if (-not $nvccPath) {
    Write-Host "ERROR: CUDA Toolkit not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install CUDA Toolkit from:" -ForegroundColor Yellow
    Write-Host "https://developer.nvidia.com/cuda-downloads" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "After installation, restart PowerShell and try again." -ForegroundColor Yellow
    exit 1
}

# Check for GPU
try {
    $gpuCheck = nvidia-smi
    Write-Host "GPU detected successfully" -ForegroundColor Green
} catch {
    Write-Host "WARNING: nvidia-smi not found. GPU may not be available." -ForegroundColor Yellow
}

# Check for C++ compiler
$clPath = $null
try {
    $clCheck = Get-Command cl -ErrorAction Stop
    $clPath = $clCheck.Path
    Write-Host "C++ compiler found: $clPath" -ForegroundColor Green
} catch {
    Write-Host "WARNING: C++ compiler (cl.exe) not found in PATH" -ForegroundColor Yellow
    Write-Host "CUDA requires a C++ compiler. Trying to locate Visual Studio..." -ForegroundColor Yellow
    
    # Try to find Visual Studio
    $vsPaths = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\VC\Tools\MSVC",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\VC\Tools\MSVC",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Community\VC\Tools\MSVC",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Professional\VC\Tools\MSVC",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Community\VC\Tools\MSVC",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Community\VC\Tools\MSVC"
    )
    
    $foundVS = $false
    foreach ($vsPath in $vsPaths) {
        if (Test-Path $vsPath) {
            $msvcVersions = Get-ChildItem $vsPath -Directory | Sort-Object Name -Descending
            if ($msvcVersions) {
                $latestMSVC = $msvcVersions[0].FullName
                $clExe = Join-Path $latestMSVC "bin\Hostx64\x64\cl.exe"
                if (Test-Path $clExe) {
                    Write-Host "Found Visual Studio compiler at: $clExe" -ForegroundColor Green
                    $env:PATH = "$(Split-Path $clExe);$env:PATH"
                    $foundVS = $true
                    break
                }
            }
        }
    }
    
    if (-not $foundVS) {
        Write-Host ""
        Write-Host "ERROR: C++ compiler not found!" -ForegroundColor Red
        Write-Host ""
        Write-Host "CUDA requires a C++ compiler. Please install one of the following:" -ForegroundColor Yellow
        Write-Host "  1. Visual Studio Build Tools:" -ForegroundColor Yellow
        Write-Host "     https://visualstudio.microsoft.com/downloads/#build-tools-for-visual-studio-2022" -ForegroundColor Cyan
        Write-Host "     (Select 'Desktop development with C++' workload)" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  2. Or use Visual Studio Developer Command Prompt:" -ForegroundColor Yellow
        Write-Host "     - Open 'Developer Command Prompt for VS' from Start Menu" -ForegroundColor Yellow
        Write-Host "     - Navigate to project directory" -ForegroundColor Yellow
        Write-Host "     - Run: .\build.ps1" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  3. Or install MinGW-w64 (alternative compiler)" -ForegroundColor Yellow
        Write-Host ""
        exit 1
    }
}

# Determine compute capability (RTX 3050 = sm_86, but try sm_75 for compatibility)
# You can change this based on your GPU
# RTX 3050 supports sm_86, but sm_75 provides better compatibility
$computeCap = "sm_75"

Write-Host ""
Write-Host "Building with compute capability: $computeCap" -ForegroundColor Cyan
Write-Host ""

# Build command arguments
$buildArgs = @(
    "-O3",
    "-arch=$computeCap",
    "-std=c++11",
    "-o", "image_processor.exe",
    "main.cu"
)

Write-Host "Running: $nvccPath $($buildArgs -join ' ')" -ForegroundColor Cyan
Write-Host ""

# Execute build
try {
    if ($nvccPath -ne (Get-Command nvcc -ErrorAction SilentlyContinue).Path) {
        # If nvcc is not in PATH, use full path and set environment
        $cudaBinDir = Split-Path $nvccPath
        $env:PATH = "$cudaBinDir;$env:PATH"
        & $nvccPath $buildArgs
    } else {
        & nvcc $buildArgs
    }
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "====================================" -ForegroundColor Green
        Write-Host "Build successful!" -ForegroundColor Green
        Write-Host "Executable: image_processor.exe" -ForegroundColor Green
        Write-Host "====================================" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "Build failed with exit code: $LASTEXITCODE" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host ""
    Write-Host "Build error: $_" -ForegroundColor Red
    exit 1
}

