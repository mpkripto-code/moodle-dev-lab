#!/usr/bin/env bash
# Moodle lab: environment for moodle-docker with the source inside Linux (WSL2).
# Usage:  source /path/to/moodle-dev-lab/infrastructure/wsl/lab-env.sh
export LAB_HOME=${LAB_HOME:-$HOME/moodle-lab}
export MOODLE_DOCKER_WWWROOT=$LAB_HOME/moodle
export MOODLE_DOCKER_DB=pgsql
export MOODLE_DOCKER_PHP_VERSION=8.3
export MOODLE_DOCKER_WEB_PORT=8000
export COMPOSE_PROJECT_NAME=moodlelab
cd "$LAB_HOME/moodle-docker"
