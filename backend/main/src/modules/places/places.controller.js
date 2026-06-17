const { getNearbyPlaces } = require('./places.service');

const VALID_KEYWORDS = new Set(['todos', 'hospital', 'urgencias', 'clinica', 'farmacia']);

/**
 * GET /api/v1/places/nearby
 * Returns healthcare facilities near the given coordinates.
 *
 * Query params:
 *   lat     {number}  Decimal latitude  (required)
 *   lon     {number}  Decimal longitude (required)
 *   keyword {string}  todos | hospital | urgencias | clinica | farmacia (required)
 */
async function nearby(req, res, next) {
  try {
    const { lat, lon, keyword } = req.query;

    // ── Presence check ──────────────────────────────────────────────────────
    if (!lat || !lon || !keyword) {
      return res.status(400).json({
        error: 'Query params "lat", "lon" and "keyword" are required.',
      });
    }

    // ── Type / range validation ──────────────────────────────────────────────
    const latNum = parseFloat(lat);
    const lonNum = parseFloat(lon);

    if (Number.isNaN(latNum) || latNum < -90 || latNum > 90) {
      return res.status(400).json({ error: '"lat" must be a number between -90 and 90.' });
    }
    if (Number.isNaN(lonNum) || lonNum < -180 || lonNum > 180) {
      return res.status(400).json({ error: '"lon" must be a number between -180 and 180.' });
    }
    if (!VALID_KEYWORDS.has(keyword)) {
      return res.status(400).json({
        error: 'Invalid "keyword". Allowed values: todos, hospital, urgencias, clinica, farmacia.',
      });
    }

    const places = await getNearbyPlaces(latNum, lonNum, keyword);
    res.status(200).json({ total: places.length, places });
  } catch (error) {
    next(error);
  }
}

module.exports = { nearby };
