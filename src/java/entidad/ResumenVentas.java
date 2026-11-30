
package entidad;

import java.math.BigDecimal;

/**
 * Contiene los indicadores generales del reporte de ventas
 * y ganancias de Electro Speed.
 */
public class ResumenVentas {

    private int ventasRegistradas;
    private int ventasAnuladas;
    private int unidadesVendidas;

    private BigDecimal ingresos = BigDecimal.ZERO;
    private BigDecimal costoVentas = BigDecimal.ZERO;
    private BigDecimal gananciaBruta = BigDecimal.ZERO;

    public ResumenVentas() {
    }

    public int getVentasRegistradas() {
        return ventasRegistradas;
    }

    public void setVentasRegistradas(int ventasRegistradas) {
        this.ventasRegistradas = ventasRegistradas;
    }

    public int getVentasAnuladas() {
        return ventasAnuladas;
    }

    public void setVentasAnuladas(int ventasAnuladas) {
        this.ventasAnuladas = ventasAnuladas;
    }

    public int getUnidadesVendidas() {
        return unidadesVendidas;
    }

    public void setUnidadesVendidas(int unidadesVendidas) {
        this.unidadesVendidas = unidadesVendidas;
    }

    public BigDecimal getIngresos() {
        return ingresos;
    }

    public void setIngresos(BigDecimal ingresos) {
        this.ingresos = ingresos;
    }

    public BigDecimal getCostoVentas() {
        return costoVentas;
    }

    public void setCostoVentas(BigDecimal costoVentas) {
        this.costoVentas = costoVentas;
    }

    public BigDecimal getGananciaBruta() {
        return gananciaBruta;
    }

    public void setGananciaBruta(BigDecimal gananciaBruta) {
        this.gananciaBruta = gananciaBruta;
    }
}
