-- =====================================================================
-- Filtros de la pantalla «Inscripción por materias»
--   1) sp_periodo_listar_detalle        -> años y semestres lectivos
--   2) sp_estudiante_buscar_filtrado    -> buscador por nombre/CI + carrera
-- NO modifica ni elimina sp_estudiante_buscar_incremental ni
-- sp_periodo_listar_abiertos (los siguen usando otras pantallas).
-- Ejecutar en MySQL Workbench sobre la base «academico».
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- 1) Períodos con año y semestre separados (para el combo Año lectivo)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_periodo_listar_detalle;

DELIMITER $$

CREATE PROCEDURE sp_periodo_listar_detalle()
BEGIN
    SELECT ID_Periodo,
           Anio,
           Numero_Semestre,
           Estado,
           CONCAT(Anio, ' - ', Numero_Semestre, '° Semestre') AS Descripcion
      FROM periodo_academico
     ORDER BY Anio DESC, Numero_Semestre DESC;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- 2) Buscador de estudiantes con filtro opcional de carrera
--    p_termino     : nombre o documento (puede ir vacío si hay carrera)
--    p_id_carrera  : NULL = todas las carreras
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_estudiante_buscar_filtrado;

DELIMITER $$

CREATE PROCEDURE sp_estudiante_buscar_filtrado(
    IN p_termino VARCHAR(100)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci,
    IN p_id_carrera INT
)
BEGIN

    DECLARE v_termino VARCHAR(100)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    DECLARE v_filtro VARCHAR(110)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    SET v_termino = TRIM(IFNULL(p_termino, ''));
    SET v_filtro  = CONCAT('%', v_termino, '%');

    SELECT
        e.ID_Estudiante,
        e.Nombre_Completo,
        e.Documento,
        e.Anio_Ingreso,
        e.ID_Carrera,
        c.Nombre_Carrera,
        e.Estado
    FROM estudiante e
    LEFT JOIN carrera c ON c.ID_Carrera = e.ID_Carrera
    WHERE
        -- Sin carrera hacen falta al menos 2 caracteres (evita listar a todos)
        (p_id_carrera IS NOT NULL OR CHAR_LENGTH(v_termino) >= 2)
        AND (p_id_carrera IS NULL OR e.ID_Carrera = p_id_carrera)
        AND (
            v_termino = ''
            OR e.Nombre_Completo COLLATE utf8mb4_unicode_ci
               LIKE v_filtro COLLATE utf8mb4_unicode_ci
            OR e.Documento COLLATE utf8mb4_unicode_ci
               LIKE v_filtro COLLATE utf8mb4_unicode_ci
        )
    ORDER BY e.Nombre_Completo ASC
    LIMIT 15;

END$$

DELIMITER ;

-- Pruebas:
-- CALL sp_periodo_listar_detalle();
-- CALL sp_estudiante_buscar_filtrado('ruben', NULL);
-- CALL sp_estudiante_buscar_filtrado('', 3);       -- todos los de Ingeniería
-- CALL sp_estudiante_buscar_filtrado('mar', 1);    -- «mar» solo en carrera 1
