import 'package:flutter/material.dart';

class MapaHeatmapLegendWidget extends StatelessWidget {
  final double minPrice;
  final double maxPrice;
  final double avgPrice;

  const MapaHeatmapLegendWidget({
    Key? key,
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(12),
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: const [
                Icon(Icons.gradient, size: 16, color: Color(0xFF2E7D32)),
                SizedBox(width: 8),
                Text(
                  'Mapa de Calor - Precios',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Gradiente de colores
            Container(
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF4CAF50), // Verde - Barato
                    Color(0xFFFFEB3B), // Amarillo - Medio
                    Color(0xFFFF9800), // Naranja - Medio-Alto
                    Color(0xFFF44336), // Rojo - Caro
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Etiquetas min/max
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${minPrice.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${maxPrice.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Estadísticas
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  _buildStatRow('Mínimo:', '\$${minPrice.toStringAsFixed(2)}', Colors.green),
                  const SizedBox(height: 4),
                  _buildStatRow('Promedio:', '\$${avgPrice.toStringAsFixed(2)}', Colors.orange),
                  const SizedBox(height: 4),
                  _buildStatRow('Máximo:', '\$${maxPrice.toStringAsFixed(2)}', Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Nota informativa
            Text(
              'Los círculos muestran la densidad de precios en el área',
              style: TextStyle(
                fontSize: 9,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
