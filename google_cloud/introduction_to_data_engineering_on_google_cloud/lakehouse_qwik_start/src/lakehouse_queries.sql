-- 1. Consulta completa antes de aplicar Policy Tags (devuelve los 59 registros)
SELECT *
FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`;

-- 2. Consulta completa tras aplicar Policy Tags en address, postal_code y phone
-- Resultado esperado: Access Denied por falta de permisos fine-grained reader sobre biglake-policy
SELECT *
FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`;

-- 3. Consulta analítica excluyendo las columnas protegidas (Column-Level Security)
SELECT * EXCEPT(address, phone, postal_code)
FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`;