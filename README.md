# borgbackup

[BorgBackup](https://www.borgbackup.org/) client image for backups over SSH, based on Alpine. Rebuilt weekly for `linux/amd64`.

This image deliberately uses the stable Borg 1.4 series. Borg 2 is planned as a separate tag once it is stable.

## Usage

This example keeps everything in `/srv/docker/borgbackup`, but any folder works.

1. Create the folders:

   ```bash
   sudo mkdir -p /srv/docker/borgbackup/{borg,ssh}
   ```

2. Put the private key `id_ed25519` and a `known_hosts` file with the host key of the server into the `ssh` folder.

3. Create `/srv/docker/borgbackup/borgbackup.env`:

   ```
   BORG_REPO=user@example.com:backup
   BORG_PASSPHRASE=change-me
   BORG_RSH=ssh -i /ssh/id_ed25519 -o UserKnownHostsFile=/ssh/known_hosts
   BORG_HOST_ID=borgbackup@my-server
   ```

   `BORG_HOST_ID` can be any name, but must be unique for each machine. Without it, an interrupted backup can block all later ones.

   Make the file readable for root only:

   ```bash
   sudo chmod 600 /srv/docker/borgbackup/borgbackup.env
   ```

4. Create a backup of `/srv/data`:

   ```bash
   sudo docker run --rm \
     --security-opt label=disable \
     --env-file /srv/docker/borgbackup/borgbackup.env \
     -v /srv/docker/borgbackup/borg:/borg \
     -v /srv/docker/borgbackup/ssh:/ssh:ro \
     -v /srv/data:/data:ro \
     ghcr.io/bsenkel/borgbackup:1.4 create --stats ::{now} /data
   ```

Before the first backup, run it once with `init --encryption=repokey-blake2` instead of `create ...`.

Run `sudo docker pull ghcr.io/bsenkel/borgbackup:1.4` from time to time to get the latest build.

> [!IMPORTANT]
> Keep the passphrase and the output of `borg key export` outside of the server. Without the passphrase, the backup cannot be restored.
