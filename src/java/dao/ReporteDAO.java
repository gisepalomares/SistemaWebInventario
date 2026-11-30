
package dao;

import entidad.ReporteInventario;
import entidad.ResumenInventario;
import entidad.ResumenVentas;
import entidad.ReporteProductoVenta;
import interfaces.IReporteDAO;
import util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Implementa las consultas necesarias para generar los reportes
 * de inventario, ventas y ganancias de Electro Speed.
 */
public class ReporteDAO implements IReporteDAO {

    // =====================================================
    // REPORTE DE INVENTARIO
    // =====================================================

    /**
     * Obtiene el inventario actual aplicando filtros por categoría,
     * nombre, SKU y disponibilidad.
     */
    @Override
    public List<ReporteInventario> listarInventario(
            int categoria,
            String busqueda,
            String disponibilidad
    ) throws SQLException {

        List<ReporteInventario> lista = new ArrayList<>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT ");
        sql.append("p.id_producto, ");
        sql.append("p.codigo_sku, ");
        sql.append("p.nombre, ");
        sql.append("c.nombre AS categoria, ");
        sql.append("p.stock_actual, ");
        sql.append("p.stock_reservado, ");
        sql.append("(p.stock_actual - p.stock_reservado) AS stock_disponible, ");
        sql.append("p.stock_minimo, ");
        sql.append("p.costo_promedio, ");
        sql.append("p.precio_venta, ");
        sql.append("(p.stock_actual * p.costo_promedio) AS valor_inventario, ");
        sql.append("p.estado ");

        sql.append("FROM producto p ");
        sql.append("INNER JOIN categoria c ");
        sql.append("ON p.id_categoria = c.id_categoria ");

        sql.append("WHERE p.estado = 1 ");

        // Aplicar filtro por categoría.
        if (categoria > 0) {
            sql.append("AND p.id_categoria = ? ");
        }

        // Buscar por código SKU o nombre del producto.
        if (busqueda != null && !busqueda.trim().isEmpty()) {
            sql.append("AND (p.codigo_sku LIKE ? OR p.nombre LIKE ?) ");
        }

        // Aplicar filtro de disponibilidad.
        if ("BAJO_STOCK".equals(disponibilidad)) {
            sql.append("AND (p.stock_actual - p.stock_reservado) <= p.stock_minimo ");
        } else if ("DISPONIBLE".equals(disponibilidad)) {
            sql.append("AND (p.stock_actual - p.stock_reservado) > 0 ");
        }

        sql.append("ORDER BY p.nombre ASC");

        try (Connection conexion = ConexionBD.conectar();
             PreparedStatement ps = conexion.prepareStatement(sql.toString())) {

            int parametro = 1;

            // Asignar el identificador de categoría.
            if (categoria > 0) {
                ps.setInt(parametro++, categoria);
            }

            // Asignar el texto de búsqueda.
            if (busqueda != null && !busqueda.trim().isEmpty()) {
                String texto = "%" + busqueda.trim() + "%";

                ps.setString(parametro++, texto);
                ps.setString(parametro++, texto);
            }

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    // Construir el objeto con los datos del producto.
                    ReporteInventario reporte = new ReporteInventario();

                    reporte.setIdProducto(rs.getInt("id_producto"));
                    reporte.setCodigoSku(rs.getString("codigo_sku"));
                    reporte.setNombre(rs.getString("nombre"));
                    reporte.setCategoria(rs.getString("categoria"));

                    reporte.setStockActual(rs.getInt("stock_actual"));
                    reporte.setStockReservado(rs.getInt("stock_reservado"));
                    reporte.setStockDisponible(rs.getInt("stock_disponible"));
                    reporte.setStockMinimo(rs.getInt("stock_minimo"));

                    reporte.setCostoPromedio(rs.getBigDecimal("costo_promedio"));
                    reporte.setPrecioVenta(rs.getBigDecimal("precio_venta"));
                    reporte.setValorInventario(rs.getBigDecimal("valor_inventario"));

                    reporte.setEstado(rs.getBoolean("estado"));

                    lista.add(reporte);
                }
            }
        }

        return lista;
    }

    /**
     * Obtiene los indicadores generales del inventario.
     */
    @Override
    public ResumenInventario obtenerResumenInventario() throws SQLException {

        ResumenInventario resumen = new ResumenInventario();

        String sql
                = "SELECT "
                + "COUNT(*) AS total_productos, "
                + "COALESCE(SUM(stock_actual), 0) AS unidades_stock, "
                + "COALESCE(SUM(CASE "
                + "WHEN (stock_actual - stock_reservado) <= stock_minimo "
                + "THEN 1 ELSE 0 END), 0) AS productos_stock_bajo, "
                + "COALESCE(SUM(stock_actual * costo_promedio), 0) "
                + "AS valor_inventario "
                + "FROM producto "
                + "WHERE estado = 1";

        try (Connection conexion = ConexionBD.conectar();
             PreparedStatement ps = conexion.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {

                resumen.setTotalProductos(
                        rs.getInt("total_productos"));

                resumen.setUnidadesStock(
                        rs.getInt("unidades_stock"));

                resumen.setProductosStockBajo(
                        rs.getInt("productos_stock_bajo"));

                resumen.setValorInventario(
                        rs.getBigDecimal("valor_inventario"));
            }
        }

        return resumen;
    }

    // =====================================================
    // REPORTE DE VENTAS Y GANANCIAS
    // =====================================================

    /**
     * Obtiene los indicadores generales de ventas y ganancias
     * dentro del periodo seleccionado.
     *
     * Las ventas anuladas se cuentan por separado, pero no se
     * consideran para los ingresos, costos ni ganancias.
     */
    @Override
    public ResumenVentas obtenerResumenVentas(
            String desde,
            String hasta
    ) throws SQLException {

        ResumenVentas resumen = new ResumenVentas();

        String condicionVentas = construirCondicionFecha("v", desde, hasta);

        String condicionDetalles = construirCondicionFecha("v", desde, hasta);

        String sql
                = "SELECT "

                // Cantidad de ventas registradas.
                + "(SELECT COUNT(*) "
                + "FROM venta v "
                + "WHERE v.estado = 'REGISTRADA' "
                + condicionVentas
                + ") AS ventas_registradas, "

                // Cantidad de ventas anuladas.
                + "(SELECT COUNT(*) "
                + "FROM venta v "
                + "WHERE v.estado = 'ANULADA' "
                + condicionVentas
                + ") AS ventas_anuladas, "

                // Importe total de ventas registradas.
                + "(SELECT COALESCE(SUM(v.total), 0) "
                + "FROM venta v "
                + "WHERE v.estado = 'REGISTRADA' "
                + condicionVentas
                + ") AS ingresos, "

                // Unidades vendidas en ventas registradas.
                + "(SELECT COALESCE(SUM(d.cantidad), 0) "
                + "FROM venta v "
                + "INNER JOIN detalle_venta d "
                + "ON v.id_venta = d.id_venta "
                + "WHERE v.estado = 'REGISTRADA' "
                + condicionDetalles
                + ") AS unidades_vendidas, "

                // Costo histórico de los productos vendidos.
                + "(SELECT COALESCE(SUM(d.cantidad * d.costo_unitario), 0) "
                + "FROM venta v "
                + "INNER JOIN detalle_venta d "
                + "ON v.id_venta = d.id_venta "
                + "WHERE v.estado = 'REGISTRADA' "
                + condicionDetalles
                + ") AS costo_ventas";

        try (Connection conexion = ConexionBD.conectar();
             PreparedStatement ps = conexion.prepareStatement(sql)) {

            int parametro = 1;

            // Fechas de la primera consulta: ventas registradas.
            parametro = asignarFechas(ps, parametro, desde, hasta);

            // Fechas de la segunda consulta: ventas anuladas.
            parametro = asignarFechas(ps, parametro, desde, hasta);

            // Fechas de la tercera consulta: ingresos.
            parametro = asignarFechas(ps, parametro, desde, hasta);

            // Fechas de la cuarta consulta: unidades vendidas.
            parametro = asignarFechas(ps, parametro, desde, hasta);

            // Fechas de la quinta consulta: costo de ventas.
            asignarFechas(ps, parametro, desde, hasta);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    resumen.setVentasRegistradas(
                            rs.getInt("ventas_registradas"));

                    resumen.setVentasAnuladas(
                            rs.getInt("ventas_anuladas"));

                    resumen.setIngresos(
                            rs.getBigDecimal("ingresos"));

                    resumen.setUnidadesVendidas(
                            rs.getInt("unidades_vendidas"));

                    resumen.setCostoVentas(
                            rs.getBigDecimal("costo_ventas"));

                    // Ganancia bruta = ingresos - costo de los productos vendidos.
                    resumen.setGananciaBruta(
                            resumen.getIngresos().subtract(
                                    resumen.getCostoVentas()
                            )
                    );
                }
            }
        }

        return resumen;
    }

    /**
     * Obtiene los productos vendidos ordenados por cantidad,
     * mostrando sus ingresos, costos históricos y ganancias.
     *
     * Solo considera ventas registradas.
     */
    @Override
    public List<ReporteProductoVenta> listarProductosVenta(
            String desde,
            String hasta,
            int limite
    ) throws SQLException {

        List<ReporteProductoVenta> lista = new ArrayList<>();

        StringBuilder sql = new StringBuilder();

        sql.append("SELECT ");
        sql.append("p.id_producto, ");
        sql.append("p.codigo_sku, ");
        sql.append("p.nombre AS nombre_producto, ");
        sql.append("SUM(d.cantidad) AS cantidad_vendida, ");
        sql.append("SUM(d.subtotal) AS ingresos, ");
        sql.append("SUM(d.cantidad * d.costo_unitario) AS costo, ");
        sql.append("SUM(d.subtotal - (d.cantidad * d.costo_unitario)) AS ganancia ");

        sql.append("FROM venta v ");
        sql.append("INNER JOIN detalle_venta d ");
        sql.append("ON v.id_venta = d.id_venta ");

        sql.append("INNER JOIN producto p ");
        sql.append("ON d.id_producto = p.id_producto ");

        sql.append("WHERE v.estado = 'REGISTRADA' ");

        sql.append(construirCondicionFecha("v", desde, hasta));

        sql.append("GROUP BY p.id_producto, p.codigo_sku, p.nombre ");

        sql.append("ORDER BY cantidad_vendida DESC, ingresos DESC ");

        sql.append("LIMIT ?");

        try (Connection conexion = ConexionBD.conectar();
             PreparedStatement ps = conexion.prepareStatement(sql.toString())) {

            int parametro = asignarFechas(ps, 1, desde, hasta);

            // Limitar la cantidad de productos mostrados.
            ps.setInt(parametro, Math.max(1, limite));

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    ReporteProductoVenta reporte = new ReporteProductoVenta();

                    reporte.setIdProducto(
                            rs.getInt("id_producto"));

                    reporte.setCodigoSku(
                            rs.getString("codigo_sku"));

                    reporte.setNombreProducto(
                            rs.getString("nombre_producto"));

                    reporte.setCantidadVendida(
                            rs.getInt("cantidad_vendida"));

                    reporte.setIngresos(
                            rs.getBigDecimal("ingresos"));

                    reporte.setCosto(
                            rs.getBigDecimal("costo"));

                    reporte.setGanancia(
                            rs.getBigDecimal("ganancia"));

                    lista.add(reporte);
                }
            }
        }

        return lista;
    }

    // =====================================================
    // MÉTODOS AUXILIARES PARA LOS FILTROS DE FECHAS
    // =====================================================

    /**
     * Construye las condiciones de fecha para una consulta SQL.
     * Permite consultar todas las fechas si no se selecciona
     * un límite inicial o final.
     */
    private String construirCondicionFecha(
            String alias,
            String desde,
            String hasta
    ) {

        StringBuilder condicion = new StringBuilder();

        if (desde != null && !desde.trim().isEmpty()) {
            condicion.append("AND DATE(")
                    .append(alias)
                    .append(".fecha) >= ? ");
        }

        if (hasta != null && !hasta.trim().isEmpty()) {
            condicion.append("AND DATE(")
                    .append(alias)
                    .append(".fecha) <= ? ");
        }

        return condicion.toString();
    }

    /**
     * Asigna los parámetros de fecha a una consulta preparada.
     *
     * @return posición del siguiente parámetro disponible.
     */
    private int asignarFechas(
            PreparedStatement ps,
            int parametro,
            String desde,
            String hasta
    ) throws SQLException {

        if (desde != null && !desde.trim().isEmpty()) {
            ps.setString(parametro++, desde.trim());
        }

        if (hasta != null && !hasta.trim().isEmpty()) {
            ps.setString(parametro++, hasta.trim());
        }

        return parametro;
    }
}
