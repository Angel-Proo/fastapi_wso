# Índice de Documentación - WSO2 API Manager + PostgreSQL

## 📚 Documentación Disponible

### 1. **README.md** (Principal)
- Requisitos de instalación
- Cómo levantar el entorno
- Accesos por defecto
- Cómo integrar APIs en WSO2
- Explicación de redes y puertos
- **Sección nueva:** Persistencia de APIs con dos bases de datos
- Instrucciones de conexión a PostgreSQL desde VS Code
- Comandos de verificación

**Cuándo leer:** Primero, para entender la configuración general.

---

### 2. **CONFIGURACION_WSO2_POSTGRESQL.md** (Técnico)
Guía técnica detallada sobre la configuración de WSO2 con PostgreSQL.

**Secciones:**
- Resumen de cambios realizados
- Estructura de bases de datos (shared_db y apim_db)
- Descripción de cada tabla
- Archivos modificados línea por línea
- Credenciales de acceso
- Flujo de funcionamiento
- Comandos útiles de verificación
- Ventajas de la configuración
- Próximos pasos recomendados
- Solución de problemas

**Cuándo leer:** Para entender en detalle cómo se configuró todo y por qué.

---

### 3. **ESTRUCTURA_BASES_DATOS.md** (Visual)
Documentación visual con diagramas y flujos.

**Secciones:**
- Estructura de directorios
- Diagrama de red Docker (ASCII art)
- Flujo de base de datos visual
- Orden de ejecución de scripts SQL
- Mapeo de puertos
- Flujo completo de creación de una API
- Consideraciones de seguridad

**Cuándo leer:** Para entender la arquitectura de forma visual y el flujo de datos.

---

### 4. **CHECKLIST_VERIFICACION.md** (Operacional)
Checklist para verificar que todo está funcionando correctamente.

**Secciones:**
- ✅ Estado actual de todos los servicios
- 🚀 Acceso a servicios (URLs y credenciales)
- 📋 Próximas acciones recomendadas (6 fases)
- 🔍 Comandos de verificación útiles
- 🐛 Solución de problemas comunes
- 📊 Estadísticas de la configuración
- 📝 Resumen de cambios realizados
- ✨ Características implementadas
- 🎯 Conclusión

**Cuándo leer:** Para verificar que todo está funcionando y para seguir los pasos de prueba.

---

## 🎯 Guía Rápida por Rol

### Soy Administrador / DevOps
**Lee en este orden:**
1. `README.md` - Para entender la estructura general
2. `CONFIGURACION_WSO2_POSTGRESQL.md` - Para detalles técnicos
3. `CHECKLIST_VERIFICACION.md` - Para operaciones y troubleshooting
4. `ESTRUCTURA_BASES_DATOS.md` - Para entender la arquitectura

### Soy Desarrollador de APIs
**Lee en este orden:**
1. `README.md` - Para ver cómo levantar el entorno
2. `CHECKLIST_VERIFICACION.md` - Para la guía de próximos pasos
3. `ESTRUCTURA_BASES_DATOS.md` - Para entender el flujo de creación de APIs
4. `CONFIGURACION_WSO2_POSTGRESQL.md` - Solo si necesitas customizar

### Necesito Resolver un Problema
**Ve directamente a:**
- `CHECKLIST_VERIFICACION.md` - Sección "Solución de problemas"
- `CONFIGURACION_WSO2_POSTGRESQL.md` - Sección "Solución de problemas"

### Necesito Entender la Arquitectura
**Lee:**
1. `ESTRUCTURA_BASES_DATOS.md` - Diagramas y flujos
2. `CONFIGURACION_WSO2_POSTGRESQL.md` - Detalles técnicos
3. `README.md` - Notas sobre redes y puertos

---

## 📖 Temas Cubiertos por Documento

| Tema | README | CONFIGURACION | ESTRUCTURA | CHECKLIST |
|------|--------|----------------|------------|-----------|
| Requisitos | ✅ | - | - | - |
| Levantar entorno | ✅ | - | - | - |
| Accesos por defecto | ✅ | ✅ | - | ✅ |
| Persistencia de APIs | ✅ | ✅ | ✅ | - |
| Estructura de DBs | - | ✅ | ✅ | - |
| Datasources | - | ✅ | - | - |
| Scripts SQL | ✅ | ✅ | ✅ | - |
| Creación de APIs | ✅ | ✅ | ✅ | ✅ |
| Redes y puertos | ✅ | - | ✅ | - |
| Conexión PostgreSQL | ✅ | - | - | ✅ |
| Comando de verificación | - | ✅ | - | ✅ |
| Flujo visual | - | - | ✅ | - |
| Troubleshooting | - | ✅ | - | ✅ |
| Fases de prueba | - | - | - | ✅ |
| Estadísticas | - | - | - | ✅ |

---

## 🔍 Búsqueda Rápida

### Quiero saber...

#### "Cómo levantar el entorno"
→ Leer `README.md`, sección "Cómo levantar el entorno"

#### "Cuáles son los puertos disponibles"
→ Leer `ESTRUCTURA_BASES_DATOS.md`, sección "Mapeo de puertos"
→ O `README.md`, sección "Notas sobre redes y puertos"

#### "Qué tablas se crearon"
→ Leer `CONFIGURACION_WSO2_POSTGRESQL.md`, sección "Estructura de Bases de Datos"
→ O `ESTRUCTURA_BASES_DATOS.md`, diagrama de BD

#### "Cómo crear una API"
→ Leer `README.md`, sección "Cómo integrar APIs en WSO2"
→ Luego `ESTRUCTURA_BASES_DATOS.md`, sección "Flujo de Creación de una API"

#### "Cómo conectar a PostgreSQL"
→ Leer `README.md`, sección "Cómo conectarse a PostgreSQL"
→ O `CONFIGURACION_WSO2_POSTGRESQL.md`, sección "Credenciales y Acceso"

#### "Qué cambios se hicieron"
→ Leer `CONFIGURACION_WSO2_POSTGRESQL.md`, sección "Archivos Modificados"
→ O `CHECKLIST_VERIFICACION.md`, sección "Cambios Realizados"

#### "Cómo resolver un error"
→ Leer `CHECKLIST_VERIFICACION.md`, sección "Solución de Problemas"
→ O `CONFIGURACION_WSO2_POSTGRESQL.md`, sección "Solución de Problemas"

#### "Cuál es la arquitectura"
→ Leer `ESTRUCTURA_BASES_DATOS.md` completamente
→ O `CONFIGURACION_WSO2_POSTGRESQL.md`, sección "Flujo de Funcionamiento"

#### "Cómo verificar que todo funciona"
→ Leer `CHECKLIST_VERIFICACION.md`, sección "Próximas Acciones"
→ O `CHECKLIST_VERIFICACION.md`, sección "Comandos de Verificación Útiles"

---

## 📊 Información en Cada Documento

### README.md
**Tipo:** Documentación general/operacional
**Tamaño:** ~400 líneas
**Público:** Todos
**Tono:** Informal, instructivo
**Contiene:** Instrucciones de uso día a día

### CONFIGURACION_WSO2_POSTGRESQL.md
**Tipo:** Documentación técnica
**Tamaño:** ~300 líneas
**Público:** Administradores, arquitectos
**Tono:** Formal, detallado
**Contiene:** Detalles de implementación

### ESTRUCTURA_BASES_DATOS.md
**Tipo:** Documentación técnica + visual
**Tamaño:** ~350 líneas
**Público:** Administradores, desarrolladores
**Tono:** Técnico, visual
**Contiene:** Diagramas, flujos, ASCII art

### CHECKLIST_VERIFICACION.md
**Tipo:** Documentación operacional
**Tamaño:** ~400 líneas
**Público:** Todos
**Tono:** Instructivo, práctico
**Contiene:** Pasos verificables, checklist

---

## ⚡ Acceso Rápido a Información Crítica

### Credenciales
```
WSO2:           admin / admin
PostgreSQL:     wso2user / wso2pass (puerto 5433)
```

### URLs
```
https://localhost:9443     (WSO2 Management)
https://localhost:9443/publisher  (API Publisher)
https://localhost:9443/devportal  (Developer Portal)
http://localhost:8280      (Gateway HTTP)
https://localhost:8243     (Gateway HTTPS)
```

### Bases de Datos
```
shared_db  → Usuarios, roles, permisos, OAuth
apim_db    → APIs, aplicaciones, suscripciones, tiers
```

### Scripts SQL
```
01-init-db.sql            → Crea bases de datos
02-shared-db-schema.sql   → Tablas de usuarios
03-apim-db-schema.sql     → Tablas de APIs
```

---

## 🔄 Flujo de Lectura Recomendado

```
┌─────────────────────────────────┐
│   Nuevo en el Proyecto          │
│   ↓                             │
├─────────────────────────────────┤
│ 1. Leer README.md (5 min)       │
│ 2. Leer CHECKLIST (10 min)      │
│ 3. Ejecutar comandos de         │
│    verificación (5 min)         │
│ 4. Acceder a WSO2 (5 min)       │
│ 5. Crear primera API (15 min)   │
├─────────────────────────────────┤
│   = 40 minutos de setup         │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│   Necesito Entender             │
│   Cómo Funciona                 │
│   ↓                             │
├─────────────────────────────────┤
│ 1. Leer ESTRUCTURA_BASES_DATOS   │
│ 2. Leer CONFIGURACION_WSO2       │
│ 3. Revisar archivos de config    │
├─────────────────────────────────┤
│   = 60 minutos de estudio       │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│   Tengo un Problema             │
│   ↓                             │
├─────────────────────────────────┤
│ 1. Ir a CHECKLIST_VERIFICACION   │
│ 2. Buscar "Solución de Problemas"│
│ 3. Ejecutar comandos             │
│ 4. Si no funciona:               │
│    Ir a CONFIGURACION_WSO2       │
│    Buscar palabra clave          │
├─────────────────────────────────┤
│   = 10-30 min dependiendo       │
└─────────────────────────────────┘
```

---

## 📝 Control de Versión

Esta documentación fue creada el **17 de diciembre de 2025** junto con:
- Actualización de `docker-compose.yml`
- Creación de `02-shared-db-schema.sql`
- Creación de `03-apim-db-schema.sql`
- Actualización de `master-datasources.xml`
- Actualización de `README.md`

**Versión:** 1.0 - Configuración WSO2 con PostgreSQL (Dos Bases de Datos)

---

## ✉️ Contacto

Para preguntas sobre la documentación:
- Revisar primero `CHECKLIST_VERIFICACION.md` - Sección "Solución de Problemas"
- Consultar `CONFIGURACION_WSO2_POSTGRESQL.md` - Sección "Solución de Problemas"
- Revisar logs de Docker: `docker logs wso2am` o `docker logs wso2_postgres`

---

**¡Bienvenido a WSO2 API Manager con PostgreSQL!**
