// Weather monitoring for Bogotá using Open-Meteo (free, no API key needed).
// Calls two APIs in parallel: forecast + air quality.
// Emits alerts when temperature < 10 °C or precipitation is detected.

const BOGOTA_LAT      = 4.7110;
const BOGOTA_LON      = -74.0721;
const BOGOTA_ALTITUDE = 2600; // m above sea level

const WEATHER_URL = [
  'https://api.open-meteo.com/v1/forecast',
  `?latitude=${BOGOTA_LAT}&longitude=${BOGOTA_LON}`,
  '&current=temperature_2m,apparent_temperature,relative_humidity_2m',
  ',precipitation,weather_code,cloud_cover,surface_pressure',
  ',wind_speed_10m,wind_direction_10m,uv_index,visibility,is_day',
  '&timezone=America/Bogota&forecast_days=1',
].join('');

const AIR_URL = [
  'https://air-quality-api.open-meteo.com/v1/air-quality',
  `?latitude=${BOGOTA_LAT}&longitude=${BOGOTA_LON}`,
  '&current=pm2_5,pm10,ozone,nitrogen_dioxide,us_aqi',
  '&timezone=America/Bogota',
].join('');

// WMO codes that indicate rain / showers / thunderstorm
const RAIN_CODES = new Set([51,53,55,56,57,61,63,65,66,67,80,81,82,85,86,95,96,99]);

function getConditionText(code) {
  if (code === 0)  return 'Cielo despejado';
  if (code <= 3)   return 'Parcialmente nublado';
  if (code <= 48)  return 'Niebla';
  if (code <= 57)  return 'Llovizna';
  if (code <= 67)  return 'Lluvia';
  if (code <= 77)  return 'Nieve';
  if (code <= 82)  return 'Chubascos';
  if (code <= 86)  return 'Chubascos de nieve';
  return 'Tormenta eléctrica';
}

// US AQI thresholds (EPA standard)
function getAqiLabel(aqi) {
  if (aqi == null)  return null;
  if (aqi <= 50)   return 'Buena';                          // Good
  if (aqi <= 100)  return 'Moderada';                      // Moderate
  if (aqi <= 150)  return 'Dañina para grupos sensibles';  // Unhealthy for Sensitive Groups
  if (aqi <= 200)  return 'Dañina';                        // Unhealthy
  if (aqi <= 300)  return 'Muy dañina';                    // Very Unhealthy
  return 'Peligrosa';                                      // Hazardous
}

/**
 * Fetches live weather + air quality for Bogotá and derives weather alerts.
 * Uses native fetch (Node 18+). No API key required.
 */
async function getCurrentWeather() {
  const [weatherRes, airRes] = await Promise.all([
    fetch(WEATHER_URL),
    fetch(AIR_URL),
  ]);

  if (!weatherRes.ok) {
    const err = new Error('Weather service unavailable. Try again later.');
    err.status = 502;
    throw err;
  }

  const weatherJson = await weatherRes.json();
  const c = weatherJson.current; // shorthand for current conditions

  // Air quality — fail gracefully if the secondary API is down
  let aq = null;
  if (airRes.ok) {
    const airJson = await airRes.json();
    aq = airJson.current;
  }

  // --- Alert detection ---
  const alerts = [];
  if (c.temperature_2m < 10) {
    alerts.push({
      type: 'cold',
      message: 'Temperatura inferior a 10 °C. Abriga bien al menor antes de salir.',
    });
  }
  if (c.precipitation > 0 || RAIN_CODES.has(c.weather_code)) {
    alerts.push({
      type: 'rain',
      message: 'Se detectan precipitaciones. Limita la exposición prolongada al exterior.',
    });
  }

  return {
    location: {
      city:      'Bogotá',
      country:   'Colombia',
      latitude:  BOGOTA_LAT,
      longitude: BOGOTA_LON,
      altitude:  BOGOTA_ALTITUDE,
    },
    current: {
      time:                c.time,
      isDay:               c.is_day === 1,
      temperature:         c.temperature_2m,
      apparentTemperature: c.apparent_temperature,
      humidity:            c.relative_humidity_2m,
      precipitation:       c.precipitation,
      weatherCode:         c.weather_code,
      condition:           getConditionText(c.weather_code),
      cloudCover:          c.cloud_cover,
      pressure:            c.surface_pressure,
      windSpeed:           c.wind_speed_10m,
      windDirection:       c.wind_direction_10m,
      uvIndex:             c.uv_index,
      visibility:          Math.round(c.visibility / 1000 * 10) / 10, // m → km
    },
    airQuality: aq ? {
      aqi:    aq.us_aqi,
      label:  getAqiLabel(aq.us_aqi),
      pm2_5:  aq.pm2_5,
      pm10:   aq.pm10,
      ozone:  aq.ozone,
      no2:    aq.nitrogen_dioxide,
    } : null,
    alerts, // empty array = no critical conditions
  };
}

module.exports = { getCurrentWeather };
