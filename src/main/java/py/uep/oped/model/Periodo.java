package py.uep.oped.model;

/** Período académico mostrado en los combos de inscripción y listado. */
public class Periodo {

    private int idPeriodo;
    private String descripcion;
    /** Año lectivo (ej. 2026). 0 si el SP usado no lo devuelve. */
    private int anio;
    /** Semestre lectivo dentro del año: 1 o 2. 0 si el SP no lo devuelve. */
    private int numeroSemestre;
    /** PLANIFICADO | ABIERTO | CERRADO. null si el SP no lo devuelve. */
    private String estado;

    public Periodo() { }

    public Periodo(int idPeriodo, String descripcion) {
        this.idPeriodo = idPeriodo;
        this.descripcion = descripcion;
    }

    public Periodo(int idPeriodo, String descripcion, int anio, int numeroSemestre, String estado) {
        this(idPeriodo, descripcion);
        this.anio = anio;
        this.numeroSemestre = numeroSemestre;
        this.estado = estado;
    }

    public int getIdPeriodo() { return idPeriodo; }
    public void setIdPeriodo(int idPeriodo) { this.idPeriodo = idPeriodo; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    public int getAnio() { return anio; }
    public void setAnio(int anio) { this.anio = anio; }

    public int getNumeroSemestre() { return numeroSemestre; }
    public void setNumeroSemestre(int numeroSemestre) { this.numeroSemestre = numeroSemestre; }

    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
}
