FROM wso2/wso2am:latest

ARG PGJDBC_VERSION=42.5.4

USER root

# Instala utilidades y descarga el driver JDBC de PostgreSQL
RUN apt-get update \
  && apt-get install -y --no-install-recommends curl ca-certificates \
  && curl -fSL "https://repo1.maven.org/maven2/org/postgresql/postgresql/${PGJDBC_VERSION}/postgresql-${PGJDBC_VERSION}.jar" -o /tmp/postgresql-${PGJDBC_VERSION}.jar \
  && mkdir -p /home/wso2carbon/repository/components/lib/ \
  && mv /tmp/postgresql-${PGJDBC_VERSION}.jar /home/wso2carbon/repository/components/lib/ \
  && apt-get remove -y curl \
  && rm -rf /var/lib/apt/lists/* /tmp/*

# Copiar la configuración de datasources (ajusta si necesitas nombres/credenciales distintas)
COPY master-datasources.xml /home/wso2carbon/repository/conf/datasources/master-datasources.xml

USER wso2carbon
