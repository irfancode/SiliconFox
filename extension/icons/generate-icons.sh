#!/bin/bash
# Generate simple PNG icons using Python
python3 << 'EOF'
import struct
import zlib

def create_png(width, height, color=(88, 166, 255)):
    """Create a simple colored circle PNG"""
    def make_pixel(r, g, b, a=255):
        return bytes([r, g, b, a])
    
    # Create image data
    raw_data = b''
    cx, cy = width // 2, height // 2
    radius = width // 2 - 1
    
    for y in range(height):
        raw_data += b'\x00'  # filter byte
        for x in range(width):
            dist = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
            if dist <= radius:
                # Gradient effect
                t = dist / radius
                r = int(88 + (163 - 88) * t)
                g = int(166 + (113 - 166) * t)
                b = int(255 + (247 - 255) * t)
                raw_data += make_pixel(r, g, b)
            else:
                raw_data += make_pixel(0, 0, 0, 0)
    
    # Build PNG
    def chunk(chunk_type, data):
        c = chunk_type + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)
    
    signature = b'\x89PNG\r\n\x1a\n'
    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0))
    idat = chunk(b'IDAT', zlib.compress(raw_data))
    iend = chunk(b'IEND', b'')
    
    return signature + ihdr + idat + iend

for size in [16, 32, 48, 128]:
    png_data = create_png(size, size)
    with open(f'/Users/irfan/Desktop/SiliconFox/extension/icons/icon{size}.png', 'wb') as f:
        f.write(png_data)
    print(f"Created icon{size}.png")
EOF
