<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@page import="java.util.List"%>
<%@page import="entidad.Producto"%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%!
    /**
     * Texto seguro para insertarlo dentro de un string de JavaScript.
     */
    private String js(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\r", "\\r").replace("\n", "\\n").replace("<", "\\u003c");
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Compras | ElectroSpeed</title>
        <jsp:include page="/WEB-INF/vistas/comunes/recursos.jsp"/>
        <link href="${ctx}/css/acceso.css" rel="stylesheet">
        <style>
            /* Solo estilos específicos del formulario dinámico de compras (igual que en ventas). */
            .compra-fila {
                display: flex;
                gap: 12px;
                align-items: end;
                flex-wrap: wrap;
                margin-bottom: 12px;
            }
            .compra-campo {
                flex: 1 1 200px;
                min-width: 160px;
            }
            .compra-campo-producto {
                flex: 2 1 280px;
            }
            .compra-fila .btn-eliminar-producto {
                flex: 0 0 auto;
            }
            .compra-total {
                text-align: right;
                font-weight: 700;
                font-size: 1.15rem;
            }
            .detalle-dato {
                padding: 12px;
                background: #f8f9fa;
                border-radius: 8px;
                height: 100%;
            }

            .detalle-dato small {
                display: block;
                color: #6c757d;
                margin-bottom: 4px;
            }

            .detalle-dato strong {
                overflow-wrap: anywhere;
            }

            .observacion-anulacion {
                resize: vertical;
                min-height: 110px;
            }

            /* =====================================================
               DISEÑO RESPONSIVE DEL MÓDULO DE COMPRAS
               ===================================================== */

            /* Presentaciones del historial */
            .compras-escritorio {
                display: block;
            }

            .compras-movil {
                display: none;
            }

            /* Panel de filtros */
            .compras-filtros {
                border: 1px solid var(--es-borde);
                border-radius: var(--es-radio);
                background: var(--es-blanco);
                padding: 18px;
                margin-bottom: 20px;
            }

            .compras-filtros .form-control,
            .compras-filtros .form-select {
                min-width: 0;
            }

            /* Botones de acciones de la tabla */
            #tablaCompras .compra-acciones .btn {
                width: 115px;
                min-width: 115px;
                height: 35px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                gap: 5px;
                padding: 5px 8px;
            }

            /* Tarjetas del historial */
            .compra-card {
                background: var(--es-blanco);
                border: 1px solid var(--es-borde);
                border-radius: var(--es-radio);
                padding: 16px;
                margin-bottom: 12px;
                box-shadow: 0 1px 3px rgba(0, 0, 0, .05);
            }

            .compra-card:last-child {
                margin-bottom: 0;
            }

            .compra-card-cabecera {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                gap: 10px;
                padding-bottom: 12px;
                border-bottom: 1px solid var(--es-fondo-alt);
            }

            .compra-card-numero {
                font-size: 1rem;
                font-weight: 700;
                color: var(--es-oscuro);
                margin: 0;
            }

            .compra-card-datos {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 14px;
                padding: 14px 0;
            }

            .compra-card-dato {
                min-width: 0;
            }

            .compra-card-dato small {
                display: block;
                color: var(--es-texto-suave);
                font-size: .8rem;
                margin-bottom: 4px;
            }

            .compra-card-dato strong {
                display: block;
                color: var(--es-texto);
                overflow-wrap: anywhere;
                font-size: .9rem;
            }

            .compra-card-total {
                border-top: 1px solid var(--es-fondo-alt);
                padding-top: 12px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 10px;
                font-weight: 700;
            }

            .compra-card-acciones {
                display: flex;
                gap: 8px;
                margin-top: 14px;
            }

            .compra-card-acciones .btn {
                width: 115px;
                min-width: 115px;
                height: 36px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                gap: 5px;
            }

            .compra-card-acciones form {
                display: inline-flex;
            }

            /* Paginación */
            .compras-paginacion {
                display: flex;
                flex-wrap: wrap;
                justify-content: space-between;
                align-items: center;
                gap: 15px;
                padding: 18px 0;
                margin-top: 15px;
                border-top: 1px solid var(--es-borde);
            }

            .compras-paginacion .pagination {
                margin-bottom: 0;
            }

            /* Formulario dinámico de productos */
            .compra-fila {
                border-bottom: 1px solid var(--es-fondo-alt);
                padding-bottom: 12px;
            }

            .compra-fila .form-label {
                font-size: .875rem;
                font-weight: 600;
            }

            .compra-fila .btn-eliminar-producto {
                height: 38px;
            }

            /* =====================================================
               TABLET Y CELULAR
               ===================================================== */
            @media (max-width: 767.98px) {

                .compras-escritorio {
                    display: none;
                }

                .compras-movil {
                    display: block;
                }

                .encabezado-pagina .container-fluid {
                    align-items: stretch !important;
                }

                .encabezado-pagina .btn-es {
                    width: 100%;
                    justify-content: center;
                }

                .compras-filtros {
                    padding: 14px;
                }

                .compras-filtros .input-group {
                    width: 100%;
                }

                .compras-filtros .input-group select {
                    max-width: 120px !important;
                }

                .compras-filtros .btn {
                    flex: 1;
                }

                .compra-card-acciones {
                    display: grid;
                    grid-template-columns: 1fr 1fr;
                }

                .compra-card-acciones .btn {
                    width: 100%;
                    min-width: 0;
                }

                .compra-card-acciones form {
                    display: flex;
                    width: 100%;
                }

                .compras-paginacion {
                    flex-direction: column;
                    align-items: stretch;
                    text-align: center;
                }

                .compras-paginacion form {
                    justify-content: center;
                }

                .compras-paginacion nav {
                    display: flex;
                    justify-content: center;
                }

                /* Los productos del formulario se apilan en móviles. */
                .compra-fila {
                    display: flex;
                    flex-direction: column;
                    align-items: stretch;
                    gap: 10px;
                }

                .compra-campo,
                .compra-campo-producto {
                    flex: 1 1 auto;
                    width: 100%;
                    min-width: 0;
                }

                .compra-fila .btn-eliminar-producto {
                    width: 100%;
                }

                #modalNuevaCompra .modal-footer,
                #modalAnularCompra .modal-footer {
                    display: flex;
                    flex-wrap: wrap;
                }

                #modalNuevaCompra .modal-footer .btn,
                #modalAnularCompra .modal-footer .btn {
                    flex: 1;
                }

                .detalle-dato {
                    min-height: auto;
                }
            }

            @media (max-width: 360px) {
                .compra-card {
                    padding: 12px;
                }

                .compra-card-datos {
                    grid-template-columns: 1fr;
                }

                .compra-card-acciones {
                    grid-template-columns: 1fr;
                }
            }

        </style>
    </head>

    <body>
        <jsp:include page="/WEB-INF/vistas/comunes/navbar-interno.jsp">
            <jsp:param name="activa" value="compras"/>
        </jsp:include>
        <main>
            <div class="encabezado-pagina">
                <div class="container-fluid px-4 d-flex flex-wrap justify-content-between align-items-center gap-3">
                    <div>
                        <h1>Módulo de Compras</h1>
                        <p>Entradas de mercadería al almacén desde los proveedores.</p>
                    </div>
                    <button type="button"
                            class="btn btn-es"
                            data-bs-toggle="modal"
                            data-bs-target="#modalNuevaCompra">
                        <i class="bi bi-plus-circle me-1"></i> Nueva compra
                    </button>
                </div>
            </div>

            <div class="container-fluid px-4 pb-5">

                <c:if test="${not empty ok}">
                    <div class="alert alert-success"><i class="bi bi-check-circle me-1"></i><c:out value="${ok}"/></div>
                    </c:if>
                    <c:if test="${not empty error}">
                    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle me-1"></i><c:out value="${error}"/></div>
                    </c:if>


                <%-- Formulario de búsqueda del historial --%>

                <div class="p-4 border-bottom bg-light-subtle">
                    <form action="${ctx}/interno/compras#historial" method="get" id="formFiltrosCompras">
                        <input type="hidden" name="tam" value="${pag.tam}">

                        <%-- Detectamos qué filtro vino activo desde el backend --%>
                        <c:set var="tipoActivo" value="proveedor"/>
                        <c:set var="valorActivo" value="${proveedorFiltro}"/>
                        <c:if test="${not empty rucFiltro}">
                            <c:set var="tipoActivo" value="ruc"/>
                            <c:set var="valorActivo" value="${rucFiltro}"/>
                        </c:if>
                        <c:if test="${not empty productoFiltro}">
                            <c:set var="tipoActivo" value="producto"/>
                            <c:set var="valorActivo" value="${productoFiltro}"/>
                        </c:if>

                        <div class="row g-2 align-items-center">

                            <%-- 1. Buscador unificado con selector de tipo --%>
                            <div class="col-12 col-lg-6">
                                <div class="input-group">
                                    <select class="form-select bg-white fw-medium" 
                                            id="tipoFiltro" 
                                            style="max-width: 150px;"
                                            aria-label="Tipo de filtro">
                                        <option value="proveedor" ${tipoActivo == 'proveedor' ? 'selected' : ''}>Proveedor</option>
                                        <option value="ruc" ${tipoActivo == 'ruc' ? 'selected' : ''}>RUC</option>
                                        <option value="producto" ${tipoActivo == 'producto' ? 'selected' : ''}>Producto</option>
                                    </select>
                                    <input type="text"
                                           class="form-control"
                                           id="valorFiltro"
                                           name="${tipoActivo}"
                                           placeholder="Buscar por nombre o razón social..."
                                           value="<c:out value='${valorActivo}'/>">
                                </div>
                            </div>

                            <%-- 2. Periodo compacto --%>
                            <div class="col-12 col-md-5 col-lg-3">
                                <div class="input-group">
                                    <span class="input-group-text bg-white text-muted">
                                        <i class="bi bi-calendar3"></i>
                                    </span>
                                    <select class="form-select" name="rango" id="rango">
                                        <option value="hoy" ${filtro.rango == 'hoy' ? 'selected' : ''}>Hoy</option>
                                        <option value="7dias" ${filtro.rango == '7dias' ? 'selected' : ''}>Últimos 7 días</option>
                                        <option value="mes" ${filtro.rango == 'mes' ? 'selected' : ''}>Este mes</option>
                                        <option value="personalizado" ${filtro.rango == 'personalizado' ? 'selected' : ''}>Personalizado...</option>
                                    </select>
                                </div>
                            </div>

                            <%-- 3. Botones de acción en la misma línea --%>
                            <div class="col-12 col-md-7 col-lg-3 d-flex gap-2 justify-content-lg-end">
                                <button type="submit" class="btn btn-es flex-grow-1 flex-lg-grow-0 px-3">
                                    <i class="bi bi-search me-1"></i> Buscar
                                </button>
                                <a href="${ctx}/interno/compras#historial" 
                                   class="btn btn-outline-secondary" 
                                   title="Limpiar filtros">
                                    <i class="bi bi-arrow-counterclockwise"></i>
                                </a>
                            </div>

                            <%-- 4. Fechas personalizadas (Solo visibles si Periodo == 'personalizado') --%>
                            <div class="col-12 mt-2 ${filtro.rango == 'personalizado' ? '' : 'd-none'}" id="bloqueFechasPersonalizadas">
                                <div class="d-flex flex-wrap align-items-center gap-2 p-2 px-3 bg-white border rounded-3">
                                    <span class="small fw-semibold text-muted me-1">Rango exacto:</span>
                                    <div class="d-flex align-items-center gap-2">
                                        <label for="desde" class="small text-muted mb-0">Desde</label>
                                        <input type="date"
                                               class="form-control form-control-sm"
                                               name="desde"
                                               id="desde"
                                               value="<c:out value='${filtro.desdeTexto}'/>">
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <label for="hasta" class="small text-muted mb-0">Hasta</label>
                                        <input type="date"
                                               class="form-control form-control-sm"
                                               name="hasta"
                                               id="hasta"
                                               value="<c:out value='${filtro.hastaTexto}'/>">
                                    </div>
                                </div>
                            </div>

                        </div>
                    </form>
                </div>

                <%-- =====================================================
                     HISTORIAL DE COMPRAS
                     ===================================================== --%>

                <h2 class="h5 pt-3 mb-3" id="historial">
                    <i class="bi bi-clock-history me-1"></i>
                    Historial de compras
                </h2>

                <%-- PRESENTACIÓN PARA COMPUTADORAS: TABLA --%>
                <div class="panel-es p-0 compras-escritorio">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0 tabla-es"
                               id="tablaCompras">

                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Fecha</th>
                                    <th>Proveedor</th>
                                    <th>RUC</th>
                                    <th>Total</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>

                            <tbody>
                                <c:forEach var="co" items="${compras}">
                                    <tr>
                                        <td>
                                            <strong>#${co.idCompra}</strong>
                                        </td>

                                        <td>
                                            <c:out value="${co.fecha}"/>
                                        </td>

                                        <td>
                                            <c:out value="${co.proveedor}"/>
                                        </td>

                                        <td>
                                            <c:out value="${co.rucProveedor}"/>
                                        </td>

                                        <td class="text-nowrap">
                                            S/ ${co.total}
                                        </td>

                                        <td>
                                            <span class="badge ${co.anulada ? 'text-bg-secondary' : 'text-bg-success'}">
                                                <c:out value="${co.estado}"/>
                                            </span>
                                        </td>

                                        <td class="text-end text-nowrap">
                                            <div class="compra-acciones">

                                                <a class="btn btn-sm btn-es-outline"
                                                   href="${ctx}/interno/compras?idCompra=${co.idCompra}${consultaExtra}#historial">
                                                    <i class="bi bi-eye"></i>
                                                    Ver detalle
                                                </a>

                                                <c:if test="${not co.anulada}">
                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-danger"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#modalAnularCompra"
                                                            data-id="${co.idCompra}"
                                                            data-numero="${co.idCompra}">
                                                        <i class="bi bi-x-circle"></i>
                                                        Anular
                                                    </button>
                                                </c:if>

                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>

                                <c:if test="${empty compras}">
                                    <tr>
                                        <td colspan="7" class="text-center text-secondary py-4">
                                            <i class="bi bi-cart-x me-1"></i>
                                            Todavía no hay compras registradas.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- PRESENTACIÓN PARA CELULARES: TARJETAS --%>
                <div class="compras-movil" id="listaComprasMovil">

                    <c:forEach var="co" items="${compras}">
                        <article class="compra-card">

                            <%-- Número y estado de la compra. --%>
                            <div class="compra-card-cabecera">
                                <h3 class="compra-card-numero">
                                    Compra #${co.idCompra}
                                </h3>

                                <span class="badge ${co.anulada ? 'text-bg-secondary' : 'text-bg-success'}">
                                    <c:out value="${co.estado}"/>
                                </span>
                            </div>

                            <%-- Información del proveedor y registro. --%>
                            <div class="compra-card-datos">

                                <div class="compra-card-dato">
                                    <small>
                                        <i class="bi bi-calendar3 me-1"></i>Fecha
                                    </small>
                                    <strong>
                                        <c:out value="${co.fecha}"/>
                                    </strong>
                                </div>

                                <div class="compra-card-dato">
                                    <small>
                                        <i class="bi bi-building me-1"></i>Proveedor
                                    </small>
                                    <strong>
                                        <c:out value="${co.proveedor}"/>
                                    </strong>
                                </div>

                                <div class="compra-card-dato">
                                    <small>RUC</small>
                                    <strong>
                                        <c:out value="${co.rucProveedor}"/>
                                    </strong>
                                </div>

                            </div>

                            <%-- Total de la compra. --%>
                            <div class="compra-card-total">
                                <span>Total de la compra</span>
                                <strong>S/ ${co.total}</strong>
                            </div>

                            <%-- Acciones disponibles. --%>
                            <div class="compra-card-acciones">

                                <a class="btn btn-sm btn-es-outline"
                                   href="${ctx}/interno/compras?idCompra=${co.idCompra}${consultaExtra}#historial">
                                    <i class="bi bi-eye"></i>
                                    Ver detalle
                                </a>

                                <c:if test="${not co.anulada}">
                                    <button type="button"
                                            class="btn btn-sm btn-outline-danger"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalAnularCompra"
                                            data-id="${co.idCompra}"
                                            data-numero="${co.idCompra}">
                                        <i class="bi bi-x-circle"></i>
                                        Anular
                                    </button>
                                </c:if>

                            </div>

                        </article>
                    </c:forEach>

                    <c:if test="${empty compras}">
                        <div class="panel-es text-center text-secondary py-4">
                            <i class="bi bi-cart-x fs-3 d-block mb-2"></i>
                            Todavía no hay compras registradas.
                        </div>
                    </c:if>

                </div>


                <!-- ================= Paginación del historial ================= -->
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 p-3 border-top">

                    <!-- Información de registros -->
                    <div class="text-muted small">
                        Mostrando
                        <strong>${pag.desde}</strong> -
                        <strong>${pag.hasta}</strong>
                        de
                        <strong>${pag.total}</strong> compras
                    </div>

                    <!-- Tamaño de página -->
                    <form action="${ctx}/interno/compras#historial"
                          method="get"
                          class="d-flex align-items-center gap-2">

                        <span class="small text-muted">Mostrar:</span>

                        <c:forEach items="${filtro.parametros}" var="param">
                            <input type="hidden"
                                   name="${param.key}"
                                   value="<c:out value='${param.value}'/>">
                        </c:forEach>

                        <select name="tam"
                                class="form-select form-select-sm"
                                style="width: 85px;"
                                onchange="this.form.submit()">

                            <option value="10" ${pag.tam == 10 ? 'selected' : ''}>10</option>
                            <option value="25" ${pag.tam == 25 ? 'selected' : ''}>25</option>
                            <option value="50" ${pag.tam == 50 ? 'selected' : ''}>50</option>

                        </select>

                        <span class="small text-muted">por página</span>
                    </form>

                    <!-- Navegación -->
                    <nav aria-label="Paginación del historial">
                        <ul class="pagination pagination-sm mb-0">

                            <!-- Anterior -->
                            <c:url var="urlAnterior" value="/interno/compras">
                                <c:param name="pagina" value="${pag.pagina - 1}"/>
                                <c:param name="tam" value="${pag.tam}"/>
                                <c:forEach items="${filtro.parametros}" var="param">
                                    <c:param name="${param.key}" value="${param.value}"/>
                                </c:forEach>
                            </c:url>

                            <li class="page-item ${pag.pagina <= 1 ? 'disabled' : ''}">
                                <a class="page-link"
                                   href="${urlAnterior}#historial"
                                   aria-label="Anterior">
                                    <i class="bi bi-chevron-left"></i>
                                </a>
                            </li>

                            <!-- Números de página: máximo cinco visibles -->
                            <c:forEach begin="${pag.pagina > 2 ? pag.pagina - 2 : 1}"
                                       end="${pag.pagina + 2 < pag.totalPaginas ? pag.pagina + 2 : pag.totalPaginas}"
                                       var="i">

                                <c:url var="urlNumero" value="/interno/compras">
                                    <c:param name="pagina" value="${i}"/>
                                    <c:param name="tam" value="${pag.tam}"/>
                                    <c:forEach items="${filtro.parametros}" var="param">
                                        <c:param name="${param.key}" value="${param.value}"/>
                                    </c:forEach>
                                </c:url>

                                <li class="page-item ${pag.pagina == i ? 'active' : ''}">
                                    <a class="page-link" href="${urlNumero}#historial">
                                        ${i}
                                    </a>
                                </li>

                            </c:forEach>

                            <!-- Siguiente -->
                            <c:url var="urlSiguiente" value="/interno/compras">
                                <c:param name="pagina" value="${pag.pagina + 1}"/>
                                <c:param name="tam" value="${pag.tam}"/>
                                <c:forEach items="${filtro.parametros}" var="param">
                                    <c:param name="${param.key}" value="${param.value}"/>
                                </c:forEach>
                            </c:url>

                            <li class="page-item ${pag.pagina >= pag.totalPaginas ? 'disabled' : ''}">
                                <a class="page-link"
                                   href="${urlSiguiente}#historial"
                                   aria-label="Siguiente">
                                    <i class="bi bi-chevron-right"></i>
                                </a>
                            </li>

                        </ul>
                    </nav>

                </div>
                <!-- ================= Fin de paginación ================= -->
        </main>

        <%-- ================= Modal: Detalle de compra ================= --%>
        <c:if test="${not empty compraSeleccionada}">
            <div class="modal fade" id="modalDetalleCompra"
                 tabindex="-1" aria-labelledby="tituloDetalleCompra"
                 aria-hidden="true">

                <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
                    <div class="modal-content">

                        <div class="modal-header">
                            <div>
                                <h2 class="modal-title h5 mb-1" id="tituloDetalleCompra">
                                    <i class="bi bi-receipt me-2"></i>
                                    Detalle de compra N.º ${compraSeleccionada.idCompra}
                                </h2>
                                <p class="text-muted small mb-0">
                                    Información de la compra y mercadería ingresada.
                                </p>
                            </div>
                            <button type="button" class="btn-close"
                                    data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>

                        <div class="modal-body">

                            <%-- Información general --%>
                            <h3 class="h6 fw-bold mb-3">Información general</h3>

                            <div class="row g-3 mb-4">
                                <div class="col-md-4">
                                    <div class="detalle-dato">
                                        <small>Número de compra</small>
                                        <strong>N.º ${compraSeleccionada.idCompra}</strong>
                                    </div>
                                </div>

                                <div class="col-md-4">
                                    <div class="detalle-dato">
                                        <small>Fecha de registro</small>
                                        <strong><c:out value="${compraSeleccionada.fecha}"/></strong>
                                    </div>
                                </div>

                                <div class="col-md-4">
                                    <div class="detalle-dato">
                                        <small>Estado</small>
                                        <span class="badge ${compraSeleccionada.anulada ? 'text-bg-secondary' : 'text-bg-success'}">
                                            <c:out value="${compraSeleccionada.estado}"/>
                                        </span>
                                    </div>
                                </div>

                                <div class="col-md-8">
                                    <div class="detalle-dato">
                                        <small>Proveedor</small>
                                        <strong><c:out value="${compraSeleccionada.proveedor}"/></strong>
                                    </div>
                                </div>

                                <div class="col-md-4">
                                    <div class="detalle-dato">
                                        <small>RUC del proveedor</small>
                                        <strong><c:out value="${compraSeleccionada.rucProveedor}"/></strong>
                                    </div>
                                </div>
                            </div>

                            <%-- Productos --%>
                            <h3 class="h6 fw-bold mb-3">Productos comprados</h3>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle tabla-es">
                                    <thead>
                                        <tr>
                                            <th>Producto</th>
                                            <th class="text-center">Cantidad</th>
                                            <th class="text-end">Costo unitario</th>
                                            <th class="text-end">Subtotal</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="d" items="${detallesCompra}">
                                            <tr>
                                                <td><c:out value="${d.nombreProducto}"/></td>
                                                <td class="text-center">${d.cantidad}</td>
                                                <td class="text-end">S/ ${d.costoUnitario}</td>
                                                <td class="text-end">S/ ${d.subtotal}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <div class="compra-total border-top pt-3">
                                Total de la compra: S/ ${compraSeleccionada.total}
                            </div>

                            <%-- Auditoría: solamente para compras anuladas --%>
                            <c:if test="${compraSeleccionada.anulada}">
                                <hr class="my-4">

                                <div class="d-flex align-items-center gap-2 mb-3">
                                    <i class="bi bi-shield-check text-danger"></i>
                                    <h3 class="h6 fw-bold mb-0">Información de anulación</h3>
                                </div>

                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <div class="detalle-dato">
                                            <small>Fecha y hora de anulación</small>
                                            <strong><c:out value="${compraSeleccionada.fechaAnulacion}"/></strong>
                                        </div>
                                    </div>

                                    <div class="col-md-6">
                                        <div class="detalle-dato">
                                            <small>Usuario responsable</small>
                                            <strong><c:out value="${compraSeleccionada.usuarioAnulacion}"/></strong>
                                            <c:if test="${not empty compraSeleccionada.idUsuarioAnulacion}">
                                                <small>ID de usuario: ${compraSeleccionada.idUsuarioAnulacion}</small>
                                            </c:if>
                                        </div>
                                    </div>

                                    <div class="col-12">
                                        <div class="detalle-dato">
                                            <small>Motivo de anulación</small>
                                            <p class="mb-0">
                                                <c:out value="${compraSeleccionada.observacionAnulacion}"/>
                                            </p>
                                        </div>
                                    </div>
                                </div>
                            </c:if>

                        </div>

                        <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary"
                                    data-bs-dismiss="modal">
                                Cerrar
                            </button>
                        </div>

                    </div>
                </div>
            </div>
        </c:if>
        <%-- ================= Modal: Anular compra ================= --%>
        <div class="modal fade" id="modalAnularCompra"
             tabindex="-1" aria-labelledby="tituloModalAnular"
             aria-hidden="true">

            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">

                    <div class="modal-header">
                        <div>
                            <h2 class="modal-title h5 mb-1" id="tituloModalAnular">
                                <i class="bi bi-exclamation-triangle text-danger me-2"></i>
                                Anular compra
                            </h2>
                            <p class="text-muted small mb-0">
                                Esta acción descontará la mercadería del stock disponible.
                            </p>
                        </div>

                        <button type="button" class="btn-close"
                                data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>

                    <form action="${ctx}/interno/compras" method="post" id="formAnularCompra">

                        <div class="modal-body">

                            <input type="hidden" name="csrf"
                                   value="<c:out value='${csrf}'/>">

                            <input type="hidden" name="accion" value="anular">

                            <input type="hidden" name="idCompra" id="idCompraAnular">

                            <div class="alert alert-warning small">
                                <i class="bi bi-info-circle me-1"></i>
                                Está por anular la compra
                                <strong id="numeroCompraAnular"></strong>.
                                La operación no podrá revertirse desde el sistema.
                            </div>

                            <label for="observacionAnulacion" class="form-label fw-semibold">
                                Motivo de anulación
                            </label>

                            <textarea class="form-control observacion-anulacion"
                                      name="observacionAnulacion"
                                      id="observacionAnulacion"
                                      maxlength="500"
                                      rows="4"
                                      placeholder="Explique por qué se está anulando esta compra..."
                                      required></textarea>

                            <div class="form-text">
                                Máximo 500 caracteres. Este motivo quedará registrado en el historial.
                            </div>

                        </div>

                        <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary"
                                    data-bs-dismiss="modal">
                                Cancelar
                            </button>

                            <button type="submit" class="btn btn-danger" id="btnConfirmarAnulacion">
                                <i class="bi bi-x-circle me-1"></i>
                                Confirmar anulación
                            </button>
                        </div>

                    </form>

                </div>
            </div>
        </div>       
        <%-- ================= Registrar compra ================= --%>

        <!-- ================= Modal: Registrar compra ================= -->
        <div class="modal fade" id="modalNuevaCompra"
             tabindex="-1" aria-labelledby="tituloModalCompra"
             aria-hidden="true">

            <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">

                <div class="modal-content">

                    <!-- ENCABEZADO -->
                    <div class="modal-header">
                        <div>
                            <h2 class="modal-title h5 mb-1"
                                id="tituloModalCompra">
                                <i class="bi bi-cart-plus me-2"></i>
                                Registrar nueva compra
                            </h2>
                            <p class="text-muted small mb-0">
                                Registra el ingreso de mercadería al almacén.
                            </p>
                        </div>

                        <button type="button" class="btn-close"
                                data-bs-dismiss="modal"
                                aria-label="Cerrar">
                        </button>
                    </div>

                    <!-- FORMULARIO -->
                    <form action="${ctx}/interno/compras"
                          method="post" id="formCompra">

                        <input type="hidden" name="csrf"
                               value="<c:out value='${csrf}'/>">

                        <input type="hidden" name="accion"
                               value="registrar">

                        <div class="modal-body">

                            <!-- PROVEEDOR -->
                            <div class="mb-4">
                                <label class="form-label fw-semibold"
                                       for="idProveedor">
                                    Proveedor
                                </label>

                                <select class="form-select"
                                        name="idProveedor"
                                        id="idProveedor" required>

                                    <option value="">
                                        Seleccione un proveedor
                                    </option>

                                    <c:forEach var="pr" items="${proveedores}">
                                        <option value="${pr.idProveedor}">
                                            <c:out value="${pr.razonSocial}"/>
                                            (RUC <c:out value="${pr.ruc}"/>)
                                        </option>
                                    </c:forEach>

                                </select>
                            </div>

                            <hr>

                            <!-- PRODUCTOS -->
                            <div class="d-flex justify-content-between
                                 align-items-center mb-3">

                                <div>
                                    <h3 class="h6 fw-bold mb-1">
                                        Productos de la compra
                                    </h3>
                                    <small class="text-muted">
                                        Agrega los productos que ingresarán al almacén.
                                    </small>
                                </div>

                                <button type="button"
                                        class="btn btn-es btn-sm"
                                        onclick="agregarProducto()">
                                    <i class="bi bi-plus-circle me-1"></i>
                                    Agregar producto
                                </button>

                            </div>

                            <!-- FILAS DINÁMICAS -->
                            <div id="filasProductos"></div>

                            <!-- TOTAL -->
                            <div class="d-flex justify-content-end
                                 border-top pt-3 mt-4">

                                <div class="text-end">
                                    <span class="text-muted">
                                        Total de la compra
                                    </span>

                                    <h4 class="fw-bold mb-0">
                                        S/ <span id="totalCompra">0.00</span>
                                    </h4>
                                </div>

                            </div>

                        </div>

                        <!-- BOTONES -->
                        <div class="modal-footer">

                            <button type="button"
                                    class="btn btn-outline-secondary"
                                    data-bs-dismiss="modal">
                                Cancelar
                            </button>

                            <button type="submit"
                                    id="btnRegistrar"
                                    class="btn btn-es">

                                <i class="bi bi-save me-1"></i>
                                Registrar compra

                            </button>

                        </div>

                    </form>

                </div>
            </div>
        </div>
        <script>

            document.addEventListener("DOMContentLoaded", function () {

                // Abrir el detalle de compra cuando se consulta desde el historial.
                const modalDetalle = document.getElementById("modalDetalleCompra");
                if (modalDetalle) {
                    bootstrap.Modal.getOrCreateInstance(modalDetalle).show();
                }

                // Preparar los datos del modal de anulación.
                const modalAnular = document.getElementById("modalAnularCompra");
                if (modalAnular) {
                    modalAnular.addEventListener("show.bs.modal", function (event) {

                        const boton = event.relatedTarget;
                        if (!boton)
                            return;
                        document.getElementById("idCompraAnular").value =
                                boton.getAttribute("data-id");
                        document.getElementById("numeroCompraAnular").textContent =
                                "N.º " + boton.getAttribute("data-numero");
                        document.getElementById("observacionAnulacion").value = "";
                        document.getElementById("btnConfirmarAnulacion").disabled = false;
                    });
                }

                // Validar el motivo antes de anular.
                const formAnular = document.getElementById("formAnularCompra");
                if (formAnular) {
                    formAnular.addEventListener("submit", function (event) {

                        const observacion = document
                                .getElementById("observacionAnulacion")
                                .value.trim();
                        if (observacion.length === 0) {
                            event.preventDefault();
                            alert("Debe ingresar el motivo de la anulación.");
                            return;
                        }

                        if (observacion.length > 500) {
                            event.preventDefault();
                            alert("La observación no puede superar los 500 caracteres.");
                            return;
                        }

                        document.getElementById("btnConfirmarAnulacion").disabled = true;
                    });
                }

            });</script>

        <script>

            const productos = [
            <%
                List<Producto> productos = (List<Producto>) request.getAttribute("productos");
                if (productos != null) {
                    for (int i = 0; i < productos.size(); i++) {
                        Producto p = productos.get(i);
            %>
            {
            id: <%= p.getIdProducto()%>,
                    nombre: "<%= js(p.getCodigoSku())%> - <%= js(p.getNombre())%>",
                                stock: <%= p.getStockActual()%>
                        }<%= i < productos.size() - 1 ? "," : ""%>
            <%
                    }
                }
            %>
                        ];

                        function crearCampo(clase, texto, control) {
                            const campo = document.createElement("div");
                            campo.className = "compra-campo " + clase;

                            const etiqueta = document.createElement("label");
                            etiqueta.className = "form-label";
                            etiqueta.textContent = texto;

                            campo.appendChild(etiqueta);
                            campo.appendChild(control);

                            return campo;
                        }

                        function agregarProducto() {
                            if (productos.length === 0) {
                                alert("No hay productos activos registrados.");
                                return;
                            }

                            const fila = document.createElement("div");
                            fila.className = "compra-fila";

                            const selector = document.createElement("select");
                            selector.name = "idProducto";
                            selector.className = "form-select";
                            selector.required = true;

                            productos.forEach(p => {
                                const opcion = document.createElement("option");
                                opcion.value = p.id;
                                opcion.textContent = p.nombre + " | Stock actual: " + p.stock;
                                selector.appendChild(opcion);
                            });

                            const cantidad = document.createElement("input");
                            cantidad.type = "number";
                            cantidad.name = "cantidad";
                            cantidad.className = "form-control";
                            cantidad.min = "1";
                            cantidad.value = "1";
                            cantidad.required = true;

                            // Campo para ingresar el costo unitario de adquisición.
                            const costo = document.createElement("input");
                            costo.type = "number";
                            costo.name = "costoUnitario";
                            costo.className = "form-control";
                            costo.min = "0";
                            costo.step = "0.01";
                            costo.placeholder = "0.00";
                            costo.required = true;

                            const botonEliminar = document.createElement("button");
                            botonEliminar.type = "button";
                            botonEliminar.className = "btn btn-danger btn-eliminar-producto";
                            botonEliminar.textContent = "Eliminar";

                            botonEliminar.onclick = function () {
                                fila.remove();
                                calcularTotal();
                            };

                            cantidad.oninput = calcularTotal;
                            costo.oninput = calcularTotal;

                            fila.appendChild(crearCampo("compra-campo-producto", "Producto", selector));
                            fila.appendChild(crearCampo("", "Cantidad", cantidad));
                            fila.appendChild(crearCampo("", "Costo unitario (S/)", costo));
                            fila.appendChild(botonEliminar);

                            document.getElementById("filasProductos").appendChild(fila);

                            calcularTotal();
                        }

                        function calcularTotal() {
                            let total = 0;

                            document.querySelectorAll("#filasProductos .compra-fila").forEach(fila => {
                                const cantidad = Number(fila.querySelector("[name=cantidad]").value);
                                const costo = Number(fila.querySelector("[name=costoUnitario]").value);

                                if (cantidad > 0 && costo >= 0) {
                                    total += cantidad * costo;
                                }
                            });

                            document.getElementById("totalCompra").textContent = total.toFixed(2);
                        }

                        document.getElementById("formCompra").addEventListener("submit", function (e) {
                            const filas = document.querySelectorAll("#filasProductos .compra-fila");

                            if (filas.length === 0) {
                                e.preventDefault();
                                alert("Debes agregar al menos un producto.");
                                return;
                            }

                            const seleccionados = new Set();

                            for (const fila of filas) {
                                const id = Number(fila.querySelector("select").value);
                                const cantidad = Number(fila.querySelector("[name=cantidad]").value);
                                const costo = Number(fila.querySelector("[name=costoUnitario]").value);

                                if (!Number.isInteger(cantidad) || cantidad <= 0
                                        || !Number.isFinite(costo) || costo < 0) {
                                    e.preventDefault();
                                    alert("Verifica las cantidades y los costos de adquisición.");
                                    return;
                                }

                                if (seleccionados.has(id)) {
                                    e.preventDefault();
                                    alert("No agregues el mismo producto dos veces.");
                                    return;
                                }

                                seleccionados.add(id);
                            }

                            document.getElementById("btnRegistrar").disabled = true;
                        });

                        agregarProducto();
        </script> 
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const selectTipo = document.getElementById('tipoFiltro');
                const inputValor = document.getElementById('valorFiltro');
                const selectRango = document.getElementById('rango');
                const bloqueFechas = document.getElementById('bloqueFechasPersonalizadas');

                const placeholders = {
                    proveedor: 'Buscar por nombre o razón social...',
                    ruc: 'Ingresar número de RUC (11 dígitos)...',
                    producto: 'Buscar por nombre de producto...'
                };

                function actualizarBuscador() {
                    const tipo = selectTipo.value;
                    inputValor.name = tipo;
                    inputValor.placeholder = placeholders[tipo] || 'Buscar...';
                }

                selectTipo.addEventListener('change', function () {
                    actualizarBuscador();
                    inputValor.focus();
                });

                selectRango.addEventListener('change', function () {
                    if (this.value === 'personalizado') {
                        bloqueFechas.classList.remove('d-none');
                    } else {
                        bloqueFechas.classList.add('d-none');
                    }
                });

                actualizarBuscador();
            });
        </script>

        <jsp:include page="/WEB-INF/vistas/comunes/pie-interno.jsp"/>
    </body>
</html>
