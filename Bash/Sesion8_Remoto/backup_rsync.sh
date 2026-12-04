#!/bin/bash

error() {
    echo "ERROR, Uso: $0 <ruta carpeta remota a copiar>"
}

registrar_log() {
    local estado="$1"
    local carpeta="$2"
    local fecha_log
    fecha_log=$(date +%F_%H-%M)
    mkdir -p ~/backups
    echo "$fecha_log | $carpeta -> ~/backups/espejo | $estado" >> ~/backups/backup.log
}

if (($# != 1)); then
    error
    exit 1
fi

copia="$1"
destino="$HOME/backups/espejo"

if ! ssh -o BatchMode=yes servidor true 2>/dev/null; then
    echo "Error de conexión con el servidor"
    registrar_log "ERROR_SSH" "$copia"
    exit 1
fi

mkdir -p "$destino"

if rsync -av "servidor:${copia}/" "${destino}/"; then
    ls -la "$destino"
    registrar_log "OK" "$copia"
else
    echo "Error durante la sincronización con rsync"
    registrar_log "ERROR_RSYNC" "$copia"
    exit 1
fi