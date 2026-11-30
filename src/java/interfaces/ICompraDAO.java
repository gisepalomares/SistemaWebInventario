package interfaces;

import entidad.Compra;
import entidad.DetalleCompra;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

/**
 * @author Diego
 */
public interface ICompraDAO {

    List<Compra> listar() throws SQLException;

    List<Compra> listarPagina(
            String desde,
            String hasta,
            String proveedor,
            String ruc,
            String producto,
            int limite,
            int desplazamiento
    ) throws SQLException;

    int contar(
            String desde,
            String hasta,
            String proveedor,
            String ruc,
            String producto
    ) throws SQLException;

    /**
     * Suma de las compras REGISTRADAS del rango (las anuladas no cuentan).
     */
    BigDecimal totalPeriodo(String desde, String hasta) throws SQLException;

    /**
     * Cuenta las compras según su estado dentro de un periodo. Los estados
     * permitidos son REGISTRADA y ANULADA.
     */
    int contarPorEstado(
            String desde,
            String hasta,
            String estado
    ) throws SQLException;

    Compra buscarPorId(int idCompra) throws SQLException;

    List<DetalleCompra> listarDetalles(int idCompra) throws SQLException;

    /**
     * Registra la compra y suma las cantidades al stock. Devuelve el ID
     * generado.
     */
    int registrar(Compra compra, List<DetalleCompra> detalles) throws SQLException;

    /**
     * Marca la compra como ANULADA y resta del stock lo que había ingresado.
     */
    void anular(int idCompra, int idUsuarioAnulacion,
            String observacionAnulacion) throws SQLException;
}
