package dao;

import entidad.Venta;
import entidad.DetalleVenta;
import interfaces.IVentaDAO;
import util.ConexionBD;
import util.FiltroFechas;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class VentaDAO implements IVentaDAO {

    private static final String SELECT_VENTA
            = "SELECT v.*, "
            + "COALESCE(NULLIF(v.nombre_cliente, ''), c.nombres, 'Cliente general') "
            + "AS nombre_cliente_mostrar, "
            + "COALESCE(NULLIF(v.documento_cliente, ''), c.documento) "
            + "AS documento_cliente_mostrar, "
            + "COALESCE(NULLIF(v.telefono_cliente, ''), c.telefono) "
            + "AS telefono_cliente_mostrar, "
            + "u.nombres AS nombre_vendedor, "
            + "ua.nombres AS nombre_usuario_anulacion "
            + "FROM venta v "
            + "LEFT JOIN cliente c ON c.id_cliente = v.id_cliente "
            + "INNER JOIN usuario u ON u.id_usuario = v.id_usuario "
            + "LEFT JOIN usuario ua ON ua.id_usuario = v.id_usuario_anulacion ";

    @Override
    public List<Venta> listar() throws SQLException {
        List<Venta> lista = new ArrayList<>();

        String sql = SELECT_VENTA
                + "ORDER BY v.fecha DESC, v.id_venta DESC";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                lista.add(mapearVenta(rs));
            }
        }

        return lista;
    }
    // Método original conservado por compatibilidad.

    @Override
    public List<Venta> listarPagina(
            String desde, String hasta,
            int limite, int desplazamiento) throws SQLException {

        return listarPagina(
                desde, hasta, null, null, null,
                limite, desplazamiento
        );
    }

    @Override
    public List<Venta> listarPagina(
            String desde, String hasta,
            String busqueda, String estado,
            int limite, int desplazamiento) throws SQLException {

        return listarPagina(
                desde, hasta, busqueda, null, estado,
                limite, desplazamiento
        );
    }

// Nuevo método con criterio de búsqueda y estado.
    @Override
    public List<Venta> listarPagina(
            String desde, String hasta, String busqueda,
            String tipoBusqueda, String estado,
            int limite, int desplazamiento) throws SQLException {

        List<Object> params = new ArrayList<>();

        StringBuilder sql = new StringBuilder(SELECT_VENTA);
        sql.append("WHERE 1 = 1 ");

        sql.append(
                FiltroFechas.condicionSql("v.fecha", desde, hasta, params)
        );

        agregarFiltros(sql, params, busqueda, tipoBusqueda, estado);

        sql.append("ORDER BY v.fecha DESC, v.id_venta DESC LIMIT ? OFFSET ?");

        params.add(limite);
        params.add(desplazamiento);

        List<Venta> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            asignarParametros(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearVenta(rs));
                }
            }
        }

        return lista;
    }

    // Método original conservado.
    @Override
    public int contar(String desde, String hasta) throws SQLException {
        return contar(desde, hasta, null, null);
    }

// Método anterior conservado por compatibilidad.
    @Override
    public int contar(
            String desde, String hasta, String busqueda, String estado)
            throws SQLException {

        return contar(desde, hasta, busqueda, null, estado);
    }

// Nuevo método con criterio de búsqueda y estado.
    @Override
    public int contar(
            String desde, String hasta, String busqueda,
            String tipoBusqueda, String estado) throws SQLException {

        List<Object> params = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM venta v "
                + "LEFT JOIN cliente c ON c.id_cliente = v.id_cliente "
                + "WHERE 1 = 1 "
        );

        sql.append(
                FiltroFechas.condicionSql("v.fecha", desde, hasta, params)
        );

        agregarFiltros(sql, params, busqueda, tipoBusqueda, estado);

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            asignarParametros(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public BigDecimal totalPeriodo(String desde, String hasta)
            throws SQLException {

        List<Object> params = new ArrayList<>();

        String sql = "SELECT COALESCE(SUM(total), 0) "
                + "FROM venta WHERE estado = 'REGISTRADA' "
                + FiltroFechas.condicionSql("fecha", desde, hasta, params);

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            asignarParametros(ps, params);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
            }
        }
    }

    @Override
    public Venta buscarPorId(int idVenta) throws SQLException {

        String sql = SELECT_VENTA + "WHERE v.id_venta = ?";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idVenta);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapearVenta(rs) : null;
            }
        }
    }

    @Override
    public List<DetalleVenta> listarDetalles(int idVenta)
            throws SQLException {

        List<DetalleVenta> lista = new ArrayList<>();

        String sql = "SELECT d.*, p.nombre AS nombre_producto, "
                + "p.codigo_sku AS codigo_sku "
                + "FROM detalle_venta d "
                + "INNER JOIN producto p ON d.id_producto = p.id_producto "
                + "WHERE d.id_venta = ? "
                + "ORDER BY d.id_detalle_venta";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idVenta);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DetalleVenta d = new DetalleVenta();

                    d.setIdDetalleVenta(rs.getInt("id_detalle_venta"));
                    d.setIdVenta(rs.getInt("id_venta"));
                    d.setIdProducto(rs.getInt("id_producto"));
                    d.setNombreProducto(rs.getString("nombre_producto"));
                    d.setCodigoSku(rs.getString("codigo_sku"));
                    d.setCantidad(rs.getInt("cantidad"));
                    d.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
                    // Recupera el costo histórico que tenía el producto al venderse.
                    d.setCostoUnitario(rs.getBigDecimal("costo_unitario"));
                    d.setSubtotal(rs.getBigDecimal("subtotal"));

                    lista.add(d);
                }
            }
        }

        return lista;
    }

    @Override
    public int registrar(Venta venta, List<DetalleVenta> detalles)
            throws SQLException {

        if (venta == null || venta.getIdUsuario() <= 0
                || detalles == null || detalles.isEmpty()) {
            throw new SQLException("Datos de venta incompletos.");
        }

        // Las ventas provenientes de pedidos siguen otro proceso.
        if (venta.getIdPedido() != null) {
            throw new SQLException(
                    "Las ventas provenientes de pedidos requieren otro proceso.");
        }

        if (!"BOLETA".equals(venta.getTipoComprobante())
                && !"FACTURA".equals(venta.getTipoComprobante())) {
            throw new SQLException("Tipo de comprobante no válido.");
        }

        Set<Integer> productos = new HashSet<>();

        for (DetalleVenta d : detalles) {
            if (d == null || d.getIdProducto() <= 0
                    || d.getCantidad() <= 0
                    || !productos.add(d.getIdProducto())) {
                throw new SQLException(
                        "Productos o cantidades no válidos o duplicados.");
            }
        }

        try (Connection cn = ConexionBD.conectar()) {

            cn.setAutoCommit(false);

            try {
                completarDatosCliente(cn, venta);

                BigDecimal total = BigDecimal.ZERO;

                // Obtiene el precio de venta, costo promedio y stock del producto.
                // FOR UPDATE bloquea el registro mientras se procesa la venta.
                String sqlProducto
                        = "SELECT precio_venta, costo_promedio, stock_actual, "
                        + "stock_reservado, estado "
                        + "FROM producto WHERE id_producto = ? FOR UPDATE";

                // Validar productos, precios y stock.
                try (PreparedStatement ps = cn.prepareStatement(sqlProducto)) {

                    for (DetalleVenta d : detalles) {
                        ps.setInt(1, d.getIdProducto());

                        try (ResultSet rs = ps.executeQuery()) {

                            if (!rs.next() || !rs.getBoolean("estado")) {
                                throw new SQLException(
                                        "Producto inexistente o inactivo: "
                                        + d.getIdProducto());
                            }

                            int disponible = rs.getInt("stock_actual")
                                    - rs.getInt("stock_reservado");

                            if (disponible < d.getCantidad()) {
                                throw new SQLException(
                                        "Stock insuficiente para el producto: "
                                        + d.getIdProducto());
                            }

                            BigDecimal precio = rs.getBigDecimal("precio_venta");
                            BigDecimal costo = rs.getBigDecimal("costo_promedio");

                            BigDecimal subtotal = precio.multiply(
                                    BigDecimal.valueOf(d.getCantidad()));

                            d.setPrecioUnitario(precio);

// Conserva el costo promedio vigente al momento de la venta.
                            d.setCostoUnitario(costo);

                            d.setSubtotal(subtotal);

                            total = total.add(subtotal);
                        }
                    }
                }

                String sqlVenta
                        = "INSERT INTO venta "
                        + "(id_cliente, id_usuario, id_pedido, total, "
                        + "tipo_comprobante, nombre_cliente, "
                        + "documento_cliente, direccion_cliente, telefono_cliente) "
                        + "VALUES (?, ?, NULL, ?, ?, ?, ?, ?, ?)";

                int idVenta;

                try (PreparedStatement ps = cn.prepareStatement(
                        sqlVenta, Statement.RETURN_GENERATED_KEYS)) {

                    if (venta.getIdCliente() == null) {
                        ps.setNull(1, Types.INTEGER);
                    } else {
                        ps.setInt(1, venta.getIdCliente());
                    }

                    ps.setInt(2, venta.getIdUsuario());
                    ps.setBigDecimal(3, total);
                    ps.setString(4, venta.getTipoComprobante());
                    ps.setString(5, venta.getNombreCliente());
                    ps.setString(6, venta.getDocumentoCliente());
                    ps.setString(7, venta.getDireccionCliente());
                    ps.setString(8, venta.getTelefonoCliente());

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new SQLException(
                                    "No se pudo obtener el ID de la venta.");
                        }

                        idVenta = rs.getInt(1);
                    }
                }

                // Registra el precio de venta y el costo histórico del producto.
                String sqlDetalle
                        = "INSERT INTO detalle_venta "
                        + "(id_venta, id_producto, cantidad, "
                        + "precio_unitario, costo_unitario, subtotal) "
                        + "VALUES (?, ?, ?, ?, ?, ?)";

                String sqlStock
                        = "UPDATE producto "
                        + "SET stock_actual = stock_actual - ? "
                        + "WHERE id_producto = ? "
                        + "AND estado = 1 "
                        + "AND stock_actual - stock_reservado >= ?";

                try (PreparedStatement psDetalle
                        = cn.prepareStatement(sqlDetalle); PreparedStatement psStock
                        = cn.prepareStatement(sqlStock)) {

                    for (DetalleVenta d : detalles) {

                        psDetalle.setInt(1, idVenta);
                        psDetalle.setInt(2, d.getIdProducto());
                        psDetalle.setInt(3, d.getCantidad());
                        psDetalle.setBigDecimal(4, d.getPrecioUnitario());
                        psDetalle.setBigDecimal(5, d.getCostoUnitario());
                        psDetalle.setBigDecimal(6, d.getSubtotal());

                        psDetalle.executeUpdate();

                        psStock.setInt(1, d.getCantidad());
                        psStock.setInt(2, d.getIdProducto());
                        psStock.setInt(3, d.getCantidad());

                        if (psStock.executeUpdate() != 1) {
                            throw new SQLException(
                                    "No se pudo descontar el stock del producto: "
                                    + d.getIdProducto());
                        }
                    }
                }

                cn.commit();

                venta.setIdVenta(idVenta);
                venta.setTotal(total);
                venta.setEstado("REGISTRADA");

                return idVenta;

            } catch (SQLException | RuntimeException e) {
                try {
                    cn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }
                throw e;
            }
        }
    }

    /**
     * Si se seleccionó un cliente registrado, completa los datos que no hayan
     * sido enviados desde el formulario.
     */
    private void completarDatosCliente(Connection cn, Venta venta)
            throws SQLException {

        if (venta.getIdCliente() == null) {
            return;
        }

        String sql = "SELECT nombres, documento, telefono "
                + "FROM cliente WHERE id_cliente = ?";

        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, venta.getIdCliente());

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new SQLException("El cliente seleccionado no existe.");
                }

                if (estaVacio(venta.getNombreCliente())) {
                    venta.setNombreCliente(rs.getString("nombres"));
                }

                if (estaVacio(venta.getDocumentoCliente())) {
                    venta.setDocumentoCliente(rs.getString("documento"));
                }

                if (estaVacio(venta.getTelefonoCliente())) {
                    venta.setTelefonoCliente(rs.getString("telefono"));
                }
            }
        }
    }

   
    /**
     * Anula una venta presencial y devuelve sus cantidades al inventario.
     * También recalcula el costo promedio considerando el costo histórico de
     * los productos que se están devolviendo.
     */
    @Override
    public boolean anular(
            int idVenta, int idUsuarioAnulacion, String observacion)
            throws SQLException {

        if (idVenta <= 0 || idUsuarioAnulacion <= 0
                || observacion == null || observacion.trim().isEmpty()) {
            throw new SQLException(
                    "Debe indicar la venta, el usuario y el motivo de anulación.");
        }

        String motivo = observacion.trim();

        if (motivo.length() > 500) {
            throw new SQLException(
                    "El motivo de anulación no puede superar los 500 caracteres.");
        }

        try (Connection cn = ConexionBD.conectar()) {

            cn.setAutoCommit(false);

            try {
                // Bloquea la venta para impedir anulaciones simultáneas.
                String sqlVenta
                        = "SELECT estado, id_pedido "
                        + "FROM venta WHERE id_venta = ? FOR UPDATE";

                try (PreparedStatement ps = cn.prepareStatement(sqlVenta)) {
                    ps.setInt(1, idVenta);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            cn.rollback();
                            return false;
                        }

                        String estado = rs.getString("estado");
                        int idPedido = rs.getInt("id_pedido");
                        boolean tienePedido = !rs.wasNull();

                        if (tienePedido || !"REGISTRADA".equals(estado)) {
                            cn.rollback();
                            return false;
                        }
                    }
                }

                // Recupera la cantidad y el costo histórico de cada producto.
                // El orden ayuda a mantener un orden uniforme de bloqueo.
                String sqlDetalles
                        = "SELECT id_producto, cantidad, costo_unitario "
                        + "FROM detalle_venta "
                        + "WHERE id_venta = ? "
                        + "ORDER BY id_producto";

                List<DetalleVenta> detalles = new ArrayList<>();

                try (PreparedStatement ps = cn.prepareStatement(sqlDetalles)) {
                    ps.setInt(1, idVenta);

                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            DetalleVenta d = new DetalleVenta();

                            d.setIdProducto(rs.getInt("id_producto"));
                            d.setCantidad(rs.getInt("cantidad"));
                            d.setCostoUnitario(
                                    rs.getBigDecimal("costo_unitario"));

                            detalles.add(d);
                        }
                    }
                }

                if (detalles.isEmpty()) {
                    throw new SQLException(
                            "No se encontraron detalles para esta venta.");
                }

                // Actualiza el estado y registra los datos de anulación.
                String sqlAnular
                        = "UPDATE venta SET estado = 'ANULADA', "
                        + "fecha_anulacion = CURRENT_TIMESTAMP, "
                        + "id_usuario_anulacion = ?, "
                        + "observacion_anulacion = ? "
                        + "WHERE id_venta = ? AND estado = 'REGISTRADA' "
                        + "AND id_pedido IS NULL";

                try (PreparedStatement ps = cn.prepareStatement(sqlAnular)) {
                    ps.setInt(1, idUsuarioAnulacion);
                    ps.setString(2, motivo);
                    ps.setInt(3, idVenta);

                    if (ps.executeUpdate() != 1) {
                        throw new SQLException(
                                "No se pudo anular la venta.");
                    }
                }

                // Consulta el stock y costo promedio actuales bloqueando el producto.
                String sqlProducto
                        = "SELECT stock_actual, costo_promedio "
                        + "FROM producto "
                        + "WHERE id_producto = ? FOR UPDATE";

                // Devuelve las unidades y recalcula el costo promedio.
                String sqlActualizarProducto
                        = "UPDATE producto "
                        + "SET stock_actual = ?, costo_promedio = ? "
                        + "WHERE id_producto = ?";

                try (PreparedStatement psProducto
                        = cn.prepareStatement(sqlProducto); PreparedStatement psActualizar
                        = cn.prepareStatement(sqlActualizarProducto)) {

                    for (DetalleVenta d : detalles) {

                        psProducto.setInt(1, d.getIdProducto());

                        int stockActual;
                        BigDecimal costoPromedioActual;

                        try (ResultSet rs = psProducto.executeQuery()) {
                            if (!rs.next()) {
                                throw new SQLException(
                                        "No existe el producto: "
                                        + d.getIdProducto());
                            }

                            stockActual = rs.getInt("stock_actual");
                            costoPromedioActual
                                    = rs.getBigDecimal("costo_promedio");
                        }

                        BigDecimal costoHistorico = d.getCostoUnitario();

                        if (costoHistorico == null
                                || costoHistorico.compareTo(BigDecimal.ZERO) < 0) {
                            throw new SQLException(
                                    "El costo histórico no es válido para el producto: "
                                    + d.getIdProducto());
                        }

                        // Calcula el nuevo stock.
                        int nuevoStock = Math.addExact(
                                stockActual, d.getCantidad());

                        // Calcula el valor actual del inventario.
                        BigDecimal valorActual = costoPromedioActual.multiply(
                                BigDecimal.valueOf(stockActual));

                        // Incorpora el valor de las unidades devueltas.
                        BigDecimal valorDevuelto = costoHistorico.multiply(
                                BigDecimal.valueOf(d.getCantidad()));

                        BigDecimal nuevoCostoPromedio
                                = valorActual.add(valorDevuelto)
                                        .divide(
                                                BigDecimal.valueOf(nuevoStock),
                                                2,
                                                java.math.RoundingMode.HALF_UP
                                        );

                        // Actualiza conjuntamente el stock y el costo promedio.
                        psActualizar.setInt(1, nuevoStock);
                        psActualizar.setBigDecimal(2, nuevoCostoPromedio);
                        psActualizar.setInt(3, d.getIdProducto());

                        if (psActualizar.executeUpdate() != 1) {
                            throw new SQLException(
                                    "No se pudo actualizar el inventario del producto: "
                                    + d.getIdProducto());
                        }
                    }
                }

                cn.commit();
                return true;

            } catch (SQLException | RuntimeException e) {
                try {
                    cn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }
                throw e;
            }
        }
    }

    private void agregarFiltros(
            StringBuilder sql,
            List<Object> params,
            String busqueda,
            String tipoBusqueda,
            String estado) {

        if (busqueda != null && !busqueda.trim().isEmpty()) {

            String valor = "%" + busqueda.trim() + "%";

            if ("numero".equals(tipoBusqueda)) {

                sql.append("AND CAST(v.id_venta AS CHAR) LIKE ? ");
                params.add(valor);

            } else if ("cliente".equals(tipoBusqueda)) {

                sql.append(
                        "AND COALESCE(NULLIF(v.nombre_cliente, ''), "
                        + "c.nombres, '') LIKE ? "
                );
                params.add(valor);

            } else if ("documento".equals(tipoBusqueda)) {

                sql.append(
                        "AND COALESCE(NULLIF(v.documento_cliente, ''), "
                        + "c.documento, '') LIKE ? "
                );
                params.add(valor);

            } else {

                // Compatibilidad con las llamadas antiguas:
                // búsqueda general por número, cliente o documento.
                sql.append("AND (CAST(v.id_venta AS CHAR) LIKE ? ")
                        .append("OR COALESCE(NULLIF(v.nombre_cliente, ''), "
                                + "c.nombres, '') LIKE ? ")
                        .append("OR COALESCE(NULLIF(v.documento_cliente, ''), "
                                + "c.documento, '') LIKE ?) ");

                params.add(valor);
                params.add(valor);
                params.add(valor);
            }
        }

        if ("REGISTRADA".equals(estado)
                || "ANULADA".equals(estado)) {

            sql.append("AND v.estado = ? ");
            params.add(estado);
        }
    }

    private void asignarParametros(
            PreparedStatement ps, List<Object> params) throws SQLException {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    private boolean estaVacio(String valor) {
        return valor == null || valor.trim().isEmpty();
    }

    private Venta mapearVenta(ResultSet rs) throws SQLException {

        Venta v = new Venta();

        v.setIdVenta(rs.getInt("id_venta"));
        v.setFecha(rs.getTimestamp("fecha"));

        int idCliente = rs.getInt("id_cliente");
        v.setIdCliente(rs.wasNull() ? null : idCliente);

        v.setIdUsuario(rs.getInt("id_usuario"));

        int idPedido = rs.getInt("id_pedido");
        v.setIdPedido(rs.wasNull() ? null : idPedido);

        v.setTotal(rs.getBigDecimal("total"));
        v.setTipoComprobante(rs.getString("tipo_comprobante"));

        v.setEstado(rs.getString("estado"));
        v.setFechaAnulacion(rs.getTimestamp("fecha_anulacion"));

        int idUsuarioAnulacion = rs.getInt("id_usuario_anulacion");
        v.setIdUsuarioAnulacion(
                rs.wasNull() ? null : idUsuarioAnulacion);

        v.setObservacionAnulacion(
                rs.getString("observacion_anulacion"));

        v.setNombreCliente(rs.getString("nombre_cliente_mostrar"));
        v.setDocumentoCliente(rs.getString("documento_cliente_mostrar"));
        v.setTelefonoCliente(rs.getString("telefono_cliente_mostrar"));
        v.setDireccionCliente(rs.getString("direccion_cliente"));

        v.setNombreVendedor(rs.getString("nombre_vendedor"));
        v.setNombreUsuarioAnulacion(rs.getString("nombre_usuario_anulacion"));

        return v;
    }

}
