# What deploy/setup.sh needs to know about this project. No container here:
# deploying = installing the Makefiles on the VPS (deploy/deploy.sh is this
# project's own, not the shared one).
NAME=vps-manager-estv
SITE_URL=
SERVICES=()
HEALTH_SERVICE=
KEEP_FILES=(deploy/deploy.sh deploy/restore.sh docs/DEPLOY.md)
