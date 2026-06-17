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

// Child selector included in every query so the caller always knows which
// child name / age to display in the history list.
const CHILD_SELECT = { select: { id: true, firstName: true, lastName: true, birthDate: true } };

// Conversation messages, oldest first, included alongside the consultation.
const MESSAGES_INCLUDE = { orderBy: { createdAt: 'asc' } };

// ---------------------------------------------------------------------------
// Open a new consultation
// ---------------------------------------------------------------------------

/**
 * Opens a new consultation linked to a specific child.
 * All fields (title, status, risk_level, symptoms, possible_condition) are required.
 * The child must belong to the authenticated tutor.
 *
 * @param {string}  firebaseUid
 * @param {{ child_id, title, status, risk_level, symptoms, possible_condition, current_stage, started_at }} data
 */
async function createConsultation(firebaseUid, data) {
  const userId = await resolveUserId(firebaseUid);

  const child = await prisma.child.findFirst({
    where: { id: data.child_id, userId },
  });
  if (!child) {
    const err = new Error('Child profile not found.');
    err.status = 404;
    throw err;
  }

  return prisma.consultation.create({
    data: {
      userId,
      childId:           data.child_id,
      title:             data.title,
      status:            data.status,
      riskLevel:         data.risk_level,
      symptoms:          data.symptoms,
      possibleCondition: data.possible_condition,
      currentStage:      data.current_stage || null,
      startedAt:         new Date(data.started_at),
    },
    include: { child: CHILD_SELECT, messages: MESSAGES_INCLUDE },
  });
}

// ---------------------------------------------------------------------------
// Consultation history
// ---------------------------------------------------------------------------

/**
 * Returns all consultations for the authenticated tutor, newest first.
 * Optionally filtered by child via `childId` query-param.
 *
 * @param {string}  firebaseUid
 * @param {string|undefined} childId
 */
async function getConsultations(firebaseUid, childId) {
  const userId = await resolveUserId(firebaseUid);
  const where = { userId };
  if (childId) where.childId = childId;

  return prisma.consultation.findMany({
    where,
    orderBy: { startedAt: 'desc' },
    include: { child: CHILD_SELECT, messages: MESSAGES_INCLUDE },
  });
}

/**
 * Returns a single consultation with its report.
 * Throws 404 if it doesn't exist or doesn't belong to the tutor.
 *
 * @param {string} firebaseUid
 * @param {string} consultationId
 */
async function getConsultation(firebaseUid, consultationId) {
  const userId = await resolveUserId(firebaseUid);
  const consultation = await prisma.consultation.findFirst({
    where: { id: consultationId, userId },
    include: { child: CHILD_SELECT, messages: MESSAGES_INCLUDE },
  });
  if (!consultation) {
    const err = new Error('Consultation not found.');
    err.status = 404;
    throw err;
  }
  return consultation;
}

/**
 * Updates a consultation (e.g. closes it or sets risk level / possible condition).
 * Ownership enforced.
 *
 * @param {string} firebaseUid
 * @param {string} consultationId
 * @param {object} data
 */
async function updateConsultation(firebaseUid, consultationId, data) {
  const consultation = await getConsultation(firebaseUid, consultationId);

  const update = {};
  if (data.title             !== undefined) update.title             = data.title;
  if (data.status            !== undefined) update.status            = data.status;
  if (data.risk_level        !== undefined) update.riskLevel         = data.risk_level;
  if (data.symptoms          !== undefined) update.symptoms          = data.symptoms;
  if (data.possible_condition !== undefined) update.possibleCondition = data.possible_condition;
  if (data.current_stage     !== undefined) update.currentStage      = data.current_stage;
  if (data.closed_at         !== undefined) update.closedAt          = new Date(data.closed_at);

  // Closing flow — when a consultation is moved to CLOSED, stamp closedAt
  // automatically and mark the child healthy again (SICK -> HEALTHY).
  const isClosing = update.status === 'CLOSED';
  if (isClosing) update.closedAt = new Date();

  return prisma.$transaction(async (tx) => {
    const updated = await tx.consultation.update({
      where: { id: consultationId },
      data: update,
      include: { child: CHILD_SELECT, messages: MESSAGES_INCLUDE },
    });

    if (isClosing) {
      await tx.child.update({
        where: { id: consultation.childId },
        data: { status: 'HEALTHY' },
      });
    }

    return updated;
  });
}

/**
 * Deletes a consultation (ownership enforced).
 *
 * @param {string} firebaseUid
 * @param {string} consultationId
 */
async function deleteConsultation(firebaseUid, consultationId) {
  await getConsultation(firebaseUid, consultationId);
  await prisma.consultation.delete({ where: { id: consultationId } });
}

module.exports = {
  createConsultation,
  getConsultations,
  getConsultation,
  updateConsultation,
  deleteConsultation,
};
