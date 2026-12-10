CREATE DATABASE IF NOT EXISTS apache_auth;
CREATE USER IF NOT EXISTS 'apache'@'localhost' IDENTIFIED BY 'Ap4che_Auth!';
GRANT SELECT ON apache_auth.* TO 'apache'@'localhost';
USE apache_auth;
CREATE TABLE IF NOT EXISTS usuarios (
  usuario VARCHAR(50) PRIMARY KEY,
  clave   VARCHAR(255) NOT NULL
);
INSERT INTO usuarios VALUES ('alumno1', '$2y$05$VA8RYW.HbdHYALl./RI38.0ULnD/8OtRp.e/mPnXkznqliVJjFPie'), ('alumno2', '$2y$05$V.E.69oef63RSrG2IJaqte6N0CtDc6w6Eo3A/Y41nuI1lO4JWmfb6');
