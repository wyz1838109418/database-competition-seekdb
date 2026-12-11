# OceanBase 2026 大赛 seekdb 部署与验证

本目录记录数据库课程实验在 A1 上使用的 Docker Compose 配置。实验环境为 Ubuntu 22.04.5 LTS（Linux x86_64）和 Docker 28.0.1。Compose 固定了官方 seekdb 1.4 镜像的摘要。容器使用 4 CPU 和 6 GiB 内存，seekdb 的内存上限为 4 GiB。宿主机通过 `127.0.0.1:12881` 连接容器的 2881 端口。

## 准备运行环境

准备一台 Linux x86_64 主机，安装 Docker Engine、Docker Compose v2、Python 3 和 OpenSSL。确认 Docker 可用，并为数据库文件预留磁盘空间。首次拉取镜像需要访问 Docker Hub。下面的命令从仓库根目录执行。复用原 A1 实例时，从原部署目录运行脚本，使用原有的密码文件和数据目录。

```bash
cd docs/competition-a1
mkdir -p data
if [ ! -e config/seekdb.env ]; then
  (umask 077; password=$(openssl rand -hex 24) &&
    printf 'ROOT_PASSWORD=%s\n' "$password" > config/seekdb.env)
fi
test -s config/seekdb.env
docker compose config --quiet
```

`config/seekdb.env` 保存本实例的密码。`data/` 保存数据库持久化文件，Compose 将它挂载到容器的 `/var/lib/seekdb`。这两个路径由 Git 忽略。若同一主机已经运行同名容器或占用了 12881 端口，请使用原部署目录检查该实例，或在新部署前调整 Compose 项目名、容器名和端口。若修改容器名，需同步修改 `scripts/common.sh`。

## 启动并验证 SQL

```bash
./scripts/up.sh
./scripts/status.sh
```

等待初始化完成并确认状态为 `healthy`。状态脚本会显示镜像、端口、挂载路径和资源配置。可用以下命令检查版本和读写结果。

```bash
./scripts/sql.sh --table -e 'SELECT VERSION();'
./scripts/sql.sh --table < scripts/smoke.sql
```

自测使用 `competition_report.deployment_check` 表，写入 3 条固定记录，可重复执行。确认最后一条查询返回 3 行。

## 检查重启持久化

重启前先通过 SQL 查询记录数，并用 `./scripts/telemetry.sh` 记录当前实例的部署 UUID。该脚本读取容器内的遥测文件并检查 UUID 格式。然后重启 Compose 中的 seekdb 服务。

```bash
docker compose restart seekdb
./scripts/status.sh
```

容器恢复 `healthy` 后，再次检查行数和 UUID。

```bash
./scripts/sql.sh --table -e 'SELECT COUNT(*) AS persistent_rows FROM competition_report.deployment_check;'
./scripts/telemetry.sh
```

A1 实验中，重启后的查询仍返回 3，部署 UUID 与重启前一致。实验结束后可用 `./scripts/stop.sh` 停止服务，数据留在 `data/`。

## 构建与查看修复代码

Docker 部署使用官方镜像。要构建 DDL 标识符转义修复，切换到提交 `8551c9e4dff6e129cfc1c367cfd8dfe85913cc07`，按该版本的指南安装工具链，然后在仓库根目录执行 `./build.py init` 和 `./build.py build seekdb`。产物位于 `build/bin/src/observer/seekdb`。[源码构建与运行指南](../developer-guide/en/build-and-run.md)

回归用例 `ddl_identifier_quoting` 位于 `tools/deploy/mysql_test/test_suite/ddl/`。本次实验在隔离环境中比较了格式化函数修复前后的输出，并在 A1 的官方镜像中执行生成的 SQL。[修复 PR #1669](https://github.com/oceanbase/seekdb/pull/1669)
