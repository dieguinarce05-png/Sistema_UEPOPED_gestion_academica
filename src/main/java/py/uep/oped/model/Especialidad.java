package py.uep.oped.model;

public class Especialidad {
    private int idEspecialidad;
    private String nombreEspecialidad;
    private String estado;

    public Especialidad() {}
    public Especialidad(int idEspecialidad, String nombreEspecialidad, String estado) {
        this.idEspecialidad = idEspecialidad;
        this.nombreEspecialidad = nombreEspecialidad;
        this.estado = estado;
    }
    public int getIdEspecialidad() { return idEspecialidad; }
    public void setIdEspecialidad(int idEspecialidad) { this.idEspecialidad = idEspecialidad; }
    public String getNombreEspecialidad() { return nombreEspecialidad; }
    public void setNombreEspecialidad(String nombreEspecialidad) { this.nombreEspecialidad = nombreEspecialidad; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
}
