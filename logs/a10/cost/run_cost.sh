#!/usr/bin/env bash
# Assignment 10's frame budget (PERFORMANCE.md): Assignment 9's game/tests/cost_ai.gd in three fresh
# processes one after the other (as logs/ai/cost/run_cost.sh did at a9), then Assignment 6's
# game/tests/cost_effects.gd once (it alternates its own three rounds, as at a6), each through
# scripts/run-test.sh at --fixed-fps 60, on the final build, logging under logs/a10/cost/.
# Usage, from the repository root: bash logs/a10/cost/run_cost.sh
set -u
date -u "+start %Y-%m-%dT%H:%M:%SZ, revision $(git rev-parse --short HEAD)" > logs/a10/cost/RUN.txt
for run in 1 2 3; do
	LOG_DIR="logs/a10/cost/ai_run$run" scripts/run-test.sh cost_ai.gd 60 600 > /dev/null
	echo "cost_ai run $run exit $?" >> logs/a10/cost/RUN.txt
done
LOG_DIR="logs/a10/cost/effects" scripts/run-test.sh cost_effects.gd 60 600 > /dev/null
echo "cost_effects exit $?" >> logs/a10/cost/RUN.txt
date -u "+end %Y-%m-%dT%H:%M:%SZ" >> logs/a10/cost/RUN.txt
grep -h "PER MAN\|DIRECT\|BUDGET\|BASELINE\|EMPTY" logs/a10/cost/ai_run*/cost_ai_60fps.log >> logs/a10/cost/RUN.txt
grep -h "CASE\|ms\b" logs/a10/cost/effects/cost_effects_60fps.log | grep -v "^ERROR\|at: " | tail -20 >> logs/a10/cost/RUN.txt
cat logs/a10/cost/RUN.txt
