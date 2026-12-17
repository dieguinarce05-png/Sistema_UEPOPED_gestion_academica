-- ============================================================
--  Tabla Usuario para el login (base comun - Grupo 5)
--  Migrada del sistema Python (uep/academico.sql).
--  Se crea SIN las FK a Estudiante/Profesor para que el login
--  no dependa de otras tablas. El login valida: usuario existe,
--  Estado = 'ACTIVO' y Clave_Hash coincide.
-- ============================================================
USE academico;

-- bk_academico.sql ya crea una tabla Usuario (con FKs y sin Correo): se reemplaza por la del login.
DROP TABLE IF EXISTS Usuario;

CREATE TABLE IF NOT EXISTS Usuario (
    ID_Usuario      INT AUTO_INCREMENT PRIMARY KEY,
    Nombre_Usuario  VARCHAR(50)  NOT NULL UNIQUE,
    Clave_Hash      VARCHAR(255) NOT NULL,
    Correo          VARCHAR(100) NOT NULL UNIQUE,
    Rol             ENUM('ADMINISTRADOR','SECRETARIA','DOCENTE','ESTUDIANTE') NOT NULL,
    Estado          ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    ID_Estudiante   INT NULL,
    ID_Profesor     INT NULL
);

-- Usuarios de ejemplo (iguales a los de Python)
INSERT IGNORE INTO Usuario (Nombre_Usuario, Clave_Hash, Rol, Estado, Correo) VALUES
('admin',    'admin123',      'ADMINISTRADOR', 'ACTIVO', 'admin@gmail.com'),
('mpereira', 'estudiante123', 'ESTUDIANTE',    'ACTIVO', 'estudiante@gmail.com'),
('agomez',   'docente123',    'DOCENTE',       'ACTIVO', 'docente@gmail.com');
