#!/bin/bash

# GPU Image Processing - Execution Script
# Usage: ./run.sh <input_image.ppm> <output_image.ppm> <operation>

# Check if executable exists
if [ ! -f "./image_processor" ]; then
    echo "Error: image_processor executable not found."
    echo "Please run 'make' first to build the project."
    exit 1
fi

# Check number of arguments
if [ $# -ne 3 ]; then
    echo "Usage: $0 <input_image.ppm> <output_image.ppm> <operation>"
    echo ""
    echo "Operations:"
    echo "  grayscale - Convert image to grayscale"
    echo "  blur      - Apply Gaussian blur filter"
    echo "  edge      - Apply edge detection (Sobel operator)"
    echo ""
    echo "Example:"
    echo "  $0 input.ppm output.ppm grayscale"
    exit 1
fi

INPUT_FILE=$1
OUTPUT_FILE=$2
OPERATION=$3

# Validate input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found."
    exit 1
fi

# Validate operation
if [ "$OPERATION" != "grayscale" ] && [ "$OPERATION" != "blur" ] && [ "$OPERATION" != "edge" ]; then
    echo "Error: Invalid operation '$OPERATION'"
    echo "Valid operations: grayscale, blur, edge"
    exit 1
fi

# Check for GPU
if ! command -v nvidia-smi &> /dev/null; then
    echo "Warning: nvidia-smi not found. GPU may not be available."
fi

# Run the program
echo "========================================="
echo "GPU Image Processing"
echo "========================================="
echo "Input:  $INPUT_FILE"
echo "Output: $OUTPUT_FILE"
echo "Operation: $OPERATION"
echo "========================================="
echo ""

./image_processor "$INPUT_FILE" "$OUTPUT_FILE" "$OPERATION"

# Check exit status
if [ $? -eq 0 ]; then
    echo ""
    echo "========================================="
    echo "Processing completed successfully!"
    echo "Output saved to: $OUTPUT_FILE"
    echo "========================================="
else
    echo ""
    echo "========================================="
    echo "Error: Processing failed"
    echo "========================================="
    exit 1
fi

