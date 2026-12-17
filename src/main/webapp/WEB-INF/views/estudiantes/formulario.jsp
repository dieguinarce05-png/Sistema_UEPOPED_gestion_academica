<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Gestión de Estudiantes - UEP OPED</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
    <!-- Font Awesome (íconos) -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
</head>
<body class="cuerpo-formulario-nativo">
<%@ include file="/WEB-INF/views/common/menu.jsp" %>
<main>
    <!-- Cabecera del Módulo sin menú superior externo -->
    <div class="cabecera-modulo-azul">
        <div class="cabecera-texto">
            <h1><i class="fas fa-users"></i> Gestión de estudiantes</h1>
            <p>Registro, consulta, modificación y eliminación de estudiantes.</p>
        </div>
        <a href="${pageContext.request.contextPath}/inicio" class="boton-menu-principal"><i class="fas fa-house"></i> Menú principal</a>
    </div>

    <!-- Buscador / Consulta Superior integrado por número de Documento -->
    <div class="barra-consulta-rapida">
        <form action="${pageContext.request.contextPath}/estudiantes" method="get" style="display:inline-flex; gap:0.5rem; align-items:center; width:100%;">
            <input type="hidden" name="accion" value="formulario">
            <label for="buscarDocumento" style="font-weight:bold; color:#1a446c;"><i class="fas fa-magnifying-glass"></i> Consultar por Documento:</label>
            <input type="text" id="buscarDocumento" name="buscarDocumento" placeholder="Ingrese CI del alumno..." style="width:200px; padding:0.4rem;">
            <button type="submit" class="btn btn-azul-oscuro">Buscar</button>
        </form>
    </div>

    <!-- Mensajes de información y alertas del sistema (ej. Estudiante no encontrado o guardado con éxito) -->
    <c:if test="${not empty info}">
        <div class="aviso-azul" style="background:#e3f2fd; border-left:4px solid #2196f3; padding:0.8rem; margin:0.5rem 0; font-family: sans-serif; font-size: 0.9rem;">
            <c:out value="${info}"/>
        </div>
    </c:if>

    <!-- Formulario Principal de Datos -->
    <form action="${pageContext.request.contextPath}/estudiantes?accion=guardar" method="post">
        
        <!-- Barra de Comandos Superior -->
        <div class="barra-comandos">
            <!-- Bloque de navegación secuencial corregido hacia las acciones del Servlet -->
            <div class="grupo-navegacion" style="display: flex; align-items: center; gap: 0.5rem;">
                <a href="${pageContext.request.contextPath}/estudiantes?accion=primero" class="btn btn-azul" style="text-decoration: none;">|&lt; Primero</a>
                <a href="${pageContext.request.contextPath}/estudiantes?accion=anterior" class="btn btn-azul" style="text-decoration: none;">&lt; Anterior</a>
                
                <span style="font-weight: bold; margin: 0 0.5rem; color: #1a446c; min-width: 60px; text-align: center; font-family: sans-serif; font-size: 0.9rem;">
                    <c:out value="${not empty posicionActual ? posicionActual : 0}"/> / <c:out value="${not empty totalRegistros ? totalRegistros : 0}"/>
                </span>
                
                <a href="${pageContext.request.contextPath}/estudiantes?accion=siguiente" class="btn btn-azul" style="text-decoration: none;">Siguiente &gt;</a>
                <a href="${pageContext.request.contextPath}/estudiantes?accion=ultimo" class="btn btn-azul" style="text-decoration: none;">Último &gt;|</a>
            </div>
            
            <!-- Grupo de acciones operativas -->
            <div class="grupo-acciones">
                <button type="submit" class="btn btn-verde">Agregar / Guardar</button>
                <button type="button" class="btn btn-naranja" onclick="alert('Modifique los campos de abajo y presione Agregar / Guardar para aplicar los cambios')">Modificar</button>
                <button type="submit" class="btn btn-rojo"
                        formaction="${pageContext.request.contextPath}/estudiantes?accion=eliminar"
                        formnovalidate
                        onclick="return confirm('¿Eliminar este estudiante de forma permanente?');">Eliminar</button>
                <a href="${pageContext.request.contextPath}/estudiantes?accion=formulario" class="btn btn-azul-gris" style="text-decoration: none;">Cancelar</a>
                <a href="${pageContext.request.contextPath}/estudiantes?accion=listar" class="btn btn-azul-oscuro" style="text-decoration: none;">Listar Todo</a>
            </div>
        </div>

        <!-- Campos organizados en Grid con datos del Registro Recuperado dinámicamente -->
        <div class="contenedor-formulario-grid">
            <div class="grupo-campo">
                <label for="idEstudiante">ID estudiante</label>
                <input type="text" id="idEstudiante" name="idEstudiante" readonly 
                       value="${estudiante.idEstudiante > 0 ? estudiante.idEstudiante : '(Autoincremental)'}">
            </div>

            <div class="grupo-campo">
                <label for="nombreCompleto">Nombre completo</label>
                <input type="text" id="nombreCompleto" name="nombreCompleto" required maxlength="120" value="<c:out value='${estudiante.nombreCompleto}'/>">
            </div>

            <div class="grupo-campo">
                <label for="documento">Documento</label>
                <input type="text" id="documento" name="documento" required maxlength="20" value="<c:out value='${estudiante.documento}'/>">
            </div>

            <div class="grupo-campo">
                <label for="fechaNacimiento">Fecha de nacimiento</label>
                <input type="date" id="fechaNacimiento" name="fechaNacimiento" required value="${estudiante.fechaNacimiento}">
            </div>

            <div class="grupo-campo">
                <label for="anioIngreso">Año de ingreso</label>
                <input type="number" id="anioIngreso" name="anioIngreso" required min="1994" max="2030" value="${estudiante.anioIngreso > 0 ? estudiante.anioIngreso : ''}">
            </div>

            <div class="grupo-campo">
                <label for="idCarrera">Carrera</label>
                <select id="idCarrera" name="idCarrera">
                    <option value="">Seleccione una carrera</option>
                    <c:forEach items="${carreras}" var="c">
                        <option value="${c.idCarrera}" ${c.idCarrera eq estudiante.idCarrera ? 'selected' : ''}>
                            <c:out value="${c.nombreCarrera}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="grupo-campo">
                <label for="estado">Estado</label>
                <select id="estado" name="estado" required>
                    <option value="ACTIVO" ${estudiante.estado eq 'ACTIVO' ? 'selected' : ''}>ACTIVO</option>
                    <option value="INACTIVO" ${estudiante.estado eq 'INACTIVO' ? 'selected' : ''}>INACTIVO</option>
                    <option value="EGRESADO" ${estudiante.estado eq 'EGRESADO' ? 'selected' : ''}>EGRESADO</option>
                </select>
            </div>
        </div>
    </form>
</main>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
</body>
</html>
