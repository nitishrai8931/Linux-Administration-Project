# systemd service runbook

## Inspect a unit

```bash
systemctl status example.service --no-pager
systemctl is-enabled example.service
systemctl cat example.service
journalctl -u example.service --since today --no-pager
```

Replace `example.service` with the actual unit name. Review unit files before changing service behavior.

## Triage a failed service

1. Check `systemctl status` for the result and recent messages.
2. Read relevant logs with `journalctl -u UNIT --since "1 hour ago"`.
3. Check recent configuration or package changes, dependencies, disk capacity, and permissions.
4. Validate configuration with the service's documented check command, when available.
5. Restart only after understanding the impact and following the change process.
6. Verify the unit state and application health after remediation.

The toolkit's `services` command only reports failed units. It does not enable, disable, start, stop, or restart services.

