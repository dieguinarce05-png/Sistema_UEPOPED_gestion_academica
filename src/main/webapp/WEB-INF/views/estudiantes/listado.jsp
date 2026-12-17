<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Listado de Estudiantes - UEP OPED</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <style>
        #loading-overlay {
            display: flex; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh;
            background-color: rgba(255, 255, 255, 0.9); z-index: 9999;
            align-items: center; justify-content: center; flex-direction: column;
        }
        .hidden-pop { display: none; }
    </style>
</head>
<body class="bg-gray-50 font-sans">

    <div id="loading-overlay">
        <i class="fas fa-circle-notch fa-spin text-blue-600 text-6xl mb-4"></i>
        <p class="text-xl font-semibold text-gray-700">Cargando listado de estudiantes...</p>
    </div>

    <jsp:include page="../common/menu.jsp" />

    <div class="max-w-7xl mx-auto p-6">
        <div class="bg-[#1f4e78] text-white p-6 rounded-t-lg flex justify-between items-center shadow-md">
            <div>
                <h1 class="text-2xl font-bold flex items-center gap-2">
                    <i class="fas fa-users"></i> Listado de Estudiantes
                </h1>
                <p class="text-sm opacity-90">Consulta, filtrado, reportes y envío por correo.</p>
            </div>
        </div>

        <div class="bg-white p-6 border-x border-b border-gray-200 shadow-sm flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div class="flex items-center gap-3 flex-1">
                <label class="font-medium text-gray-700 whitespace-nowrap">Filtrar por carrera:</label>
                <select id="select-carrera" class="border border-gray-300 rounded px-3 py-2 w-full max-w-md focus:outline-blue-500">
                    <option value="">Todas las carreras</option>
                    <option value="1">Ingeniería en Informática</option>
                </select>
                <button onclick="cargarEstudiantes()" class="bg-blue-600 text-white px-5 py-2 rounded hover:bg-blue-700 flex items-center gap-2 font-medium">
                    <i class="fas fa-search"></i> Consultar
                </button>
            </div>

            <div class="flex flex-wrap gap-2">
                <button onclick="exportar('pdf')" class="border border-red-300 text-red-600 px-4 py-2 rounded hover:bg-red-50 flex items-center gap-2">
                    <i class="far fa-file-pdf"></i> Exportar PDF
                </button>
                <button onclick="exportar('excel')" class="border border-green-300 text-green-600 px-4 py-2 rounded hover:bg-green-50 flex items-center gap-2">
                    <i class="far fa-file-excel"></i> Exportar Excel
                </button>
                <button onclick="abrirModalCorreo()" class="border border-blue-300 text-blue-600 px-4 py-2 rounded hover:bg-blue-50 flex items-center gap-2">
                    <i class="far fa-envelope"></i> Enviar correo
                </button>
            </div>
        </div>

        <div class="bg-white mt-6 rounded-lg shadow border border-gray-200 overflow-hidden">
            <div class="p-4 bg-gray-50 border-b flex justify-between items-center">
                <span class="bg-blue-600 text-white px-3 py-1 rounded-full text-sm font-bold" id="badge-total">Total: 0</span>
                <span class="text-sm text-gray-600 font-medium" id="txt-paginacion">Mostrando registros</span>
            </div>

            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="bg-[#1f4e78] text-white text-sm">
                            <th class="p-3 text-center w-16">N.º</th>
                            <th class="p-3 w-24">ID</th>
                            <th class="p-3">Nombre completo</th>
                            <th class="p-3 w-40">Documento</th>
                            <th class="p-3 text-center w-32">Año ingreso</th>
                            <th class="p-3 text-center w-32">Estado</th>
                        </tr>
                    </thead>
                    <tbody id="tabla-estudiantes" class="text-gray-700 text-sm divide-y divide-gray-200">
                    </tbody>
                </table>
            </div>

            <div class="p-4 bg-gray-50 border-t flex justify-center items-center gap-2">
                <button onclick="irPrimero()" id="btn-primero" class="px-3 py-2 border rounded bg-white hover:bg-gray-100 disabled:opacity-50 text-gray-700 font-medium transition flex items-center gap-1">
                    <i class="fas fa-angle-double-left"></i> Primero
                </button>
                <button onclick="irAnterior()" id="btn-anterior" class="px-3 py-2 border rounded bg-white hover:bg-gray-100 disabled:opacity-50 text-gray-700 font-medium transition flex items-center gap-1">
                    <i class="fas fa-angle-left"></i> Anterior
                </button>
                
                <span class="mx-4 text-sm font-semibold text-gray-700" id="indicador-pagina">Página 1 de 1</span>
                
                <button onclick="irSiguiente()" id="btn-siguiente" class="px-3 py-2 border rounded bg-white hover:bg-gray-100 disabled:opacity-50 text-gray-700 font-medium transition flex items-center gap-1">
                    Siguiente <i class="fas fa-angle-right"></i>
                </button>
                <button onclick="irUltimo()" id="btn-ultimo" class="px-3 py-2 border rounded bg-white hover:bg-gray-100 disabled:opacity-50 text-gray-700 font-medium transition flex items-center gap-1">
                    Último <i class="fas fa-angle-double-right"></i>
                </button>
            </div>
        </div>
    </div>

    <div id="modal-correo" class="hidden-pop fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
        <div class="bg-white rounded-lg shadow-xl max-w-md w-full overflow-hidden">
            <div class="bg-[#1f4e78] text-white p-4 flex justify-between items-center">
                <h3 class="font-bold text-lg"><i class="far fa-envelope"></i> Enviar listado</h3>
                <button onclick="cerrarModalCorreo()" class="text-white text-2xl">&times;</button>
            </div>
            <div class="p-6 space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Correo destinatario</label>
                    <input type="email" id="input-correo" class="w-full border border-gray-300 rounded p-2" placeholder="ejemplo@correo.com">
                </div>
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Formato</label>
                    <select id="formato-adjunto" class="w-full border border-gray-300 rounded p-2">
                        <option value="pdf">PDF</option>
                        <option value="excel">Excel</option>
                    </select>
                </div>
            </div>
            <div class="bg-gray-50 p-4 flex justify-end gap-2 border-t">
                <button onclick="cerrarModalCorreo()" class="px-4 py-2 bg-gray-300 rounded text-gray-700 font-medium">Cancelar</button>
                <button onclick="enviarCorreo()" class="px-4 py-2 bg-blue-600 text-white rounded font-medium">Enviar</button>
            </div>
        </div>
    </div>

    <jsp:include page="../common/footer.jsp" />

    <script>
        // El escape \${...} evita que JSP interprete las interpolaciones de JavaScript.
        const contextPath = '${pageContext.request.contextPath}';
        const loader = document.getElementById('loading-overlay');

        let todosLosEstudiantes = [];
        let paginaActual = 1;
        const registrosPorPagina = 10;

        function mostrarLoader() {
            loader.style.display = 'flex';
        }

        function ocultarLoader() {
            loader.style.display = 'none';
        }

        function abrirModalCorreo() {
            document.getElementById('modal-correo').classList.remove('hidden-pop');
        }

        function cerrarModalCorreo() {
            document.getElementById('modal-correo').classList.add('hidden-pop');
        }

        async function cargarEstudiantes() {
            mostrarLoader();
            const idCarrera = document.getElementById('select-carrera').value;
            paginaActual = 1;

            try {
               // Cambiar la línea 141 por esta ruta unificada:
                const url = `\${contextPath}/estudiantes?accion=listarJson&id_carrera=\${encodeURIComponent(idCarrera)}`;
                const response = await fetch(url);

                if (!response.ok) {
                    throw new Error(`Error HTTP: \${response.status}`);
                }

                todosLosEstudiantes = await response.json();

                if (!Array.isArray(todosLosEstudiantes)) {
                    throw new Error('La respuesta del servidor no es una lista.');
                }

                document.getElementById('badge-total').innerText =
                    `Total: \${todosLosEstudiantes.length}`;

                renderizarTabla();
            } catch (error) {
                console.error('Error al cargar estudiantes:', error);
                document.getElementById('tabla-estudiantes').innerHTML =
                    '<tr><td colspan="6" class="p-4 text-center text-red-500 font-medium">Error al cargar estudiantes. Verifique el servlet y la respuesta JSON.</td></tr>';
                document.getElementById('badge-total').innerText = 'Total: 0';
                document.getElementById('txt-paginacion').innerText = 'No se pudieron cargar los registros.';
            } finally {
                ocultarLoader();
            }
        }

        function renderizarTabla() {
            const tabla = document.getElementById('tabla-estudiantes');
            tabla.innerHTML = '';

            const totalRegistros = todosLosEstudiantes.length;
            const totalPaginas = Math.ceil(totalRegistros / registrosPorPagina) || 1;

            if (totalRegistros === 0) {
                tabla.innerHTML =
                    '<tr><td colspan="6" class="p-4 text-center text-gray-500">Sin registros para mostrar.</td></tr>';
                document.getElementById('txt-paginacion').innerText = 'Mostrando 0 de 0';
                document.getElementById('indicador-pagina').innerText = 'Página 1 de 1';
                actualizarEstadoBotones(1, 1);
                return;
            }

            if (paginaActual > totalPaginas) paginaActual = totalPaginas;
            if (paginaActual < 1) paginaActual = 1;

            const inicio = (paginaActual - 1) * registrosPorPagina;
            const fin = Math.min(inicio + registrosPorPagina, totalRegistros);
            const estudiantesPagina = todosLosEstudiantes.slice(inicio, fin);

            estudiantesPagina.forEach((est, idx) => {
                const numeroRegistro = inicio + idx + 1;
                const estado = est.estado || 'ACTIVO';
                const badgeColor = estado.toUpperCase() === 'ACTIVO'
                    ? 'bg-green-100 text-green-800'
                    : 'bg-red-100 text-red-800';

                const fila = document.createElement('tr');
                fila.className = 'hover:bg-gray-50';

                // Se usa textContent para insertar los datos como texto, evitando interpretar HTML.
                const valores = [
                    numeroRegistro,
                    est.idEstudiante ?? '---',
                    est.nombreCompleto ?? '---',
                    est.documento ?? '---',
                    est.anioIngreso ?? '---'
                ];

                valores.forEach((valor, indice) => {
                    const celda = document.createElement('td');
                    celda.className = 'p-3';

                    if (indice === 0 || indice === 1 || indice === 4) {
                        celda.classList.add('text-center');
                    }

                    celda.textContent = String(valor);
                    fila.appendChild(celda);
                });

                const celdaEstado = document.createElement('td');
                celdaEstado.className = 'p-3 text-center';
                const etiquetaEstado = document.createElement('span');
                etiquetaEstado.className = `px-2 py-1 rounded-full text-xs font-semibold \${badgeColor}`;
                etiquetaEstado.textContent = estado;
                celdaEstado.appendChild(etiquetaEstado);
                fila.appendChild(celdaEstado);

                tabla.appendChild(fila);
            });

            document.getElementById('txt-paginacion').innerText =
                `Mostrando del \${inicio + 1} al \${fin} de \${totalRegistros}`;
            document.getElementById('indicador-pagina').innerText =
                `Página \${paginaActual} de \${totalPaginas}`;

            actualizarEstadoBotones(paginaActual, totalPaginas);
        }

        function actualizarEstadoBotones(actual, total) {
            document.getElementById('btn-primero').disabled = actual === 1;
            document.getElementById('btn-anterior').disabled = actual === 1;
            document.getElementById('btn-siguiente').disabled = actual === total;
            document.getElementById('btn-ultimo').disabled = actual === total;
        }

        function irPrimero() {
            if (paginaActual !== 1) {
                paginaActual = 1;
                renderizarTabla();
            }
        }

        function irAnterior() {
            if (paginaActual > 1) {
                paginaActual--;
                renderizarTabla();
            }
        }

        function irSiguiente() {
            const totalPaginas = Math.ceil(todosLosEstudiantes.length / registrosPorPagina) || 1;
            if (paginaActual < totalPaginas) {
                paginaActual++;
                renderizarTabla();
            }
        }

        function irUltimo() {
            const totalPaginas = Math.ceil(todosLosEstudiantes.length / registrosPorPagina) || 1;
            if (paginaActual !== totalPaginas) {
                paginaActual = totalPaginas;
                renderizarTabla();
            }
        }

        function exportar(tipo) {
            if (!['pdf', 'excel'].includes(tipo)) {
                alert('Formato de exportación no válido.');
                return;
            }

            const idCarrera = document.getElementById('select-carrera').value;
            const params = new URLSearchParams({
                accion: 'exportar',
                id_carrera: idCarrera
            });
            params.set(tipo, 'true');
            window.location.href = `\${contextPath}/estudiantes?\${params.toString()}`;
        }

        async function enviarCorreo() {
            const correo = document.getElementById('input-correo').value.trim();
            const formato = document.getElementById('formato-adjunto').value;
            const idCarrera = document.getElementById('select-carrera').value;

            if (!correo) {
                alert('Ingrese un correo.');
                return;
            }

            if (!document.getElementById('input-correo').checkValidity()) {
                alert('Ingrese una dirección de correo válida.');
                return;
            }

            mostrarLoader();
            cerrarModalCorreo();

            try {
                const response = await fetch(`\${contextPath}/estudiantes?accion=enviarCorreo`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                    },
                    body: new URLSearchParams({
                        correo: correo,
                        formato: formato,
                        id_carrera: idCarrera
                    }).toString()
                });

                if (!response.ok) {
                    throw new Error(`Error HTTP: \${response.status}`);
                }

                const res = await response.json();
                alert(res.mensaje || res.error || 'Solicitud procesada.');
            } catch (error) {
                console.error('Error al enviar correo:', error);
                alert('Error al procesar la solicitud de correo. Revise el servidor.');
            } finally {
                ocultarLoader();
            }
        }

        document.addEventListener('DOMContentLoaded', cargarEstudiantes);
    </script>
</body>
</html>
