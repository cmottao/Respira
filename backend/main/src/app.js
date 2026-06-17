const express = require('express');
const cors = require('cors');
const helmet = require('helmet');

const authRoutes          = require('./modules/auth/auth.routes');
const aiRoutes            = require('./modules/users/chatbot/ai.routes');
const childrenRoutes      = require('./modules/users/children/children.routes');
const childConditionsRoutes = require('./modules/users/children/conditions/conditions.routes');
const conditionsRoutes    = require('./modules/conditions/conditions.routes');
const consultationsRoutes = require('./modules/users/consultations/consultations.routes');
const weatherRoutes       = require('./modules/weather/weather.routes');
const placesRoutes        = require('./modules/places/places.routes');

const app = express();

// --- Security headers (OWASP) ---
app.use(helmet());

// --- CORS ---
const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? process.env.ALLOWED_ORIGINS.split(',')
  : '*';

app.use(
  cors({
    origin: allowedOrigins,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);

// --- Body parsing ---
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

// --- Routes ---
app.use('/api/v1/auth',                              authRoutes);
app.use('/api/v1/chatbot',                           aiRoutes);
app.use('/api/v1/conditions',                        conditionsRoutes);          // fixed conditions catalogue
app.use('/api/v1/children',                          childrenRoutes);
app.use('/api/v1/children/:childId/conditions',      childConditionsRoutes);     // link/unlink per child
app.use('/api/v1/consultations',                     consultationsRoutes);       // reports + history
app.use('/api/v1/weather',                           weatherRoutes);             // live weather + alerts
app.use('/api/v1/places',                            placesRoutes);              // nearby health centers

// --- Health check ---
app.get('/health', (_req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// --- 404 ---
app.use((_req, res) => {
  res.status(404).json({ error: 'Route not found.' });
});

// --- Global error handler ---
// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(err.status || 500).json({ error: err.message || 'Internal server error.' });
});

module.exports = app;
