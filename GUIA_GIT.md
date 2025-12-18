# GUÍA DE GIT - WSO2 API Manager + PostgreSQL

## Quick Start Git

```bash
# 1. Inicializar repositorio (si aún no está hecho)
git init

# 2. Configurar usuario global (una sola vez)
git config --global user.name "Tu Nombre"
git config --global user.email "tu.email@ejemplo.com"

# 3. Agregrar todos los archivos
git add .

# 4. Hacer commit inicial
git commit -m "Configuración inicial: WSO2 API Manager + PostgreSQL"

# 5. Agregar repositorio remoto (si tienes uno en GitHub, GitLab, etc.)
git remote add origin https://github.com/tuusername/fastapi_wso.git

# 6. Hacer push a la rama principal
git branch -M main
git push -u origin main
```

---

## Estructura de Ramas Recomendada

### Rama Principal: `main`
- Código estable, listo para producción
- Solo recibe merges desde `release` y hotfixes
- Protegida: requiere pull request y approval

### Rama de Desarrollo: `develop`
- Código en desarrollo
- Base para feature branches
- Integración continua activa

### Feature Branches: `feature/*`
```bash
git checkout -b feature/crear-nueva-api
git commit -m "Feat: Crear nueva API de usuarios"
git push origin feature/crear-nueva-api
# → Crear Pull Request en GitHub/GitLab
```

### Bugfix Branches: `bugfix/*`
```bash
git checkout -b bugfix/corregir-autenticacion
git commit -m "Fix: Corregir error de autenticación"
git push origin bugfix/corregir-autenticacion
```

### Hotfix Branches: `hotfix/*`
```bash
git checkout -b hotfix/seguridad-critica
git commit -m "Hotfix: Parche de seguridad crítica"
git push origin hotfix/seguridad-critica
# → Merge directo a main y develop
```

---

## Archivo .env - Manejo Seguro

### ✅ HACER:

```bash
# 1. Crear archivo .env local (NO será versionado)
cp .env.example .env

# 2. Editar .env con valores reales
# WSO2_ADMIN_PASSWORD=tu_contraseña_real
# POSTGRES_PASSWORD=tu_contraseña_real

# 3. Verificar que .env no está en Git
git status
# → .env debe estar rojo (no staged)

# 4. Editar .env solo localmente
# Los cambios nunca se commitean
```

### ❌ NO HACER:

```bash
# ❌ NO versionear archivo .env
git add .env
git commit -m "Add credentials"  # ¡MAL!

# ❌ NO incluir contraseñas en docker-compose.yml
# ❌ NO incluir secretos en commits
# ❌ NO hacer push de .env al repositorio remoto
```

---

## Commits - Guía de Mensajes

### Formato recomendado
```
<tipo>(<scope>): <sujeto>

<descripción>

<footer>
```

### Tipos de commit
```
feat:     Nueva funcionalidad
fix:      Corrección de bug
docs:     Cambios de documentación
style:    Cambios de formato (sin funcionalidad)
refactor: Refactorización de código
test:     Agregación de tests
chore:    Cambios de build, CI, etc.
```

### Ejemplos válidos:
```bash
git commit -m "feat(api): Crear endpoint para listar usuarios"
git commit -m "fix(auth): Corregir validación de token JWT"
git commit -m "docs: Actualizar README con instrucciones de setup"
git commit -m "refactor(database): Simplificar queries de PostgreSQL"
git commit -m "test(api): Agregar tests para endpoint de clientes"
git commit -m "chore(docker): Actualizar versión de PostgreSQL a 15"
```

---

## Ignorar Cambios Locales

Si necesitas hacer cambios locales que NO quieres versionear:

```bash
# Ignorar cambios en archivo sin unstaging
git update-index --skip-worktree archivo.txt

# Dejar de ignorar
git update-index --no-skip-worktree archivo.txt

# Ver archivos ignorados de esta forma
git ls-files -v | grep ^S
```

---

## Pull Request (PR) - Buenas Prácticas

### 1. Crear una rama para tu feature
```bash
git checkout -b feature/mi-caracteristica
```

### 2. Hacer commits lógicos y claros
```bash
git commit -m "feat: Agregar validación de email"
git commit -m "test: Agregar test para validación"
```

### 3. Actualizar con cambios de develop
```bash
git fetch origin
git rebase origin/develop
# o
git merge origin/develop
```

### 4. Hacer push
```bash
git push origin feature/mi-caracteristica
```

### 5. En GitHub/GitLab:
- Crear Pull Request desde tu rama a `develop`
- Escribir descripción clara del cambio
- Esperar review y aprobación
- Mergear cuando esté aprobado

---

## Sincronizar con Repositorio Remoto

```bash
# Traer cambios del remoto
git fetch origin

# Ver estado local vs remoto
git status

# Actualizar rama local con cambios remotos
git pull origin main

# Ver historial de commits
git log --oneline -n 10

# Ver diferencias entre ramas
git diff main develop

# Crear una rama basada en remoto
git checkout -b local-branch origin/remote-branch
```

---

## Deshacer Cambios

### Deshacer cambios no commiteados
```bash
# Ver estado
git status

# Deshacer cambios en archivo específico
git checkout -- archivo.txt

# Deshacer todos los cambios
git checkout -- .

# Limpiar archivos no tracked
git clean -fd
```

### Deshacer commits
```bash
# Deshacer último commit (keep changes)
git reset --soft HEAD~1

# Deshacer último commit (discard changes)
git reset --hard HEAD~1

# Revertir commit específico (crear nuevo commit)
git revert COMMIT_HASH
```

---

## Resolución de Conflictos

Cuando hay conflictos en merge:

```bash
# 1. Ver estado
git status
# Archivos con conflictos aparecen como "both modified"

# 2. Editar archivos con conflictos
# Git marca conflictos con:
# <<<<<<< HEAD
# Tu código
# =======
# Código de otra rama
# >>>>>>> rama-otra

# 3. Resolver conflictos manualmente en el editor

# 4. Marcar como resuelto
git add archivo-resuelto.txt

# 5. Completar merge
git commit -m "Merge: Resolver conflictos"
```

---

## Comandos Útiles

```bash
# Ver todas las ramas
git branch -a

# Ver commits recientes
git log --oneline -n 10

# Ver quién cambió cada línea
git blame archivo.txt

# Ver cambios no commiteados
git diff

# Ver cambios staged
git diff --cached

# Crear tag para release
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0

# Ver tags
git tag -l

# Buscar en historial
git log --grep="palabra clave"

# Ver cambios entre commits
git diff COMMIT1 COMMIT2

# Limpiar ramas eliminadas del remoto
git fetch --prune
```

---

## Flujo de Trabajo Completo - Ejemplo

```bash
# 1. Empezar desde develop actualizado
git checkout develop
git pull origin develop

# 2. Crear feature branch
git checkout -b feature/agregar-throttling

# 3. Hacer cambios
# ... editar archivos ...
git add .
git commit -m "feat(tier): Agregar política de throttling Gold"

# 4. Más cambios
# ... más ediciones ...
git add .
git commit -m "test(tier): Agregar tests para throttling"

# 5. Actualizar con cambios remotos
git fetch origin
git rebase origin/develop

# 6. Hacer push
git push origin feature/agregar-throttling

# 7. En GitHub: Crear PR, request review

# 8. Una vez aprobado, mergear desde UI

# 9. Actualizar local
git checkout develop
git pull origin develop

# 10. Eliminar rama local
git branch -d feature/agregar-throttling
```

---

## Protección de Ramas (GitHub/GitLab)

Recomendaciones para ramas principales:

### Rama `main`
- ✅ Requiere pull request para cambios
- ✅ Requiere review y approval
- ✅ Requiere que tests pasen
- ✅ Requiere branch actualizada con develop
- ✅ Restringe quién puede hacer push (solo admin)

### Rama `develop`
- ✅ Requiere pull request para cambios
- ✅ Requiere review y approval
- ✅ Requiere que tests pasen

### Rama `feature/*`
- No requiere protección
- Cualquiera puede hacer push

---

## CI/CD Integration

Configurar acciones automáticas en Git:

```bash
# Ver workflows disponibles
ls -la .github/workflows/

# Crear archivo para tests automáticos
.github/workflows/tests.yml

# Crear archivo para linting
.github/workflows/lint.yml

# Los workflows se ejecutan automáticamente en:
# - Push a rama principal
# - Pull Request
# - Scheduled
```

---

## Ayuda y Troubleshooting

```bash
# Ayuda general de Git
git help

# Ayuda para comando específico
git help commit

# Ver configuración
git config --list

# Ver remote URL
git remote -v

# Cambiar remote URL
git remote set-url origin https://github.com/nuevo-url.git

# Ver rama actual
git branch

# Ver última linea de cada rama
git branch -vv
```

---

## .gitignore - Verificación

```bash
# Ver qué archivos serían ignorados
git check-ignore -v *

# Ver archivos que Git no está ignorando pero debería
git status -u

# Forzar agregar archivo ignorado
git add -f archivo.txt

# Deixar de ignorar archivo
git rm --cached archivo.txt
```

---

## Estrategia de Merge Recomendada

### Para Features pequeños: Squash & Merge
```bash
# Combina todos los commits en uno
# Bueno para mantener historial limpio
```

### Para Features grandes: Merge Commit
```bash
# Mantiene historial de commits individual
# Mejor para auditoría
```

### Para Hotfixes: Fast Forward
```bash
# Integración rápida de urgencias
```

---

## Backup y Recovery

```bash
# Crear respaldo de rama
git branch backup-mi-rama

# Restaurar desde backup
git checkout backup-mi-rama

# Ver commits "huérfanos"
git reflog

# Recuperar commit deletado
git checkout COMMIT_HASH
```

---

## Conclusión

Este proyecto está configurado para:
- ✅ Control de versión limpio
- ✅ Seguridad (no versionear .env, logs, datos)
- ✅ Colaboración (ramas, PRs)
- ✅ Integridad (tags, releases)

**¡Listo para trabajar en equipo!** 🚀
