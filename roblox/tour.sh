#!/bin/bash
# builds the powers test from the plan in $1 and puts it where it can be sent to the laptop
cd "$(dirname "$0")"; ./luau_runner/target/release/lua --check src/*.luau | grep -v ^ok; TOUR="$(cat $1)" python3 build.py; python3 build.py; cp out/Tour.rbxlx "${OUT:-/mnt/user-data/outputs/rb}/Tour.rbxlx"; sleep 4
