-- =====================================================================
--  ESTADOS DE LA INSCRIPCIÓN  (Grupo 2)  ·  Sistema UEP–OPED
--  Base: academico (MySQL 8)  ·  Se puede ejecutar más de una vez.
--  Reemplaza a inscripcion_confirmada.sql (ese archivo ya no se usa).
--
--  Flujo (consigna 4.1, puntos 1 y 2):
--    1. El ADMINISTRADOR inscribe al estudiante en un período ABIERTO.
--       Solo se aceptan materias con correlativas aprobadas y con cupo.
--       La inscripción queda PENDIENTE.
--    2. El ADMINISTRADOR revisa las inscripciones PENDIENTES (con las
--       correlativas de cada materia y su nota final) y las pasa a
--       CONFIRMADA o ANULADA desde la pantalla «Confirmar inscripciones».
--    3. Solo las inscripciones CONFIRMADAS se califican (calificaciones.sql).
--
--  Reglas:
--    · Si se agregan materias a una inscripción CONFIRMADA, vuelve a
--      PENDIENTE para que el administrador revise las nuevas.
--    · Anular: solo desde PENDIENTE y sin calificaciones cargadas. Las
--      materias pasan a RETIRADA y se liberan los cupos.
--    · Una inscripción ANULADA se puede volver a abrir inscribiendo de
--      nuevo al estudiante en el mismo período (queda PENDIENTE).
--
--  Contenido:
--    fn_materia_aprobada            (no cuenta materias de inscripciones ANULADAS)
--    sp_inscripcion_registrar_json  (deja la inscripción PENDIENTE)
--    sp_inscripcion_revision        (listado para confirmar o anular)
--    sp_inscripcion_cambiar_estado  (PENDIENTE -> CONFIRMADA | ANULADA)
--
--  Ejecutar DESPUÉS de bk_academico.sql, usuario_login.sql y calificaciones.sql.
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

DELIMITER $$

-- ---------------------------------------------------------------------
-- 1. ¿El estudiante aprobó la materia del plan?
--    Igual que la del dump, pero ignora las inscripciones ANULADAS.
--    La usan las correlativas (inscripción) y el estado de las materias.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_materia_aprobada$$
CREATE FUNCTION fn_materia_aprobada(
    p_id_estudiante INT,
    p_id_plan       INT,
    p_id_materia    INT
) RETURNS TINYINT
    READS SQL DATA
BEGIN
    RETURN EXISTS (
        SELECT 1
          FROM inscripcion i
          JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
          JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
         WHERE i.ID_Estudiante = p_id_estudiante
           AND i.Estado       <> 'ANULADA'
           AND o.ID_Plan       = p_id_plan
           AND o.ID_Materia    = p_id_materia
           AND d.Estado        = 'APROBADA'
    );
END$$

-- ---------------------------------------------------------------------
-- 2. Registrar la inscripción (JSON desde Java). Queda PENDIENTE.
--    p_solicitud: {"id_estudiante":1001,"id_periodo":202602,"ofertas":[10001,10002]}
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_inscripcion_registrar_json$$
CREATE PROCEDURE sp_inscripcion_registrar_json(
    IN p_solicitud LONGTEXT
)
BEGIN
    DECLARE v_id_estudiante  INT;
    DECLARE v_id_periodo     INT;
    DECLARE v_id_plan        INT;
    DECLARE v_id_inscripcion INT;
    DECLARE v_estado_insc    VARCHAR(20);
    DECLARE v_id_oferta      INT;
    DECLARE v_id_materia     INT;
    DECLARE v_plan_oferta    INT;
    DECLARE v_periodo_oferta INT;
    DECLARE v_estado_oferta  VARCHAR(20);
    DECLARE v_cupo           INT;
    DECLARE v_inscriptos     INT;
    DECLARE v_materia        VARCHAR(150);
    DECLARE v_pendientes     VARCHAR(500);
    DECLARE v_mensaje        VARCHAR(200);
    DECLARE v_fin            BOOLEAN DEFAULT FALSE;

    DECLARE cur_ofertas CURSOR FOR
        SELECT DISTINCT jt.id_oferta
          FROM JSON_TABLE(p_solicitud, '$.ofertas[*]'
                 COLUMNS (id_oferta INT PATH '$')) jt;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    -- Ante cualquier error: deshacer y propagar el mensaje a Java
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- ---------- Validaciones de la solicitud ----------
    IF p_solicitud IS NULL OR JSON_VALID(p_solicitud) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud JSON no es válida.';
    END IF;

    SET v_id_estudiante = JSON_UNQUOTE(JSON_EXTRACT(p_solicitud, '$.id_estudiante'));
    SET v_id_periodo    = JSON_UNQUOTE(JSON_EXTRACT(p_solicitud, '$.id_periodo'));

    IF v_id_estudiante IS NULL OR v_id_periodo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe indicar id_estudiante e id_periodo.';
    END IF;

    IF JSON_TYPE(JSON_EXTRACT(p_solicitud, '$.ofertas')) <> 'ARRAY'
       OR JSON_LENGTH(p_solicitud, '$.ofertas') = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe seleccionar al menos una materia.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM estudiante
                    WHERE ID_Estudiante = v_id_estudiante AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante no existe o no está activo.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM periodo_academico
                    WHERE ID_Periodo = v_id_periodo AND Estado = 'ABIERTO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período no existe o no está abierto para inscripción.';
    END IF;

    SELECT pe.ID_Plan INTO v_id_plan
      FROM estudiante e
      JOIN plan_estudio pe ON pe.ID_Carrera = e.ID_Carrera AND pe.Vigente = TRUE
     WHERE e.ID_Estudiante = v_id_estudiante
     LIMIT 1;

    IF v_id_plan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La carrera del estudiante no tiene un plan vigente.';
    END IF;

    START TRANSACTION;

    -- ---------- Cabecera de inscripción ----------
    SELECT ID_Inscripcion, Estado
      INTO v_id_inscripcion, v_estado_insc
      FROM inscripcion
     WHERE ID_Estudiante = v_id_estudiante
       AND ID_Periodo    = v_id_periodo
     FOR UPDATE;

    SET v_fin = FALSE;   -- el SELECT INTO sin filas activa el handler NOT FOUND

    IF v_id_inscripcion IS NULL THEN
        INSERT INTO inscripcion (ID_Estudiante, ID_Periodo, Fecha_Inscripcion, Estado)
        VALUES (v_id_estudiante, v_id_periodo, CURDATE(), 'PENDIENTE');
        SET v_id_inscripcion = LAST_INSERT_ID();
        SET v_mensaje = 'Inscripción registrada como PENDIENTE.';
    ELSEIF v_estado_insc = 'ANULADA' THEN
        -- Se vuelve a abrir: las materias anuladas (RETIRADA, sin notas) se descartan
        DELETE FROM inscripcion_detalle
         WHERE ID_Inscripcion = v_id_inscripcion AND Estado = 'RETIRADA';
        UPDATE inscripcion
           SET Estado = 'PENDIENTE', Fecha_Inscripcion = CURDATE()
         WHERE ID_Inscripcion = v_id_inscripcion;
        SET v_mensaje = 'La inscripción anulada se volvió a abrir y quedó PENDIENTE.';
    ELSEIF v_estado_insc = 'CONFIRMADA' THEN
        -- Materias nuevas: el administrador debe revisarlas de nuevo
        UPDATE inscripcion SET Estado = 'PENDIENTE' WHERE ID_Inscripcion = v_id_inscripcion;
        SET v_mensaje = 'Materias agregadas. La inscripción volvió a PENDIENTE hasta que se confirme.';
    ELSE
        SET v_mensaje = 'Materias agregadas a la inscripción PENDIENTE.';
    END IF;

    -- ---------- Recorrer y validar cada oferta ----------
    OPEN cur_ofertas;

    leer: LOOP
        FETCH cur_ofertas INTO v_id_oferta;
        IF v_fin THEN
            LEAVE leer;
        END IF;

        SET v_plan_oferta = NULL;

        -- Bloquear la fila de la oferta para controlar el cupo
        SELECT o.ID_Plan, o.ID_Materia, o.ID_Periodo, o.Estado, o.Cupo, m.Nombre_Materia
          INTO v_plan_oferta, v_id_materia, v_periodo_oferta, v_estado_oferta, v_cupo, v_materia
          FROM oferta_materia o
          JOIN materia m ON m.ID_Materia = o.ID_Materia
         WHERE o.ID_Oferta = v_id_oferta
         FOR UPDATE;

        SET v_fin = FALSE;

        IF v_plan_oferta IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una de las ofertas seleccionadas no existe.';
        END IF;

        IF v_periodo_oferta <> v_id_periodo THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no pertenece al período indicado.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF v_plan_oferta <> v_id_plan THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no corresponde al plan del estudiante.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF v_estado_oferta <> 'ABIERTA' THEN
            SET @msg = LEFT(CONCAT(v_materia, ': la oferta no está abierta.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF fn_materia_aprobada(v_id_estudiante, v_plan_oferta, v_id_materia) = 1 THEN
            SET @msg = LEFT(CONCAT(v_materia, ': ya fue aprobada.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        -- La misma materia (esta u otra sección) no puede estar dos veces en el período
        IF EXISTS (SELECT 1
                     FROM inscripcion_detalle d
                     JOIN oferta_materia o2 ON o2.ID_Oferta = d.ID_Oferta
                    WHERE d.ID_Inscripcion = v_id_inscripcion
                      AND d.Estado <> 'RETIRADA'
                      AND o2.ID_Plan    = v_plan_oferta
                      AND o2.ID_Materia = v_id_materia) THEN
            SET @msg = LEFT(CONCAT(v_materia, ': ya está inscripto en el período.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        -- Correlativas no aprobadas (la correlativa debe tener Nota_Final y Estado APROBADA)
        SELECT GROUP_CONCAT(mc.Nombre_Materia SEPARATOR ', ')
          INTO v_pendientes
          FROM materia_correlativa cor
          JOIN materia mc ON mc.ID_Materia = cor.ID_Materia_Correlativa
         WHERE cor.ID_Plan    = v_plan_oferta
           AND cor.ID_Materia = v_id_materia
           AND fn_materia_aprobada(v_id_estudiante, cor.ID_Plan,
                                   cor.ID_Materia_Correlativa) = 0;

        IF v_pendientes IS NOT NULL THEN
            SET @msg = LEFT(CONCAT(v_materia, ': debe aprobar ', v_pendientes), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        -- Cupo: cuentan las inscripciones PENDIENTES y CONFIRMADAS (no las materias retiradas)
        SELECT COUNT(*) INTO v_inscriptos
          FROM inscripcion_detalle d
          JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
         WHERE d.ID_Oferta = v_id_oferta
           AND d.Estado   <> 'RETIRADA'
           AND i.Estado IN ('PENDIENTE', 'CONFIRMADA');

        IF v_inscriptos >= v_cupo THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no hay cupos disponibles.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        INSERT INTO inscripcion_detalle (ID_Inscripcion, ID_Oferta, Nota_Final, Estado)
        VALUES (v_id_inscripcion, v_id_oferta, NULL, 'CURSANDO');
    END LOOP;

    CLOSE cur_ofertas;

    COMMIT;

    -- ---------- Respuesta ----------
    SELECT JSON_OBJECT(
        'ok',             TRUE,
        'mensaje',        CONCAT(v_mensaje, ' Confírmela o anúlela en «Confirmar inscripciones».'),
        'id_inscripcion', v_id_inscripcion,
        'estado',         'PENDIENTE',
        'materias', (
            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                       'id_oferta', o.ID_Oferta,
                       'materia',   m.Nombre_Materia,
                       'seccion',   o.Seccion,
                       'estado',    d.Estado))
              FROM inscripcion_detalle d
              JOIN oferta_materia o ON o.ID_Oferta  = d.ID_Oferta
              JOIN materia m        ON m.ID_Materia = o.ID_Materia
             WHERE d.ID_Inscripcion = v_id_inscripcion)
    ) AS json_resultado;
END$$

-- ---------------------------------------------------------------------
-- 3. Inscripciones para revisar (una fila por materia; Java las agrupa)
--    Solo ADMINISTRADOR. Filtros opcionales (NULL = todos):
--    p_estado: PENDIENTE | CONFIRMADA | ANULADA | NULL (todas)
--    Correlativas: cada correlativa de la materia con su estado y la
--    Nota_Final con que se aprobó, para decidir si se confirma.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_inscripcion_revision$$
CREATE PROCEDURE sp_inscripcion_revision(
    IN p_id_usuario INT,
    IN p_id_periodo INT,
    IN p_id_carrera INT,
    IN p_semestre   INT,
    IN p_estado     VARCHAR(12)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci,
    IN p_texto      VARCHAR(100)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci)
BEGIN
    DECLARE v_filtro VARCHAR(110)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    IF NOT EXISTS (SELECT 1 FROM usuario
                    WHERE ID_Usuario = p_id_usuario
                      AND Rol = 'ADMINISTRADOR' AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo el administrador puede revisar inscripciones.';
    END IF;

    SET v_filtro = CONCAT('%', TRIM(IFNULL(p_texto, '')), '%');

    SELECT i.ID_Inscripcion,
           i.Estado                                      AS Estado_Inscripcion,
           DATE_FORMAT(i.Fecha_Inscripcion, '%d/%m/%Y')  AS Fecha_Inscripcion,
           e.ID_Estudiante,
           e.Nombre_Completo                             AS Estudiante,
           e.Documento,
           c.Nombre_Carrera                              AS Carrera,
           CONCAT(pa.Anio, ' - ', pa.Numero_Semestre, '° Semestre') AS Periodo,
           pa.Estado                                     AS Estado_Periodo,
           EXISTS (SELECT 1 FROM calificacion ca
                    WHERE ca.ID_Inscripcion = i.ID_Inscripcion
                      AND (ca.P1_Proceso IS NOT NULL OR ca.P1_Examen IS NOT NULL
                          OR ca.P2_Proceso IS NOT NULL OR ca.P2_Examen IS NOT NULL
                          OR ca.P3_Proceso IS NOT NULL OR ca.P3_Examen IS NOT NULL
                          OR ca.Examen_Final IS NOT NULL))      AS Tiene_Notas,
           d.ID_Oferta,
           pm.Semestre                                   AS Semestre_Materia,
           m.Nombre_Materia                              AS Materia,
           m.Creditos,
           o.Seccion,
           d.Estado                                      AS Estado_Materia,
           (SELECT GROUP_CONCAT(
                       CONCAT(mc.Nombre_Materia, ' — ',
                              IF(fn_materia_aprobada(e.ID_Estudiante, cor.ID_Plan,
                                                     cor.ID_Materia_Correlativa) = 1,
                                 CONCAT('aprobada con ',
                                        COALESCE((SELECT FORMAT(MAX(d2.Nota_Final), 2, 'es_ES')
                                                    FROM inscripcion i2
                                                    JOIN inscripcion_detalle d2 ON d2.ID_Inscripcion = i2.ID_Inscripcion
                                                    JOIN oferta_materia o2      ON o2.ID_Oferta      = d2.ID_Oferta
                                                   WHERE i2.ID_Estudiante = e.ID_Estudiante
                                                     AND i2.Estado       <> 'ANULADA'
                                                     AND o2.ID_Plan       = cor.ID_Plan
                                                     AND o2.ID_Materia    = cor.ID_Materia_Correlativa
                                                     AND d2.Estado        = 'APROBADA'), 's/n')),
                                 'NO aprobada'))
                       ORDER BY mc.Nombre_Materia SEPARATOR ' | ')
              FROM materia_correlativa cor
              JOIN materia mc ON mc.ID_Materia = cor.ID_Materia_Correlativa
             WHERE cor.ID_Plan = o.ID_Plan AND cor.ID_Materia = o.ID_Materia)  AS Correlativas
      FROM inscripcion i
      JOIN estudiante e         ON e.ID_Estudiante  = i.ID_Estudiante
      LEFT JOIN carrera c       ON c.ID_Carrera     = e.ID_Carrera
      JOIN periodo_academico pa ON pa.ID_Periodo    = i.ID_Periodo
      JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
      JOIN oferta_materia o     ON o.ID_Oferta      = d.ID_Oferta
      JOIN plan_materia pm      ON pm.ID_Plan = o.ID_Plan AND pm.ID_Materia = o.ID_Materia
      JOIN materia m            ON m.ID_Materia     = o.ID_Materia
     WHERE (p_id_periodo IS NULL OR i.ID_Periodo = p_id_periodo)
       AND (p_id_carrera IS NULL OR e.ID_Carrera = p_id_carrera)
       AND (p_estado IS NULL OR p_estado = '' OR i.Estado = p_estado)
       -- semestre: la inscripción se muestra completa si tiene alguna materia de ese semestre
       AND (p_semestre IS NULL OR EXISTS (
                SELECT 1 FROM inscripcion_detalle dx
                  JOIN oferta_materia ox ON ox.ID_Oferta = dx.ID_Oferta
                  JOIN plan_materia pmx  ON pmx.ID_Plan = ox.ID_Plan AND pmx.ID_Materia = ox.ID_Materia
                 WHERE dx.ID_Inscripcion = i.ID_Inscripcion AND pmx.Semestre = p_semestre))
       AND (TRIM(IFNULL(p_texto, '')) = ''
            OR e.Nombre_Completo COLLATE utf8mb4_unicode_ci LIKE v_filtro COLLATE utf8mb4_unicode_ci
            OR e.Documento       COLLATE utf8mb4_unicode_ci LIKE v_filtro COLLATE utf8mb4_unicode_ci)
     ORDER BY FIELD(i.Estado, 'PENDIENTE', 'CONFIRMADA', 'ANULADA'),
              i.Fecha_Inscripcion, e.Nombre_Completo, i.ID_Inscripcion,
              pm.Semestre, m.Nombre_Materia;
END$$

-- ---------------------------------------------------------------------
-- 4. Confirmar o anular una inscripción PENDIENTE (solo ADMINISTRADOR)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_inscripcion_cambiar_estado$$
CREATE PROCEDURE sp_inscripcion_cambiar_estado(
    IN p_id_usuario     INT,
    IN p_id_inscripcion INT,
    IN p_estado         VARCHAR(12)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci
)
BEGIN
    DECLARE v_estado  VARCHAR(20);
    DECLARE v_periodo VARCHAR(20);
    DECLARE v_nombre  VARCHAR(120);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM usuario
                    WHERE ID_Usuario = p_id_usuario
                      AND Rol = 'ADMINISTRADOR' AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo el administrador puede confirmar o anular inscripciones.';
    END IF;

    IF p_estado IS NULL OR p_estado NOT IN ('CONFIRMADA', 'ANULADA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estado inválido: use CONFIRMADA o ANULADA.';
    END IF;

    START TRANSACTION;

    SELECT i.Estado, pa.Estado, e.Nombre_Completo
      INTO v_estado, v_periodo, v_nombre
      FROM inscripcion i
      JOIN periodo_academico pa ON pa.ID_Periodo = i.ID_Periodo
      JOIN estudiante e         ON e.ID_Estudiante = i.ID_Estudiante
     WHERE i.ID_Inscripcion = p_id_inscripcion
     FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La inscripción no existe.';
    END IF;

    IF v_estado <> 'PENDIENTE' THEN
        SET @msg = CONCAT('La inscripción ya está ', v_estado, '; solo se cambian las PENDIENTES.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
    END IF;

    IF v_periodo <> 'ABIERTO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El período de la inscripción no está abierto.';
    END IF;

    IF p_estado = 'CONFIRMADA' THEN
        IF NOT EXISTS (SELECT 1 FROM inscripcion_detalle
                        WHERE ID_Inscripcion = p_id_inscripcion AND Estado <> 'RETIRADA') THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La inscripción no tiene materias para confirmar.';
        END IF;
        UPDATE inscripcion SET Estado = 'CONFIRMADA' WHERE ID_Inscripcion = p_id_inscripcion;
    ELSE
        IF EXISTS (SELECT 1 FROM calificacion ca
                    WHERE ca.ID_Inscripcion = p_id_inscripcion
                      AND (ca.P1_Proceso IS NOT NULL OR ca.P1_Examen IS NOT NULL
                          OR ca.P2_Proceso IS NOT NULL OR ca.P2_Examen IS NOT NULL
                          OR ca.P3_Proceso IS NOT NULL OR ca.P3_Examen IS NOT NULL
                          OR ca.Examen_Final IS NOT NULL)) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede anular: ya tiene calificaciones cargadas. Confírmela.';
        END IF;
        UPDATE inscripcion_detalle
           SET Estado = 'RETIRADA'
         WHERE ID_Inscripcion = p_id_inscripcion AND Estado = 'CURSANDO';
        UPDATE inscripcion SET Estado = 'ANULADA' WHERE ID_Inscripcion = p_id_inscripcion;
    END IF;

    COMMIT;

    SELECT JSON_OBJECT(
        'ok',             TRUE,
        'id_inscripcion', p_id_inscripcion,
        'estado',         p_estado,
        'mensaje',        CONCAT('Inscripción N.º ', p_id_inscripcion, ' de ', v_nombre,
                                 IF(p_estado = 'CONFIRMADA', ' confirmada.', ' anulada.'))
    ) AS json_resultado;
END$$

DELIMITER ;

-- =====================================================================
-- PRUEBAS (una por una en Workbench; 1 = ID_Usuario del administrador)
-- =====================================================================
-- CALL sp_inscripcion_revision(1, 202602, NULL, NULL, 'PENDIENTE', '');
-- CALL sp_inscripcion_cambiar_estado(1, <ID_Inscripcion>, 'CONFIRMADA');
-- CALL sp_inscripcion_cambiar_estado(1, <ID_Inscripcion>, 'ANULADA');
