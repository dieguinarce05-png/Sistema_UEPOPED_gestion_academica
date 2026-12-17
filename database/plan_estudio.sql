-- =====================================================================
--  PLAN DE ESTUDIO EN LA PANTALLA ACADÉMICA  (Grupo 2)  ·  Solo consulta
--  Ejecutar DESPUÉS de academico_listado.sql (fn_ve_estudiante) e
--  inscripcion_estados.sql (fn_materia_aprobada). Se puede ejecutar más de una vez.
--  No crea ni modifica tablas: lee plan_estudio, plan_materia y materia_correlativa.
--
--  sp_plan_malla(usuario, carrera)            -> malla del plan VIGENTE de la carrera
--  sp_plan_avance_estudiante(usuario, est.)   -> 2 resultados: datos del estudiante y
--                                                situación de cada materia de su plan
--
--  Alcance por rol (lo decide la base, como en el resto del módulo):
--    ADMINISTRADOR y DOCENTE : cualquier carrera y cualquier estudiante.
--    ESTUDIANTE con cuenta vinculada (usuario.ID_Estudiante): solo su carrera y su avance.
--    ESTUDIANTE sin vínculo (cuenta general): cualquier carrera, como en fn_ve_estudiante.
--    Otro rol o usuario inactivo: error.
--
--  Criterio de habilitación: el mismo de sp_inscripcion_registrar_json, es decir, cada
--  materia exige tener aprobadas SUS correlativas (fn_materia_aprobada).
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Plan vigente de una carrera (NULL si no tiene). Si por error hubiera
-- más de uno vigente, se toma el de año de vigencia más reciente.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_plan_vigente$$
CREATE FUNCTION fn_plan_vigente(p_id_carrera INT) RETURNS INT
    READS SQL DATA
BEGIN
    RETURN (SELECT ID_Plan
              FROM plan_estudio
             WHERE ID_Carrera = p_id_carrera AND Vigente = 1
             ORDER BY Anio_Vigencia DESC, ID_Plan DESC
             LIMIT 1);
END$$

-- ---------------------------------------------------------------------
-- 1) Malla del plan vigente de una carrera: una fila por materia
--    p_id_carrera: obligatorio, salvo para un estudiante con cuenta
--                  vinculada (se usa siempre la carrera del estudiante).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_plan_malla$$
CREATE PROCEDURE sp_plan_malla(
    IN p_id_usuario INT,
    IN p_id_carrera INT)
BEGIN
    DECLARE v_rol      VARCHAR(20);
    DECLARE v_id_est   INT;
    DECLARE v_carrera  INT;
    DECLARE v_plan     INT;

    SET v_rol    = (SELECT Rol FROM usuario WHERE ID_Usuario = p_id_usuario AND Estado = 'ACTIVO');
    SET v_id_est = (SELECT ID_Estudiante FROM usuario WHERE ID_Usuario = p_id_usuario);

    IF v_rol IS NULL OR v_rol NOT IN ('ADMINISTRADOR', 'DOCENTE', 'ESTUDIANTE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Su rol no tiene acceso al plan de estudio.';
    END IF;

    SET v_carrera = p_id_carrera;
    IF v_rol = 'ESTUDIANTE' AND v_id_est IS NOT NULL THEN
        SET v_carrera = (SELECT ID_Carrera FROM estudiante WHERE ID_Estudiante = v_id_est);
        IF v_carrera IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Su cuenta de estudiante no tiene una carrera asignada.';
        END IF;
    END IF;

    IF v_carrera IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seleccione una carrera para ver su plan de estudio.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM carrera WHERE ID_Carrera = v_carrera) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La carrera indicada no existe.';
    END IF;

    SET v_plan = fn_plan_vigente(v_carrera);
    IF v_plan IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La carrera no tiene un plan de estudio vigente.';
    END IF;

    SELECT pe.ID_Plan, pe.Version, pe.Anio_Vigencia,
           c.ID_Carrera, c.Nombre_Carrera, c.Duracion_Anos,
           pm.Semestre, m.ID_Materia, m.Nombre_Materia, m.Creditos, pm.Tipo,
           (SELECT GROUP_CONCAT(mc.Nombre_Materia ORDER BY pmc.Semestre, mc.Nombre_Materia SEPARATOR ' | ')
              FROM materia_correlativa cor
              JOIN plan_materia pmc ON pmc.ID_Plan = cor.ID_Plan AND pmc.ID_Materia = cor.ID_Materia_Correlativa
              JOIN materia mc       ON mc.ID_Materia = cor.ID_Materia_Correlativa
             WHERE cor.ID_Plan = pm.ID_Plan AND cor.ID_Materia = pm.ID_Materia) AS Correlativas
      FROM plan_estudio pe
      JOIN carrera c       ON c.ID_Carrera = pe.ID_Carrera
      JOIN plan_materia pm ON pm.ID_Plan   = pe.ID_Plan
      JOIN materia m       ON m.ID_Materia = pm.ID_Materia
     WHERE pe.ID_Plan = v_plan
     ORDER BY pm.Semestre, m.Nombre_Materia;
END$$

-- ---------------------------------------------------------------------
-- 2) Avance de un estudiante en el plan vigente de su carrera
--    p_id_estudiante: NULL = el estudiante vinculado a la cuenta (rol ESTUDIANTE).
--    Resultado 1: datos del estudiante y del plan (1 fila).
--    Resultado 2: una fila por materia del plan con:
--      Estado_Materia : APROBADA · CURSANDO · PENDIENTE (inscripción sin confirmar)
--                       · REPROBADA (último intento) · SIN CURSAR
--      Nota_Final     : la de aprobación (la mayor) o la del último intento
--      Periodo        : período de esa nota / de ese intento
--      Correlativas_Pendientes : correlativas que todavía no aprobó (vacío = habilitada)
--    Las inscripciones ANULADAS y las materias RETIRADAS no cuentan.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_plan_avance_estudiante$$
CREATE PROCEDURE sp_plan_avance_estudiante(
    IN p_id_usuario    INT,
    IN p_id_estudiante INT)
BEGIN
    DECLARE v_rol     VARCHAR(20);
    DECLARE v_est     INT;
    DECLARE v_carrera INT;
    DECLARE v_plan    INT;

    SET v_rol = (SELECT Rol FROM usuario WHERE ID_Usuario = p_id_usuario AND Estado = 'ACTIVO');
    IF v_rol IS NULL OR v_rol NOT IN ('ADMINISTRADOR', 'DOCENTE', 'ESTUDIANTE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Su rol no tiene acceso al plan de estudio.';
    END IF;

    SET v_est = p_id_estudiante;
    IF v_est IS NULL AND v_rol = 'ESTUDIANTE' THEN
        SET v_est = (SELECT ID_Estudiante FROM usuario WHERE ID_Usuario = p_id_usuario);
    END IF;
    IF v_est IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seleccione un estudiante.';
    END IF;

    IF fn_ve_estudiante(p_id_usuario, v_est) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tiene permiso para ver el avance de este estudiante.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM estudiante WHERE ID_Estudiante = v_est) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estudiante no existe.';
    END IF;

    SET v_carrera = (SELECT ID_Carrera FROM estudiante WHERE ID_Estudiante = v_est);
    IF v_carrera IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estudiante no tiene una carrera asignada.';
    END IF;
    SET v_plan = fn_plan_vigente(v_carrera);
    IF v_plan IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La carrera del estudiante no tiene un plan de estudio vigente.';
    END IF;

    -- Resultado 1: cabecera
    SELECT e.ID_Estudiante, e.Nombre_Completo, e.Documento, e.Anio_Ingreso, e.Estado,
           c.ID_Carrera, c.Nombre_Carrera, c.Duracion_Anos,
           pe.ID_Plan, pe.Version, pe.Anio_Vigencia
      FROM estudiante e
      JOIN carrera c       ON c.ID_Carrera = e.ID_Carrera
      JOIN plan_estudio pe ON pe.ID_Plan   = v_plan
     WHERE e.ID_Estudiante = v_est;

    -- Resultado 2: materias del plan con su situación
    SELECT x.Semestre, x.ID_Materia, x.Nombre_Materia, x.Creditos, x.Tipo, x.Correlativas,
           x.Estado_Materia,
           CASE WHEN x.Estado_Materia = 'APROBADA'
                THEN (SELECT MAX(d.Nota_Final)
                        FROM inscripcion i
                        JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
                        JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
                       WHERE i.ID_Estudiante = v_est AND i.Estado <> 'ANULADA'
                         AND o.ID_Plan = v_plan AND o.ID_Materia = x.ID_Materia
                         AND d.Estado = 'APROBADA')
                ELSE x.Nota_Ultimo END                                   AS Nota_Final,
           CASE WHEN x.Estado_Materia = 'APROBADA'
                THEN (SELECT CONCAT(pa.Anio, '-', pa.Numero_Semestre)
                        FROM inscripcion i
                        JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
                        JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
                        JOIN periodo_academico pa  ON pa.ID_Periodo    = i.ID_Periodo
                       WHERE i.ID_Estudiante = v_est AND i.Estado <> 'ANULADA'
                         AND o.ID_Plan = v_plan AND o.ID_Materia = x.ID_Materia
                         AND d.Estado = 'APROBADA'
                       ORDER BY d.Nota_Final DESC, i.ID_Periodo DESC
                       LIMIT 1)
                ELSE x.Periodo_Ultimo END                                AS Periodo,
           x.Correlativas_Pendientes
      FROM (
        SELECT pm.Semestre, m.ID_Materia, m.Nombre_Materia, m.Creditos, pm.Tipo,
               (SELECT GROUP_CONCAT(mc.Nombre_Materia ORDER BY pmc.Semestre, mc.Nombre_Materia SEPARATOR ' | ')
                  FROM materia_correlativa cor
                  JOIN plan_materia pmc ON pmc.ID_Plan = cor.ID_Plan AND pmc.ID_Materia = cor.ID_Materia_Correlativa
                  JOIN materia mc       ON mc.ID_Materia = cor.ID_Materia_Correlativa
                 WHERE cor.ID_Plan = pm.ID_Plan AND cor.ID_Materia = pm.ID_Materia)       AS Correlativas,
               (SELECT GROUP_CONCAT(mc.Nombre_Materia ORDER BY pmc.Semestre, mc.Nombre_Materia SEPARATOR ' | ')
                  FROM materia_correlativa cor
                  JOIN plan_materia pmc ON pmc.ID_Plan = cor.ID_Plan AND pmc.ID_Materia = cor.ID_Materia_Correlativa
                  JOIN materia mc       ON mc.ID_Materia = cor.ID_Materia_Correlativa
                 WHERE cor.ID_Plan = pm.ID_Plan AND cor.ID_Materia = pm.ID_Materia
                   AND fn_materia_aprobada(v_est, cor.ID_Plan, cor.ID_Materia_Correlativa) = 0) AS Correlativas_Pendientes,
               CASE WHEN fn_materia_aprobada(v_est, pm.ID_Plan, pm.ID_Materia) = 1 THEN 'APROBADA'
                    ELSE COALESCE(
                        (SELECT CASE WHEN i.Estado = 'PENDIENTE' THEN 'PENDIENTE' ELSE d.Estado END
                           FROM inscripcion i
                           JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
                           JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
                          WHERE i.ID_Estudiante = v_est AND i.Estado <> 'ANULADA' AND d.Estado <> 'RETIRADA'
                            AND o.ID_Plan = pm.ID_Plan AND o.ID_Materia = pm.ID_Materia
                          ORDER BY i.ID_Periodo DESC, i.ID_Inscripcion DESC
                          LIMIT 1),
                        'SIN CURSAR') END                                                 AS Estado_Materia,
               (SELECT d.Nota_Final
                  FROM inscripcion i
                  JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
                  JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
                 WHERE i.ID_Estudiante = v_est AND i.Estado <> 'ANULADA' AND d.Estado <> 'RETIRADA'
                   AND o.ID_Plan = pm.ID_Plan AND o.ID_Materia = pm.ID_Materia
                 ORDER BY i.ID_Periodo DESC, i.ID_Inscripcion DESC
                 LIMIT 1)                                                                 AS Nota_Ultimo,
               (SELECT CONCAT(pa.Anio, '-', pa.Numero_Semestre)
                  FROM inscripcion i
                  JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
                  JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
                  JOIN periodo_academico pa  ON pa.ID_Periodo    = i.ID_Periodo
                 WHERE i.ID_Estudiante = v_est AND i.Estado <> 'ANULADA' AND d.Estado <> 'RETIRADA'
                   AND o.ID_Plan = pm.ID_Plan AND o.ID_Materia = pm.ID_Materia
                 ORDER BY i.ID_Periodo DESC, i.ID_Inscripcion DESC
                 LIMIT 1)                                                                 AS Periodo_Ultimo
          FROM plan_materia pm
          JOIN materia m ON m.ID_Materia = pm.ID_Materia
         WHERE pm.ID_Plan = v_plan
      ) x
     ORDER BY x.Semestre, x.Nombre_Materia;
END$$

DELIMITER ;

-- =====================================================================
-- PRUEBAS (ejecutar una por una en Workbench)
-- =====================================================================
-- CALL sp_plan_malla(1, 3);                 -- admin: Ingeniería en Informática, 68 materias
-- CALL sp_plan_malla(1, NULL);              -- error: «Seleccione una carrera...»
-- CALL sp_plan_malla(2, 1);                 -- estudiante vinculado: devuelve SU carrera, no la 1
-- CALL sp_plan_avance_estudiante(1, 1001);  -- admin: avance del estudiante 1001
-- CALL sp_plan_avance_estudiante(2, NULL);  -- estudiante: su propio avance
-- CALL sp_plan_avance_estudiante(2, 3101);  -- estudiante con otro ID: error de permiso
