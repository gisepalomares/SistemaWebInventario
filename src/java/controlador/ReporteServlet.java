
package controlador;

import dao.CompraDAO;
import dao.ReporteDAO;
import dao.VentaDAO;

import entidad.Compra;
import entidad.Venta;
import entidad.ReporteInventario;
import entidad.ResumenInventario;
import entidad.ResumenVentas;
import entidad.ReporteProductoVenta;

import interfaces.ICompraDAO;
import interfaces.IReporteDAO;
import interfaces.IVentaDAO;

import util.FiltroFechas;
import util.Paginacion;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Pantalla del módulo de reportes de Electro Speed.
 *
 * Permite consultar:
 * - Reporte de inventario.
 * - Reporte de compras.
 * - Reporte de ventas.
 * - Reporte de ganancias.
 *
 * La seguridad la aplica AutenticacionFiltro (/interno/*).
 */
@WebServlet(name = "ReporteServlet", urlPatterns = {"/interno/reportes"})
public class ReporteServlet extends HttpServlet {

    // DAO para consultar los reportes de inventario, ventas y ganancias.
    private final IReporteDAO reporteDAO = new ReporteDAO();

    // DAO existente para consultar el historial de compras.
    private final ICompraDAO compraDAO = new CompraDAO();

    // DAO existente para consultar el historial de ventas.
    private final IVentaDAO ventaDAO = new VentaDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Identificar el reporte solicitado.
        String tipo = request.getParameter("tipo");

        // Seleccionar el reporte correspondiente.
        if ("compras".equals(tipo)) {

            cargarReporteCompras(request);

        } else if ("ventas".equals(tipo)) {

            cargarReporteVentas(request);

        } else if ("ganancias".equals(tipo)) {

            cargarReporteGanancias(request);

        } else {

            // Si no se especifica el tipo, mostrar Inventario.
            cargarReporteInventario(request);
        }

        // Mostrar la vista compartida del módulo de reportes.
        request.getRequestDispatcher(
                "/WEB-INF/vistas/interno/reportes.jsp"
        ).forward(request, response);
    }

    // =====================================================
    // REPORTE DE INVENTARIO
    // =====================================================

    /**
     * Carga el reporte de inventario.
     *
     * Se conserva la lógica que ya estaba implementada.
     */
    private void cargarReporteInventario(HttpServletRequest request) {

        try {
            // Leer los filtros enviados desde la vista.
            String categoriaTexto = request.getParameter("categoria");
            String busqueda = request.getParameter("busqueda");
            String disponibilidad = request.getParameter("disponibilidad");

            // Establecer valores predeterminados.
            int categoria = 0;

            if (categoriaTexto != null
                    && !categoriaTexto.trim().isEmpty()) {

                try {
                    categoria = Integer.parseInt(categoriaTexto);

                    if (categoria < 0) {
                        categoria = 0;
                    }

                } catch (NumberFormatException e) {
                    categoria = 0;
                }
            }

            if (busqueda == null) {
                busqueda = "";
            }

            if (!"BAJO_STOCK".equals(disponibilidad)
                    && !"DISPONIBLE".equals(disponibilidad)) {

                disponibilidad = "TODOS";
            }

            // Consultar el inventario aplicando los filtros.
            List<ReporteInventario> inventario
                    = reporteDAO.listarInventario(
                            categoria,
                            busqueda,
                            disponibilidad
                    );

            // Consultar los indicadores generales del inventario.
            ResumenInventario resumen
                    = reporteDAO.obtenerResumenInventario();

            // Enviar los resultados a la vista.
            request.setAttribute("inventario", inventario);
            request.setAttribute("resumen", resumen);
            request.setAttribute("categoriaFiltro", categoria);
            request.setAttribute("busquedaFiltro", busqueda);
            request.setAttribute("disponibilidadFiltro", disponibilidad);

        } catch (SQLException e) {

            log("Error al cargar el reporte de inventario", e);

            request.setAttribute(
                    "errorReporte",
                    "No se pudo cargar la información del inventario."
            );
        }

        request.setAttribute("tipoReporte", "inventario");
    }

    // =====================================================
    // REPORTE DE COMPRAS
    // =====================================================

    /**
     * Carga el reporte de compras.
     *
     * Los indicadores se calculan según el periodo seleccionado.
     * El historial permite filtrar por proveedor, RUC y producto.
     */
    private void cargarReporteCompras(HttpServletRequest request) {

        // Recuperar el filtro de fechas.
        FiltroFechas filtro = FiltroFechas.de(request);

        String desde = filtro.getDesdeSql();
        String hasta = filtro.getHastaSql();

        // Recuperar los filtros adicionales.
        String proveedor = limpiar(request.getParameter("proveedor"));
        String ruc = limpiar(request.getParameter("ruc"));
        String producto = limpiar(request.getParameter("producto"));

        try {
            // Contar las compras registradas.
            int comprasRegistradas = compraDAO.contarPorEstado(
                    desde,
                    hasta,
                    "REGISTRADA"
            );

            // Contar las compras anuladas.
            int comprasAnuladas = compraDAO.contarPorEstado(
                    desde,
                    hasta,
                    "ANULADA"
            );

            // Calcular el importe de las compras registradas.
            BigDecimal totalCompras = compraDAO.totalPeriodo(
                    desde,
                    hasta
            );

            // Contar los registros aplicando todos los filtros.
            int totalRegistros = compraDAO.contar(
                    desde,
                    hasta,
                    proveedor,
                    ruc,
                    producto
            );

            // Configurar la paginación.
            Paginacion pag = Paginacion.de(request, totalRegistros);

            // Consultar los registros de la página solicitada.
            List<Compra> compras = compraDAO.listarPagina(
                    desde,
                    hasta,
                    proveedor,
                    ruc,
                    producto,
                    pag.getTam(),
                    pag.getDesplazamiento()
            );

            // Enviar los indicadores a la vista.
            request.setAttribute("comprasRegistradas", comprasRegistradas);
            request.setAttribute("comprasAnuladas", comprasAnuladas);
            request.setAttribute("totalCompras", totalCompras);

            // Enviar el historial y los datos de paginación.
            request.setAttribute("compras", compras);
            request.setAttribute("pag", pag);
            request.setAttribute("totalRegistros", totalRegistros);

            // Enviar los filtros seleccionados.
            request.setAttribute("filtro", filtro);
            request.setAttribute("proveedorFiltro", proveedor);
            request.setAttribute("rucFiltro", ruc);
            request.setAttribute("productoFiltro", producto);

            // Conservar los parámetros al cambiar de página.
            request.setAttribute(
                    "consultaExtra",
                    Paginacion.extraHtml(
                            filtro,
                            pag,
                            proveedor,
                            ruc,
                            producto
                    )
            );

            if (filtro.getError() != null) {
                request.setAttribute("errorFiltro", filtro.getError());
            }

        } catch (SQLException e) {

            log("Error al cargar el reporte de compras", e);

            request.setAttribute(
                    "errorReporte",
                    "No se pudo cargar la información de las compras."
            );

            request.setAttribute("filtro", filtro);
            request.setAttribute("proveedorFiltro", proveedor);
            request.setAttribute("rucFiltro", ruc);
            request.setAttribute("productoFiltro", producto);
        }

        request.setAttribute("tipoReporte", "compras");
    }

    // =====================================================
    // REPORTE DE VENTAS
    // =====================================================

    /**
     * Carga los indicadores, los productos más vendidos
     * y el historial de ventas del periodo seleccionado.
     */
    private void cargarReporteVentas(HttpServletRequest request) {

        FiltroFechas filtro = FiltroFechas.de(request);

        String desde = filtro.getDesdeSql();
        String hasta = filtro.getHastaSql();

        try {
            // Obtener los indicadores de ventas y ganancias.
            ResumenVentas resumen = reporteDAO.obtenerResumenVentas(
                    desde,
                    hasta
            );

            // Obtener los productos más vendidos.
            List<ReporteProductoVenta> productosMasVendidos
                    = reporteDAO.listarProductosVenta(
                            desde,
                            hasta,
                            10
                    );

            // Contar las ventas del periodo para el historial.
            int totalRegistros = ventaDAO.contar(
                    desde,
                    hasta
            );

            // Configurar la paginación del historial.
            Paginacion pag = Paginacion.de(request, totalRegistros);

            // Consultar las ventas de la página solicitada.
            List<Venta> ventas = ventaDAO.listarPagina(
                    desde,
                    hasta,
                    pag.getTam(),
                    pag.getDesplazamiento()
            );

            // Enviar los indicadores a la vista.
            request.setAttribute("resumenVentas", resumen);

            // Enviar los productos más vendidos.
            request.setAttribute(
                    "productosMasVendidos",
                    productosMasVendidos
            );

            // Enviar el historial de ventas.
            request.setAttribute("ventas", ventas);

            // Enviar los datos de paginación.
            request.setAttribute("pag", pag);
            request.setAttribute("totalRegistros", totalRegistros);

            // Enviar el filtro de fechas.
            request.setAttribute("filtro", filtro);

            if (filtro.getError() != null) {
                request.setAttribute("errorFiltro", filtro.getError());
            }

        } catch (SQLException e) {

            log("Error al cargar el reporte de ventas", e);

            request.setAttribute(
                    "errorReporte",
                    "No se pudo cargar la información de las ventas."
            );

            request.setAttribute("filtro", filtro);
        }

        request.setAttribute("tipoReporte", "ventas");
    }

    // =====================================================
    // REPORTE DE GANANCIAS
    // =====================================================

    /**
     * Carga los indicadores de ingresos, costos y ganancias,
     * así como el detalle de rentabilidad por producto.
     */
    private void cargarReporteGanancias(HttpServletRequest request) {

        FiltroFechas filtro = FiltroFechas.de(request);

        String desde = filtro.getDesdeSql();
        String hasta = filtro.getHastaSql();

        try {
            // Obtener los indicadores financieros del periodo.
            ResumenVentas resumen = reporteDAO.obtenerResumenVentas(
                    desde,
                    hasta
            );

            // Obtener la rentabilidad de los productos vendidos.
            List<ReporteProductoVenta> productosGanancia
                    = reporteDAO.listarProductosVenta(
                            desde,
                            hasta,
                            100
                    );

            // Enviar los indicadores a la vista.
            request.setAttribute("resumenGanancias", resumen);

            // Enviar el detalle de ganancias por producto.
            request.setAttribute(
                    "productosGanancia",
                    productosGanancia
            );

            // Enviar el filtro de fechas.
            request.setAttribute("filtro", filtro);

            if (filtro.getError() != null) {
                request.setAttribute("errorFiltro", filtro.getError());
            }

        } catch (SQLException e) {

            log("Error al cargar el reporte de ganancias", e);

            request.setAttribute(
                    "errorReporte",
                    "No se pudo cargar la información de las ganancias."
            );

            request.setAttribute("filtro", filtro);
        }

        request.setAttribute("tipoReporte", "ganancias");
    }

    // =====================================================
    // MÉTODO AUXILIAR
    // =====================================================

    /**
     * Limpia los textos recibidos desde los filtros.
     */
    private String limpiar(String valor) {
        return valor == null ? "" : valor.trim();
    }
}
