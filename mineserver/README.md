# MineServer

> Final exam project for **Network Communication**.  
> Deploy a Minecraft Java Edition server with Docker Compose, connect CoreProtect to MySQL, verify networking behavior, and document the full workflow in English.

## Team

| Name | Student ID |
| --- | --- |
| Eloise | 2023900907 |
| Elvis | 2023905417 |

## Table of Contents

1. [Project Snapshot](#project-snapshot)
2. [Architecture](#architecture)
3. [Highlights](#highlights)
4. [Repository Layout](#repository-layout)
5. [Quick Start](#quick-start)
6. [Configuration Summary](#configuration-summary)
7. [External Downloads](#external-downloads)
8. [Verification Matrix](#verification-matrix)
9. [Evidence Guide](#evidence-guide)
10. [Bonus Evidence](#bonus-evidence)
11. [Git Collaboration](#git-collaboration)
12. [Final Submission Checklist](#final-submission-checklist)

## Project Snapshot

This project packages a small but complete multiplayer deployment workflow:

- `minecraft` runs a **Paper** server on TCP `25565`.
- `mysql` stores CoreProtect audit data in the `coreprotect` database.
- `mineops-net` provides Docker DNS so the Minecraft container can reach MySQL as `mysql`.
- `CoreProtect` records block activity and player session data.
- `HMCL` on macOS is used as the Minecraft Java launcher for local testing. If the instructor follows the original wording strictly, this step corresponds to the required game client role described as PCL II.

### Stack at a Glance

| Layer | Choice | Why it matters |
| --- | --- | --- |
| Game server | `itzg/minecraft-server` with `TYPE=PAPER` | Paper is required for plugin support |
| Database | `mysql:8` | Stores CoreProtect data in MySQL instead of SQLite |
| Plugin | CoreProtect Community Edition v23.1 | Records block actions and player events |
| Network | Custom bridge `mineops-net` | Enables container-to-container DNS resolution |
| Client | HMCL on macOS arm64 | Connects to `localhost:25565` for gameplay testing |

## Architecture

```mermaid
flowchart LR
    Client[HMCL Client on macOS] -->|localhost:25565| Port[Host Port 25565]
    Port -->|25565:25565| MC[Minecraft Container]
    MC -->|Docker DNS: mysql:3306| DB[MySQL Container]
    Plugins[./plugins bind mount] -->|/data/plugins| MC
    MySQLVolume[mysql-data named volume] -->|/var/lib/mysql| DB

    subgraph DockerHost[Docker Host]
        subgraph Net[mineops-net custom bridge network]
            MC
            DB
        end
        Port
        Plugins
        MySQLVolume
    end
```

### Architecture Notes

- The Minecraft container exposes `25565` to the host so a local Java client can connect through `localhost:25565`.
- The MySQL container is private to Docker networking and is not exposed for public gameplay traffic.
- CoreProtect uses the hostname `mysql` inside the Docker network, which is resolved by Docker DNS.
- The plugin JAR and generated configuration are mounted through `./plugins:/data/plugins`, while MySQL persists data in the `mysql-data` volume.
- All gameplay evidence, SQL verification, and packet capture are tied to this same client-to-server flow.

## Highlights

- Clean two-service deployment with Compose, health checks, explicit container names, and a named Docker network.
- CoreProtect is configured for **MySQL**, not SQLite.
- SQL verification is aligned with the grading rubric, including `SHOW TABLES;` and `SELECT * FROM co_block ORDER BY rowid DESC LIMIT 10;`.
- The repository structure keeps binaries out of version control and documents exact download URLs for external tools.
- The README is organized to support both exam grading and open-source style repository browsing.

## Repository Layout

```text
mineserver/
├── .gitignore
├── docker-compose.yml
├── plugins/
│   ├── CoreProtect.jar
│   └── CoreProtect/
│       └── config.yml
├── screenshots/
│   ├── docker_compose_ps.png
│   ├── logs_minecraft.png
│   ├── logs_mysql.png
│   ├── logs_coreprotect.png
│   ├── dns_resolution.png
│   ├── launcher_connection.png
│   ├── ingame_actions.png
│   ├── wireshark_handshake.png
│   ├── sql_show_tables.png
│   ├── sql_select_co_block.png
│   ├── bonus_network_inspect.png
│   ├── bonus_wireshark_extra.png
│   ├── bonus_sql_co_user.png
│   └── bonus_sql_co_session.png
├── logs/
│   ├── minecraft.log
│   └── mysql.log
└── README.md
```

### Repository Rules

- `CoreProtect.jar` must exist locally in `plugins/`, but it must **not** be committed.
- `.gitignore` includes `plugins/*.jar` to prevent plugin binaries from entering the repository.
- `plugins/CoreProtect/config.yml` is committed because it is part of the reproducible configuration.
- All required evidence images are stored under `mineserver/screenshots/` using exact file names from the rubric.

## Quick Start

### 1. Start the services

```bash
cd mineserver
docker compose up -d
docker compose ps
```

Expected result:

- `minecraft` is running and eventually becomes `healthy`
- `mysql` is running and eventually becomes `healthy`

### 2. Verify infrastructure

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 -e "SHOW DATABASES;"
docker exec minecraft getent hosts mysql
```

Expected result:

- `coreprotect` appears in `SHOW DATABASES;`
- `getent hosts mysql` returns an IP address from the Docker bridge network

### 3. Install CoreProtect locally

1. Download `CoreProtect.jar` from the URL listed in [External Downloads](#external-downloads).
2. Place the file in `mineserver/plugins/`.
3. Restart the Minecraft service:

```bash
docker compose restart minecraft
```

### 4. Configure CoreProtect for MySQL

Edit `plugins/CoreProtect/config.yml` so it uses:

- `use-mysql: true`
- `mysql-host: mysql`
- `mysql-port: 3306`
- `mysql-database: coreprotect`
- `mysql-username: mineops`
- `mysql-password: mineops2025`

Restart Minecraft again:

```bash
docker compose restart minecraft
```

### 5. Connect with a launcher and generate data

Use HMCL on macOS to connect to:

```text
localhost:25565
```

Then perform in-game actions such as:

- placing blocks
- breaking blocks
- entering and leaving the world

These actions generate CoreProtect rows that can later be verified in MySQL.

## Configuration Summary

### Docker Compose

| Component | Key configuration |
| --- | --- |
| `minecraft` | `TYPE=PAPER`, `MODE=creative`, `ONLINE_MODE=FALSE`, `25565:25565`, `./plugins:/data/plugins` |
| `mysql` | `mysql:8`, `MYSQL_DATABASE=coreprotect`, `MYSQL_USER=mineops`, named volume on `/var/lib/mysql` |
| Network | custom bridge network `mineops-net` |
| Startup order | `minecraft` depends on healthy `mysql` |

### CoreProtect

| Setting | Value |
| --- | --- |
| Storage backend | MySQL |
| Host | `mysql` |
| Port | `3306` |
| Database | `coreprotect` |
| Username | `mineops` |
| Password | `mineops2025` |

## External Downloads

### CoreProtect

- Exact download page used for CoreProtect Community Edition v23.1: `https://www.curseforge.com/minecraft/bukkit-plugins/coreprotect/files/7334244`
- Official release page: `https://github.com/PlayPro/CoreProtect/releases/tag/v23.1`
- Source repository: `https://github.com/PlayPro/CoreProtect`

### HMCL for macOS arm64

- Official website: `https://hmcl.net/`
- Releases page: `https://github.com/HMCL-dev/HMCL/releases`
- macOS arm64 guide: `https://docs.hmcl.net/downloads/macos/arm64.html`

### PCL II

- Official website: `https://pcl2.aoe.top/`
- Note: the exam wording mentions PCL II, but our macOS test environment uses HMCL as the launcher while preserving the same client-to-server verification goal.

## Verification Matrix

| Requirement | Command or action | Evidence file |
| --- | --- | --- |
| Compose deployment | `docker compose ps` | `screenshots/docker_compose_ps.png` |
| Minecraft startup | `docker logs minecraft` | `screenshots/logs_minecraft.png` |
| MySQL readiness | `docker logs mysql` | `screenshots/logs_mysql.png` |
| CoreProtect MySQL connection | `docker logs minecraft | grep -i coreprotect` | `screenshots/logs_coreprotect.png` |
| Docker DNS | `docker exec minecraft getent hosts mysql` | `screenshots/dns_resolution.png` |
| Client reachability | HMCL multiplayer server list | `screenshots/launcher_connection.png` |
| Gameplay evidence | join world and modify blocks | `screenshots/ingame_actions.png` |
| TCP handshake | Wireshark on `lo0`, filter `tcp.port == 25565` | `screenshots/wireshark_handshake.png` |
| CoreProtect schema | `SHOW TABLES;` | `screenshots/sql_show_tables.png` |
| Logged block actions | `SELECT * FROM co_block ORDER BY rowid DESC LIMIT 10;` | `screenshots/sql_select_co_block.png` |

## Evidence Guide

This section is organized to match the grading rubric. Each evidence item should include both a screenshot and a short explanation.

### Docker Logs

#### Minecraft Server Logs

Screenshot: `screenshots/logs_minecraft.png`  
Explanation: The startup logs confirm that the Paper server initialized correctly. The crucial `Done (Xs)!` message indicates the server is listening on TCP port `25565`. We can also observe that CoreProtect was successfully injected during the server boot process.

#### MySQL Logs

Screenshot: `screenshots/logs_mysql.png`  
Explanation: The MySQL logs show the full database bootstrap sequence, including initialization, temporary startup for schema creation, and the final server start. The key line is `ready for connections`, which confirms that MySQL is accepting client sessions. The same screenshot also shows the `X Plugin ready` message and the active `3306` listener, which together confirm that the container is healthy and ready to serve as CoreProtect's backend database. Because the service is already initialized when Minecraft starts, CoreProtect can connect without falling back to SQLite.

#### CoreProtect Connection Logs

Screenshot: `screenshots/logs_coreprotect.png`  
Explanation: This filtered log view focuses only on the successful CoreProtect-to-MySQL startup path. `HikariPool-1 - Starting...` and `HikariPool-1 - Start completed.` show that the JDBC connection pool was created correctly. The line `CoreProtect Community Edition has been successfully enabled!` confirms that the plugin finished initialization without reverting to its default local database mode. Finally, `Using MySQL for data storage.` proves that our edited `config.yml` is active and that CoreProtect is writing its audit data to the MySQL container.

### Server and Gameplay Verification

#### Docker Compose Status

Screenshot: `screenshots/docker_compose_ps.png`  
Explanation: The `docker compose ps` output lists both services in the same Compose project. The screenshot shows `minecraft` mapped to host port `25565` and `mysql` running in the same stack, which confirms that both containers are active and the Paper server is reachable from the host.

#### Client Connection

Screenshot: `screenshots/launcher_connection.png`  
Explanation: This combined screenshot documents both configuration and reachability. The top half shows that the launcher was configured with the exact address `localhost:25565`, which matches the port published by Docker Compose. The bottom half then confirms that the client can resolve the local server entry, receive a successful status response, and display an active player count. Together, the two views prove that the HMCL client can reach the Paper server through the host port exposed by the `minecraft` container.

#### In-Game Actions

Screenshot: `screenshots/ingame_actions.png`  
Explanation: This screenshot records the exact moment our player interacted with the world. We performed specific actions (placing and breaking blocks) to generate audit logs, which were then verified in the database in the following steps.

#### Docker DNS Resolution

Screenshot: `screenshots/dns_resolution.png`  
Explanation: Executing `getent hosts mysql` inside the `minecraft` container returns the internal bridge-network IP address of the database service. This confirms that Docker's embedded DNS server can resolve the hostname `mysql` to the correct container without any manual `/etc/hosts` entry. That behavior is only guaranteed because both services share the custom bridge network `mineops-net`. As a result, CoreProtect can safely use `mysql` as its database host in `config.yml`.

### Wireshark Analysis

Display filter used: `tcp.port == 25565`

#### TCP 3-Way Handshake

Screenshot: `screenshots/wireshark_handshake.png`  
Explanation: The screenshot shows the complete TCP three-way handshake on the loopback interface. Packet `70293` is the client `SYN` from ephemeral port `60916` to server port `25565`, packet `70294` is the server `SYN-ACK`, and packet `70295` is the final client `ACK`. Because the test runs through `localhost`, both source and destination IPs appear as `127.0.0.1`, while the port numbers identify the client and server roles.

#### Why Minecraft Uses TCP

Minecraft Java Edition utilizes TCP to ensure that every packet (world data, movement, and interactions) is delivered reliably and in the correct order. Unlike UDP, TCP handles packet loss and retransmission, which is vital for maintaining game state consistency between the server and the client.

### Database Verification

#### Show CoreProtect Tables

Run:
```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SHOW TABLES;"
```

Screenshot: `screenshots/sql_show_tables.png`  
Explanation: The database query confirms that CoreProtect has successfully initialized its schema in MySQL. The screenshot includes `co_block` for block placement and break events, `co_user` for player identity mapping, and `co_session` for login or session history, which are the key tables required by the rubric.

#### Query Logged Block Actions

Run:
```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SELECT * FROM co_block ORDER BY rowid DESC LIMIT 10;"
```

Screenshot: `screenshots/sql_select_co_block.png`  
Explanation: This query fetches the 10 most recent block actions from `co_block`. In the screenshot, `rowid` shows the newest records first, `time` stores the event timestamp, `user` identifies which player generated the event, `x`, `y`, and `z` show the world coordinates, and `action` distinguishes the logged block operation. These rows correspond to the in-game block placement and block breaking actions performed during testing, which proves that gameplay activity was successfully written into MySQL through CoreProtect.

## Bonus Evidence

The grading rubric offers up to `+10` bonus points. The repository reserves the following evidence files for that section.

| Bonus item | Command or source | Screenshot file |
| --- | --- | --- |
| Docker network inspection | `docker network inspect mineops-net` | `screenshots/bonus_network_inspect.png` |
| Additional Wireshark view | same capture, extra packet analysis | `screenshots/bonus_wireshark_extra.png` |
| Additional SQL: users | `SELECT * FROM co_user ORDER BY rowid DESC LIMIT 10;` | `screenshots/bonus_sql_co_user.png` |
| Additional SQL: sessions | `SELECT * FROM co_session ORDER BY rowid DESC LIMIT 10;` | `screenshots/bonus_sql_co_session.png` |

### Bonus Notes

- `bonus_network_inspect.png` should show both containers attached to `mineops-net` together with subnet and per-container IP information.
- `bonus_wireshark_extra.png` should highlight packet lengths, flags, or early Minecraft application traffic beyond the three-way handshake.
- `bonus_sql_co_user.png` should show player identity data.
- `bonus_sql_co_session.png` should show login or session-related rows.

### Docker Network Inspection

Screenshot: `screenshots/bonus_network_inspect.png`  
Explanation: The network inspection output shows that both `minecraft` and `mysql` are attached to the same named bridge network `mineops-net`. It also exposes the subnet and the per-container IP assignments, which explains why Docker DNS resolution works and why the Minecraft container can reach MySQL by service name.

### Additional Wireshark View

Screenshot: `screenshots/bonus_wireshark_extra.png`  
Explanation: This second Wireshark view goes beyond the three-way handshake and shows the follow-up TCP exchange after the connection is established. The packet list highlights how application traffic continues over the same TCP session with `PSH, ACK` and `ACK` packets, which is consistent with Minecraft's reliable request-response communication model.

### Additional SQL Query: `co_user`

Screenshot: `screenshots/bonus_sql_co_user.png`  
Explanation: The `co_user` table stores player identities and other actor names known to CoreProtect. The screenshot proves that the plugin is not only logging block events but is also maintaining the supporting identity mapping needed to interpret those events correctly.

### Additional SQL Query: `co_session`

Screenshot: `screenshots/bonus_sql_co_session.png`  
Explanation: The `co_session` table records player login and logout activity together with world and coordinate information. These rows complement the `co_block` evidence by proving that CoreProtect also tracked session-level player activity during the same test workflow.

## Git Collaboration

Both students contributed to the repository through student-specific working branches and then merged the final result into `master`.

- Elvis worked under `2023905417` with Git identity `Elvis <2023905417@chd.edu.cn>`.
- Eloise worked under `2023900907` with Git identity `Eloise <2023900907@chd.edu.cn>`.
- Commit messages were written in English to keep the history readable during grading.
- The final branch combines infrastructure work, documentation updates, screenshot evidence, and bonus evidence from both contributors.
- A `git shortlog -sne master` check confirms that both students appear in the repository history with their final exam Git identities.
- Earlier setup commits created before the final identity cleanup remain visible in history, but the final submission work is clearly attributable to both team members.

## Final Submission Checklist

- `mineserver/docker-compose.yml` defines both `minecraft` and `mysql` in the same Compose project.
- `mineserver/.gitignore` excludes plugin binaries such as `plugins/*.jar`.
- `mineserver/plugins/CoreProtect/config.yml` is committed with MySQL settings.
- `mineserver/logs/minecraft.log` and `mineserver/logs/mysql.log` are included as exported runtime logs.
- Required evidence screenshots are stored in `mineserver/screenshots/` using the rubric file names.
- Bonus screenshots are included for Docker network inspection, extra Wireshark analysis, and additional SQL queries.
- `CoreProtect.jar` is required locally for execution but is intentionally not committed.
- The final English report is this file: `mineserver/README.md`.
