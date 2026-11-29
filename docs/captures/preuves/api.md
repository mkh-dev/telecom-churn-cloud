# API en ligne — relevé du 2026-11-29T14:32:33Z

URL : https://api-churn.salmonsmoke-322316a5.francecentral.azurecontainerapps.io

## GET /health
```json
{"status":"ok","model_loaded":true,"model_load_time_ms":8973.15}
```

## GET /version
```json
{"api_version":"0.4.0","model_version":"1.0.0","commit":"b691031","ab_model_version":"2.0.0","ab_weight":0.2}
```

## GET /metrics
```json
{"calls":4,"avg_latency_ms":32.41,"customers_scored":65,"errors":0}
```

## POST /predict (api/dev/sample_request.json)
```
HTTP 200 en 0.093595 s
model_version 1.0.0 | latency_ms 13.61
{'customerID': '7590-VHVEG', 'churn_probability': 0.8021, 'churn': True, 'churn_prediction': 1, 'risk_level': 'élevé'}
{'customerID': '5575-GNVDE', 'churn_probability': 0.119, 'churn': False, 'churn_prediction': 0, 'risk_level': 'faible'}
{'customerID': '3668-QPYBK', 'churn_probability': 0.5319, 'churn': True, 'churn_prediction': 1, 'risk_level': 'moyen'}
```
