#!/bin/bash
# Download the NanGate 45nm Open Cell Library (typical corner) into lib/
mkdir -p lib
curl -sfL -o lib/NangateOpenCellLibrary_typical.lib \
  https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib
