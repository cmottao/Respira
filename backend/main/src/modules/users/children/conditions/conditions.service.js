const prisma = require('../../../../config/prisma');

// ---------------------------------------------------------------------------
// Internal helpers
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

/**
 * Verifies that the child exists and belongs to the authenticated tutor.
 * Throws 404 otherwise.
 */
async function verifyChildOwnership(userId, childId) {
  const child = await prisma.child.findFirst({
    where: { id: childId, userId },
    select: { id: true },
  });
  if (!child) {
    const err = new Error('Child profile not found.');
    err.status = 404;
    throw err;
  }
}

// ---------------------------------------------------------------------------
// Manage condition links for a child (via child_has_condition)
// ---------------------------------------------------------------------------

/**
 * Returns all conditions linked to a child.
 *
 * @param {string} firebaseUid
 * @param {string} childId
 */
async function getConditions(firebaseUid, childId) {
  const userId = await resolveUserId(firebaseUid);
  await verifyChildOwnership(userId, childId);

  const links = await prisma.childHasCondition.findMany({
    where: { childId },
    include: { condition: true },
    orderBy: { condition: { name: 'asc' } },
  });

  return links.map((link) => link.condition);
}

/**
 * Links one or more fixed conditions to a child.
 * Already-existing links are ignored (upsert-style via skipDuplicates).
 *
 * @param {string} firebaseUid
 * @param {string} childId
 * @param {string[]} conditionIds
 */
async function addConditions(firebaseUid, childId, conditionIds) {
  const userId = await resolveUserId(firebaseUid);
  await verifyChildOwnership(userId, childId);

  await prisma.childHasCondition.createMany({
    data: conditionIds.map((conditionId) => ({ childId, conditionId })),
    skipDuplicates: true,
  });

  return getConditions(firebaseUid, childId);
}

/**
 * Unlinks a single condition from a child.
 *
 * @param {string} firebaseUid
 * @param {string} childId
 * @param {string} conditionId
 */
async function removeCondition(firebaseUid, childId, conditionId) {
  const userId = await resolveUserId(firebaseUid);
  await verifyChildOwnership(userId, childId);

  const link = await prisma.childHasCondition.findUnique({
    where: { childId_conditionId: { childId, conditionId } },
  });
  if (!link) {
    const err = new Error('Condition not linked to this child.');
    err.status = 404;
    throw err;
  }

  await prisma.childHasCondition.delete({
    where: { childId_conditionId: { childId, conditionId } },
  });
}

module.exports = { getConditions, addConditions, removeCondition };
