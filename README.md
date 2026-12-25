# 游戏陪玩订单与评价系统（peiwan）

JavaEE8 课程项目：玩家浏览陪玩、下单，陪玩接单与完成，玩家评价，最后双方结算，覆盖陪玩交易与评价的完整闭环。

## 课程提交材料索引

| 材料 | 位置 |
| --- | --- |
| 系统说明书（Word，8 章 + 7 张表） | `docs/系统说明书.docx` |
| 答辩幻灯片（PPT，13 页，含逐页讲稿） | `docs/答辩幻灯片.pptx` |
| 需求文档 | `需求文档.md` |
| 架构与数据库文档 | `架构与数据库文档.md` |
| AI 使用记录 | `AI_LOG.md` |
| 数据库脚本（建库建表 + 测试数据） | `schema.sql` |
| 部署与运行说明 | `DEPLOY.md` |
## 技术栈

| 项 | 版本 / 说明 |
|---|---|
| 规范 | JavaEE8 / `javax.servlet.*` / `javax.servlet.jsp.*`（**不使用 JakartaEE**） |
| 容器 | Apache Tomcat 9.0.x（**不使用 Tomcat10+**，Tomcat10 为 `jakarta.*` 命名空间，与本项目不兼容） |
| JDK | JDK 8（本项目字节码为 Java 8，可在 JDK 8/11 下运行） |
| 数据库 | MySQL 8.0.x，字符集 utf8mb4 |
| 持久层 | 原生 JDBC（`PreparedStatement` + try-with-resources），未引入框架 |
| 构建 | Eclipse / IDEA 动态 Web 工程结构（`WebContent/WEB-INF`，无 pom.xml），产物 `peiwan.war` |

## 核心功能

1. 注册 / 登录 / 注销 / 忘记密码（`Session` 保存 `loginUser`，`AuthFilter` 统一拦截未登录请求）
2. 陪玩列表与详情（按单价升序，`role='PEIWAN'`，含接单量、评分统计）
3. 玩家下单：时长 1~24 小时校验、金额 = 陪玩单价 × 时长、余额不足拦截
4. **付款**：独立付款页 `/order/pay`，展示单价×时长明细与支付方式（余额支付 / 微信支付-模拟 / 支付宝-模拟）；余额不足时禁用支付并后端兜底，付款才写入 `pay_time`、`pay_channel`
5. 陪玩接单 / 完成：`PENDING → TAKEN → FINISHED`，**未付款订单不可被接单**
6. 玩家评价：仅 `FINISHED` 可评价，一单一评，1~5 星
7. **打赏**：订单完成后玩家可在详情页打赏（1~500 元），金额实时从玩家余额转入陪玩余额，累计到 `tip_amount`
8. **结算**：独立结算页 `/order/settle`，展示订单金额、打赏（已实时到账不重复计入）、结算前/后余额；仅 `EVALUATED` 且为接单陪玩本人可确认，订单置 `SETTLED`
9. 撤销未接单订单（状态置 `CANCELLED` 并写 `cancel_time` 留痕，已付款金额原路退回余额）、健康检查 `/health`

### 三条资金链路（互不重复扣款）

| 环节 | 扣谁的钱 | 何时到账 | 记录位置 |
|---|---|---|---|
| 付款 | 玩家余额 −`amount` | 平台暂存 | `game_order.pay_time / pay_channel` |
| 打赏 | 玩家余额 −`tip` | 立即到陪玩余额 | `game_order.tip_amount / tip_time` |
| 结算 | 平台 −`amount` → 陪玩余额 + | 陪玩点确认结算 | `game_order.status='SETTLED'` |

## 业务实体与状态流转

- `User`：玩家 `PLAYER` 与陪玩 `PEIWAN` 共用 `user` 表，`role` 区分，`balance` 为演示余额
- `GameOrder`：订单，状态 `PENDING → TAKEN → FINISHED → EVALUATED → SETTLED`，另有撤销分支 `PENDING → CANCELLED`（终态，写 `cancel_time`）；
  付款相关字段 `pay_time`（为空即待付款）、`pay_channel`（`BALANCE / WECHAT / ALIPAY`），打赏字段 `tip_amount`、`tip_time`
- `Evaluation`：评价，`order_id` 唯一约束保证一单一评

## 目录结构

```
src/com/peiwan/                        # 共 31 个 Java 源文件
├── entity/   User.java  GameOrder.java  Evaluation.java
├── util/     DBUtil.java          # 连接获取，支持环境变量/配置文件外置
├── dao/      UserDao.java  OrderDao.java  EvaluationDao.java
├── filter/   2 个 Filter：EncodingFilter.java  AuthFilter.java
└── servlet/  21 个 Servlet（登录注册、陪玩、订单、付款 PayServlet、打赏 TipServlet、结算 SettleServlet、健康检查）
             注意：21 个 Servlet + 2 个 Filter = 23 个参与请求链路的 Web 组件，「23 个文件」即此合计
WebContent/
├── index.jsp
├── css/app.css
└── WEB-INF/
    ├── web.xml (4.0)
    ├── views/   14 个 JSP 视图（含 order-pay.jsp 付款页、order-settle.jsp 结算页）
    ├── classes/
    └── lib/     mysql-connector-j-8.4.0.jar
schema.sql      # 建库建表 + 初始测试数据 + 付款/打赏升级脚本
```

## 本地启动

完整步骤见 [DEPLOY.md](DEPLOY.md)。最简三步：

```
build-war.bat                     # 构建 peiwan.war
mysql -u root -p < schema.sql     # 初始化数据库
copy peiwan.war %CATALINA_HOME%\webapps\ && %CATALINA_HOME%\bin\startup.bat
```

访问入口：

- 登录页：http://localhost:8080/peiwan/login
- 健康检查：http://localhost:8080/peiwan/health
- 陪玩列表：http://localhost:8080/peiwan/peiwan/list
- 付款页：http://localhost:8080/peiwan/order/pay?orderId=xx（玩家，待付款订单）
- 结算页：http://localhost:8080/peiwan/order/settle?orderId=xx（接单陪玩，待结算订单）

> 已有旧库升级：执行 `schema.sql` 末尾注释里的 `ALTER TABLE game_order ...` 升级语句，再执行回填 `pay_time` 的 UPDATE。

测试账号：`player/123`（玩家，余额 1000）、`pw01/123`（王者荣耀 30 元/h）、`pw02/123`（英雄联盟 50 元/h）、`pw03/123`（和平精英 25 元/h）

## 部署方式

- 手动 WAR 部署（已验证，见 DEPLOY.md「方式 A」）
- Docker Compose 一键部署（`Dockerfile` + `docker-compose.yml`，需本机安装 Docker）

## 配对部署验证

配对对象：mixilingf（项目 [mall-system](https://github.com/mixilingf/mall-system)，Maven war，finalName=MallDemo，DAO 为内存实现）。

| 项 | 内容 |
|---|---|
| 搭档 | mixilingf |
| 搭档仓库 | https://github.com/mixilingf/mall-system（main，commit cd2173f115bc5f24ba8057c7dace4b909c19c69b） |
| 搭档环境 | 由搭档自行填写（OS / JDK / Tomcat 9.0.x / MySQL 8.0.x） |
| 部署结果 | 待搭档回填（成功 / 部分成功 / 未成功） |
| 遇到的问题 | 待搭档回填 |
| 证据 | 待搭档回填（访问截图 / issue 链接） |

已确认的协作事实：本项目作者已于 2026-12-01 在本人环境（Windows 11 / JDK 19.0.2 以 `-source 1.8` 编译 / Tomcat 9.0.122）独立部署搭档项目成功——`git clone` → `mvn clean package -DskipTests`（BUILD SUCCESS，产物 444,969 字节）→ 复制到 Tomcat 9.0.122 `webapps` → 访问 `http://localhost:8080/MallDemo`；对方仓库无 `DEPLOY.md` 与 `schema.sql`，加购需走 `POST /cart`。

## 版本基线约束

- 全仓库 `import` 只允许 `javax.servlet.*`、`javax.servlet.jsp.*`
- `web.xml` 固定 `version="4.0"`
- 不得引入 Tomcat10+、JakartaEE 依赖或 SpringBoot 体系

## 按课程评语整改记录（V1.1，2026-12-25）

第一版提交后收到 5 条评语意见，逐条处理如下：

| 评语意见 | 处理方式 | 证据位置 |
| --- | --- | --- |
| 需求文档功能表缺 F11 结算 | F11 实际存在，补一张「需求编号 ↔ README 核心功能」对照表，并标注 F11 对应 README 第 8 条「结算」 | `需求文档.md` 3.1 节 |
| 架构文档写 21 个 Servlet，可能与代码不一致 | 逐个列出 21 个 Servlet 的文件名、映射路径与职责，并给出统计口径与复核命令 | `架构与数据库文档.md` 4.1 节 |
| `schema.sql` 的 `game_order.status` 缺 `CANCELLED`，与「撤销未接单订单」不匹配 | 撤销由「物理删除」改为「软删除」：新增 `CANCELLED` 终态与 `cancel_time` 字段，`OrderDao.cancel()` 改置状态并退款；陪玩侧列表与计数排除 `CANCELLED`；付款入口拒绝已撤销订单 | `schema.sql`、`OrderDao.cancel()`、`OrderDao.pay()`、`order-my.jsp`、`order-detail.jsp` |
| 提交信息 14% 不规范（如 `fix bug`） | 自本次起统一「模块: 动作描述」格式；历史提交不做重写（重写会破坏已建立的提交快照引用） | 本次 `git log` |
| `AI_LOG.md` 阶段二核对缺具体文件路径 | 阶段二补上具体文件与方法名，并新增「阶段五：按评语整改」记录 | `AI_LOG.md` |

配套自测（本机 Tomcat 9.0.122 + MySQL 8.0.46）：`javac` 全量编译 31 个类通过；实测「未付款撤销」「已付款撤销退款」「已撤销订单再次付款被拦截」「陪玩列表不含已撤销单」四项均符合预期，详见 `需求文档.md` 第 7 节用例表。

已有旧库升级：执行 `schema.sql` 末尾注释里的 `ALTER TABLE game_order ADD COLUMN cancel_time DATETIME NULL AFTER finish_time;` 即可，`status` 是 `VARCHAR` 不是 `ENUM`，新增取值不需要改表结构。

## 按第二轮评语整改记录（V1.2，2026-12-25）

第二版评语提出 6 条问题与 3 条资金事务检查方向，逐条处理如下：

| 评语意见 | 处理方式 | 证据位置 |
| --- | --- | --- |
| F10 打赏缺金额范围 | 补「单次 1~500 元、且不超过余额」；代码 `OrderDao.tip()` 首行即 `if (amount <= 0 \|\| amount > 500) return "amount";`，文档与实现一致 | `需求文档.md` 3.1 节 F10、第 5 章资金规则；`OrderDao.tip()` |
| Servlet 23 个与文档 21 个不一致 | 实测 21 个 Servlet + 2 个 Filter = 23 个 Web 组件，数字都对但不是一件事；新增统计口径表、把 Filter 单列成 4.2 节，并在本 README 目录树注明 | `架构与数据库文档.md` 第 2 章、4.1 / 4.2 节 |
| `schema.sql` 的 `status` 缺 `EVALUATED` | 该值原本即可写入（`VARCHAR`）；本轮把它写进字段注释，并加 `CONSTRAINT chk_game_order_status CHECK (status IN ('PENDING','TAKEN','FINISHED','EVALUATED','SETTLED','CANCELLED'))` 固化 6 个合法取值 | `schema.sql` `game_order` 建表语句 |
| 提交信息仍需按「模块: 动作」 | 本轮 7 条提交全部按「模块: 动作描述」写，例如「数据库: 为订单状态加 CHECK 约束」 | 本轮 `git log` |
| `AI_LOG` 缺事务模板的并发验证过程 | 阶段二补两线程并发付款/结算、余额不足回滚三组实测的脚本做法、返回码与余额前后值；新增阶段六 | `AI_LOG.md` 阶段二第 5 条、阶段六 |
| `DEPLOY.md` 缺 Tomcat 9 下载入口 | 新增 1.1 节，给官方 `download-90.cgi` 与 `archive.apache.org` 固定版本两个入口及三步版本核对；顺带把 `git clone` 地址改为本仓库 | `DEPLOY.md` 1.1 节、第 2 章 |
| 资金事务完整性（状态与余额是否同步） | 付款/打赏/结算/撤销四类操作都在同一 `Connection` 上提交或整体回滚；实测并发付款只扣一次、并发结算只入账一次、余额不足付款无任何写入 | `架构与数据库文档.md` 6.1 / 6.2 节 |

验收用例从 16 项扩到 20 项（新增并发付款、并发结算、余额不足回滚），实测全部通过，详见 `需求文档.md` 第 7 节。
