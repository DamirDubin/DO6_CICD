#!/bin/bash
set -euo pipefail

DEPLOY_HOST="192.168.56.104"
DEPLOY_USER="user"
SSH_KEY="/home/gitlab-runner/.ssh/id_ed25519_production"
ARTIFACT_DIR="C3_SimpleBashUtils.ID_353513-2/artifacts"

SSH_OPTS=(
    -i "$SSH_KEY"
    -o BatchMode=yes
    -o StrictHostKeyChecking=yes
)

echo "===== Check artifacts ====="
test -x "$ARTIFACT_DIR/s21_cat"
test -x "$ARTIFACT_DIR/s21_grep"

echo "===== Prepare remote directory ====="
ssh "${SSH_OPTS[@]}" \
    "$DEPLOY_USER@$DEPLOY_HOST" \
    "mkdir -p /home/user/deploy"

echo "===== Copy applications to Production ====="
scp "${SSH_OPTS[@]}" \
    "$ARTIFACT_DIR/s21_cat" \
    "$ARTIFACT_DIR/s21_grep" \
    "$DEPLOY_USER@$DEPLOY_HOST:/home/user/deploy/"

echo "===== Install applications ====="
ssh "${SSH_OPTS[@]}" \
    "$DEPLOY_USER@$DEPLOY_HOST" \
    "sudo /usr/local/sbin/install-simplebashutils"

echo "===== Verify deployment ====="
ssh "${SSH_OPTS[@]}" \
    "$DEPLOY_USER@$DEPLOY_HOST" \
    "test -x /usr/local/bin/s21_cat &&
     test -x /usr/local/bin/s21_grep"

echo "===== Deployment completed ====="