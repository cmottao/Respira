const {
  createConsultation,
  getConsultations,
  getConsultation,
  updateConsultation,
  deleteConsultation,
} = require('./consultations.service');

/**
 * POST /api/v1/consultations
 * Opens a new consultation session for a child.
 */
async function create(req, res, next) {
  try {
    const consultation = await createConsultation(req.firebaseUser.uid, req.body);
    res.status(201).json({ consultation });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/v1/consultations
 * Returns the chronological consultation history for the authenticated tutor.
 * Accepts optional query param: ?childId=<uuid>
 */
async function list(req, res, next) {
  try {
    const consultations = await getConsultations(req.firebaseUser.uid, req.query.childId);
    res.status(200).json({ consultations });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/v1/consultations/:id
 * Returns a single consultation with its report.
 */
async function show(req, res, next) {
  try {
    const consultation = await getConsultation(req.firebaseUser.uid, req.params.id);
    res.status(200).json({ consultation });
  } catch (error) {
    next(error);
  }
}

/**
 * PATCH /api/v1/consultations/:id
 * Updates a consultation (close it, set risk level, possible condition, etc.).
 */
async function update(req, res, next) {
  try {
    const consultation = await updateConsultation(
      req.firebaseUser.uid,
      req.params.id,
      req.body,
    );
    res.status(200).json({ consultation });
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/v1/consultations/:id
 * Deletes a consultation (must belong to the tutor).
 */
async function remove(req, res, next) {
  try {
    await deleteConsultation(req.firebaseUser.uid, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
}

module.exports = { create, list, show, update, remove };
