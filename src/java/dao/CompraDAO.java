package dao;

import entidad.Compra;
import entidad.DetalleCompra;
import interfaces.ICompraDAO;
import util.ConexionBD;
import util.FiltroFechas;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * DAO encargado de gestionar las operaciones de compras.
 */
public class CompraDAO implements ICompraDAO {

    private static final String SELECT_COMPRA
            = "SELECT c.id_compra, c.fecha, c.id_proveedor, c.total, c.estado, "
            + "COALESCE(NULLIF(pr.nombre_comercial, ''), pr.razon_social) AS proveedor, "
            + "pr.ruc AS ruc_proveedor, "
            + "c.fecha_anulacion, c.id_usuario_anulacion, "
            + "c.observacion_anulacion, "
            + "ua.nombres AS usuario_anulacion "
            + "FROM compra c "
            + "INNER JOIN proveedor pr ON c.id_proveedor = pr.id_proveedor "
            + "LEFT JOIN usuario ua ON c.id_usuario_anulacion = ua.id_usuario ";

    @Override
    public List<Compra> listarPagina(
            String desde,
            String hasta,
            String proveedor,
            String ruc,
            String producto,
            int limite,
            int desplazamiento) throws SQLException {

        List<Object> params = new ArrayList<>();

        StringBuilder sql = new StringBuilder(SELECT_COMPRA);
        sql.append("WHERE 1 = 1 ");

        // Filtro por fechas.
        sql.append(FiltroFechas.condicionSql("c.fecha", desde, hasta, params));

        // Filtro por nombre comercial o razón social del proveedor.
        if (proveedor != null && !proveedor.trim().isEmpty()) {
            sql.append("AND (pr.nombre_comercial LIKE ? OR pr.razon_social LIKE ?) ");
            String valor = "%" + proveedor.trim() + "%";
            params.add(valor);
            params.add(valor);
        }

        // Filtro por RUC.
        if (ruc != null && !ruc.trim().isEmpty()) {
            sql.append("AND pr.ruc LIKE ? ");
            params.add("%" + ruc.trim() + "%");
        }

        // Filtro por nombre del producto dentro de los detalles de compra.
        if (producto != null && !producto.trim().isEmpty()) {
            sql.append("AND EXISTS (");
            sql.append("SELECT 1 FROM detalle_compra dc ");
            sql.append("INNER JOIN producto p ON p.id_producto = dc.id_producto ");
            sql.append("WHERE dc.id_compra = c.id_compra ");
            sql.append("AND p.nombre LIKE ? ");
            sql.append(") ");

            params.add("%" + producto.trim() + "%");
        }

        sql.append("ORDER BY c.fecha DESC, c.id_compra DESC LIMIT ? OFFSET ?");

        params.add(limite);
        params.add(desplazamiento);

        List<Compra> lista = new ArrayList<>();

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearCompra(rs));
                }
            }
        }

        return lista;
    }

    /**
     * Cuenta las compras registradas o anuladas dentro de un periodo.
     *
     * @param desde Fecha inicial del periodo.
     * @param hasta Fecha final del periodo.
     * @param estado Estado de la compra: REGISTRADA o ANULADA.
     * @return Cantidad de compras encontradas.
     */
    @Override
    public int contarPorEstado(
            String desde,
            String hasta,
            String estado) throws SQLException {

        if (!"REGISTRADA".equals(estado)
                && !"ANULADA".equals(estado)) {
            throw new SQLException("El estado de compra no es válido.");
        }

        List<Object> params = new ArrayList<>();

        String sql = "SELECT COUNT(*) "
                + "FROM compra c "
                + "WHERE c.estado = ? "
                + FiltroFechas.condicionSql("c.fecha", desde, hasta, params);

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, estado);

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 2, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public int contar(
            String desde,
            String hasta,
            String proveedor,
            String ruc,
            String producto) throws SQLException {

        List<Object> params = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) "
                + "FROM compra c "
                + "INNER JOIN proveedor pr ON c.id_proveedor = pr.id_proveedor "
                + "WHERE 1 = 1 "
        );

        // Filtro por fechas.
        sql.append(FiltroFechas.condicionSql("c.fecha", desde, hasta, params));

        // Filtro por proveedor.
        if (proveedor != null && !proveedor.trim().isEmpty()) {
            sql.append("AND (pr.nombre_comercial LIKE ? OR pr.razon_social LIKE ?) ");

            String valor = "%" + proveedor.trim() + "%";
            params.add(valor);
            params.add(valor);
        }

        // Filtro por RUC.
        if (ruc != null && !ruc.trim().isEmpty()) {
            sql.append("AND pr.ruc LIKE ? ");
            params.add("%" + ruc.trim() + "%");
        }

        // Filtro por producto.
        if (producto != null && !producto.trim().isEmpty()) {
            sql.append("AND EXISTS (");
            sql.append("SELECT 1 FROM detalle_compra dc ");
            sql.append("INNER JOIN producto p ON p.id_producto = dc.id_producto ");
            sql.append("WHERE dc.id_compra = c.id_compra ");
            sql.append("AND p.nombre LIKE ? ");
            sql.append(") ");

            params.add("%" + producto.trim() + "%");
        }

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /**
     * Obtiene el importe total de las compras registradas dentro de un periodo.
     * Las compras anuladas no se consideran en el total.
     *
     * @param desde Fecha inicial del periodo.
     * @param hasta Fecha final del periodo.
     * @return Importe total de las compras registradas.
     */
    @Override
    public BigDecimal totalPeriodo(String desde, String hasta)
            throws SQLException {

        // Lista los parámetros correspondientes al filtro de fechas.
        List<Object> params = new ArrayList<>();

        // Solo se suman las compras que continúan registradas.
        String sql = "SELECT COALESCE(SUM(c.total), 0) "
                + "FROM compra c "
                + "WHERE c.estado = 'REGISTRADA' "
                + FiltroFechas.condicionSql("c.fecha", desde, hasta, params);

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            // Asigna los parámetros del rango de fechas.
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
            }
        }
    }

    @Override
    public List<Compra> listar() throws SQLException {
        List<Compra> lista = new ArrayList<>();

        String sql = SELECT_COMPRA + "ORDER BY c.fecha DESC, c.id_compra DESC";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                lista.add(mapearCompra(rs));
            }
        }

        return lista;
    }

    @Override
    public Compra buscarPorId(int idCompra) throws SQLException {
        String sql = SELECT_COMPRA + "WHERE c.id_compra = ?";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idCompra);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapearCompra(rs) : null;
            }
        }
    }

    @Override
    public List<DetalleCompra> listarDetalles(int idCompra) throws SQLException {
        List<DetalleCompra> lista = new ArrayList<>();

        String sql = "SELECT d.*, p.nombre AS nombre_producto "
                + "FROM detalle_compra d "
                + "INNER JOIN producto p ON d.id_producto = p.id_producto "
                + "WHERE d.id_compra = ?";

        try (Connection cn = ConexionBD.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idCompra);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DetalleCompra d = new DetalleCompra();

                    d.setIdDetalleCompra(rs.getInt("id_detalle_compra"));
                    d.setIdCompra(rs.getInt("id_compra"));
                    d.setIdProducto(rs.getInt("id_producto"));
                    d.setNombreProducto(rs.getString("nombre_producto"));
                    d.setCantidad(rs.getInt("cantidad"));
                    // Recupera el costo de adquisición registrado en la compra.
                    d.setCostoUnitario(rs.getBigDecimal("costo_unitario"));

                    lista.add(d);
                }
            }
        }

        return lista;
    }

    @Override
    public int registrar(Compra compra, List<DetalleCompra> detalles) throws SQLException {

        if (compra == null || compra.getIdProveedor() <= 0
                || detalles == null || detalles.isEmpty()) {
            throw new SQLException("Datos de compra incompletos.");
        }

        Set<Integer> productos = new HashSet<>();
        BigDecimal total = BigDecimal.ZERO;

        // Valida los productos, cantidades y costos de adquisición.
        for (DetalleCompra d : detalles) {
            if (d == null || d.getIdProducto() <= 0
                    || d.getCantidad() <= 0
                    || d.getCostoUnitario() == null
                    || d.getCostoUnitario().signum() < 0
                    || !productos.add(d.getIdProducto())) {
                throw new SQLException("Productos, cantidades o costos no válidos o duplicados.");
            }

            // Acumula el subtotal de cada producto para obtener el total de la compra.
            total = total.add(d.getSubtotal());
        }

        Connection cn = ConexionBD.conectar();

        try {
            cn.setAutoCommit(false);

            // El proveedor debe existir.
            try (PreparedStatement ps = cn.prepareStatement(
                    "SELECT 1 FROM proveedor WHERE id_proveedor = ?")) {
                ps.setInt(1, compra.getIdProveedor());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("El proveedor no existe.");
                    }
                }
            }

            int idCompra;

            try (PreparedStatement ps = cn.prepareStatement(
                    "INSERT INTO compra (id_proveedor, total, estado) VALUES (?, ?, 'REGISTRADA')",
                    Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, compra.getIdProveedor());
                ps.setBigDecimal(2, total);
                ps.executeUpdate();

                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException("No se pudo obtener el ID de la compra.");
                    }
                    idCompra = rs.getInt(1);
                }
            }

// Guarda el costo de adquisición de cada producto comprado.
            String sqlDetalle = "INSERT INTO detalle_compra "
                    + "(id_compra, id_producto, cantidad, costo_unitario) "
                    + "VALUES (?, ?, ?, ?)";

            try (PreparedStatement psDetalle = cn.prepareStatement(sqlDetalle)) {

                // Registra cada detalle y actualiza el costo promedio y el stock.
                for (DetalleCompra d : detalles) {

                    // Bloquea el producto y obtiene su stock y costo promedio actuales.
                    int stockActual;
                    BigDecimal costoPromedioActual;

                    String sqlBloqueo = "SELECT stock_actual, costo_promedio, estado "
                            + "FROM producto WHERE id_producto = ? FOR UPDATE";

                    try (PreparedStatement psBloqueo = cn.prepareStatement(sqlBloqueo)) {
                        psBloqueo.setInt(1, d.getIdProducto());

                        try (ResultSet rs = psBloqueo.executeQuery()) {
                            if (!rs.next()) {
                                throw new SQLException("El producto ID "
                                        + d.getIdProducto() + " no existe.");
                            }

                            if (rs.getInt("estado") != 1) {
                                throw new SQLException("No se puede comprar el producto "
                                        + "porque está inactivo: " + d.getIdProducto());
                            }

                            stockActual = rs.getInt("stock_actual");
                            costoPromedioActual = rs.getBigDecimal("costo_promedio");
                        }
                    }

                    // Calcula el nuevo stock y evita exceder el límite de un entero.
                    int nuevoStock;
                    try {
                        nuevoStock = Math.addExact(stockActual, d.getCantidad());
                    } catch (ArithmeticException e) {
                        throw new SQLException("El stock supera el límite permitido.", e);
                    }

                    // Calcula el valor total del inventario antes y después de la compra.
                    BigDecimal valorStockActual = costoPromedioActual
                            .multiply(BigDecimal.valueOf(stockActual));

                    BigDecimal valorCompra = d.getCostoUnitario()
                            .multiply(BigDecimal.valueOf(d.getCantidad()));

                    BigDecimal nuevoCostoPromedio = valorStockActual
                            .add(valorCompra)
                            .divide(BigDecimal.valueOf(nuevoStock), 2,
                                    java.math.RoundingMode.HALF_UP);

                    // Registra el costo unitario histórico de esta compra.
                    psDetalle.setInt(1, idCompra);
                    psDetalle.setInt(2, d.getIdProducto());
                    psDetalle.setInt(3, d.getCantidad());
                    psDetalle.setBigDecimal(4, d.getCostoUnitario());

                    if (psDetalle.executeUpdate() != 1) {
                        throw new SQLException(
                                "No se pudo registrar el detalle de la compra.");
                    }

                    // Actualiza el stock y el costo promedio en una sola operación.
                    String sqlActualizar = "UPDATE producto "
                            + "SET stock_actual = ?, costo_promedio = ? "
                            + "WHERE id_producto = ? AND estado = 1";

                    try (PreparedStatement psActualizar = cn.prepareStatement(sqlActualizar)) {
                        psActualizar.setInt(1, nuevoStock);
                        psActualizar.setBigDecimal(2, nuevoCostoPromedio);
                        psActualizar.setInt(3, d.getIdProducto());

                        if (psActualizar.executeUpdate() != 1) {
                            throw new SQLException(
                                    "No se pudo actualizar el producto ID: "
                                    + d.getIdProducto());
                        }
                    }
                }
            }

            cn.commit();

            compra.setIdCompra(idCompra);
            compra.setTotal(total);

            return idCompra;

        } catch (SQLException | RuntimeException e) {
            try {
                cn.rollback();
            } catch (SQLException rollbackError) {
                e.addSuppressed(rollbackError);
            }
            throw e;

        } finally {
            try {
                cn.close();
            } catch (SQLException e) {
                // La operación principal ya terminó.
            }
        }
    }

    @Override
    public void anular(int idCompra, int idUsuarioAnulacion,
            String observacionAnulacion) throws SQLException {

        if (idCompra <= 0 || idUsuarioAnulacion <= 0) {
            throw new SQLException("Los datos de anulación no son válidos.");
        }

        if (observacionAnulacion == null
                || observacionAnulacion.trim().isEmpty()) {
            throw new SQLException("Debe ingresar el motivo de la anulación.");
        }

        observacionAnulacion = observacionAnulacion.trim();

        if (observacionAnulacion.length() > 500) {
            throw new SQLException("La observación no puede superar los 500 caracteres.");
        }

        Connection cn = ConexionBD.conectar();

        try {
            cn.setAutoCommit(false);

            // Bloquea la compra para impedir anulaciones simultáneas.
            try (PreparedStatement ps = cn.prepareStatement(
                    "SELECT estado FROM compra WHERE id_compra = ? FOR UPDATE")) {

                ps.setInt(1, idCompra);

                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("La compra no existe.");
                    }

                    if (!"REGISTRADA".equals(rs.getString("estado"))) {
                        throw new SQLException("La compra ya está anulada.");
                    }
                }
            }

            // Verifica que el usuario exista y esté activo.
            try (PreparedStatement ps = cn.prepareStatement(
                    "SELECT 1 FROM usuario WHERE id_usuario = ? AND estado = 1")) {

                ps.setInt(1, idUsuarioAnulacion);

                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException(
                                "El usuario que realiza la anulación no es válido.");
                    }
                }
            }

            // Obtiene los detalles ordenados por producto para bloquearlos
            // siempre en el mismo orden y reducir el riesgo de bloqueos cruzados.
            List<DetalleCompra> detalles = listarDetalles(cn, idCompra);

            if (detalles.isEmpty()) {
                throw new SQLException("La compra no contiene detalles.");
            }

            for (DetalleCompra d : detalles) {

                int stockActual;
                int stockReservado;
                BigDecimal costoPromedioActual;

                // Bloquea el producto y obtiene sus datos de inventario.
                String sqlBloqueo = "SELECT stock_actual, stock_reservado, "
                        + "costo_promedio FROM producto "
                        + "WHERE id_producto = ? FOR UPDATE";

                try (PreparedStatement ps = cn.prepareStatement(sqlBloqueo)) {
                    ps.setInt(1, d.getIdProducto());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException(
                                    "No existe el producto: " + d.getNombreProducto());
                        }

                        stockActual = rs.getInt("stock_actual");
                        stockReservado = rs.getInt("stock_reservado");
                        costoPromedioActual = rs.getBigDecimal("costo_promedio");
                    }
                }

                // Impide retirar existencias que ya fueron reservadas por pedidos.
                int stockDisponible = stockActual - stockReservado;

                if (stockDisponible < d.getCantidad()) {
                    throw new SQLException(
                            "No hay stock disponible suficiente para anular: "
                            + d.getNombreProducto());
                }

                int nuevoStock = stockActual - d.getCantidad();

                // Calcula el valor actual del inventario.
                BigDecimal valorInventario = costoPromedioActual
                        .multiply(BigDecimal.valueOf(stockActual));

                // Revierte el valor de adquisición de la compra anulada.
                BigDecimal valorCompraAnulada = d.getCostoUnitario()
                        .multiply(BigDecimal.valueOf(d.getCantidad()));

                BigDecimal valorRestante = valorInventario
                        .subtract(valorCompraAnulada);

                // No permite que la anulación genere un valor de inventario negativo.
                if (valorRestante.signum() < 0) {
                    throw new SQLException(
                            "No se puede anular la compra del producto "
                            + d.getNombreProducto()
                            + " porque su costo supera el valor actual "
                            + "del inventario restante.");
                }

                // Si ya no quedan unidades, el costo promedio vuelve a cero.
                // En caso contrario, se recalcula con el valor restante.
                BigDecimal nuevoCostoPromedio = BigDecimal.ZERO;

                if (nuevoStock > 0) {
                    nuevoCostoPromedio = valorRestante.divide(
                            BigDecimal.valueOf(nuevoStock),
                            2,
                            java.math.RoundingMode.HALF_UP
                    );
                }

                // Actualiza simultáneamente las existencias y su costo promedio.
                String sqlActualizar = "UPDATE producto "
                        + "SET stock_actual = ?, costo_promedio = ? "
                        + "WHERE id_producto = ?";

                try (PreparedStatement ps = cn.prepareStatement(sqlActualizar)) {
                    ps.setInt(1, nuevoStock);
                    ps.setBigDecimal(2, nuevoCostoPromedio);
                    ps.setInt(3, d.getIdProducto());

                    if (ps.executeUpdate() != 1) {
                        throw new SQLException(
                                "No se pudo actualizar el inventario de: "
                                + d.getNombreProducto());
                    }
                }
            }

            // Actualiza el estado y registra los datos de auditoría.
            String sqlAnular = "UPDATE compra SET "
                    + "estado = 'ANULADA', "
                    + "fecha_anulacion = CURRENT_TIMESTAMP, "
                    + "id_usuario_anulacion = ?, "
                    + "observacion_anulacion = ? "
                    + "WHERE id_compra = ? AND estado = 'REGISTRADA'";

            try (PreparedStatement ps = cn.prepareStatement(sqlAnular)) {
                ps.setInt(1, idUsuarioAnulacion);
                ps.setString(2, observacionAnulacion);
                ps.setInt(3, idCompra);

                if (ps.executeUpdate() != 1) {
                    throw new SQLException(
                            "No se pudo actualizar el estado de la compra.");
                }
            }

            cn.commit();

        } catch (SQLException | RuntimeException e) {

            // Revierte todos los cambios si ocurre algún error.
            try {
                cn.rollback();
            } catch (SQLException rollbackError) {
                e.addSuppressed(rollbackError);
            }

            throw e;

        } finally {

            try {
                cn.close();
            } catch (SQLException e) {
                // La operación principal ya terminó.
            }
        }
    }

    /**
     * Recupera los detalles de una compra dentro de una transacción. Incluye el
     * costo unitario original para revertir correctamente el valor del
     * inventario cuando se anula una compra.
     */
    private List<DetalleCompra> listarDetalles(Connection cn, int idCompra)
            throws SQLException {

        List<DetalleCompra> lista = new ArrayList<>();

        String sql = "SELECT d.id_producto, d.cantidad, "
                + "d.costo_unitario, p.nombre AS nombre_producto "
                + "FROM detalle_compra d "
                + "INNER JOIN producto p ON d.id_producto = p.id_producto "
                + "WHERE d.id_compra = ? "
                + "ORDER BY d.id_producto";

        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idCompra);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DetalleCompra d = new DetalleCompra();

                    d.setIdProducto(rs.getInt("id_producto"));
                    d.setCantidad(rs.getInt("cantidad"));
                    d.setCostoUnitario(rs.getBigDecimal("costo_unitario"));
                    d.setNombreProducto(rs.getString("nombre_producto"));

                    lista.add(d);
                }
            }
        }

        return lista;
    }

    private Compra mapearCompra(ResultSet rs) throws SQLException {
        Compra c = new Compra();

        c.setIdCompra(rs.getInt("id_compra"));
        c.setFecha(rs.getTimestamp("fecha"));
        c.setIdProveedor(rs.getInt("id_proveedor"));
        c.setProveedor(rs.getString("proveedor"));
        c.setTotal(rs.getBigDecimal("total"));
        c.setEstado(rs.getString("estado"));

        // Datos del proveedor.
        c.setRucProveedor(rs.getString("ruc_proveedor"));

        // Datos de auditoría.
        c.setFechaAnulacion(rs.getTimestamp("fecha_anulacion"));

        int idUsuario = rs.getInt("id_usuario_anulacion");
        c.setIdUsuarioAnulacion(
                rs.wasNull() ? null : idUsuario
        );

        c.setUsuarioAnulacion(rs.getString("usuario_anulacion"));
        c.setObservacionAnulacion(rs.getString("observacion_anulacion"));

        return c;
    }

}
