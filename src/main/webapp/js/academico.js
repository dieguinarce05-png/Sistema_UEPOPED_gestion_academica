// Pantalla académica unificada - Sistema UEP–OPED (Grupo 2)
// Cinco modos con un filtro general: Listado general · Inscribir estudiantes ·
// Confirmar inscripciones (PENDIENTE -> CONFIRMADA / ANULADA) · Cargar calificaciones ·
// Plan de estudio (solo consulta: malla del plan vigente y avance de un estudiante).
// Qué modos ve cada usuario lo decide el servidor según su rol; el alcance de los datos, la base.
(() => {
    'use strict';

    const raiz = document.getElementById('modAcademico');
    if (!raiz || !document.getElementById('cboCarrera')) return;

    const ctx   = raiz.dataset.ctx;
    const TOKEN = { inscribir: raiz.dataset.csrfInscripcion, confirmar: raiz.dataset.csrfInscripcion,
                    calificar: raiz.dataset.csrfCalificacion };
    const $     = id => document.getElementById(id);
    const url   = ctx + '/academico';

    const tabs = [...document.querySelectorAll('.aca-tab')];
    const modosPermitidos = tabs.map(t => t.dataset.modo);

    // ---------------- Utilidades ----------------
    const esc = s => String(s ?? '').replace(/[&<>"']/g,
        c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const num = v => (v === '' || v === null || v === undefined) ? null : Number(v);
    const fmt = n => (Math.round(n * 100) / 100).toString().replace('.', ',');

    // Estados en masculino. Es solo presentación: la base conserva sus valores (CONFIRMADA, APROBADA...).
    const ESTADOS = { PENDIENTE: 'PENDIENTE', CONFIRMADA: 'CONFIRMADO', ANULADA: 'ANULADO',
                      CURSANDO: 'CURSANDO', APROBADA: 'APROBADO', REPROBADA: 'REPROBADO', RETIRADA: 'RETIRADO' };
    const CLASE   = { PENDIENTE: 'pen', CONFIRMADA: 'conf', ANULADA: 'anu',
                      CURSANDO: 'cur', APROBADA: 'apr', REPROBADA: 'rep', RETIRADA: 'anu' };
    const estadoTxt = e => ESTADOS[e] ?? e;
    const chip = e => `<span class="aca-chip ${CLASE[e] ?? 'cur'}">${esc(estadoTxt(e))}</span>`;

    // fetch con tiempo límite y respuesta JSON (si el servidor devuelve HTML se explica el motivo)
    async function pedirJson(direccion, opciones = {}, segundos = 25) {
        const control = new AbortController();
        const reloj = setTimeout(() => control.abort(), segundos * 1000);
        try {
            const r = await fetch(direccion, { cache: 'no-store', ...opciones, signal: control.signal });
            const texto = await r.text();
            let datos;
            try { datos = JSON.parse(texto); }
            catch { throw new Error(`El servidor no devolvió JSON (HTTP ${r.status}). Si la sesión expiró, vuelva a ingresar.`); }
            if (!r.ok) throw new Error(datos.mensaje || `Error HTTP ${r.status}`);
            return datos;
        } catch (e) {
            if (e.name === 'AbortError')
                throw new Error(`El servidor no respondió en ${segundos} segundos. Revise la base de datos y el log de Tomcat.`);
            throw e;
        } finally { clearTimeout(reloj); }
    }

    const cabecerasJson = modo => ({ 'Content-Type': 'application/json', 'X-CSRF-Token': TOKEN[modo] });

    let ocupado = false;
    function carga(activa, texto) {
        ocupado = activa;
        $('acaTextoCarga').textContent = texto || 'Procesando...';
        $('acaCargando').hidden = !activa;
    }

    function mensaje(texto, exito) {
        const m = $('acaMensaje');
        m.textContent = texto || '';
        m.className = 'aca-msg' + (texto ? (exito ? ' aca-ok' : ' aca-error') : '');
    }

    // ---------------- Estado de la pantalla ----------------
    let modo = null;
    let materias = [];           // ofertas visibles con los filtros comunes
    let ofertasInsc = [];        // ofertas del estudiante elegido (modo inscribir)
    let seleccion = new Set();   // ofertas tildadas (se conservan al cambiar de semestre)
    let datosCal = null;         // oferta + estudiantes (modo calificar, por materia)
    let datosEst = null;         // estudiante + sus materias (modo calificar, por estudiante)
    let materiaCalPrevia = '';   // para volver atrás si se cancela perder notas sin guardar
    let sucio = false;           // notas sin guardar
    let planCompleto = false;    // plan con avance: false = solo hasta el semestre actual
    // Calificar por estudiante: hay un estudiante elegido en el buscador del modo calificar
    const calPorEstudiante = () => document.getElementById('idCalEstudiante').value !== '';

    // ====================================================================
    //  FILTROS COMUNES: carrera · año lectivo · período · semestre
    // ====================================================================
    // El período no se elige: se toma del año lectivo (el abierto; si no hay, el último del año).
    const periodos = JSON.parse(raiz.dataset.periodos || '[]').map(p => ({
        id: String(p.id), anio: String(p.anio), semestre: String(p.semestre), estado: p.estado }));
    const ETIQUETA_ESTADO = { ABIERTO: ' (abierto)', CERRADO: ' (cerrado)', PLANIFICADO: ' (planificado)' };

    function iniciarAnios() {
        const anios = [...new Set(periodos.map(p => p.anio))];     // vienen del más nuevo al más viejo
        $('cboAnio').innerHTML = anios.map(a => `<option value="${esc(a)}">${esc(a)}</option>`).join('');
        const inicial = periodos.find(p => p.estado === 'ABIERTO') || periodos[0];
        if (inicial) $('cboAnio').value = inicial.anio;
    }

    function periodoActual() {
        const delAnio = periodos.filter(p => p.anio === $('cboAnio').value);
        return delAnio.find(p => p.estado === 'ABIERTO')
            || delAnio.slice().sort((a, b) => Number(b.semestre) - Number(a.semestre))[0]
            || null;
    }
    const periodoId = () => { const p = periodoActual(); return p ? p.id : ''; };
    const periodoTxt = () => { const p = periodoActual();
        return p ? `${p.anio} - ${p.semestre}° Semestre${ETIQUETA_ESTADO[p.estado] ?? ''}` : ''; };

    // Foto de los filtros para volver atrás si el usuario cancela perder notas sin guardar
    let foto = null;
    const tomarFoto = () => { foto = { carrera: $('cboCarrera').value, anio: $('cboAnio').value,
                                       semestre: $('cboSemestre').value }; };
    function restaurarFoto() {
        $('cboCarrera').value = foto.carrera;
        $('cboAnio').value = foto.anio;
        $('cboSemestre').value = foto.semestre;
    }
    function puedeCambiarFiltro() {
        if (modo === 'calificar' && sucio &&
            !confirm('Hay notas sin guardar. Si cambia el filtro se perderán. ¿Continuar?')) {
            restaurarFoto();
            return false;
        }
        return true;
    }

    $('cboCarrera').addEventListener('change', () => {
        if (!puedeCambiarFiltro()) return;
        tomarFoto();
        if (modo === 'inscribir') alCambiarCarreraInscribir();
        else if (modo === 'plan') alCambiarCarreraPlan();
        else {
            // Calificar: si el estudiante elegido no es de la carrera nueva, se vuelve a calificar por materia
            if (modo === 'calificar' && calPorEstudiante() && $('cboCarrera').value !== '' &&
                $('cboCarrera').value !== $('idCalEstudiante').dataset.carrera) {
                $('txtCalEstudiante').value = '';
                quitarEstudianteCal();
            }
            refrescar();
        }
    });
    $('cboAnio').addEventListener('change', () => {
        if (!puedeCambiarFiltro()) return;
        tomarFoto();
        alCambiarPeriodo();      // otro año = otro período
    });
    $('cboSemestre').addEventListener('change', () => {
        if (!puedeCambiarFiltro()) return;
        tomarFoto();
        if (modo === 'inscribir') dibujarOfertas();
        else if (modo === 'plan') dibujarPlan();      // el semestre se filtra sin volver a consultar
        else refrescar();
    });

    function alCambiarPeriodo() {
        actualizarBadge();
        if (modo === 'inscribir') { if ($('idEstudiante').value && !ocupado) cargarOfertas(); }
        else refrescar();
    }

    $('btnLimpiar').addEventListener('click', () => {
        if (!puedeCambiarFiltro()) return;
        $('cboCarrera').value = '';
        $('cboSemestre').value = '';
        $('txtListado').value = '';
        $('cboMateriaListado').value = '';
        $('cboEstadoInscListado').value = '';
        $('cboEstadoMatListado').value = '';
        if ($('txtRevision')) $('txtRevision').value = '';
        if ($('cboPlanTipo')) $('cboPlanTipo').value = '';
        if (PLAN_BUSCADOR) { $('txtPlanEstudiante').value = ''; quitarEstudiantePlan(); }
        if (calPorEstudiante()) { $('txtCalEstudiante').value = ''; quitarEstudianteCal(); }
        planCompleto = false;
        tomarFoto();
        if (modo === 'inscribir') { $('txtEstudiante').value = ''; limpiarEstudiante(); ocultarSugerencias(); }
        else { sucio = false; refrescar(); }
    });

    // ====================================================================
    //  MATERIAS (combos del listado y de calificar)
    // ====================================================================
    function consultaComun() {
        const q = new URLSearchParams();
        if (periodoId()) q.set('idPeriodo', periodoId());
        if ($('cboCarrera').value) q.set('idCarrera', $('cboCarrera').value);
        if ($('cboSemestre').value) q.set('semestre', $('cboSemestre').value);
        return q;
    }

    async function cargarMaterias() {
        if (!periodoId()) { materias = []; llenarCombosMateria(); return; }
        materias = await pedirJson(`${url}?accion=ofertas&${consultaComun()}`);
        llenarCombosMateria();
    }

    function llenarCombosMateria() {
        const sinCarrera = $('cboCarrera').value === '';
        const opciones = materias.map(o =>
            `<option value="${o.idOferta}" title="${esc(o.carrera)}">${esc(o.semestre)}° sem · ${esc(o.materia)} ` +
            `(secc. ${esc(o.seccion)})${sinCarrera ? ' — ' + esc(o.carrera) : ''}</option>`).join('');

        const previoL = $('cboMateriaListado').value, previoC = $('cboMateriaCalificar').value;
        $('cboMateriaListado').innerHTML  = '<option value="">Todas las materias</option>' + opciones;
        // Con un estudiante elegido, «sin materia» significa «todas sus materias»
        $('cboMateriaCalificar').innerHTML = (calPorEstudiante()
            ? '<option value="">Todas sus materias</option>'
            : '<option value="">— Seleccione la materia —</option>') + opciones;
        if (materias.some(o => String(o.idOferta) === previoL)) $('cboMateriaListado').value = previoL;
        if (materias.some(o => String(o.idOferta) === previoC)) $('cboMateriaCalificar').value = previoC;
        materiaCalPrevia = $('cboMateriaCalificar').value;
        actualizarBotonesCal();
    }

    // Vuelve a consultar según el modo activo
    async function refrescar() {
        mensaje('');
        try {
            if (modo === 'listado') { await cargarMaterias(); await listar(); }
            else if (modo === 'confirmar') await cargarRevision();
            else if (modo === 'plan') await cargarPlan();
            else if (modo === 'calificar') {
                await cargarMaterias();
                if (calPorEstudiante()) await cargarCalEstudiante();
                else if ($('cboMateriaCalificar').value) await cargarCalificaciones();
                else limpiarCalificaciones();
            }
        } catch (e) { mensaje(e.message, false); }
    }

    // ====================================================================
    //  MODO 1 · LISTADO GENERAL
    // ====================================================================
    // Las filas llegan completas del servidor; los filtros de estado y la paginación
    // se aplican en el navegador (no hace falta volver a consultar la base).
    const POR_PAGINA = 10;
    let numeroListado = 0;
    let filasListado = [];       // todo lo devuelto por el servidor con los filtros de la consulta
    let paginaListado = 1;

    function listadoMensajeTabla(html, esError = false) {
        $('cuerpoListado').innerHTML = `<tr><td colspan="8" class="aca-vacio${esError ? ' aca-error' : ''}">${html}</td></tr>`;
        $('listadoPaginador').hidden = true;
    }

    async function listar() {
        const mia = ++numeroListado;
        const q = consultaComun();
        if ($('cboMateriaListado').value) q.set('idOferta', $('cboMateriaListado').value);
        const texto = $('txtListado').value.trim();
        if (texto) q.set('texto', texto);

        $('listadoResumen').textContent = 'Consultando...';
        let filas;
        try { filas = await pedirJson(`${url}?accion=listado&${q}`); }
        catch (e) {
            if (mia === numeroListado) {
                // El error también queda en la tabla: nunca se muestran filas de una consulta anterior
                filasListado = [];
                mensaje(e.message, false);
                $('listadoResumen').textContent = '';
                listadoMensajeTabla(`<i class="fa-solid fa-triangle-exclamation"></i>
                    No se pudo cargar el listado: ${esc(e.message)}`, true);
            }
            return;
        }
        if (mia !== numeroListado) return;           // llegó una consulta más nueva

        filasListado = filas;
        paginaListado = 1;
        dibujarListado();
    }

    // Filtros de estado (inscripción y materia) sobre lo ya consultado
    function filasFiltradas() {
        const ei = $('cboEstadoInscListado').value, em = $('cboEstadoMatListado').value;
        return filasListado.filter(f => (!ei || f.estadoInscripcion === ei) && (!em || f.estadoMateria === em));
    }

    function dibujarListado() {
        const filas = filasFiltradas();
        if (filas.length === 0) {
            listadoMensajeTabla(`<i class="fa-regular fa-folder-open"></i>
                ${filasListado.length === 0 ? 'No hay inscriptos con estos filtros.'
                                            : 'Ningún registro tiene el estado elegido.'}`);
            $('listadoResumen').textContent = '';
            return;
        }

        const paginas = Math.ceil(filas.length / POR_PAGINA);
        paginaListado = Math.min(Math.max(paginaListado, 1), paginas);
        const desde = (paginaListado - 1) * POR_PAGINA;
        const hasta = Math.min(desde + POR_PAGINA, filas.length);

        $('cuerpoListado').innerHTML = filas.slice(desde, hasta).map(f => `<tr>
            <td><strong>${esc(f.estudiante)}</strong><small>CI ${esc(f.documento)}</small></td>
            <td>${esc(f.carrera ?? 'Sin carrera')}</td>
            <td class="c">${esc(f.semestre)}°</td>
            <td>${esc(f.materia)}<small>Sección ${esc(f.seccion)}</small></td>
            <td>${esc(f.profesor)}</td>
            <td>${chip(f.estadoInscripcion)}</td>
            <td>${chip(f.estadoMateria)}</td>
            <td class="c nota ${f.notaFinal == null ? '' : (f.estadoMateria === 'APROBADA' ? 'aca-nota-ok' : 'aca-nota-mal')}">
                ${f.notaFinal == null ? '—' : fmt(Number(f.notaFinal))}${parciales(f)}</td>
        </tr>`).join('');

        const cuenta = e => filas.filter(f => f.estadoMateria === e).length;
        $('listadoResumen').innerHTML =
            `<strong>${filas.length}</strong> registro${filas.length === 1 ? '' : 's'} · ${esc(periodoTxt())}` +
            ` <span class="aca-stat cur">${cuenta('CURSANDO')} cursando</span>` +
            ` <span class="aca-stat apr">${cuenta('APROBADA')} aprobados</span>` +
            ` <span class="aca-stat rep">${cuenta('REPROBADA')} reprobados</span>`;

        // Paginación: Primero · Anterior · Página N de M · Siguiente · Último
        $('listadoPaginador').hidden = false;
        $('listadoRango').textContent = `Mostrando del ${desde + 1} al ${hasta} de ${filas.length}`;
        $('listadoPagina').textContent = `Página ${paginaListado} de ${paginas}`;
        $('btnPagPrimero').disabled = $('btnPagAnterior').disabled = paginaListado === 1;
        $('btnPagSiguiente').disabled = $('btnPagUltimo').disabled = paginaListado === paginas;
    }

    function irPagina(n) {
        paginaListado = n;
        dibujarListado();
        $('cuerpoListado').closest('.aca-scroll').scrollTop = 0;
    }
    const totalPaginasListado = () => Math.max(1, Math.ceil(filasFiltradas().length / POR_PAGINA));
    $('btnPagPrimero').addEventListener('click', () => irPagina(1));
    $('btnPagAnterior').addEventListener('click', () => irPagina(paginaListado - 1));
    $('btnPagSiguiente').addEventListener('click', () => irPagina(paginaListado + 1));
    $('btnPagUltimo').addEventListener('click', () => irPagina(totalPaginasListado()));
    ['cboEstadoInscListado', 'cboEstadoMatListado'].forEach(id =>
        $(id).addEventListener('change', () => { paginaListado = 1; dibujarListado(); }));

    // P1 · P2 · P3 · Final debajo de la nota (solo si hay algo cargado)
    function parciales(f) {
        const v = [f.parcial1, f.parcial2, f.parcial3, f.examenFinal];
        if (v.every(x => x == null)) return '';
        const t = x => x == null ? '–' : fmt(Number(x));
        return `<small class="aca-parciales" title="1.er parcial · 2.º parcial · 3.er parcial · examen final">` +
               `P1 ${t(v[0])} · P2 ${t(v[1])} · P3 ${t(v[2])} · EF ${t(v[3])}</small>`;
    }

    let esperaTexto;
    $('txtListado').addEventListener('input', () => { clearTimeout(esperaTexto); esperaTexto = setTimeout(listar, 350); });
    $('cboMateriaListado').addEventListener('change', listar);

    // ====================================================================
    //  MODO 2 · INSCRIBIR (solo administrador)
    // ====================================================================
    let esperaBusqueda;
    let numeroBusqueda = 0;
    const idCarreraFiltro = () => $('cboCarrera').value;

    // Con carrera elegida se puede buscar sin texto; sin carrera hacen falta 2 letras
    const puedeBuscar = termino => termino.length >= 2 || idCarreraFiltro() !== '';

    function vaciarOfertas(texto) {
        $('cuerpoOfertas').innerHTML = `<tr><td colspan="8" class="aca-vacio"><i class="fa-regular fa-user"></i>${esc(texto)}</td></tr>`;
    }

    function limpiarEstudiante() {
        $('idEstudiante').value = '';
        $('btnVerMaterias').disabled = true;
        seleccion.clear();
        ofertasInsc = [];
        $('insCabecera').textContent = '';
        $('insContador').textContent = '';
        vaciarOfertas('Elija un estudiante y presione «Ver materias».');
        actualizarResumenInsc();
    }

    $('txtEstudiante').addEventListener('input', e => {
        limpiarEstudiante();
        clearTimeout(esperaBusqueda);
        const termino = e.target.value.trim();
        if (!puedeBuscar(termino)) { ocultarSugerencias(); return; }
        esperaBusqueda = setTimeout(() => buscarEstudiante(termino), 300);
    });

    // Con carrera elegida, al entrar al campo se listan sus estudiantes
    $('txtEstudiante').addEventListener('focus', () => {
        if ($('idEstudiante').value) return;
        const termino = $('txtEstudiante').value.trim();
        if (puedeBuscar(termino)) buscarEstudiante(termino);
    });

    function alCambiarCarreraInscribir() {
        // Si el estudiante elegido no es de la carrera nueva, se descarta
        if ($('idEstudiante').value && idCarreraFiltro() !== '' &&
            idCarreraFiltro() !== $('idEstudiante').dataset.carrera) {
            $('txtEstudiante').value = '';
            limpiarEstudiante();
        }
        const termino = $('txtEstudiante').value.trim();
        if (!$('idEstudiante').value && puedeBuscar(termino)) buscarEstudiante(termino);
        else if (!$('idEstudiante').value) ocultarSugerencias();
    }

    async function buscarEstudiante(termino) {
        const mia = ++numeroBusqueda;
        const carrera = idCarreraFiltro();
        let lista;
        try {
            lista = await pedirJson(`${ctx}/inscripciones?accion=buscarEstudiante&termino=${encodeURIComponent(termino)}` +
                (carrera ? `&idCarrera=${encodeURIComponent(carrera)}` : ''), {}, 15);
        } catch (e) { mensaje(e.message, false); return; }
        if (mia !== numeroBusqueda) return;      // llegó una búsqueda más nueva

        const ul = $('lstSugerencias');
        ul.innerHTML = lista.length === 0
            ? '<li><small>Sin resultados</small></li>'
            : lista.map(e => `<li data-id="${e.idEstudiante}" data-nombre="${esc(e.nombre)}"
                    data-carrera="${e.idCarrera ?? ''}">
                    ${esc(e.nombre)} <small>· CI ${esc(e.documento)}
                    ${carrera ? '' : '· ' + esc(e.carrera ?? 'Sin carrera')}
                    · ${esc(e.estado)}</small></li>`).join('');
        ul.style.display = 'block';
    }

    $('lstSugerencias').addEventListener('click', e => {
        const li = e.target.closest('li[data-id]');
        if (!li) return;
        numeroBusqueda++;                // ignora una búsqueda que aún esté en curso
        seleccion.clear();
        $('idEstudiante').value = li.dataset.id;
        $('idEstudiante').dataset.carrera = li.dataset.carrera;
        $('txtEstudiante').value = li.dataset.nombre;
        if (li.dataset.carrera) { $('cboCarrera').value = li.dataset.carrera; tomarFoto(); }  // la carrera queda la del estudiante
        $('btnVerMaterias').disabled = false;
        ocultarSugerencias();
    });

    function ocultarSugerencias() { $('lstSugerencias').style.display = 'none'; }
    document.addEventListener('click', e => { if (!e.target.closest('.aca-buscador')) ocultarSugerencias(); });

    $('btnVerMaterias').addEventListener('click', () => cargarOfertas());

    async function cargarOfertas(conMensaje = true) {
        if (conMensaje) mensaje('');
        const idEst = $('idEstudiante').value, idPer = periodoId();
        if (!idEst) { mensaje('Seleccione un estudiante.', false); return; }
        if (!idPer) { mensaje('No hay un período académico cargado para el año elegido.', false); return; }

        let data;
        carga(true, 'Cargando materias...');
        try { data = await pedirJson(`${ctx}/inscripciones?accion=ofertas&idEstudiante=${idEst}&idPeriodo=${idPer}`); }
        catch (e) { mensaje(e.message, false); return; }
        finally { carga(false); }

        $('insCabecera').textContent =
            `${data.estudiante.nombre} — ${data.estudiante.carrera} — ${data.periodo.descripcion}`;
        ofertasInsc = data.ofertas;
        // Solo se conservan las tildadas que siguen siendo inscribibles
        seleccion = new Set([...seleccion].filter(id =>
            ofertasInsc.some(o => o.id_oferta === id && o.puede_inscribirse)));
        dibujarOfertas();
    }

    function ofertasVisibles() {
        const sem = $('cboSemestre').value;
        return sem === '' ? ofertasInsc : ofertasInsc.filter(o => String(o.semestre) === sem);
    }

    function dibujarOfertas() {
        if (!$('idEstudiante').value) { actualizarResumenInsc(); return; }
        const visibles = ofertasVisibles();
        const sem = $('cboSemestre').value;

        if (ofertasInsc.length === 0) {
            vaciarOfertas('No hay materias ofertadas para su plan en este período.');
            $('insContador').textContent = '';
        } else if (visibles.length === 0) {
            vaciarOfertas(`No hay materias ofertadas del ${sem}° semestre en este período.`);
            $('insContador').textContent = `Mostrando 0 de ${ofertasInsc.length} materias ofertadas.`;
        } else {
            $('cuerpoOfertas').innerHTML = visibles.map(filaOferta).join('');
            $('insContador').textContent = sem === ''
                ? `${ofertasInsc.length} materias ofertadas.`
                : `Mostrando ${visibles.length} de ${ofertasInsc.length} materias ofertadas (${sem}° semestre).`;
        }
        actualizarResumenInsc();
    }

    function filaOferta(o) {
        const correlativas = o.correlativas.length === 0 ? '—' :
            o.correlativas.map(c => `<span class="aca-corr ${c.cumplida ? 'ok' : 'pen'}"
                title="${esc(estadoTxt(c.estado))}">${esc(c.materia)}</span>`).join('');
        return `<tr class="${o.puede_inscribirse ? '' : 'bloqueada'}">
            <td class="c"><input type="checkbox" value="${o.id_oferta}"
                ${seleccion.has(o.id_oferta) ? 'checked' : ''} ${o.puede_inscribirse ? '' : 'disabled'}></td>
            <td class="c">${o.semestre}</td>
            <td>${esc(o.materia)}</td>
            <td class="c">${esc(o.seccion)}</td>
            <td>${esc(o.profesor)}</td>
            <td class="c">${o.cupos_disponibles}/${o.cupo}</td>
            <td>${correlativas}</td>
            <td>${esc(situacionOferta(o))}</td>
        </tr>`;
    }

    // Columna «Situación». Si lo que bloquea son correlativas sin aprobar se dice solo
    // «Correlativa pendiente»: cuáles son ya se ve en la columna «Correlativas» (en rojo).
    function situacionOferta(o) {
        if (o.puede_inscribirse) return 'Habilitada';
        const motivo = o.motivo ?? '';
        if (/^Correlativas? pendientes?/i.test(motivo)) return 'Correlativa pendiente';
        return motivo || 'No habilitada';
    }

    // La selección vive en «seleccion» (no en el DOM): así no se pierde al cambiar de semestre
    $('cuerpoOfertas').addEventListener('change', e => {
        const chk = e.target.closest('input[type=checkbox]');
        if (!chk) return;
        const id = Number(chk.value);
        if (chk.checked) seleccion.add(id); else seleccion.delete(id);
        actualizarResumenInsc();
    });

    const seleccionadas = () => ofertasInsc.filter(o => seleccion.has(o.id_oferta));

    function actualizarResumenInsc() {
        const sel = seleccionadas();
        const creditos = sel.reduce((t, o) => t + Number(o.creditos), 0);
        const visibles = new Set(ofertasVisibles().map(o => o.id_oferta));
        const ocultas = sel.filter(o => !visibles.has(o.id_oferta)).length;
        $('insResumen').textContent = `${sel.length} materias seleccionadas · ${creditos} créditos` +
            (ocultas > 0 ? ` (${ocultas} de otros semestres)` : '');
        $('btnInscribir').disabled = ocupado || sel.length === 0;
    }

    $('btnInscribir').addEventListener('click', async () => {
        if (ocupado) return;
        const sel = seleccionadas();
        if (sel.length === 0) return;
        if (!confirm('¿Registrar la inscripción de ' + $('txtEstudiante').value + ' en:\n\n- ' +
                     sel.map(o => o.materia).join('\n- ') +
                     '\n\nQuedará PENDIENTE hasta que se confirme en «Confirmar inscripciones».')) return;

        const solicitud = {
            id_estudiante: Number($('idEstudiante').value),
            id_periodo:    Number(periodoId()),
            ofertas:       sel.map(o => o.id_oferta)
        };
        $('btnInscribir').disabled = true;
        carga(true, 'Registrando inscripción...');
        let data = null;
        try {
            data = await pedirJson(`${ctx}/inscripciones?accion=registrar`, {
                method: 'POST', headers: cabecerasJson('inscribir'), body: JSON.stringify(solicitud) }, 30);
        } catch (e) { mensaje(e.message, false); }
        finally { carga(false); actualizarResumenInsc(); }

        if (data) {
            // Se recarga la tabla (cupos y estados nuevos) y luego se muestra el éxito
            await cargarOfertas(false);
            mensaje(`${data.mensaje} N.º de inscripción: ${data.id_inscripcion}.`, true);
            actualizarBadge();
        }
    });

    // ====================================================================
    //  MODO 3 · CONFIRMAR INSCRIPCIONES (solo administrador)
    //  PENDIENTE -> CONFIRMADA | ANULADA. Se muestran las correlativas de cada
    //  materia con la nota con que se aprobaron, para decidir.
    // ====================================================================
    let numeroRevision = 0;

    function consultaRevision() {
        const q = consultaComun();
        q.set('estado', $('cboEstadoRevision').value);
        const texto = $('txtRevision').value.trim();
        if (texto) q.set('texto', texto);
        return q;
    }

    async function cargarRevision() {
        const mia = ++numeroRevision;
        const cuerpo = $('cuerpoRevision');
        $('revResumen').textContent = 'Consultando...';
        cuerpo.innerHTML = '<tr><td colspan="5" class="aca-vacio">Buscando inscripciones...</td></tr>';
        let lista;
        try { lista = await pedirJson(`${ctx}/inscripciones?accion=revision&${consultaRevision()}`); }
        catch (e) {
            if (mia === numeroRevision) {
                mensaje(e.message, false);
                $('revResumen').textContent = '';
                // El error también queda en la tabla, para que nunca se vea vacía sin explicación
                cuerpo.innerHTML = `<tr><td colspan="5" class="aca-vacio aca-error">
                    <i class="fa-solid fa-triangle-exclamation"></i> No se pudieron cargar las inscripciones: ${esc(e.message)}</td></tr>`;
            }
            return;
        }
        if (mia !== numeroRevision) return;

        if (lista.length === 0) {
            const est = $('cboEstadoRevision').selectedOptions[0].textContent.toLowerCase();
            cuerpo.innerHTML = `<tr><td colspan="5" class="aca-vacio"><i class="fa-regular fa-circle-check"></i>
                No hay inscripciones ${$('cboEstadoRevision').value ? esc(est) : ''} con estos filtros.</td></tr>`;
            $('revResumen').textContent = '';
            return;
        }
        cuerpo.innerHTML = lista.map(filaRevision).join('');
        const pend = lista.filter(i => i.estado === 'PENDIENTE').length;
        $('revResumen').innerHTML = `<strong>${lista.length}</strong> inscripci${lista.length === 1 ? 'ón' : 'ones'}` +
            ` · ${esc(periodoTxt())}` + (pend ? ` <span class="aca-stat cur">${pend} pendiente${pend === 1 ? '' : 's'}</span>` : '');
    }

    // Correlativas: "Materia — aprobada con 81,00 | Otra — NO aprobada"
    function correlativasHtml(texto) {
        if (!texto) return '<small>Sin correlativas</small>';
        return '<small>Correlativas: ' + texto.split(' | ').map(c =>
            `<span class="${c.includes('NO aprobada') ? 'corr-no' : 'corr-si'}">${esc(c)}</span>`).join(' · ') + '</small>';
    }

    const faltaCorrelativa = ins => ins.materias.some(m => (m.correlativas || '').includes('NO aprobada'));

    function filaRevision(ins) {
        const materias = ins.materias.map(m => `<li>
                ${esc(m.semestre)}° · <strong>${esc(m.materia)}</strong> (secc. ${esc(m.seccion)}) ${chip(m.estado)}
                ${correlativasHtml(m.correlativas)}</li>`).join('');
        const creditos = ins.materias.filter(m => m.estado !== 'RETIRADA').reduce((t, m) => t + Number(m.creditos), 0);
        let acciones = '—';
        if (ins.estado === 'PENDIENTE') {
            acciones = `<div class="aca-acciones">
                <button type="button" class="aca-btn aca-btn-chico aca-btn-verde" data-accion="CONFIRMADA" data-id="${ins.idInscripcion}">
                    <i class="fa-solid fa-check"></i> Confirmar</button>
                <button type="button" class="aca-btn aca-btn-chico aca-btn-rojo" data-accion="ANULADA" data-id="${ins.idInscripcion}"
                    ${ins.tieneNotas ? 'disabled title="Tiene calificaciones cargadas: no se puede anular"' : ''}>
                    <i class="fa-solid fa-ban"></i> Anular</button></div>`;
        }
        return `<tr>
            <td><strong>${esc(ins.estudiante)}</strong><small>CI ${esc(ins.documento)} · ${esc(ins.carrera ?? 'Sin carrera')}</small></td>
            <td>N.º ${esc(ins.idInscripcion)}<small>${esc(ins.fecha)} · ${esc(ins.periodo)}</small>
                <small>${ins.materias.length} materia${ins.materias.length === 1 ? '' : 's'} · ${creditos} créditos</small></td>
            <td><ul class="aca-materias">${materias}</ul>
                ${ins.estado === 'PENDIENTE' && faltaCorrelativa(ins)
                    ? '<small class="corr-no"><i class="fa-solid fa-triangle-exclamation"></i> Hay correlativas sin aprobar.</small>' : ''}</td>
            <td class="c">${chip(ins.estado)}</td>
            <td class="c">${acciones}</td>
        </tr>`;
    }

    if ($('cuerpoRevision')) {
        $('cuerpoRevision').addEventListener('click', async e => {
            const b = e.target.closest('button[data-accion]');
            if (!b || ocupado) return;
            const id = Number(b.dataset.id);
            const fila = b.closest('tr');
            const nombre = fila.querySelector('strong').textContent;
            const aviso = fila.querySelector('.corr-no i') ? '\n\nATENCIÓN: hay correlativas sin aprobar.' : '';
            const pregunta = b.dataset.accion === 'CONFIRMADA'
                ? `¿Confirmar la inscripción N.º ${id} de ${nombre}?${aviso}`
                : `¿Anular la inscripción N.º ${id} de ${nombre}?\n\nSus materias pasan a RETIRADO y se liberan los cupos.`;
            if (!confirm(pregunta)) return;

            carga(true, b.dataset.accion === 'CONFIRMADA' ? 'Confirmando...' : 'Anulando...');
            let data = null;
            try {
                data = await pedirJson(`${ctx}/inscripciones?accion=estado`, {
                    method: 'POST', headers: cabecerasJson('confirmar'),
                    body: JSON.stringify({ id_inscripcion: id, estado: b.dataset.accion }) }, 30);
            } catch (err) { mensaje(err.message, false); }
            finally { carga(false); }

            if (data) {
                await cargarRevision();
                actualizarBadge();
                mensaje(data.mensaje, true);
            }
        });
        $('cboEstadoRevision').addEventListener('change', () => { mensaje(''); cargarRevision(); });
        $('btnBuscarRevision').addEventListener('click', () => { mensaje(''); cargarRevision(); });
        $('txtRevision').addEventListener('keydown', e => {
            if (e.key === 'Enter') { e.preventDefault(); mensaje(''); cargarRevision(); }
        });
        let esperaRevision;
        $('txtRevision').addEventListener('input', () => { clearTimeout(esperaRevision); esperaRevision = setTimeout(cargarRevision, 350); });
    }

    // Cantidad de inscripciones PENDIENTES del período (en la pestaña)
    async function actualizarBadge() {
        const badge = $('badgePendientes');
        if (!badge || !periodoId()) { if (badge) badge.hidden = true; return; }
        try {
            const lista = await pedirJson(`${ctx}/inscripciones?accion=revision&idPeriodo=${periodoId()}&estado=PENDIENTE`, {}, 15);
            badge.textContent = lista.length;
            badge.hidden = lista.length === 0;
        } catch { badge.hidden = true; }
    }

    // ====================================================================
    //  MODO 4 · CALIFICAR (docente y administrador)
    //  1.er parcial 10 · 2.º 30 · 3.º 30 · final 30 = 100 · aprueba con 70
    //  Proceso opcional por parcial · el final se habilita con 60 en los parciales
    // ====================================================================
    const MAX_PARCIAL = { 1: 10, 2: 30, 3: 30 };
    const MAX_FINAL = 30;
    const MAX_PARCIALES = 70;

    function actualizarBotonesCal() {
        $('btnRecargarNotas').disabled = !$('cboMateriaCalificar').value && !calPorEstudiante();
        $('btnCalQuitar').disabled = !calPorEstudiante();
    }

    $('cboMateriaCalificar').addEventListener('change', () => {
        if (sucio && !confirm('Hay notas sin guardar. ¿Descartarlas y cargar otra materia?')) {
            $('cboMateriaCalificar').value = materiaCalPrevia;
            return;
        }
        materiaCalPrevia = $('cboMateriaCalificar').value;
        actualizarBotonesCal();
        // Con estudiante elegido el combo solo filtra sus materias (no hace falta volver a consultar)
        if (calPorEstudiante()) { if (datosEst) dibujarNotasEstudiante(); else cargarCalEstudiante(); }
        else if ($('cboMateriaCalificar').value) cargarCalificaciones();
        else limpiarCalificaciones();
    });
    $('btnRecargarNotas').addEventListener('click', () => {
        if (sucio && !confirm('Hay notas sin guardar. ¿Descartarlas y cargar de nuevo?')) return;
        if (calPorEstudiante()) cargarCalEstudiante(); else cargarCalificaciones();
    });

    function limpiarCalificaciones() {
        datosCal = null; datosEst = null; sucio = false;
        $('calCabecera').textContent = '';
        ['panelProceso', 'calReglas', 'tablaNotas', 'calBarra'].forEach(i => $(i).hidden = true);
    }

    async function cargarCalificaciones() {
        const id = $('cboMateriaCalificar').value;
        if (!id) return;
        mensaje('');
        carga(true, 'Cargando estudiantes...');
        try {
            datosCal = await pedirJson(`${ctx}/calificaciones?accion=oferta&idOferta=${encodeURIComponent(id)}`);
            dibujarNotas();
        } catch (e) { limpiarCalificaciones(); mensaje(e.message, false); }
        finally { carga(false); }
    }

    // Columnas de la grilla según el proceso configurado
    function columnas(o) {
        const cols = [];
        [1, 2, 3].forEach(p => {
            const proc = Number(o['proceso_p' + p]) || 0;
            if (proc > 0) cols.push({ clave: `p${p}_proceso`, grupo: p, etq: 'Proceso', max: proc });
            cols.push({ clave: `p${p}_examen`, grupo: p, etq: 'Examen', max: MAX_PARCIAL[p] - proc });
        });
        cols.push({ clave: 'examen_final', grupo: 4, etq: 'Examen final', max: MAX_FINAL });
        return cols;
    }

    function dibujarNotas() {
        const o = datosCal.oferta;
        const editable = !!o.editable;
        sucio = false;

        $('calCabecera').textContent = `${o.materia} (sección ${o.seccion}) · ${o.carrera} · ${o.periodo} · ` +
            `Profesor: ${o.profesor}` + (editable ? '' : ' · SOLO CONSULTA (período no abierto)');

        $('panelProceso').hidden = false;
        $('calReglas').hidden = false;
        $('cfgP1').value = o.proceso_p1; $('cfgP2').value = o.proceso_p2; $('cfgP3').value = o.proceso_p3;
        ['cfgP1', 'cfgP2', 'cfgP3', 'btnConfig'].forEach(i => $(i).disabled = !editable);

        const cols = columnas(o);
        let fila1 = '<tr><th rowspan="2" class="izq">Estudiante</th><th rowspan="2">Documento</th>';
        [1, 2, 3].forEach(p => {
            const n = cols.filter(c => c.grupo === p).length;
            fila1 += `<th colspan="${n}">${p}.º parcial (${MAX_PARCIAL[p]})</th>`;
        });
        fila1 += `<th rowspan="2">Parciales (${MAX_PARCIALES})</th><th rowspan="2">Examen final (${MAX_FINAL})</th>` +
                 '<th rowspan="2">Total</th><th rowspan="2">Estado</th></tr>';
        let fila2 = '<tr class="sub">';
        cols.filter(c => c.grupo !== 4).forEach(c => { fila2 += `<th>${c.etq} (${fmt(c.max)})</th>`; });
        $('encabezadoNotas').innerHTML = fila1 + fila2 + '</tr>';

        const cuerpo = $('cuerpoNotas');
        cuerpo.innerHTML = '';
        const estudiantes = (datosCal.estudiantes || []).slice().sort((a, b) => a.nombre.localeCompare(b.nombre, 'es'));
        if (estudiantes.length === 0) {
            cuerpo.innerHTML = `<tr><td colspan="${cols.length + 6}" class="aca-vacio"><i class="fa-regular fa-folder-open"></i>
                No hay estudiantes confirmados en esta materia.</td></tr>`;
        }
        estudiantes.forEach(e => {
            const tr = document.createElement('tr');
            tr.dataset.insc = e.id_inscripcion;
            const tdN = document.createElement('td'); tdN.className = 'izq'; tdN.textContent = e.nombre; tr.appendChild(tdN);
            const tdD = document.createElement('td'); tdD.textContent = e.documento; tr.appendChild(tdD);

            cols.forEach(c => {
                if (c.clave === 'examen_final') {
                    const tdP = document.createElement('td'); tdP.className = 'parciales'; tr.appendChild(tdP);
                }
                const td = document.createElement('td');
                const inp = document.createElement('input');
                inp.type = 'number'; inp.min = 0; inp.max = c.max; inp.step = '0.01';
                inp.dataset.clave = c.clave; inp.disabled = !editable;
                inp.value = (e[c.clave] === null || e[c.clave] === undefined) ? '' : e[c.clave];
                inp.addEventListener('input', () => { sucio = true; recalcular(tr, cols, o); actualizarBotonNotas(); });
                td.appendChild(inp); tr.appendChild(td);
            });
            const tdT = document.createElement('td'); tdT.className = 'total'; tr.appendChild(tdT);
            tr.appendChild(document.createElement('td'));
            cuerpo.appendChild(tr);
            recalcular(tr, cols, o);
        });

        $('tablaNotas').hidden = false;
        $('calBarra').hidden = false;
        actualizarBotonNotas();
    }

    // ---------------- Calificar por estudiante ----------------
    // Una fila por cada materia CONFIRMADA del estudiante en el período. Cada materia tiene su
    // propio proceso configurado: la casilla de proceso aparece solo si esa materia lo usa.
    // Al guardar se envía cada materia modificada al mismo SP de siempre (sp_calificacion_guardar_json),
    // que vuelve a validar permiso, rangos y la regla del examen final.
    async function cargarCalEstudiante() {
        const id = $('idCalEstudiante').value;
        if (!id) return;
        if (!periodoId()) {
            limpiarCalificaciones();
            mensaje('No hay un período académico cargado para el año elegido.', false);
            return;
        }
        mensaje('');
        carga(true, 'Cargando materias del estudiante...');
        try {
            datosEst = await pedirJson(`${ctx}/calificaciones?accion=estudiante&idEstudiante=${encodeURIComponent(id)}` +
                                       `&idPeriodo=${encodeURIComponent(periodoId())}`);
            dibujarNotasEstudiante();
        } catch (e) { limpiarCalificaciones(); mensaje(e.message, false); }
        finally { carga(false); }
    }

    function dibujarNotasEstudiante() {
        if (!datosEst) return;
        sucio = false;
        const e = datosEst.estudiante || {};
        const todas = (datosEst.materias || []).slice()
            .sort((a, b) => Number(a.semestre) - Number(b.semestre) || String(a.materia).localeCompare(String(b.materia), 'es'));
        // El combo de materias ofrece solo las materias del estudiante
        const combo = $('cboMateriaCalificar');
        const previa = combo.value;
        combo.innerHTML = '<option value="">Todas sus materias</option>' + todas.map(m =>
            `<option value="${m.id_oferta}">${esc(m.semestre)}° sem · ${esc(m.materia)} (secc. ${esc(m.seccion)})</option>`).join('');
        combo.value = todas.some(m => String(m.id_oferta) === previa) ? previa : '';
        materiaCalPrevia = combo.value;
        const filtroMateria = combo.value;
        const filtroSem = $('cboSemestre').value;
        const visibles = todas.filter(m => (!filtroMateria || String(m.id_oferta) === filtroMateria) &&
                                           (!filtroSem || String(m.semestre) === filtroSem));

        const pend = Number(datosEst.pendientes) || 0;
        $('calCabecera').textContent = `${e.nombre ?? ''} (CI ${e.documento ?? ''}) · ${e.carrera ?? 'Sin carrera'} · ` +
            `${datosEst.periodo ?? periodoTxt()} · ${todas.length} materia${todas.length === 1 ? '' : 's'} para calificar` +
            (pend ? ` · ${pend} con inscripción PENDIENTE (confírmelas para poder calificarlas)` : '');

        $('panelProceso').hidden = true;      // el proceso se configura por materia (calificar por materia)
        $('calReglas').hidden = false;

        $('encabezadoNotas').innerHTML =
            '<tr><th rowspan="2" class="izq">Materia</th><th rowspan="2">Sem.</th>' +
            [1, 2, 3].map(p => `<th colspan="2">${p}.º parcial (${MAX_PARCIAL[p]})</th>`).join('') +
            `<th rowspan="2">Parciales (${MAX_PARCIALES})</th><th rowspan="2">Examen final (${MAX_FINAL})</th>` +
            '<th rowspan="2">Total</th><th rowspan="2">Estado</th></tr>' +
            '<tr class="sub">' + '<th>Proceso</th><th>Examen</th>'.repeat(3) + '</tr>';

        const cuerpo = $('cuerpoNotas');
        cuerpo.innerHTML = '';
        if (visibles.length === 0) {
            const texto = todas.length === 0
                ? 'El estudiante no tiene materias CONFIRMADAS en este período que usted pueda calificar.'
                : 'El estudiante no está inscripto (o no está confirmado) en la materia o semestre elegido.';
            cuerpo.innerHTML = `<tr><td colspan="12" class="aca-vacio"><i class="fa-regular fa-folder-open"></i>${esc(texto)}</td></tr>`;
        }

        visibles.forEach(m => {
            const o = m;                       // cada materia trae su configuración (proceso, puntajes, editable)
            const editable = !!o.editable;
            const cols = columnas(o);
            const tr = document.createElement('tr');
            tr.dataset.insc = m.id_inscripcion;
            tr.dataset.oferta = m.id_oferta;
            tr.dataset.materia = m.materia;
            if (!editable) tr.classList.add('solo-consulta');

            const tdM = document.createElement('td'); tdM.className = 'izq';
            const fuerte = document.createElement('strong'); fuerte.textContent = m.materia;
            const sub = document.createElement('small');
            sub.textContent = `Sección ${m.seccion} · ${m.profesor ?? ''}`;
            tdM.append(fuerte, sub); tr.appendChild(tdM);
            const tdS = document.createElement('td'); tdS.textContent = `${m.semestre}°`; tr.appendChild(tdS);

            const casilla = c => {
                const td = document.createElement('td');
                const inp = document.createElement('input');
                inp.type = 'number'; inp.min = 0; inp.max = c.max; inp.step = '0.01';
                inp.placeholder = `≤${fmt(c.max)}`; inp.title = `Máximo ${fmt(c.max)}`;
                inp.dataset.clave = c.clave; inp.disabled = !editable;
                inp.value = (m[c.clave] === null || m[c.clave] === undefined) ? '' : m[c.clave];
                inp.addEventListener('input', () => {
                    sucio = true; tr.dataset.cambio = '1';
                    recalcular(tr, cols, o); actualizarBotonNotas();
                });
                td.appendChild(inp);
                return td;
            };
            [1, 2, 3].forEach(p => {
                const proc = cols.find(c => c.clave === `p${p}_proceso`);
                if (proc) tr.appendChild(casilla(proc));
                else { const na = document.createElement('td'); na.className = 'na'; na.textContent = '—';
                       na.title = 'Esta materia no usa proceso en este parcial'; tr.appendChild(na); }
                tr.appendChild(casilla(cols.find(c => c.clave === `p${p}_examen`)));
            });
            const tdP = document.createElement('td'); tdP.className = 'parciales'; tr.appendChild(tdP);
            tr.appendChild(casilla(cols.find(c => c.clave === 'examen_final')));
            const tdT = document.createElement('td'); tdT.className = 'total'; tr.appendChild(tdT);
            tr.appendChild(document.createElement('td'));
            cuerpo.appendChild(tr);
            recalcular(tr, cols, o);
        });

        $('tablaNotas').hidden = false;
        $('calBarra').hidden = false;
        actualizarBotonNotas();
    }

    // Guarda solo las materias modificadas, una por una (el SP trabaja por materia)
    async function guardarNotasEstudiante() {
        const filas = [...$('cuerpoNotas').querySelectorAll('tr[data-insc][data-cambio="1"]')];
        if (filas.length === 0) return;
        carga(true, 'Guardando notas...');
        let guardadas = 0, error = null;
        try {
            for (const tr of filas) {
                const f = { id_inscripcion: Number(tr.dataset.insc), p1_proceso: null, p1_examen: null, p2_proceso: null,
                            p2_examen: null, p3_proceso: null, p3_examen: null, examen_final: null };
                tr.querySelectorAll('input').forEach(i => { f[i.dataset.clave] = num(i.value); });
                try {
                    await pedirJson(`${ctx}/calificaciones?accion=guardar`, {
                        method: 'POST', headers: cabecerasJson('calificar'),
                        body: JSON.stringify({ id_oferta: Number(tr.dataset.oferta), notas: [f] })
                    });
                    delete tr.dataset.cambio;
                    guardadas++;
                } catch (e) { error = `${tr.dataset.materia}: ${e.message}`; break; }
            }
            if (error) {
                // Se conserva la grilla: las materias que faltan siguen marcadas como modificadas
                mensaje(error + (guardadas ? ` (Se guardaron ${guardadas} materia${guardadas === 1 ? '' : 's'} antes del error.)` : ''), false);
                sucio = $('cuerpoNotas').querySelector('tr[data-cambio="1"]') !== null;
                actualizarBotonNotas();
                return;
            }
            // Se vuelve a leer para mostrar lo que quedó registrado (estado y nota final)
            datosEst = await pedirJson(`${ctx}/calificaciones?accion=estudiante&idEstudiante=` +
                `${encodeURIComponent($('idCalEstudiante').value)}&idPeriodo=${encodeURIComponent(periodoId())}`);
            dibujarNotasEstudiante();
            mensaje(`Notas guardadas correctamente en ${guardadas} materia${guardadas === 1 ? '' : 's'}.`, true);
        } catch (e) { mensaje(e.message, false); actualizarBotonNotas(); }
        finally { carga(false); }
    }

    // ---- Buscador de estudiantes del modo calificar (mismo servicio que el del plan) ----
    function quitarEstudianteCal() {
        $('idCalEstudiante').value = '';
        $('idCalEstudiante').dataset.carrera = '';
        $('idCalEstudiante').dataset.nombre = '';
        $('lstCalSugerencias').style.display = 'none';
        datosEst = null;
        actualizarBotonesCal();
    }

    let esperaCal;
    let numeroBusquedaCal = 0;
    const puedeBuscarCal = t => t.length >= 2 || $('cboCarrera').value !== '';

    async function buscarEstudianteCal(termino) {
        const mia = ++numeroBusquedaCal;
        const carrera = $('cboCarrera').value;
        let lista;
        try {
            lista = await pedirJson(`${url}?accion=estudiantes&termino=${encodeURIComponent(termino)}` +
                (carrera ? `&idCarrera=${encodeURIComponent(carrera)}` : ''), {}, 15);
        } catch (e) { mensaje(e.message, false); return; }
        if (mia !== numeroBusquedaCal) return;
        const ul = $('lstCalSugerencias');
        ul.innerHTML = lista.length === 0
            ? '<li><small>Sin resultados</small></li>'
            : lista.map(e => `<li data-id="${e.idEstudiante}" data-nombre="${esc(e.nombre)}" data-carrera="${e.idCarrera ?? ''}">
                    ${esc(e.nombre)} <small>· CI ${esc(e.documento)}
                    ${carrera ? '' : '· ' + esc(e.carrera ?? 'Sin carrera')} · ${esc(e.estado)}</small></li>`).join('');
        ul.style.display = 'block';
    }

    // Volver a calificar por materia (se quita el estudiante)
    function volverACalificarPorMateria() {
        quitarEstudianteCal();
        refrescar();
    }

    $('txtCalEstudiante').addEventListener('input', ev => {
        if (calPorEstudiante()) {
            if (sucio && !confirm('Hay notas sin guardar. Si cambia de estudiante se perderán. ¿Continuar?')) {
                ev.target.value = $('idCalEstudiante').dataset.nombre || '';
                return;
            }
            sucio = false;
            volverACalificarPorMateria();
        }
        clearTimeout(esperaCal);
        const termino = ev.target.value.trim();
        if (!puedeBuscarCal(termino)) { $('lstCalSugerencias').style.display = 'none'; return; }
        esperaCal = setTimeout(() => buscarEstudianteCal(termino), 300);
    });
    $('txtCalEstudiante').addEventListener('focus', () => {
        if (calPorEstudiante()) return;
        const termino = $('txtCalEstudiante').value.trim();
        if (puedeBuscarCal(termino)) buscarEstudianteCal(termino);
    });
    $('lstCalSugerencias').addEventListener('click', async ev => {
        const li = ev.target.closest('li[data-id]');
        if (!li) return;
        if (sucio && !confirm('Hay notas sin guardar. Si cambia de estudiante se perderán. ¿Continuar?')) return;
        sucio = false;
        numeroBusquedaCal++;
        $('idCalEstudiante').value = li.dataset.id;
        $('idCalEstudiante').dataset.carrera = li.dataset.carrera;
        $('idCalEstudiante').dataset.nombre = li.dataset.nombre;
        $('txtCalEstudiante').value = li.dataset.nombre;
        $('lstCalSugerencias').style.display = 'none';
        // La carrera queda la del estudiante y se muestran todas sus materias
        if (li.dataset.carrera) { $('cboCarrera').value = li.dataset.carrera; tomarFoto(); }
        $('cboMateriaCalificar').value = '';
        actualizarBotonesCal();
        refrescar();
    });
    $('btnCalQuitar').addEventListener('click', () => {
        if (sucio && !confirm('Hay notas sin guardar. Si quita el estudiante se perderán. ¿Continuar?')) return;
        sucio = false;
        $('txtCalEstudiante').value = '';
        volverACalificarPorMateria();
    });
    document.addEventListener('click', ev => {
        if (!ev.target.closest('.aca-buscador')) $('lstCalSugerencias').style.display = 'none';
    });

    // Vista previa del total y del estado (el SP recalcula lo definitivo al guardar).
    // El examen final solo se habilita con los tres parciales cargados y >= 60 puntos entre ellos.
    // «o» es la oferta de la fila (por materia: la elegida; por estudiante: la de cada materia).
    function recalcular(tr, cols, o) {
        const minimo = Number(o.puntaje_aprobacion) || 70;
        const minFinal = Number(o.puntaje_habilita_final) || 60;
        const editable = !!o.editable;

        let parciales = 0, parcialesCompletos = true, hayError = false;
        cols.forEach(c => {
            if (c.clave === 'examen_final') return;
            const inp = tr.querySelector(`input[data-clave="${c.clave}"]`);
            const v = num(inp.value);
            const fuera = v !== null && (isNaN(v) || v < 0 || v > c.max);
            inp.classList.toggle('mal', fuera);
            if (fuera) hayError = true;
            if (v === null) parcialesCompletos = false; else if (!fuera) parciales += v;
        });

        const habilita = parcialesCompletos && !hayError && parciales >= minFinal;
        const inpF = tr.querySelector('input[data-clave="examen_final"]');
        inpF.disabled = !editable || !habilita;
        if (!habilita && !hayError) inpF.value = '';
        inpF.title = habilita ? '' : (parcialesCompletos
            ? `No habilitado: necesita ${fmt(minFinal)} puntos entre los parciales (lleva ${fmt(parciales)}).`
            : `Se habilita al completar los tres parciales con ${fmt(minFinal)} puntos o más.`);
        const vf = habilita ? num(inpF.value) : null;
        const finalFuera = vf !== null && (isNaN(vf) || vf < 0 || vf > MAX_FINAL);
        inpF.classList.toggle('mal', finalFuera);
        if (finalFuera) hayError = true;

        const tdP = tr.querySelector('td.parciales');
        tdP.textContent = fmt(parciales);
        tdP.className = 'parciales' + (parcialesCompletos && !hayError
            ? (parciales >= minFinal ? ' aca-nota-ok' : ' aca-nota-mal') : '');

        const sinFinal = parcialesCompletos && !hayError && parciales < minFinal;   // no rinde el final
        const completa = parcialesCompletos && (sinFinal || (habilita && vf !== null));
        const total = parciales + (habilita && vf !== null && !finalFuera ? vf : 0);

        const tdT = tr.children[tr.children.length - 2];
        const tdE = tr.children[tr.children.length - 1];
        tdT.textContent = fmt(total);
        tdT.className = 'total' + (completa && !hayError ? (total >= minimo ? ' aca-nota-ok' : ' aca-nota-mal') : '');

        let clase = 'cur', texto = 'CURSANDO', nota = '';
        if (hayError) { clase = 'pen'; texto = 'REVISAR NOTAS'; }
        else if (completa) {
            if (total >= minimo) { clase = 'apr'; texto = 'APROBADO'; }
            else { clase = 'rep'; texto = 'REPROBADO'; if (sinFinal) nota = 'sin examen final'; }
        } else if (habilita) { clase = 'conf'; texto = 'RINDE EL FINAL'; }
        tdE.innerHTML = `<span class="aca-chip ${clase}">${texto}</span>` + (nota ? `<span class="aca-sub">${nota}</span>` : '');
    }

    function actualizarBotonNotas() {
        const hayError = $('cuerpoNotas').querySelector('input.mal') !== null;
        const editable = calPorEstudiante()
            ? !!(datosEst && (datosEst.materias || []).some(m => m.editable))
            : !!(datosCal && datosCal.oferta.editable);
        $('btnGuardar').disabled = !(editable && sucio && !hayError);
        $('calResumen').textContent = sucio ? (hayError ? 'Corrija las casillas marcadas.' : 'Hay cambios sin guardar.') : '';
    }

    $('btnConfig').addEventListener('click', async () => {
        if (sucio && !confirm('Hay notas sin guardar que se perderán al cambiar el proceso. ¿Continuar?')) return;
        mensaje('');
        carga(true, 'Guardando proceso...');
        try {
            const r = await pedirJson(`${ctx}/calificaciones?accion=config`, {
                method: 'POST', headers: cabecerasJson('calificar'),
                body: JSON.stringify({
                    id_oferta: datosCal.oferta.id_oferta,
                    proceso_p1: $('cfgP1').value === '' ? null : $('cfgP1').value,
                    proceso_p2: $('cfgP2').value === '' ? null : $('cfgP2').value,
                    proceso_p3: $('cfgP3').value === '' ? null : $('cfgP3').value })
            });
            sucio = false;
            datosCal = await pedirJson(`${ctx}/calificaciones?accion=oferta&idOferta=${datosCal.oferta.id_oferta}`);
            dibujarNotas();
            mensaje(r.mensaje, true);
        } catch (e) { mensaje(e.message, false); }
        finally { carga(false); }
    });

    $('btnGuardar').addEventListener('click', async () => {
        mensaje('');
        if (calPorEstudiante()) { await guardarNotasEstudiante(); return; }
        const notas = [];
        $('cuerpoNotas').querySelectorAll('tr[data-insc]').forEach(tr => {
            const f = { id_inscripcion: Number(tr.dataset.insc), p1_proceso: null, p1_examen: null, p2_proceso: null,
                        p2_examen: null, p3_proceso: null, p3_examen: null, examen_final: null };
            tr.querySelectorAll('input').forEach(i => { f[i.dataset.clave] = num(i.value); });
            notas.push(f);
        });
        carga(true, 'Guardando notas...');
        try {
            const r = await pedirJson(`${ctx}/calificaciones?accion=guardar`, {
                method: 'POST', headers: cabecerasJson('calificar'),
                body: JSON.stringify({ id_oferta: datosCal.oferta.id_oferta, notas })
            });
            // Se vuelve a leer para mostrar lo que quedó registrado
            datosCal = await pedirJson(`${ctx}/calificaciones?accion=oferta&idOferta=${datosCal.oferta.id_oferta}`);
            dibujarNotas();
            mensaje(r.mensaje, true);
        } catch (e) { mensaje(e.message, false); actualizarBotonNotas(); }
        finally { carga(false); }
    });

    // ====================================================================
    //  MODO 5 · PLAN DE ESTUDIO (solo consulta: administrador, docente y estudiante)
    //  Malla del plan VIGENTE de la carrera, agrupada por semestre, con correlativas.
    //  Con un estudiante elegido (o el propio, si la cuenta es de estudiante) se
    //  muestra además su situación en cada materia y el avance.
    //  Qué carrera y qué estudiante puede ver cada usuario lo decide la base.
    // ====================================================================
    const ROL = raiz.dataset.rol;
    const PLAN_BUSCADOR = raiz.dataset.planBuscador === 'true';
    let plan = null;              // { tipo: 'malla'|'avance', info, estudiante, materias }
    let numeroPlan = 0;

    function planVacio(texto, esError = false) {
        plan = null;
        $('planCabecera').textContent = '';
        $('planResumen').textContent = '';
        $('planBarra').hidden = true;
        $('planLeyenda').hidden = true;
        $('planMalla').innerHTML = `<div class="aca-vacio${esError ? ' aca-error' : ''}">
            <i class="fa-solid ${esError ? 'fa-triangle-exclamation' : 'fa-sitemap'}"></i>${esc(texto)}</div>`;
    }

    // Malla de una carrera (la base devuelve una fila por materia, con los datos del plan en cada una)
    async function pedirMalla() {
        const carrera = $('cboCarrera').value;
        const filas = await pedirJson(`${url}?accion=plan${carrera ? '&idCarrera=' + encodeURIComponent(carrera) : ''}`);
        const f = filas[0] || {};
        return { tipo: 'malla', estudiante: null, materias: filas,
                 info: { idPlan: f.idPlan, version: f.version, anioVigencia: f.anioVigencia,
                         idCarrera: f.idCarrera, carrera: f.carrera, duracionAnios: f.duracionAnios } };
    }

    // Avance de un estudiante (sin id = el estudiante de la cuenta)
    async function pedirAvance(idEstudiante) {
        const d = await pedirJson(`${url}?accion=avance${idEstudiante ? '&idEstudiante=' + encodeURIComponent(idEstudiante) : ''}`);
        const e = d.estudiante || {};
        return { tipo: 'avance', estudiante: e, materias: d.materias || [],
                 info: { idPlan: e.idPlan, version: e.version, anioVigencia: e.anioVigencia,
                         idCarrera: e.idCarrera, carrera: e.carrera, duracionAnios: e.duracionAnios } };
    }

    async function cargarPlan() {
        const mia = ++numeroPlan;
        planCompleto = false;                      // cada consulta vuelve a mostrar hasta el semestre actual
        const idEst = PLAN_BUSCADOR ? $('idPlanEstudiante').value : '';
        let datos;
        try {
            if (idEst) {
                datos = await pedirAvance(idEst);
            } else if (ROL === 'ESTUDIANTE') {
                // Cuenta vinculada: su avance. Cuenta general (sin vínculo): solo la malla de la carrera elegida.
                try { datos = await pedirAvance(''); }
                catch { datos = await pedirMalla(); }
            } else if (!$('cboCarrera').value) {
                if (mia === numeroPlan) planVacio('Elija una carrera para ver su plan de estudio, o busque un estudiante para ver su avance.');
                return;
            } else {
                datos = await pedirMalla();
            }
        } catch (e) {
            if (mia === numeroPlan) planVacio(e.message, true);
            return;
        }
        if (mia !== numeroPlan) return;            // llegó una consulta más nueva

        if (datos.materias.length === 0) {
            planVacio('El plan vigente de esta carrera todavía no tiene materias cargadas.');
            return;
        }
        plan = datos;
        // El combo de carrera muestra la carrera del plan que se ve
        if (plan.info.idCarrera) { $('cboCarrera').value = String(plan.info.idCarrera); tomarFoto(); }
        dibujarPlan();
    }

    // Situación de una materia para el estudiante (presentación en masculino, como el resto de la pantalla)
    function situacionPlan(m) {
        switch (m.estado) {
            case 'APROBADA':  return { clase: 'apr', texto: 'APROBADO',  est: 'APROBADA' };
            case 'CURSANDO':  return { clase: 'cur', texto: 'CURSANDO',  est: 'CURSANDO' };
            case 'PENDIENTE': return { clase: 'pen', texto: 'INSCRIPCIÓN PENDIENTE', est: 'PENDIENTE' };
            case 'REPROBADA': return { clase: 'rep', texto: 'REPROBADO', est: 'REPROBADA' };
            default: return m.correlativasPendientes.length === 0
                ? { clase: 'conf', texto: 'HABILITADO',    est: 'HABILITADA' }
                : { clase: 'anu',  texto: 'NO HABILITADO', est: 'BLOQUEADA' };
        }
    }

    function materiaPlanHtml(m, conAvance) {
        const sit = conAvance ? situacionPlan(m) : null;
        const pendientes = new Set(conAvance ? m.correlativasPendientes : []);
        // El color de las correlativas solo importa en las materias que todavía tiene que cursar
        const colorear = conAvance && (m.estado === 'SIN CURSAR' || m.estado === 'REPROBADA');
        const corr = m.correlativas.length === 0 ? '' :
            `<span class="corr">Correlativas: ${m.correlativas.map(c =>
                `<span class="aca-corr ${colorear ? (pendientes.has(c) ? 'pen' : 'ok') : 'neutra'}"
                    title="${colorear ? (pendientes.has(c) ? 'Falta aprobar' : 'Aprobada') : 'Debe estar aprobada para cursar esta materia'}">${esc(c)}</span>`).join('')}</span>`;

        let extra = '';
        if (conAvance && m.notaFinal != null && (m.estado === 'APROBADA' || m.estado === 'REPROBADA')) {
            extra = `<span class="nota ${m.estado === 'APROBADA' ? '' : 'mal'}">Nota ${fmt(Number(m.notaFinal))}</span>` +
                    (m.periodo ? `<span>· ${esc(m.periodo)}</span>` : '');
        } else if (conAvance && m.periodo && (m.estado === 'CURSANDO' || m.estado === 'PENDIENTE')) {
            extra = `<span>${esc(m.periodo)}</span>`;
        }
        if (conAvance && m.estado === 'REPROBADA') {
            extra += m.correlativasPendientes.length === 0 ? '<span>· puede volver a cursarla</span>' : '';
        }
        return `<li class="aca-materia ${sit ? 'est-' + sit.est : ''}">
            <span class="nombre">${esc(m.materia)}</span>
            <span class="datos">
                ${sit ? `<span class="aca-chip ${sit.clase}">${sit.texto}</span>` : ''}
                <span>${esc(m.creditos)} créditos</span>
                ${m.tipo === 'OPTATIVA' ? '<span class="optativa">Optativa</span>' : ''}
                ${extra}
            </span>
            ${corr}
        </li>`;
    }

    function dibujarPlan() {
        if (!plan) return;
        const conAvance = plan.tipo === 'avance';
        const info = plan.info;
        const todas = plan.materias;

        // Un estudiante solo ve su carrera: el combo queda fijo mientras mira su propio plan
        $('cboCarrera').disabled = ROL === 'ESTUDIANTE' && conAvance;

        const e = plan.estudiante;
        $('planCabecera').textContent = `Plan ${info.version ?? ''} · ${info.carrera ?? ''}` +
            (info.anioVigencia ? ` · vigente desde ${info.anioVigencia}` : '') +
            (conAvance && e ? ` — ${e.nombre} (CI ${e.documento}, ingreso ${e.anioIngreso})` : '');

        // Resumen sobre el plan completo (no depende de los filtros de semestre y tipo)
        const creditosPlan = todas.reduce((t, m) => t + Number(m.creditos), 0);
        const optativas = todas.filter(m => m.tipo === 'OPTATIVA').length;
        let resumen = `<strong>${todas.length}</strong> materias · ${creditosPlan} créditos` +
            (optativas ? ` · ${optativas} optativa${optativas === 1 ? '' : 's'}` : '');
        if (conAvance) {
            const aprobadas = todas.filter(m => m.estado === 'APROBADA');
            const creditosApr = aprobadas.reduce((t, m) => t + Number(m.creditos), 0);
            const conNota = aprobadas.filter(m => m.notaFinal != null);
            const promedio = conNota.length ? conNota.reduce((t, m) => t + Number(m.notaFinal), 0) / conNota.length : null;
            const avance = todas.length ? Math.round(aprobadas.length * 1000 / todas.length) / 10 : 0;
            const cuenta = est => todas.filter(m => situacionPlan(m).est === est).length;
            resumen += ` <span class="aca-stat apr">${aprobadas.length} aprobadas · ${creditosApr} créditos</span>` +
                       ` <span class="aca-stat cur">${cuenta('CURSANDO') + cuenta('PENDIENTE')} en curso</span>` +
                       ` <span class="aca-stat">${cuenta('HABILITADA')} habilitadas para cursar</span>` +
                       ` <span class="aca-stat">Avance ${fmt(avance)} %</span>` +
                       (promedio != null ? ` <span class="aca-stat">Promedio ${fmt(promedio)}</span>` : '');
            $('planBarraRelleno').style.width = `${avance}%`;
            $('planBarra').title = `${aprobadas.length} de ${todas.length} materias aprobadas`;
        }
        $('planResumen').innerHTML = resumen;
        $('planBarra').hidden = !conAvance;
        $('planLeyenda').hidden = !conAvance;

        // Malla: todos los semestres de la carrera (aunque no tengan materias cargadas).
        // Con un estudiante: solo hasta su semestre actual (resaltado), salvo «Ver el plan completo»
        // o un semestre elegido en el filtro.
        const tipo = $('cboPlanTipo') ? $('cboPlanTipo').value : '';
        const semFiltro = $('cboSemestre').value;
        const totalSem = Math.max(Number(info.duracionAnios) * 2 || 0, ...todas.map(m => Number(m.semestre)));
        const actual = conAvance ? semestreActual(todas, totalSem) : null;
        const hastaSem = conAvance && !planCompleto && !semFiltro ? actual : totalSem;
        $('btnPlanCompleto').textContent = planCompleto ? 'Ver solo hasta el semestre actual' : 'Ver el plan completo';
        $('btnPlanCompleto').hidden = !conAvance || actual >= totalSem;
        if (conAvance) {
            $('planResumen').insertAdjacentHTML('beforeend',
                ` <span class="aca-stat aca-chip-actual">Semestre actual: ${actual}.º</span>`);
        }
        const tarjetas = [];
        for (let s = 1; s <= hastaSem; s++) {
            if (semFiltro && String(s) !== semFiltro) continue;
            const delSem = todas.filter(m => Number(m.semestre) === s);
            const visibles = delSem.filter(m => !tipo || m.tipo === tipo);
            const creditos = delSem.reduce((t, m) => t + Number(m.creditos), 0);
            let sub = `${delSem.length} materia${delSem.length === 1 ? '' : 's'} · ${creditos} cr.`;
            if (conAvance && delSem.length) {
                sub = `${delSem.filter(m => m.estado === 'APROBADA').length}/${delSem.length} aprobadas · ${creditos} cr.`;
            }
            const cuerpo = visibles.length
                ? visibles.map(m => materiaPlanHtml(m, conAvance)).join('')
                : `<li class="aca-materia"><small>${delSem.length ? 'No hay materias de este tipo.' : 'Sin materias cargadas en este semestre.'}</small></li>`;
            const esActual = s === actual;
            tarjetas.push(`<article class="aca-semestre${esActual ? ' actual' : ''}">
                <h3><span>${s}.º semestre${esActual ? '<span class="aca-etq-actual">ACTUAL</span>' : ''}</span>
                    <small>${sub}</small></h3>
                <ul>${cuerpo}</ul></article>`);
        }
        $('planMalla').innerHTML = tarjetas.length ? tarjetas.join('')
            : `<div class="aca-vacio"><i class="fa-regular fa-folder-open"></i>El plan no tiene el ${esc(semFiltro)}.º semestre.</div>`;
    }

    // Semestre en el que se encuentra el estudiante, según su situación en el plan:
    //   1) Con materias en curso (CURSANDO o inscripción PENDIENTE): el mayor semestre de esas materias.
    //   2) Sin materias en curso pero con materias ya cursadas (aprobadas o reprobadas): el mayor semestre
    //      cursado; si ya aprobó todas las materias de ese semestre, el siguiente.
    //   3) Sin nada cursado: el 1.er semestre.
    function semestreActual(todas, totalSem) {
        const maxSem = lista => Math.max(...lista.map(m => Number(m.semestre)));
        const enCurso = todas.filter(m => m.estado === 'CURSANDO' || m.estado === 'PENDIENTE');
        if (enCurso.length) return maxSem(enCurso);
        const cursadas = todas.filter(m => m.estado === 'APROBADA' || m.estado === 'REPROBADA');
        if (cursadas.length === 0) return 1;
        const ultimo = maxSem(cursadas);
        const completo = todas.filter(m => Number(m.semestre) === ultimo).every(m => m.estado === 'APROBADA');
        return completo ? Math.min(ultimo + 1, totalSem) : ultimo;
    }

    $('btnPlanCompleto').addEventListener('click', () => { planCompleto = !planCompleto; dibujarPlan(); });

    if ($('cboPlanTipo')) $('cboPlanTipo').addEventListener('change', dibujarPlan);

    function alCambiarCarreraPlan() {
        // Si el estudiante elegido no es de la carrera nueva, se vuelve a la malla de la carrera
        if (PLAN_BUSCADOR && $('idPlanEstudiante').value &&
            $('cboCarrera').value !== $('idPlanEstudiante').dataset.carrera) {
            $('txtPlanEstudiante').value = '';
            quitarEstudiantePlan();
        }
        cargarPlan().catch(e => mensaje(e.message, false));
    }

    // ---- Buscador de estudiantes del plan (administrador y docente) ----
    function quitarEstudiantePlan() {
        if (!PLAN_BUSCADOR) return;
        $('idPlanEstudiante').value = '';
        $('idPlanEstudiante').dataset.carrera = '';
        $('btnPlanQuitar').disabled = true;
        $('lstPlanSugerencias').style.display = 'none';
    }

    if (PLAN_BUSCADOR) {
        let esperaPlan;
        let numeroBusquedaPlan = 0;
        const puedeBuscarPlan = t => t.length >= 2 || $('cboCarrera').value !== '';

        async function buscarEstudiantePlan(termino) {
            const mia = ++numeroBusquedaPlan;
            const carrera = $('cboCarrera').value;
            let lista;
            try {
                lista = await pedirJson(`${url}?accion=estudiantes&termino=${encodeURIComponent(termino)}` +
                    (carrera ? `&idCarrera=${encodeURIComponent(carrera)}` : ''), {}, 15);
            } catch (e) { mensaje(e.message, false); return; }
            if (mia !== numeroBusquedaPlan) return;
            const ul = $('lstPlanSugerencias');
            ul.innerHTML = lista.length === 0
                ? '<li><small>Sin resultados</small></li>'
                : lista.map(e => `<li data-id="${e.idEstudiante}" data-nombre="${esc(e.nombre)}" data-carrera="${e.idCarrera ?? ''}">
                        ${esc(e.nombre)} <small>· CI ${esc(e.documento)}
                        ${carrera ? '' : '· ' + esc(e.carrera ?? 'Sin carrera')} · ${esc(e.estado)}</small></li>`).join('');
            ul.style.display = 'block';
        }

        $('txtPlanEstudiante').addEventListener('input', ev => {
            const habia = $('idPlanEstudiante').value !== '';
            quitarEstudiantePlan();
            if (habia) cargarPlan();                    // se vuelve a la malla de la carrera
            clearTimeout(esperaPlan);
            const termino = ev.target.value.trim();
            if (!puedeBuscarPlan(termino)) return;
            esperaPlan = setTimeout(() => buscarEstudiantePlan(termino), 300);
        });
        $('txtPlanEstudiante').addEventListener('focus', () => {
            if ($('idPlanEstudiante').value) return;
            const termino = $('txtPlanEstudiante').value.trim();
            if (puedeBuscarPlan(termino)) buscarEstudiantePlan(termino);
        });
        $('lstPlanSugerencias').addEventListener('click', ev => {
            const li = ev.target.closest('li[data-id]');
            if (!li) return;
            numeroBusquedaPlan++;
            $('idPlanEstudiante').value = li.dataset.id;
            $('idPlanEstudiante').dataset.carrera = li.dataset.carrera;
            $('txtPlanEstudiante').value = li.dataset.nombre;
            $('btnPlanQuitar').disabled = false;
            $('lstPlanSugerencias').style.display = 'none';
            mensaje('');
            cargarPlan();
        });
        $('btnPlanQuitar').addEventListener('click', () => {
            $('txtPlanEstudiante').value = '';
            quitarEstudiantePlan();
            mensaje('');
            cargarPlan();
        });
        document.addEventListener('click', ev => {
            if (!ev.target.closest('.aca-buscador')) $('lstPlanSugerencias').style.display = 'none';
        });
    }

    // ====================================================================
    //  CAMBIO DE MODO
    // ====================================================================
    const AYUDA = {
        listado:   'Consulta de inscriptos con su materia, estado y nota. Filtre por carrera, año, semestre, materia, estudiante o estado.',
        inscribir: 'Elija un estudiante para ver las materias que puede cursar y registrar su inscripción (queda pendiente).',
        confirmar: 'Revise las inscripciones pendientes, con sus correlativas y notas, y confírmelas o anúlelas.',
        calificar: 'Elija una materia para calificar a todos sus estudiantes confirmados, o busque un estudiante para calificarlo en todas sus materias.',
        plan:      raiz.dataset.rol === 'ESTUDIANTE'
            ? 'Su plan de estudio hasta el semestre en que se encuentra (resaltado), con su situación en cada materia y las correlativas.'
            : 'Elija una carrera para ver la malla de su plan vigente, o busque un estudiante para ver su avance hasta su semestre actual.'
    };

    function cambiarModo(nuevo, inicial = false) {
        if (!inicial) {
            if (nuevo === modo) return;
            if (modo === 'calificar' && sucio && !confirm('Hay notas sin guardar. Si cambia de modo se perderán. ¿Continuar?')) return;
            if (modo === 'inscribir' && seleccion.size > 0 && !confirm('Hay materias seleccionadas sin inscribir. ¿Descartarlas?')) return;
        }
        modo = nuevo;
        sucio = false;
        seleccion.clear();
        $('campoAnio').hidden = modo === 'plan';        // el plan no depende del año lectivo
        $('cboCarrera').disabled = false;               // el plan del estudiante la bloquea (dibujarPlan)

        tabs.forEach(t => {
            const activo = t.dataset.modo === modo;
            t.classList.toggle('activo', activo);
            t.setAttribute('aria-selected', activo);
        });
        document.querySelectorAll('[data-modo]:not(.aca-tab)').forEach(el => { el.hidden = el.dataset.modo !== modo; });
        $('acaAyuda').textContent = AYUDA[modo] ?? '';
        mensaje('');
        if (!inicial) history.replaceState(null, '', `${url}?modo=${modo}`);

        if (modo === 'inscribir') {
            if ($('idEstudiante').value) actualizarResumenInsc(); else limpiarEstudiante();
        } else {
            refrescar();
        }
    }

    tabs.forEach(t => t.addEventListener('click', () => cambiarModo(t.dataset.modo)));
    document.querySelector('.aca-tabs').classList.toggle('solo-uno', tabs.length <= 1);

    window.addEventListener('beforeunload', ev => { if (sucio) { ev.preventDefault(); ev.returnValue = ''; } });

    // ---------------- Inicio ----------------
    iniciarAnios();
    tomarFoto();
    actualizarBadge();
    const inicial = modosPermitidos.includes(raiz.dataset.modoInicial) ? raiz.dataset.modoInicial : modosPermitidos[0];
    if (inicial) cambiarModo(inicial, true);
})();
