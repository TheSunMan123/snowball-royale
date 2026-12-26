#!/bin/bash
# Run from source/ :  tools/ship.sh "what changed"
# Builds the game, checks the memory doc was updated, commits and pushes. GitHub Pages updates the live site in a minute or two.
set -e
[ -n "$1" ] || { echo 'Say what changed: tools/ship.sh "message"'; exit 1; }
for f in src/*.js; do node --check "$f"; done
python3 build.py && cp dist.html ../index.html
cd .. && git add -A
if git diff --cached --quiet -- MEMORY.md; then echo 'MEMORY.md has not been updated. Add what changed there first, then run this again.'; exit 1; fi
git commit -m "$1" && git push origin HEAD:main && echo uploaded
