package py.uep.oped.controller;

import java.io.IOException;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import py.uep.oped.dao.UsuarioDAO;
import py.uep.oped.model.Usuario;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession sesion = req.getSession(false);
        if (sesion != null && sesion.getAttribute("usuario") != null) {
            resp.sendRedirect(req.getContextPath() + "/inicio");
            return;
        }
        mostrarLogin(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");
        if ("registro".equals(accion)) {
            registrar(req, resp);
        } else {
            autenticar(req, resp);
        }
    }

    private void autenticar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String usuario = req.getParameter("usuario");
        String clave   = req.getParameter("clave");
        if (usuario != null) usuario = usuario.trim();

        if (usuario == null || usuario.isEmpty() || clave == null || clave.isEmpty()) {
            req.setAttribute("error", "Debe ingresar usuario y contraseña.");
            req.setAttribute("usuarioIngresado", usuario);
            mostrarLogin(req, resp);
            return;
        }

        try {
            Usuario u = usuarioDAO.buscarPorNombre(usuario);

            if (u == null || !u.getClaveHash().equals(clave)) {
                req.setAttribute("error", "Usuario o contraseña incorrectos.");
                req.setAttribute("usuarioIngresado", usuario);
                mostrarLogin(req, resp);
                return;
            }
            if (!u.estaActivo()) {
                req.setAttribute("error", "El usuario se encuentra inactivo.");
                req.setAttribute("usuarioIngresado", usuario);
                mostrarLogin(req, resp);
                return;
            }

            HttpSession sesion = req.getSession(true);
            sesion.setAttribute("usuario", u.getNombreUsuario());
            sesion.setAttribute("usuario_id", u.getIdUsuario());
            sesion.setAttribute("usuario_rol", u.getRol());
            sesion.setMaxInactiveInterval(30 * 60);

            String destino = req.getParameter("destino");
            if (destino == null || destino.isBlank() || destino.contains("/login")) {
                Object previa = sesion.getAttribute("urlPrevia");
                destino = (previa != null) ? previa.toString() : null;
            }
            sesion.removeAttribute("urlPrevia");
            if (destino == null || destino.isBlank() || destino.contains("/login")) {
                destino = req.getContextPath() + "/inicio";
            }
            resp.sendRedirect(destino);

        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo validar el acceso (error de base de datos).");
            mostrarLogin(req, resp);
        }
    }

    private void registrar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String nombre = req.getParameter("nombre_reg");
        String clave  = req.getParameter("clave_reg");
        String correo = req.getParameter("correo_reg");
        String rol    = req.getParameter("rol_reg");
        if (nombre != null) nombre = nombre.trim();
        if (correo != null) correo = correo.trim();

        if (nombre == null || nombre.isEmpty() || clave == null || clave.isEmpty()
                || correo == null || correo.isEmpty() || rol == null || rol.isEmpty()) {
            req.setAttribute("errorReg", "Complete usuario, contraseña, correo y rol.");
            req.setAttribute("tabRegistro", true);
            mostrarLogin(req, resp);
            return;
        }

        try {
            boolean creado = usuarioDAO.insertar(nombre, clave, correo, rol);
            if (creado) {
                req.setAttribute("exitoReg", "Usuario creado correctamente. Ya puede iniciar sesión.");
            } else {
                req.setAttribute("errorReg", "El nombre de usuario o el correo ya existen.");
                req.setAttribute("tabRegistro", true);
            }
        } catch (SQLException e) {
            req.setAttribute("errorReg", "No se pudo registrar (error de base de datos).");
            req.setAttribute("tabRegistro", true);
        }
        mostrarLogin(req, resp);
    }

    private void mostrarLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }
}
