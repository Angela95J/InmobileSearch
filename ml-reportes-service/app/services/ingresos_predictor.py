"""
Servicio de predicción de ingresos usando Machine Learning
"""

import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
import joblib
from pathlib import Path
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)


class IngresosPredictor:
    """
    Predictor de ingresos futuros usando Gradient Boosting
    """

    def __init__(self, models_path: str, scalers_path: str):
        self.models_path = Path(models_path)
        self.scalers_path = Path(scalers_path)
        self.model = None
        self.scaler = None
        self.feature_names = []

    def preparar_features(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Feature engineering para predicción de ingresos
        """
        df = df.copy()

        # Convertir fecha a datetime
        df['fecha'] = pd.to_datetime(df['fecha'])

        # Features temporales
        df['mes'] = df['fecha'].dt.month
        df['trimestre'] = df['fecha'].dt.quarter
        df['es_mes_alto'] = df['mes'].isin([6, 7, 8]).astype(int)  # Jun-Ago temporada alta

        # Lag features (ingresos previos)
        df['ingresos_lag_1'] = df['ingresos'].shift(1)
        df['ingresos_lag_2'] = df['ingresos'].shift(2)
        df['ingresos_lag_3'] = df['ingresos'].shift(3)

        # Rolling statistics
        df['ingresos_promedio_3m'] = df['ingresos'].rolling(3, min_periods=1).mean()
        df['ingresos_promedio_6m'] = df['ingresos'].rolling(6, min_periods=1).mean()
        df['ingresos_std_3m'] = df['ingresos'].rolling(3, min_periods=2).std()

        # Tasa de ocupación
        df['tasa_ocupacion'] = df['num_ocupadas'] / df['num_propiedades'].replace(0, 1)

        # Tendencia (pendiente de regresión últimos 3 meses)
        def calcular_tendencia(serie):
            if len(serie) < 3:
                return 0
            x = np.arange(len(serie))
            coef = np.polyfit(x, serie, 1)[0]
            return coef

        df['tendencia'] = df['ingresos'].rolling(3, min_periods=3).apply(calcular_tendencia, raw=True)

        # Rellenar NaN
        df = df.fillna(method='bfill').fillna(0)

        return df

    def entrenar(self, datos_historicos: list) -> dict:
        """
        Entrenar modelo con datos históricos
        """
        logger.info(f"Entrenando modelo con {len(datos_historicos)} registros")

        # Convertir a DataFrame
        df = pd.DataFrame(datos_historicos)

        # Feature engineering
        df = self.preparar_features(df)

        # Definir features
        self.feature_names = [
            'ingresos_lag_1', 'ingresos_lag_2', 'ingresos_lag_3',
            'ingresos_promedio_3m', 'ingresos_promedio_6m',
            'ingresos_std_3m', 'tasa_ocupacion', 'tendencia',
            'num_propiedades', 'contratos_activos',
            'mes', 'trimestre', 'es_mes_alto'
        ]

        # Preparar datos
        X = df[self.feature_names]
        y = df['ingresos']

        # Split train/test
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, shuffle=False, random_state=42
        )

        # Normalizar
        self.scaler = StandardScaler()
        X_train_scaled = self.scaler.fit_transform(X_train)
        X_test_scaled = self.scaler.transform(X_test)

        # Entrenar modelo
        self.model = GradientBoostingRegressor(
            n_estimators=100,
            learning_rate=0.1,
            max_depth=5,
            min_samples_split=5,
            random_state=42
        )
        self.model.fit(X_train_scaled, y_train)

        # Evaluar
        train_score = self.model.score(X_train_scaled, y_train)
        test_score = self.model.score(X_test_scaled, y_test)

        y_pred = self.model.predict(X_test_scaled)
        mae = np.mean(np.abs(y_test - y_pred))
        mse = np.mean((y_test - y_pred) ** 2)

        # Guardar modelo y scaler
        self.models_path.mkdir(parents=True, exist_ok=True)
        self.scalers_path.mkdir(parents=True, exist_ok=True)

        joblib.dump(self.model, self.models_path / 'ingresos_model.pkl')
        joblib.dump(self.scaler, self.scalers_path / 'ingresos_scaler.pkl')
        joblib.dump(self.feature_names, self.models_path / 'feature_names.pkl')

        logger.info(f"Modelo entrenado. R²: {test_score:.3f}, MAE: {mae:.2f}")

        return {
            'train_score': round(train_score, 3),
            'test_score': round(test_score, 3),
            'mae': round(mae, 2),
            'mse': round(mse, 2),
            'feature_importance': dict(zip(self.feature_names, self.model.feature_importances_.tolist()))
        }

    def cargar_modelo(self):
        """Cargar modelo entrenado"""
        model_path = self.models_path / 'ingresos_model.pkl'
        scaler_path = self.scalers_path / 'ingresos_scaler.pkl'
        features_path = self.models_path / 'feature_names.pkl'

        if not model_path.exists() or not scaler_path.exists():
            raise FileNotFoundError("Modelo no encontrado. Debe entrenar primero.")

        self.model = joblib.load(model_path)
        self.scaler = joblib.load(scaler_path)
        self.feature_names = joblib.load(features_path)

        logger.info("Modelo cargado exitosamente")

    def predecir(self, datos_historicos: list, meses_predecir: int = 3) -> dict:
        """
        Predecir ingresos futuros
        """
        # Cargar modelo si no está cargado
        if self.model is None:
            self.cargar_modelo()

        # Preparar datos
        df = pd.DataFrame(datos_historicos)
        df = self.preparar_features(df)

        # Nombres de meses
        meses_nombres = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic']

        predicciones = []

        # Última fecha conocida
        ultima_fecha = pd.to_datetime(df['fecha'].iloc[-1])

        for i in range(1, meses_predecir + 1):
            # Calcular mes futuro
            fecha_futura = ultima_fecha + pd.DateOffset(months=i)
            mes = fecha_futura.month

            # Crear features para predicción
            ultimo_registro = df.iloc[-1]

            features_dict = {
                'ingresos_lag_1': df['ingresos'].iloc[-1] if i == 1 else predicciones[-1]['ingreso_predicho'],
                'ingresos_lag_2': df['ingresos'].iloc[-2] if i <= 2 else (df['ingresos'].iloc[-1] if i == 2 else predicciones[-2]['ingreso_predicho']),
                'ingresos_lag_3': df['ingresos'].iloc[-3] if i <= 3 else (df['ingresos'].iloc[-2] if i == 2 else predicciones[-2]['ingreso_predicho']),
                'ingresos_promedio_3m': df['ingresos'].tail(3).mean(),
                'ingresos_promedio_6m': df['ingresos'].tail(6).mean(),
                'ingresos_std_3m': df['ingresos'].tail(3).std() or 0,
                'tasa_ocupacion': ultimo_registro['tasa_ocupacion'],
                'tendencia': ultimo_registro['tendencia'],
                'num_propiedades': ultimo_registro['num_propiedades'],
                'contratos_activos': ultimo_registro['contratos_activos'],
                'mes': mes,
                'trimestre': (mes - 1) // 3 + 1,
                'es_mes_alto': 1 if mes in [6, 7, 8] else 0
            }

            # Crear DataFrame con features en el orden correcto
            X_pred = pd.DataFrame([features_dict])[self.feature_names]

            # Escalar y predecir
            X_pred_scaled = self.scaler.transform(X_pred)
            prediccion = self.model.predict(X_pred_scaled)[0]

            # Calcular intervalo de confianza (±1 std del error)
            std_error = 200  # Aproximado, calcular del modelo en producción

            predicciones.append({
                'mes_numero': i,
                'mes_nombre': meses_nombres[mes - 1],
                'ingreso_predicho': round(prediccion, 2),
                'confianza': round(self.model.score(
                    self.scaler.transform(df[self.feature_names].dropna()),
                    df['ingresos'].iloc[len(df) - len(df[self.feature_names].dropna()):]
                ) * 100, 1),
                'rango_min': round(max(0, prediccion - std_error), 2),
                'rango_max': round(prediccion + std_error, 2)
            })

        return {
            'predicciones': predicciones,
            'modelo_accuracy': {
                'r2_score': round(self.model.score(
                    self.scaler.transform(df[self.feature_names].dropna()),
                    df['ingresos'].iloc[len(df) - len(df[self.feature_names].dropna()):]
                ), 3)
            },
            'feature_importance': dict(zip(self.feature_names, self.model.feature_importances_.tolist()))
        }
