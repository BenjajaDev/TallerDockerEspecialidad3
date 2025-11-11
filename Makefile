# Makefile para el taller

# levantar servicios
up:
	docker compose up -d

# bajar servicios
down:
	docker compose down

# bajar todo incluyendo volúmenes
down-clean:
	docker compose down -v

# ver logs
logs:
	docker compose logs -f

# ver estado de los servicios
ps:
	docker compose ps

# escalar la api (ej: make scale N=3)
N=2
scale:
	docker compose up -d --scale api=$(N)

# hacer backup de la BD
backup:
	@echo "Generando backup en backup.sql..."
	docker compose exec db pg_dump -U $$DB_USER -d $$DB_NAME > backup.sql
	@echo "Backup completado."

# restaurar backup
restore:
	@echo "Restaurando base de datos desde backup.sql..."
	docker compose exec -T db psql -U $$DB_USER -d $$DB_NAME < backup.sql
	@echo "Restauración completada."

# ver tamaño de la imagen
images:
	@echo "Tamaño de la imagen de la API:"
	docker image ls | grep "api"