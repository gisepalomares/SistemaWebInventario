
package entidad;

import java.math.BigDecimal;

/**
 * Almacena los indicadores generales del inventario.
 */
public class ResumenInventario {

    private int totalProductos;
    private int unidadesStock;
    private int productosStockBajo;
    private BigDecimal valorInventario;

    public ResumenInventario() {
        this.valorInventario = BigDecimal.ZERO;
    }

    public int getTotalProductos() {
        return totalProductos;
    }

    public void setTotalProductos(int totalProductos) {
        this.totalProductos = totalProductos;
    }

    public int getUnidadesStock() {
        return unidadesStock;
    }

    public void setUnidadesStock(int unidadesStock) {
        this.unidadesStock = unidadesStock;
    }

    public int getProductosStockBajo() {
        return productosStockBajo;
    }

    public void setProductosStockBajo(int productosStockBajo) {
        this.productosStockBajo = productosStockBajo;
    }

    public BigDecimal getValorInventario() {
        return valorInventario;
    }

    public void setValorInventario(BigDecimal valorInventario) {
        this.valorInventario = valorInventario;
    }
}
