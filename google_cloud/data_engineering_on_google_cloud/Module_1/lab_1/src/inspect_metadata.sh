# Inspect JSON schema of the curated table
bq show --schema --format=prettyjson nyctaxi.january_trips_clean

# Inspect full table metadata (rows, bytes, timestamps, schema)
bq show nyctaxi.january_trips_clean
