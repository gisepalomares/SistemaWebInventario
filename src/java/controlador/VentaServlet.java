package controlador;

import dao.ProductoDAO;
import dao.VentaDAO;
import entidad.DetalleVenta;
import entidad.Usuario;
import entidad.Venta;
import interfaces.IProductoDAO;
import interfaces.IVentaDAO;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import util.Csrf;
import util.FiltroFechas;
import util.Paginacion;
import java.net.URLEncoder;

@WebServlet(name = "VentaServlet", urlPatterns = {"/interno/ventas"})
public class VentaServlet extends HttpServlet {

    private final IVentaDAO ventaDAO = new VentaDAO();
    private final IProductoDAO productoDAO = new ProductoDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // 1. Filtros de fecha.
            FiltroFechas filtro = FiltroFechas.de(request);

            if (filtro.getError() != null) {
                response.sendError(400, filtro.getError());
                return;
            }

            String desde = filtro.getDesdeSql();
            String hasta = filtro.getHastaSql();

            // 2. Búsqueda, tipo de búsqueda y estado.
            String busqueda = limpiar(request.getParameter("busqueda"));
            String tipoBusqueda = limpiar(request.getParameter("tipoBusqueda"));
            String estado = limpiar(request.getParameter("estado"));

            if (!"numero".equals(tipoBusqueda)
                    && !"cliente".equals(tipoBusqueda)
                    && !"documento".equals(tipoBusqueda)) {
                tipoBusqueda = "cliente";
            }

            if (!"REGISTRADA".equals(estado)
                    && !"ANULADA".equals(estado)) {
                estado = "";
            }

            // 3. Contar y construir paginación.
            int total = ventaDAO.contar(
                    desde,
                    hasta,
                    busqueda,
                    tipoBusqueda,
                    estado
            );

            Paginacion pag = Paginacion.de(request, total);

            // 4. Obtener solamente los registros de la página actual.
            List<Venta> ventas = ventaDAO.listarPagina(
                    desde,
                    hasta,
                    busqueda,
                    tipoBusqueda,
                    estado,
                    pag.getTam(),
                    pag.getDesplazamiento()
            );

            request.setAttribute("ventas", ventas);
            request.setAttribute("pag", pag);
            request.setAttribute("filtro", filtro);

            // 5. Conservar filtros en la interfaz.
            request.setAttribute("busqueda", busqueda);
            request.setAttribute("tipoBusquedaFiltro", tipoBusqueda);
            request.setAttribute("estadoFiltro", estado);

            request.setAttribute("productos",
                    productoDAO.listarCatalogo(null, null, true));

            request.setAttribute("totalVentas",
                    ventaDAO.totalPeriodo(desde, hasta));

            request.setAttribute("totalRegistros", total);

            // 6. Consultar detalle si se solicitó.
            String idVentaTexto = request.getParameter("idVenta");

            if (idVentaTexto != null
                    && !idVentaTexto.trim().isEmpty()) {

                try {
                    int idVenta = Integer.parseInt(idVentaTexto);

                    if (idVenta <= 0) {
                        response.sendError(400, "ID de venta no válido.");
                        return;
                    }

                    Venta ventaSeleccionada
                            = ventaDAO.buscarPorId(idVenta);

                    if (ventaSeleccionada == null) {
                        response.sendError(404, "La venta no existe.");
                        return;
                    }

                    request.setAttribute(
                            "ventaSeleccionada", ventaSeleccionada);

                    request.setAttribute(
                            "detallesVenta",
                            ventaDAO.listarDetalles(idVenta));

                } catch (NumberFormatException e) {
                    response.sendError(400, "ID de venta no válido.");
                    return;
                }
            }

            // 7. Token CSRF.
            HttpSession sesion = request.getSession(false);
            request.setAttribute("csrf", Csrf.token(sesion));

            // Parámetros de consulta para conservar filtros.
            request.setAttribute(
                    "consultaExtra",
                    Paginacion.extraHtmlVentas(
                            filtro, pag, busqueda, tipoBusqueda, estado
                    )
            );

            request.setAttribute(
                    "consultaVolver",
                    Paginacion.volverHtmlVentas(
                            filtro, pag, busqueda, tipoBusqueda, estado
                    )
            );

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/interno/ventas.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            getServletContext().log(
                    "Error al cargar el módulo de ventas", e);

            response.sendError(
                    500, "No se pudieron cargar las ventas.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Validar CSRF.
        if (!Csrf.valido(request)) {
            response.sendError(403, "Solicitud no válida.");
            return;
        }

        HttpSession sesion = request.getSession(false);

        if (sesion == null
                || !(sesion.getAttribute("usuario") instanceof Usuario)) {
            response.sendError(401, "Debe iniciar sesión.");
            return;
        }

        Usuario usuario = (Usuario) sesion.getAttribute("usuario");

        String accion = request.getParameter("accion");

        if ("anular".equals(accion)) {
            anularVenta(request, response, sesion, usuario);
            return;
        }

        if (accion == null || "registrar".equals(accion)) {
            registrarVenta(request, response, sesion, usuario);
            return;
        }

        response.sendError(400, "Operación no válida.");
    }

    /**
     * Registra una venta presencial.
     */
    private void registrarVenta(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession sesion,
            Usuario usuario)
            throws IOException {

        try {
            String comprobante
                    = limpiar(request.getParameter("tipoComprobante"));

            String[] ids
                    = request.getParameterValues("idProducto");

            String[] cantidades
                    = request.getParameterValues("cantidad");

            if (ids == null || cantidades == null
                    || ids.length == 0 || ids.length != cantidades.length) {

                throw new IllegalArgumentException(
                        "Debe seleccionar al menos un producto.");
            }

            Venta venta = new Venta();

            venta.setIdUsuario(usuario.getIdUsuario());
            venta.setTipoComprobante(comprobante);

            // Cliente registrado, si se seleccionó uno.
            String idClienteTexto
                    = limpiar(request.getParameter("idCliente"));

            if (!idClienteTexto.isEmpty()) {
                int idCliente = Integer.parseInt(idClienteTexto);

                if (idCliente <= 0) {
                    throw new IllegalArgumentException(
                            "El cliente seleccionado no es válido.");
                }

                venta.setIdCliente(idCliente);
            }

            // Datos del comprador.
            venta.setNombreCliente(
                    limpiar(request.getParameter("nombreCliente")));

            venta.setDocumentoCliente(
                    limpiar(request.getParameter("documentoCliente")));

            venta.setDireccionCliente(
                    limpiar(request.getParameter("direccionCliente")));

            venta.setTelefonoCliente(
                    limpiar(request.getParameter("telefonoCliente")));

            List<DetalleVenta> detalles = new ArrayList<>();

            for (int i = 0; i < ids.length; i++) {

                int idProducto = Integer.parseInt(ids[i]);
                int cantidad = Integer.parseInt(cantidades[i]);

                if (idProducto <= 0 || cantidad <= 0) {
                    throw new IllegalArgumentException(
                            "Revise los productos y las cantidades.");
                }

                DetalleVenta detalle = new DetalleVenta();

                detalle.setIdProducto(idProducto);
                detalle.setCantidad(cantidad);

                detalles.add(detalle);
            }

            int idVenta = ventaDAO.registrar(venta, detalles);

            sesion.setAttribute(
                    "mensajeVenta",
                    "Venta N.º " + idVenta
                    + " registrada correctamente.");

        } catch (SQLException | IllegalArgumentException e) {

            getServletContext().log(
                    "Error al registrar venta", e);

            sesion.setAttribute(
                    "errorVenta",
                    "No se pudo registrar la venta: " + e.getMessage());
        }

        response.sendRedirect(
                request.getContextPath() + "/interno/ventas"
                + consultaConFiltros(request));
    }

    /**
     * Anula una venta presencial y registra el motivo.
     */
    private void anularVenta(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession sesion,
            Usuario usuario)
            throws IOException {

        try {
            String idTexto
                    = limpiar(request.getParameter("idVenta"));

            String observacion
                    = limpiar(request.getParameter("observacionAnulacion"));

            int idVenta = Integer.parseInt(idTexto);

            if (idVenta <= 0) {
                throw new IllegalArgumentException(
                        "El identificador de venta no es válido.");
            }

            if (observacion.isEmpty()) {
                throw new IllegalArgumentException(
                        "Debe indicar el motivo de la anulación.");
            }

            boolean anulada = ventaDAO.anular(
                    idVenta,
                    usuario.getIdUsuario(),
                    observacion
            );

            if (anulada) {
                sesion.setAttribute(
                        "mensajeVenta",
                        "La venta N.º " + idVenta
                        + " fue anulada correctamente y se devolvió el stock.");
            } else {
                sesion.setAttribute(
                        "errorVenta",
                        "No se pudo anular la venta. Puede que ya esté anulada, "
                        + "no exista o provenga de un pedido en línea.");
            }

        } catch (SQLException | IllegalArgumentException e) {

            getServletContext().log(
                    "Error al anular venta", e);

            sesion.setAttribute(
                    "errorVenta",
                    "No se pudo anular la venta: " + e.getMessage());
        }

        response.sendRedirect(
                request.getContextPath() + "/interno/ventas"
                + consultaConFiltros(request));
    }

    private String limpiar(String valor) {
        return valor == null ? "" : valor.trim();
    }

    private String consultaConFiltros(HttpServletRequest request) {

        String consulta = Paginacion.consultaDe(request);

        String tipoBusqueda = limpiar(
                request.getParameter("tipoBusqueda")
        );

        if (!"numero".equals(tipoBusqueda)
                && !"cliente".equals(tipoBusqueda)
                && !"documento".equals(tipoBusqueda)) {
            tipoBusqueda = "cliente";
        }

        StringBuilder resultado = new StringBuilder(
                consulta == null ? "" : consulta
        );

        resultado.append(resultado.indexOf("?") >= 0 ? "&" : "?");
        resultado.append("tipoBusqueda=").append(
                URLEncoder.encode(tipoBusqueda, java.nio.charset.StandardCharsets.UTF_8)
        );

        return resultado.toString();
    }

}
