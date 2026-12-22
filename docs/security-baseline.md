# Basic Linux security review

This checklist is for observation and planning. It does not make changes automatically.

## Accounts and access

- Review local accounts and identify stale or unexpected entries.
- Check privileged group membership against the approved access list.
- Prefer named accounts and least privilege. Avoid sharing administrator credentials.
- Confirm SSH key and password policies match the organization standard.
- Do not paste password hashes, private keys, or full authentication logs into public issues.

## Updates and services

- Identify the distribution and its supported update channel.
- Review pending security updates and their maintenance window before installing.
- Review enabled services and failed units; confirm each service is expected.
- Restart a service only after checking its impact and change procedure.

## Network and firewall

- Record listening ports and compare them with the approved service inventory.
- Review the active firewall manager (`firewalld`, `ufw`, or another managed policy).
- Do not flush firewall rules or expose a management port without an approved recovery path.

## Files and logs

- Check capacity and inode use on filesystems that host logs, databases, and application data.
- Confirm log rotation and retention are configured.
- Store backups with restricted access and follow encryption requirements.
- Capture only the minimum log data needed when sharing a support report.

## Change record

For any remediation, document the finding, planned change, owner, maintenance window, validation, and rollback steps before applying it.

