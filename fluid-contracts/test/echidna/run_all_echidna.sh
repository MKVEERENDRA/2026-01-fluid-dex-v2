#!/bin/bash

# =============================================================================
# Echidna Invariant Testing Script for Fluid DEX V2
# =============================================================================
# This script runs Echidna property-based tests for D3, D4, and MoneyMarket
# =============================================================================

set -e

cd /home/web3/projects/2026-01-fluid-dex-v2-MKVEERENDRA/fluid-contracts

echo "🔧 Creating corpus directories..."
mkdir -p test/echidna/corpus/{d3,d4,moneymarket}

echo ""
echo "═══════════════════════════════════════════════════════════════════════════"
echo "📊 D3 (Smart Collateral) Invariant Tests"
echo "═══════════════════════════════════════════════════════════════════════════"

echidna test/echidna/d3/D3EchidnaTest.sol \
    --contract D3EchidnaTest \
    --config test/echidna/d3_echidna.yaml \
    --corpus-dir test/echidna/corpus/d3 \
    --test-limit ${D3_LIMIT:-10000}

echo ""
echo "═══════════════════════════════════════════════════════════════════════════"
echo "💳 D4 (Smart Debt) Invariant Tests"
echo "═══════════════════════════════════════════════════════════════════════════"

echidna test/echidna/d4/D4EchidnaTest.sol \
    --contract D4EchidnaTest \
    --config test/echidna/d4_echidna.yaml \
    --corpus-dir test/echidna/corpus/d4 \
    --test-limit ${D4_LIMIT:-10000}

echo ""
echo "═══════════════════════════════════════════════════════════════════════════"
echo "🏦 MoneyMarket Invariant Tests"
echo "═══════════════════════════════════════════════════════════════════════════"

echidna test/echidna/moneymarket/MoneyMarketEchidnaTest.sol \
    --contract MoneyMarketEchidnaTest \
    --config test/echidna/moneymarket_echidna.yaml \
    --corpus-dir test/echidna/corpus/moneymarket \
    --test-limit ${MM_LIMIT:-10000}

echo ""
echo "═══════════════════════════════════════════════════════════════════════════"
echo "✅ All Echidna invariant tests completed!"
echo "═══════════════════════════════════════════════════════════════════════════"
echo ""
echo "📁 Corpus directories:"
echo "   - test/echidna/corpus/d3/"
echo "   - test/echidna/corpus/d4/"
echo "   - test/echidna/corpus/moneymarket/"
echo ""
echo "🔍 To run individual tests with custom limits:"
echo "   D3_LIMIT=50000 ./test/echidna/run_all_echidna.sh"
echo "   D4_LIMIT=50000 ./test/echidna/run_all_echidna.sh"
echo "   MM_LIMIT=50000 ./test/echidna/run_all_echidna.sh"
