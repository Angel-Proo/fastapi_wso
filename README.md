# FastAPI + WSO2 API Manager - Orquestación con Docker Compose

Resumen:
- Este repo contiene dos microservicios FastAPI (`clientes` y `productos`) y un `docker-compose.yml` que levanta WSO2 API Manager para exponer las APIs.

Requisitos:
- Docker y Docker Compose instalados en Windows.
- Puerto 9443, 8280 y 8243 libres en la máquina anfitriona.

Archivos importantes:
- `docker-compose.yml` - Orquesta WSO2 y los dos servicios.
- `clientes/Dockerfile`, `productos/Dockerfile` - Dockerfiles de los servicios.

Cómo levantar el entorno (desde la raíz del repo):

```powershell
docker-compose up --build
```

Accesos por defecto:
- WSO2 Management / Publisher / Devportal: https://localhost:9443 (usuario/clave por defecto: `admin`/`admin`) - cambiar por seguridad.
- Servicio `unicore-clientes`: http://localhost:8001
- Servicio `unicore-productos`: http://localhost:8002

Cómo integrar APIs en WSO2 (resumen):
1. Abrir la consola de Publisher en https://localhost:9443/publisher
2. Crear una nueva API, en la sección Backend Endpoint usar `http://unicore-clientes:80` o `http://unicore-productos:80`.
   - En el entorno de Docker Compose, WSO2 resuelve los nombres de servicio (`unicore-clientes`, `unicore-productos`) dentro de la red `wso2_net`.
3. Publicar la API y suscribir una aplicación en Developer Portal.
4. Probar vía gateway HTTP: http://localhost:8280/<contexto-de-la-api>/1.0

Notas sobre redes y puertos:
- Dentro de la red Docker `wso2_net`, los servicios se resuelven por su nombre de servicio (`unicore-clientes`, `unicore-productos`) y exponen internamente el puerto `80`.
- En el host se han mapeado a `8001` y `8002` respectivamente para pruebas directas.

Persistencia de APIs en WSO2:

#### Estructura de Bases de Datos (Siguiendo Documentación Oficial WSO2)

Se han creado **dos bases de datos separadas** siguiendo el estándar oficial de WSO2:

**1. `shared_db` - Base de datos compartida**
   - Almacena datos de gestión de usuarios y registro
   - Tablas principales:
     - `um_user` - Usuarios del sistema
     - `um_role` - Roles disponibles
     - `um_user_role` - Asignación de roles a usuarios
     - `um_permission` - Permisos del sistema
     - `reg_log_table` - Log de cambios en el registro
     - `idn_oauth_consumer_apps` - Aplicaciones OAuth registradas

**2. `apim_db` - Base de datos de API Manager**
   - Almacena datos específicos de gestión de APIs
   - Tablas principales:
     - `am_api` - Definición de APIs (nombre, versión, contexto, UUID)
     - `am_resource` - Recursos/endpoints de cada API (URL, métodos HTTP)
     - `am_subscriber` - Usuarios que se han suscrito a APIs
     - `am_subscription` - Suscripciones de usuarios a APIs
     - `am_application` - Aplicaciones registradas para consumir APIs
     - `am_application_key_mapping` - Claves API y consumer secrets
     - `am_tier` - Políticas de throttling (Unlimited, Gold, Silver, Bronze)
     - `am_api_domain_mapping` - Mapeos de dominios customizados
     - `am_api_comments` - Comentarios en APIs
     - `am_api_client_registration` - Registro de clientes de Auth

#### Configuración de Datasources

El archivo `wso2am/master-datasources.xml` contiene tres datasources:

```xml
<datasource>
  <name>WSO2_SHARED_DB</name>  <!-- Para datos compartidos -->
  <url>jdbc:postgresql://postgres:5432/shared_db</url>
</datasource>

<datasource>
  <name>WSO2AM_DB</name>       <!-- Para datos de API Manager -->
  <url>jdbc:postgresql://postgres:5432/apim_db</url>
</datasource>

<datasource>
  <name>WSO2_CARBON_DB</name>  <!-- Para operaciones locales de Carbon -->
  <url>jdbc:postgresql://postgres:5432/shared_db</url>
</datasource>
```

#### Inicialización Automática

Los scripts de inicialización se ejecutan automáticamente en el primer arranque:

1. **`01-init-db.sql`** - Crea ambas bases de datos y otorga permisos
2. **`02-shared-db-schema.sql`** - Crea tablas para gestión de usuarios y registro
3. **`03-apim-db-schema.sql`** - Crea tablas para APIs y aplicaciones

#### Volúmenes para Persistencia

- `postgres_data` - Persiste los datos de PostgreSQL entre reinicios
- `wso2am_repo` - Persiste configuraciones y artefactos de WSO2

#### Flujo de Creación de APIs

Cuando creas una API en WSO2:
1. Se inserta un registro en `am_api` con los detalles (nombre, versión, contexto)
2. Por cada recurso/endpoint, se inserta en `am_resource`
3. Al publicar, se pueden crear suscripciones en `am_subscription`
4. Las aplicaciones que consumen la API generan registros en `am_application` y `am_application_key_mapping`

Cómo conectarse a PostgreSQL desde Visual Studio Code:

#### Credenciales de Conexión
- **Host**: `localhost` (o `127.0.0.1`)
- **Puerto**: `5433` (nota: es 5433, no 5432, para evitar conflicto con PostgreSQL local)
- **Usuario**: `wso2user`
- **Contraseña**: `wso2pass`
- **Bases de datos disponibles**:
  - `shared_db` - Gestión de usuarios y registro
  - `apim_db` - APIs, aplicaciones y suscripciones

#### Pasos para conectarse desde VS Code con SQLTools

1. Instala la extensión **"SQLTools"** (https://marketplace.visualstudio.com/items?itemName=mtxr.sqltools)
2. Abre la paleta de comandos (`Ctrl+Shift+P`) y busca **"SQLTools: Add New Connection"**
3. Elige **PostgreSQL**
4. Rellena los datos:
   - **Connection name**: `WSO2_Databases` (o el nombre que prefieras)
   - **Server Address**: `localhost`
   - **Port**: `5433` (importante: es 5433, no 5432)
   - **Database**: Deja vacío para conectar a `postgres` o selecciona `shared_db` o `apim_db`
   - **Username**: `wso2user`
   - **Password**: `wso2pass`
   - **Ask for password**: Desactivado
5. Prueba la conexión (`Test Connection`)
6. Una vez conectada, podrás explorar las tablas, ejecutar queries, etc.

#### Verificación de Bases de Datos

Desde la terminal, puedes verificar que las bases de datos fueron creadas correctamente:

```bash
# Listar todas las bases de datos
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d postgres -c "\l"

# Ver tablas en shared_db
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d shared_db -c "\dt"

# Ver tablas en apim_db
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "\dt"

# Verificar usuarios creados
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d shared_db -c "SELECT um_user_name FROM um_user;"

# Verificar tiers de API disponibles
docker exec -e PGPASSWORD='wso2pass' wso2_postgres psql -U wso2user -d apim_db -c "SELECT * FROM am_tier;"
```

#### Alternativa: Cadena de Conexión Rápida

Puedes usar la cadena de conexión directa en SQLTools o desde línea de comandos:

- Para `shared_db`: `postgresql://wso2user:wso2pass@localhost:5433/shared_db`
- Para `apim_db`: `postgresql://wso2user:wso2pass@localhost:5433/apim_db`


Documentación de `docker-compose.yml` línea a línea
- El archivo está en la raíz: [docker-compose.yml](docker-compose.yml)

Explicación por bloques (líneas agrupadas por función):

- `version: '3.8'` : especifica la versión del formato de Compose.

- `services:` : inicia la sección de servicios gestionados por Compose.

- `wso2am:` : servicio que usa la imagen de WSO2 API Manager (all-in-one).
  - `image: wso2/wso2am:latest` : imagen oficial de WSO2 (versión latest; puedes cambiar a una versión específica como `4.1.0` si lo prefieres).
  - `container_name: wso2am` : nombre del contenedor para referencia fácil.
  - `restart: unless-stopped` : política de reinicio automática.
  - `ports:` : puertos publicados al host:
    - `9443:9443` — Consola/console HTTPS (Publisher/Developer/Management)
    - `8243:8243` — Gateway HTTPS (tráfico de APIs sobre TLS)
    - `8280:8280` — Gateway HTTP (tráfico de APIs sin TLS)
  - `volumes:` : persiste la carpeta `repository` para conservar configuraciones, logs y despliegues entre reinicios.
  - `networks:` : conecta WSO2 a la red `wso2_net` (permite resolución de nombres entre servicios).

- `clientes:` : servicio FastAPI para clientes.
  - `build: ./clientes` : construye la imagen usando el `Dockerfile` en `clientes`.
  - `container_name: unicore-clientes` : nombre del contenedor.
  - `ports: "8001:80"` : mapea el puerto interno `80` (donde uvicorn escucha) al `8001` del host.
  - `networks:` : se une a `wso2_net` para ser alcanzable desde WSO2 por el nombre `unicore-clientes:80`.
  - `depends_on: - wso2am` : ordena arranque (WSO2 se intentará iniciar primero).

- `productos:` : servicio FastAPI para productos (idéntico a `clientes` salvo nombre y puerto mapeado `8002`).

- `volumes:` : define volúmenes persistentes a nivel compose.
  - `wso2am_repo:` : volumen usado por WSO2 para persistencia.

- `networks:` : define redes personalizadas.
  - `wso2_net:` : red tipo `bridge` que aísla y permite resolución DNS entre servicios.

Consejos prácticos y solución de problemas:
- Si WSO2 tarda en arrancar, usa `docker-compose logs -f wso2am` para ver progreso.
- Desde WSO2, configura el endpoint backend apuntando a `http://unicore-clientes:80` o `http://unicore-productos:80` (no uses `localhost` dentro de WSO2).
- Si en Windows tienes WSL2, Docker Desktop suele hacer NAT; usa `localhost` para puertos publicados.

Siguientes pasos opcionales que puedo hacer por ti:
- Generar automáticamente una API en WSO2 que apunte a `unicore-clientes` y `unicore-productos` usando una definición OpenAPI y la API de import de WSO2.
- Añadir una configuración de `docker-compose.override.yml` para desarrollo local.