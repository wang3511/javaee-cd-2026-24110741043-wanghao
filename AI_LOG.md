# AI_LOG：AI 使用记录

本文件记录本项目在开发与文档过程中使用 AI 助手（豆包）的情况，以及生成结果的核对方式。所有 AI 产出在采用前都经过本地运行或逐行校对，未直接提交未验证的内容。

## 使用概况

| 项目 | 内容 |
| --- | --- |
| AI 工具 | 豆包（桌面端，工作模式） |
| 使用范围 | 需求梳理、代码草稿、SQL 脚本、文档与答辩材料、测试用例设计 |
| 人工职责 | 确定业务规则、在本地 Tomcat 9 + MySQL 8.0 实际运行、逐项核对结果、决定最终文案 |
| 记录原则 | 只记录实际发生的过程；AI 生成内容凡未经运行或校对的一律不写入项目 |

## 分阶段记录

### 阶段一：题目与业务规则

- **我提供的输入**：陪玩交易的实际流程（下单 → 付款 → 接单 → 完成 → 评价 → 打赏 → 结算）、两种角色、按小时计费。
- **AI 承担**：把流程拆成状态机与权限矩阵，指出「一条订单里会出现两次扣款和一次入账」这一风险点，建议把付款作为进入可接池的唯一开关。
- **我的核对**：确认状态取值与库里字段一致；确认「未付款不可接单」符合业务预期后写进实现。

### 阶段二：核心功能开发

- **我提供的输入**：现有 Servlet/JSP 结构与数据库表设计，要求补上付款、打赏、结算三个资金环节，且每个环节要有独立页面。
- **AI 承担**：
  - 生成 `PayServlet` + `order-pay.jsp`、`TipServlet`、`SettleServlet`（GET 渲染预览页、POST 执行入账）+ `order-settle.jsp` 的代码草稿；
  - 给出统一的事务模板：`setAutoCommit(false)` → `SELECT ... FOR UPDATE` 锁订单行 → 锁用户行 → 校验 → 更新提交；
  - 补充 `CancelOrderServlet` 的退款逻辑与 `order_detail`/`order_my` 页面的入口按钮。
- **我的核对**：在 IDEA + Tomcat 9 中实际运行，用两个账号（player / pw01）走完整流程；发现并修正了以下问题（含具体修改位置）：
  1. 系统环境变量 `CATALINA_HOME` 指向 Tomcat 10.1.55 时启动 404 —— 改用 `Tomcat 9.0.122`，并把这一约束写进 `DEPLOY.md` 与 `README.md`「技术栈」表；
  2. 余额未同步导致页面显示的余额滞后 —— 在 `src/com/peiwan/servlet/PayServlet.java` 的 `doPost()`、`src/com/peiwan/servlet/TipServlet.java`、`src/com/peiwan/servlet/SettleServlet.java` 的入账分支、`src/com/peiwan/servlet/CancelOrderServlet.java` 的 `doGet()` 中，提交后用 `UserDao.findById()` 重新查询并覆盖 session 里的 `loginUser`；
  3. 结算页原先只有 POST 没有页面 —— 在 `src/com/peiwan/servlet/SettleServlet.java` 拆成 `doGet()` 渲染 `WebContent/WEB-INF/views/order-settle.jsp` 预览、`doPost()` 执行入账，符合「每一步有独立页面」的要求；
  4. 资金环节的并发控制统一收敛到 DAO 层：`src/com/peiwan/dao/OrderDao.java` 的 `pay()`、`tip()`、`settle()`、`cancel()` 四个方法都用「关闭自动提交 → `SELECT ... FOR UPDATE` → 校验 → 更新 → 提交」同一模板。
  5. 事务模板的并发验证（AI 给测试脚本，我在本机实际跑）：
     - 脚本做法：先用 `player/123` 登录拿 `JSESSIONID`，再起两个线程同时 `POST /peiwan/order/pay`（同一 `orderId`、`channel=BALANCE`），服务端两个请求几乎同时进入 `OrderDao.pay()`；请求一结束就用 `mysql` 查 `game_order.pay_time` 与 `user.balance`。
     - 并发付款结果：一个请求 `302 → …&msg=pay_ok`，另一个 `302 → …&msg=pay_paid`；`pay_time` 只写一次，玩家余额 800.00 → 770.00（30 元订单），只扣一次。说明 `SELECT … FROM game_order WHERE id=? FOR UPDATE` 确实把第二个请求挡在行锁外，第二个进来时状态已非可付款态。
     - 并发结算结果：把同一订单推进到 `EVALUATED` 后，再用陪玩账号两个线程同时 `POST /peiwan/order/settle`；一个 `…&msg=settle_ok`、另一个 `…&msg=settle_done`，状态只变一次 `EVALUATED → SETTLED`，陪玩余额 170.00 → 200.00，玩家余额不变。
     - 回滚验证：把玩家余额临时改成 10.00，对 30 元订单发起付款；返回 `302 → …&msg=pay_balance`，`pay_time` 仍为 NULL、状态仍 `PENDING`、余额仍是 10.00，确认校验失败时 `rollback()` 生效、没有部分写入。
     - 测试后数据已还原：订单回到 `PENDING`，测试评价删除，两个账号余额恢复 800.00 / 170.00。

### 阶段三：测试

- **AI 承担**：按业务规则列出 20 项端到端用例（正常流程 + 重复付款、未付款接单、越权、超额打赏、重复结算、并发付款、并发结算、余额不足回滚等异常）。
- **我的核对**：逐条实际调用接口并比对数据库中的余额与状态字段，20 项全部通过；截图保存在本地 `.shots/`（不入库）。

### 阶段四：文档与答辩材料

- **AI 承担**：按项目实际代码与库表整理《需求文档》《架构与数据库文档》与系统说明书（Word）、答辩幻灯片（PPT）初稿。
- **我的核对**：核对文档中的类名、页面 URL、字段名、状态取值与代码一致；删去与实现不符的描述；确认说明书的目录、编号、表格样式符合课程要求。

### 阶段五：按课程评语整改（2026-12-25）

- **收到的意见**：需求文档功能表缺 F11 结算；架构文档 Servlet 数量待核对；`schema.sql` 缺 `CANCELLED` 状态；提交信息不规范；AI_LOG 阶段二缺具体文件路径。
- **AI 承担**：核对代码与文档的实际差异（Servlet 实际 21 个、`schema.sql` 的 `status` 为 `VARCHAR` 非 `ENUM`），给出「撤销改软删除」的改造方案与改动清单，并按「模块: 动作描述」重写本次提交信息。
- **我的核对**：
  1. `需求文档.md` 补 3.1 节功能编号对照表，确认 F11 结算对应 README 第 8 条；
  2. `架构与数据库文档.md` 补 4.1 节 21 个 Servlet 清单，与 `src/com/peiwan/servlet/` 文件数一致；
  3. `schema.sql` 增加 `cancel_time` 与 `CANCELLED` 取值说明，`src/com/peiwan/dao/OrderDao.java` 的 `cancel()` 改为置 `CANCELLED` 并退款，`pay()` 增加状态判定，`order-my.jsp`/`order-detail.jsp` 同步文案与按钮条件；
  4. 本机重新构建 `peiwan.war`（2483629 字节）部署到 Tomcat 9.0.122，`javac` 编译 31 个类全部通过；用 player / pw01 / pw02 账号实测四项用例（见 `需求文档.md` 第 7 节）均通过，测试订单已从数据库清理。

### 阶段六：按第二轮评语整改（2026-12-25）

- **收到的意见**：打赏缺金额范围；Servlet 数量 23 与文档 21 不一致；`schema.sql` 缺 `EVALUATED`；提交信息仍需按「模块: 动作描述」；AI_LOG 缺事务模板的并发验证过程；`DEPLOY.md` 缺 Tomcat 9 下载入口。
- **AI 承担**：核对三处数字与状态的真相（Servlet 21 + Filter 2 = 23、`status` 实际是可写 6 值的 `VARCHAR`、`OrderDao.tip()` 已限 1~500 元），给出「不改代码、只把口径和约束写死」的方案，并重跑并发与回滚测试补齐证据。
- **我的核对**：
  1. `需求文档.md`：F10 补「单次 1~500 元、不得超余额」，第 5 章资金规则打赏行补同口径，第 7 章验收改为 20 项并新增并发付款、并发结算、余额不足回滚三行实测；
  2. `架构与数据库文档.md`：第 2 章新增统计口径表说明 21 / 2 / 23 各指什么，第 3 章目录树单列 `filter/`，新增 4.2 节两个 Filter 清单，第 6 章补并发与回滚实测表和「状态与余额同步」口径；
  3. `schema.sql`：`status` 字段注释写清 6 个取值与 `EVALUATED` 是结算唯一前置态，建表语句加 `CONSTRAINT chk_game_order_status CHECK (status IN (...))`；先在临时库 `peiwan_chk` 全量建库验证（6 个合法值均可插入，`WRONG_STATUS` 被 `ERROR 3819` 拦截），再对线上库 `peiwan` 加同名约束；
  4. `DEPLOY.md`：补 Tomcat 9 官方下载入口与版本说明，改正 `git clone` 地址为新仓库；
  5. 三组并发/回滚测试在本机 Tomcat 9.0.122 + MySQL 8.0.46 实际跑通（过程见「阶段二」第 5 条），测试数据已还原。

## 需要说明的边界

- 密码哈希、真实支付回调、分页与连接池等改进方向只写在文档的「已知限制」里，**未实现**，不在代码中作虚假声明。
- 测试结论来自本机实际运行（Tomcat 9 + MySQL 8.0 + 本机浏览器），不代表在其他环境的部署结果。
- AI 未参与任何线上提交操作；仓库内容以本地实际运行通过的代码为准。
