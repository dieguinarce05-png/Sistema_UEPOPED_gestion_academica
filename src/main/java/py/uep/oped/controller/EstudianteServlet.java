package py.uep.oped.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import py.uep.oped.dao.EstudianteDAO;
import py.uep.oped.dao.CarreraDAO;
import py.uep.oped.model.Estudiante;
import com.google.gson.Gson;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/estudiantes")
public class EstudianteServlet extends HttpServlet {

    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final CarreraDAO carreraDAO = new CarreraDAO();
    private final Gson gson = new Gson();

    private void cargarCarreras(HttpServletRequest request) {
        try {
            request.setAttribute("carreras", carreraDAO.listar());
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");
        String buscarDocumento = request.getParameter("buscarDocumento");
        HttpSession session = request.getSession();

        if (accion == null) {
            accion = "formulario";
        }

        Object mensajePost = session.getAttribute("mensajePost");
        if (mensajePost != null) {
            request.setAttribute("info", mensajePost);
            session.removeAttribute("mensajePost");
        }

        List<Integer> listaIds = (List<Integer>) session.getAttribute("listaIdsEstudiantes");
        Integer indiceActual = (Integer) session.getAttribute("indiceEstudianteActual");

        try {
            if (listaIds == null) {
                listaIds = estudianteDAO.obtenerTodosLosIds();
                session.setAttribute("listaIdsEstudiantes", listaIds);
                indiceActual = 0;
                session.setAttribute("indiceEstudianteActual", indiceActual);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        if (buscarDocumento != null && !buscarDocumento.trim().isEmpty()) {
            try {
                Estudiante estudianteEncontrado = estudianteDAO.buscarPorDocumento(buscarDocumento.trim());
                if (estudianteEncontrado != null) {
                    if (listaIds != null) {
                        int nuevoIndice = listaIds.indexOf(estudianteEncontrado.getIdEstudiante());
                        if (nuevoIndice != -1) {
                            indiceActual = nuevoIndice;
                            session.setAttribute("indiceEstudianteActual", indiceActual);
                        }
                    }
                    request.setAttribute("estudiante", estudianteEncontrado);
                    request.setAttribute("info", "Estudiante localizado con éxito.");
                } else {
                    request.setAttribute("info", "No se encontró ningún estudiante con el documento: " + buscarDocumento);
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            cargarCarreras(request);
            request.setAttribute("posicionActual", (listaIds != null && !listaIds.isEmpty()) ? (indiceActual + 1) : 0);
            request.setAttribute("totalRegistros", (listaIds != null) ? listaIds.size() : 0);
            request.getRequestDispatcher("/WEB-INF/views/estudiantes/formulario.jsp").forward(request, response);
            return;
        }

        switch (accion) {
            case "formulario":
                try {
                    if (listaIds != null && !listaIds.isEmpty()) {
                        Integer idActual = listaIds.get(indiceActual);
                        Estudiante est = estudianteDAO.obtenerPorId(idActual);
                        request.setAttribute("estudiante", est);
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                }
                cargarCarreras(request);
                request.setAttribute("posicionActual", (listaIds != null && !listaIds.isEmpty()) ? (indiceActual + 1) : 0);
                request.setAttribute("totalRegistros", (listaIds != null) ? listaIds.size() : 0);
                request.getRequestDispatcher("/WEB-INF/views/estudiantes/formulario.jsp").forward(request, response);
                break;

            case "primero":
                if (listaIds != null && !listaIds.isEmpty()) {
                    indiceActual = 0;
                    session.setAttribute("indiceEstudianteActual", indiceActual);
                }
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
                break;

            case "anterior":
                if (listaIds != null && indiceActual > 0) {
                    indiceActual--;
                    session.setAttribute("indiceEstudianteActual", indiceActual);
                }
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
                break;

            case "siguiente":
                if (listaIds != null && indiceActual < (listaIds.size() - 1)) {
                    indiceActual++;
                    session.setAttribute("indiceEstudianteActual", indiceActual);
                }
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
                break;

            case "ultimo":
                if (listaIds != null && !listaIds.isEmpty()) {
                    indiceActual = listaIds.size() - 1;
                    session.setAttribute("indiceEstudianteActual", indiceActual);
                }
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
                break;

            case "listar":
                request.getRequestDispatcher("/WEB-INF/views/estudiantes/listado.jsp").forward(request, response);
                break;

            case "listarJson":
                procesarListarJson(request, response);
                break;

            default:
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        if ("enviarCorreo".equals(accion)) {
            procesarEnviarCorreo(request, response);
            return;
        }

        HttpSession session = request.getSession();

        try {
            if ("eliminar".equals(accion)) {

                int id = parsearEntero(request.getParameter("idEstudiante"), 0);
                if (id > 0) {
                    estudianteDAO.eliminar(id);
                    session.setAttribute("mensajePost", "Estudiante eliminado correctamente.");
                } else {
                    session.setAttribute("mensajePost", "No hay un estudiante seleccionado para eliminar.");
                }

                session.removeAttribute("listaIdsEstudiantes");
                session.setAttribute("indiceEstudianteActual", 0);
                response.sendRedirect(request.getContextPath() + "/estudiantes?accion=primero");
                return;
            }

            Estudiante est = construirDesdeRequest(request);
            if (est.getIdEstudiante() > 0) {
                estudianteDAO.modificar(est);
                session.setAttribute("mensajePost", "Estudiante modificado correctamente.");
            } else {
                estudianteDAO.insertar(est);
                session.setAttribute("mensajePost", "Estudiante agregado correctamente.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            String detalle = (e.getMessage() != null) ? e.getMessage().toLowerCase() : "";
            String msg;
            if (detalle.contains("duplicate")) {
                msg = "El documento ya está registrado para otro estudiante.";
            } else if (detalle.contains("foreign key")) {
                msg = "No se puede eliminar: el estudiante tiene registros asociados (matrículas).";
            } else {
                msg = "No se pudo completar la operación. Verifique los datos e intente nuevamente.";
            }
            session.setAttribute("mensajePost", msg);
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("mensajePost", "Datos inválidos. Revise fecha, año y campos obligatorios.");
        }

        session.removeAttribute("listaIdsEstudiantes");
        response.sendRedirect(request.getContextPath() + "/estudiantes?accion=formulario");
    }

    private Estudiante construirDesdeRequest(HttpServletRequest request) {
        Estudiante est = new Estudiante();
        est.setIdEstudiante(parsearEntero(request.getParameter("idEstudiante"), 0));
        est.setNombreCompleto(request.getParameter("nombreCompleto"));
        est.setDocumento(request.getParameter("documento"));

        String fecha = request.getParameter("fechaNacimiento");
        if (fecha != null && !fecha.trim().isEmpty()) {
            est.setFechaNacimiento(LocalDate.parse(fecha.trim()));
        }
        est.setAnioIngreso(parsearEntero(request.getParameter("anioIngreso"), 0));

        String idCarrera = request.getParameter("idCarrera");
        est.setIdCarrera((idCarrera != null && !idCarrera.trim().isEmpty())
                ? Integer.valueOf(idCarrera.trim()) : null);

        String estado = request.getParameter("estado");
        est.setEstado((estado != null && !estado.trim().isEmpty()) ? estado : "ACTIVO");
        return est;
    }

    private int parsearEntero(String valor, int porDefecto) {
        if (valor == null) return porDefecto;
        try {
            return Integer.parseInt(valor.trim());
        } catch (NumberFormatException e) {
            return porDefecto;
        }
    }

    private void procesarListarJson(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idCarreraParam = request.getParameter("id_carrera");
        Integer idCarrera = (idCarreraParam != null && !idCarreraParam.trim().isEmpty() && !"null".equals(idCarreraParam))
                ? Integer.parseInt(idCarreraParam) : null;

        List<Estudiante> lista = estudianteDAO.listarPorCarrera(idCarrera);
        String json = this.gson.toJson(lista);

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
    }

    private void procesarEnviarCorreo(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String correo = request.getParameter("correo");
        String formato = request.getParameter("formato");

        Map<String, String> resultado = new HashMap<>();
        resultado.put("mensaje", "Simulación: Listado enviado a " + correo + " en formato " + formato);

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print(this.gson.toJson(resultado));
    }
}
