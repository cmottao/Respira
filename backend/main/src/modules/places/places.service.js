// Nearby healthcare facilities via OpenStreetMap / Overpass API.
// No API key required. Search radius fixed to 5 km.
// Two public Overpass instances are tried in order (first available wins).

const OVERPASS_ENDPOINTS = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
];
const RADIUS_M = 5000; // 5 km

// Maps the user-friendly keyword to an Overpass QL amenity filter.
const KEYWORD_MAP = {
  todos:     '"amenity"~"hospital|clinic|doctors|pharmacy"',
  hospital:  '"amenity"="hospital"',
  urgencias: '"amenity"="hospital"',
  clinica:   '"amenity"~"clinic|doctors"',
  farmacia:  '"amenity"="pharmacy"',
};

// ---------------------------------------------------------------------------
// Haversine straight-line distance (km), rounded to 2 decimal places.
// ---------------------------------------------------------------------------
function haversineKm(lat1, lon1, lat2, lon2) {
  const R      = 6371;
  const toRad  = deg => (deg * Math.PI) / 180;
  const dLat   = toRad(lat2 - lat1);
  const dLon   = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return Math.round(R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a)) * 100) / 100;
}

// ---------------------------------------------------------------------------
// Build a human-readable address string from OSM tags.
// ---------------------------------------------------------------------------
function buildAddress(tags) {
  if (tags['addr:full']) return tags['addr:full'];

  const parts = [];
  if (tags['addr:street']) {
    const num = tags['addr:housenumber'];
    parts.push(num ? `${tags['addr:street']} ${num}` : tags['addr:street']);
  }
  if (tags['addr:neighbourhood']) parts.push(tags['addr:neighbourhood']);
  if (tags['addr:city'])          parts.push(tags['addr:city']);
  if (tags['addr:state'])         parts.push(tags['addr:state']);

  return parts.length ? parts.join(', ') : null;
}

// ---------------------------------------------------------------------------
// Parse a single Overpass element (node / way / relation) into a Place.
// Ways and relations expose their geometric center via `out center`.
// ---------------------------------------------------------------------------
function parseElement(el) {
  const lat = el.type === 'node' ? el.lat : el.center?.lat;
  const lon = el.type === 'node' ? el.lon : el.center?.lon;
  if (lat == null || lon == null) return null;

  const tags = el.tags || {};
  return {
    id:          `${el.type}/${el.id}`,
    name:        tags.name || tags['name:es'] || null,
    type:        tags.amenity || null,
    address:     buildAddress(tags),
    coordinates: { lat, lon },
  };
}

// ---------------------------------------------------------------------------
// Main query function.
// ---------------------------------------------------------------------------

/**
 * Returns nearby healthcare facilities for the given coordinates and keyword.
 *
 * @param {number} lat      Decimal latitude  (−90 … 90)
 * @param {number} lon      Decimal longitude (−180 … 180)
 * @param {string} keyword  One of: todos, hospital, urgencias, clinica, farmacia
 * @returns {Promise<Array>} Places sorted by straight-line distance (ascending)
 */
async function getNearbyPlaces(lat, lon, keyword) {
  const filter = KEYWORD_MAP[keyword];

  // [timeout:10] tells Overpass to abort server-side after 10 s.
  // `out qt center;` uses quadtile sort (faster than default) and includes
  // center coords for ways/relations without fetching all member nodes.
  const query = [
    '[out:json][timeout:10];',
    '(',
    `  node[${filter}](around:${RADIUS_M},${lat},${lon});`,
    `  way[${filter}](around:${RADIUS_M},${lat},${lon});`,
    `  relation[${filter}](around:${RADIUS_M},${lat},${lon});`,
    ');',
    'out qt center;',
  ].join('\n');

  let json = null;

  for (const base of OVERPASS_ENDPOINTS) {
    // AbortController enforces a client-side 12 s hard cap per attempt.
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 12_000);

    try {
      // POST with Content-Type: text/plain + raw query body — same approach
      // used by overpass-turbo and confirmed working from external clients.
      const res = await fetch(base, {
        method:  'POST',
        headers: {
          'Content-Type': 'text/plain',
          'User-Agent':   'PediatricHealthApp/1.0',
        },
        body:   query,
        signal: controller.signal,
      });
      if (res.ok) {
        json = await res.json();
        break;
      }
    } catch {
      // timeout, network error, or non-ok response — try next endpoint
    } finally {
      clearTimeout(timer);
    }
  }

  if (!json) {
    const err = new Error('Overpass API unavailable. Try again later.');
    err.status = 502;
    throw err;
  }

  return (json.elements ?? [])
    .map(parseElement)
    .filter(Boolean)
    .map(p => ({
      ...p,
      distance_km: haversineKm(lat, lon, p.coordinates.lat, p.coordinates.lon),
    }))
    .sort((a, b) => a.distance_km - b.distance_km);
}

module.exports = { getNearbyPlaces };
