package py.uep.oped.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(urlPatterns={"/inicio", "/profesores", "/reportes"})
public class PaginaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String ruta = req.getServletPath();
        String vista;

        if ("/inicio".equals(ruta)) {
            vista = "inicio.jsp";

        } else {
            String titulo;
            String detalle;
            String tareas;

            switch (ruta) {
                case "/profesores" -> {
                    titulo  = "Profesores";
                    detalle = "Gestión de profesores y sus especialidades.";
                    tareas  = "Migrar el CRUD de profesores (alta, consulta, edición, baja)"
                            + "|Consultas de especialidades por profesor"
                            + "|Validaciones del módulo";
                }
                default -> {
                    titulo  = "Reportes";
                    detalle = "Calificaciones y reportes del sistema.";
                    tareas  = "Listar inscriptos por oferta"
                            + "|Registrar notas y mostrar estado"
                            + "|Migrar y ampliar los reportes";
                }
            }

            req.setAttribute("titulo", titulo);
            req.setAttribute("detalle", detalle);
            req.setAttribute("tareas", tareas);
            vista = "pendiente.jsp";
        }

        req.getRequestDispatcher("/WEB-INF/views/" + vista).forward(req, resp);
    }
}
