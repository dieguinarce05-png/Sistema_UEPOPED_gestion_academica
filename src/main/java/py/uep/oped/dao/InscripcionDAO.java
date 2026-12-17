package py.uep.oped.dao;

import py.uep.oped.config.ConexionBD;
import py.uep.oped.model.InscripcionListado;
import py.uep.oped.model.Periodo;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Acceso a datos del módulo de inscripción.
 * Mismo patrón que CarreraDAO: ConexionBD.abrir() + CallableStatement
 * + try-with-resources.
 */
public class InscripcionDAO {

    /** Segundos máximos que espera una consulta antes de cancelarse. */
    private static final int TIEMPO_CONSULTA = 20;

    /** CALL sp_periodo_listar_abiertos() */
    public List<Periodo> listarPeriodosAbiertos() throws SQLException {
        List<Periodo> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_periodo_listar_abiertos()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(new Periodo(rs.getInt("ID_Periodo"), rs.getString("Descripcion")));
            }
        }
        return lista;
    }

    /** CALL sp_periodo_listar()  -> todos los períodos, para el listado */
    public List<Periodo> listarPeriodos() throws SQLException {
        List<Periodo> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_periodo_listar()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(new Periodo(rs.getInt("ID_Periodo"), rs.getString("Descripcion")));
            }
        }
        return lista;
    }

    /**
     * CALL sp_periodo_listar_detalle()
     * Todos los períodos con año, semestre lectivo y estado, para los
     * combos «Año lectivo» y «Período» de la pantalla de inscripción.
     */
    public List<Periodo> listarPeriodosDetalle() throws SQLException {
        List<Periodo> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_periodo_listar_detalle()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(new Periodo(rs.getInt("ID_Periodo"),
                                      rs.getString("Descripcion"),
                                      rs.getInt("Anio"),
                                      rs.getInt("Numero_Semestre"),
                                      rs.getString("Estado")));
            }
        }
        return lista;
    }

    /**
     * CALL sp_estudiante_buscar_filtrado(?, ?)
     * Buscador por nombre o documento con filtro opcional de carrera.
     *
     * @param termino    texto a buscar (puede ser "" si se indica carrera)
     * @param idCarrera  null = todas las carreras
     */
    public List<Map<String, Object>> buscarEstudiantes(String termino, Integer idCarrera)
            throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_estudiante_buscar_filtrado(?, ?)}")) {

            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setString(1, termino);
            if (idCarrera == null) cs.setNull(2, Types.INTEGER); else cs.setInt(2, idCarrera);

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> e = new LinkedHashMap<>();
                    e.put("idEstudiante", rs.getInt("ID_Estudiante"));
                    e.put("nombre",       rs.getString("Nombre_Completo"));
                    e.put("documento",    rs.getString("Documento"));
                    e.put("idCarrera",    rs.getObject("ID_Carrera") == null ? null : rs.getInt("ID_Carrera"));
                    e.put("carrera",      rs.getString("Nombre_Carrera"));
                    e.put("estado",       rs.getString("Estado"));
                    lista.add(e);
                }
            }
        }
        return lista;
    }

    /**
     * CALL sp_estudiante_buscar_incremental(?)  (tu SP existente)
     * Devuelve solo los datos necesarios para el buscador.
     * Se conserva sin cambios; la pantalla de inscripción ahora usa
     * buscarEstudiantes(termino, idCarrera).
     */
    public List<Map<String, Object>> buscarEstudiantes(String termino) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_estudiante_buscar_incremental(?)}")) {

            cs.setString(1, termino);

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> e = new LinkedHashMap<>();
                    e.put("idEstudiante", rs.getInt("ID_Estudiante"));
                    e.put("nombre",       rs.getString("Nombre_Completo"));
                    e.put("documento",    rs.getString("Documento"));
                    e.put("estado",       rs.getString("Estado"));
                    lista.add(e);
                }
            }
        }
        return lista;
    }

    /** CALL sp_oferta_inscripcion_json(?, ?)  -> el SP ya devuelve el JSON armado */
    public String obtenerOfertasJson(int idEstudiante, int idPeriodo) throws SQLException {
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_oferta_inscripcion_json(?, ?)}")) {

            cs.setInt(1, idEstudiante);
            cs.setInt(2, idPeriodo);

            try (ResultSet rs = cs.executeQuery()) {
                return rs.next() ? rs.getString("json_resultado") : "{}";
            }
        }
    }

    /**
     * CALL sp_inscripcion_registrar_json(?)
     * solicitudJson: {"id_estudiante":1001,"id_periodo":202602,"ofertas":[10001,10002]}
     */
    public String registrarJson(String solicitudJson) throws SQLException {
        try (Connection cn = ConexionBD.abrir()) {

            // Si otra sesión (por ejemplo Workbench con una transacción sin
            // COMMIT) bloquea las filas, esperar 10 s y no 50 s (valor por
            // defecto de MySQL): así la pantalla recibe un error y no se cuelga.
            try (Statement st = cn.createStatement()) {
                st.execute("SET SESSION innodb_lock_wait_timeout = 10");
            }

            try (CallableStatement cs = cn.prepareCall("{CALL sp_inscripcion_registrar_json(?)}")) {
                cs.setQueryTimeout(TIEMPO_CONSULTA);
                cs.setString(1, solicitudJson);

                try (ResultSet rs = cs.executeQuery()) {
                    return rs.next() ? rs.getString("json_resultado") : "{}";
                }
            }
        }
    }

    /**
     * CALL sp_inscripcion_revision(usuario, periodo, carrera, semestre, estado, texto)
     * Inscripciones para confirmar o anular (solo ADMINISTRADOR; lo valida la base).
     * El SP devuelve una fila por materia; aquí se agrupan por inscripción.
     *
     * @param estado PENDIENTE | CONFIRMADA | ANULADA | null (todas)
     */
    public List<Map<String, Object>> listarRevision(int idUsuario, Integer idPeriodo, Integer idCarrera,
                                                    Integer semestre, String estado, String texto)
            throws SQLException {
        Map<Integer, Map<String, Object>> porInscripcion = new LinkedHashMap<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_inscripcion_revision(?, ?, ?, ?, ?, ?)}")) {

            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            if (idPeriodo == null) cs.setNull(2, Types.INTEGER); else cs.setInt(2, idPeriodo);
            if (idCarrera == null) cs.setNull(3, Types.INTEGER); else cs.setInt(3, idCarrera);
            if (semestre  == null) cs.setNull(4, Types.INTEGER); else cs.setInt(4, semestre);
            if (estado    == null) cs.setNull(5, Types.VARCHAR); else cs.setString(5, estado);
            cs.setString(6, texto == null ? "" : texto);

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    int id = rs.getInt("ID_Inscripcion");
                    Map<String, Object> ins = porInscripcion.get(id);
                    if (ins == null) {
                        ins = new LinkedHashMap<>();
                        ins.put("idInscripcion", id);
                        ins.put("estado",        rs.getString("Estado_Inscripcion"));
                        ins.put("fecha",         rs.getString("Fecha_Inscripcion"));
                        ins.put("idEstudiante",  rs.getInt("ID_Estudiante"));
                        ins.put("estudiante",    rs.getString("Estudiante"));
                        ins.put("documento",     rs.getString("Documento"));
                        ins.put("carrera",       rs.getString("Carrera"));
                        ins.put("periodo",       rs.getString("Periodo"));
                        ins.put("estadoPeriodo", rs.getString("Estado_Periodo"));
                        ins.put("tieneNotas",    rs.getInt("Tiene_Notas") == 1);
                        ins.put("materias",      new ArrayList<Map<String, Object>>());
                        porInscripcion.put(id, ins);
                    }
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("idOferta",     rs.getInt("ID_Oferta"));
                    m.put("semestre",     rs.getInt("Semestre_Materia"));
                    m.put("materia",      rs.getString("Materia"));
                    m.put("creditos",     rs.getInt("Creditos"));
                    m.put("seccion",      rs.getString("Seccion"));
                    m.put("estado",       rs.getString("Estado_Materia"));
                    m.put("correlativas", rs.getString("Correlativas"));   // null = sin correlativas
                    @SuppressWarnings("unchecked")
                    List<Map<String, Object>> materias = (List<Map<String, Object>>) ins.get("materias");
                    materias.add(m);
                }
            }
        }
        return new ArrayList<>(porInscripcion.values());
    }

    /**
     * CALL sp_inscripcion_cambiar_estado(usuario, inscripcion, estado)
     * PENDIENTE -> CONFIRMADA | ANULADA. Las reglas (rol, período, notas) están en el SP.
     */
    public String cambiarEstado(int idUsuario, int idInscripcion, String estado) throws SQLException {
        try (Connection cn = ConexionBD.abrir()) {
            try (Statement st = cn.createStatement()) {
                st.execute("SET SESSION innodb_lock_wait_timeout = 10");
            }
            try (CallableStatement cs = cn.prepareCall("{CALL sp_inscripcion_cambiar_estado(?, ?, ?)}")) {
                cs.setQueryTimeout(TIEMPO_CONSULTA);
                cs.setInt(1, idUsuario);
                cs.setInt(2, idInscripcion);
                cs.setString(3, estado);
                try (ResultSet rs = cs.executeQuery()) {
                    return rs.next() ? rs.getString("json_resultado") : "{}";
                }
            }
        }
    }

    /**
     * CALL sp_inscripcion_listado(?, ?, ?, ?)
     * Materias INSCRIPTAS y PENDIENTES (con motivo) del período.
     *
     * @param idCarrera    null = todas
     * @param situacion    TODAS | INSCRIPTAS | PENDIENTES
     * @param idEstudiante null = todos
     */
    public List<InscripcionListado> listarInscripciones(int idPeriodo, Integer idCarrera,
                                                        String situacion, Integer idEstudiante)
            throws SQLException {

        List<InscripcionListado> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_inscripcion_listado(?, ?, ?, ?)}")) {

            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idPeriodo);
            if (idCarrera == null) cs.setNull(2, Types.INTEGER); else cs.setInt(2, idCarrera);
            cs.setString(3, situacion);
            if (idEstudiante == null) cs.setNull(4, Types.INTEGER); else cs.setInt(4, idEstudiante);

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    InscripcionListado f = new InscripcionListado();
                    f.setIdEstudiante(rs.getInt("ID_Estudiante"));
                    f.setEstudiante(rs.getString("Estudiante"));
                    f.setDocumento(rs.getString("Documento"));
                    f.setCarrera(rs.getString("Carrera"));
                    f.setSemestre(rs.getInt("Semestre"));
                    f.setMateria(rs.getString("Materia"));
                    f.setSeccion(rs.getString("Seccion"));
                    f.setProfesor(rs.getString("Profesor"));
                    f.setSituacion(rs.getString("Situacion"));
                    f.setEstado(rs.getString("Estado"));
                    f.setMotivo(rs.getString("Motivo"));
                    lista.add(f);
                }
            }
        }
        return lista;
    }
}
