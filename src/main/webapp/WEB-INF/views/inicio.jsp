<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UEP · Campus Virtual Estudiantil</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/landing.css">
</head>
<body>

    <!-- ===================== BARRA DE NAVEGACIÓN ===================== -->
    <header class="nav">
        <div class="nav__interior">
            <a href="#inicio" class="logo">
                <img src="${pageContext.request.contextPath}/img/logo-transparente.png" alt="UEP - Universidad Evangélica del Paraguay" class="logo__img">
            </a>

            <nav class="menu" id="menu">
                <a href="#inicio" class="menu__link menu__link--activo">Inicio</a>
                <a href="#institucional" class="menu__link">Institucional</a>
                <a href="${pageContext.request.contextPath}/academico" class="menu__link">Académico</a>
                <a href="${pageContext.request.contextPath}/carreras" class="menu__link">Carreras</a>
                <a href="#acceder" class="menu__link">Admisión</a>
                <a href="${pageContext.request.contextPath}/login" class="btn btn--acceder">Acceder</a>
            </nav>

            <button class="hamburguesa" id="hamburguesa" aria-label="Abrir menú">
                <span></span><span></span><span></span>
            </button>
        </div>
    </header>

    <!-- ===================== HERO ===================== -->
    <section class="hero" id="inicio">
        <!-- Carrusel: cada pantalla es un collage de 4 fotos derechas, y van rotando -->
        <div class="hero__slides" aria-hidden="true">
            <div class="hero__slide activa">
                <div class="hero__foto hero__foto--1" style="background-image:url('${pageContext.request.contextPath}/img/image1.png')"></div>
                <div class="hero__foto hero__foto--2" style="background-image:url('${pageContext.request.contextPath}/img/image2.png')"></div>
                <div class="hero__foto hero__foto--3" style="background-image:url('${pageContext.request.contextPath}/img/image3.png')"></div>
                <div class="hero__foto hero__foto--4" style="background-image:url('${pageContext.request.contextPath}/img/image4.png')"></div>
            </div>
            <div class="hero__slide">
                <div class="hero__foto hero__foto--1" style="background-image:url('${pageContext.request.contextPath}/img/image5.png')"></div>
                <div class="hero__foto hero__foto--2" style="background-image:url('${pageContext.request.contextPath}/img/image6.png')"></div>
                <div class="hero__foto hero__foto--3" style="background-image:url('${pageContext.request.contextPath}/img/image7.jpg')"></div>
                <div class="hero__foto hero__foto--4" style="background-image:url('${pageContext.request.contextPath}/img/image8.jpg')"></div>
            </div>
            <div class="hero__slide">
                <div class="hero__foto hero__foto--1" style="background-image:url('${pageContext.request.contextPath}/img/image9.jpg')"></div>
                <div class="hero__foto hero__foto--2" style="background-image:url('${pageContext.request.contextPath}/img/image10.jpg')"></div>
                <div class="hero__foto hero__foto--3" style="background-image:url('${pageContext.request.contextPath}/img/image1.png')"></div>
                <div class="hero__foto hero__foto--4" style="background-image:url('${pageContext.request.contextPath}/img/image5.png')"></div>
            </div>
        </div>

        <div class="hero__velo" aria-hidden="true"></div>

        <!-- Marca de agua repetida el naranja al rededor -->
        <div class="hero__marca" aria-hidden="true">
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
            DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994 DESDE 1994
        </div>

        <div class="hero__interior">
            <span class="hero__badge">Universidad Evangélica del Paraguay · desde 1994</span>

            <h1 class="hero__titulo">
                <span class="hero__grande"><span class="hero__mas">+</span>30 <span class="hero__anos">AÑOS</span></span>
                <span class="hero__linea2">EDUCANDO PARA SERVIR</span>
            </h1>

            <p class="hero__bajada">
                Formamos profesionales comprometidos con la sociedad y el
                desarrollo del país. Bienvenido a tu campus virtual.
            </p>

            <div class="hero__acciones">
                <a href="${pageContext.request.contextPath}/carreras" class="btn btn--naranja">Conocé nuestras carreras</a>
                <a href="#institucional" class="btn btn--borde-claro">Conocé más</a>
            </div>

            <div class="hero__stats">
                <div class="stat">
                    <span class="stat__num">30+</span>
                    <span class="stat__txt">Años de trayectoria</span>
                </div>
                <div class="stat">
                    <span class="stat__num">2900+</span>
                    <span class="stat__txt">Egresados</span>
                </div>
                <div class="stat">
                    <span class="stat__num">11</span>
                    <span class="stat__txt">Campus</span>
                </div>
            </div>
        </div>
    </section>

    <!-- ===================== DATOS DE LA UEP ===================== -->
    <section class="datos" id="institucional">
        <div class="datos__caja">
            <article class="dato">
                <span class="dato__icono"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M4.26 10.147a60.438 60.438 0 0 0-.491 6.347A48.62 48.62 0 0 1 12 20.904a48.62 48.62 0 0 1 8.232-4.41 60.46 60.46 0 0 0-.491-6.347m-15.482 0a50.636 50.636 0 0 0-2.658-.813A59.906 59.906 0 0 1 12 3.493a59.903 59.903 0 0 1 10.399 5.84c-.896.248-1.783.52-2.658.814m-15.482 0A50.717 50.717 0 0 1 12 13.489a50.702 50.702 0 0 1 7.74-3.342M6.75 15a.75.75 0 1 0 0-1.5.75.75 0 0 0 0 1.5Zm0 0v-3.675A55.378 55.378 0 0 1 12 8.443m-7.007 11.55A5.981 5.981 0 0 0 6.75 15.75v-1.5"/></svg></span>
                <h3 class="dato__titulo">Egresados</h3>
                <p class="dato__desc">La UEP ya ha graduado más de 2900 alumnos.</p>
            </article>
            <article class="dato">
                <span class="dato__icono"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M12 21v-8.25M15.75 21v-8.25M8.25 21v-8.25M3 9l9-6 9 6m-1.5 12V10.332A48.36 48.36 0 0 0 12 9.75c-2.551 0-5.056.2-7.5.582V21M3 21h18M12 6.75h.008v.008H12V6.75Z"/></svg></span>
                <h3 class="dato__titulo">8 Facultades</h3>
                <p class="dato__desc">La UEP cuenta con 8 Facultades.</p>
            </article>
            <article class="dato">
                <span class="dato__icono"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 0 1 2.25-2.25h13.5A2.25 2.25 0 0 1 21 7.5v11.25m-18 0A2.25 2.25 0 0 0 5.25 21h13.5A2.25 2.25 0 0 0 21 18.75m-18 0v-7.5A2.25 2.25 0 0 1 5.25 9h13.5A2.25 2.25 0 0 1 21 11.25v7.5"/></svg></span>
                <h3 class="dato__titulo">Creación</h3>
                <p class="dato__desc">La UEP fue creada por Ley N.º 404, del 24 de agosto de 1994.</p>
            </article>
            <article class="dato">
                <span class="dato__icono"><svg viewBox="0 0 24 24" fill="currentColor"><path fill-rule="evenodd" clip-rule="evenodd" d="m11.54 22.351.07.04.028.016a.76.76 0 0 0 .723 0l.028-.015.071-.041a16.975 16.975 0 0 0 1.144-.742 19.58 19.58 0 0 0 2.683-2.282c1.944-1.99 3.963-4.98 3.963-8.827a8.25 8.25 0 0 0-16.5 0c0 3.847 2.02 6.837 3.963 8.827a19.58 19.58 0 0 0 2.682 2.282 16.975 16.975 0 0 0 1.145.742ZM12 13.5a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z"/></svg></span>
                <h3 class="dato__titulo">11 Campus</h3>
                <p class="dato__desc">La UEP cuenta con 11 campus dispersos por la Gran Asunción y el Chaco Central.</p>
            </article>
        </div>
    </section>

    <!-- ===================== AVISOS · EVENTOS · COMUNIDAD ===================== -->
    <section class="paneles">
        <!-- Avisos importantes -->
        <div class="panel">
            <div class="panel__cabecera">
                <h2>Avisos importantes</h2>
                <a href="#" class="ver-todos">Ver todos</a>
            </div>
            <ul class="avisos">
                <li class="aviso">
                    <span class="aviso__icono">📢</span>
                    <div>
                        <strong>Inscripciones abiertas</strong>
                        <p>Ya podés inscribirte a materias del próximo semestre.</p>
                        <span class="aviso__fecha">20 / 05 / 2026</span>
                    </div>
                </li>
                <li class="aviso">
                    <span class="aviso__icono">🗓️</span>
                    <div>
                        <strong>Cambio de fecha de examen</strong>
                        <p>Matemática Discreta pasa al 05 / 06 a las 15:00 hs.</p>
                        <span class="aviso__fecha">19 / 05 / 2026</span>
                    </div>
                </li>
            </ul>
        </div>

        <!-- Próximos eventos -->
        <div class="panel">
            <div class="panel__cabecera">
                <h2>Próximos eventos</h2>
                <a href="#" class="ver-todos">Ver calendario</a>
            </div>
            <ul class="eventos">
                <li class="evento">
                    <span class="evento__fecha"><b>28</b>MAY</span>
                    <div>
                        <strong>Entrega TP Ingeniería de Software</strong>
                        <p>28 / 05 / 2026</p>
                    </div>
                </li>
                <li class="evento">
                    <span class="evento__fecha"><b>30</b>MAY</span>
                    <div>
                        <strong>Examen Bases de Datos</strong>
                        <p>30 / 05 / 2026</p>
                    </div>
                </li>
                <li class="evento">
                    <span class="evento__fecha"><b>14</b>JUN</span>
                    <div>
                        <strong>Feriado: Día de la Independencia</strong>
                        <p>14 / 06 / 2026</p>
                    </div>
                </li>
            </ul>
        </div>

        <!-- Somos UEP -->
        <div class="panel panel--comunidad" id="acceder">
            <h2>Somos UEP</h2>
            <p>Una comunidad que crece unida. Sumate a tu campus virtual y accedé a todo desde un solo lugar.</p>
            <a href="${pageContext.request.contextPath}/login" class="btn btn--naranja">Ingresar al campus</a>
        </div>
    </section>


    <!-- ===================== POR QUÉ ESTUDIAR EN LA UEP ===================== -->
    <section class="porque">
        <div class="porque__video">
            <iframe
                class="youtube"
                src="https://www.youtube.com/embed/o9qorgUPpj0"
                title="Presentación de la Universidad Evangélica del Paraguay"
                frameborder="0"
                allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                allowfullscreen>
            </iframe>
        </div>

        <div class="porque__contenido">
            <h2>¿Por qué estudiar en la UEP?</h2>

            <div class="acordeon">
                <div class="item abierto">
                    <button class="item__cab" type="button">
                        Infraestructura, bibliotecas y conectividad global
                        <span class="item__signo">−</span>
                    </button>
                    <div class="item__cuerpo">
                        <p>Porque cuenta con buena infraestructura, bibliotecas
                        actualizadas y conectividad global. Las sedes de la UEP
                        están dispersas en la Gran Asunción y el Chaco Central, con
                        infraestructuras edilicias adecuadas y aprobadas por el CONES.
                        Las bibliotecas albergan más de 50.000 libros y están
                        conectadas a bibliotecas virtuales.</p>
                    </div>
                </div>

                <div class="item">
                    <button class="item__cab" type="button">
                        Trayectoria de más de 30 años
                        <span class="item__signo">+</span>
                    </button>
                    <div class="item__cuerpo">
                        <p>Con más de tres décadas formando profesionales, la UEP
                        combina experiencia académica con una propuesta educativa
                        actualizada y comprometida con el desarrollo del país.</p>
                    </div>
                </div>

                <div class="item">
                    <button class="item__cab" type="button">
                        Para cambiar el mundo
                        <span class="item__signo">+</span>
                    </button>
                    <div class="item__cuerpo">
                        <p>Formamos profesionales con valores, comprometidos con la
                        sociedad, capaces de generar un impacto positivo en su
                        comunidad y en el país.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%@ include file="common/footer.jsp" %>

    <script src="${pageContext.request.contextPath}/js/landing.js"></script>
</body>
</html>
