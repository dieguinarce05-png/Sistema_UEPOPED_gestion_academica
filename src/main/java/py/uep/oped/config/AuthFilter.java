package py.uep.oped.config;

import java.io.IOException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String contexto = req.getContextPath();
        String ruta = req.getRequestURI().substring(contexto.length());

        if (esPublica(ruta)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession sesion = req.getSession(false);
        boolean logueado = (sesion != null && sesion.getAttribute("usuario") != null);

        if (logueado) {
            chain.doFilter(request, response);
        } else {

            String destino = req.getRequestURI();
            if (req.getQueryString() != null) destino += "?" + req.getQueryString();

            req.getSession(true).setAttribute("urlPrevia", destino);
            resp.sendRedirect(contexto + "/login?destino="
                    + java.net.URLEncoder.encode(destino, "UTF-8"));
        }
    }

    private boolean esPublica(String ruta) {
        if (ruta == null || ruta.isEmpty() || ruta.equals("/")) return true;
        return ruta.equals("/inicio")
            || ruta.equals("/login")
            || ruta.equals("/logout")
            || ruta.equals("/index.jsp")
            || ruta.startsWith("/css/")
            || ruta.startsWith("/js/")
            || ruta.startsWith("/img/");
    }
}
