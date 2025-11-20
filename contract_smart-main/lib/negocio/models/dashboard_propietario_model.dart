class DashboardPropietarioModel {
  final ResumenModel resumen;
  final List<IngresoMensualModel> ingresosMensuales;
  final OcupacionModel ocupacion;
  final List<PagoRecienteModel> pagosRecientes;
  final ContratosActivosModel contratosActivos;
  final SolicitudesPendientesModel solicitudesPendientes;
  final List<IngresoPorPropiedadModel> ingresosPorPropiedad;
  final String timestamp;

  DashboardPropietarioModel({
    required this.resumen,
    required this.ingresosMensuales,
    required this.ocupacion,
    required this.pagosRecientes,
    required this.contratosActivos,
    required this.solicitudesPendientes,
    required this.ingresosPorPropiedad,
    required this.timestamp,
  });

  factory DashboardPropietarioModel.fromJson(Map<String, dynamic> json) {
    return DashboardPropietarioModel(
      resumen: ResumenModel.fromJson(json['resumen'] ?? {}),
      ingresosMensuales: (json['ingresos_mensuales'] as List? ?? [])
          .map((e) => IngresoMensualModel.fromJson(e))
          .toList(),
      ocupacion: OcupacionModel.fromJson(json['ocupacion'] ?? {}),
      pagosRecientes: (json['pagos_recientes'] as List? ?? [])
          .map((e) => PagoRecienteModel.fromJson(e))
          .toList(),
      contratosActivos: ContratosActivosModel.fromJson(json['contratos_activos'] ?? {}),
      solicitudesPendientes: SolicitudesPendientesModel.fromJson(json['solicitudes_pendientes'] ?? {}),
      ingresosPorPropiedad: (json['ingresos_por_propiedad'] as List? ?? [])
          .map((e) => IngresoPorPropiedadModel.fromJson(e))
          .toList(),
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class ResumenModel {
  final int totalInmuebles;
  final int inmueblesOcupados;
  final int inmueblesDisponibles;
  final double tasaOcupacion;
  final int contratosActivos;
  final int solicitudesPendientes;
  final double ingresosMesActual;
  final double ingresosMesAnterior;
  final double cambioIngresosPorcentaje;
  final String tendenciaIngresos;

  ResumenModel({
    required this.totalInmuebles,
    required this.inmueblesOcupados,
    required this.inmueblesDisponibles,
    required this.tasaOcupacion,
    required this.contratosActivos,
    required this.solicitudesPendientes,
    required this.ingresosMesActual,
    required this.ingresosMesAnterior,
    required this.cambioIngresosPorcentaje,
    required this.tendenciaIngresos,
  });

  factory ResumenModel.fromJson(Map<String, dynamic> json) {
    return ResumenModel(
      totalInmuebles: json['total_inmuebles'] ?? 0,
      inmueblesOcupados: json['inmuebles_ocupados'] ?? 0,
      inmueblesDisponibles: json['inmuebles_disponibles'] ?? 0,
      tasaOcupacion: (json['tasa_ocupacion'] ?? 0).toDouble(),
      contratosActivos: json['contratos_activos'] ?? 0,
      solicitudesPendientes: json['solicitudes_pendientes'] ?? 0,
      ingresosMesActual: (json['ingresos_mes_actual'] ?? 0).toDouble(),
      ingresosMesAnterior: (json['ingresos_mes_anterior'] ?? 0).toDouble(),
      cambioIngresosPorcentaje: (json['cambio_ingresos_porcentaje'] ?? 0).toDouble(),
      tendenciaIngresos: json['tendencia_ingresos'] ?? 'estable',
    );
  }
}

class IngresoMensualModel {
  final String mes;
  final String mesNumero;
  final double ingresos;

  IngresoMensualModel({
    required this.mes,
    required this.mesNumero,
    required this.ingresos,
  });

  factory IngresoMensualModel.fromJson(Map<String, dynamic> json) {
    return IngresoMensualModel(
      mes: json['mes'] ?? '',
      mesNumero: json['mes_numero'] ?? '',
      ingresos: (json['ingresos'] ?? 0).toDouble(),
    );
  }
}

class OcupacionModel {
  final int total;
  final int ocupados;
  final int disponibles;
  final double porcentajeOcupacion;

  OcupacionModel({
    required this.total,
    required this.ocupados,
    required this.disponibles,
    required this.porcentajeOcupacion,
  });

  factory OcupacionModel.fromJson(Map<String, dynamic> json) {
    return OcupacionModel(
      total: json['total'] ?? 0,
      ocupados: json['ocupados'] ?? 0,
      disponibles: json['disponibles'] ?? 0,
      porcentajeOcupacion: (json['porcentaje_ocupacion'] ?? 0).toDouble(),
    );
  }
}

class PagoRecienteModel {
  final int id;
  final double monto;
  final String fecha;
  final String estado;
  final String inmueble;
  final int diasDesdePago;

  PagoRecienteModel({
    required this.id,
    required this.monto,
    required this.fecha,
    required this.estado,
    required this.inmueble,
    required this.diasDesdePago,
  });

  factory PagoRecienteModel.fromJson(Map<String, dynamic> json) {
    return PagoRecienteModel(
      id: json['id'] ?? 0,
      monto: (json['monto'] ?? 0).toDouble(),
      fecha: json['fecha'] ?? '',
      estado: json['estado'] ?? '',
      inmueble: json['inmueble'] ?? '',
      diasDesdePago: (json['dias_desde_pago'] ?? 0).toInt(),
    );
  }
}

class ContratosActivosModel {
  final int total;
  final List<ContratoActivoModel> contratos;

  ContratosActivosModel({
    required this.total,
    required this.contratos,
  });

  factory ContratosActivosModel.fromJson(Map<String, dynamic> json) {
    return ContratosActivosModel(
      total: json['total'] ?? 0,
      contratos: (json['contratos'] as List? ?? [])
          .map((e) => ContratoActivoModel.fromJson(e))
          .toList(),
    );
  }
}

class ContratoActivoModel {
  final int id;
  final String inmueble;
  final double monto;
  final String fechaInicio;
  final String fechaFin;
  final int diasRestantes;

  ContratoActivoModel({
    required this.id,
    required this.inmueble,
    required this.monto,
    required this.fechaInicio,
    required this.fechaFin,
    required this.diasRestantes,
  });

  factory ContratoActivoModel.fromJson(Map<String, dynamic> json) {
    return ContratoActivoModel(
      id: json['id'] ?? 0,
      inmueble: json['inmueble'] ?? '',
      monto: (json['monto'] ?? 0).toDouble(),
      fechaInicio: json['fecha_inicio'] ?? '',
      fechaFin: json['fecha_fin'] ?? '',
      diasRestantes: (json['dias_restantes'] ?? 0).toInt(),
    );
  }
}

class SolicitudesPendientesModel {
  final int total;
  final List<SolicitudPendienteModel> solicitudes;

  SolicitudesPendientesModel({
    required this.total,
    required this.solicitudes,
  });

  factory SolicitudesPendientesModel.fromJson(Map<String, dynamic> json) {
    return SolicitudesPendientesModel(
      total: json['total'] ?? 0,
      solicitudes: (json['solicitudes'] as List? ?? [])
          .map((e) => SolicitudPendienteModel.fromJson(e))
          .toList(),
    );
  }
}

class SolicitudPendienteModel {
  final int id;
  final String inmueble;
  final String cliente;
  final String fechaSolicitud;
  final int diasPendiente;

  SolicitudPendienteModel({
    required this.id,
    required this.inmueble,
    required this.cliente,
    required this.fechaSolicitud,
    required this.diasPendiente,
  });

  factory SolicitudPendienteModel.fromJson(Map<String, dynamic> json) {
    return SolicitudPendienteModel(
      id: json['id'] ?? 0,
      inmueble: json['inmueble'] ?? '',
      cliente: json['cliente'] ?? '',
      fechaSolicitud: json['fecha_solicitud'] ?? '',
      diasPendiente: (json['dias_pendiente'] ?? 0).toInt(),
    );
  }
}

class IngresoPorPropiedadModel {
  final String inmueble;
  final double ingresosTotales;
  final String estado;

  IngresoPorPropiedadModel({
    required this.inmueble,
    required this.ingresosTotales,
    required this.estado,
  });

  factory IngresoPorPropiedadModel.fromJson(Map<String, dynamic> json) {
    return IngresoPorPropiedadModel(
      inmueble: json['inmueble'] ?? '',
      ingresosTotales: (json['ingresos_totales'] ?? 0).toDouble(),
      estado: json['estado'] ?? '',
    );
  }
}
