package py.uep.oped.dao;

import py.uep.oped.config.ConexionBD;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Acceso a datos del módulo de calificaciones.
 * Misma línea que InscripcionDAO: ConexionBD.abrir() + CallableStatement.
 * Toda la lógica (permisos, rangos, cálculo y estado) vive en los SP.
 */
public class CalificacionDAO {

    private static final int TIEMPO_CONSULTA = 20;

    /** CALL sp_calificacion_ofertas(?)  -> ofertas que el usuario puede calificar */
    public List<Map<String, Object>> listarOfertas(int idUsuario) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_calificacion_ofertas(?)}")) {
            cs.setInt(1, idUsuario);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> o = new LinkedHashMap<>();
                    o.put("idOferta",   rs.getInt("ID_Oferta"));
                    o.put("periodo",    rs.getString("Periodo"));
                    o.put("estadoPeriodo", rs.getString("Estado_Periodo"));
                    o.put("carrera",    rs.getString("Carrera"));
                    o.put("semestre",   rs.getInt("Semestre_Materia"));
                    o.put("materia",    rs.getString("Materia"));
                    o.put("seccion",    rs.getString("Seccion"));
                    o.put("inscriptos", rs.getInt("Inscriptos"));
                    lista.add(o);
                }
            }
        }
        return lista;
    }

    /** CALL sp_calificacion_oferta_json(?, ?)  -> oferta + configuración + estudiantes */
    public String obtenerOfertaJson(int idUsuario, int idOferta) throws SQLException {
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_calificacion_oferta_json(?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            cs.setInt(2, idOferta);
            try (ResultSet rs = cs.executeQuery()) {
                return rs.next() ? rs.getString("json_resultado") : "{}";
            }
        }
    }

    /**
     * CALL sp_calificacion_estudiante_json(?, ?, ?)
     * -> estudiante + todas sus materias CONFIRMADAS del período (calificar por estudiante)
     */
    public String obtenerEstudianteJson(int idUsuario, int idEstudiante, int idPeriodo) throws SQLException {
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_calificacion_estudiante_json(?, ?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            cs.setInt(2, idEstudiante);
            cs.setInt(3, idPeriodo);
            try (ResultSet rs = cs.executeQuery()) {
                return rs.next() ? rs.getString("json_resultado") : "{}";
            }
        }
    }

    /** CALL sp_calificacion_config_guardar(?, ?, ?, ?, ?) */
    public String guardarConfig(int idUsuario, int idOferta,
                                BigDecimal p1, BigDecimal p2, BigDecimal p3) throws SQLException {
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_calificacion_config_guardar(?, ?, ?, ?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            cs.setInt(2, idOferta);
            cs.setBigDecimal(3, p1);
            cs.setBigDecimal(4, p2);
            cs.setBigDecimal(5, p3);
            try (ResultSet rs = cs.executeQuery()) {
                return rs.next() ? rs.getString("json_resultado") : "{}";
            }
        }
    }

    /**
     * CALL sp_calificacion_guardar_json(?, ?)
     * solicitudJson: {"id_oferta":10002,"notas":[{"id_inscripcion":1,"p1_examen":8,...}]}
     */
    public String guardarNotasJson(int idUsuario, String solicitudJson) throws SQLException {
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_calificacion_guardar_json(?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            cs.setString(2, solicitudJson);
            try (ResultSet rs = cs.executeQuery()) {
                return rs.next() ? rs.getString("json_resultado") : "{}";
            }
        }
    }
}
