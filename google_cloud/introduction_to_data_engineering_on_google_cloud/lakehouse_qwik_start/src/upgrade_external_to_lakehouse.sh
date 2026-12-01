#!/usr/bin/env bash
set -euo pipefail

export PROJECT_ID=$(gcloud config get-value project)

# 1. Generar la definición de tabla externa asociando la conexión Cloud Resource (us.my-connection)
bq mkdef \
  --autodetect \
  --connection_id="${PROJECT_ID}.US.my-connection" \
  --source_format=CSV \
  "gs://${PROJECT_ID}/invoice.csv" > /tmp/tabledef.json

cat /tmp/tabledef.json

# 2. Exportar el esquema actual de la tabla externa
bq show --schema --format=prettyjson demo_dataset.external_table > /tmp/schema

# 3. Actualizar la tabla externa existente a tabla Lakehouse
bq update \
  --external_table_definition=/tmp/tabledef.json \
  --schema=/tmp/schema \
  demo_dataset.external_table