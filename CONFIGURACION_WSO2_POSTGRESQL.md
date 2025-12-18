# Configuración WSO2 API Manager con PostgreSQL

## Resumen de Cambios

Se ha actualizado la configuración de WSO2 API Manager para seguir exactamente la **documentación oficial de WSO2**, utilizando dos bases de datos separadas en lugar de una única base de datos.

### Referencia Oficial
- Documentación: https://apim.docs.wso2.com/en/latest/install-and-setup/setup/setting-up-databases/changing-default-databases/changing-to-postgresql/

---

## Estructura de Bases de Datos

### 1. Base de Datos: `shared_db`
**Propósito:** Gestión de usuarios y registro centralizado

**Tablas creadas:**
| Tabla | Descripción |
|-------|-------------|
| `um_user` | Usuarios del sistema (admin, etc.) |
| `um_role` | Roles disponibles (admin, Internal/everyone, etc.) |
| `um_user_role` | Asignación de roles a usuarios |
| `um_permission` | Permisos y recursos protegidos |
| `um_role_permission` | Relación entre roles y permisos |
| `um_user_permission` | Permisos directos de usuarios |
| `um_tenant` | Información de tenants |
| `reg_log_table` | Log de cambios en el registro |
| `idn_oauth_consumer_apps` | Aplicaciones OAuth registradas |

**Usuario por defecto:**
- Usuario: `admin`
- Roles: `admin`, `Internal/everyone`, `Internal/system`

### 2. Base de Datos: `apim_db`
**Propósito:** Datos específicos de API Manager

**Tablas creadas:**
| Tabla | Descripción |
|-------|-------------|
| `am_api` | Definiciones de APIs (nombre, versión, contexto, UUID) |
| `am_resource` | Recursos/endpoints de APIs (URLs, métodos HTTP) |
| `am_subscriber` | Usuarios que se han suscrito |
| `am_subscription` | Suscripciones de usuarios a APIs |
| `am_application` | Aplicaciones registradas para consumir APIs |
| `am_application_key_mapping` | Consumer keys y secrets (OAuth) |
| `am_tier` | Políticas de throttling/rate limiting |
| `am_api_domain_mapping` | Mapeos de dominios customizados |
| `am_api_comments` | Comentarios en APIs |
| `am_api_client_registration` | Registro de clientes de autenticación |

**Tiers predefinidos:**
- `Unlimited` - Sin límites (plan FREE)
- `Gold` - 100,000 requests/hora (plan PAID)
- `Silver` - 50,000 requests/hora (plan PAID)
- `Bronze` - 10,000 requests/hora (plan PAID)

---

## Archivos Modificados

### 1. `docker-compose.yml`
**Cambios:**
- Actualizado el servicio PostgreSQL para usar `POSTGRES_DB: postgres` (en lugar de `wso2am_db`)
- Añadidos tres scripts de inicialización en orden:
  - `01-init-db.sql` - Crea ambas bases de datos
  - `02-shared-db-schema.sql` - Crea tablas de `shared_db`
  - `03-apim-db-schema.sql` - Crea tablas de `apim_db`

### 2. `wso2am/master-datasources.xml`
**Cambios:**
- Reemplazados los datasources antiguos
- Ahora contiene tres datasources configurados:
  1. `WSO2_SHARED_DB` → `jdbc:postgresql://postgres:5432/shared_db`
  2. `WSO2AM_DB` → `jdbc:postgresql://postgres:5432/apim_db`
  3. `WSO2_CARBON_DB` → `jdbc:postgresql://postgres:5432/shared_db`

**Configuración de cada datasource:**
```xml
<configuration>
  <url>jdbc:postgresql://postgres:5432/DATABASE_NAME</url>
  <username>wso2user</username>
  <password>wso2pass</password>
  <driverClassName>org.postgresql.Driver</driverClassName>
  <maxActive>50</maxActive>
  <maxWait>60000</maxWait>
  <validationQuery>SELECT 1</validationQuery>
  <defaultAutoCommit>false</defaultAutoCommit>
  <testOnBorrow>true</testOnBorrow>
  <testWhileIdle>true</testWhileIdle>
  <validationInterval>30000</validationInterval>
</configuration>
```

### 3. `wso2am/01-init-db.sql`
**Cambios:**
- Ahora crea dos bases de datos en lugar de una:
  ```sql
  CREATE DATABASE shared_db;
  CREATE DATABASE apim_db;
  ```
- Otorga privilegios al usuario `wso2user` en ambas

### 4. `wso2am/02-shared-db-schema.sql` (NUEVO)
- Contiene la definición completa de tablas para `shared_db`
- Incluye índices para optimizar búsquedas
- Inserta datos iniciales (usuario admin, roles predefinidos)

### 5. `wso2am/03-apim-db-schema.sql` (NUEVO)
- Contiene la definición completa de tablas para `apim_db`
- Incluye índices en columnas clave
- Inserta tiers predefinidos (Unlimited, Gold, Silver, Bronze)

### 6. `README.md`
- Actualizada la sección "Persistencia de APIs en WSO2"
- Agregada documentación detallada sobre las dos bases de datos
- Mejoradas las instrucciones de conexión desde VS Code

---

## Credenciales y Acceso

### PostgreSQL
| Parámetro | Valor |
|-----------|-------|
| Host | `localhost` |
| Puerto | `5433` |
| Usuario | `wso2user` |
| Contraseña | `wso2pass` |
| Bases de datos | `shared_db`, `apim_db` |

### WSO2 API Manager
| Componente | URL | Usuario | Contraseña |
|------------|-----|---------|-----------|
| Publisher | https://localhost:9443/publisher | admin | admin |
| DevPortal | https://localhost:9443/devportal | admin | admin |
| Management | https://localhost:9443 | admin | admin |
| Gateway HTTP | http://localhost:8280/api/context/version | - | - |
| Gateway HTTPS | https://localhost:8243/api/context/version | - | - |

---

## Flujo de Funcionamiento

### 1. Inicio de Contenedores
```bash
docker compose up -d
```
En el primer inicio:
- PostgreSQL crea ambas bases de datos
- Se ejecutan los tres scripts SQL en orden
- WSO2 conecta a las datasources configuradas

### 2. Creación de una API en WSO2
Cuando creas una API en https://localhost:9443/publisher:
1. Se inserta registro en `am_api` (tabla apim_db)
2. Se crean entradas en `am_resource` para cada endpoint
3. Se asigna un UUID único
4. Se establece el tier de throttling (referencia a `am_tier`)

### 3. Suscripción de una Aplicación
Cuando una aplicación se suscribe a una API:
1. Se crea entrada en `am_application` (tabla apim_db)
2. Se registra en `am_subscriber` (tabla shared_db)
3. Se genera consumer key/secret en `am_application_key_mapping`
4. Se crea entrada en `am_subscription` vinculando app + API

### 4. Persistencia de Datos
- Los volúmenes de Docker garantizan persistencia:
  - `postgres_data` → Datos de PostgreSQL
  - `wso2am_repo` → Configuraciones de WSO2

---

## Comandos Útiles

### Verificar bases de datos creadas
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d postgres -c "\l"
```

### Ver tablas en shared_db
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d shared_db -c "\dt"
```

### Ver tablas en apim_db
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "\dt"
```

### Listar usuarios
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d shared_db -c "SELECT um_user_name, um_tenant_id FROM um_user;"
```

### Listar APIs creadas
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "SELECT api_name, api_version, context, status FROM am_api;"
```

### Listar tiers disponibles
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "SELECT tier, throttle_count, throttle_unit_time, tier_plan FROM am_tier;"
```

### Listar suscripciones activas
```bash
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "SELECT * FROM am_subscription WHERE sub_status = 'ACTIVE';"
```

---

## Ventajas de Esta Configuración

✅ **Sigue estándares oficiales de WSO2**
- Implementación exacta de la documentación oficial
- Compatible con futuras actualizaciones de WSO2

✅ **Separación de responsabilidades**
- `shared_db`: datos transversales (usuarios, roles, permisos)
- `apim_db`: datos específicos de APIs (definiciones, suscripciones)

✅ **Escalabilidad**
- Permite distribuir bases de datos en múltiples servidores
- Facilita backups y migraciones independientes

✅ **Persistencia garantizada**
- Volúmenes de Docker aseguran que los datos persisten
- Scripts SQL ejecutados automáticamente en primer inicio

✅ **Seguridad**
- Usuarios y roles gestionados por WSO2
- OAuth y keys de API en base de datos persistente
- Contraseñas hasheadas en `um_user`

---

## Próximos Pasos

1. **Acceder a WSO2:** https://localhost:9443 (usuario: admin, contraseña: admin)
2. **Crear una API:** Publisher → Create API
3. **Verificar persistencia:** Consultar `am_api` en base de datos
4. **Crear aplicaciones:** DevPortal → Applications → Create Application
5. **Suscribirse a APIs:** DevPortal → Subscribe to API

---

## Solución de Problemas

### "FATAL: database wso2user does not exist"
- Asegúrate de especificar `-d postgres` al conectar con psql
- O usa `docker compose down -v` y vuelve a levantar

### "ERROR: syntax error at or near "NOT""
- Significa que estás usando `CREATE DATABASE IF NOT EXISTS`
- PostgreSQL usa `CREATE DATABASE` sin `IF NOT EXISTS`
- Verifica que el script `01-init-db.sql` no tenga este error

### APIs no persisten después de reiniciar
- Verifica que los volúmenes de Docker estén creados: `docker volume ls`
- Comprueba que la base de datos está disponible: `docker exec ... psql ... \dt`
- Revisa los logs de WSO2: `docker logs wso2am`

---

## Referencias Adicionales

- [WSO2 API Manager - PostgreSQL Setup](https://apim.docs.wso2.com/en/latest/install-and-setup/setup/setting-up-databases/changing-default-databases/changing-to-postgresql/)
- [WSO2 Datasources Configuration](https://apim.docs.wso2.com/en/latest/install-and-setup/setup/setting-up-databases/changing-default-databases/changing-to-postgresql/#creating-the-datasource-connection-to-postgresql)
- [PostgreSQL JDBC Driver](https://jdbc.postgresql.org/)
