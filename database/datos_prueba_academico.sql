-- =====================================================================
--  datos_prueba_academico.sql
--  Completa los DATOS DE PRUEBA para que las pantallas de «Gestión
--  académica» (Listado general / Inscribir estudiantes / Cargar
--  calificaciones) muestren resultados con cualquier combinación de
--  Carrera + Año lectivo + Semestre.
--
--  Causa del problema que corrige
--  ------------------------------
--  Los filtros no apuntaban a un atributo equivocado: el filtro
--  «Semestre» consulta plan_materia.Semestre (semestre de la carrera,
--  1 a 10) y el «Año lectivo» se resuelve al período abierto (202602).
--  Pero en el período 202602 solo existían ofertas de los semestres
--  1, 8 y 10; para el 2.º, 3.º, 4.º, 5.º, 6.º, 7.º y 9.º semestre no
--  había ninguna fila en oferta_materia, por lo que los
--  procedimientos devolvían correctamente un resultado vacío.
--  Además, el estudiante 1001 figuraba en la carrera 3 pero estaba
--  inscripto en materias del plan 101 (carrera 1).
--
--  Qué hace este script (re-ejecutable: no duplica filas)
--  ------------------------------------------------------
--  1. Alinea la carrera del estudiante 1001 con sus inscripciones.
--  2. Crea la oferta (sección A) en el período abierto para TODAS las
--     materias de los planes vigentes que aún no tenían oferta.
--  3. Agrega estudiantes de prueba (ficticios) de Ingeniería en
--     Informática y los inscribe en materias de su semestre.
--  4. Inscribe a estudiantes ya existentes en más semestres de su plan
--     (incluido 4102 Ruben Delgado, PENDIENTE).
--  5. Carga notas de ejemplo para estudiantes con inscripción
--     CONFIRMADA y recalcula los estados.
--
--  Orden: ejecutar después de inscripcion_estados.sql y
--  usuarios_prueba.sql.   Uso:  mysql -u root < datos_prueba_academico.sql
-- =====================================================================
USE academico;
SET NAMES utf8mb4;

-- Período abierto sobre el que se trabaja (202602 en los datos actuales)
SELECT ID_Periodo INTO @per
  FROM periodo_academico
 WHERE Estado = 'ABIERTO'
 ORDER BY Anio DESC, Numero_Semestre DESC
 LIMIT 1;

-- ---------------------------------------------------------------------
-- 1. Coherencia estudiante ↔ carrera
--    1001 está inscripto en materias del plan 101 (Lic. en Análisis de
--    Sistemas Informáticos, carrera 1), igual que 1002.
-- ---------------------------------------------------------------------
UPDATE estudiante
   SET ID_Carrera = 1
 WHERE ID_Estudiante = 1001
   AND ID_Carrera <> 1;

-- ---------------------------------------------------------------------
-- 2. Oferta (sección A) de todas las materias de los planes vigentes
--    Profesor rotativo entre los 8 docentes cargados; cupo 30.
-- ---------------------------------------------------------------------
SELECT GREATEST(COALESCE(MAX(ID_Oferta), 0), 100000) INTO @base FROM oferta_materia;

INSERT INTO oferta_materia (ID_Oferta, ID_Plan, ID_Materia, ID_Periodo, ID_Profesor, Seccion, Cupo, Estado)
SELECT @base + ROW_NUMBER() OVER (ORDER BY pm.ID_Plan, pm.Semestre, pm.ID_Materia),
       pm.ID_Plan, pm.ID_Materia, @per,
       1 + MOD(pm.ID_Materia, 8),
       'A', 30, 'ABIERTA'
  FROM plan_materia pm
  JOIN plan_estudio pe ON pe.ID_Plan = pm.ID_Plan AND pe.Vigente = TRUE
 WHERE NOT EXISTS (SELECT 1
                     FROM oferta_materia o
                    WHERE o.ID_Plan    = pm.ID_Plan
                      AND o.ID_Materia = pm.ID_Materia
                      AND o.ID_Periodo = @per
                      AND o.Seccion    = 'A');

-- ---------------------------------------------------------------------
-- 3. Estudiantes de prueba de Ingeniería en Informática (carrera 3)
--    Datos ficticios. Año de ingreso coherente con el semestre que cursan.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO estudiante
       (ID_Estudiante, Nombre_Completo, Documento, Fecha_Nacimiento, Anio_Ingreso, ID_Carrera, Estado)
VALUES (3003, 'Gustavo Adolfo Báez',        '6568003', '2001-03-09', 2023, 3, 'ACTIVO'),
       (3004, 'Liz Marlene Cabrera',        '6568004', '2002-06-21', 2024, 3, 'ACTIVO'),
       (3005, 'Marcos Daniel Insfrán',      '6568005', '2003-01-30', 2024, 3, 'ACTIVO'),
       (3006, 'Rocío Belén Servín',         '6568006', '2004-09-12', 2025, 3, 'ACTIVO'),
       (3007, 'Alejandro José Giménez',     '6568007', '2005-02-02', 2025, 3, 'ACTIVO'),
       (3102, 'Fátima Noemí Ortigoza',      '6568102', '2007-11-27', 2026, 3, 'ACTIVO');

-- ---------------------------------------------------------------------
-- 4. Plan de matrícula de prueba: estudiante → semestre de su plan
--    (se toman las primeras «cantidad» materias de ese semestre)
-- ---------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_matricula;
CREATE TEMPORARY TABLE tmp_matricula (
    ID_Estudiante INT      NOT NULL,
    Semestre      TINYINT  NOT NULL,
    Cantidad      TINYINT  NOT NULL,
    Estado_Insc   VARCHAR(12) NOT NULL DEFAULT 'CONFIRMADA',
    PRIMARY KEY (ID_Estudiante, Semestre)
) ENGINE=InnoDB;

INSERT INTO tmp_matricula (ID_Estudiante, Semestre, Cantidad, Estado_Insc) VALUES
    -- Ingeniería en Informática (plan 301)
    (3102, 2, 4, 'CONFIRMADA'),
    (3101, 2, 4, 'CONFIRMADA'),
    (4102, 2, 2, 'PENDIENTE'),     -- Ruben Delgado: se inscribió pero aún no confirmó
    (3006, 3, 4, 'CONFIRMADA'),
    (3007, 4, 4, 'CONFIRMADA'),
    (3004, 5, 4, 'CONFIRMADA'),
    (3005, 6, 4, 'CONFIRMADA'),
    (3003, 7, 4, 'CONFIRMADA'),
    (3003, 8, 3, 'CONFIRMADA'),
    (3001, 9, 4, 'CONFIRMADA'),
    (3002, 9, 4, 'CONFIRMADA'),
    -- Otras carreras: segundo semestre de los ingresantes 2026
    (1101, 2, 1, 'CONFIRMADA'),
    (2101, 2, 1, 'PENDIENTE'),
    (4101, 2, 1, 'CONFIRMADA');

-- Cabecera de inscripción del período para quienes todavía no la tienen
INSERT INTO inscripcion (ID_Estudiante, ID_Periodo, Fecha_Inscripcion, Estado)
SELECT DISTINCT t.ID_Estudiante, @per, CURRENT_DATE, t.Estado_Insc
  FROM tmp_matricula t
 WHERE NOT EXISTS (SELECT 1 FROM inscripcion i
                    WHERE i.ID_Estudiante = t.ID_Estudiante
                      AND i.ID_Periodo    = @per);

-- Detalle: materias de la oferta del semestre indicado
INSERT IGNORE INTO inscripcion_detalle (ID_Inscripcion, ID_Oferta, Estado)
SELECT i.ID_Inscripcion, x.ID_Oferta, 'CURSANDO'
  FROM tmp_matricula t
  JOIN estudiante e   ON e.ID_Estudiante = t.ID_Estudiante
  JOIN inscripcion i  ON i.ID_Estudiante = t.ID_Estudiante AND i.ID_Periodo = @per
  JOIN (SELECT o.ID_Oferta, pe.ID_Carrera, pm.Semestre,
               ROW_NUMBER() OVER (PARTITION BY pe.ID_Carrera, pm.Semestre
                                  ORDER BY pm.ID_Materia) AS orden
          FROM oferta_materia o
          JOIN plan_materia pm ON pm.ID_Plan = o.ID_Plan AND pm.ID_Materia = o.ID_Materia
          JOIN plan_estudio pe ON pe.ID_Plan = o.ID_Plan
         WHERE o.ID_Periodo = @per AND o.Seccion = 'A' AND o.Estado <> 'CANCELADA') x
    ON x.ID_Carrera = e.ID_Carrera
   AND x.Semestre   = t.Semestre
   AND x.orden     <= t.Cantidad;

DROP TEMPORARY TABLE IF EXISTS tmp_matricula;

-- ---------------------------------------------------------------------
-- 5. Notas de ejemplo (solo inscripciones CONFIRMADA y sin notas cargadas)
--    Sin proceso configurado: 1.er parcial sobre 10, 2.º y 3.º sobre 30.
--    Se reparten cinco situaciones para probar la pantalla de notas:
--    sin notas · solo 1.er parcial · 1.º y 2.º · tres parciales
--    (habilita final) · tres parciales + final · tres parciales bajos.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO calificacion
       (ID_Inscripcion, ID_Oferta, P1_Examen, P2_Examen, P3_Examen, Examen_Final)
SELECT g.ID_Inscripcion, g.ID_Oferta,
       CASE WHEN g.k >= 1 THEN CASE WHEN g.k = 5 THEN 5 ELSE 7 + MOD(g.x, 4) END END,
       CASE WHEN g.k >= 2 THEN CASE WHEN g.k = 5 THEN 14 ELSE 26 + MOD(g.x, 5) END END,
       CASE WHEN g.k >= 3 THEN CASE WHEN g.k = 5 THEN 15 ELSE 25 + MOD(g.x, 6) END END,
       CASE WHEN g.k = 4 THEN 15 + MOD(g.x, 15) END
  FROM (SELECT d.ID_Inscripcion, d.ID_Oferta,
               d.ID_Inscripcion * 7 + d.ID_Oferta               AS x,
               MOD(d.ID_Inscripcion * 7 + d.ID_Oferta, 6)       AS k
          FROM inscripcion_detalle d
          JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
         WHERE i.Estado = 'CONFIRMADA'
           AND i.ID_Periodo = @per
           AND d.Estado = 'CURSANDO') g
 WHERE g.k >= 1;

CALL sp_calificacion_recalcular(NULL);

-- ---------------------------------------------------------------------
-- Verificación rápida (oferta e inscriptos por semestre de Ingeniería)
-- ---------------------------------------------------------------------
SELECT pm.Semestre,
       COUNT(DISTINCT o.ID_Oferta) AS materias_ofertadas,
       COUNT(d.ID_Inscripcion)     AS inscripciones
  FROM oferta_materia o
  JOIN plan_materia pm ON pm.ID_Plan = o.ID_Plan AND pm.ID_Materia = o.ID_Materia
  LEFT JOIN inscripcion_detalle d ON d.ID_Oferta = o.ID_Oferta
 WHERE o.ID_Plan = 301 AND o.ID_Periodo = @per
 GROUP BY pm.Semestre
 ORDER BY pm.Semestre;
