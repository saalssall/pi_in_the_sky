# Pi in the Sky

Always watching. A log analysis tool that catches malicious actors, built for the Raspberry Pi. Bash handles collection and response, Python handles parsing and detection, and every detection is mapped to MITRE ATT&CK.

## What it does

- Collects logs from the Pi and other machines (SSH, sudo, nginx, Cowrie honeypot)
- Parses them into structured events
- Runs detectors that flag attacker behaviour and tag it with an ATT&CK technique ID
- Enriches flagged IPs with GeoIP and reputation data
- Alerts you, and can block the IP with `nftables` (dry-run mode and allowlist built in)

## Detections

| Detector | What it catches | ATT&CK |
|---|---|---|
| `brute_force` | Many failed logins from one IP | T1110 |
| `password_spray` | One IP trying many usernames | T1110.003 |
| `port_scan` | Many ports hit in a short time | T1046 |
| `web_scanner` | Path traversal, SQLi strings, 404 floods | T1190 |
| `priv_esc` | Repeated `sudo` failures | T1548 |

Thresholds are configurable in `.env`. See `docs/detections.md` for details.

## Architecture

```
logs -> parsers -> detectors -> enrich -> storage (SQLite)
                                  |-> alerts (console / email / Telegram)
                                  |-> response (block_ip.sh, allowlist + dry-run)
                                  |-> api (FastAPI) -> dashboard (React, later)
```

## Repo structure

```
pi-in-the-sky/
├── README.md
├── THREAT_MODEL.md              # what it detects and what it misses
├── SECURITY.md                  # safe use, reporting issues
├── LICENSE
├── .gitignore
├── .env.example                 # settings template (never commit .env)
├── Makefile                     # make test, make lint, make run
├── requirements.txt
├── pyproject.toml               # ruff, black, pytest config
├── Dockerfile
│
├── .github/
│   └── workflows/
│       ├── python-ci.yml        # pytest, ruff, black
│       └── shellcheck.yml       # lint all .sh files
│
├── bash/                        # BASH: plumbing and quick triage
│   ├── collect/
│   │   ├── fetch_logs.sh        # rsync/scp logs from other machines
│   │   └── rotate_logs.sh       # archive and trim old logs
│   ├── triage/
│   │   ├── top_offenders.sh     # awk/sort/uniq -c: top failing IPs
│   │   └── failed_logins.sh     # quick one-shot report
│   ├── response/
│   │   ├── block_ip.sh          # nftables block, with --dry-run
│   │   └── unblock_ip.sh
│   ├── install.sh               # set up systemd service and logrotate
│   ├── lib/
│   │   └── common.sh            # logging, set -euo pipefail helpers
│   └── tests/
│       └── block_ip.bats        # bats tests
│
├── pisky/                       # PYTHON: the brain
│   ├── __init__.py
│   ├── main.py                  # CLI entry point
│   ├── config.py                # thresholds, allowlist, paths
│   ├── models.py                # dataclasses: Event, Alert
│   ├── parsers/
│   │   ├── base.py
│   │   ├── auth_log.py          # SSH and sudo
│   │   ├── nginx_log.py         # web server
│   │   └── cowrie_log.py        # honeypot JSON logs
│   ├── detectors/
│   │   ├── base.py              # Detector class with analyse(events)
│   │   ├── brute_force.py       # T1110
│   │   ├── password_spray.py    # T1110.003
│   │   ├── port_scan.py         # T1046
│   │   ├── web_scanner.py       # path traversal, SQLi strings
│   │   └── priv_esc.py          # sudo failures
│   ├── enrich/
│   │   ├── geoip.py
│   │   └── abuseipdb.py
│   ├── response.py              # calls block_ip.sh, respects allowlist
│   ├── storage.py               # SQLite: events, alerts, blocked IPs
│   ├── alerts.py                # console, email, Telegram
│   ├── attack_map.py            # detector -> MITRE ATT&CK technique ID
│   └── api.py                   # FastAPI, used later by React
│
├── honeypot/                    # Cowrie setup on the Pi
│   ├── README.md
│   ├── cowrie.cfg.example
│   └── docker-compose.yml
│
├── tests/
│   ├── sample_logs/             # sanitised fake logs only
│   │   ├── auth.log.sample
│   │   └── nginx.access.sample
│   ├── test_parsers.py
│   ├── test_detectors.py
│   └── test_response.py
│
├── dashboard/                   # REACT: add later
│   └── .gitkeep
│
├── hardening/
│   ├── pi_hardening.md          # key-only SSH, firewall, port change
│   ├── sshd_config.example
│   └── nftables.conf.example
│
└── docs/
    ├── architecture.md          # diagram of the data flow
    ├── detections.md            # each detector, ATT&CK ID, thresholds
    └── findings/
        └── week1.md             # real honeypot stats
```

## Getting started

**Point 1: Clone and install**

```bash
git clone https://github.com/saalssall/pi-in-the-sky.git
cd pi-in-the-sky
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

**Point 2: Try it on the sample logs**

```bash
python -m pisky.main --log tests/sample_logs/auth.log.sample
```

**Point 3: Quick triage with Bash**

```bash
./bash/triage/top_offenders.sh /var/log/auth.log
```

**Point 4: Block an IP (dry run first)**

```bash
./bash/response/block_ip.sh 203.0.113.7 --dry-run
```

**Point 5: Run the tests**

```bash
make test
make lint
```

## Running on a Raspberry Pi

```bash
sudo ./bash/install.sh
```

This sets up a systemd service and log rotation. For key-only SSH, firewall rules and other hardening steps, see `hardening/pi_hardening.md`.

## Honeypot

`honeypot/` contains a Cowrie setup that runs a fake SSH server on the Pi. Everything it captures is real attacker behaviour, which makes it good test data. See `honeypot/README.md`.

## Findings

<!-- Fill this in after the honeypot has run for a week -->

| Metric | Result |
|---|---|
| Period | 7 days |
| SSH attempts captured | TBD |
| Unique IPs | TBD |
| Top usernames | TBD |
| Top passwords | TBD |

Full write-ups are in `docs/findings/`.

## Safety

- Auto-blocking defaults to **dry-run** and respects an allowlist, so you can't lock yourself out
- Never commit real logs, IPs or `.env` files. Use sanitised samples only
- See `SECURITY.md` for safe use and how to report issues

## Limitations

This tool is not a replacement for a SIEM or an IDS. It only sees what is in the logs, and a careful attacker can stay under the thresholds. See `THREAT_MODEL.md` for what it detects and what it misses.

## Roadmap

- [x] Project structure
- [ ] auth.log parser and brute-force detector
- [ ] CI: pytest, ruff, black, ShellCheck
- [ ] More detectors and ATT&CK tagging
- [ ] Honeypot findings
- [ ] Auto-block with dry-run
- [ ] React dashboard

## Contributing

Commits follow the conventional style (`feat:`, `ci:`, `refactor:`). Pull requests use `## Summary` and `## Testing` headings.

## License

See `LICENSE`.
