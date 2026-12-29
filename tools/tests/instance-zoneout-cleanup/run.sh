#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
python3 tools/tests/instance-zoneout-cleanup/test_decrease_zone_counter_no_eager_delete.py
