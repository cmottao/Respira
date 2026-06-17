const prisma = require('../../../config/prisma');

// ---------------------------------------------------------------------------
// Internal helper — resolves Firebase UID → internal User.id.
// ---------------------------------------------------------------------------
async function resolveUserId(firebaseUid) {
  const user = await prisma.user.findUnique({
    where: { firebaseUid },
    select: { id: true },
  });
  if (!user) {
    const err = new Error('Authenticated user not found in the database.');
    err.status = 404;
    throw err;
  }
  return user.id;
}

// ---------------------------------------------------------------------------
// Internal helper — builds the include block for child queries.
// Returns the nested condition objects instead of the raw junction rows.
// ---------------------------------------------------------------------------
const conditionsInclude = {
  conditions: {
    include: { condition: true },
  },
};

// ---------------------------------------------------------------------------
// CRUD for pediatric profiles
// ---------------------------------------------------------------------------

/**
 * Creates a new child profile linked to the authenticated tutor.
 * Accepts an optional `condition_ids` array to link fixed conditions.
 *
 * @param {string} firebaseUid
 * @param {object} data
 */
async function createChild(firebaseUid, data) {
  const userId = await resolveUserId(firebaseUid);

  const conditionIds = Array.isArray(data.condition_ids) ? data.condition_ids : [];

  return prisma.child.create({
    data: {
      userId,
      firstName: data.first_name,
      lastName:  data.last_name,
      birthDate: new Date(data.birth_date),
      weight:    data.weight,
      height:    data.height,
      gender:    data.gender,
      status:    data.status ?? 'HEALTHY',
      conditions: conditionIds.length
        ? {
            create: conditionIds.map((conditionId) => ({ conditionId })),
          }
        : undefined,
    },
    include: conditionsInclude,
  });
}

/**
 * Returns all child profiles that belong to the authenticated tutor.
 *
 * @param {string} firebaseUid
 */
async function getChildren(firebaseUid) {
  const userId = await resolveUserId(firebaseUid);
  return prisma.child.findMany({
    where: { userId },
    orderBy: { birthDate: 'asc' },
    include: conditionsInclude,
  });
}

/**
 * Returns a single child profile. Enforces ownership.
 *
 * @param {string} firebaseUid
 * @param {string} childId
 */
async function getChild(firebaseUid, childId) {
  const userId = await resolveUserId(firebaseUid);
  const child = await prisma.child.findFirst({
    where: { id: childId, userId },
    include: conditionsInclude,
  });
  if (!child) {
    const err = new Error('Child profile not found.');
    err.status = 404;
    throw err;
  }
  return child;
}

/**
 * Partially updates a child profile. Only the owning tutor can update it.
 * If `condition_ids` is provided, it fully replaces the linked conditions.
 *
 * @param {string} firebaseUid
 * @param {string} childId
 * @param {object} data
 */
async function updateChild(firebaseUid, childId, data) {
  await getChild(firebaseUid, childId);

  const update = {};
  if (data.first_name !== undefined) update.firstName = data.first_name;
  if (data.last_name  !== undefined) update.lastName  = data.last_name;
  if (data.birth_date !== undefined) update.birthDate = new Date(data.birth_date);
  if (data.weight     !== undefined) update.weight    = data.weight;
  if (data.height     !== undefined) update.height    = data.height;
  if (data.gender     !== undefined) update.gender    = data.gender;
  if (data.status     !== undefined) update.status    = data.status;

  if (Array.isArray(data.condition_ids)) {
    update.conditions = {
      deleteMany: {},
      create: data.condition_ids.map((conditionId) => ({ conditionId })),
    };
  }

  return prisma.child.update({
    where: { id: childId },
    data: update,
    include: conditionsInclude,
  });
}

/**
 * Deletes a child profile. Only the owning tutor can delete it.
 *
 * @param {string} firebaseUid
 * @param {string} childId
 */
async function deleteChild(firebaseUid, childId) {
  await getChild(firebaseUid, childId);
  await prisma.child.delete({ where: { id: childId } });
}

module.exports = { createChild, getChildren, getChild, updateChild, deleteChild };
