const { getCurrentWeather } = require('./weather.service');

/**
 * GET /api/v1/weather
 * Returns live weather conditions for Bogotá plus any active alerts.
 */
async function current(req, res, next) {
  try {
    const data = await getCurrentWeather();
    res.status(200).json(data);
  } catch (error) {
    next(error);
  }
}

module.exports = { current };
