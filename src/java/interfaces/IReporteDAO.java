
package interfaces;

import entidad.ReporteInventario;
import entidad.ResumenInventario;
import entidad.ResumenVentas;
import entidad.ReporteProductoVenta;

import java.sql.SQLException;
import java.util.List;

/**
 * Define las operaciones de acceso a datos necesarias
 * para generar los reportes del sistema.
 */
public interface IReporteDAO {

    // =====================================================
    // REPORTE DE INVENTARIO
    // =====================================================

    List<ReporteInventario> listarInventario(
            int categoria,
            String busqueda,
            String disponibilidad
    ) throws SQLException;

    ResumenInventario obtenerResumenInventario() throws SQLException;

    // =====================================================
    // REPORTES DE VENTAS Y GANANCIAS
    // =====================================================

    /**
     * Obtiene los indicadores de ventas del periodo consultado.
     * Las ventas anuladas no se consideran para los importes.
     */
    ResumenVentas obtenerResumenVentas(
            String desde,
            String hasta
    ) throws SQLException;

    /**
     * Obtiene el resumen de ventas, costos y ganancias por producto.
     *
     * @param desde fecha inicial del periodo
     * @param hasta fecha final del periodo
     * @param limite cantidad máxima de productos a mostrar
     */
    List<ReporteProductoVenta> listarProductosVenta(
            String desde,
            String hasta,
            int limite
    ) throws SQLException;
}
