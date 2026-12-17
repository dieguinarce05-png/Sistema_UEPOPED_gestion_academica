package py.uep.oped.dao;

import py.uep.oped.config.ConexionBD;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Datos de la pantalla académica unificada (listado general, combo de materias y plan de estudio).
 * El alcance por rol (qué ve cada usuario) lo decide la base de datos
 * (fn_ve_oferta / fn_ve_estudiante), no el navegador.
 */
public class AcademicoDAO {

    private static final int TIEMPO_CONSULTA = 20;

    /** CALL sp_academico_ofertas(usuario, periodo, carrera, semestre) - NULL = sin filtrar */
    public List<Map<String, Object>> listarOfertas(int idUsuario, Integer idPeriodo,
                                                   Integer idCarrera, Integer semestre) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_academico_ofertas(?, ?, ?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            entero(cs, 2, idPeriodo);
            entero(cs, 3, idCarrera);
            entero(cs, 4, semestre);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> o = new LinkedHashMap<>();
                    o.put("idOferta",     rs.getInt("ID_Oferta"));
                    o.put("idPeriodo",    rs.getInt("ID_Periodo"));
                    o.put("estadoPeriodo", rs.getString("Estado_Periodo"));
                    o.put("idCarrera",    rs.getInt("ID_Carrera"));
                    o.put("carrera",      rs.getString("Carrera"));
                    o.put("semestre",     rs.getInt("Semestre_Materia"));
                    o.put("materia",      rs.getString("Materia"));
                    o.put("seccion",      rs.getString("Seccion"));
                    o.put("profesor",     rs.getString("Profesor"));
                    o.put("inscriptos",   rs.getInt("Inscriptos"));
                    lista.add(o);
                }
            }
        }
        return lista;
    }

    /** CALL sp_academico_listado(usuario, periodo, carrera, semestre, oferta, texto) */
    public List<Map<String, Object>> listar(int idUsuario, Integer idPeriodo, Integer idCarrera,
                                            Integer semestre, Integer idOferta, String texto)
            throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_academico_listado(?, ?, ?, ?, ?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            entero(cs, 2, idPeriodo);
            entero(cs, 3, idCarrera);
            entero(cs, 4, semestre);
            entero(cs, 5, idOferta);
            cs.setString(6, texto == null ? "" : texto);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> f = new LinkedHashMap<>();
                    f.put("idInscripcion",     rs.getInt("ID_Inscripcion"));
                    f.put("idEstudiante",      rs.getInt("ID_Estudiante"));
                    f.put("estudiante",        rs.getString("Estudiante"));
                    f.put("documento",         rs.getString("Documento"));
                    f.put("carrera",           rs.getString("Carrera"));
                    f.put("periodo",           rs.getString("Periodo"));
                    f.put("semestre",          rs.getInt("Semestre_Materia"));
                    f.put("materia",           rs.getString("Materia"));
                    f.put("seccion",           rs.getString("Seccion"));
                    f.put("profesor",          rs.getString("Profesor"));
                    f.put("estadoInscripcion", rs.getString("Estado_Inscripcion"));
                    f.put("estadoMateria",     rs.getString("Estado_Materia"));
                    BigDecimal nota = rs.getBigDecimal("Nota_Final");
                    f.put("notaFinal", nota);   // null cuando todavía no tiene nota
                    // Notas parciales (null = sin cargar)
                    f.put("parcial1",    rs.getBigDecimal("Parcial1"));
                    f.put("parcial2",    rs.getBigDecimal("Parcial2"));
                    f.put("parcial3",    rs.getBigDecimal("Parcial3"));
                    f.put("examenFinal", rs.getBigDecimal("Examen_Final"));
                    lista.add(f);
                }
            }
        }
        return lista;
    }

    // ------------------------------------------------------------------
    //  PLAN DE ESTUDIO (solo consulta) - database/plan_estudio.sql
    // ------------------------------------------------------------------

    /**
     * CALL sp_plan_malla(usuario, carrera): una fila por materia del plan vigente.
     * Para un estudiante con cuenta vinculada la base usa siempre su carrera.
     */
    public List<Map<String, Object>> listarMalla(int idUsuario, Integer idCarrera) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_plan_malla(?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            entero(cs, 2, idCarrera);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> f = filaMateriaPlan(rs);
                    f.put("idPlan",        rs.getInt("ID_Plan"));
                    f.put("version",       rs.getString("Version"));
                    f.put("anioVigencia",  rs.getInt("Anio_Vigencia"));
                    f.put("idCarrera",     rs.getInt("ID_Carrera"));
                    f.put("carrera",       rs.getString("Nombre_Carrera"));
                    f.put("duracionAnios", rs.getInt("Duracion_Anos"));
                    lista.add(f);
                }
            }
        }
        return lista;
    }

    /**
     * CALL sp_plan_avance_estudiante(usuario, estudiante) -> {estudiante:{...}, materias:[...]}
     * idEstudiante null = el estudiante vinculado a la cuenta (rol ESTUDIANTE).
     * El procedimiento devuelve dos resultados: la cabecera y las materias.
     */
    public Map<String, Object> obtenerAvance(int idUsuario, Integer idEstudiante) throws SQLException {
        Map<String, Object> respuesta = new LinkedHashMap<>();
        List<Map<String, Object>> materias = new ArrayList<>();
        try (Connection cn = ConexionBD.abrir();
             CallableStatement cs = cn.prepareCall("{CALL sp_plan_avance_estudiante(?, ?)}")) {
            cs.setQueryTimeout(TIEMPO_CONSULTA);
            cs.setInt(1, idUsuario);
            entero(cs, 2, idEstudiante);

            boolean hayResultado = cs.execute();
            // Resultado 1: cabecera del estudiante y del plan
            if (hayResultado) {
                try (ResultSet rs = cs.getResultSet()) {
                    if (rs.next()) {
                        Map<String, Object> e = new LinkedHashMap<>();
                        e.put("idEstudiante",  rs.getInt("ID_Estudiante"));
                        e.put("nombre",        rs.getString("Nombre_Completo"));
                        e.put("documento",     rs.getString("Documento"));
                        e.put("anioIngreso",   rs.getInt("Anio_Ingreso"));
                        e.put("estado",        rs.getString("Estado"));
                        e.put("idCarrera",     rs.getInt("ID_Carrera"));
                        e.put("carrera",       rs.getString("Nombre_Carrera"));
                        e.put("duracionAnios", rs.getInt("Duracion_Anos"));
                        e.put("idPlan",        rs.getInt("ID_Plan"));
                        e.put("version",       rs.getString("Version"));
                        e.put("anioVigencia",  rs.getInt("Anio_Vigencia"));
                        respuesta.put("estudiante", e);
                    }
                }
            }
            // Resultado 2: materias del plan con su situación
            if (cs.getMoreResults()) {
                try (ResultSet rs = cs.getResultSet()) {
                    while (rs.next()) {
                        Map<String, Object> f = filaMateriaPlan(rs);
                        f.put("estado",                 rs.getString("Estado_Materia"));
                        f.put("notaFinal",              rs.getBigDecimal("Nota_Final"));   // null = sin nota
                        f.put("periodo",                rs.getString("Periodo"));
                        f.put("correlativasPendientes", lista(rs.getString("Correlativas_Pendientes")));
                        materias.add(f);
                    }
                }
            }
        }
        respuesta.put("materias", materias);
        return respuesta;
    }

    /** Columnas comunes de una materia del plan (malla y avance). */
    private static Map<String, Object> filaMateriaPlan(ResultSet rs) throws SQLException {
        Map<String, Object> f = new LinkedHashMap<>();
        f.put("semestre",     rs.getInt("Semestre"));
        f.put("idMateria",    rs.getInt("ID_Materia"));
        f.put("materia",      rs.getString("Nombre_Materia"));
        f.put("creditos",     rs.getInt("Creditos"));
        f.put("tipo",         rs.getString("Tipo"));
        f.put("correlativas", lista(rs.getString("Correlativas")));
        return f;
    }

    /** "A | B | C" (GROUP_CONCAT del SP) -> ["A", "B", "C"]; null -> [] */
    private static List<String> lista(String texto) {
        List<String> l = new ArrayList<>();
        if (texto == null || texto.isBlank()) return l;
        for (String s : texto.split(" \\| ")) if (!s.isBlank()) l.add(s.trim());
        return l;
    }

    private static void entero(CallableStatement cs, int pos, Integer valor) throws SQLException {
        if (valor == null) cs.setNull(pos, Types.INTEGER);
        else cs.setInt(pos, valor);
    }
}
