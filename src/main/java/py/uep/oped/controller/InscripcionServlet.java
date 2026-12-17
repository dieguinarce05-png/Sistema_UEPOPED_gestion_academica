package py.uep.oped.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonSyntaxException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import py.uep.oped.dao.CarreraDAO;
import py.uep.oped.dao.InscripcionDAO;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.sql.SQLTimeoutException;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * Controlador del módulo de inscripción (Grupo 2). Solo el ADMINISTRADOR inscribe,
 * confirma y anula.
 *
 *  GET  /inscripciones                                   -> redirige a /academico?modo=inscribir
 *  GET  /inscripciones?accion=buscarEstudiante&termino=&idCarrera=  -> JSON (idCarrera opcional)
 *  GET  /inscripciones?accion=ofertas&idEstudiante=&idPeriodo= -> JSON
 *  GET  /inscripciones?accion=revision&idPeriodo=&idCarrera=&semestre=&estado=&texto= -> JSON
 *  GET  /inscripciones?accion=listado                    -> redirige a /academico?modo=listado
 *  POST /inscripciones?accion=registrar   (cuerpo JSON)  -> JSON (la inscripción queda PENDIENTE)
 *  POST /inscripciones?accion=estado      (cuerpo JSON {id_inscripcion, estado}) -> JSON
 *                                                         (PENDIENTE -> CONFIRMADA | ANULADA)
 */
@WebServlet("/inscripciones")
public class InscripcionServlet extends HttpServlet {

    private static final String CSRF  = "csrfInscripcion";
    private static final Set<String> ESTADOS_REVISION = Set.of("PENDIENTE", "CONFIRMADA", "ANULADA");

    private final InscripcionDAO dao = new InscripcionDAO();
    private final Gson gson = new Gson();

    // ------------------------------------------------------------------
    // GET
    // ------------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String accion = req.getParameter("accion");
        if (accion == null || accion.isBlank()) {
            accion = "formulario";
        }

        // Las pantallas viven ahora en /academico (modo inscribir / listado)
        if ("formulario".equals(accion)) {
            resp.sendRedirect(req.getContextPath() + "/academico?modo=inscribir");
            return;
        }
        if ("listado".equals(accion)) {
            resp.sendRedirect(req.getContextPath() + "/academico?modo=listado");
            return;
        }

        // Inscribir, confirmar y anular: solo el ADMINISTRADOR
        if (!esAdministrador(req)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN,
                  "Solo el administrador puede inscribir, confirmar o anular inscripciones.");
            return;
        }

        switch (accion) {
            case "buscarEstudiante" -> buscarEstudiante(req, resp);
            case "ofertas"          -> ofertas(req, resp);
            case "revision"         -> revision(req, resp);
            default -> error(resp, HttpServletResponse.SC_BAD_REQUEST, "Acción no válida.");
        }
    }

    private static boolean esAdministrador(HttpServletRequest req) {
        HttpSession sesion = req.getSession(false);
        return sesion != null && "ADMINISTRADOR".equals(sesion.getAttribute("usuario_rol"));
    }

    private void buscarEstudiante(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String termino = req.getParameter("termino");
        termino = termino == null ? "" : termino.trim();

        Integer idCarrera = entero(req.getParameter("idCarrera"));
        if (idCarrera != null && idCarrera <= 0) idCarrera = null;

        // Sin carrera se exigen 2 letras; con carrera se puede listar sin texto.
        if (termino.length() < 2 && idCarrera == null) {
            json(resp, HttpServletResponse.SC_OK, "[]");
            return;
        }
        try {
            List<Map<String, Object>> lista = dao.buscarEstudiantes(termino, idCarrera);
            json(resp, HttpServletResponse.SC_OK, gson.toJson(lista));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    private void ofertas(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer idEstudiante = entero(req.getParameter("idEstudiante"));
        Integer idPeriodo    = entero(req.getParameter("idPeriodo"));

        if (idEstudiante == null || idPeriodo == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione estudiante y período.");
            return;
        }
        try {
            json(resp, HttpServletResponse.SC_OK, dao.obtenerOfertasJson(idEstudiante, idPeriodo));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    /** Inscripciones para confirmar o anular, agrupadas por inscripción. */
    private void revision(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer idPeriodo = positivo(entero(req.getParameter("idPeriodo")));
        Integer idCarrera = positivo(entero(req.getParameter("idCarrera")));
        Integer semestre  = positivo(entero(req.getParameter("semestre")));

        String estado = req.getParameter("estado");
        estado = (estado == null || estado.isBlank()) ? null : estado.trim().toUpperCase();
        if (estado != null && !ESTADOS_REVISION.contains(estado)) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Estado no válido.");
            return;
        }
        String texto = req.getParameter("texto");
        texto = texto == null ? "" : texto.trim();
        if (texto.length() > 100) texto = texto.substring(0, 100);

        try {
            json(resp, HttpServletResponse.SC_OK, gson.toJson(
                dao.listarRevision(idUsuario(req), idPeriodo, idCarrera, semestre, estado, texto)));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    // ------------------------------------------------------------------
    // POST
    // ------------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!esAdministrador(req)) {
            error(resp, HttpServletResponse.SC_FORBIDDEN,
                  "Solo el administrador puede inscribir, confirmar o anular inscripciones.");
            return;
        }
        String accion = req.getParameter("accion");
        if (!"registrar".equals(accion) && !"estado".equals(accion)) {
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

        // Leer y validar el cuerpo
        String cuerpo = new String(req.getInputStream().readAllBytes(), StandardCharsets.UTF_8);

        if ("estado".equals(accion)) {
            cambiarEstado(req, resp, cuerpo);
            return;
        }

        Solicitud s;
        try {
            s = gson.fromJson(cuerpo, Solicitud.class);
        } catch (JsonSyntaxException e) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "La solicitud no tiene un formato válido.");
            return;
        }
        if (s == null || s.id_estudiante == null || s.id_periodo == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione estudiante y período.");
            return;
        }
        if (s.ofertas == null || s.ofertas.isEmpty()) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Seleccione al menos una materia.");
            return;
        }

        // Se reconstruye el JSON solo con los campos esperados
        Solicitud limpia = new Solicitud();
        limpia.id_estudiante = s.id_estudiante;
        limpia.id_periodo    = s.id_periodo;
        limpia.ofertas       = new LinkedHashSet<>(s.ofertas);

        try {
            json(resp, HttpServletResponse.SC_CREATED, dao.registrarJson(gson.toJson(limpia)));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    /** Confirmar o anular: {"id_inscripcion": 22, "estado": "CONFIRMADA"} */
    private void cambiarEstado(HttpServletRequest req, HttpServletResponse resp, String cuerpo)
            throws IOException {
        CambioEstado c;
        try {
            c = gson.fromJson(cuerpo, CambioEstado.class);
        } catch (JsonSyntaxException e) {
            c = null;
        }
        if (c == null || c.id_inscripcion == null || c.estado == null) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Indique la inscripción y el nuevo estado.");
            return;
        }
        String estado = c.estado.trim().toUpperCase();
        if (!"CONFIRMADA".equals(estado) && !"ANULADA".equals(estado)) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, "Estado no válido: use CONFIRMADA o ANULADA.");
            return;
        }
        try {
            json(resp, HttpServletResponse.SC_OK, dao.cambiarEstado(idUsuario(req), c.id_inscripcion, estado));
        } catch (SQLException e) {
            errorSql(resp, e);
        }
    }

    private static class CambioEstado {
        Integer id_inscripcion;
        String estado;
    }

    /** Estructura del JSON que envía la pantalla. */
    private static class Solicitud {
        Integer id_estudiante;
        Integer id_periodo;
        Set<Integer> ofertas;
    }

    // ------------------------------------------------------------------
    // Utilidades de respuesta
    // ------------------------------------------------------------------
    private static int idUsuario(HttpServletRequest req) {
        return (Integer) req.getSession().getAttribute("usuario_id");
    }

    private static Integer positivo(Integer n) {
        return n != null && n > 0 ? n : null;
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
        // Igual que EstudianteServlet: cupos y estados siempre actualizados
        resp.setHeader("Cache-Control", "no-store");
        resp.getWriter().write(cuerpo);
    }

    private void error(HttpServletResponse resp, int status, String mensaje) throws IOException {
        JsonObject o = new JsonObject();
        o.addProperty("ok", false);
        o.addProperty("mensaje", mensaje);
        json(resp, status, gson.toJson(o));
    }

    /** SIGNAL SQLSTATE '45000' = regla de negocio (correlativas, cupo...) -> 400 */
    private void errorSql(HttpServletResponse resp, SQLException e) throws IOException {
        if ("45000".equals(e.getSQLState())) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } else if (e instanceof SQLTimeoutException || e.getErrorCode() == 1205) {
            // 1205 = Lock wait timeout: otra sesión tiene las filas bloqueadas
            getServletContext().log("Tiempo de espera agotado en inscripción.", e);
            error(resp, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                  "La base de datos está ocupada (otra operación sin terminar). "
                  + "Intente de nuevo en unos segundos.");
        } else {
            getServletContext().log("Error SQL en inscripción.", e);
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                  "Error en la base de datos. Consulte al administrador.");
        }
    }
}
