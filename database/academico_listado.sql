-- =====================================================================
--  PANTALLA ACADÉMICA UNIFICADA  (Grupo 2, antes Grupo 4)  ·  Listado general + combos
--  Ejecutar DESPUÉS de bk_academico.sql, usuario_login.sql y calificaciones.sql.
--  Se puede ejecutar más de una vez.
--
--  Alcance por rol (todo se decide aquí, en la base, no en el navegador):
--    ADMINISTRADOR : ve todo.
--    DOCENTE       : sus materias si la cuenta tiene ID_Profesor; si no (cuenta general), todas.
--    ESTUDIANTE    : sus inscripciones si la cuenta tiene ID_Estudiante; si no (cuenta general), todas.
--    Cualquier otro rol o usuario inactivo: no ve nada.
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

DELIMITER $$

DROP FUNCTION IF EXISTS fn_ve_oferta$$
CREATE FUNCTION fn_ve_oferta(p_id_usuario INT, p_id_oferta INT) RETURNS TINYINT
    READS SQL DATA
BEGIN
    RETURN EXISTS (
        SELECT 1
          FROM usuario u
          JOIN oferta_materia o ON o.ID_Oferta = p_id_oferta
         WHERE u.ID_Usuario = p_id_usuario
           AND u.Estado = 'ACTIVO'
           AND (   u.Rol = 'ADMINISTRADOR'
                OR (u.Rol = 'DOCENTE'
                    AND (u.ID_Profesor IS NULL OR u.ID_Profesor = o.ID_Profesor))
                OR (u.Rol = 'ESTUDIANTE'
                    AND (u.ID_Estudiante IS NULL
                         OR EXISTS (SELECT 1
                                      FROM inscripcion_detalle d
                                      JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
                                     WHERE d.ID_Oferta = o.ID_Oferta
                                       AND i.ID_Estudiante = u.ID_Estudiante)))));
END$$

DROP FUNCTION IF EXISTS fn_ve_estudiante$$
CREATE FUNCTION fn_ve_estudiante(p_id_usuario INT, p_id_estudiante INT) RETURNS TINYINT
    READS SQL DATA
BEGIN
    RETURN EXISTS (
        SELECT 1
          FROM usuario u
         WHERE u.ID_Usuario = p_id_usuario
           AND u.Estado = 'ACTIVO'
           AND (   u.Rol IN ('ADMINISTRADOR', 'DOCENTE')
                OR (u.Rol = 'ESTUDIANTE'
                    AND (u.ID_Estudiante IS NULL OR u.ID_Estudiante = p_id_estudiante))));
END$$

-- ---------------------------------------------------------------------
-- Materias (ofertas) visibles para el usuario, con filtros opcionales (NULL = todos)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_academico_ofertas$$
CREATE PROCEDURE sp_academico_ofertas(
    IN p_id_usuario INT,
    IN p_id_periodo INT,
    IN p_id_carrera INT,
    IN p_semestre   INT)
BEGIN
    SELECT v.ID_Oferta, v.ID_Periodo, v.Estado_Periodo, v.ID_Carrera, v.Carrera,
           v.Semestre_Materia, v.Materia, v.Seccion, v.Profesor,
           v.Inscriptos, v.Estado_Oferta
      FROM vw_ofertas_academicas v
     WHERE v.Estado_Oferta <> 'CANCELADA'
       AND (p_id_periodo IS NULL OR v.ID_Periodo       = p_id_periodo)
       AND (p_id_carrera IS NULL OR v.ID_Carrera       = p_id_carrera)
       AND (p_semestre   IS NULL OR v.Semestre_Materia = p_semestre)
       AND fn_ve_oferta(p_id_usuario, v.ID_Oferta) = 1
     ORDER BY v.Carrera, v.Semestre_Materia, v.Materia, v.Seccion;
END$$

-- ---------------------------------------------------------------------
-- Listado general: una fila por estudiante y materia
--   p_texto : nombre o documento del estudiante (vacío = todos)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_academico_listado$$
CREATE PROCEDURE sp_academico_listado(
    IN p_id_usuario INT,
    IN p_id_periodo INT,
    IN p_id_carrera INT,
    IN p_semestre   INT,
    IN p_id_oferta  INT,
    IN p_texto VARCHAR(100)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci)
BEGIN
    DECLARE v_filtro VARCHAR(110)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    SET v_filtro = CONCAT('%', TRIM(IFNULL(p_texto, '')), '%');

    SELECT d.ID_Inscripcion,
           e.ID_Estudiante,
           e.Nombre_Completo                              AS Estudiante,
           e.Documento,
           c.Nombre_Carrera                               AS Carrera,
           CONCAT(pa.Anio, ' - ', pa.Numero_Semestre, '° Semestre') AS Periodo,
           pm.Semestre                                    AS Semestre_Materia,
           m.Nombre_Materia                               AS Materia,
           o.Seccion,
           p.Nombre_Completo                              AS Profesor,
           i.Estado                                       AS Estado_Inscripcion,
           d.Estado                                       AS Estado_Materia,
           d.Nota_Final,
           -- Notas parciales (NULL = todavía no cargada), para que cada uno vea el detalle
           IF(ca.P1_Proceso IS NULL AND ca.P1_Examen IS NULL, NULL,
              COALESCE(ca.P1_Proceso,0) + COALESCE(ca.P1_Examen,0))   AS Parcial1,
           IF(ca.P2_Proceso IS NULL AND ca.P2_Examen IS NULL, NULL,
              COALESCE(ca.P2_Proceso,0) + COALESCE(ca.P2_Examen,0))   AS Parcial2,
           IF(ca.P3_Proceso IS NULL AND ca.P3_Examen IS NULL, NULL,
              COALESCE(ca.P3_Proceso,0) + COALESCE(ca.P3_Examen,0))   AS Parcial3,
           ca.Examen_Final
      FROM inscripcion_detalle d
      LEFT JOIN calificacion ca ON ca.ID_Inscripcion = d.ID_Inscripcion AND ca.ID_Oferta = d.ID_Oferta
      JOIN inscripcion i       ON i.ID_Inscripcion = d.ID_Inscripcion
      JOIN estudiante e        ON e.ID_Estudiante  = i.ID_Estudiante
      LEFT JOIN carrera c      ON c.ID_Carrera     = e.ID_Carrera
      JOIN oferta_materia o    ON o.ID_Oferta      = d.ID_Oferta
      JOIN periodo_academico pa ON pa.ID_Periodo   = o.ID_Periodo
      JOIN plan_materia pm     ON pm.ID_Plan = o.ID_Plan AND pm.ID_Materia = o.ID_Materia
      JOIN materia m           ON m.ID_Materia     = o.ID_Materia
      JOIN profesor p          ON p.ID_Profesor    = o.ID_Profesor
     WHERE (p_id_periodo IS NULL OR o.ID_Periodo = p_id_periodo)
       AND (p_id_carrera IS NULL OR e.ID_Carrera = p_id_carrera)
       AND (p_semestre   IS NULL OR pm.Semestre  = p_semestre)
       AND (p_id_oferta  IS NULL OR o.ID_Oferta  = p_id_oferta)
       AND (TRIM(IFNULL(p_texto, '')) = ''
            OR e.Nombre_Completo COLLATE utf8mb4_unicode_ci LIKE v_filtro COLLATE utf8mb4_unicode_ci
            OR e.Documento       COLLATE utf8mb4_unicode_ci LIKE v_filtro COLLATE utf8mb4_unicode_ci)
       AND fn_ve_oferta(p_id_usuario, o.ID_Oferta) = 1
       AND fn_ve_estudiante(p_id_usuario, e.ID_Estudiante) = 1
     ORDER BY pa.Anio DESC, pa.Numero_Semestre DESC, e.Nombre_Completo, pm.Semestre, m.Nombre_Materia;
END$$

DELIMITER ;
