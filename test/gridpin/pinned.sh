#!/bin/bash
# Scenario "pinned": version 0.11.0 was asked for.
set -e
source dev-container-features-test-lib
check "the pinned version is installed" bash -c "gridpin --version | grep -F '0.11.0'"
reportResults
