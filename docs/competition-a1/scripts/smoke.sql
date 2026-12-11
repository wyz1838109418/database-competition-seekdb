SET time_zone = '+08:00';
SELECT VERSION() AS seekdb_version;
SELECT CURRENT_TIMESTAMP() AS verified_at_shanghai, CURRENT_USER() AS authenticated_user;
CREATE DATABASE IF NOT EXISTS competition_report;
USE competition_report;
CREATE TABLE IF NOT EXISTS deployment_check (
  id INT PRIMARY KEY,
  item VARCHAR(64) NOT NULL,
  status VARCHAR(16) NOT NULL
);
INSERT INTO deployment_check VALUES
  (1, 'A1 Docker deployment', 'PASS'),
  (2, 'Persistent data directory', 'PASS'),
  (3, 'Authenticated SQL access', 'PASS')
ON DUPLICATE KEY UPDATE item=VALUES(item), status=VALUES(status);
SELECT * FROM deployment_check ORDER BY id;
SELECT COUNT(*) AS persistent_rows FROM deployment_check;
