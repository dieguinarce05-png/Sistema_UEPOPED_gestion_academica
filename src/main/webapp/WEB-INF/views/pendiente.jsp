<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>${titulo} &middot; UEP Campus OPED</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
  <style>
    .panel-pendiente{max-width:900px;margin:22px auto;padding:0 18px;}
    .tarjeta-pendiente{background:#fff;border:1px solid #e2e8f0;border-radius:12px;
      box-shadow:0 6px 18px rgba(11,31,58,.07);overflow:hidden;}
    .pendiente-badge{display:inline-flex;align-items:center;gap:7px;background:#fff1d0;
      color:#92610a;font-weight:700;font-size:.8rem;padding:5px 12px;border-radius:20px;margin-top:10px;}
    .pendiente-cuerpo{padding:22px 26px 26px;}
    .pendiente-cuerpo h2{margin:0 0 4px;color:#0b1f3a;font-size:1.05rem;}
    .pendiente-cuerpo p.intro{margin:0 0 18px;color:#475569;}
    .lista-tareas{list-style:none;padding:0;margin:0;}
    .lista-tareas li{display:flex;align-items:flex-start;gap:12px;padding:11px 14px;
      border:1px solid #e8edf3;border-radius:9px;margin-bottom:9px;background:#f8fafc;color:#334155;}
    .lista-tareas li i{color:#f7941e;margin-top:3px;}
    .nota-guia{margin-top:18px;font-size:.85rem;color:#64748b;border-top:1px solid #eef2f7;padding-top:14px;}
    .nota-guia code{background:#eef2f7;padding:2px 6px;border-radius:5px;color:#0b1f3a;}
  </style>
</head>
<body>
<%@ include file="common/menu.jsp" %>

<main class="panel-pendiente">
  <div class="cabecera-modulo-azul" style="border-radius:12px 12px 0 0;">
    <div class="cabecera-texto">
      <h1><i class="fas fa-screwdriver-wrench"></i> ${titulo}</h1>
      <p><c:out value="${detalle}"/></p>
    </div>
  </div>

  <div class="tarjeta-pendiente" style="border-radius:0 0 12px 12px;border-top:none;">
    <div class="pendiente-cuerpo">
      <span class="pendiente-badge"><i class="fas fa-hourglass-half"></i> M&oacute;dulo en desarrollo</span>

      <h2 style="margin-top:16px;">Tareas pendientes de este m&oacute;dulo</h2>
      <p class="intro">Esta pantalla todav&iacute;a no consulta ni modifica datos. El grupo responsable debe completar:</p>

      <ul class="lista-tareas">
        <c:forTokens items="${tareas}" delims="|" var="t">
          <li><i class="fas fa-circle-check"></i> <span><c:out value="${t}"/></span></li>
        </c:forTokens>
      </ul>

      <div class="nota-guia">
        <i class="fas fa-lightbulb"></i> <b>Gu&iacute;a:</b> seguir el patr&oacute;n del m&oacute;dulo de
        <b>Carreras</b> ya hecho: <code>Modelo &rarr; DAO &rarr; Servlet &rarr; JSP</code>,
        usando el men&uacute; y el pie comunes para mantener el mismo dise&ntilde;o.
      </div>
    </div>
  </div>
</main>

<%@ include file="common/footer.jsp" %>
</body>
</html>
