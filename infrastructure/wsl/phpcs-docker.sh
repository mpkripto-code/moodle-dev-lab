#!/usr/bin/env bash
# Bridge for VS Code (running inside WSL): run the local_codechecker phpcs in the container.
# Translates host paths to container paths and back again in the output.
HOST_ROOT=${LAB_HOME:-$HOME/moodle-lab}/moodle
CT_ROOT=/var/www/html
PHPCS=$CT_ROOT/public/local/codechecker/vendor/bin/phpcs
args=()
use_stdin=0
for a in "$@"; do
  [ "$a" = "-" ] && use_stdin=1
  args+=("${a//$HOST_ROOT/$CT_ROOT}")
done
if [ $use_stdin -eq 1 ]; then
  docker exec -i -u www-data moodlelab-webserver-1 php "$PHPCS" "${args[@]}" | sed "s#$CT_ROOT#$HOST_ROOT#g"
else
  docker exec -u www-data moodlelab-webserver-1 php "$PHPCS" "${args[@]}" | sed "s#$CT_ROOT#$HOST_ROOT#g"
fi
exit "${PIPESTATUS[0]}"
