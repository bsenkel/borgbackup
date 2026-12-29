FROM alpine:3.25

LABEL org.opencontainers.image.title="borgbackup" \
      org.opencontainers.image.description="BorgBackup client image for backups over SSH" \
      org.opencontainers.image.source="https://github.com/bsenkel/borgbackup"

# borgbackup~1.4 accepts every 1.4.x release, but never Borg 2
RUN apk upgrade --no-cache \
    && apk add --no-cache \
        'borgbackup~1.4' \
        openssh-client \
        tzdata

# Config, security data and cache, must be kept between runs
ENV BORG_BASE_DIR=/borg
VOLUME /borg

ENTRYPOINT ["borg"]
