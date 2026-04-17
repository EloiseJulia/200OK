# 队友部署说明

这份文档是给队友使用的中文部署说明，目的是让她在自己的电脑上也能把这次考试环境跑起来，并且知道哪些文件该提交、哪些文件不要提交。

重要提醒：

- 这次考试真正要交的项目文件都在 `mineserver/` 下
- 运行 `docker compose` 时，一定要先进入 `mineserver/`
- 不要在仓库根目录直接执行考试相关的 `docker compose`

## 1. 开始前先确认

请先确认本机已经安装：

- Docker Desktop
- Git
- HMCL 或其他 Minecraft Java Edition 启动器
- Wireshark

同时确认仓库里至少有这两个目录：

- `EXAM/`
- `mineserver/`

再注意一个关键点：

- `mineserver/plugins/CoreProtect.jar` 是本地需要的插件文件，但它被 `.gitignore` 忽略，不能提交到仓库
- 如果你在新电脑上 clone 之后发现这个 JAR 不在，请先把它补到 `mineserver/plugins/CoreProtect.jar`

## 2. 先配置你自己的 Git 身份

在提交之前，请先把 Git 身份设置成你自己的英文名和学号邮箱：

```bash
git config user.name "Your English Name"
git config user.email "yourStudentID@chd.edu.cn"
```

示例：

```bash
git config user.name "Firstname Lastname"
git config user.email "2023001234@chd.edu.cn"
```

这样老师查看 `git log` 时，能清楚看到每个 commit 是谁提交的。

## 3. 先看一下关键文件

这次部署主要依赖下面这些文件：

- `mineserver/docker-compose.yml`
- `mineserver/plugins/CoreProtect.jar`
- `mineserver/plugins/CoreProtect/config.yml`
- `mineserver/README.md`

当前 CoreProtect 连接 MySQL 的配置应该是：

```yaml
use-mysql: true
mysql-host: mysql
mysql-port: 3306
mysql-database: coreprotect
mysql-username: mineops
mysql-password: mineops2025
```

## 4. 启动服务

先进入项目目录，再启动容器：

```bash
cd mineserver
docker compose up -d
```

然后检查状态：

```bash
docker compose ps
```

期望结果：

- `minecraft` 最后会变成 `healthy`
- `mysql` 状态应该是 `Up`

如果 `minecraft` 还在启动中，等一会儿再执行一次 `docker compose ps`。

## 5. 检查日志

查看 Minecraft 日志：

```bash
docker logs --tail 160 minecraft
```

查看 MySQL 日志：

```bash
docker logs --tail 120 mysql
```

Minecraft 日志里理想情况下应该看到：

- Paper 服务端正常启动
- CoreProtect 成功加载
- `Using MySQL for data storage.`

## 6. 检查 Docker DNS 和数据库

先确认 Minecraft 容器能解析 MySQL 容器：

```bash
docker exec minecraft getent hosts mysql
```

正常情况下会返回 `mysql` 的内部容器 IP。

然后检查 CoreProtect 是否已经在 MySQL 中建表：

```bash
docker exec -i mysql mysql -u mineops -pmineops2025 coreprotect -e "SHOW TABLES;"
```

正常情况下你应该能看到：

- `co_block`
- `co_user`
- `co_world`
- `co_container`

这些表说明 CoreProtect 已经连上 MySQL，而不是还在用 SQLite。

## 7. 用 HMCL 连接服务器

启动 HMCL，然后连接：

```text
localhost:25565
```

进入服务器后，请做几次实际操作：

- 放置方块
- 破坏方块
- 与世界进行交互

这些操作会生成 CoreProtect 记录，后面 SQL 查询和截图都要用到。

## 8. 检查日志记录结果

完成游戏内操作后，执行：

```bash
docker exec -i mysql mysql -u mineops -pmineops2025 coreprotect -e "SELECT * FROM co_block LIMIT 20;"
```

如果查询结果为空：

- 确认你真的已经进入服务器
- 再放几个方块、再挖几个方块
- 等几秒钟
- 然后重新执行查询

## 9. 哪些文件要提交，哪些不要提交

应该提交：

- `mineserver/docker-compose.yml`
- `mineserver/plugins/CoreProtect/config.yml`
- `mineserver/logs/minecraft.log`
- `mineserver/logs/mysql.log`
- `mineserver/screenshots/...`
- `mineserver/README.md`

不要提交：

- `mineserver/plugins/CoreProtect.jar`
- 运行时自动生成的缓存和临时文件

## 10. 常见问题

### Docker 命令不能用

- 先打开 Docker Desktop
- 等 Docker 完全启动
- 再执行：

```bash
docker --version
docker compose version
```

### `CoreProtect.jar` 不见了

- 把 JAR 补回 `mineserver/plugins/CoreProtect.jar`
- 这个文件只放本地，不要提交

### Minecraft 一直不是 `healthy`

- 等 30 到 60 秒
- 再执行一次 `docker compose ps`
- 然后看：

```bash
docker logs --tail 160 minecraft
```

### CoreProtect 还是在用 SQLite

- 打开 `mineserver/plugins/CoreProtect/config.yml`
- 确认数据库字段和第 3 节里的配置完全一致
- 然后重启 Minecraft：

```bash
docker compose restart minecraft
```

### `co_block` 是空表

- 这通常说明还没有真实玩家行为被记录进去
- 先进去放方块、挖方块
- 再重新执行 SQL 查询

## 11. 建议提交分工

考试最低要求是至少 5 次 commit，但为了让两个人的贡献更清楚、记录更稳，建议按“每个人至少 10 次 commit”的节奏推进。

建议：

- 尽量不要直接使用 `git add .`
- 每次只 `git add` 这次要提交的具体文件
- 每个人先 `git pull` 一次，再开始自己的下一条 commit
- 目标是总共至少 20 次 commit，并且两个人都在 `git log` 里清楚出现

### Elvis 第 1 次提交

建议提交这些基础环境文件：

- `mineserver/.gitignore`
- `mineserver/docker-compose.yml`
- `mineserver/plugins/.gitkeep`
- `mineserver/plugins/CoreProtect/.gitkeep`
- `mineserver/logs/.gitkeep`
- `mineserver/screenshots/.gitkeep`

建议 commit message：

```bash
git commit -m "chore: add mineserver base structure"
```

建议使用：

```bash
git add mineserver/.gitignore
git add mineserver/docker-compose.yml
git add mineserver/plugins/.gitkeep
git add mineserver/plugins/CoreProtect/.gitkeep
git add mineserver/logs/.gitkeep
git add mineserver/screenshots/.gitkeep
git commit -m "chore: add mineserver base structure"
git push
```

### Eloise 第 1 次提交

建议提交文档骨架和说明文件：

- 删除仓库根目录旧的 `README.md`
- `mineserver/README.md`
- `EXAM/teammate_deployment_guide.md`

建议 commit message：

```bash
git commit -m "docs: add deployment guide and readme draft"
```

建议使用：

```bash
git add README.md
git add mineserver/README.md
git add EXAM/teammate_deployment_guide.md
git commit -m "docs: add deployment guide and readme draft"
git push
```

### Elvis 第 2 次提交

建议提交辅助脚本文件：

- `mineserver/scripts/start_services.sh`
- `mineserver/scripts/refresh_logs.sh`
- `mineserver/scripts/verify_exam.sh`

建议 commit message：

```bash
git commit -m "feat: add helper scripts for deployment checks"
```

建议使用：

```bash
git add mineserver/scripts/start_services.sh
git add mineserver/scripts/refresh_logs.sh
git add mineserver/scripts/verify_exam.sh
git commit -m "feat: add helper scripts for deployment checks"
git push
```

### Eloise 第 2 次提交

建议提交文档里和辅助脚本对应的说明更新：

- `mineserver/README.md`

建议 commit message：

```bash
git commit -m "docs: document helper scripts and setup flow"
```

建议使用：

```bash
git add mineserver/README.md
git commit -m "docs: document helper scripts and setup flow"
git push
```

### Elvis 第 3 次提交

建议提交 CoreProtect 和数据库验证相关文件：

- `mineserver/plugins/CoreProtect/config.yml`
- `mineserver/logs/minecraft.log`
- `mineserver/logs/mysql.log`

建议 commit message：

```bash
git commit -m "feat: configure coreprotect mysql integration"
```

建议使用：

```bash
git add mineserver/plugins/CoreProtect/config.yml
git add mineserver/logs/minecraft.log
git add mineserver/logs/mysql.log
git commit -m "feat: configure coreprotect mysql integration"
git push
```

### Eloise 第 3 次提交

等她实际运行客户端和截图后，建议提交：

- `mineserver/screenshots/docker_compose_ps.png`
- `mineserver/screenshots/logs_minecraft.png`
- `mineserver/screenshots/logs_mysql.png`
- `mineserver/screenshots/logs_coreprotect.png`
- `mineserver/screenshots/dns_resolution.png`

建议 commit message：

```bash
git commit -m "docs: add deployment evidence screenshots"
```

建议使用：

```bash
git add mineserver/screenshots/docker_compose_ps.png
git add mineserver/screenshots/logs_minecraft.png
git add mineserver/screenshots/logs_mysql.png
git add mineserver/screenshots/logs_coreprotect.png
git add mineserver/screenshots/dns_resolution.png
git commit -m "docs: add deployment evidence screenshots"
git push
```

### Elvis 第 4 次提交

等实际进入游戏和 SQL 查询都完成后，再补：

- `mineserver/screenshots/pcl2_connection.png`
- `mineserver/screenshots/ingame_actions.png`
- `mineserver/screenshots/sql_show_tables.png`
- `mineserver/screenshots/sql_select_co_block.png`
- 更新后的 `mineserver/README.md`

建议 commit message：

```bash
git commit -m "docs: finalize exam report and database evidence"
```

建议使用：

```bash
git add mineserver/screenshots/pcl2_connection.png
git add mineserver/screenshots/ingame_actions.png
git add mineserver/screenshots/sql_show_tables.png
git add mineserver/screenshots/sql_select_co_block.png
git add mineserver/README.md
git commit -m "docs: finalize exam report and database evidence"
git push
```

### Eloise 第 4 次提交

如果后面要补 Wireshark，可以单独来一条：

```bash
git add mineserver/screenshots/wireshark_handshake.png
git add mineserver/README.md
git commit -m "docs: add wireshark handshake analysis"
git push
```

### 后续继续凑满每人 10 次的方法

如果你们想稳妥地达到“每人至少 10 次”，后面不要把所有修改压到一条 commit 里，可以继续细分：

- 把 `docker_compose_ps`、`logs_minecraft`、`logs_mysql`、`logs_coreprotect` 分成两到三条 commit
- 把 `dns_resolution` 单独一条 commit
- 把 `pcl2_connection` 和 `ingame_actions` 分成两条 commit
- 把 `sql_show_tables` 和 `sql_select_co_block` 分成两条 commit
- 把 README 的英文说明补充拆成多条 commit
- 把最终检查清单和排版润色再单独来一条 commit

一个比较稳的目标是：

- Elvis：基础结构、脚本、数据库配置、日志导出、SQL 结果、README 收尾，共 10 条左右
- Eloise：README 初稿、部署说明、容器截图、日志截图、DNS 截图、客户端截图、游戏截图、Wireshark 截图、README 图文补充、最终润色，共 10 条左右

### 推荐的 10 次 / 人提交顺序

如果你们想完全按固定节奏推进，可以直接照下面这张表分：

| Elvis | 建议内容 | 建议 message |
| --- | --- | --- |
| 1 | `mineserver/.gitignore`、`docker-compose.yml`、几个 `.gitkeep` | `chore: add mineserver base structure` |
| 2 | `mineserver/scripts/start_services.sh` | `feat: add startup helper script` |
| 3 | `mineserver/scripts/refresh_logs.sh` | `feat: add log export helper script` |
| 4 | `mineserver/scripts/verify_exam.sh` | `feat: add verification helper script` |
| 5 | `mineserver/plugins/CoreProtect/config.yml` | `feat: add coreprotect mysql config` |
| 6 | `mineserver/logs/minecraft.log` | `docs: add exported minecraft log` |
| 7 | `mineserver/logs/mysql.log` | `docs: add exported mysql log` |
| 8 | `mineserver/screenshots/sql_show_tables.png` | `docs: add sql tables screenshot` |
| 9 | `mineserver/screenshots/sql_select_co_block.png` | `docs: add block query screenshot` |
| 10 | `mineserver/README.md` 最终 SQL/结论部分 | `docs: finalize database report section` |

| Eloise | 建议内容 | 建议 message |
| --- | --- | --- |
| 1 | 删除根目录旧 `README.md`、提交 `mineserver/README.md` 初稿 | `docs: add readme draft for exam project` |
| 2 | `EXAM/teammate_deployment_guide.md` | `docs: add teammate deployment guide` |
| 3 | `mineserver/README.md` 中脚本和流程说明 | `docs: document helper scripts and setup flow` |
| 4 | `mineserver/screenshots/docker_compose_ps.png` | `docs: add compose status screenshot` |
| 5 | `mineserver/screenshots/logs_minecraft.png` | `docs: add minecraft log screenshot` |
| 6 | `mineserver/screenshots/logs_mysql.png`、`logs_coreprotect.png` | `docs: add database and coreprotect screenshots` |
| 7 | `mineserver/screenshots/dns_resolution.png` | `docs: add docker dns screenshot` |
| 8 | `mineserver/screenshots/pcl2_connection.png` | `docs: add client connection screenshot` |
| 9 | `mineserver/screenshots/ingame_actions.png` | `docs: add gameplay evidence screenshot` |
| 10 | `mineserver/screenshots/wireshark_handshake.png` 和 README 说明 | `docs: add wireshark handshake analysis` |

## 12. 最后提醒

正式提交前，请再次确认：

- `git log` 里能看到两个人的 commit
- commit message 都是英文
- 最终考试交付内容都在 `mineserver/`
- `mineserver/README.md` 已经补齐截图和英文说明
- Gitee 链接在考试结束前发给老师
