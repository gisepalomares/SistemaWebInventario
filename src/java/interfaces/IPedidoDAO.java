/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package interfaces;

import entidad.Comprobante;
import entidad.Pedido;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import util.PedidoException;

public interface IPedidoDAO {

    // ------------------------------------------------------------------
    //  Zona pública (cliente)
    // ------------------------------------------------------------------
    /**
     * Registra el pedido y reserva el stock en UNA sola transacción.
     * Entrada: idCliente, metodoPago, estado y detalles (solo idProducto y cantidad).
     * Salida: el mismo objeto completado (id, código de recojo, precios, total y fechas).
     *
     * @throws PedidoException si algún producto ya no tiene stock suficiente (no se reserva nada)
     */
    void registrar(Pedido pedido) throws SQLException, PedidoException;

    /**
     * Igual que registrar(), para el pago con Yape/Plin: el pedido debe venir en estado
     * PAGO_EN_REVISION y, en la misma transacción, se guarda un pago PENDIENTE con la captura.
     *
     * @param medio       "YAPE" o "PLIN"
     * @param comprobante bytes de la imagen (ya validada)
     * @param tipo        image/jpeg, image/png o image/webp
     */
    void registrarConComprobante(Pedido pedido, String medio, byte[] comprobante, String tipo)
            throws SQLException, PedidoException;

    /** Pedidos de una cuenta de cliente (los más recientes primero), cada uno con sus detalles. */
    List<Pedido> listarPorUsuario(int idUsuario) throws SQLException;

    // ------------------------------------------------------------------
    //  Zona interna (vendedor / administrador)
    // ------------------------------------------------------------------
    /**
     * Bandeja de pedidos con datos del cliente y sus detalles.
     *
     * Trae solo UNA página de pedidos (los más recientes primero).
     *
     * @param estado        estado a filtrar (null o vacío = todos)
     * @param texto         busca en código de recojo, nombre o DNI del cliente (null o vacío = sin filtro)
     * @param desde         fecha del pedido desde "yyyy-MM-dd" (null = sin límite)
     * @param hasta         fecha del pedido hasta "yyyy-MM-dd", ese día incluido (null = sin límite)
     * @param limite        cuántos pedidos trae la página
     * @param desplazamiento cuántos pedidos se saltan (página anterior * limite)
     */
    List<Pedido> listarGestion(String estado, String texto, String desde, String hasta,
            int limite, int desplazamiento) throws SQLException;

    /** Total de pedidos que cumplen el filtro (sirve para calcular cuántas páginas hay). */
    int contarGestion(String estado, String texto, String desde, String hasta) throws SQLException;

    /** Cantidad de pedidos por estado dentro del rango de fechas (para los contadores de las pestañas). */
    Map<String, Integer> contarPorEstado(String desde, String hasta) throws SQLException;

        /**
     * PENDIENTE_PAGO -> PAGADO. Registra el pago hecho en tienda.
     *
     * @param medio      "EFECTIVO" o "POS"
     * @param referencia N.° de operación del voucher (solo POS; null si es efectivo)
     */
    void registrarPagoEnTienda(int idPedido, String medio, String referencia) throws SQLException, PedidoException;
    
    /** PAGO_EN_REVISION -> PAGADO. El vendedor comprobó que el dinero llegó a la cuenta. */
    void confirmarPagoQR(int idPedido) throws SQLException, PedidoException;

    /** PAGO_EN_REVISION -> CANCELADO. El pago no llegó: se rechaza y se libera el stock reservado. */
    void rechazarPagoQR(int idPedido) throws SQLException, PedidoException;

    /** Captura de un pago (null si no existe). Solo para el personal. */
    Comprobante obtenerComprobante(int idPago) throws SQLException;

    /** PAGADO -> LISTO_RECOGER. */
    void marcarListo(int idPedido) throws SQLException, PedidoException;

    /**
     * LISTO_RECOGER -> ENTREGADO. Crea la venta y descuenta el stock real
     * (stock_actual y stock_reservado) en una sola transacción.
     *
     * @return el id de la venta creada
     */
    int entregar(int idPedido, int idUsuario, String codigoIngresado) throws SQLException, PedidoException;

    /** Pendiente, Pagado o Listo -> CANCELADO. Libera el stock reservado. */
    void cancelar(int idPedido) throws SQLException, PedidoException;

    /**
     * Vence los pedidos pendientes cuyo plazo terminó y libera su stock reservado.
     *
     * @return cuántos pedidos se vencieron
     */
    int vencerPedidos() throws SQLException;
}
