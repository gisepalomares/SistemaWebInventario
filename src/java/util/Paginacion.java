package util;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import javax.servlet.http.HttpServletRequest;

/**
 * Paginación de los listados internos. Parámetros de la URL: pagina (desde 1) y
 * tam (10, 25 o 50). Se crea DESPUÉS de contar los registros: corrige la página
 * si se pasó del final (por ejemplo, al atender el último registro de la última
 * página) y calcula el rango "Mostrando 11-20 de 57".
 */
public final class Paginacion {

    public static final int TAM_POR_DEFECTO = 10;
    public static final List<Integer> TAMANOS = Collections.unmodifiableList(Arrays.asList(10, 25, 50));

    private final int pagina;
    private final int tam;
    private final int total;
    private final int totalPaginas;

    private Paginacion(int pagina, int tam, int total) {
        this.tam = tam;
        this.total = total;
        this.totalPaginas = Math.max(1, (total + tam - 1) / tam);
        this.pagina = Math.max(1, Math.min(pagina, totalPaginas));
    }

    /**
     * Paginación de la URL actual para un total ya contado.
     */
    public static Paginacion de(HttpServletRequest request, int total) {
        return new Paginacion(paginaPedida(request.getParameter("pagina")),
                tamanoValido(request.getParameter("tam")), Math.max(0, total));
    }

    /**
     * Para cuando falló la consulta: página 1 sin registros.
     */
    public static Paginacion vacia(HttpServletRequest request) {
        return new Paginacion(1, tamanoValido(request.getParameter("tam")), 0);
    }

    /**
     * Solo 10, 25 o 50 por página; cualquier otro valor usa el predeterminado.
     */
    public static int tamanoValido(String valor) {
        Integer t = entero(valor);
        return (t != null && TAMANOS.contains(t)) ? t : TAM_POR_DEFECTO;
    }

    /**
     * Página pedida (mínimo 1; un valor raro significa la primera).
     */
    public static int paginaPedida(String valor) {
        Integer p = entero(valor);
        return (p == null || p < 1) ? 1 : p;
    }

    private static Integer entero(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return null;
        }
        try {
            return Integer.valueOf(valor.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public int getPagina() {
        return pagina;
    }

    public int getTam() {
        return tam;
    }

    public int getTotal() {
        return total;
    }

    public int getTotalPaginas() {
        return totalPaginas;
    }

    /**
     * Cuántos registros se saltan en la consulta (LIMIT tam OFFSET
     * desplazamiento).
     */
    public int getDesplazamiento() {
        return (pagina - 1) * tam;
    }

    /**
     * Número (desde 1) del primer registro mostrado; 0 si no hay ninguno.
     */
    public int getDesde() {
        return total == 0 ? 0 : getDesplazamiento() + 1;
    }

    public int getHasta() {
        return Math.min(getDesplazamiento() + tam, total);
    }

    // ---------------- Enlaces que conservan el estado del listado ----------------
    /**
     * Conserva filtros, tamaño y página de la URL actual. Se utiliza para
     * volver al listado después de una acción.
     */
    public static String consultaDe(HttpServletRequest request) {
        List<String> partes = new ArrayList<>();

        String fechas = FiltroFechas.de(request).consulta();
        if (!fechas.isEmpty()) {
            partes.add(fechas);
        }

        agregarFiltro(partes, "proveedor", request.getParameter("proveedor"));
        agregarFiltro(partes, "ruc", request.getParameter("ruc"));
        agregarFiltro(partes, "producto", request.getParameter("producto"));

        agregarFiltro(partes, "busqueda", request.getParameter("busqueda"));
        agregarFiltro(partes, "estado", request.getParameter("estado"));

        int t = tamanoValido(request.getParameter("tam"));
        if (t != TAM_POR_DEFECTO) {
            partes.add("tam=" + t);
        }

        int p = paginaPedida(request.getParameter("pagina"));
        if (p > 1) {
            partes.add("pagina=" + p);
        }

        return String.join("&", partes);
    }

    /**
     * Añade un filtro a la consulta si tiene contenido.
     */
    private static void agregarFiltro(List<String> partes, String nombre, String valor) {
        if (valor != null && !valor.trim().isEmpty()) {
            partes.add(nombre + "=" + java.net.URLEncoder.encode(valor.trim(),
                    java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    /**
     * Enlaces HTML que conservan todos los filtros.
     */
    public static String extraHtml(FiltroFechas filtro, Paginacion pag,
            String proveedor, String ruc, String producto) {

        String c = consulta(filtro, pag, proveedor, ruc, producto);
        return c.isEmpty() ? "" : "&amp;" + c.replace("&", "&amp;");
    }

    /**
     * URL para volver al listado conservando todos los filtros.
     */
    public static String volverHtml(FiltroFechas filtro, Paginacion pag,
            String proveedor, String ruc, String producto) {

        String c = consulta(filtro, pag, proveedor, ruc, producto);
        return c.isEmpty() ? "" : "?" + c.replace("&", "&amp;");
    }

    private static String consulta(FiltroFechas filtro, Paginacion pag,
            String proveedor, String ruc, String producto) {

        List<String> partes = new ArrayList<>();

        if (!filtro.consulta().isEmpty()) {
            partes.add(filtro.consulta());
        }

        agregarFiltro(partes, "proveedor", proveedor);
        agregarFiltro(partes, "ruc", ruc);
        agregarFiltro(partes, "producto", producto);

        if (pag.tam != TAM_POR_DEFECTO) {
            partes.add("tam=" + pag.tam);
        }

        if (pag.pagina > 1) {
            partes.add("pagina=" + pag.pagina);
        }

        return String.join("&", partes);

    }

    /**
     * Enlaces HTML para el listado de ventas. Conserva fechas, búsqueda,
     * estado, tamaño y página.
     */
    public static String extraHtmlVentas(
            FiltroFechas filtro,
            Paginacion pag,
            String busqueda,
            String tipoBusqueda,
            String estado) {

        String c = consultaVentas(
                filtro, pag, busqueda, tipoBusqueda, estado
        );

        return c.isEmpty() ? "" : "&amp;" + c.replace("&", "&amp;");
    }

    /**
     * URL para volver al historial de ventas conservando sus filtros.
     */
    public static String volverHtmlVentas(
        FiltroFechas filtro,
        Paginacion pag,
        String busqueda,
        String tipoBusqueda,
        String estado) {

    String c = consultaVentas(
            filtro, pag, busqueda, tipoBusqueda, estado
    );

    return c.isEmpty() ? "" : "?" + c.replace("&", "&amp;");
}

    /**
     * Construye la consulta del historial de ventas.
     */
    private static String consultaVentas(
            FiltroFechas filtro,
            Paginacion pag,
            String busqueda,
            String tipoBusqueda,
            String estado) {

        List<String> partes = new ArrayList<>();

        if (!filtro.consulta().isEmpty()) {
            partes.add(filtro.consulta());
        }

        agregarFiltro(partes, "busqueda", busqueda);
        agregarFiltro(partes, "tipoBusqueda", tipoBusqueda);
        agregarFiltro(partes, "estado", estado);

        if (pag.tam != TAM_POR_DEFECTO) {
            partes.add("tam=" + pag.tam);
        }

        if (pag.pagina > 1) {
            partes.add("pagina=" + pag.pagina);
        }

        return String.join("&", partes);
    }

}
