# SistemaUEPOPED_Insc_y_Nota  (Grupo 2: Inscripción + Calificaciones)

Base: "Sistema Integrado (completo)" (login, menú, Carreras, Estudiantes).
Migrado del zip del profesor (SistemaUEPOPED): inscripción por materias con correlativas y cupos,
`CarreraDAO` corregido y el dump `bk_academico.sql`.
Nuevo: calificaciones, confirmación de inscripciones, plan de estudio (consulta) y una pantalla académica
unificada en `/academico`.

## Puesta en marcha (MySQL 8, Tomcat 10.1, JDK 17 o superior)
1. En MySQL Workbench ejecutar, en este orden (carpeta `database/`). Todos estos archivos juntos
   forman la base `academico` completa:
   1. `bk_academico.sql`            crea y carga la base `academico` (no volver a correrlo después de los demás)
   2. `usuario_login.sql`           reemplaza la tabla Usuario del dump por la del login
   3. `calificaciones.sql`          Nota_Final 0-100, tablas, reglas y SP de notas, incluido el de calificar por
                                    estudiante (se puede repetir; recalcula lo cargado)
   4. `sp_inscripcion_filtros.sql`  períodos y buscador de estudiantes con filtro de carrera
   5. `academico_listado.sql`       listado general (con notas parciales), combo de materias y alcance por rol
   6. `inscripcion_estados.sql`     **nuevo**: la inscripción queda PENDIENTE y el administrador la confirma o
                                    anula (reemplaza a `inscripcion_confirmada.sql`, que se eliminó)
   6b. `plan_estudio.sql`           **nuevo**: pestaña «Plan de estudio» (malla del plan vigente y avance del
                                    estudiante). Solo lee; no crea tablas. Se puede repetir.
   7. `usuarios_prueba.sql`         claves de prueba: admin123 / docente123 / estudiante123
   8. `datos_prueba_academico.sql`  (opcional) oferta de todos los semestres e inscriptos y notas de ejemplo.
                                    Inserta directo, sin pasar por las reglas: no usarlo para la demostración.
   9. `ajuste.sql`                  (opcional) AUTO_INCREMENT en estudiante. El dump actual ya lo trae; el script
                                    ahora se puede ejecutar siempre sin error.
   10. `ajustes_programacion2.sql`  Paso 9 del profesor (Grupos 1, 4 y 6). No está en esta carpeta: usar la copia
                                    del proyecto. Probado junto con este módulo: no hay nombres repetidos.
   - Si vuelves a ejecutar `bk_academico.sql` hay que repetir todos los pasos siguientes.
   - **Si la base ya estaba cargada**, para actualizarla basta con ejecutar los pasos 3, 5, 6 y 6b
     (el paso 3 agrega `sp_calificacion_estudiante_json`, que usa «Calificar por estudiante»).
   - `verificacion_flujo.sql` tiene las consultas de verificación de la consigna 4.2 (solo lectura).
   - `reiniciar_inscripciones.sql` deja la base sin ninguna inscripción ni calificación (todas las carreras y
     períodos) para probar el flujo desde cero: todos los estudiantes quedan habilitados solo para las materias
     sin correlativas. No toca estudiantes, ofertas ni planes. **Hacer un respaldo antes**: no se puede deshacer.
2. Variables de entorno antes de abrir NetBeans: `ACADEMICO_DB_URL`
   (ej. `jdbc:mysql://localhost:3306/academico?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true`),
   `ACADEMICO_DB_USER`, `ACADEMICO_DB_PASSWORD`.
3. NetBeans: Clean and Build y Run en Tomcat 10.1. Menú **Académico** → `/academico`.

## Flujo completo (consigna 4.1)
1. **Inscribir** (ADMINISTRADOR): período ABIERTO; solo se pueden tildar materias con correlativas aprobadas
   y cupo. La inscripción queda **PENDIENTE**.
2. **Confirmar inscripciones** (ADMINISTRADOR): lista las inscripciones pendientes con sus materias y, por
   cada materia, sus correlativas con la nota final con que se aprobaron (o «NO aprobada»). El
   administrador decide **Confirmar** o **Anular**. La pestaña muestra cuántas pendientes hay.
3. **Cargar calificaciones** (DOCENTE / ADMINISTRADOR): solo aparecen los estudiantes CONFIRMADOS.
4. Al guardar, `sp_calificacion_recalcular` actualiza `Nota_Final` y el estado (APROBADA / REPROBADA).
   Una materia APROBADA habilita sus correlativas, que al inscribirse vuelven a quedar PENDIENTES.
5. **Listado general**: cada uno ve inscripciones, estado, nota final y el detalle P1 · P2 · P3 · EF.

## Plan de estudio (pestaña de `/academico`, solo consulta)
- Con un estudiante elegido (o la cuenta del estudiante), la malla muestra **solo hasta su semestre actual**,
  resaltado con fondo naranja y la etiqueta «ACTUAL». «Ver el plan completo» muestra todos los semestres.
  Semestre actual: el mayor semestre con materias en curso (CURSANDO o inscripción PENDIENTE); si no tiene
  materias en curso, el mayor semestre cursado (o el siguiente, si ya aprobó todas las de ese semestre); si no
  cursó nada, el 1.º. Lo calcula `academico.js` con los datos de `sp_plan_avance_estudiante`.
- **ADMINISTRADOR y DOCENTE**: eligen una carrera y ven la malla del plan vigente por semestre, con créditos,
  tipo (obligatoria/optativa) y correlativas. Con el buscador eligen un estudiante y ven su avance.
- **ESTUDIANTE**: ve directamente su plan con su situación en cada materia; no puede ver otra carrera ni
  a otros estudiantes (la base lo controla en `sp_plan_malla` y `sp_plan_avance_estudiante`).
- Situación de cada materia: APROBADO (con nota y período), CURSANDO, INSCRIPCIÓN PENDIENTE, REPROBADO,
  HABILITADO (correlativas aprobadas) o NO HABILITADO. Mismo criterio de correlativas que la inscripción.
- El resumen muestra materias y créditos aprobados, % de avance (materias aprobadas / materias del plan)
  y promedio de las materias aprobadas.
- El mantenimiento del plan (alta, cambios, correlativas) no forma parte de esta etapa.

Reglas de los estados (en `inscripcion_estados.sql`):
- Solo se confirman o anulan inscripciones PENDIENTES, con el período ABIERTO.
- **Anular** pasa las materias a RETIRADA y libera los cupos. No se puede anular si ya hay notas cargadas.
- Si se agregan materias a una inscripción CONFIRMADA, vuelve a PENDIENTE para que el administrador revise
  las nuevas. Mientras esté PENDIENTE no se puede calificar y la constancia del Grupo 6 no la toma.
- Inscribir de nuevo a un estudiante con la inscripción ANULADA la vuelve a abrir (queda PENDIENTE).
- `fn_materia_aprobada` ya no cuenta materias de inscripciones ANULADAS.

## Pantalla `/academico`
Un solo filtro general (carrera, año lectivo y semestre de la carrera) y un **selector de modo** arriba,
para que quien entra sepa qué va a hacer. Cada modo agrega sus propios filtros.
El **período no se elige**: la pantalla usa el período abierto del año lectivo elegido (si el año no tiene
uno abierto, el último de ese año). Se muestra en el resumen del listado y en la cabecera de cada modo.

| Modo | Administrador | Docente | Estudiante | Qué muestra |
|---|:-:|:-:|:-:|---|
| Listado general | sí | sí | sí | inscriptos con materia, estado, nota final y parciales; filtros por materia, estudiante, estado de la inscripción y estado en la materia; 10 registros por página (Primero · Anterior · Siguiente · Último) |
| Inscribir estudiantes | sí | no | no | materias habilitadas del estudiante (correlativas, cupos); queda PENDIENTE. Si falta aprobar una correlativa, «Situación» dice «Correlativa pendiente» (cuál es se ve en «Correlativas») |
| Confirmar inscripciones | sí | no | no | pendientes / confirmadas / anuladas, con correlativas y notas; confirmar o anular |
| Cargar calificaciones | sí | sí | no | **por materia**: grilla de los estudiantes CONFIRMADOS de la materia; **por estudiante** (buscador «Estudiante»): una fila por cada materia CONFIRMADA del estudiante en el período |

El rol SECRETARIA existe en la tabla Usuario pero no tiene modos en esta pantalla: inscribe el administrador.

Las rutas `/inscripciones` y `/calificaciones` ya no tienen pantalla propia: redirigen a `/academico`
(sus endpoints JSON siguen existiendo y validan rol y token CSRF en el servidor).
Todos los servlets del módulo aplican la regla común: SQLSTATE 45000 → se muestra el mensaje del procedimiento.

## Quién ve qué (lo decide la base de datos)
- ADMINISTRADOR: todo.
- DOCENTE: sus materias si el usuario tiene `ID_Profesor`; **cuenta general** (sin vínculo): todas.
- ESTUDIANTE: sus inscripciones si el usuario tiene `ID_Estudiante`; **cuenta general**: todas.
- Por ahora `agomez` y `mpereira` son cuentas generales. Cuando existan cuentas individuales basta
  con completar `ID_Profesor` / `ID_Estudiante` en la tabla Usuario y cada una verá solo lo suyo.
  Hasta entonces no se cumplen los criterios «el docente solo califica lo suyo» y «el estudiante no ve a
  otros» (cambio previsto antes del 15/12).

### Calificar por estudiante
- En «Cargar calificaciones», el campo «Estudiante» busca por nombre o documento. Al elegirlo se listan todas
  sus materias confirmadas del período (el combo de materias pasa a «Todas sus materias» y sirve de filtro).
- Cada materia conserva su propio proceso: la casilla «Proceso» de un parcial aparece solo si esa materia lo usa.
  El proceso se configura desde la grilla por materia.
- «Guardar notas» envía solo las materias modificadas, una por una, a `sp_calificacion_guardar_json` (mismas
  validaciones que por materia). Si una falla, las anteriores quedan guardadas y el mensaje indica cuál falló.
- Un DOCENTE con `ID_Profesor` ve solo sus materias del estudiante (`fn_puede_calificar`).
- «Quitar estudiante» vuelve a calificar por materia.

## Reglas de calificación
- 1.er parcial 10 · 2.º parcial 30 · 3.er parcial 30 · examen final 30 = 100. Aprueba con 70
  (`fn_puntaje_aprobacion()`).
- Proceso opcional por parcial (P1, P2, P3): el docente reserva N puntos de proceso y el examen del
  parcial vale (máximo − N). Se configura por materia y sección.
- **Examen final:** solo se habilita con 60 puntos o más entre los tres parciales (máximo 70)
  (`fn_puntaje_habilita_final()`). Con menos de 60 el alumno queda REPROBADO sin rendir el final.
- Solo se califican inscripciones CONFIRMADAS y con el período ABIERTO.
- Con la evaluación completa se guarda `Nota_Final` y el estado pasa a APROBADA/REPROBADA;
  `fn_materia_aprobada` lee ese estado, por lo que habilita las correlativas siguientes.

## Demostración con un alumno ficticio
0. (Opcional) Respaldo de la base y `database/reiniciar_inscripciones.sql` para empezar sin inscripciones.
1. **Estudiantes** → crear un alumno nuevo de Ingeniería en Informática, ingreso 2026.
2. `admin` → Académico → **Inscribir**: buscarlo, «Ver materias». Las de 2.º semestre aparecen bloqueadas por
   correlativas. Tildar dos del 1.er semestre (ej. Matemática I y Sistemas Lógicos) → queda PENDIENTE.
3. **Confirmar inscripciones**: aparece con el contador; «Confirmar».
4. **Cargar calificaciones** (como `admin` o `agomez`): en Matemática I cargar P1+P2+P3 ≥ 60 y el final
   (ej. 9 · 27 · 26 · 25 = 87) → APROBADO; en Sistemas Lógicos menos de 60 → REPROBADO.
5. **Inscribir** de nuevo: la correlativa de la aprobada (ej. Vectores y Geometría Analítica) ya aparece
   habilitada; inscribirla → vuelve a PENDIENTE y en «Confirmar inscripciones» se ve
   «Matemática I — aprobada con 87,00». Confirmar.
6. `mpereira` → **Listado general**: estado final y notas parciales.
7. Workbench → `verificacion_flujo.sql` (poner el documento del alumno en `@doc`): la consulta 3 no
   devuelve filas.

## Estados en masculino
En pantalla se muestran CONFIRMADO, APROBADO, REPROBADO, ANULADO, RETIRADO, CURSANDO y PENDIENTE.
Es solo presentación (`academico.js`): la base conserva sus valores (CONFIRMADA, APROBADA...) para no
afectar a los demás módulos.

## Archivos
- Nuevos: `AcademicoServlet`, `AcademicoDAO`, `CalificacionServlet`, `CalificacionDAO`,
  `views/academico/inicio.jsp`, `js/academico.js`, `css/academico.css`,
  `database/calificaciones.sql`, `academico_listado.sql`, `inscripcion_estados.sql`, `usuarios_prueba.sql`,
  `datos_prueba_academico.sql`, `verificacion_flujo.sql`.
- Migrados del profesor: `InscripcionServlet`, `InscripcionDAO`, `CarreraDAO`, `Periodo`,
  `InscripcionListado`, `bk_academico.sql`, `sp_inscripcion_filtros.sql`.
- Modificados: `PaginaServlet` (se quitó `/academico`), `InscripcionServlet` (solo administrador
  inscribe, confirma y anula; las pantallas redirigen), `usuario_login.sql` (DROP TABLE Usuario previo),
  `ajuste.sql` (ahora se puede repetir sin error).
- `inscripcion_estados.sql` reemplaza dos rutinas del dump compartido (`sp_inscripcion_registrar_json` y
  `fn_materia_aprobada`); avisar al Grupo 5 para el script consolidado.

## Cambios de la revisión del 25/11/2026
- Inscripción PENDIENTE → CONFIRMADA / ANULADA desde la pantalla (modo «Confirmar inscripciones»), con
  correlativas y nota final de cada una para decidir. `sp_inscripcion_revision`, `sp_inscripcion_cambiar_estado`.
- El cupo ya no cuenta materias RETIRADAS. Una misma materia no se inscribe dos veces en el período
  (aunque sea otra sección).
- `AcademicoServlet` muestra los mensajes SQLSTATE 45000 (regla común de errores).
- Listado general con notas parciales (P1 · P2 · P3 · EF).
- Renombrado a Grupo 2 en comentarios y documentación.

## Cambios de la revisión final (08/12/2026)
- Listado general: paginación de 10 registros, filtros por estado de la inscripción y estado en la materia, y si
  la consulta falla la tabla muestra el error (antes quedaban las filas de la consulta anterior).
- Inscribir: «Correlativa pendiente» en la columna «Situación».
- Cargar calificaciones: calificar por estudiante en todas sus materias (`sp_calificacion_estudiante_json`,
  `CalificacionServlet` acción `estudiante`, `CalificacionDAO.obtenerEstudianteJson`).
- Plan de estudio: semestres hasta el actual, con el semestre actual resaltado en naranja.
- Nuevo `database/reiniciar_inscripciones.sql` para las pruebas de flujo.

## Pendiente (a coordinar)
- Cuentas individuales (vincular `ID_Profesor` / `ID_Estudiante`) antes del 15/12.
- Reportes y exportaciones (PDF/Excel/correo): no incluidos (Grupo 6).
- Login (Grupo 5): registro público con elección de rol, claves en texto plano y SQL directo en `UsuarioDAO`.
