# Weather API

Requires a valid Firebase ID token:
```
Authorization: Bearer <idToken>
```

Data source: **Open-Meteo** (free, no API key). Location is fixed to **Bogotá, Colombia**
(latitude 4.711, longitude −74.072, altitude 2 600 m). Air quality index uses the **US EPA AQI** standard.

---

## `GET /api/v1/weather/current`

Returns live weather conditions plus any active protective alerts.

**Response `200 OK`**

```json
{
  "location": {
    "city": "Bogotá",
    "country": "Colombia",
    "latitude": 4.711,
    "longitude": -74.0721,
    "altitude": 2600
  },
  "current": {
    "time": "2026-05-24T09:15",
    "isDay": true,
    "temperature": 11.6,
    "apparentTemperature": 9.2,
    "humidity": 98,
    "precipitation": 0.0,
    "weatherCode": 2,
    "condition": "Parcialmente nublado",
    "cloudCover": 62,
    "pressure": 755.6,
    "windSpeed": 2.2,
    "windDirection": 130,
    "uvIndex": 0,
    "visibility": 23.2
  },
  "airQuality": {
    "aqi": 42,
    "label": "Moderada",
    "pm2_5": 4.5,
    "pm10": 8.1,
    "ozone": 52.3,
    "no2": 6.8
  },
  "alerts": []
}
```

### Field reference

| Field | Unit | Description |
|-------|------|-------------|
| `current.temperature` | °C | Air temperature at 2 m |
| `current.apparentTemperature` | °C | Feels-like temperature |
| `current.humidity` | % | Relative humidity |
| `current.precipitation` | mm | Precipitation in the last hour |
| `current.weatherCode` | WMO code | Numeric weather condition |
| `current.condition` | — | Human-readable Spanish condition string |
| `current.cloudCover` | % | Total cloud cover |
| `current.pressure` | hPa | Surface pressure (reflects Bogotá altitude) |
| `current.windSpeed` | km/h | Wind speed at 10 m |
| `current.windDirection` | ° | Wind direction |
| `current.uvIndex` | index | UV index (0–11+) |
| `current.visibility` | km | Horizontal visibility |
| `airQuality.aqi` | US AQI (EPA) | 0–50 Good • 51–100 Moderate • 101–150 Unhealthy (Sensitive) • 151–200 Unhealthy • 201–300 Very Unhealthy • 301+ Hazardous |
| `airQuality.pm2_5` | µg/m³ | Fine particulate matter |
| `airQuality.pm10` | µg/m³ | Coarse particulate matter |
| `airQuality.ozone` | µg/m³ | Ground-level ozone |
| `airQuality.no2` | µg/m³ | Nitrogen dioxide |

### Alert objects

The `alerts` array is **empty** when conditions are normal.
Each alert has:

```json
{ "type": "cold" | "rain", "message": "Spanish notification text" }
```

| Trigger | Type | When |
|---------|------|------|
| `temperature < 10 °C` | `"cold"` | cold protection alert |
| `precipitation > 0` or rain WMO code | `"rain"` | rain exposure alert |

### Example with active alerts

```json
{
  "alerts": [
    {
      "type": "cold",
      "message": "Temperatura inferior a 10 °C. Abriga bien al menor antes de salir."
    },
    {
      "type": "rain",
      "message": "Se detectan precipitaciones. Limita la exposición prolongada al exterior."
    }
  ]
}
```

### Error responses

| Status | When                                    |
|--------|-----------------------------------------|
| `401`  | Missing or invalid Firebase token       |
| `502`  | Open-Meteo upstream service unavailable |
