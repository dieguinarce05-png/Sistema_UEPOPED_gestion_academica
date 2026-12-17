<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Académico | Sistema UEP–OPED</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/academico.css?v=20261208">
</head>
<body>
<%@ include file="/WEB-INF/views/common/menu.jsp" %>

<main id="modAcademico" class="aca"
      data-ctx="${pageContext.request.contextPath}"
      data-modo-inicial="${modoInicial}"
      data-periodos="<c:out value='${periodosJson}'/>"
      data-csrf-inscripcion="${csrfInscripcion}"
      data-csrf-calificacion="${csrfCalificacion}"
      data-rol="${sessionScope.usuario_rol}"
      data-plan-buscador="${planBuscador}">

    <!-- Encabezado -->
    <section class="aca-hero">
        <img src="${pageContext.request.contextPath}/img/logo.jpg"
             alt="Universidad Evangélica del Paraguay - Campus OPED" class="aca-logo">
        <div class="aca-hero-texto">
            <h1>Gestión académica</h1>
            <p>Inscripciones, confirmaciones, calificaciones y plan de estudio.</p>
        </div>
        <span class="aca-rol">
            <i class="fa-solid fa-user-shield"></i>
            <c:choose>
                <c:when test="${sessionScope.usuario_rol == 'ADMINISTRADOR'}">Administrador</c:when>
                <c:when test="${sessionScope.usuario_rol == 'DOCENTE'}">Docente</c:when>
                <c:when test="${sessionScope.usuario_rol == 'ESTUDIANTE'}">Estudiante</c:when>
                <c:otherwise>${sessionScope.usuario_rol}</c:otherwise>
            </c:choose>
        </span>
    </section>

    <c:if test="${not empty error}">
        <div class="aca-msg aca-error" style="display:block" role="alert">${error}</div>
    </c:if>

    <c:if test="${!verListado && !verInscribir && !verConfirmar && !verCalificar && !verPlan}">
        <div class="aca-msg aca-error" style="display:block" role="alert">
            Su rol no tiene acceso a este módulo.
        </div>
    </c:if>

    <c:if test="${verListado || verInscribir || verConfirmar || verCalificar || verPlan}">

    <!-- Selector de modo -->
    <nav class="aca-tabs" role="tablist" aria-label="Qué desea hacer">
        <c:if test="${verListado}">
            <button type="button" class="aca-tab" role="tab" data-modo="listado">
                <i class="fa-solid fa-list-ul"></i><span>Listado general</span></button>
        </c:if>
        <c:if test="${verInscribir}">
            <button type="button" class="aca-tab" role="tab" data-modo="inscribir">
                <i class="fa-solid fa-user-plus"></i><span>Inscribir estudiantes</span></button>
        </c:if>
        <c:if test="${verConfirmar}">
            <button type="button" class="aca-tab" role="tab" data-modo="confirmar">
                <i class="fa-solid fa-clipboard-check"></i><span>Confirmar inscripciones</span>
                <span id="badgePendientes" class="aca-badge" hidden title="Inscripciones pendientes del período"></span></button>
        </c:if>
        <c:if test="${verCalificar}">
            <button type="button" class="aca-tab" role="tab" data-modo="calificar">
                <i class="fa-solid fa-pen-to-square"></i><span>Cargar calificaciones</span></button>
        </c:if>
        <c:if test="${verPlan}">
            <button type="button" class="aca-tab" role="tab" data-modo="plan">
                <i class="fa-solid fa-sitemap"></i><span>Plan de estudio</span></button>
        </c:if>
    </nav>

    <!-- Filtros -->
    <section class="aca-filtros" aria-label="Filtros">
        <div class="aca-filtros-cab">
            <h2><i class="fa-solid fa-filter"></i> Filtros</h2>
            <p id="acaAyuda" class="aca-ayuda"></p>
            <button type="button" id="btnLimpiar" class="aca-link">Limpiar filtros</button>
        </div>

        <!-- Comunes a todos los modos (el año lectivo se llena desde academico.js; el período se elige solo según el año) -->
        <div class="aca-grid">
            <div class="aca-campo">
                <label for="cboCarrera">Carrera</label>
                <select id="cboCarrera">
                    <option value="">Todas las carreras</option>
                    <c:forEach var="ca" items="${carreras}">
                        <option value="<c:out value='${ca.id}'/>"><c:out value="${ca.nombre}"/></option>
                    </c:forEach>
                </select>
            </div>
            <div class="aca-campo" id="campoAnio">
                <label for="cboAnio">Año lectivo</label>
                <select id="cboAnio"></select>
            </div>
            <div class="aca-campo">
                <label for="cboSemestre">Semestre de la carrera</label>
                <select id="cboSemestre">
                    <option value="">Todos los semestres</option>
                    <c:forEach var="n" begin="1" end="10">
                        <option value="${n}">${n}.º semestre</option>
                    </c:forEach>
                </select>
            </div>
        </div>

        <!-- Propios de cada modo -->
        <div class="aca-grid aca-grid-modo" data-modo="listado" hidden>
            <div class="aca-campo aca-ancho">
                <label for="txtListado">Estudiante (nombre o documento)</label>
                <input type="search" id="txtListado" placeholder="Ej.: María o 4567890" autocomplete="off">
            </div>
            <div class="aca-campo aca-ancho">
                <label for="cboMateriaListado">Materia</label>
                <select id="cboMateriaListado"></select>
            </div>
            <div class="aca-campo">
                <label for="cboEstadoInscListado">Estado de la inscripción</label>
                <select id="cboEstadoInscListado">
                    <option value="">Todos</option>
                    <option value="PENDIENTE">Pendiente</option>
                    <option value="CONFIRMADA">Confirmado</option>
                    <option value="ANULADA">Anulado</option>
                </select>
            </div>
            <div class="aca-campo">
                <label for="cboEstadoMatListado">Estado en la materia</label>
                <select id="cboEstadoMatListado">
                    <option value="">Todos</option>
                    <option value="CURSANDO">Cursando</option>
                    <option value="APROBADA">Aprobado</option>
                    <option value="REPROBADA">Reprobado</option>
                    <option value="RETIRADA">Retirado</option>
                </select>
            </div>
        </div>

        <div class="aca-grid aca-grid-modo" data-modo="inscribir" hidden>
            <div class="aca-campo aca-ancho aca-buscador">
                <label for="txtEstudiante">Estudiante a inscribir</label>
                <input type="text" id="txtEstudiante" placeholder="Escriba nombre o documento (2 letras o más)" autocomplete="off">
                <input type="hidden" id="idEstudiante">
                <ul id="lstSugerencias" class="aca-sugerencias" style="display:none"></ul>
            </div>
            <div class="aca-campo aca-accion">
                <button type="button" id="btnVerMaterias" class="aca-btn aca-btn-azul" disabled>
                    <i class="fa-solid fa-magnifying-glass"></i> Ver materias</button>
            </div>
        </div>

        <div class="aca-grid aca-grid-modo" data-modo="confirmar" hidden>
            <div class="aca-campo">
                <label for="cboEstadoRevision">Estado de la inscripción</label>
                <select id="cboEstadoRevision">
                    <option value="PENDIENTE" selected>Pendientes</option>
                    <option value="CONFIRMADA">Confirmadas</option>
                    <option value="ANULADA">Anuladas</option>
                    <option value="">Todas</option>
                </select>
            </div>
            <div class="aca-campo aca-ancho">
                <label for="txtRevision">Estudiante (nombre o documento)</label>
                <input type="search" id="txtRevision" placeholder="Ej.: María o 4567890" autocomplete="off">
            </div>
            <div class="aca-campo aca-accion">
                <button type="button" id="btnBuscarRevision" class="aca-btn aca-btn-azul">
                    <i class="fa-solid fa-magnifying-glass"></i> Buscar</button>
            </div>
        </div>

        <div class="aca-grid aca-grid-modo" data-modo="calificar" hidden>
            <div class="aca-campo aca-ancho">
                <label for="cboMateriaCalificar">Materia y sección</label>
                <select id="cboMateriaCalificar"></select>
            </div>
            <div class="aca-campo aca-ancho aca-buscador">
                <label for="txtCalEstudiante">Estudiante (opcional: todas sus materias)</label>
                <input type="text" id="txtCalEstudiante" placeholder="Nombre o documento (2 letras o más)" autocomplete="off">
                <input type="hidden" id="idCalEstudiante">
                <ul id="lstCalSugerencias" class="aca-sugerencias" style="display:none"></ul>
            </div>
            <div class="aca-campo aca-accion aca-accion-doble">
                <button type="button" id="btnRecargarNotas" class="aca-btn aca-btn-azul" disabled>
                    <i class="fa-solid fa-rotate"></i> Actualizar</button>
                <button type="button" id="btnCalQuitar" class="aca-btn aca-btn-azul" disabled
                        title="Volver a calificar por materia">
                    <i class="fa-solid fa-xmark"></i> Quitar estudiante</button>
            </div>
        </div>

        <div class="aca-grid aca-grid-modo" data-modo="plan" hidden>
            <c:if test="${planBuscador}">
                <div class="aca-campo aca-ancho aca-buscador">
                    <label for="txtPlanEstudiante">Ver el avance de un estudiante (opcional)</label>
                    <input type="text" id="txtPlanEstudiante" placeholder="Nombre o documento (2 letras o más)" autocomplete="off">
                    <input type="hidden" id="idPlanEstudiante">
                    <ul id="lstPlanSugerencias" class="aca-sugerencias" style="display:none"></ul>
                </div>
                <div class="aca-campo aca-accion">
                    <button type="button" id="btnPlanQuitar" class="aca-btn aca-btn-azul" disabled>
                        <i class="fa-solid fa-xmark"></i> Ver solo el plan</button>
                </div>
            </c:if>
            <div class="aca-campo">
                <label for="cboPlanTipo">Materias</label>
                <select id="cboPlanTipo">
                    <option value="">Obligatorias y optativas</option>
                    <option value="OBLIGATORIA">Solo obligatorias</option>
                    <option value="OPTATIVA">Solo optativas</option>
                </select>
            </div>
        </div>
    </section>

    <div id="acaMensaje" class="aca-msg" role="status" aria-live="polite"></div>

    <!-- ========== LISTADO GENERAL ========== -->
    <section class="aca-panel" data-modo="listado" hidden>
        <div class="aca-resumen" id="listadoResumen"></div>
        <div class="aca-scroll">
            <table class="aca-tabla">
                <thead>
                    <tr>
                        <th>Estudiante</th><th>Carrera</th><th class="c">Sem.</th>
                        <th>Materia</th><th>Profesor</th>
                        <th>Inscripción</th><th>Estado en la materia</th><th class="c">Notas</th>
                    </tr>
                </thead>
                <tbody id="cuerpoListado"></tbody>
            </table>
        </div>
        <div class="aca-paginador" id="listadoPaginador" hidden>
            <span id="listadoRango"></span>
            <div class="aca-paginas">
                <button type="button" class="aca-btn aca-btn-chico aca-btn-pagina" id="btnPagPrimero" title="Primera página">
                    <i class="fa-solid fa-angles-left"></i> Primero</button>
                <button type="button" class="aca-btn aca-btn-chico aca-btn-pagina" id="btnPagAnterior" title="Página anterior">
                    <i class="fa-solid fa-angle-left"></i> Anterior</button>
                <span class="aca-pagina-actual" id="listadoPagina">Página 1 de 1</span>
                <button type="button" class="aca-btn aca-btn-chico aca-btn-pagina" id="btnPagSiguiente" title="Página siguiente">
                    Siguiente <i class="fa-solid fa-angle-right"></i></button>
                <button type="button" class="aca-btn aca-btn-chico aca-btn-pagina" id="btnPagUltimo" title="Última página">
                    Último <i class="fa-solid fa-angles-right"></i></button>
            </div>
        </div>
    </section>

    <!-- ========== INSCRIBIR ========== -->
    <section class="aca-panel" data-modo="inscribir" hidden>
        <div class="aca-cabecera" id="insCabecera"></div>
        <div class="aca-resumen" id="insContador"></div>
        <div class="aca-scroll">
            <table class="aca-tabla">
                <thead>
                    <tr>
                        <th class="c"></th><th class="c">Sem.</th><th>Materia</th><th class="c">Secc.</th>
                        <th>Profesor</th><th class="c">Cupos</th><th>Correlativas</th><th>Situación</th>
                    </tr>
                </thead>
                <tbody id="cuerpoOfertas"></tbody>
            </table>
        </div>
        <div class="aca-barra">
            <span id="insResumen"></span>
            <button type="button" id="btnInscribir" class="aca-btn aca-btn-naranja" disabled>
                <i class="fa-solid fa-check"></i> Inscribir seleccionadas</button>
        </div>
    </section>

    <!-- ========== CONFIRMAR / ANULAR INSCRIPCIONES ========== -->
    <section class="aca-panel" data-modo="confirmar" hidden>
        <div class="aca-resumen" id="revResumen"></div>
        <div class="aca-scroll">
            <table class="aca-tabla">
                <thead>
                    <tr>
                        <th>Estudiante</th><th>Inscripción</th>
                        <th>Materias (correlativas y nota con que se aprobaron)</th>
                        <th class="c">Estado</th><th class="c">Acciones</th>
                    </tr>
                </thead>
                <tbody id="cuerpoRevision"></tbody>
            </table>
        </div>
    </section>

    <!-- ========== CALIFICAR ========== -->
    <section class="aca-panel" data-modo="calificar" hidden>
        <div class="aca-cabecera" id="calCabecera"></div>

        <div class="aca-proceso" id="panelProceso" hidden>
            <div>
                <h3>Tareas de proceso <small>(opcional)</small></h3>
                <p>Puntos de cada parcial que se obtienen en tareas de proceso; el examen del parcial vale el resto.
                   Use 0 si el parcial no incluye proceso.</p>
            </div>
            <div class="aca-proceso-campos">
                <label>1.er parcial (máx. 10)
                    <input id="cfgP1" type="number" min="0" max="10" step="0.5" value="0"></label>
                <label>2.º parcial (máx. 30)
                    <input id="cfgP2" type="number" min="0" max="30" step="0.5" value="0"></label>
                <label>3.er parcial (máx. 30)
                    <input id="cfgP3" type="number" min="0" max="30" step="0.5" value="0"></label>
                <button type="button" id="btnConfig" class="aca-btn aca-btn-azul">Guardar proceso</button>
            </div>
        </div>

        <div class="aca-reglas" id="calReglas" hidden>
            <i class="fa-solid fa-circle-info"></i>
            1.er parcial 10 · 2.º parcial 30 · 3.er parcial 30 · Examen final 30 = 100 puntos.
            Se aprueba con 70. El examen final se habilita con 60 puntos o más entre los tres parciales (máximo 70).
        </div>

        <div class="aca-scroll">
            <table class="aca-tabla aca-notas" id="tablaNotas" hidden>
                <thead id="encabezadoNotas"></thead>
                <tbody id="cuerpoNotas"></tbody>
            </table>
        </div>

        <div class="aca-barra" id="calBarra" hidden>
            <span id="calResumen"></span>
            <button type="button" id="btnGuardar" class="aca-btn aca-btn-naranja" disabled>
                <i class="fa-solid fa-floppy-disk"></i> Guardar notas</button>
        </div>
    </section>

    <!-- ========== PLAN DE ESTUDIO (solo consulta) ========== -->
    <section class="aca-panel" data-modo="plan" hidden>
        <div class="aca-cabecera" id="planCabecera"></div>
        <div class="aca-resumen" id="planResumen"></div>
        <div class="aca-avance" id="planBarra" hidden>
            <div class="aca-avance-relleno" id="planBarraRelleno"></div>
        </div>
        <div class="aca-leyenda" id="planLeyenda" hidden>
            <span class="aca-chip apr">APROBADO</span>
            <span class="aca-chip cur">CURSANDO</span>
            <span class="aca-chip pen">INSCRIPCIÓN PENDIENTE</span>
            <span class="aca-chip rep">REPROBADO</span>
            <span class="aca-chip conf">HABILITADO</span>
            <span class="aca-chip anu">NO HABILITADO</span>
            <small>Habilitado = tiene aprobadas todas las correlativas de la materia.</small>
            <span class="aca-chip aca-chip-actual">SEMESTRE ACTUAL</span>
            <button type="button" id="btnPlanCompleto" class="aca-link">Ver el plan completo</button>
        </div>
        <div class="aca-malla" id="planMalla"></div>
    </section>

    </c:if>
</main>

<div id="acaCargando" class="aca-cargando" hidden>
    <div class="aca-spinner"></div>
    <p id="acaTextoCarga">Procesando...</p>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
<script src="${pageContext.request.contextPath}/js/academico.js?v=20261208"></script>
</body>
</html>
