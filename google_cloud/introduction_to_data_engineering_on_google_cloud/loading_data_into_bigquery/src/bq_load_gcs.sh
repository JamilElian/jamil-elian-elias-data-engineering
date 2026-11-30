#!/bin/bash
# Append NYC TLC Yellow Trips 2018 subset 2 from Cloud Storage into nyctaxi.2018trips
bq load \
  --source_format=CSV \
  --autodetect \
  --noreplace \
  nyctaxi.2018trips \
  gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv