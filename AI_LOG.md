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

### 阶段三：测试

- **AI 承担**：按业务规则列出 14 项端到端用例（正常流程 + 重复付款、未付款接单、越权、超额打赏、重复结算等异常）。
- **我的核对**：逐条实际调用接口并比对数据库中的余额与状态字段，14 项全部通过；截图保存在本地 `.shots/`（不入库）。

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

## 需要说明的边界

- 密码哈希、真实支付回调、分页与连接池等改进方向只写在文档的「已知限制」里，**未实现**，不在代码中作虚假声明。
- 测试结论来自本机实际运行（Tomcat 9 + MySQL 8.0 + 本机浏览器），不代表在其他环境的部署结果。
- AI 未参与任何线上提交操作；仓库内容以本地实际运行通过的代码为准。
