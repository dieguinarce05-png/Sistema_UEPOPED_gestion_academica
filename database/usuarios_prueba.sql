-- Datos de PRUEBA para iniciar sesión. Solo para desarrollo local.
-- Ejecutar DESPUÉS de bk_academico.sql y (si lo usas) usuario_login.sql.
USE academico;

-- Claves en texto plano (el login actual compara texto plano; el dump trae un marcador)
UPDATE Usuario SET Clave_Hash = 'admin123'      WHERE Nombre_Usuario = 'admin'    AND Clave_Hash = 'CAMBIAR_POR_HASH_SEGURO';
UPDATE Usuario SET Clave_Hash = 'estudiante123' WHERE Nombre_Usuario = 'mpereira' AND Clave_Hash = 'CAMBIAR_POR_HASH_SEGURO';
UPDATE Usuario SET Clave_Hash = 'docente123'    WHERE Nombre_Usuario = 'agomez'   AND Clave_Hash = 'CAMBIAR_POR_HASH_SEGURO';

-- CUENTAS GENERALES: por ahora mpereira representa a todos los estudiantes y agomez a todos los
-- docentes, por eso no se vinculan a un estudiante/profesor concreto (ID_Estudiante / ID_Profesor
-- en NULL = ven todo lo de su rol). Cuando existan cuentas individuales, basta con completar ese
-- vínculo y cada usuario verá solo lo suyo, sin cambiar nada más.
UPDATE Usuario SET ID_Profesor   = NULL WHERE Nombre_Usuario = 'agomez';
UPDATE Usuario SET ID_Estudiante = NULL WHERE Nombre_Usuario = 'mpereira';
