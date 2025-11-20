import 'package:flutter/material.dart';

/// Widget con sugerencias de preguntas para iniciar el chat
class SugerenciasInicioWidget extends StatelessWidget {
  final Function(String) onSugerenciaSeleccionada;

  const SugerenciasInicioWidget({
    Key? key,
    required this.onSugerenciaSeleccionada,
  }) : super(key: key);

  static const List<Map<String, dynamic>> sugerencias = [
    {
      'icono': Icons.attach_money,
      'titulo': 'Ingresos del mes',
      'pregunta': '¿Cuáles fueron mis ingresos de este mes?',
      'color': Colors.green,
      'categoria': 'reportes',
    },
    {
      'icono': Icons.home,
      'titulo': 'Estado de ocupación',
      'pregunta': '¿Qué propiedades tengo desocupadas?',
      'color': Colors.blue,
      'categoria': 'reportes',
    },
    {
      'icono': Icons.warning_amber,
      'titulo': 'Análisis de morosidad',
      'pregunta': '¿Tengo pagos atrasados?',
      'color': Colors.orange,
      'categoria': 'reportes',
    },
    {
      'icono': Icons.assessment,
      'titulo': 'Reporte completo',
      'pregunta': 'Dame un reporte general de mi negocio',
      'color': Colors.purple,
      'categoria': 'reportes',
    },
    {
      'icono': Icons.trending_up,
      'titulo': 'Tendencias',
      'pregunta': 'Muéstrame la evolución de mis ingresos en los últimos 6 meses',
      'color': Colors.teal,
      'categoria': 'reportes',
    },
    {
      'icono': Icons.star,
      'titulo': 'Mejores propiedades',
      'pregunta': '¿Cuál es mi propiedad más rentable?',
      'color': Colors.amber,
      'categoria': 'reportes',
    },
  ];

  static const List<Map<String, dynamic>> sugerenciasML = [
    {
      'icono': Icons.auto_graph,
      'titulo': 'Predicción de ingresos',
      'pregunta': '¿Cuánto ingresaré en los próximos 3 meses?',
      'color': Colors.deepPurple,
      'categoria': 'ml',
    },
    {
      'icono': Icons.calendar_month,
      'titulo': 'Proyección semestral',
      'pregunta': 'Predice mis ingresos para los próximos 6 meses',
      'color': Colors.indigo,
      'categoria': 'ml',
    },
    {
      'icono': Icons.insights,
      'titulo': 'Análisis predictivo',
      'pregunta': 'Analiza y predice el comportamiento de mis ingresos',
      'color': Colors.deepOrange,
      'categoria': 'ml',
    },
    {
      'icono': Icons.show_chart,
      'titulo': 'Tendencia futura',
      'pregunta': '¿Qué tendencia tendrán mis ingresos en el futuro cercano?',
      'color': Colors.pink,
      'categoria': 'ml',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.smart_toy,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Asistente de Reportes IA',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pregúntame sobre tus propiedades en lenguaje natural',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),

            // Sección de Reportes
            const Text(
              'Reportes y Análisis:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: sugerencias.length,
              itemBuilder: (context, index) {
                final sugerencia = sugerencias[index];
                return _buildSugerenciaCard(
                  context,
                  sugerencia['icono'],
                  sugerencia['titulo'],
                  sugerencia['pregunta'],
                  sugerencia['color'],
                );
              },
            ),

            const SizedBox(height: 32),

            // Sección de Pronósticos ML
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.psychology, color: Colors.deepPurple, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Pronósticos con IA:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: sugerenciasML.length,
              itemBuilder: (context, index) {
                final sugerencia = sugerenciasML[index];
                return _buildSugerenciaCard(
                  context,
                  sugerencia['icono'],
                  sugerencia['titulo'],
                  sugerencia['pregunta'],
                  sugerencia['color'],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSugerenciaCard(
    BuildContext context,
    IconData icono,
    String titulo,
    String pregunta,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => onSugerenciaSeleccionada(pregunta),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
