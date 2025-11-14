#!/usr/bin/env python3
"""
Script to create a test PPM image for the GPU image processing project.
This creates a simple test pattern image in PPM P6 format.
"""

import struct

def create_test_ppm(filename, width=512, height=512):
    """Create a test PPM image with a colorful pattern."""
    with open(filename, 'wb') as f:
        # Write PPM header
        header = f"P6\n{width} {height}\n255\n"
        f.write(header.encode('ascii'))
        
        # Write pixel data
        for y in range(height):
            for x in range(width):
                # Create a colorful pattern
                r = int((x / width) * 255)
                g = int((y / height) * 255)
                b = int(((x + y) / (width + height)) * 255)
                
                # Add some geometric patterns
                if (x // 64 + y // 64) % 2 == 0:
                    r = min(255, r + 50)
                if (x % 128 < 64) and (y % 128 < 64):
                    g = min(255, g + 50)
                
                f.write(struct.pack('BBB', r, g, b))
    
    print(f"Created test image: {filename} ({width}x{height})")

if __name__ == "__main__":
    import sys
    
    if len(sys.argv) > 1:
        filename = sys.argv[1]
    else:
        filename = "test_input.ppm"
    
    width = 512
    height = 512
    
    if len(sys.argv) > 2:
        width = int(sys.argv[2])
    if len(sys.argv) > 3:
        height = int(sys.argv[3])
    
    create_test_ppm(filename, width, height)

