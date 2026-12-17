package py.uep.oped.dao;
import java.sql.*;
import java.util.*;
import py.uep.oped.config.ConexionBD;
import py.uep.oped.model.Carrera;
public class CarreraDAO {
    public List<Carrera> listar() throws SQLException {
        List<Carrera> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{call sp_carrera_listar()}");
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) lista.add(new Carrera(rs.getInt("IDCarrera"),
                rs.getString("NombreCarrera"), rs.getInt("DuracionAnos"), rs.getString("Estado")));
        }
        return lista;
    }
    public List<Map<String, Object>> listarOpciones()
        throws SQLException {

        List<Map<String, Object>> opciones = new ArrayList<>();

        String sql = "{call sp_carrera_listar()}";

        try (
            Connection cn = ConexionBD.abrir();
            CallableStatement cs = cn.prepareCall(sql);
            ResultSet rs = cs.executeQuery()
        ) {

            while (rs.next()) {

                Map<String, Object> opcion = new HashMap<>();

                opcion.put(
                    "id",
                    rs.getInt("IDCarrera")
                );

                opcion.put(
                    "nombre",
                    rs.getString("NombreCarrera")
                );

                opciones.add(opcion);
            }
        }

        return opciones;
    }
}
