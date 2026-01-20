# Toolchain Setup

## Overview

Building for the reMarkable Paper Pro requires cross-compilation from your development machine (macOS/Linux) to the tablet's aarch64 architecture.

## Option 1: Official reMarkable SDK (Recommended)

reMarkable provides an official SDK based on OpenEmbedded/Yocto.

### Prerequisites

- Linux host (or VM/Docker on macOS)
- ~50GB disk space
- Git, Python 3

### Setup

```bash
# Clone the meta-layer
git clone https://github.com/reMarkable/meta-remarkable.git
cd meta-remarkable

# Follow setup instructions in their README
# This sets up the cross-compilation environment
source setup-environment
```

### Building

```bash
# Build a package
bitbake <package-name>

# Or set up the SDK for manual compilation
bitbake -c populate_sdk remarkable-image
```

## Option 2: Docker Cross-Compile Environment

Simpler setup, sufficient for most needs.


### Dockerfile

```dockerfile
FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    gcc-aarch64-linux-gnu \
    g++-aarch64-linux-gnu \
    pkg-config

# Set up cross-compilation variables
ENV CC=aarch64-linux-gnu-gcc
ENV CXX=aarch64-linux-gnu-g++
ENV AR=aarch64-linux-gnu-ar

WORKDIR /build
```

### Usage

```bash
docker build -t rmpp-toolchain .
docker run -v $(pwd):/build rmpp-toolchain make
```

## Building zimserver

zimserver requires libzim and its dependencies compiled for aarch64.

### Dependencies

1. **liblzma** (XZ compression)
2. **libzstd** (Zstandard compression)  
3. **libicu** (Unicode support)
4. **libzim** (ZIM file format library)
5. **kiwix-lib** (Kiwix library)
6. **kiwix-tools** (Contains zimserver)

### Build Order

```bash
# 1. Build dependencies first
./build-deps.sh

# 2. Build libzim
cd libzim && mkdir build && cd build
cmake .. -DCMAKE_TOOLCHAIN_FILE=../../aarch64-toolchain.cmake
make

# 3. Build kiwix-tools
cd kiwix-tools && mkdir build && cd build
cmake .. -DCMAKE_TOOLCHAIN_FILE=../../aarch64-toolchain.cmake
make kiwix-serve
```

### CMake Toolchain File

Create `aarch64-toolchain.cmake`:

```cmake
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

set(CMAKE_C_COMPILER aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)

set(CMAKE_FIND_ROOT_PATH /usr/aarch64-linux-gnu)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
```

## Testing on Device

```bash
# Copy binary to device
scp zimserver root@10.11.99.1:/home/root/

# SSH in and test
ssh root@10.11.99.1
chmod +x zimserver
./zimserver --port 8080 /path/to/wikipedia.zim
```

## Troubleshooting

**"GLIBC not found"** - The device runs an older glibc. Either:
- Link statically (`-static`)
- Use the official SDK which matches the device's libraries

**"Illegal instruction"** - Binary wasn't compiled for aarch64. Verify with:
```bash
file zimserver
# Should show: ELF 64-bit LSB executable, ARM aarch64
```
