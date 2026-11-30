
<%--
    Document   : proveedores
    Descripción: Gestión de proveedores, búsqueda, paginación,
                 registro, edición y eliminación.
    Author     : Alex
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">

        <title>Proveedores | JD&amp;A Electro Speed</title>

        <jsp:include page="/WEB-INF/vistas/comunes/recursos.jsp"/>
        <link href="${ctx}/css/acceso.css" rel="stylesheet">
        <link href="${ctx}/css/estilos.css" rel="stylesheet" type="text/css"/>
    </head>

    <body>

        <%-- Menú de navegación interno --%>
        <jsp:include page="/WEB-INF/vistas/comunes/navbar-interno.jsp">
            <jsp:param name="activa" value="proveedores"/>
        </jsp:include>

        <main>

            <%-- Encabezado de la página --%>
            <div class="encabezado-pagina">
                <div class="container-fluid px-4 d-flex flex-wrap
                     justify-content-between align-items-center gap-3">

                    <div>
                        <h1>Gestión de Proveedores</h1>
                        <p>Administra los proveedores de ElectroSpeed.</p>
                    </div>

                    <%-- Abre el modal con el formulario vacío --%>
                    <button type="button"
                            class="btn btn-es"
                            data-bs-toggle="modal"
                            data-bs-target="#modalProveedor">

                        <i class="bi bi-plus-circle me-1"></i>
                        Nuevo proveedor
                    </button>

                </div>
            </div>

            <div class="container-fluid px-4 pb-5">

                <%-- Mensajes de confirmación de operaciones --%>
                <c:if test="${not empty ok}">
                    <div class="alert alert-success alert-dismissible fade show"
                         role="alert">

                        <i class="bi bi-check-circle me-1"></i>
                        <c:out value="${ok}"/>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="alert"
                                aria-label="Cerrar"></button>
                    </div>
                </c:if>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger alert-dismissible fade show"
                         role="alert">

                        <i class="bi bi-exclamation-triangle me-1"></i>
                        <c:out value="${error}"/>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="alert"
                                aria-label="Cerrar"></button>
                    </div>
                </c:if>

                <%-- Búsqueda y selección del tamaño de página --%>
                <div class="proveedores-filtros">

                    <form method="get"
                          action="${ctx}/interno/proveedores"
                          class="proveedores-busqueda">

                        <input type="search"
                               class="form-control"
                               name="buscar"
                               placeholder="Buscar por RUC o razón social"
                               value="<c:out value='${buscar}'/>"
                               aria-label="Buscar proveedor">

                        <%-- Mantiene el tamaño de página al buscar --%>
                        <input type="hidden"
                               name="tam"
                               value="${paginacion.tam}">

                        <button type="submit" class="btn btn-es">
                            <i class="bi bi-search me-1"></i>
                            Buscar
                        </button>

                        <a href="${ctx}/interno/proveedores"
                           class="btn btn-es-outline">
                            Limpiar
                        </a>

                    </form>

                </div>


                <%-- Tabla principal de proveedores --%>
                <div class="panel-es p-0">

                    <div class="table-responsive">


                        <%-- ==========================================
                             TABLA PARA COMPUTADORAS Y TABLETS
                             ========================================== --%>
                        <div class="proveedores-tabla-escritorio">

                            <table class="table table-hover align-middle mb-0 tabla-es tabla-fija">

                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>RUC</th>
                                        <th>Razón social</th>
                                        <th>Persona de Contacto</th>
                                        <th>Teléfono</th>
                                        <th>Correo</th>
                                        <th class="text-end">Acciones</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <%-- Recorre los proveedores de la página actual --%>
                                    <c:forEach var="p" items="${proveedores}">
                                        <tr>
                                            <td><c:out value="${p.idProveedor}"/></td>
                                            <td><c:out value="${p.ruc}"/></td>
                                            <td><c:out value="${p.razonSocial}"/></td>
                                            <td><c:out value="${p.personaContacto}"/></td>
                                            <td><c:out value="${p.telefono}"/></td>
                                            <td><c:out value="${p.correo}"/></td>

                                            <td class="text-end">
                                                <div class="proveedores-acciones">

                                                    <%-- Editar proveedor --%>
                                                    <a class="btn btn-sm btn-es-outline"
                                                       href="${ctx}/interno/proveedores?accion=editar&amp;id=${p.idProveedor}&amp;buscar=${buscar}&amp;tam=${paginacion.tam}&amp;pagina=${paginacion.pagina}">
                                                        <i class="bi bi-pencil"></i>
                                                        Editar
                                                    </a>

                                                    <%-- Formulario para eliminar proveedor --%>
                                                    <form method="post"
                                                          action="${ctx}/interno/proveedores"
                                                          id="form-eliminar-${p.idProveedor}-tabla">

                                                        <input type="hidden" name="csrf" value="${csrf}">
                                                        <input type="hidden" name="accion" value="eliminar">
                                                        <input type="hidden" name="idProveedor" value="${p.idProveedor}">

                                                        <button type="button"
                                                                class="btn btn-sm btn-danger"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#modalEliminar"
                                                                data-form-id="form-eliminar-${p.idProveedor}-tabla"
                                                                data-proveedor="<c:out value='${p.razonSocial}'/>">
                                                            <i class="bi bi-trash"></i>
                                                            Eliminar
                                                        </button>
                                                    </form>

                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>

                                    <%-- Mensaje cuando no existen resultados --%>
                                    <c:if test="${empty proveedores}">
                                        <tr>
                                            <td colspan="7" class="text-center text-secondary py-4">
                                                <i class="bi bi-inbox me-1"></i>
                                                No se encontraron proveedores.
                                            </td>
                                        </tr>
                                    </c:if>

                                </tbody>
                            </table>
                        </div>


                        <%-- ==========================================
                             TARJETAS DESPLEGABLES PARA CELULARES
                             ========================================== --%>
                        <div class="proveedores-lista-movil">

                            <c:forEach var="p" items="${proveedores}">

                                <%-- Cada proveedor se muestra como una tarjeta desplegable --%>
                                <details class="proveedor-card">

                                    <%-- Cabecera visible mientras la tarjeta está contraída --%>
                                    <summary class="proveedor-card-cabecera">

                                        <div class="proveedor-card-resumen">
                                            <strong>
                                                <c:out value="${p.razonSocial}"/>
                                            </strong>

                                            <span>
                                                RUC: <c:out value="${p.ruc}"/>
                                            </span>
                                        </div>

                                        <%-- Indicador visual para expandir o contraer --%>
                                        <i class="bi bi-chevron-down proveedor-card-icono"></i>

                                    </summary>

                                    <%-- Información completa del proveedor --%>
                                    <div class="proveedor-card-detalle">

                                        <div class="proveedor-card-campo">
                                            <span>ID</span>
                                            <strong><c:out value="${p.idProveedor}"/></strong>
                                        </div>

                                        <div class="proveedor-card-campo">
                                            <span>RUC</span>
                                            <strong><c:out value="${p.ruc}"/></strong>
                                        </div>

                                        <div class="proveedor-card-campo">
                                            <span>Razón social</span>
                                            <strong><c:out value="${p.razonSocial}"/></strong>
                                        </div>

                                        <div class="proveedor-card-campo">
                                            <span>Persona de contacto</span>
                                            <strong><c:out value="${p.personaContacto}"/></strong>
                                        </div>

                                        <div class="proveedor-card-campo">
                                            <span>Teléfono</span>
                                            <strong><c:out value="${p.telefono}"/></strong>
                                        </div>

                                        <div class="proveedor-card-campo">
                                            <span>Correo</span>
                                            <strong><c:out value="${p.correo}"/></strong>
                                        </div>

                                        <%-- Acciones disponibles para el proveedor --%>
                                        <div class="proveedor-card-acciones">

                                            <%-- Editar proveedor --%>
                                            <a class="btn btn-sm btn-es-outline"
                                               href="${ctx}/interno/proveedores?accion=editar&amp;id=${p.idProveedor}&amp;buscar=${buscar}&amp;tam=${paginacion.tam}&amp;pagina=${paginacion.pagina}">
                                                <i class="bi bi-pencil"></i>
                                                Editar
                                            </a>

                                            <%-- Formulario independiente para eliminar desde móvil --%>
                                            <form method="post"
                                                  action="${ctx}/interno/proveedores"
                                                  id="form-eliminar-${p.idProveedor}-movil">

                                                <input type="hidden" name="csrf" value="${csrf}">
                                                <input type="hidden" name="accion" value="eliminar">
                                                <input type="hidden" name="idProveedor" value="${p.idProveedor}">

                                                <button type="button"
                                                        class="btn btn-sm btn-danger"
                                                        data-bs-toggle="modal"
                                                        data-bs-target="#modalEliminar"
                                                        data-form-id="form-eliminar-${p.idProveedor}-movil"
                                                        data-proveedor="<c:out value='${p.razonSocial}'/>">
                                                    <i class="bi bi-trash"></i>
                                                    Eliminar
                                                </button>
                                            </form>

                                        </div>

                                    </div>

                                </details>

                            </c:forEach>

                            <%-- Mensaje cuando no existen proveedores --%>
                            <c:if test="${empty proveedores}">
                                <div class="text-center text-secondary py-4">
                                    <i class="bi bi-inbox me-1"></i>
                                    No se encontraron proveedores.
                                </div>
                            </c:if>

                        </div>

                    </div>

                    <%-- Barra inferior: selector y navegación de páginas --%>
                    <div class="proveedores-paginacion">

                        <%-- Información de registros mostrados --%>
                        <div class="proveedores-info">
                            Mostrando
                            <strong>${paginacion.desde}</strong>
                            -
                            <strong>${paginacion.hasta}</strong>
                            de
                            <strong>${paginacion.total}</strong>
                            proveedores
                        </div>

                        <%-- Selector de cantidad de registros por página --%>
                        <div class="proveedores-tamano">
                            <label for="tam">Mostrar</label>

                            <select id="tam"
                                    name="tam"
                                    class="form-select form-select-sm"
                                    onchange="cambiarTamano(this.value)">
                                <option value="10" ${paginacion.tam == 10 ? 'selected' : ''}>10</option>
                                <option value="25" ${paginacion.tam == 25 ? 'selected' : ''}>25</option>
                                <option value="50" ${paginacion.tam == 50 ? 'selected' : ''}>50</option>
                            </select>

                            <span>registros</span>
                        </div>

                        <%-- Navegación entre páginas --%>
                        <nav aria-label="Paginación de proveedores">
                            <ul class="pagination pagination-sm mb-0">

                                <%-- Página anterior --%>
                                <li class="page-item ${paginacion.pagina <= 1 ? 'disabled' : ''}">
                                    <c:url var="urlAnterior" value="/interno/proveedores">
                                        <c:param name="buscar" value="${buscar}"/>
                                        <c:param name="tam" value="${paginacion.tam}"/>
                                        <c:param name="pagina" value="${paginacion.pagina - 1}"/>
                                    </c:url>

                                    <a class="page-link" href="${urlAnterior}">
                                        <i class="bi bi-chevron-left"></i>
                                    </a>
                                </li>

                                <%-- Números de página --%>
                                <c:forEach begin="1" end="${paginacion.totalPaginas}" var="num">
                                    <li class="page-item ${num == paginacion.pagina ? 'active' : ''}">
                                        <c:url var="urlPagina" value="/interno/proveedores">
                                            <c:param name="buscar" value="${buscar}"/>
                                            <c:param name="tam" value="${paginacion.tam}"/>
                                            <c:param name="pagina" value="${num}"/>
                                        </c:url>

                                        <a class="page-link" href="${urlPagina}">
                                            ${num}
                                        </a>
                                    </li>
                                </c:forEach>

                                <%-- Página siguiente --%>
                                <li class="page-item ${paginacion.pagina >= paginacion.totalPaginas ? 'disabled' : ''}">
                                    <c:url var="urlSiguiente" value="/interno/proveedores">
                                        <c:param name="buscar" value="${buscar}"/>
                                        <c:param name="tam" value="${paginacion.tam}"/>
                                        <c:param name="pagina" value="${paginacion.pagina + 1}"/>
                                    </c:url>

                                    <a class="page-link" href="${urlSiguiente}">
                                        <i class="bi bi-chevron-right"></i>
                                    </a>
                                </li>

                            </ul>
                        </nav>

                    </div> <%-- Cierra la barra inferior de paginación --%>

                </div> <%-- Cierra el panel de proveedores --%>

            </div> <%-- Cierra el container-fluid principal --%>

        </main>

        <%-- Pie de página del sistema --%>
        <jsp:include page="/WEB-INF/vistas/comunes/pie-interno.jsp"/>


        <%-- =========================================================
             MODAL PARA REGISTRAR Y EDITAR PROVEEDORES
             Se utiliza el mismo formulario para ambas operaciones.
             ========================================================= --%>

        <div class="modal fade"
             id="modalProveedor"
             tabindex="-1"
             aria-labelledby="modalProveedorTitulo"
             aria-hidden="true">

            <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable">

                <div class="modal-content">

                    <div class="modal-header">

                        <h5 class="modal-title" id="modalProveedorTitulo">

                            <c:choose>
                                <c:when test="${not empty proveedor}">
                                    <i class="bi bi-pencil-square me-2"></i>
                                    Editar proveedor
                                </c:when>

                                <c:otherwise>
                                    <i class="bi bi-building-add me-2"></i>
                                    Registrar nuevo proveedor
                                </c:otherwise>
                            </c:choose>

                        </h5>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="modal"
                                aria-label="Cerrar"></button>

                    </div>

                    <form method="post"
                          action="${ctx}/interno/proveedores">

                        <div class="modal-body">

                            <%-- Protección CSRF y acción que ejecutará el servlet --%>
                            <input type="hidden"
                                   name="csrf"
                                   value="${csrf}">

                            <input type="hidden"
                                   name="accion"
                                   value="${empty proveedor ? 'registrar' : 'actualizar'}">

                            <%-- El ID solo se envía cuando se está editando --%>
                            <c:if test="${not empty proveedor}">
                                <input type="hidden"
                                       name="idProveedor"
                                       value="${proveedor.idProveedor}">
                            </c:if>

                            <div class="row g-3">

                                <div class="col-md-6">
                                    <label for="rucProveedor" class="form-label">
                                        RUC <span class="text-danger">*</span>
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="rucProveedor"
                                           name="ruc"
                                           maxlength="11"
                                           pattern="[0-9]{11}"
                                           inputmode="numeric"
                                           placeholder="Ingrese 11 dígitos"
                                           required
                                           value="<c:out value='${proveedor.ruc}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="razonSocial" class="form-label">
                                        Razón social <span class="text-danger">*</span>
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="razonSocial"
                                           name="razonSocial"
                                           maxlength="120"
                                           required
                                           value="<c:out value='${proveedor.razonSocial}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="nombreComercial" class="form-label">
                                        Nombre de comercial
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="nombreComercial"
                                           name="nombreComercial"
                                           maxlength="120"
                                           value="<c:out value='${proveedor.nombreComercial}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="direccionProveedor" class="form-label">
                                        Dirección
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="direccionProveedor"
                                           name="direccion"
                                           maxlength="200"
                                           value="<c:out value='${proveedor.direccion}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="personaContacto" class="form-label">
                                        Persona de contacto
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="personaContacto"
                                           name="personaContacto"
                                           maxlength="100"
                                           value="<c:out value='${proveedor.personaContacto}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="telefonoProveedor" class="form-label">
                                        Teléfono
                                    </label>

                                    <input type="tel"
                                           class="form-control"
                                           id="telefonoProveedor"
                                           name="telefono"
                                           maxlength="20"
                                           value="<c:out value='${proveedor.telefono}'/>">
                                </div>

                                <div class="col-md-6">
                                    <label for="correoProveedor" class="form-label">
                                        Correo electrónico
                                    </label>

                                    <input type="email"
                                           class="form-control"
                                           id="correoProveedor"
                                           name="correo"
                                           maxlength="120"
                                           value="<c:out value='${proveedor.correo}'/>">
                                </div>

                            </div>

                        </div>

                        <div class="modal-footer">

                            <button type="button"
                                    class="btn btn-es-outline"
                                    data-bs-dismiss="modal">
                                Cancelar
                            </button>

                            <button type="submit" class="btn btn-es">

                                <c:choose>
                                    <c:when test="${not empty proveedor}">
                                        <i class="bi bi-save me-1"></i>
                                        Guardar cambios
                                    </c:when>

                                    <c:otherwise>
                                        <i class="bi bi-plus-circle me-1"></i>
                                        Registrar proveedor
                                    </c:otherwise>
                                </c:choose>

                            </button>

                        </div>

                    </form>

                </div>
            </div>
        </div>


        <%-- =========================================================
             MODAL DE CONFIRMACIÓN PARA ELIMINAR PROVEEDORES
             ========================================================= --%>

        <div class="modal fade"
             id="modalEliminar"
             tabindex="-1"
             aria-labelledby="modalEliminarTitulo"
             aria-hidden="true">

            <div class="modal-dialog modal-dialog-centered">

                <div class="modal-content">

                    <div class="modal-header">

                        <h5 class="modal-title" id="modalEliminarTitulo">
                            <i class="bi bi-exclamation-triangle text-danger me-2"></i>
                            Eliminar proveedor
                        </h5>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="modal"
                                aria-label="Cerrar"></button>

                    </div>

                    <div class="modal-body">

                        <p>
                            ¿Estás seguro de eliminar al proveedor
                            <strong id="nombreProveedorEliminar"></strong>?
                        </p>

                        <p class="text-danger mb-0">
                            Esta acción no se puede deshacer.
                        </p>

                    </div>

                    <div class="modal-footer">

                        <button type="button"
                                class="btn btn-es-outline"
                                data-bs-dismiss="modal">
                            Cancelar
                        </button>

                        <button type="button"
                                class="btn btn-danger"
                                id="confirmarEliminar">

                            <i class="bi bi-trash me-1"></i>
                            Sí, eliminar
                        </button>

                    </div>

                </div>
            </div>
        </div>


        <script>
            /* =========================================================
             CONFIRMACIÓN DE ELIMINACIÓN
             Obtiene el formulario correspondiente al proveedor elegido.
             ========================================================= */

            const modalEliminar = document.getElementById('modalEliminar');

            modalEliminar.addEventListener('show.bs.modal', function (event) {

                // Botón que abrió el modal
                const boton = event.relatedTarget;

                // Recupera el ID del formulario y el nombre del proveedor
                const formularioId = boton.getAttribute('data-form-id');
                const nombre = boton.getAttribute('data-proveedor');

                document.getElementById(
                        'nombreProveedorEliminar'
                        ).textContent = nombre;

                // Asigna la acción al botón de confirmación
                document.getElementById(
                        'confirmarEliminar'
                        ).onclick = function () {

                    const formulario = document.getElementById(formularioId);

                    if (formulario) {
                        formulario.submit();
                    }
                };
            });


            /* =========================================================
             APERTURA AUTOMÁTICA DEL MODAL DE EDICIÓN
             Si el servlet cargó un proveedor, abre el modal con sus datos.
             ========================================================= */

            document.addEventListener('DOMContentLoaded', function () {

                const modoEdicion = ${not empty proveedor};

                if (modoEdicion) {

                    const elementoModal = document.getElementById('modalProveedor');

                    const modal = new bootstrap.Modal(elementoModal);

                    modal.show();
                }
            });


            /* =========================================================
             VALIDACIÓN VISUAL DEL RUC
             Permite ingresar únicamente números y hasta 11 dígitos.
             ========================================================= */

            const campoRuc = document.getElementById('rucProveedor');

            campoRuc.addEventListener('input', function () {

                // Elimina caracteres que no sean números
                this.value = this.value.replace(/\D/g, '').slice(0, 11);
            });
            // Cambia la cantidad de proveedores mostrados por página.
            function cambiarTamano(tamano) {
                const url = new URL(window.location.href);

                url.searchParams.set("tam", tamano);
                url.searchParams.set("pagina", "1");

                window.location.href = url.toString();
            }
        </script>

    </body>
</html>
