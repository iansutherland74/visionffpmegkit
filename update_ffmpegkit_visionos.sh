#!/bin/bash
set -e

# FFmpegKit update/build script for visionOS (Xcode 26.2, Swift 6)
# This script fetches the latest FFmpeg, builds all major libraries for visionOS device and simulator,
# and packages them as .xcframeworks in the Sources directory.

FFMPEG_VERSION=release/8.0
FFMPEG_REPO=https://github.com/FFmpeg/FFmpeg.git

# 1. Clean old builds
rm -rf Sources/*.xcframework build ffmpeg-src

# 2. Clone latest FFmpeg

git clone --depth 1 --branch $FFMPEG_VERSION $FFMPEG_REPO ffmpeg-src

# 3. Set up build directories
mkdir -p build/visionos-arm64 build/visionos-simulator

# 4. Build for visionOS device (arm64)
cd ffmpeg-src
./configure --prefix=$(pwd)/../build/visionos-arm64 \
  --arch=arm64 --target-os=darwin --enable-cross-compile \
  --cc="xcrun --sdk xros clang" --disable-shared --enable-static --enable-pic
make -j$(sysctl -n hw.ncpu)
make install

# 5. Build for visionOS simulator (arm64)
make distclean
./configure --prefix=$(pwd)/../build/visionos-simulator \
  --arch=arm64 --target-os=darwin --enable-cross-compile \
  --cc="xcrun --sdk xrossimulator clang" --disable-shared --enable-static --enable-pic
make -j$(sysctl -n hw.ncpu)
make install
cd ..

# 6. Create .xcframeworks for all major libraries
for lib in avutil swscale swresample avcodec avformat avdevice avfilter; do
  xcodebuild -create-xcframework \
    -library build/visionos-arm64/lib/lib${lib}.a -headers ffmpeg-src/lib${lib} \
    -library build/visionos-simulator/lib/lib${lib}.a -headers ffmpeg-src/lib${lib} \
    -output Sources/Lib${lib^}.xcframework
  echo "Created Sources/Lib${lib^}.xcframework"
done

echo "All FFmpegKit libraries and tools are now up to date for visionOS!"
