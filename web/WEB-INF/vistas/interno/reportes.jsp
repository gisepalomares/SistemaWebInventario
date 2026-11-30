
<%--
    Documento: reportes.jsp
    Módulo: Reportes - Inventario y Compras
    Descripción:
    Presenta los reportes de inventario y compras de Electro Speed.
    Permite consultar indicadores, aplicar filtros y revisar historiales.
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>

<%-- Configuración regional y ruta del proyecto. --%>
<fmt:setLocale value="es_PE"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!DOCTYPE html>
<html lang="es">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>Reportes | ElectroSpeed</title>

        <%-- Recursos compartidos del sistema. --%>
        <jsp:include page="/WEB-INF/vistas/comunes/recursos.jsp"/>

        <link href="${ctx}/css/acceso.css" rel="stylesheet">
    </head>

    <body>

        <%-- Menú lateral y barra superior. --%>
        <jsp:include page="/WEB-INF/vistas/comunes/navbar-interno.jsp">
            <jsp:param name="activa" value="reportes"/>
        </jsp:include>

        <main>

            <%-- Encabezado principal. --%>
            <div class="encabezado-pagina">
                <div class="container-fluid px-4">
                    <div>
                        <h1>Reportes</h1>
                        <p>Consulta y análisis de inventario, compras, ventas y ganancias.</p>
                    </div>
                </div>
            </div>

            <div class="container-fluid px-4 pb-5">

                <%-- Mensaje general de error. --%>
                <c:if test="${not empty errorReporte}">
                    <div class="alert alert-danger alert-dismissible fade show mt-4"
                         role="alert">

                        <i class="bi bi-exclamation-triangle-fill me-2"></i>
                        <c:out value="${errorReporte}"/>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="alert"
                                aria-label="Cerrar">
                        </button>
                    </div>
                </c:if>

                <%-- Pestañas para cambiar entre los reportes. --%>
                <%-- Pestañas para cambiar entre los cuatro reportes. --%>
                <div class="panel-es p-2 mt-4 mb-4">
                    <ul class="nav nav-pills gap-2 flex-wrap">

                        <li class="nav-item">
                            <a class="nav-link ${tipoReporte == 'inventario' ? 'active' : ''}"
                               href="${ctx}/interno/reportes">
                                <i class="bi bi-box-seam me-1"></i>
                                Inventario
                            </a>
                        </li>

                        <li class="nav-item">
                            <a class="nav-link ${tipoReporte == 'compras' ? 'active' : ''}"
                               href="${ctx}/interno/reportes?tipo=compras">
                                <i class="bi bi-cart-check me-1"></i>
                                Compras
                            </a>
                        </li>

                        <li class="nav-item">
                            <a class="nav-link ${tipoReporte == 'ventas' ? 'active' : ''}"
                               href="${ctx}/interno/reportes?tipo=ventas">
                                <i class="bi bi-receipt me-1"></i>
                                Ventas
                            </a>
                        </li>

                        <li class="nav-item">
                            <a class="nav-link ${tipoReporte == 'ganancias' ? 'active' : ''}"
                               href="${ctx}/interno/reportes?tipo=ganancias">
                                <i class="bi bi-graph-up-arrow me-1"></i>
                                Ganancias
                            </a>
                        </li>

                    </ul>
                </div>

                <%-- =====================================================
                     REPORTE DE INVENTARIO
                     Se conserva la funcionalidad existente.
                     ===================================================== --%>

                <c:if test="${tipoReporte == 'inventario'}">

                    <%-- Indicadores generales del inventario. --%>
                    <div class="row g-3 mb-4">

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Total de productos</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumen.totalProductos}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-box-seam fs-2 text-primary"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Unidades en stock</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumen.unidadesStock}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-boxes fs-2 text-success"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Productos con stock bajo</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumen.productosStockBajo}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-exclamation-triangle fs-2 text-warning"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Valor del inventario</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${resumen.valorInventario}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-currency-dollar fs-2 text-info"></i>
                                </div>
                            </div>
                        </div>

                    </div>

                    <%-- Panel del inventario. --%>
                    <div class="panel-es p-3 p-md-4">

                        <div class="mb-3">
                            <h2 class="h5 mb-1">Inventario actual</h2>
                            <p class="text-muted mb-0">
                                Consulta las existencias, costos y valores de los productos.
                            </p>
                        </div>

                        <%-- Filtros del inventario. --%>
                        <form action="${ctx}/interno/reportes"
                              method="GET"
                              class="barra-filtros mb-4">

                            <div class="row g-3 align-items-end">

                                <div class="col-12 col-md-5">
                                    <label for="busqueda" class="form-label">
                                        Buscar producto
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="busqueda"
                                           name="busqueda"
                                           value="${busquedaFiltro}"
                                           placeholder="Ingrese código o nombre">
                                </div>

                                <div class="col-12 col-md-4">
                                    <label for="disponibilidad" class="form-label">
                                        Disponibilidad
                                    </label>

                                    <select class="form-select"
                                            id="disponibilidad"
                                            name="disponibilidad">

                                        <option value="TODOS"
                                                ${disponibilidadFiltro == 'TODOS' ? 'selected' : ''}>
                                            Todos los productos
                                        </option>

                                        <option value="DISPONIBLE"
                                                ${disponibilidadFiltro == 'DISPONIBLE' ? 'selected' : ''}>
                                            Con stock disponible
                                        </option>

                                        <option value="BAJO_STOCK"
                                                ${disponibilidadFiltro == 'BAJO_STOCK' ? 'selected' : ''}>
                                            Stock bajo o mínimo
                                        </option>

                                    </select>
                                </div>

                                <div class="col-12 col-md-3">
                                    <div class="d-flex gap-2">

                                        <button type="submit"
                                                class="btn btn-es flex-grow-1">
                                            <i class="bi bi-search me-1"></i>
                                            Buscar
                                        </button>

                                        <a href="${ctx}/interno/reportes"
                                           class="btn btn-es-outline"
                                           title="Limpiar filtros">
                                            <i class="bi bi-arrow-counterclockwise"></i>
                                        </a>

                                    </div>
                                </div>

                            </div>
                        </form>

                        <%-- Tabla del inventario. --%>
                        <div class="table-responsive">
                            <table class="table tabla-es align-middle">

                                <thead>
                                    <tr>
                                        <th>Código SKU</th>
                                        <th>Producto</th>
                                        <th>Categoría</th>
                                        <th class="text-end">Stock actual</th>
                                        <th class="text-end">Reservado</th>
                                        <th class="text-end">Disponible</th>
                                        <th class="text-end">Stock mínimo</th>
                                        <th class="text-end">Costo promedio</th>
                                        <th class="text-end">Precio venta</th>
                                        <th class="text-end">Valor inventario</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:forEach var="producto" items="${inventario}">
                                        <tr>

                                            <td>
                                                <strong>
                                                    <c:out value="${producto.codigoSku}"/>
                                                </strong>
                                            </td>

                                            <td>
                                                <c:out value="${producto.nombre}"/>
                                            </td>

                                            <td>
                                                <c:out value="${producto.categoria}"/>
                                            </td>

                                            <td class="text-end">
                                                <c:out value="${producto.stockActual}"/>
                                            </td>

                                            <td class="text-end">
                                                <c:out value="${producto.stockReservado}"/>
                                            </td>

                                            <td class="text-end">
                                                <c:choose>
                                                    <c:when test="${producto.stockDisponible <= producto.stockMinimo}">
                                                        <span class="badge bg-warning text-dark">
                                                            <c:out value="${producto.stockDisponible}"/>
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge bg-success">
                                                            <c:out value="${producto.stockDisponible}"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td class="text-end">
                                                <c:out value="${producto.stockMinimo}"/>
                                            </td>

                                            <td class="text-end">
                                                <fmt:formatNumber
                                                    value="${producto.costoPromedio}"
                                                    type="number"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2"/>
                                            </td>

                                            <td class="text-end">
                                                <fmt:formatNumber
                                                    value="${producto.precioVenta}"
                                                    type="number"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2"/>
                                            </td>

                                            <td class="text-end">
                                                <strong>
                                                    <fmt:formatNumber
                                                        value="${producto.valorInventario}"
                                                        type="number"
                                                        minFractionDigits="2"
                                                        maxFractionDigits="2"/>
                                                </strong>
                                            </td>

                                        </tr>
                                    </c:forEach>

                                    <%-- Mensaje cuando no existen resultados. --%>
                                    <c:if test="${empty inventario}">
                                        <tr>
                                            <td colspan="10" class="text-center py-4">
                                                <i class="bi bi-inbox fs-2 text-muted d-block mb-2"></i>
                                                <span class="text-muted">
                                                    No se encontraron productos para los filtros seleccionados.
                                                </span>
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>

                        <div class="mt-3">
                            <small class="text-muted">
                                <i class="bi bi-info-circle me-1"></i>
                                El valor del inventario se calcula multiplicando el stock actual
                                por el costo promedio de cada producto.
                            </small>
                        </div>

                    </div>

                </c:if>

                <%-- =====================================================
                     REPORTE DE COMPRAS
                     ===================================================== --%>

                <c:if test="${tipoReporte == 'compras'}">

                    <%-- Indicadores generales de compras. --%>
                    <div class="row g-3 mb-4">

                        <div class="col-12 col-sm-6 col-xl-4">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Compras registradas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${comprasRegistradas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-cart-check fs-2 text-success"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-4">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Compras anuladas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${comprasAnuladas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-cart-x fs-2 text-danger"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-4">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Total de compras registradas</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${totalCompras}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-currency-dollar fs-2 text-info"></i>
                                </div>
                            </div>
                        </div>

                    </div>

                    <%-- Panel del historial de compras. --%>
                    <div class="panel-es p-3 p-md-4">

                        <div class="mb-3">
                            <h2 class="h5 mb-1">Historial de compras</h2>
                            <p class="text-muted mb-0">
                                Consulta las compras registradas y anuladas.
                            </p>
                        </div>

                        <%-- Aviso de error en el filtro de fechas. --%>
                        <c:if test="${not empty errorFiltro}">
                            <div class="alert alert-warning" role="alert">
                                <i class="bi bi-exclamation-circle me-2"></i>
                                <c:out value="${errorFiltro}"/>
                            </div>
                        </c:if>

                        <%-- Formulario de filtros del historial. --%>
                        <form action="${ctx}/interno/reportes"
                              method="GET"
                              class="barra-filtros mb-4">

                            <input type="hidden" name="tipo" value="compras">
                            <input type="hidden" name="pagina" value="1">

                            <div class="row g-3 align-items-end">

                                <%-- Atajos de fechas. --%>
                                <div class="col-12 col-md-4">
                                    <label for="rango" class="form-label">
                                        Periodo
                                    </label>

                                    <select class="form-select" id="rango" name="rango">

                                        <option value=""
                                                ${filtro.rango == '' ? 'selected' : ''}>
                                            Todas las fechas
                                        </option>

                                        <option value="hoy"
                                                ${filtro.rango == 'hoy' ? 'selected' : ''}>
                                            Hoy
                                        </option>

                                        <option value="7dias"
                                                ${filtro.rango == '7dias' ? 'selected' : ''}>
                                            Últimos 7 días
                                        </option>

                                        <option value="mes"
                                                ${filtro.rango == 'mes' ? 'selected' : ''}>
                                            Este mes
                                        </option>

                                        <option value="personalizado"
                                                ${filtro.rango == 'personalizado' ? 'selected' : ''}>
                                            Personalizado
                                        </option>

                                    </select>
                                </div>

                                <%-- Campos de fechas: solo aparecen en modo personalizado. --%>
                                <div class="col-12 col-md-4"
                                     id="contenedorDesde"
                                     style="display: none;">

                                    <label for="desde" class="form-label">
                                        Desde
                                    </label>

                                    <input type="date"
                                           class="form-control"
                                           id="desde"
                                           name="desde"
                                           value="${filtro.desdeTexto}">
                                </div>

                                <div class="col-12 col-md-4"
                                     id="contenedorHasta"
                                     style="display: none;">

                                    <label for="hasta" class="form-label">
                                        Hasta
                                    </label>

                                    <input type="date"
                                           class="form-control"
                                           id="hasta"
                                           name="hasta"
                                           value="${filtro.hastaTexto}">
                                </div>

                                <%-- Nombre del proveedor. --%>
                                <div class="col-12 col-md-4">
                                    <label for="proveedor" class="form-label">
                                        Proveedor
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="proveedor"
                                           name="proveedor"
                                           value="${proveedorFiltro}"
                                           placeholder="Nombre o razón social">
                                </div>

                                <%-- RUC del proveedor. --%>
                                <div class="col-12 col-md-4">
                                    <label for="ruc" class="form-label">
                                        RUC
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="ruc"
                                           name="ruc"
                                           value="${rucFiltro}"
                                           placeholder="Ingrese el RUC">
                                </div>

                                <%-- Nombre del producto comprado. --%>
                                <div class="col-12 col-md-4">
                                    <label for="producto" class="form-label">
                                        Producto
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="producto"
                                           name="producto"
                                           value="${productoFiltro}"
                                           placeholder="Nombre del producto">
                                </div>

                                <%-- Botones de búsqueda y limpieza. --%>
                                <div class="col-12">
                                    <div class="d-flex flex-wrap gap-2">

                                        <button type="submit"
                                                class="btn btn-es">
                                            <i class="bi bi-search me-1"></i>
                                            Aplicar filtros
                                        </button>

                                        <a href="${ctx}/interno/reportes?tipo=compras"
                                           class="btn btn-es-outline"
                                           title="Limpiar filtros">
                                            <i class="bi bi-arrow-counterclockwise me-1"></i>
                                            Limpiar
                                        </a>

                                    </div>
                                </div>

                            </div>
                        </form>

                        <%-- Periodo aplicado. --%>
                        <c:if test="${not empty filtro}">
                            <div class="mb-3">
                                <small class="text-muted">
                                    <i class="bi bi-calendar3 me-1"></i>
                                    Periodo consultado:
                                    <strong>
                                        <c:out value="${filtro.etiqueta}"/>
                                    </strong>
                                </small>
                            </div>
                        </c:if>

                        <%-- Tabla del historial de compras. --%>
                        <div class="table-responsive">
                            <table class="table tabla-es align-middle">

                                <thead>
                                    <tr>
                                        <th>Fecha</th>
                                        <th>Proveedor</th>
                                        <th>RUC</th>
                                        <th class="text-end">Total</th>
                                        <th class="text-center">Estado</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:forEach var="compra" items="${compras}">
                                        <tr>

                                            <td>
                                                <fmt:formatDate
                                                    value="${compra.fecha}"
                                                    pattern="dd/MM/yyyy HH:mm"/>
                                            </td>

                                            <td>
                                                <strong>
                                                    <c:out value="${compra.proveedor}"/>
                                                </strong>
                                            </td>

                                            <td>
                                                <c:out value="${compra.rucProveedor}"/>
                                            </td>

                                            <td class="text-end">
                                                <strong>
                                                    <fmt:formatNumber
                                                        value="${compra.total}"
                                                        type="number"
                                                        minFractionDigits="2"
                                                        maxFractionDigits="2"/>
                                                </strong>
                                            </td>

                                            <td class="text-center">
                                                <c:choose>

                                                    <c:when test="${compra.estado == 'REGISTRADA'}">
                                                        <span class="badge bg-success">
                                                            <i class="bi bi-check-circle me-1"></i>
                                                            Registrada
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge bg-danger">
                                                            <i class="bi bi-x-circle me-1"></i>
                                                            Anulada
                                                        </span>
                                                    </c:otherwise>

                                                </c:choose>
                                            </td>

                                        </tr>
                                    </c:forEach>

                                    <%-- Mensaje cuando no hay compras. --%>
                                    <c:if test="${empty compras}">
                                        <tr>
                                            <td colspan="5" class="text-center py-4">
                                                <i class="bi bi-inbox fs-2 text-muted d-block mb-2"></i>
                                                <span class="text-muted">
                                                    No se encontraron compras para los filtros seleccionados.
                                                </span>
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>

                        <%-- =================================================
                             PAGINACIÓN INFERIOR
                             Selector de tamaño y navegación del historial.
                             ================================================= --%>

                        <div class="d-flex flex-column flex-lg-row
                             justify-content-between align-items-center
                             gap-3 mt-4 pt-3 border-top">

                            <%-- Cantidad de registros mostrados. --%>
                            <div class="text-center text-lg-start">
                                <small class="text-muted">

                                    Mostrando

                                    <strong>
                                        <c:choose>
                                            <c:when test="${totalRegistros > 0}">
                                                <c:out value="${pag.desde}"/>
                                            </c:when>
                                            <c:otherwise>0</c:otherwise>
                                        </c:choose>
                                    </strong>

                                    a

                                    <strong>
                                        <c:out value="${pag.hasta}" default="0"/>
                                    </strong>

                                    de

                                    <strong>
                                        <c:out value="${totalRegistros}" default="0"/>
                                    </strong>

                                    registros

                                </small>
                            </div>

                            <%-- Selector de registros por página.
                                 Al cambiarlo, conserva los filtros y vuelve a página 1. --%>
                            <form action="${ctx}/interno/reportes"
                                  method="GET"
                                  class="d-flex align-items-center gap-2 m-0">

                                <input type="hidden" name="tipo" value="compras">
                                <input type="hidden" name="rango" value="${filtro.rango}">
                                <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                <input type="hidden" name="proveedor" value="${proveedorFiltro}">
                                <input type="hidden" name="ruc" value="${rucFiltro}">
                                <input type="hidden" name="producto" value="${productoFiltro}">
                                <input type="hidden" name="pagina" value="1">

                                <label for="tam" class="small text-muted text-nowrap mb-0">
                                    Mostrar
                                </label>

                                <select class="form-select form-select-sm"
                                        id="tam"
                                        name="tam"
                                        style="width: 85px;"
                                        onchange="this.form.submit();">

                                    <option value="10"
                                            ${pag.tam == 10 ? 'selected' : ''}>
                                        10
                                    </option>

                                    <option value="25"
                                            ${pag.tam == 25 ? 'selected' : ''}>
                                        25
                                    </option>

                                    <option value="50"
                                            ${pag.tam == 50 ? 'selected' : ''}>
                                        50
                                    </option>

                                </select>

                                <span class="small text-muted text-nowrap">
                                    registros por página
                                </span>

                            </form>

                            <%-- Navegación entre páginas. --%>
                            <div class="d-flex align-items-center gap-2">

                                <%-- Botón anterior. --%>
                                <c:choose>
                                    <c:when test="${pag.pagina > 1}">

                                        <form action="${ctx}/interno/reportes"
                                              method="GET"
                                              class="m-0">

                                            <input type="hidden" name="tipo" value="compras">
                                            <input type="hidden" name="rango" value="${filtro.rango}">
                                            <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                            <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                            <input type="hidden" name="proveedor" value="${proveedorFiltro}">
                                            <input type="hidden" name="ruc" value="${rucFiltro}">
                                            <input type="hidden" name="producto" value="${productoFiltro}">
                                            <input type="hidden" name="tam" value="${pag.tam}">
                                            <input type="hidden" name="pagina" value="${pag.pagina - 1}">

                                            <button type="submit"
                                                    class="btn btn-es-outline btn-sm">
                                                <i class="bi bi-chevron-left"></i>
                                                Anterior
                                            </button>

                                        </form>

                                    </c:when>

                                    <c:otherwise>
                                        <button type="button"
                                                class="btn btn-es-outline btn-sm"
                                                disabled>
                                            <i class="bi bi-chevron-left"></i>
                                            Anterior
                                        </button>
                                    </c:otherwise>
                                </c:choose>

                                <%-- Número de página actual. --%>
                                <span class="small text-muted text-nowrap">
                                    Página
                                    <strong>
                                        <c:out value="${pag.pagina}" default="1"/>
                                    </strong>
                                    de
                                    <strong>
                                        <c:out value="${pag.totalPaginas}" default="0"/>
                                    </strong>
                                </span>

                                <%-- Botón siguiente. --%>
                                <c:choose>
                                    <c:when test="${pag.pagina < pag.totalPaginas}">

                                        <form action="${ctx}/interno/reportes"
                                              method="GET"
                                              class="m-0">

                                            <input type="hidden" name="tipo" value="compras">
                                            <input type="hidden" name="rango" value="${filtro.rango}">
                                            <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                            <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                            <input type="hidden" name="proveedor" value="${proveedorFiltro}">
                                            <input type="hidden" name="ruc" value="${rucFiltro}">
                                            <input type="hidden" name="producto" value="${productoFiltro}">
                                            <input type="hidden" name="tam" value="${pag.tam}">
                                            <input type="hidden" name="pagina" value="${pag.pagina + 1}">

                                            <button type="submit"
                                                    class="btn btn-es-outline btn-sm">
                                                Siguiente
                                                <i class="bi bi-chevron-right"></i>
                                            </button>

                                        </form>

                                    </c:when>

                                    <c:otherwise>
                                        <button type="button"
                                                class="btn btn-es-outline btn-sm"
                                                disabled>
                                            Siguiente
                                            <i class="bi bi-chevron-right"></i>
                                        </button>
                                    </c:otherwise>
                                </c:choose>

                            </div>

                        </div>

                        <%-- Nota sobre el cálculo del importe. --%>
                        <div class="mt-3">
                            <small class="text-muted">
                                <i class="bi bi-info-circle me-1"></i>
                                El importe total considera únicamente las compras registradas.
                                Las compras anuladas se muestran en el historial, pero no se
                                incluyen en dicho importe.
                            </small>
                        </div>

                    </div>

                </c:if>
                <%-- =====================================================
                     REPORTE DE VENTAS
                     Incluye indicadores, productos más vendidos
                     e historial de ventas con paginación.
                     ===================================================== --%>

                <c:if test="${tipoReporte == 'ventas'}">

                    <%-- Indicadores generales de ventas. --%>
                    <div class="row g-3 mb-4">

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Ventas registradas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumenVentas.ventasRegistradas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-receipt fs-2 text-success"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Ventas anuladas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumenVentas.ventasAnuladas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-receipt-cutoff fs-2 text-danger"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Unidades vendidas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumenVentas.unidadesVendidas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-boxes fs-2 text-primary"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Ingresos por ventas</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${resumenVentas.ingresos}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-currency-dollar fs-2 text-info"></i>
                                </div>
                            </div>
                        </div>

                    </div>

                    <%-- Productos más vendidos. --%>
                    <div class="panel-es p-3 p-md-4 mb-4">

                        <div class="mb-3">
                            <h2 class="h5 mb-1">Productos más vendidos</h2>
                            <p class="text-muted mb-0">
                                Los 10 productos con mayor cantidad de unidades vendidas
                                durante el periodo seleccionado.
                            </p>
                        </div>

                        <div class="table-responsive">
                            <table class="table tabla-es align-middle">

                                <thead>
                                    <tr>
                                        <th>Código SKU</th>
                                        <th>Producto</th>
                                        <th class="text-end">Unidades</th>
                                        <th class="text-end">Ingresos</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:forEach var="producto" items="${productosMasVendidos}">
                                        <tr>
                                            <td>
                                                <strong>
                                                    <c:out value="${producto.codigoSku}"/>
                                                </strong>
                                            </td>

                                            <td>
                                                <c:out value="${producto.nombreProducto}"/>
                                            </td>

                                            <td class="text-end">
                                                <span class="badge bg-primary">
                                                    <c:out value="${producto.cantidadVendida}"/>
                                                </span>
                                            </td>

                                            <td class="text-end">
                                                <fmt:formatNumber
                                                    value="${producto.ingresos}"
                                                    type="number"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2"/>
                                            </td>
                                        </tr>
                                    </c:forEach>

                                    <c:if test="${empty productosMasVendidos}">
                                        <tr>
                                            <td colspan="4" class="text-center py-4">
                                                <i class="bi bi-inbox fs-2 text-muted d-block mb-2"></i>
                                                <span class="text-muted">
                                                    No hay productos vendidos en el periodo seleccionado.
                                                </span>
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>

                    </div>

                    <%-- Historial de ventas. --%>
                    <div class="panel-es p-3 p-md-4">

                        <div class="mb-3">
                            <h2 class="h5 mb-1">Historial de ventas</h2>
                            <p class="text-muted mb-0">
                                Consulta las ventas registradas y anuladas.
                            </p>
                        </div>

                        <%-- Mensajes de validación. --%>
                        <c:if test="${not empty errorFiltro}">
                            <div class="alert alert-warning" role="alert">
                                <i class="bi bi-exclamation-circle me-2"></i>
                                <c:out value="${errorFiltro}"/>
                            </div>
                        </c:if>

                        <%-- Filtro por periodo. --%>
                        <form action="${ctx}/interno/reportes"
                              method="GET"
                              class="barra-filtros mb-4">

                            <input type="hidden" name="tipo" value="ventas">
                            <input type="hidden" name="pagina" value="1">

                            <div class="row g-3 align-items-end">

                                <div class="col-12 col-md-4">
                                    <label for="rango" class="form-label">Periodo</label>

                                    <select class="form-select" id="rango" name="rango">

                                        <option value=""
                                                ${filtro.rango == '' ? 'selected' : ''}>
                                            Todas las fechas
                                        </option>

                                        <option value="hoy"
                                                ${filtro.rango == 'hoy' ? 'selected' : ''}>
                                            Hoy
                                        </option>

                                        <option value="7dias"
                                                ${filtro.rango == '7dias' ? 'selected' : ''}>
                                            Últimos 7 días
                                        </option>

                                        <option value="mes"
                                                ${filtro.rango == 'mes' ? 'selected' : ''}>
                                            Este mes
                                        </option>

                                        <option value="personalizado"
                                                ${filtro.rango == 'personalizado' ? 'selected' : ''}>
                                            Personalizado
                                        </option>

                                    </select>
                                </div>

                                <div class="col-12 col-md-4"
                                     id="contenedorDesde"
                                     style="display: none;">

                                    <label for="desde" class="form-label">Desde</label>

                                    <input type="date"
                                           class="form-control"
                                           id="desde"
                                           name="desde"
                                           value="${filtro.desdeTexto}">
                                </div>

                                <div class="col-12 col-md-4"
                                     id="contenedorHasta"
                                     style="display: none;">

                                    <label for="hasta" class="form-label">Hasta</label>

                                    <input type="date"
                                           class="form-control"
                                           id="hasta"
                                           name="hasta"
                                           value="${filtro.hastaTexto}">
                                </div>

                                <div class="col-12">
                                    <div class="d-flex flex-wrap gap-2">

                                        <button type="submit" class="btn btn-es">
                                            <i class="bi bi-search me-1"></i>
                                            Aplicar filtros
                                        </button>

                                        <a href="${ctx}/interno/reportes?tipo=ventas"
                                           class="btn btn-es-outline">
                                            <i class="bi bi-arrow-counterclockwise me-1"></i>
                                            Limpiar
                                        </a>

                                    </div>
                                </div>

                            </div>
                        </form>

                        <div class="mb-3">
                            <small class="text-muted">
                                <i class="bi bi-calendar3 me-1"></i>
                                Periodo consultado:
                                <strong>
                                    <c:out value="${filtro.etiqueta}"/>
                                </strong>
                            </small>
                        </div>

                        <%-- Tabla de ventas. --%>
                        <div class="table-responsive">
                            <table class="table tabla-es align-middle">

                                <thead>
                                    <tr>
                                        <th>N.º</th>
                                        <th>Fecha</th>
                                        <th>Cliente</th>
                                        <th>Comprobante</th>
                                        <th>Vendedor</th>
                                        <th class="text-end">Total</th>
                                        <th class="text-center">Estado</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:forEach var="venta" items="${ventas}">
                                        <tr>

                                            <td>
                                                <strong>
                                                    #<c:out value="${venta.idVenta}"/>
                                                </strong>
                                            </td>

                                            <td>
                                                <fmt:formatDate
                                                    value="${venta.fecha}"
                                                    pattern="dd/MM/yyyy HH:mm"/>
                                            </td>

                                            <td>
                                                <strong>
                                                    <c:out value="${venta.nombreCliente}"
                                                           default="Cliente general"/>
                                                </strong>
                                                <small class="text-muted d-block">
                                                    <c:out value="${venta.documentoCliente}"/>
                                                </small>
                                            </td>

                                            <td>
                                                <span class="badge bg-light text-dark border">
                                                    <c:out value="${venta.tipoComprobante}"/>
                                                </span>
                                            </td>

                                            <td>
                                                <c:out value="${venta.nombreVendedor}"
                                                       default="No disponible"/>
                                            </td>

                                            <td class="text-end">
                                                <strong>
                                                    <fmt:formatNumber
                                                        value="${venta.total}"
                                                        type="number"
                                                        minFractionDigits="2"
                                                        maxFractionDigits="2"/>
                                                </strong>
                                            </td>

                                            <td class="text-center">
                                                <c:choose>
                                                    <c:when test="${venta.estado == 'REGISTRADA'}">
                                                        <span class="badge bg-success">
                                                            <i class="bi bi-check-circle me-1"></i>
                                                            Registrada
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge bg-danger">
                                                            <i class="bi bi-x-circle me-1"></i>
                                                            Anulada
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                        </tr>
                                    </c:forEach>

                                    <c:if test="${empty ventas}">
                                        <tr>
                                            <td colspan="7" class="text-center py-4">
                                                <i class="bi bi-inbox fs-2 text-muted d-block mb-2"></i>
                                                <span class="text-muted">
                                                    No se encontraron ventas para el periodo seleccionado.
                                                </span>
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>

                        <%-- Paginación inferior del historial de ventas. --%>
                        <div class="d-flex flex-column flex-lg-row
                             justify-content-between align-items-center
                             gap-3 mt-4 pt-3 border-top">

                            <div class="text-center text-lg-start">
                                <small class="text-muted">
                                    Mostrando
                                    <strong>
                                        <c:choose>
                                            <c:when test="${totalRegistros > 0}">
                                                <c:out value="${pag.desde}"/>
                                            </c:when>
                                            <c:otherwise>0</c:otherwise>
                                        </c:choose>
                                    </strong>
                                    a
                                    <strong>
                                        <c:out value="${pag.hasta}" default="0"/>
                                    </strong>
                                    de
                                    <strong>
                                        <c:out value="${totalRegistros}" default="0"/>
                                    </strong>
                                    registros
                                </small>
                            </div>

                            <%-- Selector de registros por página. --%>
                            <form action="${ctx}/interno/reportes"
                                  method="GET"
                                  class="d-flex align-items-center gap-2 m-0">

                                <input type="hidden" name="tipo" value="ventas">
                                <input type="hidden" name="rango" value="${filtro.rango}">
                                <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                <input type="hidden" name="pagina" value="1">

                                <label for="tamVentas"
                                       class="small text-muted text-nowrap mb-0">
                                    Mostrar
                                </label>

                                <select class="form-select form-select-sm"
                                        id="tamVentas"
                                        name="tam"
                                        style="width: 85px;"
                                        onchange="this.form.submit();">

                                    <option value="10" ${pag.tam == 10 ? 'selected' : ''}>10</option>
                                    <option value="25" ${pag.tam == 25 ? 'selected' : ''}>25</option>
                                    <option value="50" ${pag.tam == 50 ? 'selected' : ''}>50</option>

                                </select>

                                <span class="small text-muted text-nowrap">
                                    registros por página
                                </span>
                            </form>

                            <%-- Navegación entre páginas. --%>
                            <div class="d-flex align-items-center gap-2">

                                <c:choose>
                                    <c:when test="${pag.pagina > 1}">
                                        <form action="${ctx}/interno/reportes" method="GET" class="m-0">
                                            <input type="hidden" name="tipo" value="ventas">
                                            <input type="hidden" name="rango" value="${filtro.rango}">
                                            <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                            <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                            <input type="hidden" name="tam" value="${pag.tam}">
                                            <input type="hidden" name="pagina" value="${pag.pagina - 1}">

                                            <button type="submit" class="btn btn-es-outline btn-sm">
                                                <i class="bi bi-chevron-left"></i>
                                                Anterior
                                            </button>
                                        </form>
                                    </c:when>

                                    <c:otherwise>
                                        <button type="button"
                                                class="btn btn-es-outline btn-sm"
                                                disabled>
                                            <i class="bi bi-chevron-left"></i>
                                            Anterior
                                        </button>
                                    </c:otherwise>
                                </c:choose>

                                <span class="small text-muted text-nowrap">
                                    Página <strong><c:out value="${pag.pagina}" default="1"/></strong>
                                    de <strong><c:out value="${pag.totalPaginas}" default="0"/></strong>
                                </span>

                                <c:choose>
                                    <c:when test="${pag.pagina < pag.totalPaginas}">
                                        <form action="${ctx}/interno/reportes" method="GET" class="m-0">
                                            <input type="hidden" name="tipo" value="ventas">
                                            <input type="hidden" name="rango" value="${filtro.rango}">
                                            <input type="hidden" name="desde" value="${filtro.desdeTexto}">
                                            <input type="hidden" name="hasta" value="${filtro.hastaTexto}">
                                            <input type="hidden" name="tam" value="${pag.tam}">
                                            <input type="hidden" name="pagina" value="${pag.pagina + 1}">

                                            <button type="submit" class="btn btn-es-outline btn-sm">
                                                Siguiente
                                                <i class="bi bi-chevron-right"></i>
                                            </button>
                                        </form>
                                    </c:when>

                                    <c:otherwise>
                                        <button type="button"
                                                class="btn btn-es-outline btn-sm"
                                                disabled>
                                            Siguiente
                                            <i class="bi bi-chevron-right"></i>
                                        </button>
                                    </c:otherwise>
                                </c:choose>

                            </div>
                        </div>

                        <div class="mt-3">
                            <small class="text-muted">
                                <i class="bi bi-info-circle me-1"></i>
                                Los indicadores y productos más vendidos consideran únicamente
                                las ventas registradas. Las ventas anuladas se muestran en el
                                historial, pero no se incluyen en los ingresos ni en las unidades vendidas.
                            </small>
                        </div>

                    </div>

                </c:if>
                <%-- =====================================================
     REPORTE DE GANANCIAS
     Muestra ingresos, costos y ganancia bruta.
     ===================================================== --%>

                <c:if test="${tipoReporte == 'ganancias'}">

                    <%-- Indicadores financieros del periodo. --%>
                    <div class="row g-3 mb-4">

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Ingresos por ventas</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${resumenGanancias.ingresos}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-cash-stack fs-2 text-success"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Costo de ventas</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${resumenGanancias.costoVentas}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-box-seam fs-2 text-warning"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Ganancia bruta</p>
                                        <h3 class="mb-0">
                                            <fmt:formatNumber
                                                value="${resumenGanancias.gananciaBruta}"
                                                type="currency"
                                                currencySymbol="S/ "
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-graph-up-arrow fs-2 text-primary"></i>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-xl-3">
                            <div class="panel-es h-100 p-3">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <p class="text-muted mb-1">Unidades vendidas</p>
                                        <h3 class="mb-0">
                                            <c:out value="${resumenGanancias.unidadesVendidas}" default="0"/>
                                        </h3>
                                    </div>
                                    <i class="bi bi-boxes fs-2 text-info"></i>
                                </div>
                            </div>
                        </div>

                    </div>

                    <%-- Detalle de ganancias por producto. --%>
                    <div class="panel-es p-3 p-md-4">

                        <div class="mb-3">
                            <h2 class="h5 mb-1">Ganancias por producto</h2>
                            <p class="text-muted mb-0">
                                Comparación de ingresos, costos y ganancia bruta
                                de los productos vendidos.
                            </p>
                        </div>

                        <%-- Filtro de periodo. --%>
                        <c:if test="${not empty errorFiltro}">
                            <div class="alert alert-warning" role="alert">
                                <i class="bi bi-exclamation-circle me-2"></i>
                                <c:out value="${errorFiltro}"/>
                            </div>
                        </c:if>

                        <form action="${ctx}/interno/reportes"
                              method="GET"
                              class="barra-filtros mb-4">

                            <input type="hidden" name="tipo" value="ganancias">

                            <div class="row g-3 align-items-end">

                                <div class="col-12 col-md-4">
                                    <label for="rango" class="form-label">Periodo</label>

                                    <select class="form-select" id="rango" name="rango">

                                        <option value=""
                                                ${filtro.rango == '' ? 'selected' : ''}>
                                            Todas las fechas
                                        </option>

                                        <option value="hoy"
                                                ${filtro.rango == 'hoy' ? 'selected' : ''}>
                                            Hoy
                                        </option>

                                        <option value="7dias"
                                                ${filtro.rango == '7dias' ? 'selected' : ''}>
                                            Últimos 7 días
                                        </option>

                                        <option value="mes"
                                                ${filtro.rango == 'mes' ? 'selected' : ''}>
                                            Este mes
                                        </option>

                                        <option value="personalizado"
                                                ${filtro.rango == 'personalizado' ? 'selected' : ''}>
                                            Personalizado
                                        </option>

                                    </select>
                                </div>

                                <div class="col-12 col-md-4"
                                     id="contenedorDesde"
                                     style="display: none;">

                                    <label for="desde" class="form-label">Desde</label>

                                    <input type="date"
                                           class="form-control"
                                           id="desde"
                                           name="desde"
                                           value="${filtro.desdeTexto}">
                                </div>

                                <div class="col-12 col-md-4"
                                     id="contenedorHasta"
                                     style="display: none;">

                                    <label for="hasta" class="form-label">Hasta</label>

                                    <input type="date"
                                           class="form-control"
                                           id="hasta"
                                           name="hasta"
                                           value="${filtro.hastaTexto}">
                                </div>

                                <div class="col-12">
                                    <div class="d-flex flex-wrap gap-2">

                                        <button type="submit" class="btn btn-es">
                                            <i class="bi bi-search me-1"></i>
                                            Aplicar filtros
                                        </button>

                                        <a href="${ctx}/interno/reportes?tipo=ganancias"
                                           class="btn btn-es-outline">
                                            <i class="bi bi-arrow-counterclockwise me-1"></i>
                                            Limpiar
                                        </a>

                                    </div>
                                </div>

                            </div>
                        </form>

                        <div class="mb-3">
                            <small class="text-muted">
                                <i class="bi bi-calendar3 me-1"></i>
                                Periodo consultado:
                                <strong>
                                    <c:out value="${filtro.etiqueta}"/>
                                </strong>
                            </small>
                        </div>

                        <%-- Tabla de ingresos, costos y ganancias. --%>
                        <div class="table-responsive">
                            <table class="table tabla-es align-middle">

                                <thead>
                                    <tr>
                                        <th>Código SKU</th>
                                        <th>Producto</th>
                                        <th class="text-end">Unidades</th>
                                        <th class="text-end">Ingresos (S/)</th>
                                        <th class="text-end">Costo (S/)</th>
                                        <th class="text-end">Ganancia bruta (S/)</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:forEach var="producto" items="${productosGanancia}">
                                        <tr>

                                            <td>
                                                <strong>
                                                    <c:out value="${producto.codigoSku}"/>
                                                </strong>
                                            </td>

                                            <td>
                                                <c:out value="${producto.nombreProducto}"/>
                                            </td>

                                            <td class="text-end">
                                                <c:out value="${producto.cantidadVendida}"/>
                                            </td>

                                            <td class="text-end">
                                                <fmt:formatNumber
                                                    value="${producto.ingresos}"
                                                    type="number"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2"/>
                                            </td>

                                            <td class="text-end">
                                                <fmt:formatNumber
                                                    value="${producto.costo}"
                                                    type="number"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2"/>
                                            </td>

                                            <td class="text-end">
                                                <strong>
                                                    <fmt:formatNumber
                                                        value="${producto.ganancia}"
                                                        type="number"
                                                        minFractionDigits="2"
                                                        maxFractionDigits="2"/>
                                                </strong>
                                            </td>

                                        </tr>
                                    </c:forEach>

                                    <c:if test="${empty productosGanancia}">
                                        <tr>
                                            <td colspan="6" class="text-center py-4">
                                                <i class="bi bi-inbox fs-2 text-muted d-block mb-2"></i>
                                                <span class="text-muted">
                                                    No hay información de ganancias para el periodo seleccionado.
                                                </span>
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>

                        <div class="mt-3">
                            <small class="text-muted">
                                <i class="bi bi-info-circle me-1"></i>
                                La ganancia bruta se calcula restando el costo histórico
                                de los productos vendidos a los ingresos obtenidos.
                                Solo se consideran las ventas registradas; las anuladas
                                no forman parte del cálculo.
                            </small>
                        </div>

                    </div>

                </c:if>
            </div>

        </main>

        <%-- Pie de página compartido. --%>
        <jsp:include page="/WEB-INF/vistas/comunes/pie-interno.jsp"/>

        <%-- Control de visibilidad de las fechas personalizadas. --%>
        <script>
            document.addEventListener("DOMContentLoaded", function () {

                const selectorRango = document.getElementById("rango");
                const contenedorDesde = document.getElementById("contenedorDesde");
                const contenedorHasta = document.getElementById("contenedorHasta");

                const campoDesde = document.getElementById("desde");
                const campoHasta = document.getElementById("hasta");

                // Si el reporte no tiene selector de periodo, no hay filtros que controlar.
                if (!selectorRango || !contenedorDesde || !contenedorHasta) {
                    return;
                }

                /**
                 * Muestra las fechas únicamente cuando se elige Personalizado.
                 */
                function actualizarCamposFecha() {

                    const esPersonalizado =
                            selectorRango.value === "personalizado";

                    if (esPersonalizado) {

                        contenedorDesde.style.display = "";
                        contenedorHasta.style.display = "";

                    } else {

                        contenedorDesde.style.display = "none";
                        contenedorHasta.style.display = "none";

                        // Evita enviar fechas anteriores al elegir otro periodo.
                        if (campoDesde) {
                            campoDesde.value = "";
                        }

                        if (campoHasta) {
                            campoHasta.value = "";
                        }
                    }
                }

                // Aplicar la visibilidad inicial según el periodo seleccionado.
                actualizarCamposFecha();

                // Actualizar la visibilidad cuando el usuario cambie el periodo.
                selectorRango.addEventListener("change", actualizarCamposFecha);

            });
        </script>

    </body>
</html>
