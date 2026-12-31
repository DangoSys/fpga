# Model compatibility on Toy 8×8

Matrix tiling and compatibility with existing ModelTest binaries are separate questions. This review uses Buckyball `1f3d54535bd5fb76d5fd2f6b05ed36e591cf3097` and its pinned Buddy Examples ModelTest submodule `74a062b8e607e0806c2423f639daad650b8d82be` throughout.

## Build paths reviewed

- `models/archs/buckyball/` contains goban, pebble and poly. Toy is absent. CMake rejects missing architecture directories, so `--chip toy --model lenet` needs further integration.
- `models/archs/buckyball/pebble/LeNet/` targets Pebble using Tile/Buckyball lowering and physical bank allocation.
- The separate `models/archs/gemmini/LeNet/` uses `convert-linalg-to-gemmini`, `lower-gemmini` and `+xgemmini`. Inspect LLVM output and disassembly to verify instruction encoding, DMA and memory layout against GemminiBall before reusing that target.
- Model import generates `params.f32`, `weights.i8`, `scales.bin` and MLIR. Package the required assets with the executable.

## FPGA constraints

The profile retains 23 GemminiBall operator encodings and basic memory and synchronization instructions. Standalone MXFP2INT, RELU and BDB_COUNTER were removed without automatic fallback. Use 8×8 dimensions, 64-bit banks, eight physical and 16 virtual banks. Replacing every `16` with `8` would conflate matrix dimensions, bank widths and instruction fields.

Larger matrices can use multiple 8×8 tiles. Preserve types, accumulation, scaling and rounding to retain the model architecture. At equal frequency, reducing PE count from 256 to 64 cuts theoretical peak throughput to one quarter. Tiling, CPU operators and data movement also affect overall latency.

## LeNet acceptance plan

Verify Linux/Gemmini operators on hardware, then add a Toy model target and matching lowering. Compare layer outputs and final classification with the CPU reference using identical fixed weights, quantization parameters and inputs. Record any CPU ReLU, pooling or quantization explicitly. Check packaged assets, runtime memory and executed custom instructions.

This source review establishes no full-model pass or measured model performance for Toy 8×8.

## Pinned sources

- [ModelTest architecture selection](https://github.com/buddy-compiler/buddy-examples/blob/74a062b8e607e0806c2423f639daad650b8d82be/models/archs/buckyball/CMakeLists.txt)
- [Pebble LeNet build](https://github.com/buddy-compiler/buddy-examples/blob/74a062b8e607e0806c2423f639daad650b8d82be/models/archs/buckyball/pebble/LeNet/CMakeLists.txt)
- [Standalone Gemmini LeNet build](https://github.com/buddy-compiler/buddy-examples/blob/74a062b8e607e0806c2423f639daad650b8d82be/models/archs/gemmini/LeNet/CMakeLists.txt)
- [LeNet model and data generation](https://github.com/buddy-compiler/buddy-examples/blob/74a062b8e607e0806c2423f639daad650b8d82be/models/models/LeNet/CMakeLists.txt)
