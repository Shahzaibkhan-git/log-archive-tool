# Project Page URL
https://roadmap.sh/projects/log-archive-tool

# Log Archive Tool

A simple CLI tool to archive logs into timestamped `.tar.gz` files and record archive history.

## Purpose

- Compress log directories for long-term storage.
- Keep systems cleaner by moving logs into archives.
- Track when each archive was created.

## Requirements

- Unix-like system (Linux/macOS)
- `bash`
- `tar`
- Permission to read the log directory
- Permission to write to the archive directory

## Usage

```bash
log-archive <log-directory> [archive-directory]
```

- `<log-directory>`: source logs to archive
- `[archive-directory]` (optional): where archives are stored
- If archive directory is not provided, output goes to `./archives`

## Install

From this project folder:

```bash
chmod +x log-archive.sh
sudo install -m 755 log-archive.sh /usr/local/bin/log-archive
```

Verify:

```bash
log-archive
```

Note: this script shows `Usage` when arguments are invalid; it does not implement a `--help` flag yet.

## Examples

Archive a local directory:

```bash
log-archive ./my-logs
```

Archive system logs to a writable destination:

```bash
sudo log-archive /var/log /home/$USER/log-archives
```

## Output

Archive file naming format:

```text
logs_archive_YYYYMMDD_HHMMSS.tar.gz
```

History log:

```text
<archive-directory>/archive_history.log
```

Each entry format:

```text
YYYY-MM-DD HH:MM:SS | /absolute/path/to/archive.tar.gz
```

## Notes

- If the archive directory is inside the log directory, it is automatically excluded to avoid recursive archiving.
- Live logs (for example in `/var/log`) may change while being read. The script tolerates known non-fatal tar warnings in that case.

## Troubleshooting

`Permission denied` while creating archive directory:

- Use a writable output directory as the second argument, or run with `sudo`.

`Permission denied` while reading files in `/var/log`:

- Run as root:

```bash
sudo log-archive /var/log /home/$USER/log-archives
```

## Optional: Run on Schedule (cron)

Open crontab:

```bash
crontab -e
```

Run every day at 2:00 AM:

```cron
0 2 * * * /usr/local/bin/log-archive /var/log /home/$USER/log-archives >/tmp/log-archive.log 2>&1
```
