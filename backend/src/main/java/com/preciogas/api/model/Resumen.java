package com.preciogas.api.model;

import java.time.LocalDate;
import java.util.List;

/**
 * Respuesta de GET /resumen. Los campos numéricos son null si no hay datos
 * (por ejemplo, ninguna estación en el radio o aún no registro mi precio).
 * historial: promedio de la zona por día de los últimos 7 días con datos (vacío si no hay).
 */
public record Resumen(
        String combustible,
        Double promedio,
        Double minimo,
        Double maximo,
        Double miPrecio,
        Double diferencia,
        int estaciones,
        List<Punto> historial) {

    /** Promedio de la zona en un día. */
    public record Punto(LocalDate fecha, double promedio) {
    }
}
