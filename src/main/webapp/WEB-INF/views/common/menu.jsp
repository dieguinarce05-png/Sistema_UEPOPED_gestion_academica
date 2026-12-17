<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<style>
    /* --- BARRA SUPERIOR FIJA --- */
    .barra-navegacion-nativo {
        background-color: #0b1f3a !important;
        color: #ffffff !important;
        width: 100% !important;
        min-height: 60px !important;
        display: flex !important;
        justify-content: space-between !important;
        align-items: center !important;
        padding: 0 40px !important;
        box-shadow: 0 2px 10px rgba(0,0,0,0.3) !important;
        box-sizing: border-box !important;
        font-family: Arial, sans-serif !important;
        position: relative !important;
        z-index: 9999 !important;
    }

    .marca-logo-nativo {
        display: flex !important;
        align-items: center !important;
        gap: 10px !important;
        font-size: 18px !important;
        font-weight: bold !important;
        letter-spacing: 0.5px !important;
        white-space: nowrap !important;
    }

    .marca-logo-nativo img {
        height: 36px !important;
        width: auto !important;
        display: block !important;
    }

    /* --- CONTENEDOR HORIZONTAL --- */
    .contenedor-enlaces-horizontales {
        display: flex !important;
        flex-direction: row !important;
        align-items: center !important;
        gap: 8px !important;
    }

    /* Estilo de cada botón individual */
    .enlace-horizontal-menu, .btn-dropdown-formulario {
        display: flex !important;
        align-items: center !important;
        gap: 8px !important;
        color: #ffffff !important;
        padding: 8px 16px !important;
        text-decoration: none !important;
        font-size: 14px !important;
        font-weight: bold !important;
        border-radius: 4px !important;
        background: transparent;
        border: none;
        cursor: pointer;
        transition: background-color 0.2s !important;
        font-family: Arial, sans-serif !important;
        white-space: nowrap !important;
    }

    .enlace-horizontal-menu:hover, .btn-dropdown-formulario:hover {
        background-color: #16365c !important;
    }

    /* Nombre del usuario logueado */
    .usuario-sesion {
        display: flex !important;
        align-items: center !important;
        gap: 7px !important;
        color: #cfe0f5 !important;
        font-size: 13px !important;
        font-weight: bold !important;
        padding: 6px 12px !important;
        border: 1px solid rgba(255,255,255,.18) !important;
        border-radius: 20px !important;
        white-space: nowrap !important;
    }
    .usuario-sesion i { color: #f7941e !important; }

    /* --- Botón hamburguesa (solo celular) --- */
    .btn-hamburguesa {
        display: none !important;
        background: transparent !important;
        border: none !important;
        color: #fff !important;
        font-size: 22px !important;
        cursor: pointer !important;
        padding: 6px 10px !important;
    }

    /* --- CONTENEDOR DEL DROPDOWN DE FORMULARIOS --- */
    .contenedor-dropdown-crud {
        position: relative !important;
        display: inline-block !important;
    }

    .lista-submenus-crud {
        display: none; /* Oculto por defecto */
        position: absolute !important;
        left: 0 !important;
        top: 40px !important;
        background-color: #ffffff !important;
        min-width: 180px !important;
        box-shadow: 0 8px 20px rgba(0,0,0,0.2) !important;
        border: 1px solid #e2e8f0 !important;
        border-radius: 6px !important;
        padding: 6px 0 !important;
        z-index: 10000 !important;
        flex-direction: column !important;
    }

    .lista-submenus-crud.mostrar-crud-box { display: flex !important; }

    .enlace-interno-crud {
        display: flex !important;
        align-items: center !important;
        gap: 10px !important;
        color: #333333 !important;
        padding: 10px 18px !important;
        text-decoration: none !important;
        font-size: 14px !important;
        font-weight: 500 !important;
        transition: background 0.15s, color 0.15s !important;
    }
    .enlace-interno-crud:hover { background-color: #f4f7f6 !important; color: #0b1f3a !important; }
    .enlace-interno-crud i { color: #777777 !important; width: 16px !important; text-align: center !important; }
    .enlace-interno-crud:hover i { color: #0b1f3a !important; }

    /* Botón salir */
    .enlace-salir-horizontal { background-color: #dc2626 !important; box-shadow: 0 2px 5px rgba(0,0,0,0.2) !important; }
    .enlace-salir-horizontal:hover { background-color: #b91c1c !important; }

    /* ===================== RESPONSIVO (celular / tablet) ===================== */
    @media (max-width: 860px) {
        .barra-navegacion-nativo { padding: 0 18px !important; }
        .btn-hamburguesa { display: block !important; }

        /* El menú se despliega hacia abajo, en columna */
        .contenedor-enlaces-horizontales {
            display: none !important;
            position: absolute !important;
            top: 60px !important;
            left: 0 !important;
            right: 0 !important;
            flex-direction: column !important;
            align-items: stretch !important;
            gap: 0 !important;
            background-color: #0b1f3a !important;
            padding: 8px 14px 16px !important;
            box-shadow: 0 10px 20px rgba(0,0,0,.35) !important;
        }
        .contenedor-enlaces-horizontales.menu-abierto { display: flex !important; }

        .enlace-horizontal-menu, .btn-dropdown-formulario { width: 100% !important; padding: 12px 10px !important; }
        .contenedor-dropdown-crud { width: 100% !important; }
        .lista-submenus-crud { position: static !important; width: 100% !important; box-shadow: none !important;
            border: none !important; background: #11284a !important; padding-left: 14px !important; }
        .enlace-interno-crud { color: #e6eefc !important; }
        .enlace-interno-crud:hover { background: #16365c !important; color:#fff !important; }
        .enlace-interno-crud i, .enlace-interno-crud:hover i { color: #f7941e !important; }
        .usuario-sesion { width: 100% !important; justify-content: center !important; margin-top: 6px !important; }
    }
</style>

<nav class="barra-navegacion-nativo">
    <a href="${pageContext.request.contextPath}/inicio" class="marca-logo-nativo" style="text-decoration:none; color:#fff;">
        <img src="${pageContext.request.contextPath}/img/logo-transparente.png" alt="UEP Campus OPED">
    </a>

    <!-- Botón hamburguesa (aparece en celular) -->
    <button type="button" class="btn-hamburguesa" aria-label="Abrir men&uacute;" onclick="alternarMenuMovil(event)">
        <i class="fas fa-bars"></i>
    </button>

    <div class="contenedor-enlaces-horizontales" id="menuPrincipalLista">
        <!-- Inicio -->
        <a href="${pageContext.request.contextPath}/inicio" class="enlace-horizontal-menu">
            <i class="fas fa-home"></i> Inicio
        </a>

        <!-- Dropdown de Formularios (CRUDs) -->
        <div class="contenedor-dropdown-crud">
            <button type="button" class="btn-dropdown-formulario" onclick="alternarDropdownCrud(event)">
                <i class="fas fa-file-alt"></i> Formularios <i class="fas fa-chevron-down" style="font-size: 10px; margin-left: 2px;"></i>
            </button>

            <div id="dropdownCrudLista" class="lista-submenus-crud">
                <a href="${pageContext.request.contextPath}/carreras" class="enlace-interno-crud">
                    <i class="fas fa-graduation-cap"></i> Carreras
                </a>
                <a href="${pageContext.request.contextPath}/estudiantes?accion=formulario" class="enlace-interno-crud">
                    <i class="fas fa-user-graduate"></i> Estudiantes
                </a>
                <a href="${pageContext.request.contextPath}/profesores" class="enlace-interno-crud">
                    <i class="fas fa-chalkboard-teacher"></i> Profesores
                </a>
            </div>
        </div>

        <!-- Académico -->
        <a href="${pageContext.request.contextPath}/academico" class="enlace-horizontal-menu">
            <i class="fas fa-book"></i> Acad&eacute;mico
        </a>

        <!-- Reportes -->
        <a href="${pageContext.request.contextPath}/reportes" class="enlace-horizontal-menu">
            <i class="fas fa-chart-bar"></i> Reportes
        </a>

        <!-- Usuario logueado -->
        <span class="usuario-sesion">
            <i class="fas fa-user-circle"></i> ${sessionScope.usuario != null ? sessionScope.usuario : 'invitado'}
        </span>

        <!-- Salir -->
        <a href="${pageContext.request.contextPath}/logout" class="enlace-horizontal-menu enlace-salir-horizontal">
            <i class="fas fa-sign-out-alt"></i> Salir
        </a>
    </div>
</nav>

<script>
    function alternarMenuMovil(event) {
        event.stopPropagation();
        document.getElementById('menuPrincipalLista').classList.toggle('menu-abierto');
    }

    function alternarDropdownCrud(event) {
        event.stopPropagation();
        document.getElementById('dropdownCrudLista').classList.toggle('mostrar-crud-box');
    }

    // Cierre automático del dropdown CRUD al hacer clic fuera
    document.addEventListener('click', function (event) {
        const lista = document.getElementById('dropdownCrudLista');
        if (lista && lista.classList.contains('mostrar-crud-box')) {
            if (!event.target.closest('.btn-dropdown-formulario')) {
                lista.classList.remove('mostrar-crud-box');
            }
        }
    });
</script>
