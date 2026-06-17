const {
  createChild,
  getChildren,
  getChild,
  updateChild,
  deleteChild,
} = require('./children.service');

/**
 * POST /api/v1/children
 * Creates a new pediatric profile for the authenticated tutor.
 */
async function create(req, res, next) {
  try {
    const child = await createChild(req.firebaseUser.uid, req.body);
    res.status(201).json({ child });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/v1/children
 * Returns all pediatric profiles belonging to the authenticated tutor.
 */
async function list(req, res, next) {
  try {
    const children = await getChildren(req.firebaseUser.uid);
    res.status(200).json({ children });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/v1/children/:id
 * Returns a single pediatric profile by ID (must belong to the tutor).
 */
async function show(req, res, next) {
  try {
    const child = await getChild(req.firebaseUser.uid, req.params.id);
    res.status(200).json({ child });
  } catch (error) {
    next(error);
  }
}

/**
 * PATCH /api/v1/children/:id
 * Partially updates a pediatric profile (only provided fields are changed).
 */
async function update(req, res, next) {
  try {
    const child = await updateChild(req.firebaseUser.uid, req.params.id, req.body);
    res.status(200).json({ child });
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/v1/children/:id
 * Deletes a pediatric profile (must belong to the tutor).
 */
async function remove(req, res, next) {
  try {
    await deleteChild(req.firebaseUser.uid, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
}

module.exports = { create, list, show, update, remove };
