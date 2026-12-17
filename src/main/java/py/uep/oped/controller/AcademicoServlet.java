package py.uep.oped.controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import py.uep.oped.dao.AcademicoDAO;
import py.uep.oped.dao.CarreraDAO;
import py.uep.oped.dao.InscripcionDAO;
import py.uep.oped.model.Periodo;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLTimeoutException;
import java.util.List;
import java.util.UUID;

/**
 * Pantalla académica unificada (Grupo 2): listado general + inscribir + confirmar + calificar
 * + plan de estudio (solo consulta).
 *
 *  GET /academico[?modo=listado|inscribir|confirmar|calificar|plan]   -> pantalla (inicio.jsp)
 *  GET /academico?accion=listado&idPeriodo=&idCarrera=&semestre=&idOferta=&texto=  -> JSON
 *  GET /academico?accion=ofertas&idPeriodo=&idCarrera=&semestre=                    -> JSON
 *  GET /academico?accion=plan&idCarrera=            -> JSON (malla del plan vigente de la carrera)
 *  GET /academico?accion=avance[&idEstudiante=]     -> JSON (avance del estudiante en su plan;
 *                                                      sin idEstudiante = el de la cuenta)
 *  GET /academico?accion=estudiantes&termino=&idCarrera= -> JSON (buscador; ADMINISTRADOR y DOCENTE)
 *
 * Modos por rol:
 *   ADMINISTRADOR -> listado, inscribir, confirmar (inscripciones PENDIENTES), calificar, plan
 *   DOCENTE       -> listado, calificar, plan
 *   ESTUDIANTE    -> listado, plan (solo su carrera y su avance si la cuenta está vinculada)
 * Las operaciones de inscribir, confirmar/anular y calificar siguen en /inscripciones y /calificaciones
 * (que revisan el rol y el token CSRF); el alcance de los datos lo decide la base.
 */
@WebServlet("/academico")
public class AcademicoServlet extends HttpServlet {

    private static final String VISTA = "/WEB-INF/views/academico/inicio.jsp";

    private final AcademicoDAO dao = new AcademicoDAO();
    private final Gson gson = new Gson();

    /** Modos disponibles según el rol (en el orden en que se muestran las pestañas). */
    static List<String> modosDe(Object rol) {
        if ("ADMINISTRADOR".equals(rol)) return List.of("listado", "inscribir", "confirmar", "calificar", "plan");
        if ("DOCENTE".equals(rol))       return List.of("listado", "calificar", "plan");
        if ("ESTUDIANTE".equals(rol))    return List.of("listado", "plan");
        return List.of();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String accion = req.getParameter("accion");
        if (accion == null || accion.isBlank()) {
            mostrarPantalla(req, resp);
            return;
        }

        HttpSession sesion = req.getSession(false);
        Object rol = sesion == null ? null : sesion.getAttribute("usuario_rol");
        if (modosDe(rol).isEmpty()) {
            error(resp, HttpServletResponse.SC_FORBIDDEN, "Su rol no tiene acceso a este módulo.");
            return;
        }
        int idUsuario = (Integer) sesion.getAttribute("usuario_id");

        Integer idPeriodo = entero(req.getParameter("idPeriodo"));
        Integer idCarrera = positivo(entero(req.getParameter("idCarrera")));
        Integer semestre  = positivo(entero(req.getParameter("semestre")));

        try {
            switch (accion) {
                case "listado" -> {
                    String texto = req.getParameter("texto");
                    texto = texto == null ? "" : texto.trim();
                    if (texto.length() > 100) texto = texto.substring(0, 100);
                    json(resp, HttpServletResponse.SC_OK, gson.toJson(
                        dao.listar(idUsuario, idPeriodo, idCarrera, semestre,
                                   positivo(entero(req.getParameter("idOferta"))), texto)));
                }
                case "ofertas" -> json(resp, HttpServletResponse.SC_OK, gson.toJson(
                        dao.listarOfertas(idUsuario, idPeriodo, idCarrera, semestre)));
                // Plan de estudio: el alcance (qué carrera y qué estudiante) lo controla la base
                case "plan" -> json(resp, HttpServletResponse.SC_OK, gson.toJson(
                        dao.listarMalla(idUsuario, idCarrera)));
                case "avance" -> json(resp, HttpServletResponse.SC_OK, gson.toJson(
                        dao.obtenerAvance(idUsuario, positivo(entero(req.getParameter("idEstudiante"))))));
                case "estudiantes" -> buscarEstudiantes(req, resp, rol, idCarrera);
                default -> error(resp, HttpServletResponse.SC_BAD_REQUEST, "Acción no válida.");
            }
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    /** Buscador de estudiantes del modo plan (ver el avance de otro estudiante). */
    private void buscarEstudiantes(HttpServletRequest req, HttpServletResponse resp, Object rol,
                                   Integer idCarrera) throws IOException, SQLException {
        if (!"ADMINISTRADOR".equals(rol) && !"DOCENTE".equals(rol)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN, "Su rol no puede buscar estudiantes.");
            return;
        }
        String termino = req.getParameter("termino");
        termino = termino == null ? "" : termino.trim();
        if (termino.length() > 100) termino = termino.substring(0, 100);
        // Sin carrera se exigen 2 letras; con carrera se puede listar sin texto (igual que al inscribir)
        if (termino.length() < 2 && idCarrera == null) {
            json(resp, HttpServletResponse.SC_OK, "[]");
            return;
        }
        json(resp, HttpServletResponse.SC_OK, gson.toJson(new InscripcionDAO().buscarEstudiantes(termino, idCarrera)));
    }

    private void mostrarPantalla(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession sesion = req.getSession();
        Object rol = sesion.getAttribute("usuario_rol");
        List<String> modos = modosDe(rol);

        String modo = req.getParameter("modo");
        // List.of(...).contains(null) lanza NullPointerException: sin ?modo= se usa el primero
        if (modo == null || !modos.contains(modo)) {
            modo = modos.isEmpty() ? "" : modos.get(0);
        }

        req.setAttribute("verListado",   modos.contains("listado"));
        req.setAttribute("verInscribir", modos.contains("inscribir"));
        req.setAttribute("verConfirmar", modos.contains("confirmar"));
        req.setAttribute("verCalificar", modos.contains("calificar"));
        req.setAttribute("verPlan",      modos.contains("plan"));
        // El buscador de estudiantes del plan solo lo usan administrador y docente
        req.setAttribute("planBuscador", "ADMINISTRADOR".equals(rol) || "DOCENTE".equals(rol));
        req.setAttribute("modoInicial",  modo);

        // Tokens CSRF: solo para los modos que escriben datos (inscribir y confirmar usan /inscripciones)
        if (modos.contains("inscribir") || modos.contains("confirmar")) {
            String t = UUID.randomUUID().toString();
            sesion.setAttribute("csrfInscripcion", t);
            req.setAttribute("csrfInscripcion", t);
        }
        if (modos.contains("calificar")) {
            String t = UUID.randomUUID().toString();
            sesion.setAttribute("csrfCalificacion", t);
            req.setAttribute("csrfCalificacion", t);
        }

        if (!modos.isEmpty()) {
            try {
                // El filtro de período ya no se muestra: la pantalla elige sola el período del año lectivo
                // elegido (el abierto, o el último del año). Se entregan al JavaScript como JSON.
                JsonArray periodos = new JsonArray();
                for (Periodo pe : new InscripcionDAO().listarPeriodosDetalle()) {
                    JsonObject o = new JsonObject();
                    o.addProperty("id", pe.getIdPeriodo());
                    o.addProperty("anio", pe.getAnio());
                    o.addProperty("semestre", pe.getNumeroSemestre());
                    o.addProperty("estado", pe.getEstado());
                    periodos.add(o);
                }
                req.setAttribute("periodosJson", gson.toJson(periodos));
                req.setAttribute("carreras", new CarreraDAO().listarOpciones());
            } catch (SQLException e) {
                getServletContext().log("Error cargando filtros de la pantalla académica.", e);
                boolean falta = e.getErrorCode() == 1305;   // procedimiento inexistente
                req.setAttribute("error", falta
                    ? "Falta instalar el módulo en la base de datos: ejecute database/sp_inscripcion_filtros.sql."
                    : "No se pudieron cargar los filtros. Consulte al administrador.");
            }
        }

        req.getRequestDispatcher(VISTA).forward(req, resp);
    }

    // ------------------------------------------------------------------
    private static Integer entero(String valor) {
        try {
            return valor == null || valor.isBlank() ? null : Integer.valueOf(valor.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static Integer positivo(Integer n) {
        return n != null && n > 0 ? n : null;
    }

    private void json(HttpServletResponse resp, int status, String cuerpo) throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.getWriter().write(cuerpo);
    }

    private void error(HttpServletResponse resp, int status, String mensaje) throws IOException {
        JsonObject o = new JsonObject();
        o.addProperty("ok", false);
        o.addProperty("mensaje", mensaje);
        json(resp, status, gson.toJson(o));
    }

    /** Regla común: SQLSTATE 45000 = validación del SP, se muestra su mensaje. */
    private void errorSql(HttpServletResponse resp, SQLException e) throws IOException {
        if ("45000".equals(e.getSQLState())) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } else if (e instanceof SQLTimeoutException || e.getErrorCode() == 1205) {
            getServletContext().log("Tiempo de espera agotado en la pantalla académica.", e);
            error(resp, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                  "La base de datos está ocupada. Intente de nuevo en unos segundos.");
        } else if (e.getErrorCode() == 1305) {
            getServletContext().log("Falta un procedimiento en la base de datos.", e);
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                  "Falta instalar el módulo en la base de datos: ejecute database/academico_listado.sql"
                  + " y database/plan_estudio.sql.");
        } else {
            getServletContext().log("Error SQL en la pantalla académica.", e);
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                  "Error en la base de datos. Consulte al administrador.");
        }
    }
}
