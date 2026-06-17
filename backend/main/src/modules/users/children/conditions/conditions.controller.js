const { getConditions, addConditions, removeCondition } = require('./conditions.service');

/**
 * GET /api/v1/children/:childId/conditions
 * Returns all fixed conditions linked to the child.
 */
async function list(req, res, next) {
  try {
    const conditions = await getConditions(req.firebaseUser.uid, req.params.childId);
    res.status(200).json({ conditions });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/v1/children/:childId/conditions
 * Links one or more fixed conditions to the child.
 * Body: { condition_ids: [uuid, ...] }
 */
async function add(req, res, next) {
  try {
    const { condition_ids } = req.body;
    if (!Array.isArray(condition_ids) || condition_ids.length === 0) {
      return res.status(400).json({ error: 'Field "condition_ids" must be a non-empty array.' });
    }
    const conditions = await addConditions(req.firebaseUser.uid, req.params.childId, condition_ids);
    res.status(200).json({ conditions });
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/v1/children/:childId/conditions/:conditionId
 * Unlinks a condition from the child.
 */
async function remove(req, res, next) {
  try {
    await removeCondition(req.firebaseUser.uid, req.params.childId, req.params.conditionId);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
}

module.exports = { list, add, remove };
