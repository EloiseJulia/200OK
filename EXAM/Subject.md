# 🧱 MineServer — Deploy, Connect, Document

**Course:** Networking & Communications — Final Exam  
**Format:** Pairs (2 students)  
**Submission:** Gitee repository — each pair creates a shared repository with both students as members. **Send your repository link to your instructor before the end of the exam.**

> 📌 See **GRADING.md** for the detailed grading rubric (/100) and **REPO_STRUCTURE.md** for the expected repository layout and commit conventions.

---

## 📋 Overview

You will deploy a **Minecraft Java Edition server** using Docker Compose, connect it to a **MySQL database** through the **CoreProtect** plugin, and test the full setup using **PCL II** as your game client.

Your work must be **documented in English**, and your **Git history must reflect your progress** at each step.

### Stack

| Service     | Image                   | Role                             |
| ----------- | ----------------------- | -------------------------------- |
| `minecraft` | `itzg/minecraft-server` | Minecraft Java Edition server    |
| `mysql`     | `mysql:8`               | Database for CoreProtect logging |

### Plugin

| Plugin          | Purpose                                                                 |
| --------------- | ----------------------------------------------------------------------- |
| **CoreProtect** | Logs all player actions (blocks placed/broken, interactions) into MySQL |

> 📌 **All services must run on the same custom Docker bridge network.**

---

## 🧰 Prerequisites

Before starting this exam, make sure you are comfortable with the following concepts and tools.

### Networking Concepts

- **TCP 3-way handshake** — SYN, SYN-ACK, ACK: how a reliable connection is established between a client and a server.
- **Ports** — What a port number represents, the difference between well-known ports and custom ports (e.g. `25565`, `3306`).
- **DNS resolution** — How a hostname is translated into an IP address. In this exam, Docker provides its own internal DNS for container name resolution.
- **Client-server model** — How a client (PCL II) initiates a connection to a server (Minecraft) and exchanges data over TCP.

### Docker & Docker Compose

- **Images vs Containers** — An image is a blueprint, a container is a running instance.
- **`docker compose up -d`** — Start services in detached mode.
- **`docker compose down`** — Stop and remove containers (required when changing volumes or networks in the Compose file).
- **`docker compose restart <service>`** — Restart a running container without recreating it (does **not** apply changes to volumes or networks).
- **`docker logs <container>`** — Read the standard output of a container. This is your **primary debugging tool**.
- **`docker exec -it <container> <command>`** — Run a command inside a running container.
- **Custom bridge networks** — Containers on the same custom network can resolve each other by service name. This does **not** work on the default bridge network.
- **Named volumes** — Persist data across container restarts (e.g. database files).
- **Bind mounts** — Map a local folder into a container (e.g. `./plugins:/data/plugins`).

### Tools Installed on Your Machine

| Tool                                    | Purpose                                                               |
| --------------------------------------- | --------------------------------------------------------------------- |
| **Docker & Docker Compose**             | Container orchestration                                               |
| **PCL II**                              | Minecraft Java Edition launcher (client) — download from the internet |
| **Wireshark**                           | Network traffic capture and analysis                                  |
| **Git**                                 | Version control                                                       |
| **A text editor** (VS Code, nano, vim…) | Editing YAML and config files                                         |

> 💡 If any of these tools are missing or not working on your machine, **notify your instructor immediately** — do not waste exam time on installation issues.

> ### 🚫 DO NOT PUSH BINARIES TO YOUR REPOSITORY
> 
> The following files must **never** be committed or pushed to Gitee:
> 
> - **`CoreProtect.jar`** — the plugin JAR file
> - **PCL II** — the Minecraft client application and any related files
> 
> Both must be **downloaded from the internet** by each student. In your `README.md`, you **must document** the exact URL where you downloaded each one.
> 
> Your `.gitignore` must prevent JAR files from being tracked. See **REPO_STRUCTURE.md** for details.

---

## Step 1 — Project Setup & Basic Compose

### Goal

Create a `docker-compose.yml` that starts a Minecraft server on a custom bridge network.

### Instructions

1. Create your project folder and initialize a Git repository.

2. Create a `.gitignore` file containing:
   
   ```
   plugins/*.jar
   ```

3. Create a `docker-compose.yml` with the following:
   
   - A custom bridge network named `mineops-net`.
   
   - A service `minecraft` using the image `itzg/minecraft-server`.
   
   - Set `container_name: minecraft` so you can reference it easily in commands.
   
   - Key environment variables:
     
     | Variable      | Value      | Why                                   |
     | ------------- | ---------- | ------------------------------------- |
     | `EULA`        | `TRUE`     | Accept Minecraft EULA (required)      |
     | `TYPE`        | `VANILLA`  | Standard server                       |
     | `MODE`        | `creative` | Easier for testing                    |
     | `ONLINE_MODE` | `FALSE`    | Allow non-premium clients like PCL II |
     | `MAX_PLAYERS` | `5`        | Keep it light                         |
   
   - Expose port `25565` on the host.
   
   - Mount a local folder for plugins: `./plugins:/data/plugins` (you will use this in Step 3).
   
   - Attach the service to `mineops-net`.

4. Start the stack:
   
   ```bash
   docker compose up -d
   ```

5. Check the logs:
   
   ```bash
   docker logs minecraft
   ```

> 💡 Wait until you see a line like `Done (Xs)! For help, type "help"` — this means the server is ready.

### ✅ Checkpoint

- [ ] `docker compose ps` shows the `minecraft` container running.
- [ ] `docker logs` confirms server startup.
- [ ] **Commit** with a meaningful message.

---

## Step 2 — Add MySQL & Networking

### Goal

Add a MySQL service to your Compose stack on the same network. Verify the database is accessible from the Minecraft container.

### Instructions

1. Add a `mysql` service to `docker-compose.yml` with `container_name: mysql`:
   
   | Variable              | Value         |
   | --------------------- | ------------- |
   | `MYSQL_ROOT_PASSWORD` | `mineops2025` |
   | `MYSQL_DATABASE`      | `coreprotect` |
   | `MYSQL_USER`          | `mineops`     |
   | `MYSQL_PASSWORD`      | `mineops2025` |
   
   - Use a named volume (e.g. `mysql-data`) mounted to `/var/lib/mysql` for data persistence.
   
   - Add the following `command` to force compatibility with Java plugins:
     
     ```yaml
     command: --mysql-native-password=ON
     ```
   
   - Attach to `mineops-net`.

2. Add `depends_on: mysql` to the `minecraft` service so MySQL starts first.
   
   > ⚠️ `depends_on` only guarantees that the MySQL **container** has started — not that the database is **ready to accept connections**. If CoreProtect fails to connect in Step 3, simply restart the Minecraft server.

3. Restart the stack:
   
   ```bash
   docker compose down
   docker compose up -d
   ```

4. Verify MySQL is running and the database exists:
   
   ```bash
   docker exec -it mysql mysql -u mineops -pmineops2025 -e "SHOW DATABASES;"
   ```
   
   You should see `coreprotect` in the list.

5. Verify network connectivity between containers:
   
   ```bash
   docker exec minecraft getent hosts mysql
   ```
   
   This should return the IP address of the `mysql` container, proving that Docker DNS resolution works on your custom network.

> 💡 On a custom bridge network, Docker provides a built-in DNS server that resolves service names to container IPs. This is why `mysql` works as a hostname — it would **not** work on the default bridge network.

### ✅ Checkpoint

- [ ] Both containers are running on `mineops-net`.
- [ ] `SHOW DATABASES;` lists `coreprotect`.
- [ ] `getent hosts mysql` returns an IP address from the `minecraft` container.
- [ ] **Commit.**

---

## Step 3 — CoreProtect Plugin

### Goal

Install the CoreProtect plugin and configure it to write player action logs into your MySQL database.

### Instructions

1. Download the `CoreProtect.jar` file from the internet and place it in your local `./plugins/` folder (the volume was already mounted in Step 1).
   
   > 🚫 **Do NOT push `CoreProtect.jar` to your repository.** It is already listed in `.gitignore`. In your `README.md`, you must include the **exact URL** where you downloaded the JAR file so that someone else can reproduce your setup.

2. Restart the Minecraft server to load the plugin:
   
   ```bash
   docker compose restart minecraft
   ```

3. Check the Minecraft logs for CoreProtect loading:
   
   ```bash
   docker logs minecraft | grep -i coreprotect
   ```
   
   > ⚠️ On first start, CoreProtect creates its config file but defaults to **SQLite**. You need to change it to MySQL.

4. Open `./plugins/CoreProtect/config.yml` and configure CoreProtect to use your MySQL database instead of SQLite.
   
   > 💡 **Hints:**
   > 
   > - You need to enable MySQL and provide the connection details (host, port, database name, username, password).
   > - Think about it: what hostname should you use to reach the MySQL container from the Minecraft container? Remember how Docker DNS works on a custom bridge network.
   > - The credentials and database name must match what you defined in your `docker-compose.yml` (Step 2).
   > - If you are unsure about the config format, read the comments inside `config.yml` — they explain each option.

5. Restart the Minecraft server again to apply the new configuration:
   
   ```bash
   docker compose restart minecraft
   ```

6. Check the logs to confirm CoreProtect is now using MySQL:
   
   ```bash
   docker logs minecraft | grep -i "coreprotect"
   ```
   
   You should see a message indicating a successful MySQL connection.
   
   > 💡 If you see a connection error, MySQL may not have been fully ready. Simply run `docker compose restart minecraft` again.

7. Verify tables were created in the database:
   
   ```bash
   docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect -e "SHOW TABLES;"
   ```
   
   You should see tables like `co_block`, `co_user`, `co_session`, etc.

### ✅ Checkpoint

- [ ] CoreProtect logs show successful MySQL connection.
- [ ] `SHOW TABLES;` lists CoreProtect tables.
- [ ] **Commit** (include the updated `config.yml`).

---

## Step 4 — PCL II Connection & Wireshark Capture

### Goal

Connect to your server using PCL II. Capture and analyze the TCP traffic with Wireshark.

### Instructions

#### 4.1 — Wireshark Capture

1. Open **Wireshark** on your machine.

2. Start a capture on the **loopback** interface:
   
   - On **Windows**: select `Npcap Loopback Adapter` or `Adapter for loopback traffic capture`.
   - On **Linux**: select `lo`.
   - On **macOS**: select `Loopback: lo0`.
   
   > ⚠️ Since both the client (PCL II) and the server (Docker) run on the same machine, traffic goes through the **loopback interface** — not your Ethernet or WiFi adapter.

3. Apply a display filter:
   
   ```
   tcp.port == 25565
   ```

#### 4.2 — Connect with PCL II

1. Open **PCL II** (downloaded from the internet — do **not** push the client to your repository).
2. In your `README.md`, include the **URL where you downloaded PCL II**.
3. Add a server with the address: `localhost:25565` (or your machine's local IP if connecting from another machine).
4. Connect and enter the game.

#### 4.3 — Generate Data

Once in-game:

- Place at least **5 blocks**.
- Break at least **5 blocks**.
- Move around the world.

This generates data that CoreProtect will log into MySQL.

#### 4.4 — Wireshark Analysis

1. Stop the Wireshark capture.
2. Find the **TCP 3-way handshake** (SYN → SYN-ACK → ACK) for the Minecraft connection.
3. Take a **screenshot** of the handshake.

> 💡 **Why TCP?** Minecraft Java Edition uses TCP for all client-server communication. This guarantees reliable, ordered delivery of game data — unlike UDP, which is used in Minecraft Bedrock Edition.

#### 4.5 — SQL Verification

Verify that your in-game actions were logged:

```bash
docker exec -it mysql mysql -u mineops -pmineops2025 coreprotect \
  -e "SELECT * FROM co_block ORDER BY rowid DESC LIMIT 10;"
```

Take a **screenshot** of the query result.

### ✅ Checkpoint

- [ ] Connected to the server via PCL II (screenshot).
- [ ] Wireshark screenshot showing the TCP 3-way handshake on port 25565.
- [ ] SQL query returns logged block actions (screenshot).
- [ ] **Commit** (include screenshots in a `screenshots/` folder).

---

## Step 5 — Documentation & Logs

### Goal

Write a complete `README.md` that documents your entire project. **The README must be written in English.** Every section must include **screenshots** and **written explanations** — screenshots without explanations or explanations without screenshots will receive partial credit.

> 📌 Your README should be written so that someone who has never seen this project can understand what it does, how it works, and how to reproduce it.

### Required Sections

Your `README.md` must contain the following:

#### 1. Project Overview

A short paragraph explaining what this project does, which technologies are used, and what the goal is.

#### 2. Architecture Diagram

A text-based diagram (ASCII or Mermaid) showing:

- The two containers (`minecraft`, `mysql`)
- The custom bridge network (`mineops-net`)
- Exposed ports
- Volume mounts
- How CoreProtect connects to MySQL
- Where the client (PCL II) connects

Example structure (you must create your own):

```
┌─────────────────────────────────────────────┐
│              mineops-net (bridge)            │
│                                             │
│  ┌─────────────┐      ┌─────────────┐      │
│  │  minecraft   │      │    mysql     │      │
│  │  :25565/tcp  │─────▶│  :3306/tcp  │      │
│  │  CoreProtect │      │  coreprotect│      │
│  └─────────────┘      └─────────────┘      │
│                                             │
└─────────────────────────────────────────────┘
        ▲
        │ TCP :25565
   ┌────┴─────┐
   │  PCL II  │
   │ (client) │
   └──────────┘
```

Write a paragraph **explaining the diagram**: what each container does, how they communicate, which ports are used and why.

#### 3. Setup Instructions

Step-by-step instructions to reproduce your deployment. Someone should be able to clone your repo and follow your instructions to get the full stack running. You **must** include:

- The **download URL** for `CoreProtect.jar`
- The **download URL** for **PCL II** (the Minecraft client)

> 🚫 Neither `CoreProtect.jar` nor PCL II should be in your repository. A reader must be able to download them independently using the URLs you provide.

#### 4. Docker Logs — Screenshots & Explanations

For **each container**, include:

- A **screenshot** of the Docker logs showing a successful startup.
- A **written explanation** (3–5 sentences) of what the logs tell you.

**Minecraft server logs:**

```bash
docker logs minecraft 2>&1 | tail -30 > logs/minecraft.log
```

Screenshot the output and explain: What does `Done (Xs)!` mean? How can you confirm CoreProtect loaded? How can you tell the server is listening on port `25565`?

**MySQL logs:**

```bash
docker logs mysql 2>&1 | tail -30 > logs/mysql.log
```

Screenshot the output and explain: How can you confirm MySQL started successfully? How do you know it is ready to accept connections?

**CoreProtect connection logs:**

```bash
docker logs minecraft | grep -i coreprotect
```

Screenshot the output and explain: How can you confirm CoreProtect is using MySQL and not SQLite? What information does CoreProtect log about its database connection?

Place the raw log files in a `logs/` folder and reference them in your README.

#### 5. Server & Gameplay — Screenshots & Explanations

Include the following screenshots with explanations:

- **`docker compose ps` output** — Screenshot showing both containers running. Explain the status, ports, and network.
- **PCL II server list** — Screenshot showing your server in the PCL II launcher. Explain the server address and port used.
- **In-game screenshot** — Screenshot of your player in the Minecraft world after placing/breaking blocks. Explain what actions you performed and why (to generate CoreProtect data).
- **DNS resolution proof** — Screenshot of `docker exec minecraft getent hosts mysql`. Explain what this output means and why Docker DNS works here.

#### 6. Wireshark Analysis — Screenshots & Explanations

- **Screenshot of the TCP 3-way handshake** (SYN → SYN-ACK → ACK) filtered on port `25565`.
- Write a paragraph (3–5 sentences) explaining:
  - Which IP is the client (PCL II) and which is the server (Minecraft)?
  - What does each packet in the handshake do (SYN, SYN-ACK, ACK)?
  - Why does Minecraft Java Edition use TCP instead of UDP?

#### 7. Database Verification — Screenshots & Explanations

Include the following with explanations:

- **`SHOW TABLES;` output** — Screenshot showing the CoreProtect tables in MySQL. Explain what each table stores (at least `co_block`, `co_user`, `co_session`).
- **`SELECT * FROM co_block` query result** — Screenshot showing logged player actions. Explain what the columns represent and how they match the actions you performed in-game.

### ✅ Checkpoint

- [ ] `README.md` is complete, in English, with all 7 sections.
- [ ] Every section contains both **screenshots** and **written explanations**.
- [ ] `screenshots/` folder contains all screenshots.
- [ ] `logs/` folder contains Docker log excerpts.
- [ ] **Final commit.**

---

## 📌 Submission

Before the end of the exam:

1. Make sure all your work is committed and pushed to Gitee.
2. Verify that both team members have commits in the Git history.
3. **Send your Gitee repository link to your instructor.**

> ⚠️ No submission link = no grade. Do not wait until the last minute.

---

Good luck, and have fun! 🎮
