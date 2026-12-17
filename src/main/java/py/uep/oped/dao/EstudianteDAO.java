package py.uep.oped.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import py.uep.oped.config.ConexionBD;
import py.uep.oped.model.Estudiante;

public class EstudianteDAO {

    private static final String COLUMNAS =
            "ID_Estudiante, Nombre_Completo, Documento, Fecha_Nacimiento, Anio_Ingreso, ID_Carrera";

    private Estudiante mapear(ResultSet rs) throws SQLException {
        Estudiante est = new Estudiante();
        est.setIdEstudiante(rs.getInt("ID_Estudiante"));
        est.setNombreCompleto(rs.getString("Nombre_Completo"));
        est.setDocumento(rs.getString("Documento"));
        Date fechaSql = rs.getDate("Fecha_Nacimiento");
        if (fechaSql != null) {
            est.setFechaNacimiento(fechaSql.toLocalDate());
        }
        est.setAnioIngreso(rs.getInt("Anio_Ingreso"));
        int idCarrera = rs.getInt("ID_Carrera");
        est.setIdCarrera(rs.wasNull() ? null : idCarrera);
        est.setEstado(null);
        return est;
    }

    public List<Estudiante> listarPorCarrera(Integer idCarrera) {
        List<Estudiante> lista = new ArrayList<>();
        String sql = "SELECT " + COLUMNAS + " FROM estudiante";

        if (idCarrera != null) {
            sql += " WHERE ID_Carrera = ?";
        }
        sql += " ORDER BY Nombre_Completo ASC";

        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {

            if (idCarrera != null) {
                ps.setInt(1, idCarrera);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Estudiante> listar() throws SQLException {
        List<Estudiante> lista = new ArrayList<>();
        String sql = "SELECT " + COLUMNAS + " FROM estudiante";

        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public void insertar(Estudiante est) throws SQLException {

        String sql = "INSERT INTO estudiante " +
                "(ID_Estudiante, Nombre_Completo, Documento, Fecha_Nacimiento, Anio_Ingreso, ID_Carrera) " +
                "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, siguienteId(con));
            ps.setString(2, est.getNombreCompleto());
            ps.setString(3, est.getDocumento());
            ps.setDate(4, Date.valueOf(est.getFechaNacimiento()));
            ps.setInt(5, est.getAnioIngreso());
            if (est.getIdCarrera() != null) {
                ps.setInt(6, est.getIdCarrera());
            } else {
                ps.setNull(6, Types.INTEGER);
            }
            ps.executeUpdate();
        }
    }

    public void modificar(Estudiante est) throws SQLException {
        String sql = "UPDATE estudiante SET Nombre_Completo = ?, Documento = ?, " +
                "Fecha_Nacimiento = ?, Anio_Ingreso = ?, ID_Carrera = ? WHERE ID_Estudiante = ?";

        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, est.getNombreCompleto());
            ps.setString(2, est.getDocumento());
            ps.setDate(3, Date.valueOf(est.getFechaNacimiento()));
            ps.setInt(4, est.getAnioIngreso());
            if (est.getIdCarrera() != null) {
                ps.setInt(5, est.getIdCarrera());
            } else {
                ps.setNull(5, Types.INTEGER);
            }
            ps.setInt(6, est.getIdEstudiante());
            ps.executeUpdate();
        }
    }

    public void eliminar(int id) throws SQLException {
        String sql = "DELETE FROM estudiante WHERE ID_Estudiante = ?";
        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    private int siguienteId(Connection con) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("SELECT COALESCE(MAX(ID_Estudiante), 0) + 1 FROM estudiante");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 1;
        }
    }

    public Estudiante obtenerPrimero() throws SQLException {
        String sql = "SELECT " + COLUMNAS + " FROM estudiante ORDER BY ID_Estudiante ASC LIMIT 1";
        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return mapear(rs);
            }
        }
        return null;
    }

    public Estudiante buscarPorDocumento(String documento) throws SQLException {
        String sql = "SELECT " + COLUMNAS + " FROM estudiante WHERE Documento = ?";
        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, documento);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public List<Integer> obtenerTodosLosIds() throws SQLException {
        List<Integer> listaIds = new ArrayList<>();
        String sql = "SELECT ID_Estudiante FROM estudiante ORDER BY ID_Estudiante ASC";
        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                listaIds.add(rs.getInt("ID_Estudiante"));
            }
        }
        return listaIds;
    }

    public Estudiante obtenerPorId(int id) throws SQLException {
        String sql = "SELECT " + COLUMNAS + " FROM estudiante WHERE ID_Estudiante = ?";
        try (Connection con = ConexionBD.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }
}
