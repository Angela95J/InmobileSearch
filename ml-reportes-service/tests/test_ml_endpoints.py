"""
Script para probar los endpoints del servicio ML

Prueba los endpoints de entrenamiento y predicción con datos reales.
"""

import requests
import json
import sys
from pathlib import Path


# Configuración
ML_SERVICE_URL = "http://localhost:8001"
API_KEY = "change_this_to_secure_key_123"
API_PREFIX = "/api/v1"


def probar_health():
    """Verificar que el servicio está activo"""
    print("\n1. Probando endpoint /health...")
    print("-" * 80)

    try:
        response = requests.get(f"{ML_SERVICE_URL}/health", timeout=5)
        print(f"   Status: {response.status_code}")
        print(f"   Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200
    except requests.exceptions.ConnectionError:
        print("   [ERROR] No se pudo conectar al servicio ML")
        print("   Asegurese de que el servicio este corriendo en http://localhost:8001")
        print("   Ejecute: cd ml-reportes-service && uvicorn app.main:app --reload --port 8001")
        return False
    except Exception as e:
        print(f"   [ERROR] {str(e)}")
        return False


def probar_autenticacion():
    """Verificar que la autenticación funciona"""
    print("\n2. Probando autenticacion con API Key...")
    print("-" * 80)

    # Sin API Key
    response = requests.get(f"{ML_SERVICE_URL}{API_PREFIX}/test")
    print(f"   Sin API Key - Status: {response.status_code} (esperado: 403)")

    # Con API Key
    headers = {"X-API-Key": API_KEY}
    response = requests.get(f"{ML_SERVICE_URL}{API_PREFIX}/test", headers=headers)
    print(f"   Con API Key - Status: {response.status_code} (esperado: 200)")
    print(f"   Response: {json.dumps(response.json(), indent=2)}")

    return response.status_code == 200


def entrenar_modelo():
    """Entrenar el modelo con datos de prueba"""
    print("\n3. Entrenando modelo de prediccion de ingresos...")
    print("-" * 80)

    # Cargar datos de entrenamiento
    with open("datos_entrenamiento.json", "r", encoding="utf-8") as f:
        datos = json.load(f)

    print(f"   Datos: {len(datos['historico'])} meses de historico")

    # Enviar request
    headers = {"X-API-Key": API_KEY}
    response = requests.post(
        f"{ML_SERVICE_URL}{API_PREFIX}/train/ingresos",
        headers=headers,
        json=datos,
        timeout=60
    )

    print(f"   Status: {response.status_code}")

    if response.status_code == 200:
        resultado = response.json()
        print(f"   [OK] Modelo entrenado exitosamente")
        print(f"\n   Metricas del modelo:")
        metricas = resultado.get('metricas', {})
        print(f"     - R² Score (train): {metricas.get('train_score')}")
        print(f"     - R² Score (test):  {metricas.get('test_score')}")
        print(f"     - MAE:              {metricas.get('mae')}")
        print(f"     - MSE:              {metricas.get('mse')}")

        print(f"\n   Top 5 features mas importantes:")
        feature_imp = metricas.get('feature_importance', {})
        sorted_features = sorted(feature_imp.items(), key=lambda x: x[1], reverse=True)[:5]
        for feature, importance in sorted_features:
            print(f"     - {feature}: {importance:.4f}")

        return True
    else:
        print(f"   [ERROR] {response.text}")
        return False


def predecir_ingresos():
    """Predecir ingresos futuros"""
    print("\n4. Prediciendo ingresos futuros...")
    print("-" * 80)

    # Cargar datos de predicción
    with open("datos_prediccion.json", "r", encoding="utf-8") as f:
        datos = json.load(f)

    print(f"   Datos: {len(datos['historico'])} meses de historico")
    print(f"   Meses a predecir: {datos['meses_predecir']}")

    # Enviar request
    headers = {"X-API-Key": API_KEY}
    response = requests.post(
        f"{ML_SERVICE_URL}{API_PREFIX}/predict/ingresos",
        headers=headers,
        json=datos,
        timeout=30
    )

    print(f"   Status: {response.status_code}")

    if response.status_code == 200:
        resultado = response.json()
        print(f"   [OK] Prediccion realizada exitosamente")

        print(f"\n   Predicciones:")
        print(f"   {'Mes':<8} {'Ingreso Predicho':>18} {'Confianza':>12} {'Rango':>30}")
        print(f"   {'-'*8} {'-'*18} {'-'*12} {'-'*30}")

        for pred in resultado['predicciones']:
            ingreso = pred['ingreso_predicho']
            confianza = pred['confianza']
            rango_min = pred['rango_min']
            rango_max = pred['rango_max']
            mes_nombre = pred['mes_nombre']

            print(f"   {mes_nombre:<8} ${ingreso:>16,.2f} {confianza:>10.1f}%  "
                  f"${rango_min:>10,.2f} - ${rango_max:>10,.2f}")

        accuracy = resultado.get('modelo_accuracy', {})
        print(f"\n   Accuracy del modelo (R²): {accuracy.get('r2_score', 'N/A')}")

        return True
    else:
        print(f"   [ERROR] {response.text}")
        return False


def main():
    """Ejecutar todos los tests"""
    print("\n" + "=" * 80)
    print("PRUEBA DE ENDPOINTS DEL SERVICIO ML - REPORTES")
    print("=" * 80)

    # 1. Health check
    if not probar_health():
        print("\n[ERROR] El servicio ML no esta disponible. Abortando tests.")
        sys.exit(1)

    # 2. Autenticación
    if not probar_autenticacion():
        print("\n[ERROR] La autenticacion fallo. Verifique la API_KEY.")
        sys.exit(1)

    # 3. Entrenar modelo
    if not entrenar_modelo():
        print("\n[ERROR] El entrenamiento fallo.")
        sys.exit(1)

    # 4. Predecir ingresos
    if not predecir_ingresos():
        print("\n[ERROR] La prediccion fallo.")
        sys.exit(1)

    print("\n" + "=" * 80)
    print("[OK] TODOS LOS TESTS PASARON EXITOSAMENTE")
    print("=" * 80)
    print("\nProximos pasos:")
    print("  1. Verificar los modelos guardados en: ml-reportes-service/ml_models/")
    print("  2. Integrar con Laravel usando el endpoint POST /api/v1/predict/ingresos")
    print("  3. Implementar cache de predicciones en Laravel")
    print("\n")


if __name__ == "__main__":
    main()
