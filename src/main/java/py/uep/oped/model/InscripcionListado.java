package py.uep.oped.model;

/**
 * Una fila del listado de inscripciones (sp_inscripcion_listado):
 * una materia INSCRIPTA o PENDIENTE de un estudiante, con su motivo.
 */
public class InscripcionListado {

    private int idEstudiante;
    private String estudiante;
    private String documento;
    private String carrera;
    private int semestre;
    private String materia;
    private String seccion;
    private String profesor;
    private String situacion;   // INSCRIPTA | PENDIENTE
    private String estado;      // p. ej. CONFIRMADA / CURSANDO
    private String motivo;

    public int getIdEstudiante() { return idEstudiante; }
    public void setIdEstudiante(int idEstudiante) { this.idEstudiante = idEstudiante; }

    public String getEstudiante() { return estudiante; }
    public void setEstudiante(String estudiante) { this.estudiante = estudiante; }

    public String getDocumento() { return documento; }
    public void setDocumento(String documento) { this.documento = documento; }

    public String getCarrera() { return carrera; }
    public void setCarrera(String carrera) { this.carrera = carrera; }

    public int getSemestre() { return semestre; }
    public void setSemestre(int semestre) { this.semestre = semestre; }

    public String getMateria() { return materia; }
    public void setMateria(String materia) { this.materia = materia; }

    public String getSeccion() { return seccion; }
    public void setSeccion(String seccion) { this.seccion = seccion; }

    public String getProfesor() { return profesor; }
    public void setProfesor(String profesor) { this.profesor = profesor; }

    public String getSituacion() { return situacion; }
    public void setSituacion(String situacion) { this.situacion = situacion; }

    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }

    public String getMotivo() { return motivo; }
    public void setMotivo(String motivo) { this.motivo = motivo; }
}
