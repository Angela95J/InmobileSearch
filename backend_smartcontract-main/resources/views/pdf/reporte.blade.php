<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reporte - {{ $titulo ?? 'Reporte de Gestión' }}</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'DejaVu Sans', Arial, sans-serif;
            font-size: 11pt;
            line-height: 1.6;
            color: #333;
            padding: 20px;
        }

        .header {
            text-align: center;
            margin-bottom: 30px;
            padding-bottom: 15px;
            border-bottom: 3px solid #2E7D32;
        }

        .header h1 {
            color: #2E7D32;
            font-size: 24pt;
            margin-bottom: 10px;
        }

        .header .subtitle {
            color: #666;
            font-size: 12pt;
        }

        .metadata {
            background-color: #f5f5f5;
            padding: 15px;
            margin-bottom: 25px;
            border-radius: 5px;
        }

        .metadata table {
            width: 100%;
        }

        .metadata td {
            padding: 5px;
        }

        .metadata .label {
            font-weight: bold;
            color: #2E7D32;
            width: 30%;
        }

        .section {
            margin-bottom: 25px;
            page-break-inside: avoid;
        }

        .section-title {
            background-color: #2E7D32;
            color: white;
            padding: 10px 15px;
            font-size: 14pt;
            font-weight: bold;
            margin-bottom: 15px;
        }

        .content {
            padding: 10px 15px;
            text-align: justify;
        }

        .list-section {
            margin-bottom: 20px;
        }

        .list-section .list-title {
            background-color: #66BB6A;
            color: white;
            padding: 8px 12px;
            font-size: 12pt;
            font-weight: bold;
            margin-bottom: 10px;
        }

        .list-section.puntos-clave .list-title {
            background-color: #2196F3;
        }

        .list-section.insights .list-title {
            background-color: #FF9800;
        }

        .list-section.recomendaciones .list-title {
            background-color: #4CAF50;
        }

        .list-section.alertas .list-title {
            background-color: #F44336;
        }

        ul {
            list-style-type: none;
            padding-left: 0;
        }

        li {
            padding: 8px 15px;
            margin-bottom: 5px;
            background-color: #f9f9f9;
            border-left: 4px solid #2E7D32;
        }

        .list-section.puntos-clave li {
            border-left-color: #2196F3;
        }

        .list-section.insights li {
            border-left-color: #FF9800;
        }

        .list-section.recomendaciones li {
            border-left-color: #4CAF50;
        }

        .list-section.alertas li {
            border-left-color: #F44336;
        }

        .footer {
            position: fixed;
            bottom: 20px;
            left: 0;
            right: 0;
            text-align: center;
            font-size: 9pt;
            color: #999;
            border-top: 1px solid #ddd;
            padding-top: 10px;
        }

        .page-number:before {
            content: "Página " counter(page);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }

        th, td {
            padding: 10px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }

        th {
            background-color: #2E7D32;
            color: white;
            font-weight: bold;
        }

        .highlight {
            background-color: #FFFDE7;
            padding: 15px;
            border-left: 4px solid #FFC107;
            margin: 15px 0;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <h1>{{ $titulo ?? 'Reporte de Gestión Inmobiliaria' }}</h1>
        <div class="subtitle">Generado por Sistema de Reportes con IA</div>
    </div>

    <!-- Metadata -->
    <div class="metadata">
        <table>
            <tr>
                <td class="label">Fecha de generación:</td>
                <td>{{ \Carbon\Carbon::now()->format('d/m/Y H:i:s') }}</td>
            </tr>
            <tr>
                <td class="label">Usuario:</td>
                <td>{{ $usuario ?? 'N/A' }}</td>
            </tr>
            @if(isset($periodo))
            <tr>
                <td class="label">Período:</td>
                <td>{{ $periodo }}</td>
            </tr>
            @endif
            <tr>
                <td class="label">Tipo de reporte:</td>
                <td>{{ $tipoReporte ?? 'Consulta general' }}</td>
            </tr>
        </table>
    </div>

    <!-- Contenido Principal -->
    <div class="section">
        <div class="section-title">Resumen Ejecutivo</div>
        <div class="content">
            {!! nl2br(htmlspecialchars($contenido ?? '', ENT_QUOTES, 'UTF-8')) !!}
        </div>
    </div>

    <!-- Puntos Clave -->
    @if(isset($puntosClave) && count($puntosClave) > 0)
    <div class="list-section puntos-clave">
        <div class="list-title">📌 Puntos Clave</div>
        <ul>
            @foreach($puntosClave as $punto)
            <li>{!! htmlspecialchars($punto ?? '', ENT_QUOTES, 'UTF-8') !!}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <!-- Insights -->
    @if(isset($insights) && count($insights) > 0)
    <div class="list-section insights">
        <div class="list-title">💡 Insights</div>
        <ul>
            @foreach($insights as $insight)
            <li>{!! htmlspecialchars($insight ?? '', ENT_QUOTES, 'UTF-8') !!}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <!-- Recomendaciones -->
    @if(isset($recomendaciones) && count($recomendaciones) > 0)
    <div class="list-section recomendaciones">
        <div class="list-title">✅ Recomendaciones</div>
        <ul>
            @foreach($recomendaciones as $recomendacion)
            <li>{!! htmlspecialchars($recomendacion ?? '', ENT_QUOTES, 'UTF-8') !!}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <!-- Alertas -->
    @if(isset($alertas) && count($alertas) > 0)
    <div class="list-section alertas">
        <div class="list-title">⚠️ Alertas</div>
        <ul>
            @foreach($alertas as $alerta)
            <li>{!! htmlspecialchars($alerta ?? '', ENT_QUOTES, 'UTF-8') !!}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <!-- Gráfico -->
    @if(isset($graficoUrl) && !empty($graficoUrl))
    <div class="section">
        <div class="section-title">Visualización de Datos</div>
        <div class="content" style="text-align: center; padding: 20px;">
            <img src="{{ $graficoUrl }}" alt="Gráfico de datos" style="max-width: 100%; height: auto; border: 1px solid #ddd; border-radius: 4px;">
        </div>
    </div>
    @endif

    <!-- Datos Adicionales -->
    @if(isset($datosAdicionales) && count($datosAdicionales) > 0)
    <div class="section">
        <div class="section-title">Datos Detallados</div>
        <div class="content">
            <table>
                <thead>
                    <tr>
                        <th>Concepto</th>
                        <th>Valor</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach($datosAdicionales as $key => $value)
                    <tr>
                        <td>{!! htmlspecialchars(ucfirst(str_replace('_', ' ', $key)), ENT_QUOTES, 'UTF-8') !!}</td>
                        <td>
                            @if(is_numeric($value))
                                {!! htmlspecialchars(number_format($value, 2), ENT_QUOTES, 'UTF-8') !!}
                            @elseif(is_string($value))
                                {!! htmlspecialchars($value, ENT_QUOTES, 'UTF-8') !!}
                            @elseif(is_array($value) || is_object($value))
                                {!! htmlspecialchars(json_encode($value, JSON_UNESCAPED_UNICODE), ENT_QUOTES, 'UTF-8') !!}
                            @else
                                {!! htmlspecialchars(strval($value), ENT_QUOTES, 'UTF-8') !!}
                            @endif
                        </td>
                    </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
    @endif

    <!-- Footer -->
    <div class="footer">
        <div>Sistema de Gestión Inmobiliaria con Blockchain</div>
        <div class="page-number"></div>
        <div>Este reporte fue generado automáticamente por IA</div>
    </div>
</body>
</html>
