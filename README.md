# SistemaUEPOPED — base didáctica, entrega 1

Proyecto Maven WAR para NetBeans, JDK 21 y Tomcat 10.1.
NO es un sistema terminado. No se ha compilado ni probado con Tomcat/MySQL en este entorno.

## Preparación
1. Extraer el ZIP completo en una carpeta local.
2. Configurar JDK 21 para el proyecto. El JDK que inicia NetBeans debe cumplir sus propios requisitos.
3. Configurar variables de entorno antes de abrir NetBeans; reiniciar NetBeans y Tomcat si ya estaban abiertos:
   ACADEMICO_DB_URL=jdbc:mysql://localhost:3307/academico
   ACADEMICO_DB_USER=usuario_local
   ACADEMICO_DB_PASSWORD=contraseña_local
   En Windows: buscar «Editar las variables de entorno de esta cuenta» y crear estas tres variables.
   Las variables deben estar disponibles en el proceso que ejecuta Tomcat. No compartirlas en capturas ni commits.
4. Abrir NetBeans → Archivo → Abrir proyecto → seleccionar SistemaUEPOPED.
5. Registrar Tomcat 10.1 en Servicios → Servidores → Agregar servidor (nombres pueden variar).
   Si falta soporte web, revisar los complementos Java Web y el adaptador Tomcat de su instalación.
6. Seleccionar Tomcat como servidor en las propiedades de ejecución del proyecto y contexto /SistemaUEPOPED.
7. Limpiar y construir; primera ejecución requiere acceso a repositorios Maven para descargar dependencias.
8. Ejecutar y abrir http://localhost:8080/SistemaUEPOPED/ (ajustar puerto/contexto si son distintos).
9. Inicio funciona sin BD. Carreras requiere BD y sp_carrera_listar().

## Base de datos
Usar la base academico existente. No se incluye importación ni ejecución automática del dump.
El dump original es MySQL 8 y contiene DROP TABLE; no ejecutarlo sobre datos que deban conservarse sin respaldo.
Este POM usa MySQL Connector/J. Si usan MariaDB, validar el motor y acordar el controlador/URL antes de cambiarlo.
Revisar permisos de conexión y EXECUTE para sp_carrera_listar.
El DAO respeta sus alias reales: IDCarrera, NombreCarrera, DuracionAnos, Estado.
No crea tablas, no modifica datos y no altera procedimientos.

## Incluido
Cuatro entidades según el SQL: Carrera, Estudiante, Profesor y Especialidad.
La carrera del estudiante y la especialidad del profesor son Integer porque las claves admiten NULL.
Conexión local, CarreraDAO, CarreraServlet, PaginaServlet, inicio, menú común y listado JSP.
Diseño responsivo CSS local sin dependencias CDN; menú desplegable con details/summary.
Bootstrap y las imágenes se incorporarán por el grupo 5; no están integrados en esta entrega.

## Pendiente
CRUD, búsquedas, navegación por registros, autenticación, reportes e inscripción/calificaciones.
No desplegar públicamente esta base: las rutas no tienen autenticación.
No se han migrado aún los HTML originales ni sus llamadas al backend Flask.
Pendientes SQL detectados: procedimientos de profesores que consultan Especialidad en vez de ID_Especialidad;
listado de estudiantes no incluye Estado; usuarios contienen marcadores de hash, no credenciales operativas.

## Grupos
Grupo 5 mantiene el menú y la identidad visual. Cada grupo sigue CarreraDAO/CarreraServlet/listado.jsp para su módulo.
No crear copias de menu.jsp. No tocar una contraseña común: cada entorno usa sus variables locales.

## Comprobación
[ ] Proyecto abre y compila.
[ ] Inicio y destinos provisionales cargan.
[ ] Carreras devuelve datos reales.
[ ] Error de conexión muestra aviso sin contraseña ni detalles SQL en pantalla.
[ ] Comprobar 360, 768 y 1366 px.
[ ] Identificar modelo, controlador, DAO y vista.

Fuente: academico.sql facilitado por el docente. No se ha ejecutado contra su servidor.
