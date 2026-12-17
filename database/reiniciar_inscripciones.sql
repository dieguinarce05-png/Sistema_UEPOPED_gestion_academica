-- =====================================================================
--  REINICIAR INSCRIPCIONES  (Grupo 2 · Inscripción y Calificaciones)
--  Sistema UEP–OPED · Base: academico (MySQL 8)
--
--  Para qué sirve: dejar la base lista para una prueba del flujo completo
--  (inscribir → confirmar → calificar → ver el estado final) desde cero.
--
--  Qué hace:
--    · Borra TODAS las calificaciones, los detalles de inscripción y las
--      inscripciones, de todos los períodos y de todas las carreras.
--    · Al no quedar ninguna materia APROBADA, ningún estudiante cumple
--      correlativas: todos quedan habilitados solo para las materias sin
--      correlativas (las del 1.er semestre).
--    · Los cupos se liberan solos (se cuentan a partir de inscripcion_detalle).
--    · El contador de inscripciones vuelve a empezar desde 1 (un intento rechazado
--      por una regla también consume un número, como en cualquier AUTO_INCREMENT).
--
--  Qué NO toca: estudiantes, carreras, planes, materias, correlativas, ofertas,
--  períodos, profesores, usuarios, la configuración de proceso de cada oferta
--  (oferta_evaluacion) ni los documentos emitidos por el Grupo 6.
--
--  ANTES DE EJECUTAR: hacer un respaldo (no se puede deshacer)
--     mysqldump -u root -p --routines --triggers academico > respaldo_antes_reinicio.sql
--
--  Se puede ejecutar más de una vez.
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- 0. Situación ANTES del reinicio (para comparar)
-- ---------------------------------------------------------------------
SELECT 'ANTES' AS Momento,
       (SELECT COUNT(*) FROM inscripcion)         AS Inscripciones,
       (SELECT COUNT(*) FROM inscripcion_detalle) AS Materias_Inscriptas,
       (SELECT COUNT(*) FROM calificacion)        AS Calificaciones;

-- ---------------------------------------------------------------------
-- 1. Borrado (en una transacción: si algo falla no se borra nada)
--    Orden: calificacion → inscripcion_detalle → inscripcion
--    (las claves foráneas también tienen ON DELETE CASCADE, pero se borra
--    explícitamente para que el orden quede claro).
--    MySQL Workbench trae el «modo seguro» activado, que rechaza DELETE sin
--    clave en el WHERE: se desactiva solo durante el borrado y se restaura.
-- ---------------------------------------------------------------------
SET @modo_seguro_previo = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;

START TRANSACTION;
DELETE FROM calificacion;
DELETE FROM inscripcion_detalle;
DELETE FROM inscripcion;
COMMIT;

SET SESSION sql_safe_updates = @modo_seguro_previo;

-- La próxima inscripción vuelve a ser la N.º 1
ALTER TABLE inscripcion AUTO_INCREMENT = 1;

-- ---------------------------------------------------------------------
-- 2. Verificación: todo en cero
-- ---------------------------------------------------------------------
SELECT 'DESPUÉS' AS Momento,
       (SELECT COUNT(*) FROM inscripcion)         AS Inscripciones,
       (SELECT COUNT(*) FROM inscripcion_detalle) AS Materias_Inscriptas,
       (SELECT COUNT(*) FROM calificacion)        AS Calificaciones;

-- ---------------------------------------------------------------------
-- 3. Comprobación: cada estudiante y lo que puede inscribir ahora.
--    Materias_Habilitadas = materias de su plan vigente sin correlativas
--    (son las del 1.er semestre). «Observación» avisa si algo le impide
--    inscribirse aunque tenga materias habilitadas.
-- ---------------------------------------------------------------------
SELECT e.ID_Estudiante,
       e.Nombre_Completo,
       e.Documento,
       c.Nombre_Carrera,
       e.Estado,
       (SELECT COUNT(*)
          FROM plan_estudio pe
          JOIN plan_materia pm ON pm.ID_Plan = pe.ID_Plan
         WHERE pe.ID_Carrera = e.ID_Carrera AND pe.Vigente = TRUE
           AND NOT EXISTS (SELECT 1 FROM materia_correlativa cor
                            WHERE cor.ID_Plan = pm.ID_Plan
                              AND cor.ID_Materia = pm.ID_Materia))  AS Materias_Habilitadas,
       (SELECT GROUP_CONCAT(DISTINCT pm.Semestre ORDER BY pm.Semestre SEPARATOR ', ')
          FROM plan_estudio pe
          JOIN plan_materia pm ON pm.ID_Plan = pe.ID_Plan
         WHERE pe.ID_Carrera = e.ID_Carrera AND pe.Vigente = TRUE
           AND NOT EXISTS (SELECT 1 FROM materia_correlativa cor
                            WHERE cor.ID_Plan = pm.ID_Plan
                              AND cor.ID_Materia = pm.ID_Materia))  AS Semestres_Habilitados,
       CASE
           WHEN e.Estado <> 'ACTIVO'      THEN 'No está ACTIVO: no se puede inscribir.'
           WHEN e.ID_Carrera IS NULL      THEN 'No tiene carrera asignada.'
           WHEN NOT EXISTS (SELECT 1 FROM plan_estudio pe
                             WHERE pe.ID_Carrera = e.ID_Carrera AND pe.Vigente = TRUE)
                                          THEN 'Su carrera no tiene plan vigente.'
           ELSE 'Listo para inscribirse en el 1.er semestre.'
       END                                                          AS Observacion
  FROM estudiante e
  LEFT JOIN carrera c ON c.ID_Carrera = e.ID_Carrera
 ORDER BY c.Nombre_Carrera, e.Nombre_Completo;

-- Período en el que se va a inscribir (debe estar ABIERTO)
SELECT ID_Periodo, Anio, Numero_Semestre, Estado
  FROM periodo_academico
 ORDER BY Anio DESC, Numero_Semestre DESC;

-- ---------------------------------------------------------------------
-- (Opcional) Si algún estudiante figura como INACTIVO y también debe
-- participar de la prueba, quitar los guiones de la línea siguiente:
-- UPDATE estudiante SET Estado = 'ACTIVO' WHERE Estado = 'INACTIVO' AND ID_Estudiante > 0;
--
-- (Opcional) Volver a 0 el proceso configurado por el docente en cada oferta:
-- DELETE FROM oferta_evaluacion WHERE ID_Oferta > 0;
-- ---------------------------------------------------------------------
