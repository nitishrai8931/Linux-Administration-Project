# Storage and filesystem runbook

## Read-only checks

```bash
df -hT
df -i
lsblk -f
findmnt
```

Use `df -hT` to review capacity and filesystem type, `df -i` to review inode use, `lsblk -f` to inspect block devices and filesystems, and `findmnt` to inspect active mounts.

## Triage a full filesystem

1. Identify the affected mount point and whether capacity or inodes are exhausted.
2. Find large directories with a bounded scan, for example `sudo du -xhd1 /var 2>/dev/null | sort -h`.
3. Check application logs, caches, package downloads, and deleted-but-open files.
4. Confirm retention and service owner before deleting or truncating anything.
5. If storage must be expanded, use the approved volume and filesystem procedure for that distribution.
6. Recheck `df -hT` and `df -i`, then record the outcome.

Never remove files from `/var/lib` or truncate active logs solely to recover space without identifying their owner and impact.

