package controlador;

import dao.CompraDAO;
import dao.ProductoDAO;
import dao.ProveedorDAO;
import entidad.Compra;
import entidad.DetalleCompra;
import interfaces.ICompraDAO;
import interfaces.IProductoDAO;
import interfaces.IProveedorDAO;
import java.io.IOException;
import java.math.BigDecimal;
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
import entidad.Usuario;

/**
 * Compras a proveedores (entradas de mercadería). Solo administrador: lo
 * garantiza AutenticacionFiltro (RUTAS_SOLO_ADMIN).
 *
 * Acciones (POST, campo "accion"): registrar | anular
 *
 * @author Diego
 */
@WebServlet(name = "CompraServlet", urlPatterns = {"/interno/compras"})
public class CompraServlet extends HttpServlet {

    private final ICompraDAO compraDAO = new CompraDAO();
    private final IProveedorDAO proveedorDAO = new ProveedorDAO();
    private final IProductoDAO productoDAO = new ProductoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();

        // Mensaje de la operación anterior (se muestra una sola vez)
        for (String clave : new String[]{"flashOk", "flashError"}) {
            Object valor = sesion.getAttribute(clave);
            if (valor != null) {
                request.setAttribute(clave.equals("flashOk") ? "ok" : "error", valor);
                sesion.removeAttribute(clave);
            }
        }

        try {
            // Historial paginado y filtrado.
            FiltroFechas filtro = FiltroFechas.de(request);

            String desde = filtro.getDesdeSql();
            String hasta = filtro.getHastaSql();

// Recuperar los filtros de búsqueda.
            String proveedor = limpiar(request.getParameter("proveedor"));
            String ruc = limpiar(request.getParameter("ruc"));
            String producto = limpiar(request.getParameter("producto"));

// Contar aplicando todos los filtros.
            int totalCompras = compraDAO.contar(
                    desde, hasta, proveedor, ruc, producto
            );

// Calcular la paginación.
            Paginacion pag = Paginacion.de(request, totalCompras);

// Consultar las compras de la página actual.
            request.setAttribute("compras",
                    compraDAO.listarPagina(
                            desde,
                            hasta,
                            proveedor,
                            ruc,
                            producto,
                            pag.getTam(),
                            pag.getDesplazamiento()
                    )
            );

// Datos para la vista.
            request.setAttribute("totalPeriodo", compraDAO.totalPeriodo(desde, hasta));
            request.setAttribute("filtro", filtro);
            request.setAttribute("pag", pag);

            request.setAttribute("proveedorFiltro", proveedor == null ? "" : proveedor);
            request.setAttribute("rucFiltro", ruc == null ? "" : ruc);
            request.setAttribute("productoFiltro", producto == null ? "" : producto);

            request.setAttribute("accion", "/interno/compras");
            request.setAttribute("ancla", "historial");

// Enlaces que conservan todos los filtros.
            request.setAttribute("consultaExtra",
                    Paginacion.extraHtml(filtro, pag, proveedor, ruc, producto));

            request.setAttribute("consultaVolver",
                    Paginacion.volverHtml(filtro, pag, proveedor, ruc, producto));

            request.setAttribute("proveedores", proveedorDAO.listar());

// Todos los productos activos, aunque no tengan stock.
            request.setAttribute("productos",
                    productoDAO.listarCatalogo(null, null, false));

            String idTexto = request.getParameter("idCompra");
            if (idTexto != null && !idTexto.trim().isEmpty()) {
                Integer idCompra = entero(idTexto);
                Compra compra = (idCompra == null) ? null : compraDAO.buscarPorId(idCompra);

                if (compra == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "La compra no existe.");
                    return;
                }
                request.setAttribute("compraSeleccionada", compra);
                request.setAttribute("detallesCompra", compraDAO.listarDetalles(idCompra));
            }
        } catch (SQLException e) {
            log("Error al listar compras", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No se pudieron cargar las compras.");
            return;
        }

        request.setAttribute("csrf", Csrf.token(sesion));
        request.getRequestDispatcher("/WEB-INF/vistas/interno/compras.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!Csrf.valido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Solicitud no válida. Recargue la página.");
            return;
        }

        HttpSession sesion = request.getSession();
        String accion = request.getParameter("accion");

        try {
            if ("registrar".equals(accion)) {
                int idCompra = registrar(request);
                sesion.setAttribute("flashOk", "Compra N.° " + idCompra
                        + " registrada. Se sumó la mercadería al stock.");

            } else if ("anular".equals(accion)) {

                Integer idCompra = entero(request.getParameter("idCompra"));

                if (idCompra == null) {
                    throw new IllegalArgumentException("Compra no válida.");
                }

                // Recuperar al usuario autenticado desde la sesión.
                Usuario usuario = (Usuario) sesion.getAttribute("usuario");

                if (usuario == null || !usuario.isAdministrador()) {
                    throw new IllegalArgumentException(
                            "No tiene autorización para anular esta compra.");
                }

                // Obtener y validar el motivo de anulación.
                String observacion = request.getParameter("observacionAnulacion");

                if (observacion == null || observacion.trim().isEmpty()) {
                    throw new IllegalArgumentException(
                            "Debe ingresar el motivo de la anulación.");
                }

                observacion = observacion.trim();

                if (observacion.length() > 500) {
                    throw new IllegalArgumentException(
                            "La observación no puede superar los 500 caracteres.");
                }

                // Ejecutar la anulación con los datos de auditoría.
                compraDAO.anular(
                        idCompra,
                        usuario.getIdUsuario(),
                        observacion
                );

                sesion.setAttribute("flashOk", "Compra N.° " + idCompra
                        + " anulada correctamente. Se descontó la mercadería del stock.");

            } else {
                throw new IllegalArgumentException("Acción no reconocida.");
            }
        } catch (IllegalArgumentException e) {
            sesion.setAttribute("flashError", e.getMessage());
        } catch (SQLException e) {
            log("Error al gestionar la compra", e);
            sesion.setAttribute("flashError", "No se pudo completar la operación: " + e.getMessage());
        }

        // Al anular se vuelve a la misma página y filtro; al registrar, a la primera (ahí aparece la nueva)
        String volver = "anular".equals(accion) ? Paginacion.consultaDe(request) : "";
        response.sendRedirect(request.getContextPath() + "/interno/compras" + (volver.isEmpty() ? "" : "?" + volver));
    }

    private int registrar(HttpServletRequest request) throws SQLException {
        Integer idProveedor = entero(request.getParameter("idProveedor"));
        String[] ids = request.getParameterValues("idProducto");
        String[] cantidades = request.getParameterValues("cantidad");
        String[] costos = request.getParameterValues("costoUnitario");

        if (idProveedor == null) {
            throw new IllegalArgumentException("Seleccione un proveedor.");
        }
        if (ids == null || cantidades == null || costos == null || ids.length == 0
                || ids.length != cantidades.length || ids.length != costos.length) {
            throw new IllegalArgumentException("Agregue al menos un producto.");
        }

        List<DetalleCompra> detalles = new ArrayList<>();

        try {
            for (int i = 0; i < ids.length; i++) {
                DetalleCompra d = new DetalleCompra();

                d.setIdProducto(Integer.parseInt(ids[i].trim()));
                d.setCantidad(Integer.parseInt(cantidades[i].trim()));

                // Registra el costo unitario de adquisición del producto.
                d.setCostoUnitario(new BigDecimal(costos[i].trim()));

                detalles.add(d);
            }
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Revise las cantidades y los costos de adquisición.");
        }

        Compra compra = new Compra();
        compra.setIdProveedor(idProveedor);
        return compraDAO.registrar(compra, detalles);
    }

    private Integer entero(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return null;
        }
        try {
            int n = Integer.parseInt(valor.trim());
            return n > 0 ? n : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String limpiar(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return null;
        }
        return valor.trim();
    }

}
