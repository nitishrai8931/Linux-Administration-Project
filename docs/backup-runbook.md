# Backup and restore runbook

## Goal

Create a recoverable archive of a known directory, store it outside the source path, and verify that its contents can be read.

## Before the backup

1. Confirm the source path and the files it contains.
2. Select a destination with enough free space. Prefer a separate filesystem or approved backup location.
3. Check that the destination is access-controlled. Backups can contain credentials, private keys, and personal data.
4. For databases or active application data, use the application's consistent backup procedure. A plain tar archive may capture files mid-write.

## Create and inspect an archive

```bash
./admin-toolkit.sh backup /etc /var/tmp/linux-admin-backups
ls -lh /var/tmp/linux-admin-backups
tar -tzf /var/tmp/linux-admin-backups/etc-<timestamp>.tar.gz | head
```

Replace `<timestamp>` with the generated timestamp shown by the command. Do not put a real shell angle-bracket placeholder into the command.

## Restore to a staging directory

Inspect the archive first, then extract it to a new staging directory rather than overwriting live files:

```bash
mkdir -p "$HOME/restore-check"
tar -xzf /path/to/archive.tar.gz -C "$HOME/restore-check"
find "$HOME/restore-check" -maxdepth 2 -type f | head
```

Compare the restored data with the expected source. Plan ownership and permissions separately before restoring system configuration to a live host.

## After the backup

- Record the source, destination, timestamp, and result.
- Verify readability with `tar -tzf` and, where appropriate, a test extraction.
- Follow the organization's retention and encryption requirements.
- Remove temporary test archives through the normal approved cleanup process.

