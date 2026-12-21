#!/usr/bin/env bash
# Prepare the lab configuration inside Linux, after cloning Moodle and moodle-docker.
# LAB_WIN must point at your clone of this repository.
set -euo pipefail
: "${LAB_WIN:?set LAB_WIN to the path of this repository}"
source "$LAB_WIN/infrastructure/wsl/lab-env.sh"

# php.ini values the course asks for, mounted into the web container.
cat > "$LAB_HOME/moodle-docker/local.yml" <<EOF
services:
  webserver:
    volumes:
      - "$LAB_WIN/infrastructure/php/zz-moodle-course.ini:/usr/local/etc/php/conf.d/zz-moodle-course.ini:ro"
EOF

# moodle-docker config.php plus the developer mode the course asks for.
cp "$LAB_HOME/moodle-docker/config.docker-template.php" "$MOODLE_DOCKER_WWWROOT/config.php"
python3 - "$MOODLE_DOCKER_WWWROOT/config.php" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
extra = """$CFG->allowthemechangeonurl = 1;

// Developer mode (Moodle Academy). With the source on Linux there is no need to disable every cache.
$CFG->cachejs = false;
$CFG->cachetemplates = false;
$CFG->langstringcache = false;
$CFG->themedesignermode = true;
"""
marker = "$CFG->allowthemechangeonurl = 1;\n"
assert marker in s
s = s.replace(marker, extra, 1)
open(p, "w", encoding="utf-8").write(s)
PY
echo SETUP_OK
