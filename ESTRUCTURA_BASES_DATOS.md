# Estructura de Directorios - WSO2 API Manager + PostgreSQL

```
fastapi_wso/
├── docker-compose.yml                          # Orquestación principal (4 servicios)
├── README.md                                   # Documentación principal (ACTUALIZADO)
├── CONFIGURACION_WSO2_POSTGRESQL.md            # Guía detallada (NUEVO)
│
├── wso2am/                                     # Configuración de WSO2
│   ├── Dockerfile                              # Imagen custom con JDBC de PostgreSQL
│   ├── master-datasources.xml                  # Datasources (ACTUALIZADO con 2 DBs)
│   ├── pg_hba.conf                             # Autenticación PostgreSQL (scram-sha-256)
│   │
│   ├── 01-init-db.sql                          # Script 1: Crea shared_db y apim_db
│   ├── 02-shared-db-schema.sql                 # Script 2: Tablas de shared_db (NUEVO)
│   ├── 03-apim-db-schema.sql                   # Script 3: Tablas de apim_db (NUEVO)
│
├── clientes/                                   # Microservicio FastAPI
│   ├── Dockerfile
│   ├── requirements.txt
│   └── app/
│       ├── main.py
│       ├── models.py
│       ├── schemas.py
│       ├── crud.py
│       └── database.py
│
└── productos/                                  # Microservicio FastAPI
    ├── Dockerfile
    ├── requirements.txt
    └── app/
        ├── main.py
        ├── models.py
        ├── schemas.py
        ├── crud.py
        └── database.py
```

---

## Flujo de Base de Datos

```
┌─────────────────────────────────────────────────────────────────────┐
│                    DOCKER COMPOSE NETWORK: wso2_net                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │          PostgreSQL 15 (wso2_postgres)                       │   │
│  │  Puerto externo: 5433 | Puerto interno: 5432                │   │
│  │  Usuario: wso2user | Contraseña: wso2pass                   │   │
│  │                                                              │   │
│  │  ┌─────────────┐              ┌────────────┐               │   │
│  │  │ shared_db   │              │  apim_db   │               │   │
│  │  │             │              │            │               │   │
│  │  │ 9 tablas:   │              │ 10 tablas: │               │   │
│  │  │ • um_user   │              │ • am_api   │               │   │
│  │  │ • um_role   │              │ • am_resource│             │   │
│  │  │ • um_permission│           │ • am_subscriber│           │   │
│  │  │ • reg_log   │              │ • am_subscription│         │   │
│  │  │ • idn_oauth │              │ • am_application│          │   │
│  │  │ ... (4 más) │              │ • am_application_key_m│    │   │
│  │  │             │              │ • am_tier  │               │   │
│  │  │ Usuario:    │              │ • ... (2+ más) │           │   │
│  │  │ • admin     │              │            │               │   │
│  │  │             │              │            │               │   │
│  │  │ Roles:      │              │ Tiers:     │               │   │
│  │  │ • admin     │              │ • Unlimited│               │   │
│  │  │ • Internal/*│              │ • Gold     │               │   │
│  │  └─────────────┘              │ • Silver   │               │   │
│  │       ↑                       │ • Bronze   │               │   │
│  │       │                       └────────────┘               │   │
│  │       └──────────────┬─────────────┘                       │   │
│  │                      │                                     │   │
│  └──────────────────────┼─────────────────────────────────────┘   │
│                         │                                          │
│  ┌──────────────────────┴──────────────────┐                      │
│  │       WSO2 API Manager (wso2am)         │                      │
│  │  Container: local/wso2am:custom         │                      │
│  │  Puerto HTTPS: 9443 (consola)           │                      │
│  │  Puerto Gateway HTTPS: 8243             │                      │
│  │  Puerto Gateway HTTP: 8280              │                      │
│  │                                         │                      │
│  │ Datasources configurados:               │                      │
│  │ • WSO2_SHARED_DB → shared_db            │                      │
│  │ • WSO2AM_DB → apim_db                   │                      │
│  │ • WSO2_CARBON_DB → shared_db            │                      │
│  │                                         │                      │
│  └─────────────────────────────────────────┘                      │
│       ↑                         ↑                                  │
│       │                         │                                  │
│  ┌────┴──────┐          ┌──────┴────┐                             │
│  │  clientes │          │ productos │                             │
│  │ (FastAPI) │          │ (FastAPI) │                             │
│  │ :8001     │          │ :8002     │                             │
│  └───────────┘          └───────────┘                             │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────┐
│            VOLÚMENES DOCKER (PERSISTENCIA)                       │
├──────────────────────────────────────────────────────────────────┤
│                                                                  │
│  • postgres_data                                                │
│    └─ /var/lib/postgresql/data (datos de PostgreSQL)            │
│                                                                  │
│  • wso2am_repo                                                  │
│    └─ /home/wso2carbon/repository (configuración de WSO2)       │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

---

## Orden de Ejecución de Scripts SQL

Durante `docker compose up -d`, se ejecutan automáticamente:

```
1️⃣  docker-entrypoint-initdb.d/01-init-db.sql
   ├─ ALTER USER wso2user WITH PASSWORD 'wso2pass'
   ├─ CREATE DATABASE shared_db
   ├─ CREATE DATABASE apim_db
   └─ GRANT ALL PRIVILEGES on ambas a wso2user

2️⃣  docker-entrypoint-initdb.d/02-shared-db-schema.sql
   └─ \c shared_db  (conectar a shared_db)
   ├─ CREATE TABLE um_user
   ├─ CREATE TABLE um_role
   ├─ CREATE TABLE um_permission
   ├─ ... (6 tablas más)
   └─ INSERT INTO um_user VALUES ('admin', ...)
   └─ INSERT INTO um_role VALUES ('admin', 'Internal/everyone', ...)

3️⃣  docker-entrypoint-initdb.d/03-apim-db-schema.sql
   └─ \c apim_db  (conectar a apim_db)
   ├─ CREATE TABLE am_api
   ├─ CREATE TABLE am_resource
   ├─ ... (8 tablas más)
   └─ INSERT INTO am_tier VALUES ('Unlimited', 'Gold', 'Silver', 'Bronze')
```

---

## Mapeo de Puertos

| Servicio | Contenedor | Host | Protocolo | Uso |
|----------|-----------|------|-----------|-----|
| wso2am | 9443 | 9443 | HTTPS | Consola administrativa, Publisher, DevPortal |
| wso2am | 8243 | 8243 | HTTPS | Gateway (APIs con HTTPS) |
| wso2am | 8280 | 8280 | HTTP | Gateway (APIs con HTTP) |
| wso2_postgres | 5432 | 5433 | TCP | Base de datos PostgreSQL |
| unicore-clientes | 80 | 8001 | HTTP | Microservicio de clientes |
| unicore-productos | 80 | 8002 | HTTP | Microservicio de productos |

---

## Flujo de Creación de una API

```
1. Usuario accede a https://localhost:9443/publisher

2. Crea una API:
   - Nombre: "Clientes API"
   - Versión: "1.0"
   - Contexto: "/clientes"
   - Backend: "http://unicore-clientes"
   
   ↓ Se genera UUID y se inserta en:
   📊 am_api (apim_db):
      - API_NAME = "Clientes API"
      - API_VERSION = "1.0"
      - CONTEXT = "/clientes"
      - UUID = <auto-generated>
      - STATUS = "CREATED"

3. Define recursos:
   - GET /clientes/{id}
   - POST /clientes
   - etc.
   
   ↓ Se crean entradas en:
   📊 am_resource (apim_db):
      - URL_PATTERN = "/clientes/{id}"
      - HTTP_METHOD = "GET"
      - API_ID = <referencia a am_api>

4. Publica la API
   
   ↓ Se actualiza STATUS en:
   📊 am_api (apim_db):
      - STATUS = "PUBLISHED"

5. Usuario crea una aplicación en DevPortal
   
   ↓ Se crean registros en:
   📊 am_application (apim_db):
      - NAME = "My App"
      - SUBSCRIBER_ID = <referencia a am_subscriber>
      - APPLICATION_STATUS = "APPROVED"
   
   📊 am_subscriber (shared_db):
      - USER_ID = "nombre_usuario"
      - EMAIL_ADDRESS = "usuario@example.com"

6. Genera claves API
   
   ↓ Se crean registros en:
   📊 am_application_key_mapping (apim_db):
      - CONSUMER_KEY = "xxxxxxxxxxxxx"
      - CONSUMER_SECRET = "yyyyyyyyyyyyy"
      - KEY_TYPE = "PRODUCTION"

7. Suscribe la aplicación a la API
   
   ↓ Se crea registro en:
   📊 am_subscription (apim_db):
      - API_ID = <referencia a am_api>
      - APPLICATION_ID = <referencia a am_application>
      - SUB_STATUS = "ACTIVE"
      - SUBSCRIPTION_TIER = "Unlimited"

8. Accede a través del gateway
   
   curl http://localhost:8280/clientes/1.0/clientes/123
   ↑ WSO2 valida:
   ✓ Usuario
   ✓ Aplicación
   ✓ Suscripción
   ✓ Tier (throttling)
   ✓ Políticas
   
   ↓ Luego proxea a:
   http://unicore-clientes/clientes/123
```

---

## Consideraciones de Seguridad

✅ **Implementadas en esta configuración:**
- PostgreSQL con autenticación scram-sha-256
- Contraseñas hasheadas en `um_user`
- Roles y permisos separados
- WSO2 con HTTPS en puerto 9443
- Aislamiento de red Docker (wso2_net)

⚠️ **Para Producción (recomendaciones adicionales):**
- Cambiar credenciales por defecto (admin/admin)
- Usar certificados SSL/TLS válidos
- Implementar WAF (Web Application Firewall)
- Limitar acceso a puerto 5433 (PostgreSQL) a red interna
- Configurar backups automáticos de PostgreSQL
- Habilitar logging y auditoría completa
- Usar variables de entorno para contraseñas (no hardcoded)
