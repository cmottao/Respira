const prisma = require('../../config/prisma');

/**
 * Returns all fixed pre-existing conditions available in the system.
 */
async function getAllConditions() {
  return prisma.condition.findMany({
    orderBy: { name: 'asc' },
  });
}

module.exports = { getAllConditions };
