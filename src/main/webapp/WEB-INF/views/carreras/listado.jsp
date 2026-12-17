<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Carreras UEP · Oferta Académica</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
    <!-- Actividad 4: ajuste de presentación del listado mediante estilos (sin nuevas operaciones de BD) -->
    <style>
        .carreras-cont { max-width: 1000px; margin: 1.5rem auto; padding: 0 1rem; }
        .carreras-cont h1 {
            color: #0a2a66; font-size: 1.8rem; margin-bottom: .25rem;
            border-left: 6px solid #ff6a00; padding-left: .7rem;
        }
        .carreras-cont .intro { color: #4a4a4a; margin: .3rem 0 1.2rem; font-size: 1rem; line-height: 1.5; }
        .tabla-carreras {
            width: 100%; border-collapse: collapse; background: #fff;
            border-radius: 10px; overflow: hidden;
            box-shadow: 0 6px 20px rgba(10,42,102,.12);
        }
        .tabla-carreras caption {
            text-align: left; font-weight: 600; color: #0a2a66;
            padding: .6rem .9rem; font-size: .95rem;
        }
        .tabla-carreras thead th {
            background: #0a2a66; color: #fff; text-align: left;
            padding: .8rem 1rem; font-size: .9rem; letter-spacing: .3px;
        }
        .tabla-carreras tbody td { padding: .75rem 1rem; border-bottom: 1px solid #eef1f6; }
        .tabla-carreras tbody tr:nth-child(even) { background: #f7f9fc; }
        .tabla-carreras tbody tr:hover { background: #fff3e9; transition: background .2s; }
        .badge-estado {
            display: inline-block; padding: .2rem .7rem; border-radius: 999px;
            background: #e7f7ec; color: #1b7a3d; font-size: .8rem; font-weight: 600;
        }
        .aviso { background:#fdecea; border-left:4px solid #e74c3c; padding:.8rem 1rem; border-radius:6px; color:#922; }
        .nota-pie { color:#777; font-size:.85rem; margin-top:1rem; }
        /* Responsive: en pantallas chicas la tabla se desplaza en horizontal sin romperse */
        .tabla-scroll { overflow-x: auto; }
        @media (max-width: 600px) {
            .carreras-cont h1 { font-size: 1.4rem; }
            .tabla-carreras thead th, .tabla-carreras tbody td { padding: .6rem .7rem; font-size: .85rem; }
        }
    </style>
</head>
<body>
<%@ include file="../common/menu.jsp" %>

<main class="carreras-cont">
    <h1>Oferta Académica · Carreras de la UEP</h1>
    <p class="intro">
        Conocé las carreras de grado disponibles en la <strong>Universidad Evangélica del Paraguay</strong>.
        Para cada una se muestra su código, la duración en años y su estado, obtenidos directamente
        desde la base académica del sistema.
    </p>

    <c:choose>
        <c:when test="${not empty error}">
            <div class="aviso" role="alert"><c:out value="${error}"/></div>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="tabla-carreras">
                    <caption>Carreras registradas en la base académica</caption>
                    <thead>
                        <tr>
                            <th>Código</th>
                            <th>Nombre de la carrera</th>
                            <th>Duración (años)</th>
                            <th>Estado</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${carreras}" var="carrera">
                            <tr>
                                <td><c:out value="${carrera.idCarrera}"/></td>
                                <td><c:out value="${carrera.nombreCarrera}"/></td>
                                <td><c:out value="${carrera.duracionAnos}"/></td>
                                <td><span class="badge-estado"><c:out value="${carrera.estado}"/></span></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty carreras}">
                <p>No hay carreras registradas.</p>
            </c:if>
        </c:otherwise>
    </c:choose>

    <p class="nota-pie">
        Datos obtenidos mediante el procedimiento <code>listar_carreras()</code> (Servlet → DAO → procedimiento → objetos → JSP).
    </p>
</main>

<%@ include file="../common/footer.jsp" %>
</body>
</html>
