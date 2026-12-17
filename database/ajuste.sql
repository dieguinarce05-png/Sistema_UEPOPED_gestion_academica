-- =====================================================================
--  ajuste.sql · AUTO_INCREMENT en estudiante.ID_Estudiante
--  Se puede ejecutar más de una vez y en cualquier momento después de
--  bk_academico.sql: si la columna ya es AUTO_INCREMENT (el dump actual ya
--  la trae así) no hace nada. Solo quita y vuelve a crear las claves
--  foráneas que realmente existen (usuario_login.sql recrea la tabla
--  Usuario sin fk_usuario_estudiante, y la versión anterior de este
--  script fallaba por eso).
-- =====================================================================
USE academico;

DROP PROCEDURE IF EXISTS sp_tmp_ajuste_estudiante;
DELIMITER $$
CREATE PROCEDURE sp_tmp_ajuste_estudiante()
BEGIN
    DECLARE v_fk_insc INT DEFAULT 0;
    DECLARE v_fk_usu  INT DEFAULT 0;

    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'estudiante'
                      AND COLUMN_NAME = 'ID_Estudiante' AND EXTRA LIKE '%auto_increment%') THEN

        SELECT COUNT(*) INTO v_fk_insc FROM information_schema.TABLE_CONSTRAINTS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'inscripcion'
           AND CONSTRAINT_NAME = 'fk_inscripcion_estudiante';
        SELECT COUNT(*) INTO v_fk_usu FROM information_schema.TABLE_CONSTRAINTS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuario'
           AND CONSTRAINT_NAME = 'fk_usuario_estudiante';

        -- 1. Quitar temporalmente las claves foráneas que bloquean el cambio
        IF v_fk_insc > 0 THEN
            ALTER TABLE inscripcion DROP FOREIGN KEY fk_inscripcion_estudiante;
        END IF;
        IF v_fk_usu > 0 THEN
            ALTER TABLE usuario DROP FOREIGN KEY fk_usuario_estudiante;
        END IF;

        -- 2. AUTO_INCREMENT en la tabla estudiante
        ALTER TABLE estudiante MODIFY COLUMN ID_Estudiante INT NOT NULL AUTO_INCREMENT;

        -- 3. Volver a crear las mismas claves con sus reglas originales
        IF v_fk_insc > 0 THEN
            ALTER TABLE inscripcion
              ADD CONSTRAINT fk_inscripcion_estudiante
              FOREIGN KEY (ID_Estudiante) REFERENCES estudiante (ID_Estudiante)
              ON UPDATE CASCADE ON DELETE RESTRICT;
        END IF;
        IF v_fk_usu > 0 THEN
            ALTER TABLE usuario
              ADD CONSTRAINT fk_usuario_estudiante
              FOREIGN KEY (ID_Estudiante) REFERENCES estudiante (ID_Estudiante)
              ON UPDATE CASCADE ON DELETE SET NULL;
        END IF;
    END IF;
END$$
DELIMITER ;

CALL sp_tmp_ajuste_estudiante();
DROP PROCEDURE sp_tmp_ajuste_estudiante;

-- Comprobación: Extra debe decir auto_increment
SHOW COLUMNS FROM estudiante LIKE 'ID_Estudiante';
