// GPU Image Processing Capstone Project
// CUDA-accelerated image processing operations

#include <cuda_runtime.h>
#include <device_launch_parameters.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <math.h>

// Error checking macro
#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if (err != cudaSuccess) { \
            const char* errStr = cudaGetErrorString(err); \
            fprintf(stderr, "CUDA error at %s:%d (code %d): %s\n", __FILE__, __LINE__, \
                    (int)err, errStr ? errStr : "Unknown error"); \
            exit(1); \
        } \
    } while(0)

// Image structure
struct Image {
    uint8_t* data;
    int width;
    int height;
    int channels;
};

// CUDA kernel for grayscale conversion
__global__ void grayscale_kernel(uint8_t* input, uint8_t* output,
                                  int width, int height, int channels) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    
    if (x < width && y < height) {
        int idx = y * width + x;
        int input_idx = idx * channels;
        int output_idx = idx;
        
        // Convert RGB to grayscale using luminance formula
        float gray = 0.299f * input[input_idx] +
                     0.587f * input[input_idx + 1] +
                     0.114f * input[input_idx + 2];
        output[output_idx] = (uint8_t)gray;
    }
}

// CUDA kernel for Gaussian blur
__global__ void blur_kernel(uint8_t* input, uint8_t* output,
                            int width, int height, int channels, int radius) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    
    if (x < width && y < height) {
        float sum[3] = {0.0f, 0.0f, 0.0f};
        float weight_sum = 0.0f;
        
        for (int dy = -radius; dy <= radius; dy++) {
            for (int dx = -radius; dx <= radius; dx++) {
                int nx = x + dx;
                int ny = y + dy;
                
                if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
                    float weight = expf(-(dx*dx + dy*dy) / (2.0f * radius * radius));
                    int idx = (ny * width + nx) * channels;
                    sum[0] += input[idx] * weight;
                    sum[1] += input[idx + 1] * weight;
                    sum[2] += input[idx + 2] * weight;
                    weight_sum += weight;
                }
            }
        }
        
        int out_idx = (y * width + x) * channels;
        output[out_idx] = (uint8_t)(sum[0] / weight_sum);
        output[out_idx + 1] = (uint8_t)(sum[1] / weight_sum);
        output[out_idx + 2] = (uint8_t)(sum[2] / weight_sum);
    }
}

// CUDA kernel for edge detection (Sobel operator)
__global__ void edge_detection_kernel(uint8_t* input, uint8_t* output,
                                      int width, int height) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    
    if (x > 0 && x < width - 1 && y > 0 && y < height - 1) {
        // Sobel kernels
        int sobel_x[3][3] = {{-1, 0, 1}, {-2, 0, 2}, {-1, 0, 1}};
        int sobel_y[3][3] = {{-1, -2, -1}, {0, 0, 0}, {1, 2, 1}};
        
        int gx = 0, gy = 0;
        
        for (int ky = -1; ky <= 1; ky++) {
            for (int kx = -1; kx <= 1; kx++) {
                int idx = ((y + ky) * width + (x + kx));
                uint8_t pixel = input[idx];
                gx += pixel * sobel_x[ky + 1][kx + 1];
                gy += pixel * sobel_y[ky + 1][kx + 1];
            }
        }
        
        int magnitude = (int)sqrtf((float)(gx * gx + gy * gy));
        output[y * width + x] = (uint8_t)(magnitude > 255 ? 255 : magnitude);
    }
}

// Load PPM image (simplified format)
Image load_ppm(const char* filename) {
    FILE* file = fopen(filename, "rb");
    if (!file) {
        fprintf(stderr, "Error: Cannot open file %s\n", filename);
        exit(1);
    }
    
    char format[3];
    int width, height, max_val;
    fscanf(file, "%2s\n%d %d\n%d\n", format, &width, &height, &max_val);
    
    if (strcmp(format, "P6") != 0) {
        fprintf(stderr, "Error: Only P6 PPM format supported\n");
        fclose(file);
        exit(1);
    }
    
    Image img;
    img.width = width;
    img.height = height;
    img.channels = 3;
    img.data = (uint8_t*)malloc(width * height * 3);
    
    fread(img.data, 1, width * height * 3, file);
    fclose(file);
    
    return img;
}

// Save PPM image
void save_ppm(const char* filename, Image* img) {
    FILE* file = fopen(filename, "wb");
    if (!file) {
        fprintf(stderr, "Error: Cannot create file %s\n", filename);
        exit(1);
    }
    
    fprintf(file, "P6\n%d %d\n255\n", img->width, img->height);
    fwrite(img->data, 1, img->width * img->height * img->channels, file);
    fclose(file);
}

// Process image on GPU
void process_image_gpu(Image* input, Image* output, const char* operation) {
    // Initialize CUDA device
    int device_count;
    cudaError_t err = cudaGetDeviceCount(&device_count);
    if (err != cudaSuccess) {
        fprintf(stderr, "CUDA initialization error: %s (code %d)\n", 
                cudaGetErrorString(err), (int)err);
        fprintf(stderr, "This might indicate a CUDA driver/runtime mismatch.\n");
        exit(1);
    }
    
    if (device_count == 0) {
        fprintf(stderr, "Error: No CUDA-capable devices found\n");
        exit(1);
    }
    
    CUDA_CHECK(cudaSetDevice(0));
    
    size_t input_size = input->width * input->height * input->channels * sizeof(uint8_t);
    size_t output_size = output->width * output->height * output->channels * sizeof(uint8_t);
    
    uint8_t* d_input;
    uint8_t* d_output;
    
    CUDA_CHECK(cudaMalloc(&d_input, input_size));
    CUDA_CHECK(cudaMalloc(&d_output, output_size));
    
    CUDA_CHECK(cudaMemcpy(d_input, input->data, input_size, cudaMemcpyHostToDevice));
    
    dim3 blockSize(16, 16);
    dim3 gridSize((input->width + blockSize.x - 1) / blockSize.x,
                  (input->height + blockSize.y - 1) / blockSize.y);
    
    cudaEvent_t start, stop;
    CUDA_CHECK(cudaEventCreate(&start));
    CUDA_CHECK(cudaEventCreate(&stop));
    CUDA_CHECK(cudaEventRecord(start));
    
    if (strcmp(operation, "grayscale") == 0) {
        // First convert to grayscale
        Image temp_gray;
        temp_gray.width = input->width;
        temp_gray.height = input->height;
        temp_gray.channels = 1;
        temp_gray.data = (uint8_t*)malloc(input->width * input->height);
        
        uint8_t* d_gray;
        CUDA_CHECK(cudaMalloc(&d_gray, input->width * input->height * sizeof(uint8_t)));
        
        grayscale_kernel<<<gridSize, blockSize>>>(d_input, d_gray,
                                                   input->width, input->height, 3);
        CUDA_CHECK(cudaGetLastError());
        CUDA_CHECK(cudaDeviceSynchronize());
        
        CUDA_CHECK(cudaMemcpy(temp_gray.data, d_gray,
                              input->width * input->height * sizeof(uint8_t),
                              cudaMemcpyDeviceToHost));
        
        // Convert back to RGB for output
        for (int i = 0; i < input->width * input->height; i++) {
            output->data[i * 3] = temp_gray.data[i];
            output->data[i * 3 + 1] = temp_gray.data[i];
            output->data[i * 3 + 2] = temp_gray.data[i];
        }
        
        free(temp_gray.data);
        CUDA_CHECK(cudaFree(d_gray));
        
    } else if (strcmp(operation, "blur") == 0) {
        blur_kernel<<<gridSize, blockSize>>>(d_input, d_output,
                                             input->width, input->height, 3, 5);
        CUDA_CHECK(cudaGetLastError());
        CUDA_CHECK(cudaDeviceSynchronize());
        
    } else if (strcmp(operation, "edge") == 0) {
        // First convert to grayscale
        uint8_t* d_gray;
        CUDA_CHECK(cudaMalloc(&d_gray, input->width * input->height * sizeof(uint8_t)));
        
        grayscale_kernel<<<gridSize, blockSize>>>(d_input, d_gray,
                                                   input->width, input->height, 3);
        CUDA_CHECK(cudaGetLastError());
        CUDA_CHECK(cudaDeviceSynchronize());
        
        // Then apply edge detection
        uint8_t* d_edges;
        CUDA_CHECK(cudaMalloc(&d_edges, input->width * input->height * sizeof(uint8_t)));
        
        edge_detection_kernel<<<gridSize, blockSize>>>(d_gray, d_edges,
                                                       input->width, input->height);
        CUDA_CHECK(cudaGetLastError());
        CUDA_CHECK(cudaDeviceSynchronize());
        
        // Convert back to RGB
        uint8_t* h_edges = (uint8_t*)malloc(input->width * input->height * sizeof(uint8_t));
        CUDA_CHECK(cudaMemcpy(h_edges, d_edges,
                              input->width * input->height * sizeof(uint8_t),
                              cudaMemcpyDeviceToHost));
        
        for (int i = 0; i < input->width * input->height; i++) {
            output->data[i * 3] = h_edges[i];
            output->data[i * 3 + 1] = h_edges[i];
            output->data[i * 3 + 2] = h_edges[i];
        }
        
        free(h_edges);
        CUDA_CHECK(cudaFree(d_gray));
        CUDA_CHECK(cudaFree(d_edges));
    }
    
    CUDA_CHECK(cudaEventRecord(stop));
    CUDA_CHECK(cudaEventSynchronize(stop));
    
    float milliseconds = 0;
    CUDA_CHECK(cudaEventElapsedTime(&milliseconds, start, stop));
    printf("GPU processing time: %.3f ms\n", milliseconds);
    
    if (strcmp(operation, "blur") == 0) {
        CUDA_CHECK(cudaMemcpy(output->data, d_output, output_size,
                              cudaMemcpyDeviceToHost));
    }
    
    CUDA_CHECK(cudaFree(d_input));
    CUDA_CHECK(cudaFree(d_output));
}

void print_usage(const char* program_name) {
    printf("Usage: %s <input_image.ppm> <output_image.ppm> <operation>\n", program_name);
    printf("\nOperations:\n");
    printf("  grayscale - Convert image to grayscale\n");
    printf("  blur      - Apply Gaussian blur filter\n");
    printf("  edge      - Apply edge detection (Sobel operator)\n");
    printf("\nExample:\n");
    printf("  %s input.ppm output.ppm grayscale\n", program_name);
}

int main(int argc, char* argv[]) {
    if (argc != 4) {
        print_usage(argv[0]);
        return 1;
    }
    
    const char* input_file = argv[1];
    const char* output_file = argv[2];
    const char* operation = argv[3];
    
    // Validate operation
    if (strcmp(operation, "grayscale") != 0 &&
        strcmp(operation, "blur") != 0 &&
        strcmp(operation, "edge") != 0) {
        fprintf(stderr, "Error: Invalid operation '%s'\n", operation);
        print_usage(argv[0]);
        return 1;
    }
    
    printf("Loading image: %s\n", input_file);
    Image input = load_ppm(input_file);
    printf("Image dimensions: %d x %d\n", input.width, input.height);
    
    Image output;
    output.width = input.width;
    output.height = input.height;
    output.channels = 3;
    output.data = (uint8_t*)malloc(input.width * input.height * 3);
    
    printf("Processing with operation: %s\n", operation);
    process_image_gpu(&input, &output, operation);
    
    printf("Saving output: %s\n", output_file);
    save_ppm(output_file, &output);
    
    free(input.data);
    free(output.data);
    
    printf("Processing complete!\n");
    return 0;
}

