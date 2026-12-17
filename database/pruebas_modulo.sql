-- =====================================================================
--  PRUEBAS REPRODUCIBLES DEL MÓDULO  (Grupo 2 · Inscripción y Calificaciones)
--  Sistema UEP–OPED · Base de Datos III · Revisión 3
--
--  Base de ENSAYO (modifica datos): instalar con los scripts del LEEME (pasos 1 a 8,
--  incluido datos_prueba_academico.sql) y ejecutar antes reiniciar_inscripciones.sql.
--  Ejecutar en MySQL Workbench una sentencia por vez (Ctrl+Enter). Las marcadas con
--  «ERROR esperado» deben devolver a propósito el mensaje indicado (SQLSTATE 45000 o
--  un error de restricción de MySQL).
--
--  Datos ficticios: estudiantes 3101 (Natalia Acosta) y 3102 (Fátima Noemí Ortigoza),
--  Ingeniería en Informática, período 202602 (ABIERTO). Ofertas del 1.er y 2.º semestre:
--  100004 Matemática I · 100008 Sistemas Lógicos · 100006 Algoritmos y Programación ·
--  100005 Bases de la Informática · 100007 Competencias Comunicativas ·
--  100013 Vectores y Geometría Analítica (correlativa: Matemática I) ·
--  100009 Álgebra Lineal (correlativas: Algoritmos y Programación y Matemática I).
--  Usuarios: 1 admin (ADMINISTRADOR) · 2 mpereira (ESTUDIANTE) · 3 agomez (DOCENTE).
-- =====================================================================
USE academico;

-- CP-BD-01 | RN-03 | Inscribir una materia con la correlativa sin aprobar | ERROR esperado
CALL sp_inscripcion_registrar_json('{"id_estudiante":3101,"id_periodo":202602,"ofertas":[100013]}');

-- CP-BD-02 | RN-02, RN-06 | Inscribir tres materias del 1.er semestre: queda PENDIENTE
CALL sp_inscripcion_registrar_json('{"id_estudiante":3101,"id_periodo":202602,"ofertas":[100004,100008,100006]}');

-- CP-BD-03 | RN-01 | Estado de la cabecera recién creada (su número se guarda en @insc)
SET @insc = (SELECT ID_Inscripcion FROM inscripcion WHERE ID_Estudiante = 3101 AND ID_Periodo = 202602);
SELECT ID_Inscripcion, ID_Estudiante, ID_Periodo, Estado FROM inscripcion WHERE ID_Inscripcion = @insc;

-- CP-BD-04 | RN-05 | Volver a inscribir la misma materia en el período | ERROR esperado
CALL sp_inscripcion_registrar_json('{"id_estudiante":3101,"id_periodo":202602,"ofertas":[100004]}');

-- CP-BD-05 | RN-01 | Segunda cabecera para el mismo estudiante y período (INSERT directo) | ERROR esperado
INSERT INTO inscripcion (ID_Estudiante, ID_Periodo, Fecha_Inscripcion, Estado) VALUES (3101, 202602, CURDATE(), 'PENDIENTE');

-- CP-BD-06 | RN-04 | Preparar cupo lleno: Algoritmos y Programación con cupo 1 (ya ocupado por 3101)
UPDATE oferta_materia SET Cupo = 1 WHERE ID_Oferta = 100006;

-- CP-BD-07 | RN-04 | Otro estudiante en la oferta sin cupo | ERROR esperado
CALL sp_inscripcion_registrar_json('{"id_estudiante":3102,"id_periodo":202602,"ofertas":[100006]}');

-- CP-BD-08 | RN-04 | Restaurar el cupo original
UPDATE oferta_materia SET Cupo = 30 WHERE ID_Oferta = 100006;

-- CP-BD-09 | Transacción | Solicitud con una materia válida y otra bloqueada: no se guarda nada | ERROR esperado
CALL sp_inscripcion_registrar_json('{"id_estudiante":3102,"id_periodo":202602,"ofertas":[100007,100009]}');

-- CP-BD-10 | Transacción | Comprobar el ROLLBACK: 3102 no tiene inscripción
SELECT COUNT(*) AS Inscripciones_3102 FROM inscripcion WHERE ID_Estudiante = 3102;

-- CP-BD-11 | RN-08 | Calificar una inscripción PENDIENTE | ERROR esperado
CALL sp_calificacion_guardar_json(1, CONCAT('{"id_oferta":100004,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":9,"p2_proceso":null,"p2_examen":27,"p3_proceso":null,"p3_examen":26,"examen_final":null}]}'));

-- CP-BD-12 | RN-06 | Revisar inscripciones con un rol que no es ADMINISTRADOR | ERROR esperado
CALL sp_inscripcion_revision(3, 202602, NULL, NULL, 'PENDIENTE', '');

-- CP-BD-13 | RN-06 | Estado de destino inválido | ERROR esperado
CALL sp_inscripcion_cambiar_estado(1, @insc, 'APROBADA');

-- CP-BD-14 | RN-06 | Confirmar la inscripción PENDIENTE
CALL sp_inscripcion_cambiar_estado(1, @insc, 'CONFIRMADA');

-- CP-BD-15 | RN-06 | Confirmar dos veces | ERROR esperado
CALL sp_inscripcion_cambiar_estado(1, @insc, 'CONFIRMADA');

-- CP-BD-16 | RN-09 | Nota mayor al máximo del 1.er parcial | ERROR esperado
CALL sp_calificacion_guardar_json(1, CONCAT('{"id_oferta":100004,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":11,"p2_proceso":null,"p2_examen":27,"p3_proceso":null,"p3_examen":26,"examen_final":null}]}'));

-- CP-BD-17 | RN-10 | Examen final con menos de 60 puntos en los parciales | ERROR esperado
CALL sp_calificacion_guardar_json(1, CONCAT('{"id_oferta":100008,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":5,"p2_proceso":null,"p2_examen":20,"p3_proceso":null,"p3_examen":20,"examen_final":10}]}'));

-- CP-BD-18 | RN-11 | Matemática I: 9 + 27 + 26 y final 25
CALL sp_calificacion_guardar_json(1, CONCAT('{"id_oferta":100004,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":9,"p2_proceso":null,"p2_examen":27,"p3_proceso":null,"p3_examen":26,"examen_final":25}]}'));

-- CP-BD-19 | RN-10, RN-11 | Sistemas Lógicos: 5 + 20 + 20, sin examen final
CALL sp_calificacion_guardar_json(1, CONCAT('{"id_oferta":100008,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":5,"p2_proceso":null,"p2_examen":20,"p3_proceso":null,"p3_examen":20,"examen_final":null}]}'));

-- CP-BD-20 | RN-11 | Nota final y estado registrados en inscripcion_detalle
SELECT ID_Oferta, Nota_Final, Estado FROM inscripcion_detalle WHERE ID_Inscripcion = @insc ORDER BY ID_Oferta;

-- CP-BD-21 | RN-09 | CHECK de la tabla: P1_Examen = 15 con INSERT directo | ERROR esperado
INSERT INTO calificacion (ID_Inscripcion, ID_Oferta, P1_Examen) VALUES (@insc, 100006, 15);

-- CP-BD-22 | Integridad referencial | Borrar una oferta con inscriptos (fk_detalle_oferta RESTRICT) | ERROR esperado
DELETE FROM oferta_materia WHERE ID_Oferta = 100004;

-- CP-BD-23 | RN-03 | Matemática I ya aprobada habilita su correlativa
SELECT fn_materia_aprobada(3101, 301, 30102) AS Matematica_I_aprobada;

-- CP-BD-24 | RN-03, RN-06 | Agregar Vectores y Geometría Analítica: la inscripción vuelve a PENDIENTE
CALL sp_inscripcion_registrar_json('{"id_estudiante":3101,"id_periodo":202602,"ofertas":[100013]}');

-- CP-BD-25 | RN-07 | Anular una inscripción que ya tiene notas | ERROR esperado
CALL sp_inscripcion_cambiar_estado(1, @insc, 'ANULADA');

-- CP-BD-26 | RN-06 | Confirmar de nuevo la inscripción con la materia agregada
CALL sp_inscripcion_cambiar_estado(1, @insc, 'CONFIRMADA');

-- CP-BD-27 | RN-07 | Inscribir a 3102 en Bases de la Informática (PENDIENTE, sin notas)
CALL sp_inscripcion_registrar_json('{"id_estudiante":3102,"id_periodo":202602,"ofertas":[100005]}');

-- CP-BD-28 | RN-07 | Anularla: la materia pasa a RETIRADA y libera el cupo
SET @insc2 = (SELECT ID_Inscripcion FROM inscripcion WHERE ID_Estudiante = 3102 AND ID_Periodo = 202602);
CALL sp_inscripcion_cambiar_estado(1, @insc2, 'ANULADA');

-- CP-BD-29 | RN-07 | Comprobación: estado de la materia e inscriptos de la oferta 100005
SELECT d.Estado AS Estado_Materia, (SELECT Inscriptos FROM vw_ofertas_academicas WHERE ID_Oferta = 100005) AS Inscriptos_100005 FROM inscripcion_detalle d WHERE d.ID_Inscripcion = @insc2;

-- CP-BD-30 | RN-12 | Cuenta general de docente (sin ID_Profesor): puede calificar cualquier oferta
SELECT fn_puede_calificar(3, 100004) AS agomez_general_100004;

-- CP-BD-31 | RN-12 | Vincular agomez al profesor 3 (Laura Martínez, Sistemas Lógicos)
UPDATE usuario SET ID_Profesor = 3 WHERE ID_Usuario = 3;

-- CP-BD-32 | RN-12 | Docente vinculado: su oferta sí, la ajena no
SELECT fn_puede_calificar(3, 100008) AS propia_100008, fn_puede_calificar(3, 100004) AS ajena_100004;

-- CP-BD-33 | RN-12 | Docente vinculado intenta calificar una oferta ajena | ERROR esperado
CALL sp_calificacion_guardar_json(3, CONCAT('{"id_oferta":100004,"notas":[{"id_inscripcion":', @insc, ',"p1_proceso":null,"p1_examen":9,"p2_proceso":null,"p2_examen":27,"p3_proceso":null,"p3_examen":26,"examen_final":25}]}'));

-- CP-BD-34 | RN-12 | Calificar por estudiante con el docente vinculado: solo su materia
CALL sp_calificacion_estudiante_json(3, 3101, 202602);

-- CP-BD-35 | RN-12 | Devolver agomez a cuenta general
UPDATE usuario SET ID_Profesor = NULL WHERE ID_Usuario = 3;

-- CP-BD-36 | Calificar por estudiante (administrador): todas sus materias confirmadas
CALL sp_calificacion_estudiante_json(1, 3101, 202602);

-- CP-BD-37 | Seguridad | Calificar por estudiante con rol ESTUDIANTE | ERROR esperado
CALL sp_calificacion_estudiante_json(2, 3101, 202602);

-- CP-BD-38 | Plan de estudio | Malla del plan vigente de Ingeniería en Informática
CALL sp_plan_malla(1, 3);

-- CP-BD-39 | Plan de estudio | Avance del estudiante 3101
CALL sp_plan_avance_estudiante(1, 3101);

-- CP-BD-40 | RN-02 | Inscribir con el período cerrado | ERROR esperado
UPDATE periodo_academico SET Estado = 'CERRADO' WHERE ID_Periodo = 202602;
CALL sp_inscripcion_registrar_json('{"id_estudiante":3102,"id_periodo":202602,"ofertas":[100007]}');
UPDATE periodo_academico SET Estado = 'ABIERTO' WHERE ID_Periodo = 202602;

-- CP-BD-41 | Consigna 4.2, consulta 3 | Calificación con final cargado y materia CURSANDO: sin filas
SELECT c.ID_Inscripcion, c.ID_Oferta FROM calificacion c JOIN inscripcion_detalle d USING (ID_Inscripcion, ID_Oferta) WHERE c.Examen_Final IS NOT NULL AND d.Estado = 'CURSANDO';
