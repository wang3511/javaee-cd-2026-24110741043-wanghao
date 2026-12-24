package com.peiwan.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * 数据库工具类:负责加载驱动、获取连接
 *
 * 连接参数不再写死在源码里,按以下优先级读取:
 *   1. 环境变量 DB_URL / DB_USER / DB_PASS
 *   2. 类路径下的 db.properties(模板见仓库根目录 config.properties.example)
 *   3. 内置默认值(本机开发用)
 * 这样同一份 WAR 可以在本机、搭档机器、容器里用不同配置运行。
 */
public class DBUtil {

    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/peiwan?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASS = "123456";

    private static final String URL;
    private static final String USER;
    private static final String PASS;

    static {
        Properties props = loadConfig();
        URL = resolve("DB_URL", "db.url", props, DEFAULT_URL);
        USER = resolve("DB_USER", "db.user", props, DEFAULT_USER);
        PASS = resolve("DB_PASS", "db.password", props, DEFAULT_PASS);

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("找不到 MySQL 驱动,请把 mysql-connector-j jar 放到 WEB-INF/lib", e);
        }
    }

    /** 读取类路径下的 db.properties;不存在时返回空配置,不影响默认值回退 */
    private static Properties loadConfig() {
        Properties props = new Properties();
        try (InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException ignored) {
            // 配置文件损坏时继续走默认值,避免应用启动即失败
        }
        return props;
    }

    /** 按 环境变量 > 配置文件 > 默认值 的顺序取一个非空值 */
    private static String resolve(String envKey, String propKey, Properties props, String fallback) {
        String value = System.getenv(envKey);
        if (value == null || value.trim().isEmpty()) {
            value = System.getProperty(envKey);
        }
        if (value == null || value.trim().isEmpty()) {
            value = props.getProperty(propKey);
        }
        if (value == null || value.trim().isEmpty()) {
            value = fallback;
        }
        return value.trim();
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    /** 供健康检查页展示当前生效的连接地址(不含账号密码) */
    public static String getUrlForHealth() {
        return URL;
    }
}
