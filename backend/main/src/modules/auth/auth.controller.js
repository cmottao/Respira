const { registerUser, loginUser } = require('./auth.service');

/**
 * POST /api/v1/auth/signup
 * Called by the Flutter client after a successful Firebase sign-up.
 * Registers the user in PostgreSQL using the identity data inside the token.
 * Returns 201 on first registration, 200 if the user was already registered
 * (idempotent — safe to retry after a network failure).
 */
async function signUp(req, res, next) {
  try {
    const { first_name, last_name } = req.body;
    const { user, isNew } = await registerUser(req.firebaseUser, first_name, last_name);
    res.status(isNew ? 201 : 200).json({ user });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/v1/auth/signin
 * Called by the Flutter client after a successful Firebase sign-in.
 * The middleware already validated the token; this endpoint only confirms
 * the user exists in our database and returns their profile.
 * Returns 404 if the user authenticated with Firebase but never signed up
 * through this backend.
 */
async function signIn(req, res, next) {
  try {
    const user = await loginUser(req.firebaseUser);
    res.status(200).json({ user });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/v1/auth/me
 * Returns the authenticated user's current profile from the database.
 */
async function me(req, res, next) {
  try {
    const user = await loginUser(req.firebaseUser);
    res.status(200).json({ user });
  } catch (error) {
    next(error);
  }
}

module.exports = { signUp, signIn, me };
