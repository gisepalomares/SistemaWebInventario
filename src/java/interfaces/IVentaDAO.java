
package interfaces;

import entidad.Venta;
import entidad.DetalleVenta;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

public interface IVentaDAO {

    List<Venta> listar() throws SQLException;

    // Paginación original: se conserva por compatibilidad.
    List<Venta> listarPagina(
            String desde, String hasta, int limite, int desplazamiento)
            throws SQLException;

    int contar(String desde, String hasta) throws SQLException;

    BigDecimal totalPeriodo(String desde, String hasta) throws SQLException;

    // Paginación con búsqueda general y filtro de estado.
    List<Venta> listarPagina(
            String desde, String hasta, String busqueda, String estado,
            int limite, int desplazamiento) throws SQLException;

    int contar(
            String desde, String hasta, String busqueda, String estado)
            throws SQLException;

    // Paginación con criterio específico de búsqueda y estado.
    List<Venta> listarPagina(
            String desde, String hasta, String busqueda,
            String tipoBusqueda, String estado,
            int limite, int desplazamiento) throws SQLException;

    int contar(
            String desde, String hasta, String busqueda,
            String tipoBusqueda, String estado) throws SQLException;

    Venta buscarPorId(int idVenta) throws SQLException;

    List<DetalleVenta> listarDetalles(int idVenta) throws SQLException;

    int registrar(Venta venta, List<DetalleVenta> detalles)
            throws SQLException;

    // Anula únicamente ventas presenciales.
    boolean anular(
            int idVenta, int idUsuarioAnulacion, String observacion)
            throws SQLException;
}
