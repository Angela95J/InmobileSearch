import 'package:flutter/material.dart';

/// Constantes de colores para la aplicación de alquileres inteligentes
/// Esquema de color verde profesional
class AppColors {
  // Colores primarios - Verde
  static const Color primary = Color(0xFF2E7D32); // Verde oscuro profesional
  static const Color primaryLight = Color(0xFF66BB6A); // Verde claro
  static const Color primaryDark = Color(0xFF1B5E20); // Verde muy oscuro

  // Colores secundarios
  static const Color secondary = Color(0xFF66BB6A); // Verde claro complementario
  static const Color secondaryLight = Color(0xFF81C784);

  // Colores de estado
  static const Color success = Color(0xFF4CAF50); // Verde éxito
  static const Color warning = Color(0xFFFF9800); // Naranja advertencia
  static const Color error = Color(0xFFF44336); // Rojo error
  static const Color info = Color(0xFF2196F3); // Azul información

  // Colores de estado de solicitudes/contratos
  static const Color statusPending = Color(0xFFFF9800); // Naranja para pendiente
  static const Color statusApproved = Color(0xFF4CAF50); // Verde para aprobado
  static const Color statusActive = Color(0xFF2E7D32); // Verde oscuro para activo
  static const Color statusRejected = Color(0xFFF44336); // Rojo para rechazado
  static const Color statusCompleted = Color(0xFF757575); // Gris para completado

  // Colores de fondo para estados
  static const Color pendingBackground = Color(0xFFFFF3E0); // Naranja claro
  static const Color approvedBackground = Color(0xFFE8F5E9); // Verde claro
  static const Color activeBackground = Color(0xFFE8F5E9); // Verde claro

  // Bordes para estados
  static const Color pendingBorder = Color(0xFFFFE0B2); // Naranja claro
  static const Color approvedBorder = Color(0xFFC8E6C9); // Verde claro

  // Colores de texto
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFFFFFFF);

  // Colores de iconos
  static const Color iconPrimary = primary;
  static const Color iconSecondary = Color(0xFF757575);
  static const Color iconLight = Color(0xFFFFFFFF);

  // Colores de fondo
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);

  // Prevenir instanciación
  AppColors._();
}
