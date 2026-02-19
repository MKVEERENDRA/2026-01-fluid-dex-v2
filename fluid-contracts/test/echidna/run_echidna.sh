#!/bin/bash

# Echidna testing script for Fluid contracts
echo "🚀 Starting Echidna fuzzing for Fluid contracts..."

# Set the working directory
cd /home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts

# Create corpus directory if it doesn't exist
mkdir -p test/echidna/corpus

echo "📊 Testing FluidDexV2 bytecode security..."
echo "=========================================="

# Test 1: FluidDexV2 Bytecode Security
echidna test/echidna/FluidDexV2BytecodeTest.sol \
    --contract FluidDexV2BytecodeTest \
    --config test/echidna/echidna.yaml \
    --corpus-dir test/echidna/corpus/dexV2 \
    --test-mode property \
    --timeout 300 \
    --test-limit 10000

echo ""
echo "🔍 Testing D3Interaction bytecode security..."
echo "==============================================="

# Test 2: D3Interaction Bytecode Security
echidna test/echidna/D3InteractionBytecodeTest.sol \
    --contract D3InteractionBytecodeTest \
    --config test/echidna/echidna.yaml \
    --corpus-dir test/echidna/corpus/d3Interaction \
    --test-mode property \
    --timeout 300 \
    --test-limit 10000

echo ""
echo "📈 Generating coverage reports..."
echo "=============================="

# Generate coverage reports
echidna test/echidna/FluidDexV2BytecodeTest.sol \
    --contract FluidDexV2BytecodeTest \
    --config test/echidna/echidna.yaml \
    --coverage \
    --test-mode property \
    --test-limit 1000

echo ""
echo "✅ Echidna fuzzing completed!"
echo "📁 Check the corpus directories for interesting test cases:"
echo "   - test/echidna/corpus/dexV2/"
echo "   - test/echidna/corpus/d3Interaction/"
