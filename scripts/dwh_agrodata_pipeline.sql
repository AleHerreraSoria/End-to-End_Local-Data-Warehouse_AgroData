/*******************************************************************************
  PROYECTO: AgroData - Data Warehouse Local (Star Schema)
  AUTOR: Alejandro N. Herrera Soria
  UBICACIÓN: La Rioja, Argentina 🍷
  DESCRIPCIÓN: Script completo de creación, auditoría y análisis del 
               Data Warehouse para monitoreo agrícola.
*******************************************************************************/

-- =============================================================================
-- 1. LIMPIEZA DE ENTORNO (Idempotencia)
-- =============================================================================
-- Para que puedas correr el script mil veces sin que explote nada.
DROP TABLE IF EXISTS fact_mediciones;
DROP TABLE IF EXISTS dim_parcelas;
DROP TABLE IF EXISTS dim_sensores;
DROP TABLE IF EXISTS dim_tiempo;

-- =============================================================================
-- 2. CREACIÓN DEL MODELO DIMENSIONAL (Capa Gold)
-- =============================================================================

-- Dimensión de Parcelas: Información de los lotes de cultivo.
CREATE TABLE dim_parcelas AS 
SELECT 
    id_parcela::INTEGER AS id_parcela,
    ubicacion::VARCHAR AS ubicacion,
    superficie_ha::DECIMAL(10,2) AS superficie_ha,
    cultivo::VARCHAR AS cultivo
FROM read_csv_auto('D:\SoyHenry\M3_Desarrollo de pipelines de datos\DEM3L4 - Fundamentos de arquitectura de datos, Data Warehousing\Trabajo en clase\agrodata_dataset\parcelas.csv');

-- Dimensión de Sensores: Detalle técnico del hardware.
CREATE TABLE dim_sensores AS 
SELECT 
    id_sensor::INTEGER AS id_sensor,
    tipo_sensor::VARCHAR AS tipo_sensor,
    marca::VARCHAR AS marca,
    modelo::VARCHAR AS modelo
FROM read_csv_auto('D:\SoyHenry\M3_Desarrollo de pipelines de datos\DEM3L4 - Fundamentos de arquitectura de datos, Data Warehousing\Trabajo en clase\agrodata_dataset\sensores.csv');

-- Dimensión de Tiempo: Fundamental para análisis cronológico.
CREATE TABLE dim_tiempo AS 
SELECT 
    fecha_hora::TIMESTAMP AS fecha_timestamp,
    dia::INTEGER AS dia,
    mes::INTEGER AS mes,
    año::INTEGER AS anio,
    hora::INTEGER AS hora
FROM read_csv_auto('D:\SoyHenry\M3_Desarrollo de pipelines de datos\DEM3L4 - Fundamentos de arquitectura de datos, Data Warehousing\Trabajo en clase\agrodata_dataset\tiempo.csv');

-- Tabla de Hechos: El corazón donde se cruzan las métricas.
CREATE TABLE fact_mediciones AS 
SELECT 
    id_medicion::INTEGER AS id_medicion,
    id_sensor::INTEGER AS id_sensor,
    id_parcela::INTEGER AS id_parcela,
    fecha_hora::TIMESTAMP AS fecha_timestamp, 
    temperatura::FLOAT AS temperatura,
    humedad::INTEGER AS humedad,
    nutrientes_nitrogeno::FLOAT AS nitrogeno
FROM read_csv_auto('D:\SoyHenry\M3_Desarrollo de pipelines de datos\DEM3L4 - Fundamentos de arquitectura de datos, Data Warehousing\Trabajo en clase\agrodata_dataset\mediciones_sensores.csv');

-- =============================================================================
-- 3. DATA QUALITY & AUDITORÍA (Control de Calidad)
-- =============================================================================
-- Acá verificamos la integridad de la data. 

-- Verificación de nulos: ¿Falta info crítica?
SELECT 
    'Nulos en Mediciones' AS control,
    count(*) FILTER (WHERE temperatura IS NULL) AS nulos_temp,
    count(*) FILTER (WHERE humedad IS NULL) AS nulos_hum,
    count(*) FILTER (WHERE nitrogeno IS NULL) AS nulos_nitro
FROM fact_mediciones;

-- Verificación de Outliers: Rangos de temperaturas válidos?
SELECT * FROM fact_mediciones 
WHERE temperatura > 55 OR temperatura < -5;

-- =============================================================================
-- 4. BUSINESS INTELLIGENCE (Golden Queries)
-- =============================================================================

-- A. Análisis de Calor: ¿Qué cultivo está más estresado por el sol?
SELECT 
    p.cultivo,
    ROUND(AVG(m.temperatura), 2) AS temp_promedio,
    MAX(m.temperatura) AS temp_pico
FROM fact_mediciones m
JOIN dim_parcelas p ON m.id_parcela = p.id_parcela
GROUP BY p.cultivo;

-- B. Evolución Mensual: Historia de salud del suelo por mes.
-- Usamos dim_tiempo para no forzar al procesador al vicio.
SELECT 
    t.mes,
    p.cultivo,
    ROUND(AVG(m.humedad), 2) AS humedad_avg,
    ROUND(AVG(m.nitrogeno), 2) AS nitro_avg,
    COUNT(m.id_medicion) AS registros
FROM fact_mediciones m
JOIN dim_tiempo t ON m.fecha_timestamp = t.fecha_timestamp
JOIN dim_parcelas p ON m.id_parcela = p.id_parcela
GROUP BY ALL
ORDER BY t.mes ASC;

-- C. Auditoría de Sensores: ¿Alguna marca de sensor nos está tirando información basura?
-- Si la desviación es NULL, es porque hay una sola medición (N=1). Ojo ahí!
SELECT 
    s.marca,
    STDDEV(m.humedad) AS variabilidad_humedad,
    COUNT(*) AS lecturas
FROM fact_mediciones m
JOIN dim_sensores s ON m.id_sensor = s.id_sensor
GROUP BY s.marca;
-- =============================================================================
-- FIN DEL SCRIPT - AgroData DWH Pipeline
-- =============================================================================   
