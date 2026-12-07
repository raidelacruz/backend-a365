#!/usr/bin/env bash
# Script: backup_bd_a365.sh
# Proposito: Respaldo diario automatico de PostgreSQL (Supabase) para IMPULSA A365
# Seguridad: Las credenciales se reciben por variable de entorno DB_URL (nunca en el codigo)

set -euo pipefail

# 1. Definir fecha, rutas y archivo de log
FECHA=$(date +%F)
DIR_RESPALDOS="${BACKUP_DIR:-./respaldos}"
LOG_FILE="${LOG_DIR:-./logs}/respaldo.log"

mkdir -p "$DIR_RESPALDOS" "$(dirname "$LOG_FILE")"
DESTINO="$DIR_RESPALDOS/a365_bd_$FECHA.sql"

# Validar que la variable de entorno DB_URL exista antes de continuar
if [[ -z "${DB_URL:-}" ]]; then
  echo "$(date '+%F %T') [ERROR] Variable DB_URL no definida" >> "$LOG_FILE"
  exit 1
fi

# 2. Exportar base de datos PostgreSQL sin propietarios ni permisos locales
pg_dump "$DB_URL" --no-owner --no-acl > "$DESTINO"

# 3. Comprimir el archivo .sql para reducir espacio en almacenamiento
gzip -f "$DESTINO"

# 4. Politica de retencion: eliminar copias diarias con mas de 7 dias
find "$DIR_RESPALDOS" -name "a365_bd_*.sql.gz" -mtime +7 -delete

# 5. Dejar constancia de ejecucion exitosa en el registro (log)
echo "$(date '+%F %T') [OK] Respaldo generado: ${DESTINO}.gz" >> "$LOG_FILE"
