package py.uep.oped.model;
import java.time.LocalDate;

public class Estudiante {
    private int idEstudiante;
    private String nombreCompleto;
    private String documento;
    private LocalDate fechaNacimiento;
    private int anioIngreso;
    private Integer idCarrera;
    private String estado;

    public Estudiante() {}
    public Estudiante(int idEstudiante, String nombreCompleto, String documento, LocalDate fechaNacimiento, int anioIngreso, Integer idCarrera, String estado) {
        this.idEstudiante = idEstudiante;
        this.nombreCompleto = nombreCompleto;
        this.documento = documento;
        this.fechaNacimiento = fechaNacimiento;
        this.anioIngreso = anioIngreso;
        this.idCarrera = idCarrera;
        this.estado = estado;
    }
    public int getIdEstudiante() { return idEstudiante; }
    public void setIdEstudiante(int idEstudiante) { this.idEstudiante = idEstudiante; }
    public String getNombreCompleto() { return nombreCompleto; }
    public void setNombreCompleto(String nombreCompleto) { this.nombreCompleto = nombreCompleto; }
    public String getDocumento() { return documento; }
    public void setDocumento(String documento) { this.documento = documento; }
    public LocalDate getFechaNacimiento() { return fechaNacimiento; }
    public void setFechaNacimiento(LocalDate fechaNacimiento) { this.fechaNacimiento = fechaNacimiento; }
    public int getAnioIngreso() { return anioIngreso; }
    public void setAnioIngreso(int anioIngreso) { this.anioIngreso = anioIngreso; }
    public Integer getIdCarrera() { return idCarrera; }
    public void setIdCarrera(Integer idCarrera) { this.idCarrera = idCarrera; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
}
