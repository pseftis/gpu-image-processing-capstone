@echo off
REM GPU Image Processing - Windows Execution Script
REM Usage: run.bat <input_image.ppm> <output_image.ppm> <operation>

REM Check if executable exists
if not exist "image_processor.exe" (
    echo Error: image_processor.exe not found.
    echo Please run 'make' first to build the project.
    exit /b 1
)

REM Check number of arguments
if "%~3"=="" (
    echo Usage: %0 ^<input_image.ppm^> ^<output_image.ppm^> ^<operation^>
    echo.
    echo Operations:
    echo   grayscale - Convert image to grayscale
    echo   blur      - Apply Gaussian blur filter
    echo   edge      - Apply edge detection (Sobel operator)
    echo.
    echo Example:
    echo   %0 input.ppm output.ppm grayscale
    exit /b 1
)

set INPUT_FILE=%~1
set OUTPUT_FILE=%~2
set OPERATION=%~3

REM Validate input file exists
if not exist "%INPUT_FILE%" (
    echo Error: Input file '%INPUT_FILE%' not found.
    exit /b 1
)

REM Validate operation
if not "%OPERATION%"=="grayscale" if not "%OPERATION%"=="blur" if not "%OPERATION%"=="edge" (
    echo Error: Invalid operation '%OPERATION%'
    echo Valid operations: grayscale, blur, edge
    exit /b 1
)

REM Run the program
echo =========================================
echo GPU Image Processing
echo =========================================
echo Input:  %INPUT_FILE%
echo Output: %OUTPUT_FILE%
echo Operation: %OPERATION%
echo =========================================
echo.

image_processor.exe "%INPUT_FILE%" "%OUTPUT_FILE%" "%OPERATION%"

REM Check exit status
if %ERRORLEVEL% EQU 0 (
    echo.
    echo =========================================
    echo Processing completed successfully!
    echo Output saved to: %OUTPUT_FILE%
    echo =========================================
) else (
    echo.
    echo =========================================
    echo Error: Processing failed
    echo =========================================
    exit /b 1
)

