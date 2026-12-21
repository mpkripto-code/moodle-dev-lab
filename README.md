# Moodle Dev Lab

A reproducible local development environment for **Moodle 5.3 LTS**, built while working through the [Moodle Academy](https://moodle.academy) developer pathway (Moodle Developer Basics and Moodle Developer Skills).

It runs on Docker through [moodle-docker](https://github.com/moodlehq/moodle-docker), with the Moodle source living inside a Linux filesystem (WSL2 on Windows). It also documents two real incompatibilities between the official plugin skeleton generator and Moodle 5.3, with the fixes.

## What it gives you

| Component | Version |
|---|---|
| Moodle | 5.3 LTS (`MOODLE_503_STABLE`) |
| PHP | 8.3 with Apache |
| Database | PostgreSQL 17 |
| Mail capture | Mailpit |
| Browser tests | Selenium (Firefox) |
| Coding standards | `local_codechecker` (phpcs, `moodle` standard) |
| Plugin scaffolding | `tool_pluginskel` |

Moodle answers on <http://localhost:8000>, bound to the loopback interface only.

## Why the code lives on Linux

The first attempt kept the Moodle source on a Windows folder mounted into the container. Every page took **30 to 60 seconds**, because Moodle opens thousands of small files per request and the Windows-to-container filesystem bridge is slow for that pattern. Tuning OPcache and the Moodle caches only brought it down to about 32 seconds.

Moving the source inside the Linux filesystem (`/root/moodle-lab`) brought page loads to **2 to 3 seconds** with no other change. It also removes the CRLF line-ending problem that the Moodle coding standards flag, because the files are written with Unix endings from the start.

## Layout

```
/root/moodle-lab/              # inside Linux
  moodle/                      # Moodle 5.3 source (shallow clone)
  moodle-docker/               # official moodle-docker
  tools/phpcs-docker.sh        # bridge: VS Code -> phpcs inside the container

infrastructure/wsl/            # this repository: the lab scripts
  lab-env.sh                   # environment variables
  setup-moodle.sh              # config.php + developer mode + php.ini overrides
  install-moodle.sh            # bring containers up and install the database
  phpcs-docker.sh              # coding-standards bridge
  check-plugins.sh             # detect plugins whose bundled Composer metadata is too old
infrastructure/php/            # php.ini values the course asks for
docs/                          # findings and notes
```

Since Moodle 5.1 the web root is `public/`, so plugins live under `public/local`, `public/admin/tool` and so on.

## Setup

```bash
# 1. Get the code (inside Linux / WSL)
mkdir -p ~/moodle-lab && cd ~/moodle-lab
git clone --depth 1 --single-branch -b MOODLE_503_STABLE https://github.com/moodle/moodle.git moodle
git clone https://github.com/moodlehq/moodle-docker.git moodle-docker

# 2. Development tooling
git clone --depth 1 https://github.com/moodlehq/moodle-local_codechecker.git moodle/public/local/codechecker
git clone --depth 1 https://github.com/mudrd8mz/moodle-tool_pluginskel.git moodle/public/admin/tool/pluginskel

# 3. Point LAB_WIN at your clone of this repository, then
export LAB_WIN=/path/to/moodle-dev-lab
bash "$LAB_WIN/infrastructure/wsl/setup-moodle.sh"
bash "$LAB_WIN/infrastructure/wsl/install-moodle.sh"
```

`install-moodle.sh` reads the administrator password from `infrastructure/lab-credentials.local.txt`, which is git-ignored and never printed.

## Daily use

```bash
source "$LAB_WIN/infrastructure/wsl/lab-env.sh"
bin/moodle-docker-compose start   # up
bin/moodle-docker-compose stop    # down, data preserved
```

Tests:

```bash
bin/moodle-docker-compose exec webserver php admin/tool/phpunit/cli/init.php
bin/moodle-docker-compose exec webserver vendor/bin/phpunit auth/manual/tests/manual_test.php
bin/moodle-docker-compose exec webserver php admin/tool/behat/cli/init.php
```

## VS Code

Open the source through the WSL remote so the editor runs on the Linux side:

```bash
code --remote wsl+Ubuntu /root/moodle-lab/moodle
```

Extensions, installed inside WSL: PHP Intelephense, EditorConfig, ESLint and PHP Sniffer & Beautifier (`valeryanm.vscode-phpsab`).

The style checker is wired to `tools/phpcs-docker.sh`, which runs the `local_codechecker` copy of phpcs inside the container with the `moodle` standard, so the editor reports exactly what the Moodle reviewers would. The containers have to be running for it to work.

## Findings

[Two incompatibilities between `tool_pluginskel` and Moodle 5.3](docs/pluginskel-moodle53-notes.md), with the error output and the fix for each.

`check-plugins.sh` is the preventive check that came out of the first one: it walks every plugin that ships its own `vendor/` directory and reports the ones whose Composer metadata predates what Moodle 5.3 expects.

## Licence

The scripts and notes in this repository are published under the GNU GPL v3 or later, the same licence as Moodle itself.
