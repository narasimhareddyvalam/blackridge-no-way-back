#!/usr/bin/env bash
# Assignment 9's price (CHANGE-BRIEF.md §4.4): game/tests/cost_ai.gd in three fresh processes, one
# after the other (not in parallel, so they do not share the CPU), each through scripts/run-test.sh
# at --fixed-fps 60, logging to logs/ai/cost/run1..3/. Usage, from the repository root:
#   bash logs/ai/cost/run_cost.sh
set -u
for run in 1 2 3; do
	LOG_DIR="logs/ai/cost/run$run" scripts/run-test.sh cost_ai.gd 60 600 > /dev/null
	echo "run $run exit $?"
done
grep -h "PER MAN\|DIRECT\|BUDGET" logs/ai/cost/run*/cost_ai_60fps.log
