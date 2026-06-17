const prisma = require('../../config/prisma');

/**
 * Sign-up
 * Creates the user record in PostgreSQL after a successful Firebase registration.
 * Uses upsert so the call is idempotent: if the record already exists (e.g. after
 * a network failure on the first attempt) it updates the profile fields and returns
 * the existing row instead of throwing an error.
 *
 * The caller can detect whether this was a first-time registration by comparing
 * createdAt === updatedAt on the returned object.
 *
 * @param {import('firebase-admin').auth.DecodedIdToken} firebaseUser
 * @param {string} firstName
 * @param {string} lastName
 * @returns {Promise<import('@prisma/client').User>}
 */
async function registerUser(firebaseUser, firstName, lastName) {
  const { uid, email } = firebaseUser;

  const existing = await prisma.user.findUnique({ where: { firebaseUid: uid } });

  const user = await prisma.user.upsert({
    where: { firebaseUid: uid },
    update: { firstName, lastName },
    create: { firebaseUid: uid, email, firstName, lastName },
  });

  return { user, isNew: !existing };
}

/**
 * Sign-in
 * Verifies that a registered user exists in PostgreSQL.
 * The Firebase token is already validated by the middleware before this runs;
 * this function only looks up the local profile — it never writes to the DB.
 * Throws 404 if the user completed Firebase auth but never finished sign-up
 * against this backend.
 *
 * @param {import('firebase-admin').auth.DecodedIdToken} firebaseUser
 * @returns {Promise<import('@prisma/client').User>}
 */
async function loginUser(firebaseUser) {
  const user = await prisma.user.findUnique({
    where: { firebaseUid: firebaseUser.uid },
  });

  if (!user) {
    const err = new Error('User not registered. Please complete the sign-up flow.');
    err.status = 404;
    throw err;
  }

  return user;
}

/**
 * Returns a user by their internal database ID.
 * @param {string} id
 */
async function getUserById(id) {
  return prisma.user.findUnique({ where: { id } });
}

module.exports = { registerUser, loginUser, getUserById };
