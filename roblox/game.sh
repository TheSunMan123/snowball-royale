#!/bin/bash
cd "$(dirname "$0")"; ./luau_runner/target/release/lua --check src/*.luau | grep -v ^ok; python3 build.py; cp "out/Snowball Royale.rbxlx" ${OUT:-/mnt/user-data/outputs/rb}/Tour.rbxlx; sleep 4
