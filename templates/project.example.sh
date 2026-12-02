# What deploy/deploy.sh and deploy/setup.sh need to know about this project.
# Sourced by bash: keep it to variables and functions.

NAME=example-estv                      # = folder and compose project on the VPS
SITE_URL=https://example.estv.fr

# Compose services built and started, in order. The last one is recreated
# after the others are up and healthy (nginx in front of a backend).
SERVICES=(backend frontend)

# Where /health is asked, from inside that container (wget must exist in it).
HEALTH_SERVICE=frontend
HEALTH_URL=http://127.0.0.1/health
# Image without wget (FROM scratch): ask from a throwaway container on this
# network instead, with HEALTH_URL=http://<container>:<port>/health.
# HEALTH_NETWORK=caddy_net

# Shared files this project keeps its own version of (not overwritten by
# sync-templates.sh), e.g. (deploy/restore.sh).
KEEP_FILES=()

# Before the switch, new images built, old version still running. Default:
# backup_data (tar of data/ into backups/). Uncomment to do more.
# before_switch() { backup_data "$1"; }

# After a successful switch, e.g. to show some logs. Failures are ignored.
# after_switch() { compose logs --no-log-prefix --since 5m backend | grep -E '^Seed ' || true; }
