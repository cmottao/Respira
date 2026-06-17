# Nearby Healthcare Facilities API

All endpoints require a valid Firebase ID token:
```
Authorization: Bearer <idToken>
```

Base path: `/api/v1/places`

---

## Overview

Returns healthcare facilities near a given GPS coordinate using **OpenStreetMap** data queried through the **Overpass API** (free, no API key required).

- The query is sent as a raw `POST` with `Content-Type: text/plain` — the same method used by overpass-turbo.eu.
- Two public Overpass instances are tried in order; if the first is rate-limiting the second is used automatically.
- Each request has a **12-second client-side timeout** per endpoint and a **10-second server-side timeout** declared in the query.
- Results are sorted by **straight-line distance** (haversine) from the provided coordinates.
- Search radius is fixed at **5 km**.

---

## Place object

| Field          | Type      | Description                                                     |
|----------------|-----------|-----------------------------------------------------------------|
| `id`           | `string`  | OSM element identifier, e.g. `"node/9060434038"`                |
| `name`         | `string?` | Facility name (`null` if the place has no name tag in OSM)      |
| `type`         | `string`  | OSM amenity value: `"hospital"`, `"clinic"`, `"pharmacy"`, etc. |
| `address`      | `string?` | Street address built from OSM tags (`null` if not tagged)       |
| `coordinates`  | `object`  | `{ lat, lon }` in decimal degrees                               |
| `distance_km`  | `number`  | Straight-line distance from the provided coordinates (km)       |

---

## Endpoints

### GET `/api/v1/places/nearby`

Returns healthcare facilities near the given coordinates.

**Query parameters**

| Param     | Required | Description                                                      |
|-----------|----------|------------------------------------------------------------------|
| `lat`     | ✅       | Latitude in decimal degrees (−90 to 90)                          |
| `lon`     | ✅       | Longitude in decimal degrees (−180 to 180)                       |
| `keyword` | ✅       | One of: `todos`, `hospital`, `urgencias`, `clinica`, `farmacia`  |

**Keyword reference**

| Keyword     | OSM amenity filter queried                              |
|-------------|----------------------------------------------------------|
| `todos`     | `hospital` + `clinic` + `doctors` + `pharmacy`          |
| `hospital`  | `hospital`                                               |
| `urgencias` | `hospital`                                               |
| `clinica`   | `clinic` + `doctors`                                     |
| `farmacia`  | `pharmacy`                                               |

---

## Example — hospitals near La Candelaria, Bogotá

**Request**

```
GET /api/v1/places/nearby?lat=4.6097&lon=-74.0817&keyword=hospital
Authorization: Bearer <idToken>
```

**Response `200 OK`**

```json
{
  "total": 4,
  "places": [
    {
      "id":          "node/4313654837",
      "name":        "Drogueria Cafam",
      "type":        "hospital",
      "address":     "Carrera 7 19-63",
      "coordinates": { "lat": 4.6060582, "lon": -74.0714421 },
      "distance_km": 0.44
    },
    {
      "id":          "node/3544818813",
      "name":        "Clínica San Francisco de Asis",
      "type":        "hospital",
      "address":     "Calle 16, Bogota",
      "coordinates": { "lat": 4.6081771, "lon": -74.0806549 },
      "distance_km": 0.51
    },
    {
      "id":          "node/2040979151",
      "name":        "Centro Médico Uniandes",
      "type":        "hospital",
      "address":     null,
      "coordinates": { "lat": 4.6012791, "lon": -74.0669169 },
      "distance_km": 1.08
    },
    {
      "id":          "node/9060434038",
      "name":        "Clínica San Ignacio",
      "type":        "hospital",
      "address":     null,
      "coordinates": { "lat": 4.6287176, "lon": -74.0641532 },
      "distance_km": 2.63
    }
  ]
}
```

> **Note:** `address` is `null` when the place has no `addr:*` tags in OpenStreetMap. Coverage depends on community contributions in the area.

---

## Error responses

| Status | When                                                          |
|--------|---------------------------------------------------------------|
| `400`  | Missing `lat`, `lon`, or `keyword` / invalid values           |
| `401`  | Missing or invalid Firebase token                             |
| `502`  | Both Overpass endpoints are unavailable or timed out          |

**400 examples**

```json
{ "error": "Query params \"lat\", \"lon\" and \"keyword\" are required." }
{ "error": "\"lat\" must be a number between -90 and 90." }
{ "error": "Invalid \"keyword\". Allowed values: todos, hospital, urgencias, clinica, farmacia." }
```

---

## Notes

- **Distance** is straight-line (haversine formula), not road distance.
- **Data source**: [OpenStreetMap](https://www.openstreetmap.org/) via [Overpass API](https://overpass-api.de/).
- `way` and `relation` elements return their geometric center as coordinates.
- The query uses `out qt center` (quadtile-sorted, faster than default) to minimize response time.

