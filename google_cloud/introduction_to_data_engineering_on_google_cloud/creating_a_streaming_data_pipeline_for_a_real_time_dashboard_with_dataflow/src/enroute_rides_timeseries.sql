-- Filter rides currently enroute for time-series visualization
SELECT *
FROM taxirides.realtime
WHERE ride_status = 'enroute';