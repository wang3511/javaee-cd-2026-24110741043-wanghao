# peiwan 部署手册（DEPLOY.md）

目标：一个没有参与开发的人，只用本文件和仓库代码，就能从零部署到浏览器访问成功。

> 本项目为 **JavaEE8 / `javax.servlet.*` + Tomcat 9** 的单体 Web 应用（非 Maven 工程，动态 Web 工程结构）。
> **不要**使用 Tomcat10+、JakartaEE 依赖或 SpringBoot，换版本会导致 `jakarta.*` 类加载失败、`@WebServlet` 不生效。

---

## 1. 环境前提

| 组件 | 要求 | 说明 |
|---|---|---|
| JDK | JDK 8 或 11（`JAVA_HOME` 指向它） | 源码按 Java 8 编译；JDK 17+ 未验证 |
| Tomcat | 9.0.x（`CATALINA_HOME` 指向它） | 必须 9.x，内含 `javax.servlet` API |
| MySQL | 8.0.x | 库名 `peiwan`，字符集 `utf8mb4`，时区 `Asia/Shanghai` |
| 浏览器 | Chrome / Edge 任一 | 用于验证 |
| Docker（可选） | Docker 20+ 与 docker compose | 仅「方式 B」需要，未安装可跳过 |

检查清单（三条命令都要能跑通）：

```
java -version
echo %CATALINA_HOME%
mysql --version
```

### 1.1 Tomcat 9 下载与版本核对

必须装 **9.0.x**，官方入口（两个地址都指向 Apache 官方站点）：

| 用途 | 地址 | 说明 |
|---|---|---|
| 取当前最新的 9.0.x | https://tomcat.apache.org/download-90.cgi | 页面里 `Binary Distributions → Core`，Windows 选 `apache-tomcat-9.0.xx-windows-x64.zip`，其他系统选 `tar.gz` |
| 固定到某个历史版本 | https://archive.apache.org/dist/tomcat/tomcat-9/ | 按版本号进目录，例如本项目的 9.0.122 在 `v9.0.122/bin/` 下，取 `apache-tomcat-9.0.122.zip` |

下载后核对三件事，避免「版本不对导致 404」重现：

1. 解压目录里存在 `lib/servlet-api.jar`（这是 `javax.servlet` 的来源，Tomcat 10 起改名为 `jakarta.servlet`，没有这个文件就是拿错了版本）；
2. `bin/version.bat` 输出 `Server version: Apache Tomcat/9.0.x`；
3. `CATALINA_HOME` 指向这个解压目录本身（不是它的上级目录，也不要指向 IDE 自带的 Tomcat）。Windows 环境变量里若已存在旧的 `CATALINA_HOME`（例如指向 10.1.x），必须在「系统属性 → 环境变量」里改掉或临时覆盖：`set CATALINA_HOME=D:\apache-tomcat-9.0.122`。

---

## 2. 获取代码

```
git clone https://github.com/wang3511/javaee-cd-2026-24110741043-wanghao.git
cd javaee-cd-2026-24110741043-wanghao
```

默认分支 `main`。仓库根目录应有：`src/`、`WebContent/`、`schema.sql`、`build-war.bat`、`DEPLOY.md`。

---

## 3. 构建 WAR

本仓库是动态 Web 工程结构（`WebContent/WEB-INF`，无 pom.xml），用仓库自带的构建脚本：

```
build-war.bat
```

脚本做两件事：`javac` 编译 `src` 到 `WebContent/WEB-INF/classes`（`-encoding UTF-8`、`-source/-target 8`，类路径含 Tomcat 的 `servlet-api.jar` 与 `WEB-INF/lib/*.jar`），再用 `jar` 打成仓库根目录下的 `peiwan.war`。

产物：`peiwan.war`（约 4 MB，含 `WEB-INF/lib/mysql-connector-j-8.4.0.jar`）。

> Linux 下等价命令见第 8 节。若在 Eclipse/IDEA 中构建，对应操作是导出 WAR（IDEA：Project Structure → Artifacts → `peiwan:war`）。

---

## 4. 数据库初始化

```
mysql -u root -p < schema.sql
```

脚本会 `DROP DATABASE IF EXISTS peiwan` 并重建，执行后应存在三张表与四个测试账号：

```
mysql -u root -p -e "use peiwan; show tables;"
# evaluation  game_order  user
```

字符集与时区：脚本内 `DEFAULT CHARACTER SET utf8mb4`；JDBC URL 带 `serverTimezone=Asia/Shanghai`。

测试账号：

| 账号 | 密码 | 角色 | 说明 |
|---|---|---|---|
| player | 123 | PLAYER | 玩家，注册送 1000 余额 |
| pw01 | 123 | PEIWAN | 王者荣耀 30 元/小时 |
| pw02 | 123 | PEIWAN | 英雄联盟 50 元/小时 |
| pw03 | 123 | PEIWAN | 和平精英 25 元/小时 |

---

## 5. 启动

### 方式 A：手动 WAR 部署（已验证，推荐）

```
copy peiwan.war %CATALINA_HOME%\webapps\peiwan.war
%CATALINA_HOME%\bin\startup.bat
```

Linux/macOS：

```
cp peiwan.war $CATALINA_HOME/webapps/
$CATALINA_HOME/bin/startup.sh
```

Tomcat 自动解压为 `webapps\peiwan`，上下文路径取 WAR 文件名，即 `/peiwan`。停止用 `shutdown.bat`。

### 方式 B：Docker Compose 一键启动（需已安装 Docker）

```
docker compose up -d --build
```

编排内容：`mysql:8.0`（挂载 `schema.sql` 首次初始化，数据存 `mysql-data` 卷）+ 应用容器（`tomcat:9.0-jre8-temurin`，`peiwan.war` 放入 webapps）。应用通过环境变量 `DB_URL` 指向 `db:3306`，无需改代码。停止：`docker compose down`（要清库加 `-v`）。

---

## 6. 验证访问

| 检查点 | 地址 | 期望结果 |
|---|---|---|
| 健康检查 | http://localhost:8080/peiwan/health | `db: up`、`users: 4` |
| 登录页 | http://localhost:8080/peiwan/login | 登录表单正常渲染，中文无乱码 |
| 未登录拦截 | 直接访问 http://localhost:8080/peiwan/peiwan/list | 302 重定向到 `/peiwan/login` |
| 登录 + 列表 | 用 `player/123` 登录 | 跳转陪玩列表，按单价升序显示 pw01(30)、pw03(25)、pw02(50) |
| 业务闭环 | 下单 → 陪玩接单 → 完成 → 评价 → 结算 | 订单状态依次变为 `PENDING/TAKEN/FINISHED/EVALUATED/SETTLED`，双方余额变动 |

命令行快速验证（不依赖浏览器）：

```
curl -i http://localhost:8080/peiwan/health
curl -i http://localhost:8080/peiwan/login
```

外部/手机访问：Tomcat 默认监听 `0.0.0.0:8080`，同一局域网设备访问 `http://<本机内网IP>:8080/peiwan/` 即可；若不通，先放行 Windows 防火墙 8080 入站（控制面板 → Windows Defender 防火墙 → 高级设置 → 入站规则 → 新建规则 → 端口 8080）。

---

## 7. 常见问题（故障分支）

| 现象 | 定位线索 | 处理 |
|---|---|---|
| 启动日志 `Address already in use: bind` | 8080 被占用 | `netstat -ano \| findstr :8080` 找到 PID，结束进程；或改 `conf/server.xml` 的 `Connector port` 后重启 |
| 页面 404（`/peiwan/...` 不存在） | `webapps` 下无 `peiwan` 目录 | 确认 WAR 已复制进去且 Tomcat 已重启；WAR 文件名决定上下文路径，改名即改路径 |
| 控制台 `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | WAR 内缺驱动 | 确认 `WebContent/WEB-INF/lib/mysql-connector-j-8.4.0.jar` 存在并随 WAR 打包 |
| 页面报 `db: down` / 登录时报 `Access denied for user` | 数据库连不上 | ① MySQL80 服务是否启动；② 库 `peiwan` 是否已按 `schema.sql` 初始化；③ 账号密码：默认账号 `root`（密码为源码内置的本地开发默认值），不同环境用 `DB_USER`/`DB_PASS` 覆盖 |
| 中文乱码 | 响应头无 `charset=UTF-8` | 确认 `EncodingFilter`（`@WebFilter("/*")`）生效；`order by` 的 JSP 页面 `pageEncoding="UTF-8"` |
| 编译报 `程序包 javax.servlet 不存在` | 类路径缺 servlet-api | `build-war.bat` 里 `SERVLET_JAR` 必须指向 `${CATALINA_HOME}/lib/servlet-api.jar` |
| 换成 Tomcat10 后所有 Servlet 404 / 注解失效 | Tomcat10 只认 `jakarta.*` | 换回 Tomcat 9.0.x，不要改包名 |
| Docker 起不来，`peiwan` 容器反复重启 | 应用先于数据库就绪 | 等 `db` 健康检查通过（compose 已配 `depends_on: condition: service_healthy`）；查看 `docker compose logs app` |

---

## 8. 配置外置（不要改代码改配置）

`DBUtil` 的连接参数按以下优先级读取，**任一环境变量存在即覆盖**，全部缺失时回退到内置默认值：

| 环境变量 | 配置文件键（`db.properties`，放在 `WEB-INF/classes`） | 默认值 |
|---|---|---|
| `DB_URL` | `db.url` | `jdbc:mysql://localhost:3306/peiwan?...` |
| `DB_USER` | `db.user` | `root` |
| `DB_PASS` | `db.password` | 源码内置本地开发默认值（生产须用环境变量覆盖） |

Windows 临时设置（当前命令行窗口有效）：

```
set DB_URL=jdbc:mysql://localhost:3306/peiwan?useUnicode=true^&characterEncoding=utf8^&serverTimezone=Asia/Shanghai^&useSSL=false^&allowPublicKeyRetrieval=true
set DB_USER=peiwan_app
set DB_PASS=********
%CATALINA_HOME%\bin\startup.bat
```

Linux：

```
export DB_URL='jdbc:mysql://db:3306/peiwan?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true'
export DB_USER=peiwan_app
export DB_PASS='********'
$CATALINA_HOME/bin/startup.sh
```

配置文件模板见 `config.properties.example`，复制为 `WebContent/WEB-INF/classes/db.properties` 后即生效（模板内不含真实密码）。

端口 8080 与上下文路径 `/peiwan` 不在代码里写死：端口由 `conf/server.xml` 或 compose 的端口映射决定，上下文路径由 WAR 文件名决定。

---

## 9. Linux / 无脚本环境下的等价构建命令

```
mkdir -p WebContent/WEB-INF/classes
javac -encoding UTF-8 -source 8 -target 8 \
  -cp "$CATALINA_HOME/lib/servlet-api.jar:WebContent/WEB-INF/lib/mysql-connector-j-8.4.0.jar" \
  -d WebContent/WEB-INF/classes \
  $(find src -name '*.java')
jar -cvf peiwan.war -C WebContent .
cp peiwan.war "$CATALINA_HOME/webapps/"
"$CATALINA_HOME/bin/startup.sh"
```

---

## 10. 部署验证记录

<!-- 由部署者实际执行后填写，不要预先写成功 -->

| 项 | 内容 |
|---|---|
| 部署日期 | 2026-12-01 |
| 部署环境 | Windows 本机；Tomcat 9.0.122（`D:\86186\java\apache-tomcat-9.0.122`）；MySQL 8.0.46（服务 MySQL80）；JDK 19 下用 `-source 8 -target 8` 编译（生成 class 版本 52，Tomcat 9 可加载） |
| 构建命令与输出 | `build-war.bat` → `[OK] peiwan.war 2445540 bytes` |
| 数据库初始化 | `mysql -u root -p < schema.sql`；`show tables` → `evaluation / game_order / user` |
| 启动 | WAR 复制到 `webapps\`，`startup.bat`；日志 `deployWAR ... [peiwan.war] 的部署已在[936]ms内完成`、`Catalina.start [5655]毫秒后服务器启动` |
| 验证结果 | `/peiwan/health` → HTTP 200，`app: up / db: up / users: 6`；`/peiwan/login` → HTTP 200（3200 字节）；未登录访问 `/peiwan/peiwan/list` → HTTP 302 跳登录页；`player/123` 登录后跳 `/peiwan/peiwan/list`，页面显示 `欢迎,小明(玩家) 余额:¥940.00` 与 pw01/pw02/pw03 三位陪玩 |
| 配置外置验证 | 设 `DB_PASS=wrong_password_test` 重启 → `/health` 返回 `db: down`、`SQLException: Access denied for user 'root'@'localhost'`；清除环境变量重启 → 恢复 `db: up`，证明环境变量确实覆盖了源码默认值 |
| 外部设备访问 | 本机内网自测 `http://172.26.49.65:8080/peiwan/health` → `db: up`（WLAN 网段）；手机/另一台电脑访问截图待补 |
| 非预期问题 | 首次把 WAR 放入 `webapps` 后 `/health` 仍被重定向：`conf\Catalina\localhost\peiwan.xml`（IDE 生成的 Context，`docBase=webapps\peiwan`）已占用 `/peiwan` 上下文，WAR 未被展开；处理：停 Tomcat → 移走该 xml、把旧解压目录 `webapps\peiwan` 改名备存 → 重启，日志出现 `deployWAR peiwan.war`，`/health` 正常 |
