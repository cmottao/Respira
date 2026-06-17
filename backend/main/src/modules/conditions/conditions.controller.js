const { getAllConditions } = require('./conditions.service');

/**
 * GET /api/v1/conditions
 * Returns all fixed pre-existing conditions available in the system.
 */
async function list(req, res, next) {
  try {
    const conditions = await getAllConditions();
    res.status(200).json({ conditions });
  } catch (error) {
    next(error);
  }
}

module.exports = { list };
