package util;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.http.HttpServletRequest;

/**
 * Filtro de fechas de los listados internos (Pedidos, Ventas, Compras).
 *
 * Parámetros de la URL:
 *   rango=hoy | 7dias | mes        -> atajos (se calculan con la fecha de hoy)
 *   desde=2026-11-01&hasta=2026-11-27 -> rango personalizado (se puede dar solo uno de los dos)
 * Sin parámetros = sin filtro (todo el historial). Una fecha mal escrita no rompe nada: se ignora el
 * filtro y se muestra un aviso (getError()).
 *
 * Las fechas se envían a MySQL como texto "yyyy-MM-dd" (sin zona horaria) y el día "hasta" se incluye
 * completo (fecha < hasta + 1 día).
 */
public final class FiltroFechas {

    public static final String HOY = "hoy";
    public static final String ULTIMOS_7 = "7dias";
    public static final String MES = "mes";
    public static final String PERSONALIZADO = "personalizado";

    private static final DateTimeFormatter FORMATO = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    private final String rango;          // "" = sin filtro
    private final LocalDate desde;       // null = sin límite inferior
    private final LocalDate hasta;       // null = sin límite superior
    private final String error;          // null = todo bien

    private FiltroFechas(String rango, LocalDate desde, LocalDate hasta, String error) {
        this.rango = rango;
        this.desde = desde;
        this.hasta = hasta;
        this.error = error;
    }

    public static FiltroFechas de(HttpServletRequest request) {
        return de(request.getParameter("rango"), request.getParameter("desde"),
                request.getParameter("hasta"), LocalDate.now());
    }

    /** Versión que recibe "hoy" como dato (así se puede probar sin depender del reloj). */
    public static FiltroFechas de(String rango, String desde, String hasta, LocalDate hoy) {
        String r = limpiar(rango);
        if (HOY.equals(r)) {
            return new FiltroFechas(HOY, hoy, hoy, null);
        }
        if (ULTIMOS_7.equals(r)) {
            return new FiltroFechas(ULTIMOS_7, hoy.minusDays(6), hoy, null);
        }
        if (MES.equals(r)) {
            return new FiltroFechas(MES, hoy.withDayOfMonth(1), hoy, null);
        }

        String ds = limpiar(desde);
        String hs = limpiar(hasta);
        if (ds.isEmpty() && hs.isEmpty()) {
            return new FiltroFechas("", null, null, null);
        }
        LocalDate d = null;
        LocalDate h = null;
        try {
            if (!ds.isEmpty()) {
                d = LocalDate.parse(ds);
            }
            if (!hs.isEmpty()) {
                h = LocalDate.parse(hs);
            }
        } catch (DateTimeParseException e) {
            return new FiltroFechas("", null, null, "Fecha no válida. Elíjala desde el calendario.");
        }
        if (d != null && h != null && d.isAfter(h)) {
            return new FiltroFechas("", null, null, "La fecha «Desde» no puede ser posterior a «Hasta».");
        }
        return new FiltroFechas(PERSONALIZADO, d, h, null);
    }

    private static String limpiar(String s) {
        return s == null ? "" : s.trim();
    }

    // ---------------- Para la pantalla (JSP) ----------------
    public boolean isActivo() {
        return !rango.isEmpty();
    }

    public String getRango() {
        return rango;
    }

    public String getError() {
        return error;
    }

    /** "2026-11-27" o "" (para rellenar el campo de fecha). */
    public String getDesdeTexto() {
        return desde == null ? "" : desde.toString();
    }

    public String getHastaTexto() {
        return hasta == null ? "" : hasta.toString();
    }

    /** Texto para mostrar: "Hoy (27/11/2026)", "Del 01/11/2026 al 27/11/2026", etc. */
    public String getEtiqueta() {
        if (!isActivo()) {
            return "Todas las fechas";
        }
        String d = desde == null ? "" : desde.format(FORMATO);
        String h = hasta == null ? "" : hasta.format(FORMATO);
        switch (rango) {
            case HOY:
                return "Hoy (" + d + ")";
            case ULTIMOS_7:
                return "Últimos 7 días (" + d + " al " + h + ")";
            case MES:
                return "Este mes (" + d + " al " + h + ")";
            default:
                if (desde != null && hasta != null) {
                    return d.equals(h) ? "El " + d : "Del " + d + " al " + h;
                }
                return desde != null ? "Desde el " + d : "Hasta el " + h;
        }
    }

    /** Parámetros que identifican este filtro en un enlace (vacío si no hay filtro). */
    public Map<String, String> getParametros() {
        if (!isActivo()) {
            return Collections.emptyMap();
        }
        Map<String, String> m = new LinkedHashMap<>();
        m.put("rango", rango);
        if (PERSONALIZADO.equals(rango)) {
            if (desde != null) {
                m.put("desde", desde.toString());
            }
            if (hasta != null) {
                m.put("hasta", hasta.toString());
            }
        }
        return m;
    }

    /** "rango=7dias" o "rango=personalizado&desde=...&hasta=..." ("" si no hay filtro). Valores ya seguros. */
    public String consulta() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : getParametros().entrySet()) {
            sb.append(sb.length() == 0 ? "" : "&").append(e.getKey()).append('=').append(e.getValue());
        }
        return sb.toString();
    }

    // ---------------- Para los DAO (SQL) ----------------
    /** Límite inferior "yyyy-MM-dd" o null. */
    public String getDesdeSql() {
        return desde == null ? null : desde.toString();
    }

    /** Límite superior "yyyy-MM-dd" (se incluye el día completo) o null. */
    public String getHastaSql() {
        return hasta == null ? null : hasta.toString();
    }

    /**
     * Condiciones SQL de fecha para una columna DATETIME, con sus valores agregados a params.
     * Devuelve "" si no hay filtro; si hay, termina en espacio para poder seguir concatenando.
     * Ejemplo: condicionSql("p.fecha_pedido", "2026-11-01", "2026-11-27", params)
     *   -> "AND p.fecha_pedido >= ? AND p.fecha_pedido < DATE_ADD(?, INTERVAL 1 DAY) "
     */
    public static String condicionSql(String columna, String desde, String hasta, List<Object> params) {
        StringBuilder w = new StringBuilder();
        if (desde != null) {
            w.append("AND ").append(columna).append(" >= ? ");
            params.add(desde);
        }
        if (hasta != null) {
            w.append("AND ").append(columna).append(" < DATE_ADD(?, INTERVAL 1 DAY) ");
            params.add(hasta);
        }
        return w.toString();
    }
}
