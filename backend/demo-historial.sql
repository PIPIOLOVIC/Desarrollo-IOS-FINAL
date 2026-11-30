-- DATOS DE DEMOSTRACIÓN para la gráfica de /resumen (historial de 7 días).
-- NO son precios de la CNE: copian los precios reales del 29 nov 2026 con un ajuste fijo por día,
-- para el 24 al 28 nov (días en que no corrió el colector). Cada día queda marcado en carga_cne
-- con origen = 'demo'. INSERT IGNORE no pisa precios reales si ya existieran esas fechas.

INSERT IGNORE INTO precio (estacion_id, combustible, precio, fecha)
SELECT p.estacion_id, p.combustible, p.precio + d.ajuste, d.fecha
FROM precio p
JOIN (SELECT DATE '2026-11-24' AS fecha, -0.18 AS ajuste
      UNION ALL SELECT DATE '2026-11-25', -0.12
      UNION ALL SELECT DATE '2026-11-26', -0.07
      UNION ALL SELECT DATE '2026-11-27',  0.04
      UNION ALL SELECT DATE '2026-11-28',  0.09) d
WHERE p.fecha = DATE '2026-11-29';

INSERT INTO carga_cne (fecha, origen, estaciones, precios, descartadas)
SELECT fecha, 'demo', COUNT(DISTINCT estacion_id), COUNT(*), 0
FROM precio
WHERE fecha BETWEEN DATE '2026-11-24' AND DATE '2026-11-28'
GROUP BY fecha;

-- Para quitarlos:
-- DELETE FROM precio WHERE fecha IN (SELECT fecha FROM carga_cne WHERE origen = 'demo');
-- DELETE FROM carga_cne WHERE origen = 'demo';
