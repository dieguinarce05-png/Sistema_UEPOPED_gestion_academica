package py.uep.oped.model;

public class Profesor {
    private int idProfesor;
    private String nombreCompleto;
    private Integer idEspecialidad;
    private String email;
    private String estado;

    public Profesor() {}
    public Profesor(int idProfesor, String nombreCompleto, Integer idEspecialidad, String email, String estado) {
        this.idProfesor = idProfesor;
        this.nombreCompleto = nombreCompleto;
        this.idEspecialidad = idEspecialidad;
        this.email = email;
        this.estado = estado;
    }
    public int getIdProfesor() { return idProfesor; }
    public void setIdProfesor(int idProfesor) { this.idProfesor = idProfesor; }
    public String getNombreCompleto() { return nombreCompleto; }
    public void setNombreCompleto(String nombreCompleto) { this.nombreCompleto = nombreCompleto; }
    public Integer getIdEspecialidad() { return idEspecialidad; }
    public void setIdEspecialidad(Integer idEspecialidad) { this.idEspecialidad = idEspecialidad; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
}
