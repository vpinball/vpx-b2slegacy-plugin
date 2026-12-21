#!/bin/bash

set -e

SDL_SHA=4efb4a0d95e8187a77f2574d197e6843e483c5bf
VPINBALL_SHA=4ae9a466ef9e4074ce271f132c4575a9540ffbb7
PINMAME_SHA=00aa378b44b7c755be063de9eee20dd63a10573d

if [ -z "${BUILD_TYPE}" ]; then
   BUILD_TYPE="Release"
fi

echo "Build type: ${BUILD_TYPE}"
echo ""
