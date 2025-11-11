# Taller Docker - Sistema de Catálogo con Microservicios

Proyecto de ejemplo que implementa una arquitectura de microservicios usando Docker Compose, con una API REST en Node.js, base de datos PostgreSQL y reverse proxy con Nginx.

## Estructura del Proyecto

```
.
├── Catalogo/               # Servicio de API REST
│   ├── Dockerfile         # Configuración para construir la imagen
│   ├── package.json       # Dependencias de Node.js
│   └── src/
│       └── index.js       # Código de la API (Express + PostgreSQL)
│
├── db/                    # Configuración de la base de datos
│   └── seed.sql          # Script de inicialización con datos de prueba
│
├── reverse-proxy/         # Configuración del proxy inverso
│   └── nginx.conf        # Configuración de Nginx con headers de seguridad
│
├── docker-compose.yml     # Orquestación de todos los servicios
├── Makefile              # Comandos útiles para gestionar el proyecto
├── .env                  # Variables de entorno (credenciales de BD)
└── .dockerignore         # Archivos excluidos del build de Docker
```

## Servicios

### 1. Base de Datos (PostgreSQL)
- **Imagen**: `postgres:15-alpine`
- **Puerto interno**: 5432
- **Red**: backend (privada)
- **Volumen**: `pgdata` para persistencia de datos
- **Inicialización**: El archivo `db/seed.sql` se ejecuta automáticamente al crear el contenedor

### 2. API (Node.js + Express)
- **Build**: Se construye desde `./Catalogo/Dockerfile`
- **Puerto interno**: 3000
- **Redes**: backend (para conectar con BD) y edge (para recibir del proxy)
- **Endpoints**:
  - `GET /` - Info de la API
  - `GET /health` - Healthcheck
  - `GET /items` - Listado de items desde la BD

### 3. Reverse Proxy (Nginx)
- **Imagen**: `nginx:1.25-alpine`
- **Puerto expuesto**: 8080 (host) → 80 (contenedor)
- **Red**: edge (pública)
- **Función**: Punto de entrada único al sistema, añade headers de seguridad

## Redes

- **edge**: Red pública donde se comunican el proxy y la API
- **backend**: Red privada donde se comunican la API y la base de datos

Este diseño asegura que la base de datos no sea accesible directamente desde el exterior.

## Requisitos

- Docker Desktop instalado y corriendo
- Make (opcional, para usar el Makefile)

## Instalación y Uso

### Levantar el sistema completo

```bash
docker compose up -d --build
```

O usando el Makefile:

```bash
make up
```

### Verificar que los servicios estén corriendo

```bash
docker compose ps
```

### Probar la API

```bash
# Endpoint raíz
curl http://localhost:8080/

# Obtener items
curl http://localhost:8080/items

# Healthcheck
curl http://localhost:8080/health
```

### Ver logs en tiempo real

```bash
docker compose logs -f

# O solo de un servicio específico
docker compose logs -f api
```

### Escalar la API (múltiples réplicas)

```bash
docker compose up -d --scale api=3
```

O con Make:

```bash
make scale N=3
```

### Detener el sistema

```bash
docker compose down
```

Para detener y eliminar también los volúmenes:

```bash
docker compose down -v
```

O con Make:

```bash
make down-clean
```

## Comandos del Makefile

| Comando | Descripción |
|---------|-------------|
| `make up` | Levanta todos los servicios |
| `make down` | Detiene los servicios |
| `make down-clean` | Detiene y elimina volúmenes |
| `make logs` | Muestra logs en tiempo real |
| `make ps` | Lista servicios corriendo |
| `make scale N=X` | Escala la API a X réplicas |
| `make backup` | Genera backup de la BD |
| `make restore` | Restaura backup de la BD |
| `make images` | Muestra tamaño de la imagen |

## Persistencia de Datos

Los datos de PostgreSQL se guardan en un volumen Docker llamado `pgdata`. Esto significa que:

- Los datos persisten aunque se detenga el contenedor
- Solo se pierden si ejecutas `docker compose down -v`
- Se pueden hacer backups con `make backup`

## Seguridad Implementada

1. **Multi-stage build**: Imagen final más ligera sin dependencias de desarrollo
2. **Usuario no-root**: La API corre con un usuario sin privilegios
3. **Separación de redes**: La BD no es accesible desde el exterior
4. **Headers de seguridad**: Nginx añade headers para prevenir ataques comunes
5. **Puerto único expuesto**: Solo el puerto 8080 está abierto al host

## Variables de Entorno (.env)

```env
# Configuración de la API
DB_HOST=db
DB_USER=workshop_user
DB_PASSWORD=mi_clave_secreta_123
DB_NAME=workshop_db
DB_PORT=5432

# Configuración de Postgres
POSTGRES_USER=workshop_user
POSTGRES_DB=workshop_db
POSTGRES_PASSWORD=mi_clave_secreta_123
```

## Troubleshooting

### Los contenedores no levantan
```bash
docker compose logs
```

### Error de conexión a la BD
Verifica que las credenciales en `.env` coincidan y que el servicio `db` esté healthy:
```bash
docker compose ps
```

### Puerto 8080 ocupado
Cambia el puerto en `docker-compose.yml` en la sección del proxy:
```yaml
ports:
  - "8081:80"  # Usar 8081 en lugar de 8080
```

### Limpiar todo y empezar de cero
```bash
docker compose down -v
docker system prune -a
```

## Pasos para Correr el Proyecto

### 1. Preparación inicial
```bash
# Clonar o ubicarse en el directorio del proyecto
cd "Taller Docker"

# Verificar que Docker esté corriendo
docker --version
docker compose version
```

### 2. Construir y levantar los servicios
```bash
# Levantar todo el sistema (construcción automática)
docker compose up -d --build

# O usando Make
make up
```

### 3. Verificar que todo esté funcionando
```bash
# Ver estado de los contenedores
docker compose ps

# Deberías ver:
# - db: Up (healthy)
# - api: Up 
# - proxy: Up
```

### 4. Ver logs para confirmar inicialización
```bash
# Ver logs de todos los servicios
docker compose logs

# Ver solo logs de la API
docker compose logs api

# Seguir logs en tiempo real
docker compose logs -f
```

## Probar Endpoints

### Usando curl (Git Bash, WSL o Linux/Mac)

```bash
# 1. Endpoint raíz - Info general de la API
curl http://localhost:8080/

# Respuesta esperada:
# {
#   "message": "API del catálogo funcionando",
#   "host": "05e9b529cbc0",
#   "endpoints": ["/health", "/items"]
# }

# 2. Healthcheck - Verificar que la API esté viva
curl http://localhost:8080/health

# Respuesta esperada:
# {"status":"ok"}

# 3. Items - Obtener todos los productos
curl http://localhost:8080/items

# Respuesta esperada:
# {
#   "host": "05e9b529cbc0",
#   "items": [
#     {"id": 1, "name": "Laptop", "price": 1500},
#     {"id": 2, "name": "Teclado", "price": 100},
#     {"id": 3, "name": "Mouse", "price": 50}
#   ]
# }
```

### Usando PowerShell (Windows)

```powershell
# 1. Endpoint raíz
Invoke-RestMethod http://localhost:8080/

# 2. Healthcheck
Invoke-RestMethod http://localhost:8080/health

# 3. Items (con formato)
$data = Invoke-RestMethod http://localhost:8080/items
$data.items | Format-Table id, name, price
```

### Usando el navegador

Abre en tu navegador:
- http://localhost:8080/
- http://localhost:8080/health
- http://localhost:8080/items

## Backup y Restore

### Hacer un Backup

```bash
# Método 1: Usando Make
make backup

# Método 2: Manualmente
docker compose exec db pg_dump -U workshop_user -d workshop_db > backup.sql

# Verificar que se creó el archivo
ls -lh backup.sql  # Linux/Mac
dir backup.sql     # Windows
```

El archivo `backup.sql` contendrá:
- Estructura de la tabla `items`
- Todos los datos insertados
- Configuración de la base de datos

### Restaurar un Backup

```bash
# Método 1: Usando Make
make restore

# Método 2: Manualmente
docker compose exec -T db psql -U workshop_user -d workshop_db < backup.sql
```

### Probar la Persistencia de Datos

```bash
# 1. Ver los items actuales
curl http://localhost:8080/items

# 2. Detener todos los servicios
docker compose down

# 3. Volver a levantar (los datos persisten en el volumen)
docker compose up -d

# 4. Esperar unos segundos y verificar que los datos siguen ahí
curl http://localhost:8080/items

# Los mismos 3 items deberían estar presentes
```

### Limpiar TODO (incluyendo datos)

```bash
# CUIDADO: Esto borra los volúmenes y pierdes los datos
docker compose down -v

# O usando Make
make down-clean
```

## Escalar la API

### Crear múltiples réplicas

```bash
# Escalar a 3 instancias de la API
docker compose up -d --scale api=3

# O usando Make
make scale N=3

# Verificar que hay 3 contenedores de API
docker compose ps
```

### Verificar el balanceo (ver diferentes hostnames)

```bash
# Hacer múltiples peticiones
for i in {1..5}; do
  curl -s http://localhost:8080/items | grep -o '"host":"[^"]*"'
done

# O en PowerShell
for ($i=1; $i -le 5; $i++) { 
  $data = Invoke-RestMethod http://localhost:8080/items
  Write-Host "Petición $i - Host: $($data.host)"
}
```

## Notas de Diseño

### Arquitectura de 3 Capas

```
┌─────────────────────────────────────────┐
│         Cliente (Navegador/curl)        │
└────────────────┬────────────────────────┘
                 │ Puerto 8080
                 ▼
┌─────────────────────────────────────────┐
│      Reverse Proxy (Nginx)              │  ◄── Red: edge
│  - Punto de entrada único               │
│  - Headers de seguridad                 │
│  - Balanceo de carga (DNS)              │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│         API (Node.js + Express)         │  ◄── Red: edge + backend
│  - Lógica de negocio                    │
│  - Conexión a BD                        │
│  - Puerto interno: 3000                 │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│      Base de Datos (PostgreSQL)         │  ◄── Red: backend
│  - Almacenamiento persistente           │
│  - Puerto interno: 5432                 │
│  - No accesible desde fuera             │
└─────────────────────────────────────────┘
```

### Flujo de Inicialización

1. **Docker Compose lee** `docker-compose.yml` y `.env`
2. **Crea las redes** `edge` y `backend`
3. **Crea el volumen** `pgdata`
4. **Levanta la BD**:
   - Ejecuta `seed.sql` automáticamente
   - Espera a que pase el healthcheck
5. **Construye la imagen de la API** (multi-stage build)
6. **Levanta la API**:
   - Solo inicia cuando BD está healthy
   - Se conecta usando variables de entorno
7. **Levanta Nginx**:
   - Monta la configuración personalizada
   - Expone puerto 8080 al host

### Escalabilidad Horizontal

Cuando escalas la API con `--scale api=3`:
- Docker crea 3 contenedores de la misma imagen
- Cada uno tiene su propio hostname
- El DNS interno de Docker resuelve `api` a las 3 IPs
- Nginx puede distribuir las peticiones entre ellas

### Testing Completo - Checklist

- [ ] Servicios levantados correctamente
- [ ] Endpoint `/` responde con info de la API
- [ ] Endpoint `/health` responde `{"status":"ok"}`
- [ ] Endpoint `/items` retorna los 3 productos
- [ ] Escalado a múltiples réplicas funciona
- [ ] Backup genera archivo `backup.sql` correctamente
- [ ] Datos persisten después de `docker compose down`
- [ ] Restore recupera los datos del backup
