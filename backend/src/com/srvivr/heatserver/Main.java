package com.srvivr.heatserver;

import java.io.FileInputStream;
import java.util.Properties;

import javax.sql.DataSource;

import org.eclipse.jetty.server.Server;
import org.eclipse.jetty.servlet.ServletContextHandler;
import org.eclipse.jetty.servlet.ServletHolder;

import com.mchange.v2.c3p0.DataSources;

public class Main {
    public static void main(String[] args) throws Exception {
        Class.forName("com.mysql.jdbc.Driver").newInstance();

        Properties props = new Properties();
        props.load(new FileInputStream("config.properties"));

        String databaseHost = System.getenv("DB_HOST");
        String databaseName = System.getenv("DB_NAME");
        String databaseUser = System.getenv("DB_USER");
        String databasePassword = System.getenv("DB_PASSWORD");
        boolean production = "production".equals(System.getenv("RAILS_ENV"));
        if (production && (isBlank(databaseHost) || isBlank(databaseName) ||
                isBlank(databaseUser) || isBlank(databasePassword))) {
            throw new IllegalStateException("Production heatmap requires DB_HOST, DB_NAME, DB_USER, and DB_PASSWORD.");
        }

        String databaseUrl = props.getProperty("url");
        if (!isBlank(databaseHost)) {
            if (isBlank(databaseName)) {
                throw new IllegalStateException("DB_NAME is required when DB_HOST is set.");
            }
            databaseUrl = "jdbc:mysql://" + databaseHost + "/" + databaseName;
        }
        if (databaseUser != null) {
            props.setProperty("user", databaseUser);
        }
        if (databasePassword != null) {
            props.setProperty("password", databasePassword);
        }

        DataSource unpooledDataSource = DataSources.unpooledDataSource(databaseUrl, props);
        DataSource pooledDataSource = DataSources.pooledDataSource(unpooledDataSource);

        Server server = new Server(3001);
        ServletContextHandler context = new ServletContextHandler(ServletContextHandler.SESSIONS);
        context.setContextPath("/");
        server.setHandler(context);

        Heatmap heatmap = new Heatmap(new QuadTreeCachedMySqlSightingSource(pooledDataSource));
        context.addServlet(new ServletHolder(new HeatServlet(heatmap)), "/heatmap");
        context.addServlet(new ServletHolder(new CacheServlet("tiles/")), "/cache");

        server.start();

    }

    private static boolean isBlank(String value) {
        return value == null || value.length() == 0;
    }

}
