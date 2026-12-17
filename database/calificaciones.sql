-- =====================================================================
--  MÓDULO DE CALIFICACIONES  (Grupo 2, antes Grupo 4)  ·  Sistema UEP–OPED
--  Base: academico (MySQL 8)  ·  Se puede ejecutar más de una vez.
--
--  Reglas:
--    1.er parcial 10 pts · 2.º parcial 30 pts · 3.er parcial 30 pts
--    Examen final 30 pts  ·  Total 100 pts  ·  Aprobación: 70 pts
--    Proceso (opcional): el docente reserva N puntos de proceso dentro de
--    cada parcial (P1, P2 y/o P3). El examen del parcial vale (máximo - N).
--    Ej.: 2.º parcial = 10 de proceso + 20 de examen.
--    Examen final: se habilita solo si la suma de los tres parciales es >= 60
--    (máximo posible entre parciales: 70). Con menos de 60 el alumno queda REPROBADO
--    sin rendir el final y su Nota_Final es la suma de los parciales.
--
--  Ejecutar DESPUÉS de bk_academico.sql.
-- =====================================================================
USE academico;

-- ---------------------------------------------------------------------
-- 1. Nota_Final admite puntajes de 0 a 100
-- ---------------------------------------------------------------------
ALTER TABLE inscripcion_detalle
    MODIFY COLUMN Nota_Final DECIMAL(5,2) NULL DEFAULT NULL;

-- ---------------------------------------------------------------------
-- 2. Configuración de proceso por oferta (cada sección)
--    0 = esa parcial no usa proceso
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS oferta_evaluacion (
    ID_Oferta   INT           NOT NULL,
    Proceso_P1  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    Proceso_P2  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    Proceso_P3  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    PRIMARY KEY (ID_Oferta),
    CONSTRAINT fk_evaluacion_oferta FOREIGN KEY (ID_Oferta)
        REFERENCES oferta_materia (ID_Oferta) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_proceso_p1 CHECK (Proceso_P1 BETWEEN 0 AND 10),
    CONSTRAINT ck_proceso_p2 CHECK (Proceso_P2 BETWEEN 0 AND 30),
    CONSTRAINT ck_proceso_p3 CHECK (Proceso_P3 BETWEEN 0 AND 30)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3. Notas por estudiante y materia (una fila por inscripcion_detalle)
--    NULL = todavía no cargada
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS calificacion (
    ID_Inscripcion INT           NOT NULL,
    ID_Oferta      INT           NOT NULL,
    P1_Proceso     DECIMAL(5,2)  NULL,
    P1_Examen      DECIMAL(5,2)  NULL,
    P2_Proceso     DECIMAL(5,2)  NULL,
    P2_Examen      DECIMAL(5,2)  NULL,
    P3_Proceso     DECIMAL(5,2)  NULL,
    P3_Examen      DECIMAL(5,2)  NULL,
    Examen_Final   DECIMAL(5,2)  NULL,
    Fecha_Carga    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
                                 ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ID_Inscripcion, ID_Oferta),
    CONSTRAINT fk_calificacion_detalle FOREIGN KEY (ID_Inscripcion, ID_Oferta)
        REFERENCES inscripcion_detalle (ID_Inscripcion, ID_Oferta)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_cal_p1 CHECK ((P1_Proceso IS NULL OR P1_Proceso BETWEEN 0 AND 10)
                            AND (P1_Examen  IS NULL OR P1_Examen  BETWEEN 0 AND 10)),
    CONSTRAINT ck_cal_p2 CHECK ((P2_Proceso IS NULL OR P2_Proceso BETWEEN 0 AND 30)
                            AND (P2_Examen  IS NULL OR P2_Examen  BETWEEN 0 AND 30)),
    CONSTRAINT ck_cal_p3 CHECK ((P3_Proceso IS NULL OR P3_Proceso BETWEEN 0 AND 30)
                            AND (P3_Examen  IS NULL OR P3_Examen  BETWEEN 0 AND 30)),
    CONSTRAINT ck_cal_final CHECK (Examen_Final IS NULL OR Examen_Final BETWEEN 0 AND 30)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3b. Puntajes de referencia (único lugar donde se definen)
--     70 = mínimo para aprobar · 60 = mínimo entre parciales para rendir el final
-- ---------------------------------------------------------------------
DELIMITER $$

DROP FUNCTION IF EXISTS fn_puntaje_aprobacion$$
CREATE FUNCTION fn_puntaje_aprobacion() RETURNS DECIMAL(5,2)
    DETERMINISTIC
BEGIN
    RETURN 70;
END$$

DROP FUNCTION IF EXISTS fn_puntaje_habilita_final$$
CREATE FUNCTION fn_puntaje_habilita_final() RETURNS DECIMAL(5,2)
    DETERMINISTIC
BEGIN
    RETURN 60;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- 4. Vista: puntos por parcial, acumulado y si la evaluación está completa
--    Parciales_Completos : los tres parciales (con su proceso, si la oferta lo exige) cargados
--    Habilita_Final      : parciales completos y suma >= 60
--    Completa            : parciales completos y (suma < 60 -> no rinde final, o final cargado)
--    Total_Acumulado     : parciales + final (el final solo cuenta si está habilitado)
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_calificacion_resumen;
CREATE VIEW vw_calificacion_resumen AS
SELECT b.ID_Inscripcion,
       b.ID_Oferta,
       b.Parcial1, b.Parcial2, b.Parcial3,
       b.Total_Parciales,
       b.Parciales_Completos,
       (b.Parciales_Completos = 1 AND b.Total_Parciales >= fn_puntaje_habilita_final()) AS Habilita_Final,
       b.Final,
       b.Total_Parciales
         + CASE WHEN b.Parciales_Completos = 1 AND b.Total_Parciales >= fn_puntaje_habilita_final()
                THEN b.Final ELSE 0 END AS Total_Acumulado,
       (b.Parciales_Completos = 1
        AND (b.Total_Parciales < fn_puntaje_habilita_final() OR b.Examen_Final IS NOT NULL)) AS Completa
  FROM (
        SELECT c.ID_Inscripcion,
               c.ID_Oferta,
               COALESCE(c.P1_Proceso,0) + COALESCE(c.P1_Examen,0)   AS Parcial1,
               COALESCE(c.P2_Proceso,0) + COALESCE(c.P2_Examen,0)   AS Parcial2,
               COALESCE(c.P3_Proceso,0) + COALESCE(c.P3_Examen,0)   AS Parcial3,
               COALESCE(c.P1_Proceso,0) + COALESCE(c.P1_Examen,0)
             + COALESCE(c.P2_Proceso,0) + COALESCE(c.P2_Examen,0)
             + COALESCE(c.P3_Proceso,0) + COALESCE(c.P3_Examen,0)   AS Total_Parciales,
               COALESCE(c.Examen_Final,0)                           AS Final,
               c.Examen_Final,
               (    c.P1_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P1,0) = 0 OR c.P1_Proceso IS NOT NULL)
                AND c.P2_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P2,0) = 0 OR c.P2_Proceso IS NOT NULL)
                AND c.P3_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P3,0) = 0 OR c.P3_Proceso IS NOT NULL)
               )                                                    AS Parciales_Completos
          FROM calificacion c
          LEFT JOIN oferta_evaluacion ev ON ev.ID_Oferta = c.ID_Oferta
       ) b;

DELIMITER $$

-- ---------------------------------------------------------------------
-- 6. Permiso: ADMINISTRADOR (todas las ofertas) o DOCENTE.
--    Un DOCENTE con ID_Profesor vinculado califica solo sus ofertas; mientras la cuenta
--    no esté vinculada a un profesor (cuenta general) puede calificar todas.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_puede_calificar$$
CREATE FUNCTION fn_puede_calificar(p_id_usuario INT, p_id_oferta INT) RETURNS TINYINT
    READS SQL DATA
BEGIN
    RETURN EXISTS (
        SELECT 1
          FROM usuario u
          JOIN oferta_materia o ON o.ID_Oferta = p_id_oferta
         WHERE u.ID_Usuario = p_id_usuario
           AND u.Estado = 'ACTIVO'
           AND (u.Rol = 'ADMINISTRADOR'
                OR (u.Rol = 'DOCENTE'
                    AND (u.ID_Profesor IS NULL OR u.ID_Profesor = o.ID_Profesor))));
END$$

-- ---------------------------------------------------------------------
-- 7. Ofertas que el usuario puede calificar
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_ofertas$$
CREATE PROCEDURE sp_calificacion_ofertas(IN p_id_usuario INT)
BEGIN
    SELECT v.ID_Oferta, v.ID_Periodo, v.Periodo, v.Estado_Periodo, v.Carrera,
           v.Semestre_Materia, v.Materia, v.Seccion, v.Inscriptos, v.Estado_Oferta
      FROM vw_ofertas_academicas v
     WHERE v.Estado_Oferta <> 'CANCELADA'
       AND fn_puede_calificar(p_id_usuario, v.ID_Oferta) = 1
     ORDER BY v.ID_Periodo DESC, v.Carrera, v.Semestre_Materia, v.Materia, v.Seccion;
END$$

-- ---------------------------------------------------------------------
-- 8. Recalcula Nota_Final y Estado de una oferta
--    Evaluación completa: Nota_Final = total y Estado APROBADA (>= 70) o REPROBADA
--    Incompleta: Nota_Final NULL y Estado CURSANDO (RETIRADA no se toca)
--    Importante: fn_materia_aprobada lee este Estado, por eso habilita correlativas.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_recalcular$$
CREATE PROCEDURE sp_calificacion_recalcular(IN p_id_oferta INT)   -- NULL = todas las ofertas
BEGIN
    -- Un examen final sin habilitación no es válido: se elimina
    UPDATE calificacion c
      LEFT JOIN oferta_evaluacion ev ON ev.ID_Oferta = c.ID_Oferta
       SET c.Examen_Final = NULL
     WHERE c.Examen_Final IS NOT NULL
       AND (p_id_oferta IS NULL OR c.ID_Oferta = p_id_oferta)
       AND NOT (    c.P1_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P1,0) = 0 OR c.P1_Proceso IS NOT NULL)
                AND c.P2_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P2,0) = 0 OR c.P2_Proceso IS NOT NULL)
                AND c.P3_Examen IS NOT NULL AND (COALESCE(ev.Proceso_P3,0) = 0 OR c.P3_Proceso IS NOT NULL)
                AND COALESCE(c.P1_Proceso,0) + COALESCE(c.P1_Examen,0)
                  + COALESCE(c.P2_Proceso,0) + COALESCE(c.P2_Examen,0)
                  + COALESCE(c.P3_Proceso,0) + COALESCE(c.P3_Examen,0) >= fn_puntaje_habilita_final());

    UPDATE inscripcion_detalle d
      JOIN vw_calificacion_resumen r
        ON r.ID_Inscripcion = d.ID_Inscripcion AND r.ID_Oferta = d.ID_Oferta
       SET d.Nota_Final = IF(r.Completa = 1, r.Total_Acumulado, NULL),
           d.Estado     = CASE WHEN r.Completa = 0 THEN 'CURSANDO'
                               WHEN r.Total_Acumulado >= fn_puntaje_aprobacion() THEN 'APROBADA'
                               ELSE 'REPROBADA' END
     WHERE (p_id_oferta IS NULL OR d.ID_Oferta = p_id_oferta)
       AND d.Estado <> 'RETIRADA';
END$$

-- ---------------------------------------------------------------------
-- 9. Datos de la oferta + configuración + estudiantes con sus notas (JSON)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_oferta_json$$
CREATE PROCEDURE sp_calificacion_oferta_json(IN p_id_usuario INT, IN p_id_oferta INT)
BEGIN
    IF fn_puede_calificar(p_id_usuario, p_id_oferta) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tiene permiso para calificar esta oferta.';
    END IF;

    SELECT JSON_OBJECT(
        'oferta', (
            SELECT JSON_OBJECT(
                       'id_oferta',          v.ID_Oferta,
                       'periodo',            v.Periodo,
                       'carrera',            v.Carrera,
                       'materia',            v.Materia,
                       'seccion',            v.Seccion,
                       'profesor',           v.Profesor,
                       'proceso_p1',         COALESCE(ev.Proceso_P1, 0),
                       'proceso_p2',         COALESCE(ev.Proceso_P2, 0),
                       'proceso_p3',         COALESCE(ev.Proceso_P3, 0),
                       'puntaje_aprobacion', fn_puntaje_aprobacion(),
                       'puntaje_habilita_final', fn_puntaje_habilita_final(),
                       'editable',           (v.Estado_Periodo = 'ABIERTO' AND v.Estado_Oferta <> 'CANCELADA'))
              FROM vw_ofertas_academicas v
              LEFT JOIN oferta_evaluacion ev ON ev.ID_Oferta = v.ID_Oferta
             WHERE v.ID_Oferta = p_id_oferta),
        'estudiantes', COALESCE((
            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                       'id_inscripcion',  d.ID_Inscripcion,
                       'id_estudiante',   e.ID_Estudiante,
                       'nombre',          e.Nombre_Completo,
                       'documento',       e.Documento,
                       'estado_inscripcion', i.Estado,
                       'estado',          d.Estado,
                       'nota_final',      d.Nota_Final,
                       'p1_proceso',      c.P1_Proceso,
                       'p1_examen',       c.P1_Examen,
                       'p2_proceso',      c.P2_Proceso,
                       'p2_examen',       c.P2_Examen,
                       'p3_proceso',      c.P3_Proceso,
                       'p3_examen',       c.P3_Examen,
                       'examen_final',    c.Examen_Final))
              FROM inscripcion_detalle d
              JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
              JOIN estudiante e  ON e.ID_Estudiante  = i.ID_Estudiante
              LEFT JOIN calificacion c
                     ON c.ID_Inscripcion = d.ID_Inscripcion AND c.ID_Oferta = d.ID_Oferta
             WHERE d.ID_Oferta = p_id_oferta
               AND i.Estado = 'CONFIRMADA'
               AND d.Estado <> 'RETIRADA'), JSON_ARRAY())
    ) AS json_resultado;
END$$

-- ---------------------------------------------------------------------
-- 10. Guarda la configuración de proceso de una oferta
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_config_guardar$$
CREATE PROCEDURE sp_calificacion_config_guardar(
    IN p_id_usuario INT, IN p_id_oferta INT,
    IN p_proceso_p1 DECIMAL(5,2), IN p_proceso_p2 DECIMAL(5,2), IN p_proceso_p3 DECIMAL(5,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF fn_puede_calificar(p_id_usuario, p_id_oferta) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tiene permiso para calificar esta oferta.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM oferta_materia o
                     JOIN periodo_academico pa ON pa.ID_Periodo = o.ID_Periodo
                    WHERE o.ID_Oferta = p_id_oferta
                      AND pa.Estado = 'ABIERTO' AND o.Estado <> 'CANCELADA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período no está abierto o la oferta fue cancelada.';
    END IF;

    IF p_proceso_p1 IS NULL OR p_proceso_p2 IS NULL OR p_proceso_p3 IS NULL
       OR p_proceso_p1 NOT BETWEEN 0 AND 10
       OR p_proceso_p2 NOT BETWEEN 0 AND 30
       OR p_proceso_p3 NOT BETWEEN 0 AND 30 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Proceso fuera de rango: 1.er parcial 0-10, 2.º y 3.er parcial 0-30.';
    END IF;

    IF EXISTS (SELECT 1 FROM calificacion c
                WHERE c.ID_Oferta = p_id_oferta
                  AND (c.P1_Proceso > p_proceso_p1 OR c.P1_Examen > 10 - p_proceso_p1
                    OR c.P2_Proceso > p_proceso_p2 OR c.P2_Examen > 30 - p_proceso_p2
                    OR c.P3_Proceso > p_proceso_p3 OR c.P3_Examen > 30 - p_proceso_p3)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hay notas cargadas que superan los nuevos máximos. Corríjalas antes de cambiar el proceso.';
    END IF;

    START TRANSACTION;

    INSERT INTO oferta_evaluacion (ID_Oferta, Proceso_P1, Proceso_P2, Proceso_P3)
    VALUES (p_id_oferta, p_proceso_p1, p_proceso_p2, p_proceso_p3)
    ON DUPLICATE KEY UPDATE Proceso_P1 = p_proceso_p1,
                            Proceso_P2 = p_proceso_p2,
                            Proceso_P3 = p_proceso_p3;

    CALL sp_calificacion_recalcular(p_id_oferta);

    COMMIT;

    SELECT JSON_OBJECT('ok', TRUE, 'mensaje', 'Configuración de proceso guardada.') AS json_resultado;
END$$

-- ---------------------------------------------------------------------
-- 11. Guarda las notas de una oferta (JSON) y recalcula estados
--     {"id_oferta":10002,"notas":[{"id_inscripcion":1,"p1_proceso":null,
--       "p1_examen":8,"p2_proceso":null,"p2_examen":25,"p3_proceso":null,
--       "p3_examen":22,"examen_final":20}]}
--     Cada fila reemplaza las notas de ese estudiante (null = sin cargar).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_guardar_json$$
CREATE PROCEDURE sp_calificacion_guardar_json(IN p_id_usuario INT, IN p_solicitud LONGTEXT)
BEGIN
    DECLARE v_id_oferta INT;
    DECLARE v_p1 DECIMAL(5,2);
    DECLARE v_p2 DECIMAL(5,2);
    DECLARE v_p3 DECIMAL(5,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_solicitud IS NULL OR JSON_VALID(p_solicitud) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud JSON no es válida.';
    END IF;

    SET v_id_oferta = JSON_UNQUOTE(JSON_EXTRACT(p_solicitud, '$.id_oferta'));
    IF v_id_oferta IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debe indicar la oferta.';
    END IF;

    IF JSON_TYPE(JSON_EXTRACT(p_solicitud, '$.notas')) <> 'ARRAY'
       OR JSON_LENGTH(p_solicitud, '$.notas') = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay notas para guardar.';
    END IF;

    IF fn_puede_calificar(p_id_usuario, v_id_oferta) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tiene permiso para calificar esta oferta.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM oferta_materia o
                     JOIN periodo_academico pa ON pa.ID_Periodo = o.ID_Periodo
                    WHERE o.ID_Oferta = v_id_oferta
                      AND pa.Estado = 'ABIERTO' AND o.Estado <> 'CANCELADA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período no está abierto o la oferta fue cancelada.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_notas;
    CREATE TEMPORARY TABLE tmp_notas (
        id_inscripcion INT NOT NULL PRIMARY KEY,
        p1_proceso     DECIMAL(5,2) NULL,
        p1_examen      DECIMAL(5,2) NULL,
        p2_proceso     DECIMAL(5,2) NULL,
        p2_examen      DECIMAL(5,2) NULL,
        p3_proceso     DECIMAL(5,2) NULL,
        p3_examen      DECIMAL(5,2) NULL,
        examen_final   DECIMAL(5,2) NULL
    );

    INSERT INTO tmp_notas
    SELECT jt.id_inscripcion, jt.p1_proceso, jt.p1_examen, jt.p2_proceso, jt.p2_examen,
           jt.p3_proceso, jt.p3_examen, jt.examen_final
      FROM JSON_TABLE(p_solicitud, '$.notas[*]' COLUMNS (
               id_inscripcion INT          PATH '$.id_inscripcion',
               p1_proceso     DECIMAL(5,2) PATH '$.p1_proceso'  NULL ON EMPTY NULL ON ERROR,
               p1_examen      DECIMAL(5,2) PATH '$.p1_examen'   NULL ON EMPTY NULL ON ERROR,
               p2_proceso     DECIMAL(5,2) PATH '$.p2_proceso'  NULL ON EMPTY NULL ON ERROR,
               p2_examen      DECIMAL(5,2) PATH '$.p2_examen'   NULL ON EMPTY NULL ON ERROR,
               p3_proceso     DECIMAL(5,2) PATH '$.p3_proceso'  NULL ON EMPTY NULL ON ERROR,
               p3_examen      DECIMAL(5,2) PATH '$.p3_examen'   NULL ON EMPTY NULL ON ERROR,
               examen_final   DECIMAL(5,2) PATH '$.examen_final' NULL ON EMPTY NULL ON ERROR)) jt
     WHERE jt.id_inscripcion IS NOT NULL;

    -- Todas las filas deben ser de esta oferta y estar activas
    IF EXISTS (SELECT 1
                 FROM tmp_notas t
                 LEFT JOIN inscripcion_detalle d
                        ON d.ID_Inscripcion = t.id_inscripcion AND d.ID_Oferta = v_id_oferta
                 LEFT JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
                WHERE d.ID_Inscripcion IS NULL OR d.Estado = 'RETIRADA' OR i.Estado <> 'CONFIRMADA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo se califican inscripciones confirmadas de esta materia.';
    END IF;

    -- Máximos según el proceso configurado para la oferta
    SET v_p1 = COALESCE((SELECT Proceso_P1 FROM oferta_evaluacion WHERE ID_Oferta = v_id_oferta), 0);
    SET v_p2 = COALESCE((SELECT Proceso_P2 FROM oferta_evaluacion WHERE ID_Oferta = v_id_oferta), 0);
    SET v_p3 = COALESCE((SELECT Proceso_P3 FROM oferta_evaluacion WHERE ID_Oferta = v_id_oferta), 0);

    IF EXISTS (SELECT 1 FROM tmp_notas t
                WHERE t.p1_proceso NOT BETWEEN 0 AND v_p1
                   OR t.p1_examen  NOT BETWEEN 0 AND 10 - v_p1
                   OR t.p2_proceso NOT BETWEEN 0 AND v_p2
                   OR t.p2_examen  NOT BETWEEN 0 AND 30 - v_p2
                   OR t.p3_proceso NOT BETWEEN 0 AND v_p3
                   OR t.p3_examen  NOT BETWEEN 0 AND 30 - v_p3
                   OR t.examen_final NOT BETWEEN 0 AND 30) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hay notas fuera de rango. Revise el máximo de cada casilla.';
    END IF;

    -- El examen final solo se admite con los tres parciales cargados y suma >= 60
    IF EXISTS (SELECT 1 FROM tmp_notas t
                WHERE t.examen_final IS NOT NULL
                  AND NOT (    t.p1_examen IS NOT NULL AND (v_p1 = 0 OR t.p1_proceso IS NOT NULL)
                           AND t.p2_examen IS NOT NULL AND (v_p2 = 0 OR t.p2_proceso IS NOT NULL)
                           AND t.p3_examen IS NOT NULL AND (v_p3 = 0 OR t.p3_proceso IS NOT NULL)
                           AND COALESCE(t.p1_proceso,0) + COALESCE(t.p1_examen,0)
                             + COALESCE(t.p2_proceso,0) + COALESCE(t.p2_examen,0)
                             + COALESCE(t.p3_proceso,0) + COALESCE(t.p3_examen,0)
                               >= fn_puntaje_habilita_final())) THEN
        SET @msg = CONCAT('Examen final no habilitado: se requieren ',
                          CAST(fn_puntaje_habilita_final() AS UNSIGNED),
                          ' puntos entre los tres parciales.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
    END IF;

    START TRANSACTION;

    INSERT INTO calificacion (ID_Inscripcion, ID_Oferta, P1_Proceso, P1_Examen, P2_Proceso,
                              P2_Examen, P3_Proceso, P3_Examen, Examen_Final)
    SELECT t.id_inscripcion, v_id_oferta, t.p1_proceso, t.p1_examen, t.p2_proceso,
           t.p2_examen, t.p3_proceso, t.p3_examen, t.examen_final
      FROM tmp_notas t
    ON DUPLICATE KEY UPDATE P1_Proceso = t.p1_proceso, P1_Examen = t.p1_examen,
                            P2_Proceso = t.p2_proceso, P2_Examen = t.p2_examen,
                            P3_Proceso = t.p3_proceso, P3_Examen = t.p3_examen,
                            Examen_Final = t.examen_final;

    CALL sp_calificacion_recalcular(v_id_oferta);

    COMMIT;

    DROP TEMPORARY TABLE IF EXISTS tmp_notas;

    SELECT JSON_OBJECT(
        'ok',      TRUE,
        'mensaje', 'Notas guardadas correctamente.',
        'estudiantes', COALESCE((
            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                       'id_inscripcion', d.ID_Inscripcion,
                       'nota_final',     d.Nota_Final,
                       'estado',         d.Estado))
              FROM inscripcion_detalle d
             WHERE d.ID_Oferta = v_id_oferta), JSON_ARRAY())
    ) AS json_resultado;
END$$

-- ---------------------------------------------------------------------
-- 12. Calificar por estudiante: todas las materias CONFIRMADAS del estudiante en el
--     período que el usuario puede calificar (fn_puede_calificar), cada una con su
--     configuración de proceso y sus notas. Las notas se guardan con
--     sp_calificacion_guardar_json (una llamada por materia), que repite todas las validaciones.
--     'pendientes' = materias del período con la inscripción todavía PENDIENTE (no se califican).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calificacion_estudiante_json$$
CREATE PROCEDURE sp_calificacion_estudiante_json(
    IN p_id_usuario INT, IN p_id_estudiante INT, IN p_id_periodo INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM usuario
                    WHERE ID_Usuario = p_id_usuario AND Estado = 'ACTIVO'
                      AND Rol IN ('ADMINISTRADOR', 'DOCENTE')) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo docentes y administradores pueden cargar calificaciones.';
    END IF;

    IF p_id_estudiante IS NULL
       OR NOT EXISTS (SELECT 1 FROM estudiante WHERE ID_Estudiante = p_id_estudiante) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estudiante no existe.';
    END IF;

    IF p_id_periodo IS NULL
       OR NOT EXISTS (SELECT 1 FROM periodo_academico WHERE ID_Periodo = p_id_periodo) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El período académico no existe.';
    END IF;

    SELECT JSON_OBJECT(
        'estudiante', (
            SELECT JSON_OBJECT(
                       'id_estudiante', e.ID_Estudiante,
                       'nombre',        e.Nombre_Completo,
                       'documento',     e.Documento,
                       'id_carrera',    e.ID_Carrera,
                       'carrera',       c.Nombre_Carrera)
              FROM estudiante e
              LEFT JOIN carrera c ON c.ID_Carrera = e.ID_Carrera
             WHERE e.ID_Estudiante = p_id_estudiante),
        'periodo', (
            SELECT CONCAT(pa.Anio, ' - ', pa.Numero_Semestre, '° Semestre')
              FROM periodo_academico pa
             WHERE pa.ID_Periodo = p_id_periodo),
        'pendientes', (
            SELECT COUNT(*)
              FROM inscripcion i
              JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
             WHERE i.ID_Estudiante = p_id_estudiante
               AND i.ID_Periodo    = p_id_periodo
               AND i.Estado        = 'PENDIENTE'
               AND d.Estado       <> 'RETIRADA'
               AND fn_puede_calificar(p_id_usuario, d.ID_Oferta) = 1),
        'materias', COALESCE((
            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                       'id_oferta',          v.ID_Oferta,
                       'id_inscripcion',     d.ID_Inscripcion,
                       'materia',            v.Materia,
                       'semestre',           v.Semestre_Materia,
                       'seccion',            v.Seccion,
                       'profesor',           v.Profesor,
                       'carrera',            v.Carrera,
                       'proceso_p1',         COALESCE(ev.Proceso_P1, 0),
                       'proceso_p2',         COALESCE(ev.Proceso_P2, 0),
                       'proceso_p3',         COALESCE(ev.Proceso_P3, 0),
                       'puntaje_aprobacion', fn_puntaje_aprobacion(),
                       'puntaje_habilita_final', fn_puntaje_habilita_final(),
                       'editable',           (v.Estado_Periodo = 'ABIERTO' AND v.Estado_Oferta <> 'CANCELADA'),
                       'estado',             d.Estado,
                       'nota_final',         d.Nota_Final,
                       'p1_proceso',         c.P1_Proceso,
                       'p1_examen',          c.P1_Examen,
                       'p2_proceso',         c.P2_Proceso,
                       'p2_examen',          c.P2_Examen,
                       'p3_proceso',         c.P3_Proceso,
                       'p3_examen',          c.P3_Examen,
                       'examen_final',       c.Examen_Final))
              FROM inscripcion i
              JOIN inscripcion_detalle d   ON d.ID_Inscripcion = i.ID_Inscripcion
              JOIN vw_ofertas_academicas v ON v.ID_Oferta      = d.ID_Oferta
              LEFT JOIN oferta_evaluacion ev ON ev.ID_Oferta = d.ID_Oferta
              LEFT JOIN calificacion c
                     ON c.ID_Inscripcion = d.ID_Inscripcion AND c.ID_Oferta = d.ID_Oferta
             WHERE i.ID_Estudiante = p_id_estudiante
               AND i.ID_Periodo    = p_id_periodo
               AND i.Estado        = 'CONFIRMADA'
               AND d.Estado       <> 'RETIRADA'
               AND fn_puede_calificar(p_id_usuario, d.ID_Oferta) = 1), JSON_ARRAY())
    ) AS json_resultado;
END$$

DELIMITER ;

-- Recalcula lo ya cargado con la regla del examen final
CALL sp_calificacion_recalcular(NULL);
