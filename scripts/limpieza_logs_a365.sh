#!/usr/bin/env bash
# Script: limpieza_logs_a365.sh
# Proposito: Rotacion y limpieza semanal de logs antiguos (>14 dias) - Cron: 0 3 * * 0

set -euo pipefail

LOG_DIR="${LOG_DIR:-./logs}"
mkdir -p "$LOG_DIR"

# Eliminar archivos .log con antiguedad mayor a 14 dias
find "$LOG_DIR" -name "*.log" -mtime +14 -delete

# Registrar constancia de limpieza
echo "$(date '+%F %T') [OK] Limpieza de logs antiguos (>14 dias) completada" >> "$LOG_DIR/limpieza.log"
