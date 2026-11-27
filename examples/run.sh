#!/bin/sh
# Made-up list sizes and rates, for illustration only.
set -e
cd "$(dirname "$0")/.."
perl bin/email-finder-plan-picker --people 4000 --hit-rate 0.7 --phones 300 --eu-share 0.3 --verify 500
perl bin/email-finder-plan-picker --people 20000 --hit-rate 0.6 --billing annual --users 2
