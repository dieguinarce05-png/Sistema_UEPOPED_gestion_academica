package py.uep.oped.controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonSyntaxException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import py.uep.oped.dao.CalificacionDAO;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.sql.SQLTimeoutException;
import java.util.HashSet;
import java.util.Set;

/**
 * Controlador del módulo de calificaciones (solo DOCENTE y ADMINISTRADOR).
 *
 *  GET  /calificaciones                              -> redirige a /academico?modo=calificar
 *  GET  /calificaciones?accion=oferta&idOferta=      -> JSON (oferta, proceso, estudiantes y notas)
 *  GET  /calificaciones?accion=estudiante&idEstudiante=&idPeriodo=
 *                                                    -> JSON (estudiante y todas sus materias
 *                                                       confirmadas del período, con proceso y notas)
 *  POST /calificaciones?accion=config  (cuerpo JSON) -> guarda proceso de P1, P2 y P3
 *  POST /calificaciones?accion=guardar (cuerpo JSON) -> guarda notas y recalcula estados
 *
 * El permiso final por oferta lo valida el SP (fn_puede_calificar).
 */
@WebServlet("/calificaciones")
public class CalificacionServlet extends HttpServlet {

    private static final String CSRF  = "csrfCalificacion";

    private final CalificacionDAO dao = new CalificacionDAO();
    private final Gson gson = new Gson();

    // ------------------------------------------------------------------
    // GET
    // ------------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String accion = req.getParameter("accion");
        if (accion == null || accion.isBlank() || "formulario".equals(accion)) {
            // La pantalla vive ahora en /academico (modo calificar)
            resp.sendRedirect(req.getContextPath() + "/academico?modo=calificar");
            return;
        }

        if (!rolPermitido(req)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN,
                  "Solo docentes y administradores pueden cargar calificaciones.");
            return;
        }

        if ("oferta".equals(accion)) {
            oferta(req, resp);
        } else if ("estudiante".equals(accion)) {
            estudiante(req, resp);
        } else {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Acción no válida.");
        }
    }

    private void oferta(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer idOferta = entero(req.getParameter("idOferta"));
        if (idOferta == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione una materia.");
            return;
        }
        try {
            json(resp, HttpServletResponse.SC_OK, dao.obtenerOfertaJson(idUsuario(req), idOferta));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    /** Calificar por estudiante: todas sus materias confirmadas del período. */
    private void estudiante(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer idEstudiante = entero(req.getParameter("idEstudiante"));
        Integer idPeriodo    = entero(req.getParameter("idPeriodo"));
        if (idEstudiante == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione un estudiante.");
            return;
        }
        if (idPeriodo == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione el año lectivo.");
            return;
        }
        try {
            json(resp, HttpServletResponse.SC_OK, dao.obtenerEstudianteJson(idUsuario(req), idEstudiante, idPeriodo));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    // ------------------------------------------------------------------
    // POST
    // ------------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {

        if (!rolPermitido(req)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN,
                  "Solo docentes y administradores pueden cargar calificaciones.");
            return;
        }

        String accion = req.getParameter("accion");
        if (!"guardar".equals(accion) && !"config".equals(accion)) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Acción no válida.");
            return;
        }

        // Verificar token CSRF
        HttpSession sesion = req.getSession(false);
        Object esperado = sesion == null ? null : sesion.getAttribute(CSRF);
        String recibido = req.getHeader("X-CSRF-Token");
        if (esperado == null || !esperado.equals(recibido)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN,
                  "La sesión expiró. Recargue la página e intente de nuevo.");
            return;
        }

        String cuerpo = new String(req.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        JsonObject solicitud;
        try {
            solicitud = gson.fromJson(cuerpo, JsonObject.class);
        } catch (JsonSyntaxException e) {
            solicitud = null;
        }
        if (solicitud == null || !solicitud.has("id_oferta") || solicitud.get("id_oferta").isJsonNull()) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione una materia.");
            return;
        }

        try {
            int idOferta = solicitud.get("id_oferta").getAsInt();
            if ("config".equals(accion)) {
                guardarConfig(req, resp, solicitud, idOferta);
            } else {
                guardarNotas(req, resp, solicitud, idOferta);
            }
        } catch (NumberFormatException | UnsupportedOperationException | IllegalStateException e) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "La solicitud tiene valores no válidos.");
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    private void guardarConfig(HttpServletRequest req, HttpServletResponse resp,
                               JsonObject s, int idOferta) throws IOException, SQLException {
        BigDecimal p1 = decimal(s, "proceso_p1");
        BigDecimal p2 = decimal(s, "proceso_p2");
        BigDecimal p3 = decimal(s, "proceso_p3");
        if (p1 == null || p2 == null || p3 == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Indique el proceso de los tres parciales (0 si no usa).");
            return;
        }
        json(resp, HttpServletResponse.SC_OK, dao.guardarConfig(idUsuario(req), idOferta, p1, p2, p3));
    }

    private void guardarNotas(HttpServletRequest req, HttpServletResponse resp,
                              JsonObject s, int idOferta) throws IOException, SQLException {
        if (!s.has("notas") || !s.get("notas").isJsonArray() || s.getAsJsonArray("notas").isEmpty()) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "No hay notas para guardar.");
            return;
        }

        // Se reconstruye el JSON solo con los campos esperados
        JsonObject limpia = new JsonObject();
        limpia.addProperty("id_oferta", idOferta);
        JsonArray notas = new JsonArray();
        Set<Integer> vistos = new HashSet<>();

        for (JsonElement el : s.getAsJsonArray("notas")) {
            JsonObject n = el.getAsJsonObject();
            int idInscripcion = n.get("id_inscripcion").getAsInt();
            if (!vistos.add(idInscripcion)) {
                continue; // fila repetida: se ignora
            }
            JsonObject f = new JsonObject();
            f.addProperty("id_inscripcion", idInscripcion);
            for (String campo : new String[]{"p1_proceso", "p1_examen", "p2_proceso",
                                             "p2_examen", "p3_proceso", "p3_examen", "examen_final"}) {
                BigDecimal v = decimal(n, campo);
                if (v == null) f.add(campo, com.google.gson.JsonNull.INSTANCE);
                else f.addProperty(campo, v);
            }
            notas.add(f);
        }
        limpia.add("notas", notas);

        json(resp, HttpServletResponse.SC_OK, dao.guardarNotasJson(idUsuario(req), gson.toJson(limpia)));
    }

    // ------------------------------------------------------------------
    // Utilidades
    // ------------------------------------------------------------------
    private static boolean rolPermitido(HttpServletRequest req) {
        HttpSession sesion = req.getSession(false);
        Object rol = sesion == null ? null : sesion.getAttribute("usuario_rol");
        return "DOCENTE".equals(rol) || "ADMINISTRADOR".equals(rol);
    }

    private static int idUsuario(HttpServletRequest req) {
        return (Integer) req.getSession().getAttribute("usuario_id");
    }

    /** Número del JSON o null si falta, es null o está vacío. */
    private static BigDecimal decimal(JsonObject o, String campo) {
        if (!o.has(campo) || o.get(campo).isJsonNull()) return null;
        String t = o.get(campo).getAsString().trim();
        return t.isEmpty() ? null : new BigDecimal(t);
    }

    static Integer entero(String valor) {
        try {
            return valor == null ? null : Integer.valueOf(valor.trim());
        } catch (NumberFormatException e) {
            return null;
        }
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

    /** SIGNAL SQLSTATE '45000' = regla de negocio (permiso, rango...) -> 400 */
    private void errorSql(HttpServletResponse resp, SQLException e) throws IOException {
        if ("45000".equals(e.getSQLState())) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } else if (e instanceof SQLTimeoutException || e.getErrorCode() == 1205) {
            getServletContext().log("Tiempo de espera agotado en calificaciones.", e);
            error(resp, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                  "La base de datos está ocupada. Intente de nuevo en unos segundos.");
        } else {
            getServletContext().log("Error SQL en calificaciones.", e);
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                  "Error en la base de datos. Consulte al administrador.");
        }
    }
}
