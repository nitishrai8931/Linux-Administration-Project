# Linux Administration Project

A small, read-only-first toolkit and runbook for routine Linux server administration. It collects host health, lists local accounts, checks failed systemd units, and reports filesystem usage. Its backup command archives a path the operator explicitly provides.

This project is designed as a learning and portfolio project for Linux administration practice, including RHCSA-style operations. It uses Bash and common Linux utilities and does not change users, services, firewall rules, packages, or system configuration.

## Features

- **Health report** — OS, kernel, uptime, CPU count, memory, and filesystem summary.
- **Users** — list local accounts using `getent`.
- **Services** — show failed systemd units when systemd is available.
- **Disk** — display mounted filesystem usage.
- **Backup** — create a timestamped compressed archive of a path you name.
- **Runbooks** — short checklists for storage, backups, systemd, and a security baseline.

## Requirements

- Bash 4 or newer
- Linux with core utilities (`awk`, `date`, `df`, `getent`, `hostname`, `uname`)
- Optional: `free`, `systemctl`, `tar`

The project is intended for Debian/Ubuntu and RHEL-family distributions. Some optional details differ by distribution.

## Quick start

```bash
git clone https://github.com/nitishrai8931/Linux-Administration-Project.git
cd Linux-Administration-Project
chmod +x admin-toolkit.sh
./admin-toolkit.sh help
./admin-toolkit.sh health
./admin-toolkit.sh users
./admin-toolkit.sh services
./admin-toolkit.sh disk
```

Create an archive of a directory you choose:

```bash
./admin-toolkit.sh backup /etc ./backups
```

The backup command creates the destination directory if needed and writes a `.tar.gz` archive there. Review the source path and destination before running it. Use normal file permissions to protect backups that contain sensitive data.

## Commands

| Command | What it does |
| --- | --- |
| `health` | Prints host, OS, kernel, uptime, memory when available, and disk usage. |
| `users` | Lists accounts returned by `getent passwd`; it does not create or modify accounts. |
| `services` | Shows failed systemd units; on systems without systemd it reports that the check is unavailable. |
| `disk` | Prints mounted filesystem capacity with `df -hT`. |
| `backup SOURCE [DESTINATION]` | Archives the specified source directory. Destination defaults to `./backups`. |
| `help` | Prints command help. |

## Example project workflow

1. Run the health and disk checks on a disposable Linux VM.
2. Identify a test directory containing non-sensitive files.
3. Back it up to a separate destination and inspect the archive with `tar -tzf`.
4. Use the runbooks in [`docs/`](docs/) to record a maintenance plan.
5. Document distro, commands, output, and any differences you observe.

## Safety and scope

The toolkit is read-only except for the explicit `backup` command. It does not invoke `sudo`. It does not install packages, change permissions, edit configuration, restart services, or alter firewall rules. Read each command before running it, especially on a production host.

## Project layout

```text
.
├── admin-toolkit.sh
├── docs/
│   ├── backup-runbook.md
│   ├── security-baseline.md
│   ├── storage-runbook.md
│   └── systemd-runbook.md
└── LICENSE
```

## License

MIT. See [`LICENSE`](LICENSE).

