
<%-- 
    Document   : categorias
    Created on : 11 oct. 2026, 4:26:54 p. m.
    Author     : USER
    Descripción: Gestión de categorías con diseño responsive.
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Categorías | JD&amp;A Electro Speed</title>

        <jsp:include page="/WEB-INF/vistas/comunes/recursos.jsp"/>
        <link href="${ctx}/css/acceso.css" rel="stylesheet">

        <style>
            /* =====================================================
               ESTILOS RESPONSIVE DEL MÓDULO DE CATEGORÍAS
               ===================================================== */

            /* En escritorio se muestra la tabla y se ocultan las tarjetas. */
            .categorias-movil {
                display: none;
            }

            .categorias-escritorio {
                display: block;
            }

            /* Presentación general de las tarjetas móviles. */
            .categoria-card {
                background: var(--es-blanco);
                border: 1px solid var(--es-borde);
                border-radius: var(--es-radio);
                padding: 16px;
                margin-bottom: 12px;
                box-shadow: 0 1px 3px rgba(0, 0, 0, .05);
            }

            .categoria-card:last-child {
                margin-bottom: 0;
            }

            .categoria-card-cabecera {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                gap: 12px;
                padding-bottom: 12px;
                border-bottom: 1px solid var(--es-fondo-alt);
            }

            .categoria-card-nombre {
                font-size: 1rem;
                font-weight: 600;
                color: var(--es-oscuro);
                margin: 0;
                overflow-wrap: anywhere;
            }

            .categoria-card-descripcion {
                color: var(--es-texto-suave);
                font-size: .9rem;
                margin: 12px 0;
                overflow-wrap: anywhere;
                white-space: pre-line;
            }

            .categoria-card-productos {
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 10px;
                font-size: .875rem;
                margin-bottom: 14px;
            }

            .categoria-card-acciones {
                display: flex;
                gap: 8px;
                flex-wrap: wrap;
            }

            .categoria-card-acciones .btn {
                flex: 1;
                min-width: 105px;
            }

            /* Buscador adaptable. */
            .categorias-busqueda {
                max-width: 420px;
                width: 100%;
            }

            /* Ajustes para pantallas pequeñas. */
            @media (max-width: 767.98px) {

                .categorias-escritorio {
                    display: none;
                }

                .categorias-movil {
                    display: block;
                }

                .categorias-busqueda {
                    max-width: none;
                }

                .encabezado-pagina .container-fluid {
                    align-items: stretch !important;
                }

                .encabezado-pagina .btn-es {
                    width: 100%;
                    justify-content: center;
                }

                .categoria-card-acciones {
                    display: grid;
                    grid-template-columns: 1fr 1fr;
                }

                .categoria-card-acciones .btn {
                    width: 100%;
                    min-width: 0;
                }

                .modal-dialog {
                    margin: 10px;
                }

                .modal-content {
                    max-height: calc(100vh - 20px);
                    overflow-y: auto;
                }

                .modal-footer {
                    display: flex;
                    flex-wrap: wrap;
                }

                .modal-footer .btn {
                    flex: 1;
                }
            }

            @media (max-width: 360px) {
                .categoria-card {
                    padding: 12px;
                }

                .categoria-card-acciones {
                    grid-template-columns: 1fr;
                }
            }

            /* =====================================================
               BOTONES DE ACCIONES CON TAMAÑO UNIFORME
               ===================================================== */

            /* Acciones de la tabla en pantalla completa. */
            #tablaCategorias .btn {
                width: 115px;
                min-width: 115px;
                height: 34px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                gap: 5px;
                padding: 5px 8px;
                margin-left: 3px;
            }

            /* Acciones de las tarjetas. */
            .categoria-card-acciones {
                display: flex;
                gap: 8px;
                flex-wrap: wrap;
            }

            .categoria-card-acciones .btn {
                width: 115px;
                min-width: 115px;
                height: 36px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                gap: 5px;
                padding: 5px 8px;
            }

            .categoria-card-acciones form {
                display: inline-flex;
            }

            /* En celulares se mantienen los botones uniformes. */
            @media (max-width: 767.98px) {
                .categoria-card-acciones {
                    display: grid;
                    grid-template-columns: 1fr 1fr;
                }

                .categoria-card-acciones .btn {
                    width: 100%;
                    min-width: 0;
                }

                .categoria-card-acciones form {
                    display: flex;
                    width: 100%;
                }
            }

        </style>
    </head>

    <body>

        <%-- Menú de navegación interno. --%>
        <jsp:include page="/WEB-INF/vistas/comunes/navbar-interno.jsp">
            <jsp:param name="activa" value="categorias"/>
        </jsp:include>

        <main>

            <%-- =================================================
                 ENCABEZADO DEL MÓDULO
                 ================================================= --%>
            <div class="encabezado-pagina">
                <div class="container-fluid px-4 d-flex flex-wrap justify-content-between align-items-center gap-3">
                    <div>
                        <h1>Categorías</h1>
                        <p>Clasificación de los productos. Solo el administrador puede modificarla.</p>
                    </div>

                    <button type="button" class="btn btn-es"
                            data-bs-toggle="modal"
                            data-bs-target="#modalCrear">
                        <i class="bi bi-plus-lg me-1"></i>Nueva categoría
                    </button>
                </div>
            </div>

            <div class="container-fluid px-4 pb-5">

                <%-- Mensajes de respuesta del servidor. --%>
                <c:if test="${not empty ok}">
                    <div class="alert alert-success">
                        <i class="bi bi-check-circle me-1"></i>
                        <c:out value="${ok}"/>
                    </div>
                </c:if>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger">
                        <i class="bi bi-exclamation-triangle me-1"></i>
                        <c:out value="${error}"/>
                    </div>
                </c:if>

                <%-- Buscador para ambas presentaciones. --%>
                <div class="barra-filtros mb-3">
                    <div class="categorias-busqueda">
                        <input type="search"
                               class="form-control"
                               id="buscar"
                               placeholder="Buscar categoría..."
                               aria-label="Buscar categoría">
                    </div>
                </div>

                <%-- =================================================
                     PRESENTACIÓN PARA ESCRITORIO: TABLA
                     ================================================= --%>
                <div class="panel-es p-0 categorias-escritorio">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0 tabla-es"
                               id="tablaCategorias">

                            <thead>
                                <tr>
                                    <th>Nombre</th>
                                    <th>Descripción</th>
                                    <th class="text-center">Productos</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>

                            <tbody>
                                <c:forEach var="cat" items="${categorias}">
                                    <tr class="fila-categoria">

                                        <td>
                                            <strong>
                                                <c:out value="${cat.nombre}"/>
                                            </strong>
                                        </td>

                                        <td>
                                            <c:out value="${empty cat.descripcion ? '—' : cat.descripcion}"/>
                                        </td>

                                        <td class="text-center">
                                            <span class="badge ${cat.totalProductos gt 0 ? 'text-bg-secondary' : 'text-bg-light border'}">
                                                <c:out value="${cat.totalProductos}"/>
                                            </span>
                                        </td>

                                        <td class="text-end text-nowrap">

                                            <%-- Botón para editar la categoría. --%>
                                            <button type="button"
                                                    class="btn btn-sm btn-es-outline btn-editar"
                                                    data-bs-toggle="modal"
                                                    data-bs-target="#modalEditar"
                                                    data-id="${cat.idCategoria}"
                                                    data-nombre="<c:out value='${cat.nombre}'/>"
                                                    data-descripcion="<c:out value='${cat.descripcion}'/>">
                                                <i class="bi bi-pencil me-1"></i>Editar
                                            </button>

                                            <%-- La categoría no se elimina si tiene productos. --%>
                                            <c:choose>
                                                <c:when test="${cat.totalProductos gt 0}">
                                                    <span class="d-inline-block"
                                                          tabindex="0"
                                                          title="Tiene productos asociados; no se puede eliminar.">
                                                        <button type="button"
                                                                class="btn btn-sm btn-outline-danger"
                                                                disabled>
                                                            <i class="bi bi-trash me-1"></i>Eliminar
                                                        </button>
                                                    </span>
                                                </c:when>

                                                <c:otherwise>
                                                    <form method="post"
                                                          action="${ctx}/interno/categorias"
                                                          class="d-inline"
                                                          onsubmit="return confirm('¿Eliminar esta categoría? Esta acción no se puede deshacer.');">

                                                        <input type="hidden" name="csrf" value="${csrf}">
                                                        <input type="hidden" name="accion" value="eliminar">
                                                        <input type="hidden" name="id" value="${cat.idCategoria}">

                                                        <button type="submit" class="btn btn-sm btn-outline-danger">
                                                            <i class="bi bi-trash me-1"></i>Eliminar
                                                        </button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>

                                        </td>
                                    </tr>
                                </c:forEach>

                                <c:if test="${empty categorias}">
                                    <tr>
                                        <td colspan="4" class="text-center text-secondary py-4">
                                            <i class="bi bi-tags me-1"></i>
                                            No hay categorías registradas.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- =================================================
                     PRESENTACIÓN PARA CELULARES: TARJETAS
                     ================================================= --%>
                <div class="categorias-movil" id="listaCategoriasMovil">

                    <c:forEach var="cat" items="${categorias}">
                        <article class="categoria-card fila-categoria">

                            <%-- Nombre y cantidad de productos. --%>
                            <div class="categoria-card-cabecera">
                                <h2 class="categoria-card-nombre">
                                    <c:out value="${cat.nombre}"/>
                                </h2>

                            </div>

                            <%-- Descripción de la categoría. --%>
                            <p class="categoria-card-descripcion mb-0">
                                <c:out value="${empty cat.descripcion ? 'Sin descripción' : cat.descripcion}"/>
                            </p>

                            <%-- Información adicional. --%>
                            <div class="categoria-card-productos">
                                <span class="text-secondary">
                                    <i class="bi bi-box-seam me-1"></i>
                                    Productos asociados
                                </span>

                                <strong>
                                    <c:out value="${cat.totalProductos}"/>
                                </strong>
                            </div>

                            <%-- Acciones disponibles para la categoría. --%>
                            <div class="categoria-card-acciones">

                                <button type="button"
                                        class="btn btn-sm btn-es-outline btn-editar"
                                        data-bs-toggle="modal"
                                        data-bs-target="#modalEditar"
                                        data-id="${cat.idCategoria}"
                                        data-nombre="<c:out value='${cat.nombre}'/>"
                                        data-descripcion="<c:out value='${cat.descripcion}'/>">
                                    <i class="bi bi-pencil me-1"></i>Editar
                                </button>

                                <c:choose>
                                    <c:when test="${cat.totalProductos gt 0}">
                                        <button type="button"
                                                class="btn btn-sm btn-outline-danger"
                                                disabled
                                                title="Tiene productos asociados; no se puede eliminar.">
                                            <i class="bi bi-trash me-1"></i>Eliminar
                                        </button>
                                    </c:when>

                                    <c:otherwise>
                                        <form method="post"
                                              action="${ctx}/interno/categorias"
                                              onsubmit="return confirm('¿Eliminar esta categoría? Esta acción no se puede deshacer.');">

                                            <input type="hidden" name="csrf" value="${csrf}">
                                            <input type="hidden" name="accion" value="eliminar">
                                            <input type="hidden" name="id" value="${cat.idCategoria}">

                                            <button type="submit"
                                                    class="btn btn-sm btn-outline-danger">
                                                <i class="bi bi-trash me-1"></i>Eliminar
                                            </button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>

                            </div>
                        </article>
                    </c:forEach>

                    <%-- Mensaje cuando no existen categorías. --%>
                    <c:if test="${empty categorias}">
                        <div class="panel-es text-center py-4 text-secondary">
                            <i class="bi bi-tags fs-3 d-block mb-2"></i>
                            No hay categorías registradas.
                        </div>
                    </c:if>

                </div>

                <%-- Información sobre la restricción de eliminación. --%>
                <p class="text-secondary small mt-3 mb-0">
                    <i class="bi bi-info-circle me-1"></i>
                    Una categoría solo se puede eliminar cuando no tiene productos.
                </p>

            </div>
        </main>

        <%-- =====================================================
             MODAL: NUEVA CATEGORÍA
             ===================================================== --%>
        <div class="modal fade" id="modalCrear" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <form class="modal-content"
                      method="post"
                      action="${ctx}/interno/categorias"
                      autocomplete="off">

                    <input type="hidden" name="csrf" value="${csrf}">
                    <input type="hidden" name="accion" value="crear">

                    <div class="modal-header">
                        <h2 class="modal-title h5">
                            <i class="bi bi-plus-circle me-1"></i>
                            Nueva categoría
                        </h2>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="modal"
                                aria-label="Cerrar">
                        </button>
                    </div>

                    <div class="modal-body">

                        <div class="mb-3">
                            <label class="form-label" for="cNombre">Nombre</label>
                            <input class="form-control"
                                   id="cNombre"
                                   name="nombre"
                                   minlength="3"
                                   maxlength="60"
                                   required>
                        </div>

                        <div class="mb-1">
                            <label class="form-label" for="cDescripcion">
                                Descripción
                                <span class="text-secondary fw-normal">(opcional)</span>
                            </label>

                            <textarea class="form-control"
                                      id="cDescripcion"
                                      name="descripcion"
                                      rows="3"
                                      maxlength="200"></textarea>
                        </div>

                    </div>

                    <div class="modal-footer">
                        <button type="button"
                                class="btn btn-es-outline"
                                data-bs-dismiss="modal">
                            Cancelar
                        </button>

                        <button type="submit" class="btn btn-es">
                            <i class="bi bi-check-lg me-1"></i>
                            Registrar categoría
                        </button>
                    </div>

                </form>
            </div>
        </div>

        <%-- =====================================================
             MODAL: EDITAR CATEGORÍA
             ===================================================== --%>
        <div class="modal fade" id="modalEditar" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <form class="modal-content"
                      method="post"
                      action="${ctx}/interno/categorias"
                      autocomplete="off">

                    <input type="hidden" name="csrf" value="${csrf}">
                    <input type="hidden" name="accion" value="editar">
                    <input type="hidden" name="id" id="eId">

                    <div class="modal-header">
                        <h2 class="modal-title h5">
                            <i class="bi bi-pencil-square me-1"></i>
                            Editar categoría
                        </h2>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="modal"
                                aria-label="Cerrar">
                        </button>
                    </div>

                    <div class="modal-body">

                        <div class="mb-3">
                            <label class="form-label" for="eNombre">Nombre</label>
                            <input class="form-control"
                                   id="eNombre"
                                   name="nombre"
                                   minlength="3"
                                   maxlength="60"
                                   required>
                        </div>

                        <div class="mb-1">
                            <label class="form-label" for="eDescripcion">
                                Descripción
                                <span class="text-secondary fw-normal">(opcional)</span>
                            </label>

                            <textarea class="form-control"
                                      id="eDescripcion"
                                      name="descripcion"
                                      rows="3"
                                      maxlength="200"></textarea>
                        </div>

                    </div>

                    <div class="modal-footer">
                        <button type="button"
                                class="btn btn-es-outline"
                                data-bs-dismiss="modal">
                            Cancelar
                        </button>

                        <button type="submit" class="btn btn-es">
                            <i class="bi bi-check-lg me-1"></i>
                            Guardar cambios
                        </button>
                    </div>

                </form>
            </div>
        </div>

        <%-- =====================================================
             RECUPERACIÓN DE DATOS CUANDO EL FORMULARIO PRESENTA
             UN ERROR DE VALIDACIÓN EN EL SERVIDOR
             ===================================================== --%>
        <c:if test="${not empty formAccion}">
            <div id="formPrevio"
                 class="d-none"
                 data-accion="<c:out value='${formAccion}'/>"
                 data-id="<c:out value='${form.id}'/>"
                 data-nombre="<c:out value='${form.nombre}'/>"
                 data-descripcion="<c:out value='${form.descripcion}'/>">
            </div>
        </c:if>

        <%-- Pie de página interno. --%>
        <jsp:include page="/WEB-INF/vistas/comunes/pie-interno.jsp"/>

        <script>
            /* =====================================================
             FUNCIONALIDAD DEL MÓDULO DE CATEGORÍAS
             ===================================================== */

            var reabriendo = false;

            var modalCrear = document.getElementById('modalCrear');
            var modalEditar = document.getElementById('modalEditar');

            /* Rellena el formulario de edición con los datos seleccionados. */
            function rellenarEditar(boton) {
                document.getElementById('eId').value = boton.dataset.id;
                document.getElementById('eNombre').value = boton.dataset.nombre;
                document.getElementById('eDescripcion').value = boton.dataset.descripcion;
            }

            /* Se asigna el evento a los botones de edición de tabla y tarjetas. */
            document.querySelectorAll('.btn-editar').forEach(function (boton) {
                boton.addEventListener('click', function () {
                    rellenarEditar(boton);
                });
            });

            /* Limpia el formulario de creación al abrirlo normalmente. */
            modalCrear.addEventListener('show.bs.modal', function () {
                if (!reabriendo) {
                    this.querySelector('form').reset();
                }
            });

            modalCrear.addEventListener('shown.bs.modal', function () {
                reabriendo = false;
            });

            /* =====================================================
             BÚSQUEDA EN TABLA Y TARJETAS
             ===================================================== */

            document.getElementById('buscar').addEventListener('input', function () {

                var texto = this.value.trim().toLowerCase();

                // Filtra las filas de la tabla de escritorio.
                document.querySelectorAll('#tablaCategorias tbody .fila-categoria')
                        .forEach(function (fila) {

                            var contenido = fila.textContent.toLowerCase();
                            fila.style.display = contenido.indexOf(texto) !== -1 ? '' : 'none';
                        });

                // Filtra las tarjetas de la presentación móvil.
                document.querySelectorAll('#listaCategoriasMovil .fila-categoria')
                        .forEach(function (tarjeta) {

                            var contenido = tarjeta.textContent.toLowerCase();
                            tarjeta.style.display = contenido.indexOf(texto) !== -1 ? '' : 'none';
                        });
            });

            /* =====================================================
             RECUPERACIÓN DEL FORMULARIO CUANDO EL SERVIDOR
             DEVUELVE UN ERROR DE VALIDACIÓN
             ===================================================== */

            (function () {

                var previo = document.getElementById('formPrevio');

                if (!previo) {
                    return;
                }

                var datos = previo.dataset;

                if (datos.accion === 'crear') {

                    reabriendo = true;

                    document.getElementById('cNombre').value = datos.nombre;
                    document.getElementById('cDescripcion').value = datos.descripcion;

                    bootstrap.Modal.getOrCreateInstance(modalCrear).show();

                } else if (datos.accion === 'editar') {

                    document.getElementById('eId').value = datos.id;
                    document.getElementById('eNombre').value = datos.nombre;
                    document.getElementById('eDescripcion').value = datos.descripcion;

                    bootstrap.Modal.getOrCreateInstance(modalEditar).show();
                }

            })();
        </script>

    </body>
</html>
