const { getFirebaseAdmin } = require('../config/firebase');

/**
 * Middleware that verifies a Firebase ID token sent in the Authorization header.
 * Expected header: Authorization: Bearer <firebase-id-token>
 *
 * On success: attaches the decoded token payload to req.firebaseUser and calls next().
 * On failure: responds with 401 Unauthorized.
 */
async function verifyFirebaseToken(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader?.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Authorization header missing or malformed.' });
  }

  const idToken = authHeader.split('Bearer ')[1];

  try {
    const admin = getFirebaseAdmin();
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    req.firebaseUser = decodedToken;
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired token.' });
  }
}

module.exports = { verifyFirebaseToken };
