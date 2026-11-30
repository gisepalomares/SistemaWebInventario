
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.nio.charset.StandardCharsets"%>
<%@page import="entidad.Producto"%>
<%@page import="entidad.Venta"%>
<%@page import="entidad.DetalleVenta"%>
<%@page import="util.FiltroFechas"%>
<%@page import="util.Paginacion"%>

<%!
    private String esc(String texto) {
        if (texto == null) {
            return "";
        }
        return texto.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String js(String texto) {
        if (texto == null) {
            return "";
        }
        return texto.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", "\\r")
                .replace("\n", "\\n")
                .replace("<", "\\u003c")
                .replace(">", "\\u003e")
                .replace("&", "\\u0026");
    }

    private String url(String texto) {
        return URLEncoder.encode(texto == null ? "" : texto,
                StandardCharsets.UTF_8);
    }

    private String consultaVenta(FiltroFechas filtro, String busqueda,
            String tipoBusqueda, String estado, int tam, int pagina) {

        List<String> partes = new ArrayList<>();

        if (filtro != null && !filtro.consulta().isEmpty()) {
            partes.add(filtro.consulta());
        }

        if (busqueda != null && !busqueda.trim().isEmpty()) {
            partes.add("busqueda=" + url(busqueda.trim()));
        }

        if (tipoBusqueda != null && !tipoBusqueda.trim().isEmpty()) {
            partes.add("tipoBusqueda=" + url(tipoBusqueda.trim()));
        }

        if (estado != null && !estado.trim().isEmpty()) {
            partes.add("estado=" + url(estado.trim()));
        }

        if (tam != Paginacion.TAM_POR_DEFECTO) {
            partes.add("tam=" + tam);
        }

        if (pagina > 1) {
            partes.add("pagina=" + pagina);
        }

        return String.join("&", partes);
    }
%>

<%
    List<Producto> productos
            = (List<Producto>) request.getAttribute("productos");

    List<Venta> ventas
            = (List<Venta>) request.getAttribute("ventas");

    Venta ventaSeleccionada
            = (Venta) request.getAttribute("ventaSeleccionada");

    List<DetalleVenta> detallesVenta
            = (List<DetalleVenta>) request.getAttribute("detallesVenta");

    FiltroFechas filtro
            = (FiltroFechas) request.getAttribute("filtro");

    Paginacion pag
            = (Paginacion) request.getAttribute("pag");

    String csrf = (String) request.getAttribute("csrf");

    String mensaje = (String) session.getAttribute("mensajeVenta");
    String error = (String) session.getAttribute("errorVenta");

    session.removeAttribute("mensajeVenta");
    session.removeAttribute("errorVenta");

    String busqueda = (String) request.getAttribute("busqueda");
    String estadoFiltro = (String) request.getAttribute("estadoFiltro");
    String tipoBusquedaFiltro = (String) request.getAttribute("tipoBusquedaFiltro");

    if (busqueda == null) {
        busqueda = "";
    }

    if (estadoFiltro == null) {
        estadoFiltro = "";
    }

    if (!"numero".equals(tipoBusquedaFiltro)
            && !"cliente".equals(tipoBusquedaFiltro)
            && !"documento".equals(tipoBusquedaFiltro)) {
        tipoBusquedaFiltro = "cliente";
    }

    String ctx = request.getContextPath();

    String desde = filtro == null ? "" : filtro.getDesdeTexto();
    String hasta = filtro == null ? "" : filtro.getHastaTexto();

    int tam = pag == null ? Paginacion.TAM_POR_DEFECTO : pag.getTam();
    int paginaActual = pag == null ? 1 : pag.getPagina();
    int totalPaginas = pag == null ? 1 : pag.getTotalPaginas();
    int totalRegistros = pag == null ? 0 : pag.getTotal();

    String consultaBase = consultaVenta(
            filtro, busqueda, tipoBusquedaFiltro, estadoFiltro, tam, 1
    );

    Object totalVentas = request.getAttribute("totalVentas");
%>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>Ventas | ElectroSpeed</title>

        <jsp:include page="/WEB-INF/vistas/comunes/recursos.jsp"/>

        <link href="<%= ctx%>/css/acceso.css" rel="stylesheet">
        <link href="<%= ctx%>/css/estilos.css" rel="stylesheet" type="text/css"/>

    </head>

    <body>

        <jsp:include page="/WEB-INF/vistas/comunes/navbar-interno.jsp">
            <jsp:param name="activa" value="ventas"/>
        </jsp:include>

        <main>

            <!-- ENCABEZADO -->
            <div class="encabezado-pagina">
                <div class="container-fluid px-4 d-flex flex-wrap
                     justify-content-between align-items-center gap-3">

                    <div>
                        <h1>Módulo de Ventas</h1>
                        <p>Registro de ventas y consulta del historial.</p>
                    </div>

                    <button type="button" class="btn btn-es"
                            data-bs-toggle="modal"
                            data-bs-target="#modalVenta">

                        <i class="bi bi-plus-circle me-1"></i>
                        Nueva venta
                    </button>

                </div>
            </div>

            <div class="container-fluid px-4 pb-5">

                <!-- MENSAJES -->
                <% if (mensaje != null) {%>
                <div class="alert alert-success alert-dismissible fade show">
                    <i class="bi bi-check-circle me-1"></i>
                    <%= esc(mensaje)%>
                    <button type="button" class="btn-close"
                            data-bs-dismiss="alert"></button>
                </div>
                <% } %>

                <% if (error != null) {%>
                <div class="alert alert-danger alert-dismissible fade show">
                    <i class="bi bi-exclamation-triangle me-1"></i>
                    <%= esc(error)%>
                    <button type="button" class="btn-close"
                            data-bs-dismiss="alert"></button>
                </div>
                <% }%>

                <!-- RESUMEN -->
                <div class="row g-3 mb-4">

                    <div class="col-md-4">
                        <div class="panel-es p-3 h-100">
                            <div class="text-muted small">Ventas encontradas</div>
                            <div class="fs-4 fw-bold">
                                <%= totalRegistros%>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="panel-es p-3 h-100">
                            <div class="text-muted small">
                                Total vendido (sin anulaciones)
                            </div>
                            <div class="fs-4 fw-bold">
                                S/ <%= totalVentas == null ? "0.00" : totalVentas%>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="panel-es p-3 h-100">
                            <div class="text-muted small">Registros por página</div>
                            <div class="fs-4 fw-bold"><%= tam%></div>
                        </div>
                    </div>

                </div>

                <!-- HISTORIAL -->
                <div class="panel-es p-4 mb-4" id="historial">

                    <div class="d-flex flex-wrap justify-content-between
                         align-items-center gap-2 mb-3">

                        <div>
                            <h2 class="h5 mb-1">Historial de ventas</h2>
                            <p class="text-muted small mb-0">
                                Consulta, revisa y administra las ventas registradas.
                            </p>
                        </div>

                    </div>

                    <!-- FILTROS -->

                    <form action="<%= ctx%>/interno/ventas"
                          method="get" class="mb-4">

                        <div class="row g-2 align-items-end">

                            <!-- TIPO Y VALOR DE BÚSQUEDA -->
                            <div class="col-lg-5 col-md-6">
                                <label class="form-label" for="tipoBusqueda">
                                    Buscar por
                                </label>

                                <div class="input-group">
                                    <select class="form-select"
                                            name="tipoBusqueda"
                                            id="tipoBusqueda"
                                            style="max-width: 145px;">

                                        <option value="numero"
                                                <%= "numero".equals(tipoBusquedaFiltro) ? "selected" : ""%>>
                                            N.º de venta
                                        </option>

                                        <option value="cliente"
                                                <%= "cliente".equals(tipoBusquedaFiltro) ? "selected" : ""%>>
                                            Cliente
                                        </option>

                                        <option value="documento"
                                                <%= "documento".equals(tipoBusquedaFiltro) ? "selected" : ""%>>
                                            DNI / RUC
                                        </option>
                                    </select>

                                    <input type="text"
                                           class="form-control"
                                           id="busqueda"
                                           name="busqueda"
                                           value="<%= esc(busqueda)%>"
                                           placeholder="Buscar por cliente...">
                                </div>
                            </div>

                            <!-- ESTADO -->
                            <div class="col-lg-2 col-md-3">
                                <label class="form-label" for="estado">
                                    Estado
                                </label>

                                <select class="form-select" name="estado" id="estado">
                                    <option value="">Todos</option>

                                    <option value="REGISTRADA"
                                            <%= "REGISTRADA".equals(estadoFiltro) ? "selected" : ""%>>
                                        Registradas
                                    </option>

                                    <option value="ANULADA"
                                            <%= "ANULADA".equals(estadoFiltro) ? "selected" : ""%>>
                                        Anuladas
                                    </option>
                                </select>
                            </div>

                            <!-- PERIODO -->
                            <div class="col-lg-2 col-md-3">
                                <label class="form-label" for="rango">
                                    Periodo
                                </label>
                                <select class="form-select" name="rango" id="rango">

                                    <option value="hoy"
                                            <%= "hoy".equals(request.getParameter("rango"))
                                                    || request.getParameter("rango") == null
                                                    || "".equals(request.getParameter("rango")) ? "selected" : ""%>>
                                        Hoy
                                    </option>

                                    <option value="7dias"
                                            <%= "7dias".equals(request.getParameter("rango")) ? "selected" : ""%>>
                                        Últimos 7 días
                                    </option>

                                    <option value="mes"
                                            <%= "mes".equals(request.getParameter("rango")) ? "selected" : ""%>>
                                        Este mes
                                    </option>

                                    <option value="personalizado"
                                            <%= "personalizado".equals(request.getParameter("rango")) ? "selected" : ""%>>
                                        Personalizado
                                    </option>

                                </select>

                            </div>

                        </div>

                        <!-- FECHAS PERSONALIZADAS -->
                        <div id="bloqueFechasPersonalizadas" class="row g-2 mt-2">

                            <div class="col-md-3">
                                <label class="form-label" for="desde">
                                    Desde
                                </label>

                                <input type="date"
                                       class="form-control"
                                       name="desde"
                                       id="desde"
                                       value="<%= esc(desde)%>">
                            </div>

                            <div class="col-md-3">
                                <label class="form-label" for="hasta">
                                    Hasta
                                </label>

                                <input type="date"
                                       class="form-control"
                                       name="hasta"
                                       id="hasta"
                                       value="<%= esc(hasta)%>">
                            </div>

                        </div>

                        <!-- BOTONES -->
                        <div class="d-flex flex-wrap gap-2 mt-3">

                            <button type="submit" class="btn btn-es">
                                <i class="bi bi-search me-1"></i>
                                Buscar
                            </button>

                            <a href="<%= ctx%>/interno/ventas"
                               class="btn btn-es-outline">
                                <i class="bi bi-x-circle me-1"></i>
                                Limpiar filtros
                            </a>

                        </div>

                    </form>


                    <!-- TABLA -->
                    <div class="table-responsive">

                        <table class="table table-hover align-middle mb-0 tabla-es">

                            <thead>
                                <tr>
                                    <th>N.º</th>
                                    <th>Fecha</th>
                                    <th>Cliente</th>
                                    <th>Vendedor</th>
                                    <th>Comprobante</th>
                                    <th>Total</th>
                                    <th>Estado</th>
                                    <th class="text-center">Acciones</th>
                                </tr>
                            </thead>

                            <tbody>

                                <% if (ventas != null && !ventas.isEmpty()) {
                                        for (Venta v : ventas) {

                                            boolean anulada
                                                    = "ANULADA".equals(v.getEstado());

                                            String nombreCliente = v.getNombreCliente();
                                            if (nombreCliente == null || nombreCliente.trim().isEmpty()) {
                                                nombreCliente = "Cliente general";
                                            }

                                            String nombreVendedor = v.getNombreVendedor();
                                            if (nombreVendedor == null || nombreVendedor.trim().isEmpty()) {
                                                nombreVendedor = "Usuario " + v.getIdUsuario();
                                            }
                                %>

                                <tr>
                                    <td class="fw-semibold">
                                        <%= v.getIdVenta()%>
                                    </td>

                                    <td>
                                        <%= v.getFecha() == null ? "-" : v.getFecha()%>
                                    </td>

                                    <td>
                                        <div class="fw-semibold">
                                            <%= esc(nombreCliente)%>
                                        </div>
                                        <small class="text-muted">
                                            <%= esc(v.getDocumentoCliente())%>
                                        </small>
                                    </td>

                                    <td>
                                        <%= esc(nombreVendedor)%>
                                    </td>

                                    <td>
                                        <%= esc(v.getTipoComprobante())%>
                                    </td>

                                    <td class="fw-semibold">
                                        S/ <%= v.getTotal()%>
                                    </td>

                                    <td>
                                        <% if (anulada) { %>
                                        <span class="estado-venta estado-anulada">
                                            Anulada
                                        </span>
                                        <% } else { %>
                                        <span class="estado-venta estado-registrada">
                                            Registrada
                                        </span>
                                        <% }%>
                                    </td>

                                    <td class="text-center text-nowrap">

                                        <a class="btn btn-sm btn-es-outline"
                                           title="Ver detalle"
                                           href="<%= ctx%>/interno/ventas?idVenta=<%= v.getIdVenta()%><%= consultaBase.isEmpty() ? "" : "&" + consultaBase%>">

                                            <i class="bi bi-eye"></i>Ver detalle
                                        </a>

                                        <% if (!anulada && v.getIdPedido() == null) {%>

                                        <button type="button"
                                                class="btn btn-sm btn-outline-danger"
                                                title="Anular venta"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalAnular"
                                                data-id="<%= v.getIdVenta()%>">

                                            <i class="bi bi-x-circle"></i> Anular
                                        </button>

                                        <% } %>

                                    </td>
                                </tr>

                                <%  }
                                } else { %>

                                <tr>
                                    <td colspan="8" class="text-center py-4">
                                        <i class="bi bi-inbox fs-3 d-block mb-2 text-muted"></i>
                                        No se encontraron ventas con los filtros seleccionados.
                                    </td>
                                </tr>

                                <% }%>

                            </tbody>
                        </table>

                    </div>


                    <!-- ================= Paginación del historial ================= -->
                    <div class="d-flex flex-wrap justify-content-between align-items-center
                         gap-3 p-3 border-top">

                        <!-- Información de registros -->
                        <div class="text-muted small">
                            Mostrando
                            <strong><%= pag == null ? 0 : pag.getDesde()%></strong> -
                            <strong><%= pag == null ? 0 : pag.getHasta()%></strong>
                            de
                            <strong><%= totalRegistros%></strong> ventas
                        </div>

                        <!-- Tamaño de página -->
                        <form action="<%= ctx%>/interno/ventas#historial"
                              method="get"
                              class="d-flex align-items-center gap-2">

                            <span class="small text-muted">Mostrar:</span>

                            <input type="hidden" name="busqueda"
                                   value="<%= esc(busqueda)%>">

                            <input type="hidden" name="tipoBusqueda"
                                   value="<%= esc(tipoBusquedaFiltro)%>">

                            <input type="hidden" name="estado"
                                   value="<%= esc(estadoFiltro)%>">


                            <input type="hidden" name="rango"
                                   value="<%= esc(request.getParameter("rango"))%>">

                            <input type="hidden" name="desde"
                                   value="<%= esc(desde)%>">

                            <input type="hidden" name="hasta"
                                   value="<%= esc(hasta)%>">

                            <select name="tam"
                                    class="form-select form-select-sm"
                                    style="width: 85px;"
                                    onchange="this.form.submit()">

                                <option value="10" <%= tam == 10 ? "selected" : ""%>>10</option>
                                <option value="25" <%= tam == 25 ? "selected" : ""%>>25</option>
                                <option value="50" <%= tam == 50 ? "selected" : ""%>>50</option>

                            </select>

                            <span class="small text-muted">por página</span>

                        </form>

                        <!-- Navegación -->
                        <nav aria-label="Paginación del historial">

                            <ul class="pagination pagination-sm mb-0">

                                <li class="page-item <%= paginaActual <= 1 ? "disabled" : ""%>">

                                    <a class="page-link"
                                       href="<%= ctx%>/interno/ventas?<%= consultaVenta(filtro, busqueda, tipoBusquedaFiltro, estadoFiltro, tam, Math.max(1, paginaActual - 1))%>#historial"
                                       aria-label="Anterior">

                                        <i class="bi bi-chevron-left"></i>

                                    </a>
                                </li>

                                <%
                                    int inicio = Math.max(1, paginaActual - 2);
                                    int fin = Math.min(totalPaginas, paginaActual + 2);

                                    for (int i = inicio; i <= fin; i++) {
                                %>

                                <li class="page-item <%= paginaActual == i ? "active" : ""%>">

                                    <a class="page-link"
                                       href="<%= ctx%>/interno/ventas?<%= consultaVenta(filtro, busqueda, tipoBusquedaFiltro, estadoFiltro, tam, i)%>#historial">

                                        <%= i%>

                                    </a>
                                </li>

                                <% }%>

                                <li class="page-item <%= paginaActual >= totalPaginas ? "disabled" : ""%>">

                                    <a class="page-link"
                                       href="<%= ctx%>/interno/ventas?<%= consultaVenta(filtro, busqueda, tipoBusquedaFiltro, estadoFiltro, tam, Math.min(totalPaginas, paginaActual + 1))%>#historial"
                                       aria-label="Siguiente">

                                        <i class="bi bi-chevron-right"></i>

                                    </a>
                                </li>

                            </ul>
                        </nav>

                    </div>
                    <!-- ================= Fin de paginación ================= -->





                </div>

            </div>
        </main>

        <!-- =====================================================
             MODAL: REGISTRAR VENTA
        ===================================================== -->
        <div class="modal fade" id="modalVenta" tabindex="-1"
             aria-labelledby="tituloModalVenta" aria-hidden="true">

            <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
                <div class="modal-content">

                    <div class="modal-header">
                        <h5 class="modal-title fw-semibold" id="tituloModalVenta">
                            Registrar nueva venta
                        </h5>
                        <button type="button" class="btn-close"
                                data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>

                    <form action="<%= ctx%>/interno/ventas"
                          method="post" id="formVenta">

                        <!-- Token de seguridad CSRF -->
                        <input type="hidden" name="csrf" value="<%= esc(csrf)%>">

                        <!-- Acción que ejecutará el Servlet -->
                        <input type="hidden" name="accion" value="registrar">

                        <div class="modal-body">
                            
                            <!-- Acción que ejecutará el Servlet -->
                            <input type="hidden" name="accion" value="registrar">

                            <!-- COMPROBANTE Y DATOS DEL CLIENTE -->
                            <div class="row g-3 align-items-end mb-4">

                                <div class="col-12 col-md-3 col-lg-2">
                                    <label for="tipoComprobante" class="form-label">
                                        Comprobante
                                    </label>
                                    <select class="form-select" name="tipoComprobante"
                                            id="tipoComprobante" required>
                                        <option value="BOLETA" selected>Boleta</option>
                                        <option value="FACTURA">Factura</option>
                                    </select>
                                </div>

                                <div class="col-12 col-md-5 col-lg-4">
                                    <label for="nombreCliente" class="form-label">
                                        Nombre o razón social <span class="text-danger">*</span>
                                    </label>
                                    <input type="text" class="form-control"
                                           name="nombreCliente" id="nombreCliente"
                                           maxlength="120" required>
                                </div>

                                <div class="col-12 col-md-4 col-lg-3">
                                    <label for="documentoCliente" class="form-label"
                                           id="labelDocumentoCliente">
                                        DNI <span class="text-danger">*</span>
                                    </label>
                                    <input type="text" class="form-control"
                                           name="documentoCliente" id="documentoCliente"
                                           maxlength="8" inputmode="numeric"
                                           placeholder="DNI de 8 dígitos" required>
                                </div>

                                <div class="col-12 col-md-6 col-lg-3">
                                    <label for="telefonoCliente" class="form-label">
                                        Teléfono
                                    </label>
                                    <input type="text" class="form-control"
                                           name="telefonoCliente" id="telefonoCliente"
                                           maxlength="20">
                                </div>

                                <div class="col-12">
                                    <label for="direccionCliente" class="form-label">
                                        Dirección
                                    </label>
                                    <input type="text" class="form-control"
                                           name="direccionCliente" id="direccionCliente"
                                           maxlength="200">
                                </div>

                            </div>

                            <hr class="my-3">

                            <!-- DETALLE DE PRODUCTOS -->
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="fw-semibold mb-0">Productos de la venta</h6>

                                <button type="button" class="btn btn-es btn-sm"
                                        id="btnAgregarProducto">
                                    <i class="bi bi-plus-lg me-1"></i>
                                    Agregar producto
                                </button>
                            </div>

                            <div class="table-responsive">
                                <table class="table table-bordered align-middle venta-tabla">
                                    <thead>
                                        <tr>
                                            <th style="min-width: 260px;">Producto</th>
                                            <th class="text-center" style="width: 150px;">
                                                Precio unitario
                                            </th>
                                            <th class="text-center" style="width: 120px;">
                                                Cantidad
                                            </th>
                                            <th class="text-end" style="width: 150px;">
                                                Subtotal
                                            </th>
                                            <th class="text-center" style="width: 75px;">
                                                Acción
                                            </th>
                                        </tr>
                                    </thead>

                                    <tbody id="filasProductos">
                                        <!-- La primera fila se generará al abrir el modal -->
                                    </tbody>
                                </table>
                            </div>

                            <div class="d-flex justify-content-end mt-3">
                                <div class="venta-total-box">
                                    <span>Total de la venta</span>
                                    <strong>S/ <span id="totalVenta">0.00</span></strong>
                                </div>
                            </div>

                        </div><!-- Cierre de modal-body -->

                        <div class="modal-footer">

                            <button type="button" class="btn btn-secondary"
                                    data-bs-dismiss="modal">
                                Cancelar
                            </button>

                            <button type="submit" id="btnRegistrar"
                                    class="btn btn-es">
                                <i class="bi bi-save me-1"></i>
                                Registrar venta
                            </button>

                        </div>

                    </form>

                </div>
            </div>
        </div>

        <!-- =====================================================
             MODAL: DETALLE DE VENTA
        ===================================================== -->
        <div class="modal fade" id="modalDetalle" tabindex="-1"
             aria-labelledby="tituloModalDetalle" aria-hidden="true">

            <div class="modal-dialog modal-lg modal-dialog-scrollable">

                <div class="modal-content">

                    <div class="modal-header">
                        <h5 class="modal-title" id="tituloModalDetalle">
                            <i class="bi bi-receipt me-1"></i>
                            Detalle de venta
                        </h5>

                        <button type="button" class="btn-close"
                                data-bs-dismiss="modal"></button>
                    </div>

                    <div class="modal-body">

                        <% if (ventaSeleccionada != null) {%>

                        <div class="d-flex justify-content-between
                             flex-wrap gap-2 mb-3">

                            <div>
                                <div class="text-muted small">Número de venta</div>
                                <div class="fs-5 fw-bold">
                                    N.º <%= ventaSeleccionada.getIdVenta()%>
                                </div>
                            </div>

                            <div>
                                <% if ("ANULADA".equals(ventaSeleccionada.getEstado())) { %>
                                <span class="estado-venta estado-anulada">
                                    Anulada
                                </span>
                                <% } else { %>
                                <span class="estado-venta estado-registrada">
                                    Registrada
                                </span>
                                <% }%>
                            </div>

                        </div>

                        <div class="row g-3 mb-3">

                            <div class="col-md-6">
                                <div class="detalle-dato">
                                    <strong>Fecha:</strong>
                                    <%= ventaSeleccionada.getFecha() == null
                                            ? "-" : ventaSeleccionada.getFecha()%>
                                </div>

                                <div class="detalle-dato">
                                    <strong>Comprobante:</strong>
                                    <%= esc(ventaSeleccionada.getTipoComprobante())%>
                                </div>

                                <div class="detalle-dato">
                                    <strong>Vendedor:</strong>
                                    <%= esc(ventaSeleccionada.getNombreVendedor())%>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="detalle-dato">
                                    <strong>Cliente:</strong>
                                    <%= esc(ventaSeleccionada.getNombreCliente())%>
                                </div>

                                <div class="detalle-dato">
                                    <strong>Documento:</strong>
                                    <%= esc(ventaSeleccionada.getDocumentoCliente())%>
                                </div>

                                <div class="detalle-dato">
                                    <strong>Teléfono:</strong>
                                    <%= esc(ventaSeleccionada.getTelefonoCliente())%>
                                </div>

                                <div class="detalle-dato">
                                    <strong>Dirección:</strong>
                                    <%= esc(ventaSeleccionada.getDireccionCliente())%>
                                </div>
                            </div>

                        </div>

                        <h6 class="fw-bold mt-4 mb-3">Productos vendidos</h6>

                        <div class="table-responsive">
                            <table class="table table-sm table-hover align-middle">

                                <thead>
                                    <tr>
                                        <th>Producto</th>
                                        <th>SKU</th>
                                        <th class="text-center">Cant.</th>
                                        <th class="text-end">P. unitario</th>
                                        <th class="text-end">Subtotal</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <% if (detallesVenta != null && !detallesVenta.isEmpty()) {
                                            for (DetalleVenta d : detallesVenta) {%>

                                    <tr>
                                        <td><%= esc(d.getNombreProducto())%></td>
                                        <td><%= esc(d.getCodigoSku())%></td>
                                        <td class="text-center"><%= d.getCantidad()%></td>
                                        <td class="text-end">S/ <%= d.getPrecioUnitario()%></td>
                                        <td class="text-end">S/ <%= d.getSubtotal()%></td>
                                    </tr>

                                    <%  }
                                    } else { %>

                                    <tr>
                                        <td colspan="5" class="text-center">
                                            No hay detalles registrados.
                                        </td>
                                    </tr>

                                    <% }%>

                                </tbody>

                            </table>
                        </div>

                        <div class="text-end border-top pt-3 mt-3">
                            <span class="text-muted">Total de venta</span>
                            <div class="fs-4 fw-bold">
                                S/ <%= ventaSeleccionada.getTotal()%>
                            </div>
                        </div>

                        <% if ("ANULADA".equals(ventaSeleccionada.getEstado())) {%>

                        <div class="alert alert-danger mt-3 mb-0">
                            <h6 class="fw-bold">
                                Información de anulación
                            </h6>

                            <div>
                                <strong>Fecha:</strong>
                                <%= ventaSeleccionada.getFechaAnulacion() == null
                                        ? "-" : ventaSeleccionada.getFechaAnulacion()%>
                            </div>

                            <div>
                                <strong>Usuario:</strong>
                                <%= ventaSeleccionada.getIdUsuarioAnulacion() == null
                                        ? "-" : ventaSeleccionada.getIdUsuarioAnulacion()%>
                            </div>

                            <div class="mt-2">
                                <strong>Motivo:</strong><br>
                                <%= esc(ventaSeleccionada.getObservacionAnulacion())%>
                            </div>
                        </div>

                        <% } %>

                        <% } else { %>

                        <div class="text-center text-muted py-4">
                            No se seleccionó una venta.
                        </div>

                        <% }%>

                    </div>

                    <div class="modal-footer">

                        <a href="<%= ctx%>/interno/ventas<%= consultaBase.isEmpty() ? "" : "?" + consultaBase%>#historial"
                           class="btn btn-secondary">
                            Volver al historial
                        </a>

                        <button type="button" class="btn btn-es"
                                data-bs-dismiss="modal">
                            Cerrar
                        </button>

                    </div>

                </div>
            </div>
        </div>

        <!-- =====================================================
             MODAL: ANULAR VENTA
        ===================================================== -->
        <div class="modal fade" id="modalAnular" tabindex="-1"
             aria-labelledby="tituloModalAnular" aria-hidden="true">

            <div class="modal-dialog">

                <div class="modal-content">

                    <form action="<%= ctx%>/interno/ventas"
                          method="post" id="formAnular">

                        <div class="modal-header">
                            <h5 class="modal-title" id="tituloModalAnular">
                                <i class="bi bi-exclamation-triangle text-danger me-1"></i>
                                Anular venta
                            </h5>

                            <button type="button" class="btn-close"
                                    data-bs-dismiss="modal"></button>
                        </div>

                        <div class="modal-body">

                            <input type="hidden" name="csrf"
                                   value="<%= esc(csrf)%>">

                            <input type="hidden" name="accion" value="anular">

                            <input type="hidden" name="idVenta" id="idVentaAnular">

                            <!-- CONSERVAR FILTROS -->
                            <input type="hidden" name="busqueda" value="<%= esc(busqueda)%>">
                            <input type="hidden" name="tipoBusqueda"
                                   value="<%= esc(tipoBusquedaFiltro)%>">
                            <input type="hidden" name="estado" value="<%= esc(estadoFiltro)%>">
                            <input type="hidden" name="desde" value="<%= esc(desde)%>">
                            <input type="hidden" name="hasta" value="<%= esc(hasta)%>">
                            <input type="hidden" name="rango"
                                   value="<%= esc(request.getParameter("rango"))%>">
                            <input type="hidden" name="tam" value="<%= tam%>">
                            <input type="hidden" name="pagina" value="<%= paginaActual%>">

                            <div class="alert alert-warning">
                                Esta operación anulará la venta y devolverá
                                las cantidades correspondientes al inventario.
                                La operación no se puede repetir.
                            </div>

                            <div class="mb-3">
                                <label class="form-label" for="observacionAnulacion">
                                    Motivo de la anulación
                                </label>

                                <textarea class="form-control"
                                          name="observacionAnulacion"
                                          id="observacionAnulacion"
                                          rows="4"
                                          maxlength="500"
                                          required
                                          placeholder="Explica por qué se anula esta venta..."></textarea>

                                <div class="form-text">
                                    Máximo 500 caracteres.
                                </div>
                            </div>

                        </div>

                        <div class="modal-footer">

                            <button type="button" class="btn btn-secondary"
                                    data-bs-dismiss="modal">
                                Cancelar
                            </button>

                            <button type="submit" class="btn btn-danger"
                                    id="btnConfirmarAnulacion">

                                <i class="bi bi-x-circle me-1"></i>
                                Confirmar anulación
                            </button>

                        </div>

                    </form>

                </div>
            </div>
        </div>

        <!-- DATOS Y FUNCIONES JAVASCRIPT -->
        <script>

            const productos = [
            <% if (productos != null) {
                    for (int i = 0; i < productos.size(); i++) {
                        Producto p = productos.get(i);
            %>
            {
            id: <%= p.getIdProducto()%>,
                    sku: "<%= js(p.getCodigoSku())%>",
                    nombre: "<%= js(p.getNombre())%>",
                    precio: <%= p.getPrecioVenta() == null ? "0" : p.getPrecioVenta().toPlainString()%>,
                    stock: <%= p.getStockDisponible()%>
            }<%= i < productos.size() - 1 ? "," : ""%>
            <%  }
                } %>
            ];

// =====================================================
// AGREGAR PRODUCTOS A LA TABLA
// =====================================================

            function agregarProducto() {

                const contenedor = document.getElementById("filasProductos");
                const fila = document.createElement("tr");

                fila.className = "venta-fila";

                // COLUMNA: PRODUCTO
                const celdaProducto = document.createElement("td");

                const selector = document.createElement("select");
                selector.name = "idProducto";
                selector.className = "form-select";
                selector.required = true;

                const opcionInicial = document.createElement("option");
                opcionInicial.value = "";
                opcionInicial.textContent = "Seleccionar producto";
                opcionInicial.disabled = true;
                opcionInicial.selected = true;

                selector.appendChild(opcionInicial);

                productos.forEach(p => {
                    const opcion = document.createElement("option");
                    opcion.value = p.id;
                    opcion.textContent = p.sku + " - " + p.nombre;
                    selector.appendChild(opcion);
                });

                if (productos.length === 0) {
                    opcionInicial.textContent = "No hay productos disponibles";
                    selector.disabled = true;
                }

                const stock = document.createElement("small");
                stock.className = "venta-stock text-muted";

                celdaProducto.appendChild(selector);
                celdaProducto.appendChild(stock);

                // COLUMNA: PRECIO UNITARIO
                const celdaPrecio = document.createElement("td");
                celdaPrecio.className = "text-center";

                const precio = document.createElement("input");
                precio.type = "text";
                precio.className = "form-control venta-precio";
                precio.readOnly = true;
                precio.placeholder = "S/ 0.00";

                celdaPrecio.appendChild(precio);

                // COLUMNA: CANTIDAD
                const celdaCantidad = document.createElement("td");
                celdaCantidad.className = "text-center";

                const cantidad = document.createElement("input");
                cantidad.type = "number";
                cantidad.name = "cantidad";
                cantidad.className = "form-control text-center";
                cantidad.min = "1";
                cantidad.step = "1";
                cantidad.value = "1";
                cantidad.required = true;

                celdaCantidad.appendChild(cantidad);

                // COLUMNA: SUBTOTAL
                const celdaSubtotal = document.createElement("td");
                celdaSubtotal.className = "text-end fw-semibold venta-subtotal";
                celdaSubtotal.textContent = "S/ 0.00";

                // COLUMNA: ACCIÓN
                const celdaAccion = document.createElement("td");
                celdaAccion.className = "text-center";

                const eliminar = document.createElement("button");
                eliminar.type = "button";
                eliminar.className = "btn btn-sm btn-outline-danger";
                eliminar.innerHTML = '<i class="bi bi-trash"></i>';
                eliminar.title = "Eliminar producto";

                eliminar.addEventListener("click", function () {
                    fila.remove();
                    calcularTotal();
                });

                celdaAccion.appendChild(eliminar);

                // ACTUALIZAR PRECIO Y STOCK
                function actualizarFila() {

                    const producto = productos.find(
                            p => p.id === Number(selector.value)
                    );

                    if (!producto) {
                        precio.value = "";
                        stock.textContent = "";
                        calcularTotal();
                        return;
                    }

                    precio.value = "S/ " + producto.precio.toFixed(2);

                    stock.textContent = "Stock disponible: "
                            + producto.stock + " unid.";

                    calcularTotal();
                }

                selector.addEventListener("change", actualizarFila);
                cantidad.addEventListener("input", calcularTotal);

                // AGREGAR CELDAS A LA FILA
                fila.appendChild(celdaProducto);
                fila.appendChild(celdaPrecio);
                fila.appendChild(celdaCantidad);
                fila.appendChild(celdaSubtotal);
                fila.appendChild(celdaAccion);

                contenedor.appendChild(fila);

                actualizarFila();
            }


// =====================================================
// CALCULAR TOTAL DE LA VENTA
// =====================================================

            function calcularTotal() {

                let total = 0;

                const filas = document.querySelectorAll(
                        "#filasProductos .venta-fila"
                        );

                filas.forEach(fila => {

                    const id = Number(fila.querySelector("select").value);

                    const cantidad = Number(
                            fila.querySelector("input[name='cantidad']").value
                            );

                    const producto = productos.find(p => p.id === id);

                    let subtotal = 0;

                    if (producto && cantidad > 0) {
                        subtotal = producto.precio * cantidad;
                    }

                    fila.querySelector(".venta-subtotal").textContent =
                            "S/ " + subtotal.toFixed(2);

                    total += subtotal;
                });

                document.getElementById("totalVenta").textContent =
                        total.toFixed(2);
            }


// =====================================================
// BOTÓN AGREGAR PRODUCTO
// =====================================================

            document.getElementById("btnAgregarProducto")
                    .addEventListener("click", agregarProducto);


// =====================================================
// CREAR PRIMERA FILA AL ABRIR EL MODAL
// =====================================================

            document.getElementById("modalVenta")
                    .addEventListener("show.bs.modal", function () {

                        const contenedor = document.getElementById("filasProductos");

                        if (contenedor.children.length === 0) {
                            agregarProducto();
                        }
                    });

// Validar venta antes de enviar.
            document.getElementById("formVenta")
                    .addEventListener("submit", function (e) {

                        const filas = document.querySelectorAll(
                                "#filasProductos .venta-fila"
                                );
                        if (filas.length === 0) {
                            e.preventDefault();
                            alert("Debes agregar al menos un producto.");
                            return;
                        }

                        const seleccionados = new Set();
                        for (const fila of filas) {

                            const id = Number(fila.querySelector("select").value);
                            const cantidad = Number(
                                    fila.querySelector("input[name='cantidad']").value
                                    );
                            const producto = productos.find(p => p.id === id);
                            if (!producto || !Number.isInteger(cantidad)
                                    || cantidad <= 0 || cantidad > producto.stock) {

                                e.preventDefault();
                                alert("Verifica las cantidades y el stock disponible.");
                                return;
                            }

                            if (seleccionados.has(id)) {
                                e.preventDefault();
                                alert("No agregues el mismo producto dos veces.");
                                return;
                            }

                            seleccionados.add(id);
                        }

                        const boton = document.getElementById("btnRegistrar");
                        boton.disabled = true;
                        boton.innerHTML =
                                '<span class="spinner-border spinner-border-sm me-1"></span> Registrando...';
                    });
            // Pasar el ID de venta al modal de anulación.
            const modalAnular = document.getElementById("modalAnular");
            modalAnular.addEventListener("show.bs.modal", function (event) {

                const boton = event.relatedTarget;
                const id = boton.getAttribute("data-id");
                document.getElementById("idVentaAnular").value = id;
                document.getElementById("observacionAnulacion").value = "";
            });
            // Evitar doble envío de anulación.
            document.getElementById("formAnular")
                    .addEventListener("submit", function () {

                        const boton = document.getElementById("btnConfirmarAnulacion");
                        boton.disabled = true;
                        boton.innerHTML =
                                '<span class="spinner-border spinner-border-sm me-1"></span> Procesando...';
                    });
            // Abrir automáticamente el modal de detalle cuando existe idVenta.
            <% if (ventaSeleccionada != null) { %>

            document.addEventListener("DOMContentLoaded", function () {

                const elemento = document.getElementById("modalDetalle");
                const modal = new bootstrap.Modal(elemento);
                modal.show();
            });
            <% }%>

            // Selector del tipo de búsqueda.
            const tipoBusqueda = document.getElementById("tipoBusqueda");
            const inputBusqueda = document.getElementById("busqueda");
            const placeholdersBusqueda = {
                numero: "Ingresar número de venta...",
                cliente: "Buscar por nombre o razón social...",
                documento: "Ingresar DNI o RUC..."
            };
            function actualizarBusqueda() {
                inputBusqueda.placeholder =
                        placeholdersBusqueda[tipoBusqueda.value] || "Buscar...";
            }

            tipoBusqueda.addEventListener("change", function () {
                actualizarBusqueda();
                inputBusqueda.focus();
            });
            actualizarBusqueda();

            // Manejo del rango de fechas.
            const rango = document.getElementById("rango");
            const bloqueFechas = document.getElementById("bloqueFechasPersonalizadas");
            const desdeInput = document.getElementById("desde");
            const hastaInput = document.getElementById("hasta");
            function actualizarRango() {
                const personalizado = rango.value === "personalizado";
                bloqueFechas.classList.toggle("d-none", !personalizado);
                desdeInput.disabled = !personalizado;
                hastaInput.disabled = !personalizado;
            }

            rango.addEventListener("change", actualizarRango);
            actualizarRango();

            (function () {
                const tipo = document.getElementById("tipoComprobante");
                const documento = document.getElementById("documentoCliente");
                const etiqueta = document.getElementById("labelDocumentoCliente");

                if (!tipo || !documento || !etiqueta)
                    return;

                function actualizarDocumento() {
                    const factura = tipo.value === "FACTURA";

                    const nombre = factura ? "RUC" : "DNI";
                    const longitud = factura ? 11 : 8;

                    etiqueta.innerHTML = nombre + ' <span class="text-danger">*</span>';

                    documento.maxLength = longitud;
                    documento.pattern = "[0-9]{" + longitud + "}";
                    documento.placeholder = nombre + " de " + longitud + " dígitos";
                    documento.title = nombre + " debe tener " + longitud + " dígitos.";

                    // Solo permite números.
                    documento.value = documento.value.replace(/[^0-9]/g, "").slice(0, longitud);
                }

                tipo.addEventListener("change", actualizarDocumento);

                actualizarDocumento();
            })();


        </script>

        <jsp:include page="/WEB-INF/vistas/comunes/pie-interno.jsp"/>

    </body>
</html>
