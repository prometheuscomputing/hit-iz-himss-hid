#!/bin/bash
DB_HOST="${DB_HOST:-container-mysql}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-tool}"
DB_PASSWORD="${DB_PASSWORD:-db_password}"
DB_NAME="${DB_NAME:-toolname}"
DB_ACCOUNT_NAME="${DB_ACCOUNT_NAME:-${DB_NAME}_account}"

cat > /usr/local/tomcat/conf/context.xml <<XML
<?xml version="1.0" encoding="UTF-8"?>
<Context>
  <WatchedResource>WEB-INF/web.xml</WatchedResource>
  <WatchedResource>WEB-INF/tomcat-web.xml</WatchedResource>
  <WatchedResource>\${catalina.base}/conf/web.xml</WatchedResource>

  <!-- Pool settings use the DBCP2 names Tomcat 9 reads. The old file had the
       DBCP1 names (maxActive, maxWait), which Tomcat 9 ignores, so each pool
       ran with 8 connections and an unbounded wait. Saving a validation holds
       one connection while it asks the same pool for a second one, so once
       eight requests each held one, every thread waited on the others and the
       tool stayed frozen until the task was replaced (the two immunization
       suites on 2026-10-19 and 2026-10-20; this tool runs the same framework
       code). maxWaitMillis turns exhaustion into an error after ten seconds
       that frees its connections instead of a freeze; removeAbandoned closes
       and logs a connection held past five minutes. Sized at 8 and 12 so
       that all tools together stay under the connection limit of the shared
       database. -->
  <Resource auth="Container"
    driverClassName="com.mysql.jdbc.Driver" maxTotal="8" maxIdle="8"
    maxWaitMillis="10000" validationQuery="SELECT 1" validationQueryTimeout="5"
    removeAbandonedOnBorrow="true" removeAbandonedTimeout="300" logAbandoned="true"
    name="jdbc/base_tool_account_jndi"
    password="${DB_PASSWORD}" type="javax.sql.DataSource"
    url="jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_ACCOUNT_NAME}"
    username="${DB_USER}" />
  <Resource auth="Container"
    driverClassName="com.mysql.jdbc.Driver" maxTotal="12" maxIdle="6"
    maxWaitMillis="10000" validationQuery="SELECT 1" validationQueryTimeout="5"
    removeAbandonedOnBorrow="true" removeAbandonedTimeout="300" logAbandoned="true"
    name="jdbc/base_tool_jndi"
    password="${DB_PASSWORD}" type="javax.sql.DataSource"
    url="jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}"
    username="${DB_USER}" />

  <Resources cacheMaxSize="512000" />
  <CookieProcessor sameSiteCookies="strict" />
</Context>
XML

echo "context.xml rewritten: ${DB_HOST}:${DB_PORT}, user=${DB_USER}, db=${DB_NAME}/${DB_ACCOUNT_NAME}"
rm -rf /usr/local/tomcat/webapps.dist
exec catalina.sh run
