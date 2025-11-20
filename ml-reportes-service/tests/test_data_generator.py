"""
Script para generar datos de prueba para el modelo de predicción de ingresos

Este script crea datos sintéticos realistas para entrenar y probar el modelo.
"""

import json
from datetime import datetime, timedelta
import random


def generar_datos_historicos(meses=18):
    """
    Genera datos históricos sintéticos de ingresos

    Simula un negocio inmobiliario con:
    - Tendencia de crecimiento
    - Estacionalidad (temporada alta en verano)
    - Algo de ruido aleatorio
    """
    datos = []
    fecha_inicio = datetime(2024, 1, 1)

    # Configuración inicial
    num_propiedades = 10
    precio_promedio_mes = 500  # USD por propiedad
    tasa_ocupacion_base = 0.75

    for i in range(meses):
        fecha = fecha_inicio + timedelta(days=30 * i)
        mes = fecha.month

        # Estacionalidad - verano (jun-ago) es temporada alta
        factor_estacional = 1.2 if mes in [6, 7, 8] else 1.0

        # Tendencia de crecimiento (2% mensual)
        factor_crecimiento = 1 + (i * 0.02)

        # Ruido aleatorio (±10%)
        ruido = random.uniform(0.9, 1.1)

        # Calcular ocupación y contratos
        tasa_ocupacion = min(0.95, tasa_ocupacion_base * factor_estacional * ruido)
        propiedades_ocupadas = int(num_propiedades * tasa_ocupacion)
        contratos_activos = propiedades_ocupadas

        # Calcular ingresos
        ingresos = num_propiedades * precio_promedio_mes * tasa_ocupacion * factor_crecimiento * ruido

        # Crecimiento gradual de propiedades
        if i > 0 and i % 6 == 0:
            num_propiedades += random.choice([0, 1, 2])

        datos.append({
            "fecha": fecha.strftime("%Y-%m-%d"),
            "ingresos": round(ingresos, 2),
            "num_propiedades": num_propiedades,
            "num_ocupadas": propiedades_ocupadas,
            "contratos_activos": contratos_activos
        })

    return datos


def generar_request_entrenamiento():
    """Genera request para entrenar el modelo"""
    return {
        "historico": generar_datos_historicos(18)
    }


def generar_request_prediccion():
    """Genera request para predecir ingresos futuros"""
    return {
        "historico": generar_datos_historicos(12),
        "meses_predecir": 3
    }


if __name__ == "__main__":
    # Generar y guardar datos de entrenamiento
    datos_entrenamiento = generar_request_entrenamiento()
    with open("datos_entrenamiento.json", "w", encoding="utf-8") as f:
        json.dump(datos_entrenamiento, f, indent=2, ensure_ascii=False)

    print(f"[OK] Generados {len(datos_entrenamiento['historico'])} meses de datos de entrenamiento")
    print(f"  Guardado en: datos_entrenamiento.json")

    # Generar y guardar datos de predicción
    datos_prediccion = generar_request_prediccion()
    with open("datos_prediccion.json", "w", encoding="utf-8") as f:
        json.dump(datos_prediccion, f, indent=2, ensure_ascii=False)

    print(f"[OK] Generados {len(datos_prediccion['historico'])} meses de datos de prediccion")
    print(f"  Guardado en: datos_prediccion.json")

    # Mostrar muestra de datos
    print("\nMuestra de datos históricos:")
    print("-" * 80)
    for dato in datos_entrenamiento['historico'][:3]:
        print(f"  {dato['fecha']}: ${dato['ingresos']:,.2f} | "
              f"Propiedades: {dato['num_ocupadas']}/{dato['num_propiedades']} | "
              f"Contratos: {dato['contratos_activos']}")
    print("  ...")
