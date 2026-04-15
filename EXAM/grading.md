# 🎯 MineServer — Grading Rubric

**Total: 100 points (+10 bonus)**

---

## 1. Docker Compose & Infrastructure (25 points)

| Criteria                                                | Points | Details                                                                                                                          |
| ------------------------------------------------------- | ------ | -------------------------------------------------------------------------------------------------------------------------------- |
| `docker-compose.yml` is valid and starts without errors | 5      | `docker compose up -d` runs cleanly                                                                                              |
| Custom bridge network `mineops-net` is defined and used | 5      | Both services attached to the same custom network                                                                                |
| Minecraft service is correctly configured               | 5      | Correct image, environment variables (`EULA`, `TYPE=PAPER`, `ONLINE_MODE`, `MODE`), port `25565` exposed, plugins volume mounted |
| MySQL service is correctly configured                   | 5      | Correct image, environment variables, named volume for `/var/lib/mysql`, `--mysql-native-password=ON` command                    |
| `depends_on` and `container_name` are properly set      | 5      | Minecraft depends on MySQL, both containers have explicit names                                                                  |

---

## 2. CoreProtect & Database Integration (20 points)

| Criteria                                                    | Points | Details                                                                                 |
| ----------------------------------------------------------- | ------ | --------------------------------------------------------------------------------------- |
| Plugins volume is correctly mounted in `docker-compose.yml` | 4      | `./plugins:/data/plugins` bind mount present, README mentions where to download the JAR |
| `config.yml` is correctly edited for MySQL                  | 5      | `use-mysql: true`, correct host (`mysql`), port, database, credentials                  |
| CoreProtect connects to MySQL successfully                  | 5      | Server logs show successful MySQL connection (no SQLite fallback)                       |
| CoreProtect tables exist in the database                    | 3      | `SHOW TABLES;` returns `co_block`, `co_user`, `co_session`, etc.                        |
| SQL query returns logged player actions                     | 3      | `SELECT * FROM co_block` returns rows matching in-game actions                          |

---

## 3. Documentation — `README.md` (45 points)

> 📌 Every section below must include **screenshots AND written explanations**. A screenshot without explanation or an explanation without screenshot receives **half credit** for that criteria.

### 3.1 — Project Overview & Architecture (10 points)

| Criteria                    | Points | Details                                                                                           |
| --------------------------- | ------ | ------------------------------------------------------------------------------------------------- |
| Written entirely in English | 2      | No sections in Chinese or other languages                                                         |
| Project overview paragraph  | 2      | Clearly explains what the project does, which technologies are used, and what the goal is         |
| Architecture diagram        | 3      | Text-based (ASCII/Mermaid) showing containers, network, ports, volumes, and client connection     |
| Architecture explanation    | 3      | Paragraph explaining what each container does, how they communicate, which ports are used and why |

### 3.2 — Setup Instructions (5 points)

| Criteria                         | Points | Details                                                                                                                                           |
| -------------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Reproducible setup instructions  | 3      | Step-by-step: someone can clone the repo and get the stack running                                                                                |
| Download URLs for external tools | 2      | README includes the **exact URL** for downloading **CoreProtect.jar** and **the launcher (PCL II or HMCL)** — neither should be in the repository |

### 3.3 — Docker Logs — Screenshots & Explanations (8 points)

| Criteria                    | Points | Details                                                                                                                          |
| --------------------------- | ------ | -------------------------------------------------------------------------------------------------------------------------------- |
| Minecraft server logs       | 3      | Screenshot showing successful startup (`Done`) + explanation of what the log lines mean (port, CoreProtect loaded, server ready) |
| MySQL logs                  | 2      | Screenshot showing MySQL ready + explanation of how you know it accepts connections                                              |
| CoreProtect connection logs | 3      | Screenshot of `grep coreprotect` output + explanation confirming MySQL is used (not SQLite)                                      |

### 3.4 — Server & Gameplay — Screenshots & Explanations (8 points)

| Criteria                   | Points | Details                                                                                             |
| -------------------------- | ------ | --------------------------------------------------------------------------------------------------- |
| `docker compose ps` output | 2      | Screenshot + explanation of container statuses, exposed ports                                       |
| Launcher connection        | 2      | Screenshot of server list or in-game view + explanation of address/port used                        |
| In-game actions            | 2      | Screenshot showing blocks placed/broken + explanation of what was done to generate CoreProtect data |
| DNS resolution proof       | 2      | Screenshot of `getent hosts mysql` from the Minecraft container + explanation of Docker DNS         |

### 3.5 — Wireshark Analysis — Screenshots & Explanations (8 points)

| Criteria                              | Points | Details                                                           |
| ------------------------------------- | ------ | ----------------------------------------------------------------- |
| Capture filtered on port `25565`      | 1      | Correct display filter applied                                    |
| TCP 3-way handshake screenshot        | 3      | Screenshot clearly shows the SYN → SYN-ACK → ACK packets          |
| Written explanation of the handshake  | 2      | Identifies client/server IPs, explains the purpose of each packet |
| Explanation of why Minecraft uses TCP | 2      | Mentions reliable, ordered delivery vs UDP (Bedrock Edition)      |

### 3.6 — Database Verification — Screenshots & Explanations (6 points)

| Criteria                              | Points | Details                                                                                           |
| ------------------------------------- | ------ | ------------------------------------------------------------------------------------------------- |
| `SHOW TABLES;` output                 | 2      | Screenshot + explanation of what each table stores (at least `co_block`, `co_user`, `co_session`) |
| `SELECT * FROM co_block` query result | 4      | Screenshot + explanation of the columns and how they match the in-game actions performed          |

---

## 4. Git History & Collaboration (10 points)

| Criteria                                         | Points | Details                                                                                                                  |
| ------------------------------------------------ | ------ | ------------------------------------------------------------------------------------------------------------------------ |
| Minimum 5 commits (one per step)                 | 3      | Git log shows at least 5 distinct commits                                                                                |
| Commit messages are meaningful                   | 3      | Descriptive messages (e.g. `feat: add MySQL service`) — not `update`, `fix`, `asdf`                                      |
| Both team members have commits                   | 2      | Git log shows contributions from both students, with **English name** and **student ID** in `user.name` and `user.email` |
| `.gitignore` prevents binaries from being pushed | 2      | `plugins/*.jar` in `.gitignore`, neither `CoreProtect.jar` nor launcher files present in the repository                  |

---

## 5. Bonus (up to +10 points)

| Criteria                                                      | Points | Details                                                                             |
| ------------------------------------------------------------- | ------ | ----------------------------------------------------------------------------------- |
| `docker network inspect mineops-net` screenshot + explanation | +3     | Shows both containers on the network, explains subnet and IP assignments            |
| Additional Wireshark analysis beyond the handshake            | +3     | Identifies Minecraft protocol packets, analyzes packet sizes, or explains TCP flags |
| Clean and professional README formatting                      | +2     | Table of contents, consistent heading style, well-organized screenshots             |
| Additional SQL queries with explanations                      | +2     | Queries beyond `co_block` (e.g. `co_session`, `co_user`) with explanations          |

---

## Summary

| Category                           | Points               |
| ---------------------------------- | -------------------- |
| Docker Compose & Infrastructure    | /25                  |
| CoreProtect & Database Integration | /20                  |
| Documentation — `README.md`        | /45                  |
| Git History & Collaboration        | /10                  |
| Bonus                              | +10                  |
| **Total**                          | **/100 (+10 bonus)** |

---

## ⚠️ Penalties

The following will result in point deductions at the instructor's discretion:

- **Binary files pushed to the repository** (`CoreProtect.jar`, launcher client, or any other binary/executable) → **up to -10 points**
- **Missing download URLs** in README for CoreProtect and/or the launcher
- README not written in English
- Commit messages not in English
- Only one student has commits in the Git history
- Screenshots without any written explanation
- Evidence of AI-generated documentation (copy-paste without understanding)
- Repository link not submitted before the end of the exam → **automatic 0/100**
