package py.uep.oped.controller;
import java.io.IOException;
import java.sql.SQLException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import py.uep.oped.dao.CarreraDAO;
@WebServlet("/carreras")
public class CarreraServlet extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try { req.setAttribute("carreras", new CarreraDAO().listar()); }
        catch (SQLException ex) {
            getServletContext().log("Error al listar carreras", ex);
            resp.setStatus(500);
            req.setAttribute("error", "No fue posible consultar carreras. Revise configuración, "
                    + "permisos, servidor y procedimiento. El detalle está en el registro de Tomcat.");
        }
        req.getRequestDispatcher("/WEB-INF/views/carreras/listado.jsp").forward(req, resp);
    }
}
