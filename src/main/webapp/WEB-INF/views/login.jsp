<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Iniciar Sesi&oacute;n &middot; UEP Campus OPED</title>
  <style>
    *,:after,:before{box-sizing:border-box;}
    body{margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;
      padding:24px;color:#6a6f8c;font-family:"Segoe UI",system-ui,Roboto,Arial,sans-serif;
      background:#f7941e;
      background-image:linear-gradient(135deg,rgba(247,148,30,.92),rgba(11,31,58,.92));}
    .login-wrap{width:100%;max-width:430px;border-radius:20px;overflow:hidden;
      border:3px solid #f7941e;box-shadow:0 12px 15px rgba(0,0,0,.25),0 17px 50px rgba(0,0,0,.15);}
    .login-html{background:rgba(40,57,101,.92);backdrop-filter:blur(8px);
      -webkit-backdrop-filter:blur(8px);padding:28px 40px 38px;}
    .login-logo{text-align:center;margin-bottom:10px;}
    .login-logo img{height:58px;width:auto;filter:brightness(0) invert(1);}
    .login-logo p{color:#cdd3e8;font-size:.72rem;letter-spacing:.14em;margin:8px 0 0;text-transform:uppercase;}
    .tabs{text-align:center;margin-bottom:22px;}
    .tab{display:inline-block;font-size:17px;font-weight:bold;color:#aab;cursor:pointer;
      text-transform:uppercase;margin:0 12px 6px;padding-bottom:5px;border-bottom:2px solid transparent;
      background:none;border-top:none;border-left:none;border-right:none;}
    .tab.activa{color:#fff;border-bottom-color:#f7941e;}
    .grupo{margin-bottom:15px;}
    .grupo .label{display:block;color:#fff;text-transform:uppercase;font-size:.72rem;
      letter-spacing:.06em;margin-bottom:6px;}
    .grupo .input{width:100%;color:#fff;border:none;padding:14px 18px;border-radius:25px;
      background:rgba(255,255,255,.1);font-size:.95rem;outline:none;}
    .grupo .input::placeholder{color:#c7cde0;}
    .grupo .input:focus{background:rgba(255,255,255,.18);}
    select.input{appearance:none;}
    select.input option{color:#0b1f3a;background:#f7941e;}
    .boton{width:100%;color:#fff;border:none;padding:14px;border-radius:25px;cursor:pointer;
      text-transform:uppercase;font-weight:bold;font-size:.95rem;background:#f7941e;
      transition:background .2s;margin-top:6px;}
    .boton:hover{background:#d97c0a;}
    .alerta{border-radius:9px;padding:10px 14px;font-size:.82rem;margin-bottom:16px;}
    .alerta-error{background:rgba(220,38,38,.18);border:1px solid rgba(248,113,113,.5);color:#ffd7d7;}
    .alerta-ok{background:rgba(34,197,94,.16);border:1px solid rgba(74,222,128,.5);color:#c9f7d6;}
    .pie-login{text-align:center;margin-top:16px;}
    .pie-login a{color:#cdd3e8;font-size:.8rem;text-decoration:none;}
    .pie-login a:hover{color:#fff;}
    .demo{margin-top:16px;background:rgba(255,255,255,.08);border:1px dashed rgba(255,255,255,.25);
      border-radius:9px;padding:10px 13px;font-size:.75rem;color:#dfe5f2;line-height:1.5;}
    .demo b{color:#fff;}
    .oculto{display:none;}
  </style>
</head>
<body>
  <div class="login-wrap">
    <div class="login-html">

      <div class="login-logo">
        <img src="${pageContext.request.contextPath}/img/logo-transparente.png" alt="UEP">
        <p>UEP Campus OPED</p>
      </div>

      <div class="tabs">
        <button type="button" class="tab" id="tabLogin" onclick="verTab('login')">Iniciar Sesi&oacute;n</button>
        <button type="button" class="tab" id="tabReg" onclick="verTab('reg')">Registrarse</button>
      </div>

      <!-- ============ FORM INICIAR SESIÓN ============ -->
      <form id="formLogin" method="post" action="${pageContext.request.contextPath}/login">
        <input type="hidden" name="accion" value="login">
        <input type="hidden" name="destino" value="${param.destino}">

        <c:if test="${not empty error}">
          <div class="alerta alerta-error">&#9888; <c:out value="${error}"/></div>
        </c:if>
        <c:if test="${not empty exitoReg}">
          <div class="alerta alerta-ok">&#10003; <c:out value="${exitoReg}"/></div>
        </c:if>

        <div class="grupo">
          <label class="label" for="usuario">Nombre de usuario</label>
          <input class="input" type="text" id="usuario" name="usuario" required autocomplete="username"
                 value="${usuarioIngresado}" placeholder="Ingrese su usuario">
        </div>
        <div class="grupo">
          <label class="label" for="clave">Contrase&ntilde;a</label>
          <input class="input" type="password" id="clave" name="clave" required
                 autocomplete="current-password" placeholder="Ingrese su contrase&ntilde;a">
        </div>
        <button type="submit" class="boton">Ingresar</button>

        <div class="demo">
          <b>Acceso de prueba:</b><br>
          admin / admin123 &nbsp;(administrador)<br>
          mpereira / estudiante123 &nbsp;&middot;&nbsp; agomez / docente123
        </div>
      </form>

      <!-- ============ FORM REGISTRARSE ============ -->
      <form id="formReg" class="oculto" method="post" action="${pageContext.request.contextPath}/login">
        <input type="hidden" name="accion" value="registro">

        <c:if test="${not empty errorReg}">
          <div class="alerta alerta-error">&#9888; <c:out value="${errorReg}"/></div>
        </c:if>

        <div class="grupo">
          <label class="label" for="nombre_reg">Nombre de usuario</label>
          <input class="input" type="text" id="nombre_reg" name="nombre_reg" required placeholder="Usuario nuevo">
        </div>
        <div class="grupo">
          <label class="label" for="clave_reg">Contrase&ntilde;a</label>
          <input class="input" type="password" id="clave_reg" name="clave_reg" required placeholder="Contrase&ntilde;a">
        </div>
        <div class="grupo">
          <label class="label" for="correo_reg">Correo</label>
          <input class="input" type="email" id="correo_reg" name="correo_reg" required placeholder="correo@ejemplo.com">
        </div>
        <div class="grupo">
          <label class="label" for="rol_reg">Rol</label>
          <select class="input" id="rol_reg" name="rol_reg" required>
            <option value="ESTUDIANTE">Estudiante</option>
            <option value="DOCENTE">Docente</option>
            <option value="SECRETARIA">Secretaria</option>
            <option value="ADMINISTRADOR">Administrador</option>
          </select>
        </div>
        <button type="submit" class="boton">Registrarse</button>
      </form>

      <div class="pie-login">
        <a href="${pageContext.request.contextPath}/inicio">&larr; Volver a la p&aacute;gina principal</a>
      </div>

    </div>
  </div>

  <script>
    function verTab(cual){
      const esLogin = (cual === 'login');
      document.getElementById('formLogin').classList.toggle('oculto', !esLogin);
      document.getElementById('formReg').classList.toggle('oculto', esLogin);
      document.getElementById('tabLogin').classList.toggle('activa', esLogin);
      document.getElementById('tabReg').classList.toggle('activa', !esLogin);
    }
    // Pestaña inicial: registro si el servidor lo pidió (hubo error de registro)
    verTab(${tabRegistro ? "'reg'" : "'login'"});
  </script>
</body>
</html>
