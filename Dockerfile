# peiwan 应用镜像（JavaEE8 / javax.servlet.* + Tomcat 9）
# 构建前提：仓库根目录已生成 peiwan.war（执行 build-war.bat 或 Eclipse/IDEA 导出 WAR）
# 注意：必须使用 Tomcat 9 系镜像，tomcat:10+ 只实现 JakartaEE（jakarta.*），本项目不兼容

FROM tomcat:9.0-jre8-temurin

ENV TZ=Asia/Shanghai \
    LANG=C.UTF-8 \
    CATALINA_OPTS="-Dfile.encoding=UTF-8 -Duser.timezone=Asia/Shanghai"

# 清掉官方镜像自带的示例应用，避免无关应用占用上下文
RUN rm -rf /usr/local/tomcat/webapps/*

COPY peiwan.war /usr/local/tomcat/webapps/peiwan.war

EXPOSE 8080

# 容器健康检查：访问 /peiwan/health，页面返回 db: up 视为健康
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8080/peiwan/health | grep -q "db: up" || exit 1
