#!/bin/bash
# Default scenario: the command is installed and answers.
set -e
source dev-container-features-test-lib
check "gridpin is on the path" bash -c "command -v gridpin"
check "gridpin reports a version" bash -c "gridpin --version | grep -E '^gridpin [0-9]+\\.[0-9]+\\.[0-9]+'"
check "gridpin lists the sheets without a download" bash -c "gridpin sheets list | grep -q ."
reportResults
