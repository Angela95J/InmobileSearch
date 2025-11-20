import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../dominio/models/chat_mensaje_model.dart';

/// Widget para mostrar gráficos dinámicos según el tipo de datos
class GraficoDinamicoWidget extends StatelessWidget {
  final DatosGraficoModel datosGrafico;

  const GraficoDinamicoWidget({
    Key? key,
    required this.datosGrafico,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (datosGrafico.titulo != null)
          Text(
            datosGrafico.titulo!,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: _buildGrafico(),
        ),
        const SizedBox(height: 8),
        _buildLeyenda(),
      ],
    );
  }

  Widget _buildGrafico() {
    switch (datosGrafico.tipo) {
      case 'bar':
      case 'bar_horizontal':
        return _buildBarChart();
      case 'pie':
        return _buildPieChart();
      case 'line':
        return _buildLineChart();
      default:
        return _buildBarChart();
    }
  }

  Widget _buildBarChart() {
    if (datosGrafico.data.isEmpty) {
      return const Center(child: Text('Sin datos para mostrar'));
    }

    final maxY = datosGrafico.data
            .map((d) => d.value)
            .reduce((a, b) => a > b ? a : b) *
        1.2;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY > 0 ? maxY : 100,
        barGroups: datosGrafico.data.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.value,
                color: _getColor(entry.value.color),
                width: 20,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 &&
                    value.toInt() < datosGrafico.data.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      datosGrafico.data[value.toInt()].label,
                      style: const TextStyle(fontSize: 10),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value >= 1000
                      ? '\$${(value / 1000).toStringAsFixed(0)}k'
                      : '\$${value.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    if (datosGrafico.data.isEmpty) {
      return const Center(child: Text('Sin datos para mostrar'));
    }

    return PieChart(
      PieChartData(
        sections: datosGrafico.data.map((dato) {
          return PieChartSectionData(
            value: dato.value,
            title: '${dato.value.toStringAsFixed(0)}',
            color: _getColor(dato.color),
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
      ),
    );
  }

  Widget _buildLineChart() {
    if (datosGrafico.data.isEmpty) {
      return const Center(child: Text('Sin datos para mostrar'));
    }

    final maxY = datosGrafico.data
            .map((d) => d.value)
            .reduce((a, b) => a > b ? a : b) *
        1.2;

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: datosGrafico.data.asMap().entries.map((entry) {
              return FlSpot(entry.key.toDouble(), entry.value.value);
            }).toList(),
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withOpacity(0.2),
            ),
          ),
        ],
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 &&
                    value.toInt() < datosGrafico.data.length) {
                  final dato = datosGrafico.data[value.toInt()];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      dato.mesNombre ?? dato.label,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value >= 1000
                      ? '\$${(value / 1000).toStringAsFixed(0)}k'
                      : '\$${value.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
        maxY: maxY > 0 ? maxY : 100,
      ),
    );
  }

  Widget _buildLeyenda() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: datosGrafico.data.map((dato) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getColor(dato.color),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${dato.label}: ${_formatearValor(dato.value)}',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        );
      }).toList(),
    );
  }

  Color _getColor(String? colorName) {
    switch (colorName?.toLowerCase()) {
      case 'green':
        return Colors.green;
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'yellow':
        return Colors.yellow;
      case 'teal':
        return Colors.teal;
      case 'pink':
        return Colors.pink;
      default:
        return Colors.blue;
    }
  }

  String _formatearValor(double valor) {
    if (valor >= 1000) {
      return '\$${(valor / 1000).toStringAsFixed(1)}k';
    } else {
      return '\$${valor.toStringAsFixed(0)}';
    }
  }
}
