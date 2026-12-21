#!/usr/bin/env bash
# Bring the containers up and install Moodle into a fresh database.
# The admin password is read from a git-ignored local file and never printed.
set -euo pipefail
: "${LAB_WIN:?set LAB_WIN to the path of this repository}"
source "$LAB_WIN/infrastructure/wsl/lab-env.sh"
CREDS="$LAB_WIN/infrastructure/lab-credentials.local.txt"
ADMINPASS=$(grep -m1 -iE "^(clave|password)" "$CREDS" | sed "s/^[^:=]*[:=][[:space:]]*//" | tr -d "\r")
[ -n "$ADMINPASS" ] || { echo "No password found in $CREDS"; exit 1; }
bin/moodle-docker-compose up -d
bin/moodle-docker-wait-for-db || sleep 20
bin/moodle-docker-compose exec -T webserver php admin/cli/install_database.php \
  --agree-license --fullname="Moodle Dev Lab" --shortname="devlab" \
  --summary="Local development lab" --adminuser=admin \
  --adminpass="$ADMINPASS" --adminemail=admin@example.com > /tmp/moodle-install.log 2>&1
tail -3 /tmp/moodle-install.log
echo INSTALL_DONE
