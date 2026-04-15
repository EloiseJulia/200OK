# 📦 Minecraft — Repository Structure & Conventions

---

## Expected Repository Structure

```
mineserver/
├── .gitignore
├── docker-compose.yml
├── plugins/
│   ├── CoreProtect.jar              ← NOT pushed (ignored by .gitignore)
│   └── CoreProtect/
│       └── config.yml              ← CoreProtect configuration (pushed)
├── screenshots/
│   ├── docker_compose_ps.png
│   ├── logs_minecraft.png
│   ├── logs_mysql.png
│   ├── logs_coreprotect.png
│   ├── dns_resolution.png
│   ├── pcl2_connection.png
│   ├── ingame_actions.png
│   ├── wireshark_handshake.png
│   ├── sql_show_tables.png
│   └── sql_select_co_block.png
├── logs/
│   ├── minecraft.log
│   └── mysql.log
└── README.md
```

> 📌 You may add more screenshots if needed (e.g. for bonus points). Use descriptive filenames.

---

## Repository Setup

Each pair must create a **shared Gitee repository** with both students added as members (Developer role or above).

> ⚠️ Both students must configure Git with their **English name** and **student ID** before committing:
> 
> ```bash
> git config user.name "Firstname Lastname"
> git config user.email "studentID@example.com"
> ```
> 
> Example:
> 
> ```bash
> git config user.name "Zhang Wei"
> git config user.email "2023001234@chd.edu.cn"
> ```
> 
> This ensures that `git log` clearly identifies who authored each commit.

---

## `.gitignore`

> ### 🚫 DO NOT PUSH BINARIES TO YOUR REPOSITORY
> 
> The following files must **never** be committed or pushed to Gitee:
> 
> - **`CoreProtect.jar`** — the plugin JAR file
> - **PCL II** — the Minecraft client application and any related files
> 
> Both are external tools that must be **downloaded from the internet**. Your `README.md` must document the **exact download URL** for each one, so that anyone cloning your repository can obtain them independently.
> 
> **Pushing any of these files will result in a point deduction.**

Your `.gitignore` must contain at minimum:

```
plugins/*.jar
```

This prevents the `CoreProtect.jar` file from being pushed to Gitee.

---

## Commit Conventions

### Rules

- **Minimum 5 commits** — one per step of the exam.
- **Both team members must commit.** The Git log must show contributions from both students.
- **All commit messages must be in English.**
- **Commit messages must be descriptive.** They should explain _what_ was done, not just state that something changed.

### Format

Use this format for your commit messages:

```
<type>: <short description>
```

Where `<type>` is one of:

| Type    | When to use                                    |
| ------- | ---------------------------------------------- |
| `feat`  | Adding a new feature or configuration          |
| `fix`   | Fixing a bug or correcting a mistake           |
| `docs`  | Adding or updating documentation               |
| `chore` | Maintenance tasks (e.g. updating `.gitignore`) |

### Examples

| ✅ Good                                              | ❌ Bad      |
| --------------------------------------------------- | ---------- |
| `feat: add minecraft service to docker-compose`     | `update`   |
| `feat: add mysql service with coreprotect database` | `fix`      |
| `feat: configure coreprotect to use mysql`          | `stuff`    |
| `docs: add wireshark analysis to readme`            | `done`     |
| `chore: add .gitignore for plugin jars`             | `asdf`     |
| `feat: add wireshark and sql screenshots`           | `commit 3` |

### Expected Git History (example)

```
$ git log --oneline
a1b2c3d docs: finalize readme with all screenshots and explanations
e4f5g6h feat: add gameplay and wireshark screenshots
i7j8k9l feat: configure coreprotect to use mysql
m0n1o2p feat: add mysql service with custom network
q3r4s5t chore: init project with docker-compose and .gitignore
```

---

## Submission

1. Push all your work to Gitee.
2. Verify that both students appear in `git log`.
3. **Send your repository link to your instructor before the end of the exam.**

> ⚠️ **No link = no grade.** Do not wait until the last minute to push and submit.
