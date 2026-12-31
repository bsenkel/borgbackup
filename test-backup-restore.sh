#!/bin/sh
# Tests the image before it is published
# Usage: sh test-backup-restore.sh [image]
set -eu

image=${1:-borgbackup:test}

# The image starts Borg 1.4
docker run --rm "$image" --version | grep '^borg 1\.4\.'

# SSH is installed, and a backup can be created, checked and restored
docker run --rm -i --entrypoint sh \
  -e BORG_REPO=/tmp/repo -e BORG_PASSPHRASE=test \
  "$image" -eux <<'EOF'
ssh -V
borg init --encryption=repokey-blake2
borg create ::test /etc/alpine-release
borg check --verify-data
mkdir /tmp/restore
cd /tmp/restore
borg extract ::test
cmp /etc/alpine-release etc/alpine-release
EOF

echo "OK"
