package py.uep.oped.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class ConexionBD {

    private ConexionBD() {
    }

    public static Connection abrir() throws SQLException {

        String url = System.getenv("ACADEMICO_DB_URL");
        String usuario = System.getenv("ACADEMICO_DB_USER");
        String clave = System.getenv("ACADEMICO_DB_PASSWORD");

        if (url == null || usuario == null || clave == null) {
            throw new SQLException(
                "Configure ACADEMICO_DB_URL, ACADEMICO_DB_USER "
                + "y ACADEMICO_DB_PASSWORD antes de iniciar NetBeans/Tomcat."
            );
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {
            throw new SQLException(
                "No se encontró MySQL Connector/J en la aplicación web.",
                ex
            );
        }

        return DriverManager.getConnection(url, usuario, clave);
    }
}
