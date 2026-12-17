package py.uep.oped.model;

public class Carrera {
    private int idCarrera;
    private String nombreCarrera;
    private int duracionAnos;
    private String estado;

    public Carrera() {}
    public Carrera(int idCarrera, String nombreCarrera, int duracionAnos, String estado) {
        this.idCarrera = idCarrera;
        this.nombreCarrera = nombreCarrera;
        this.duracionAnos = duracionAnos;
        this.estado = estado;
    }
    public int getIdCarrera() { return idCarrera; }
    public void setIdCarrera(int idCarrera) { this.idCarrera = idCarrera; }
    public String getNombreCarrera() { return nombreCarrera; }
    public void setNombreCarrera(String nombreCarrera) { this.nombreCarrera = nombreCarrera; }
    public int getDuracionAnos() { return duracionAnos; }
    public void setDuracionAnos(int duracionAnos) { this.duracionAnos = duracionAnos; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
}
