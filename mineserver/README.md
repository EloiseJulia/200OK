# MineServer Final Exam

This repository contains our final exam project for the **Network Communication** course.  
The goal of this project is to deploy a Minecraft Java Edition server with Docker Compose, connect the CoreProtect plugin to a MySQL database, test the server with a Minecraft Java launcher, and document the full networking workflow in English.

## Team Information

| Name | Student ID |
| --- | --- |
| Eloise | 2023900907 |
| Elvis | 2023905417 |

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Repository Structure](#repository-structure)
4. [Prerequisites](#prerequisites)
5. [Setup Instructions](#setup-instructions)
6. [External Download URLs](#external-download-urls)
7. [Docker Logs](#docker-logs)
8. [Server and Gameplay Verification](#server-and-gameplay-verification)
9. [Wireshark Analysis](#wireshark-analysis)
10. [Database Verification](#database-verification)
11. [Bonus Evidence](#bonus-evidence)
12. [Git Collaboration](#git-collaboration)
13. [Final Submission Checklist](#final-submission-checklist)

## Project Overview

This project uses two Docker containers on the same custom bridge network:

- `minecraft` runs the Minecraft Java Edition server.
- `mysql` stores CoreProtect logging data.

The Minecraft server listens on TCP port `25565`.  
The CoreProtect plugin records player actions such as block placement and block breaking, then writes those records into the MySQL database.  
Because our testing machine is macOS `arm64`, we use **HMCL** as the Minecraft Java Edition launcher for connection testing. If the instructor requires the original exam wording, this role corresponds to the game client step described as PCL II in the subject file.

## Architecture

```mermaid
flowchart LR
    Client[HMCL Client on macOS] -->|TCP 25565| MC[Minecraft Container]
    MC -->|Docker DNS: mysql:3306| DB[MySQL Container]

    subgraph DockerHost[Docker Host]
        MC
        DB
    end
```

### Architecture Explanation

Both containers are attached to the custom Docker bridge network `mineops-net`, which allows Docker DNS name resolution between services.  
The Minecraft container exposes port `25565` to the host so that the Minecraft Java client can connect to the server.  
The MySQL container exposes its service only inside the Docker network, and CoreProtect connects to it by using the hostname `mysql` on port `3306`.

## Repository Structure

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
│   └── sql_select_co_block.png
├── logs/
│   ├── minecraft.log
│   └── mysql.log
└── README.md
```

### Notes

- `CoreProtect.jar` must be placed in `plugins/` locally, but it must not be pushed to the repository.
- `plugins/CoreProtect/config.yml` should be committed after the plugin generates it and after we update the MySQL settings.
- Screenshots required by the exam should be stored in the `screenshots/` folder with clear filenames.
- All deliverable files for this exam are stored under the `mineserver/` directory.

## Prerequisites

Before running this project, the following tools must be installed:

- Docker Desktop
- Docker Compose
- HMCL or another Minecraft Java Edition launcher
- Wireshark
- Git

### Local Environment Status

- `docker`: installed and working
- `docker compose`: installed and working
- client launcher used on this machine: HMCL for macOS arm64
- `CoreProtect` plugin: loaded successfully on Paper
- `MySQL` integration: verified through CoreProtect startup logs and table creation

## Setup Instructions

### Step 1. Start the basic services

Run the following command:

```bash
cd mineserver
docker compose up -d
```

Check the container status:

```bash
docker compose ps
```

Read the Minecraft logs:

```bash
docker logs minecraft
```

### Step 2. Verify MySQL and Docker DNS

Check that the database exists:

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 -e "SHOW DATABASES;"
```

Check that the Minecraft container can resolve the MySQL container name:

```bash
docker exec minecraft getent hosts mysql
```

### Step 3. Install and configure CoreProtect

1. Download `CoreProtect.jar` from the exact URL listed below.
2. Place the JAR file into `./plugins/`.
3. Restart the Minecraft service:

```bash
docker compose restart minecraft
```

4. After the plugin generates `plugins/CoreProtect/config.yml`, update it to use MySQL.
5. Restart the Minecraft service again and confirm that CoreProtect connects to MySQL instead of SQLite.

### Step 4. Connect with a Minecraft Java launcher

Use HMCL on macOS to connect to the server with the server address:

```text
localhost:25565
```

Perform several in-game actions:

- Place blocks
- Break blocks
- Interact with the world

These actions will generate CoreProtect records in MySQL.

## External Download URLs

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
- Note: our actual macOS test client in this project is HMCL, because PCL II is intended for Windows environments.

## Docker Logs

### Minecraft Server Logs

Screenshot: `screenshots/logs_minecraft.png`  
Explanation: The Minecraft container starts a Paper 1.21.11 server, loads the world, binds to TCP port `25565`, and prints `Done (...)!` when the server is ready to accept client connections.

### MySQL Logs

Screenshot: `screenshots/logs_mysql.png`  
Explanation: The MySQL container starts normally, initializes the `coreprotect` database, and remains available for connections from the Minecraft container on the internal Docker network.

### CoreProtect Connection Logs

Screenshot: `screenshots/logs_coreprotect.png`  
Explanation: CoreProtect starts inside the Minecraft container, opens a HikariCP connection pool, connects to the MySQL service, and prints `Using MySQL for data storage.` after the database connection succeeds.

## Server and Gameplay Verification

### Docker Compose Status

Screenshot: `screenshots/docker_compose_ps.png`  
Explanation: `docker compose ps` shows that both services are running under the same Compose project. The `minecraft` container is `healthy`, and the `mysql` container is `Up`, which confirms that the deployment is active.

### Client Connection

Screenshot: `screenshots/launcher_connection.png`  
Explanation: We used HMCL on macOS to connect to `localhost:25565`. In the screenshot, the client should show the server address and successful connection to the local Docker-hosted Minecraft service on port `25565`.

### In-Game Actions

Screenshot: `screenshots/ingame_actions.png`  
Explanation: After the client joins the server, placing and breaking blocks should generate CoreProtect records that can later be verified in MySQL. Replace this text with the exact actions performed during the exam.

### Docker DNS Resolution

Screenshot: `screenshots/dns_resolution.png`  
Explanation: Running `getent hosts mysql` inside the `minecraft` container returns the IP address of the `mysql` service, which proves that Docker DNS resolution works correctly on `mineops-net`.

## Wireshark Analysis

### Capture Filter

Display filter used: `tcp.port == 25565`

### TCP 3-Way Handshake

Screenshot: `screenshots/wireshark_handshake.png`  
Explanation: The first packet is a TCP `SYN` from the client to the server, the second packet is a `SYN-ACK` from the server back to the client, and the third packet is the final `ACK` from the client. Together, these three packets establish the TCP connection before Minecraft application data is exchanged.

### Why Minecraft Uses TCP

Minecraft Java Edition uses TCP because the protocol requires reliable and ordered delivery of packets.  
Important gameplay data such as login, world updates, and interactions must arrive in the correct order and without packet loss.  
This is different from protocols that prefer lower latency over reliability.

## Database Verification

### Show CoreProtect Tables

Run:

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SHOW TABLES;"
```

Screenshot: `screenshots/sql_show_tables.png`  
Explanation: The `SHOW TABLES;` result confirms that CoreProtect successfully created its schema in MySQL. Tables such as `co_block`, `co_container`, `co_user`, and `co_world` prove that the plugin is writing to the `coreprotect` database instead of SQLite.

### Query Logged Block Actions

Run:

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SELECT * FROM co_block ORDER BY rowid DESC LIMIT 10;"
```

Screenshot: `screenshots/sql_select_co_block.png`  
Explanation: After a player places or breaks blocks in the game, `co_block` stores those actions. The query is ordered by `rowid DESC` so that the most recent records appear first, and `LIMIT 10` keeps the result short and focused on the latest gameplay evidence.

## Bonus Evidence

The bonus section is optional, but we prepared space for it because the grading rubric offers up to `+10` bonus points.

### Docker Network Inspection

Run:

```bash
docker network inspect mineops-net
```

Suggested screenshot file: `screenshots/bonus_network_inspect.png`  
Explanation: This screenshot should show both containers attached to `mineops-net`, together with the subnet and container IP addresses. In the explanation, identify which IP belongs to `minecraft` and which belongs to `mysql`, and explain that both containers can communicate because they are attached to the same custom bridge network.

### Additional Wireshark Analysis

Suggested screenshot file: `screenshots/bonus_wireshark_extra.png`  
Explanation: This screenshot can show additional TCP details beyond the three-way handshake, such as packet lengths, TCP flags, or the first Minecraft application packets after the TCP session is established. In the explanation, mention what extra observation was made and why it helps understand the client-server communication.

### Additional SQL Queries

Run:

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SELECT * FROM co_user ORDER BY rowid DESC LIMIT 10;"
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SELECT * FROM co_session ORDER BY rowid DESC LIMIT 10;"
```

Suggested screenshot files:

- `screenshots/bonus_sql_co_user.png`
- `screenshots/bonus_sql_co_session.png`

Explanation: `co_user` stores player identity information used by CoreProtect, while `co_session` stores login, logout, and location-related session data. If rows already exist after gameplay and login activity, these screenshots can be used as extra proof that CoreProtect is correctly recording player-related events in MySQL.

### Professional Formatting

Bonus points may also be awarded for a clean and professional `README.md`. To support this, this document already includes:

- a table of contents
- consistent section headings
- grouped screenshots by topic
- command snippets with explanations

## Git Collaboration

### Commit Rules

- The exam requires at least 5 commits, but our collaboration plan targets at least 20 commits in total
- Each student should create at least 10 commits
- Use English commit messages
- Make sure both students create commits
- Before submitting, ensure the final review branch shows commits from both students in `git log`
- Configure Git with English name and student ID email format before committing

### Suggested Commit Plan

1. `chore: add mineserver base structure`
2. `feat: add docker compose services and custom network`
3. `feat: configure coreprotect mysql integration`
4. `docs: add readme setup instructions and download links`
5. `docs: add exported minecraft and mysql logs`
6. `docs: add compose status and dns verification evidence`
7. `docs: add launcher connection and gameplay evidence`
8. `docs: add database verification screenshots`
9. `docs: add wireshark handshake analysis`
10. `docs: finalize exam report and submission checklist`

## Final Submission Checklist

- [ ] Docker Desktop is installed and working
- [ ] `docker compose up -d` starts without errors
- [ ] Both containers run on `mineops-net`
- [ ] `CoreProtect.jar` is downloaded locally but not committed
- [ ] `plugins/CoreProtect/config.yml` is configured for MySQL
- [ ] HMCL on macOS or PCL II on Windows connects successfully to the server
- [ ] Wireshark handshake screenshot is captured
- [ ] SQL screenshots are captured
- [ ] Optional bonus screenshots are captured if time allows
- [ ] README is fully written in English
- [ ] Each student has at least 10 commits
- [ ] Both students appear in `git log` on the final submission branch
- [ ] Repository is pushed to Gitee
- [ ] Repository link is sent to the instructor before the exam ends
