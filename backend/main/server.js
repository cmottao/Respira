require('dotenv').config();

const app = require('./src/app');

const PORT = process.env.PORT || 3000;

// Express v5 app.listen() returns a Promise — must be awaited
// so the async router is fully initialized before accepting requests.
async function start() {
  await app.listen(PORT);
  console.log(`[server] Running on http://localhost:${PORT}`);
}

start().catch((err) => {
  console.error('[server] Failed to start:', err);
  process.exit(1);
});
