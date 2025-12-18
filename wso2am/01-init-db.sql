-- 01-init-db.sql: Inicialización básica de la base de datos para WSO2
-- Crea dos bases de datos separadas: shared_db y apim_db

-- Resetear la contraseña del usuario wso2user de manera explícita
ALTER USER wso2user WITH PASSWORD 'wso2pass';

-- Crear base de datos shared_db para gestión de usuarios y registro
CREATE DATABASE shared_db;

-- Crear base de datos apim_db para datos de API Manager
CREATE DATABASE apim_db;

-- Otorgar todos los privilegios en shared_db al usuario wso2user
GRANT ALL PRIVILEGES ON DATABASE shared_db TO wso2user;

-- Otorgar todos los privilegios en apim_db al usuario wso2user
GRANT ALL PRIVILEGES ON DATABASE apim_db TO wso2user;
