package py.uep.oped.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import py.uep.oped.config.ConexionBD;
import py.uep.oped.model.Usuario;

public class UsuarioDAO {

    public Usuario buscarPorNombre(String nombre) throws SQLException {
        String sql = "SELECT ID_Usuario, Nombre_Usuario, Clave_Hash, Rol, Estado "
                   + "FROM Usuario WHERE Nombre_Usuario = ?";
        try (Connection cn = ConexionBD.abrir();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, nombre);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Usuario(
                        rs.getInt("ID_Usuario"),
                        rs.getString("Nombre_Usuario"),
                        rs.getString("Clave_Hash"),
                        rs.getString("Rol"),
                        rs.getString("Estado"));
                }
            }
        }
        return null;
    }

    public boolean insertar(String nombre, String clave, String correo, String rol) throws SQLException {
        String sql = "INSERT INTO Usuario (Nombre_Usuario, Clave_Hash, Correo, Rol, Estado) "
                   + "VALUES (?, ?, ?, ?, 'ACTIVO')";
        try (Connection cn = ConexionBD.abrir();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, clave);
            ps.setString(3, correo);
            ps.setString(4, rol);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {

            if (e.getErrorCode() == 1062) return false;
            throw e;
        }
    }
}
