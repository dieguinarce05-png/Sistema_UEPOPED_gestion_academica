-- =====================================================================
--  VERIFICACIÓN DEL FLUJO  (Grupo 2 · Inscripción y calificaciones)
--  Consultas de la consigna 4.2 + seguimiento de un estudiante de prueba.
--  Solo lectura: no modifica datos. Ejecutar una por una en Workbench.
-- =====================================================================
USE academico;

-- Período abierto con el que se trabaja (202602 en los datos actuales)
SET @per = (SELECT ID_Periodo FROM periodo_academico
             WHERE Estado = 'ABIERTO' ORDER BY Anio DESC, Numero_Semestre DESC LIMIT 1);
-- Documento del estudiante de prueba (cambiarlo por el del alumno ficticio)
SET @doc = _utf8mb4'9990001' COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Consigna 4.2 · 1) Inscripciones por estado en el período
-- ---------------------------------------------------------------------
SELECT Estado, COUNT(*) FROM inscripcion WHERE ID_Periodo = @per GROUP BY Estado;

-- Consigna 4.2 · 2) Materias calificadas: Nota_Final y Estado deben estar completos
SELECT d.ID_Inscripcion, d.ID_Oferta, d.Nota_Final, d.Estado
  FROM inscripcion_detalle d WHERE d.Estado IN ('APROBADA','REPROBADA');

-- Consigna 4.2 · 3) Inconsistencias: tiene calificación pero sigue CURSANDO
--                   (criterio de aceptación: NO debe devolver filas)
SELECT c.ID_Inscripcion, c.ID_Oferta FROM calificacion c
  JOIN inscripcion_detalle d USING (ID_Inscripcion, ID_Oferta)
 WHERE c.Examen_Final IS NOT NULL AND d.Estado = 'CURSANDO';

-- ---------------------------------------------------------------------
-- Seguimiento del estudiante de prueba
-- ---------------------------------------------------------------------
-- a) Cabecera: debe pasar de PENDIENTE a CONFIRMADA (o ANULADA)
SELECT i.ID_Inscripcion, e.Nombre_Completo, i.ID_Periodo, i.Fecha_Inscripcion, i.Estado
  FROM inscripcion i JOIN estudiante e ON e.ID_Estudiante = i.ID_Estudiante
 WHERE e.Documento = @doc;

-- b) Materias con notas parciales, nota final y estado (APROBADA / REPROBADA)
SELECT m.Nombre_Materia, d.Estado,
       c.P1_Proceso, c.P1_Examen, c.P2_Proceso, c.P2_Examen,
       c.P3_Proceso, c.P3_Examen, c.Examen_Final, d.Nota_Final
  FROM estudiante e
  JOIN inscripcion i         ON i.ID_Estudiante = e.ID_Estudiante
  JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
  JOIN oferta_materia o      ON o.ID_Oferta = d.ID_Oferta
  JOIN materia m             ON m.ID_Materia = o.ID_Materia
  LEFT JOIN calificacion c   ON c.ID_Inscripcion = d.ID_Inscripcion AND c.ID_Oferta = d.ID_Oferta
 WHERE e.Documento = @doc
 ORDER BY i.ID_Periodo, m.Nombre_Materia;

-- c) Lo que verá el administrador en «Confirmar inscripciones» (1 = ID_Usuario de admin)
CALL sp_inscripcion_revision(1, @per, NULL, NULL, NULL, @doc);

-- d) Datos que usan los otros grupos (Grupo 6). Requieren el Paso 9
--    (ajustes_programacion2.sql). Reemplazar 4103 por el ID del estudiante.
-- CALL sp_constancia_estudios(4103, 202602);          -- exige inscripción CONFIRMADA
-- CALL sp_certificado_estudios_detalle(4103);         -- materias APROBADAS con Nota_Final
