# Makefile for GPU Image Processing Capstone Project

# Compiler
NVCC = nvcc

# Compiler flags
# Note: Change sm_60 to match your GPU (RTX 3050 = sm_86, RTX 3060/3070/3080 = sm_86)
# For broader compatibility, use sm_75 (Turing/Volta) or sm_70 (Volta)
NVCC_FLAGS = -O3 -arch=sm_75 -std=c++11
NVCC_FLAGS += -Xcompiler -Wall -Xcompiler -Wextra

# Target executable
TARGET = image_processor

# Source files
SOURCES = main.cu

# Object files
OBJECTS = $(SOURCES:.cu=.o)

# Default target
all: $(TARGET)

# Link object files to create executable
$(TARGET): $(OBJECTS)
	$(NVCC) $(NVCC_FLAGS) -o $(TARGET) $(OBJECTS)
	@echo "Build complete: $(TARGET)"

# Compile source files to object files
%.o: %.cu
	$(NVCC) $(NVCC_FLAGS) -c $< -o $@

# Clean build artifacts
clean:
	rm -f $(OBJECTS) $(TARGET)
	@echo "Clean complete"

# Rebuild from scratch
rebuild: clean all

# Check CUDA installation
check:
	@echo "Checking CUDA installation..."
	@nvcc --version || echo "ERROR: CUDA not found in PATH"
	@nvidia-smi || echo "WARNING: nvidia-smi not available"

# Help target
help:
	@echo "Available targets:"
	@echo "  all      - Build the project (default)"
	@echo "  clean    - Remove build artifacts"
	@echo "  rebuild  - Clean and rebuild"
	@echo "  check    - Verify CUDA installation"
	@echo "  help     - Show this help message"

.PHONY: all clean rebuild check help

