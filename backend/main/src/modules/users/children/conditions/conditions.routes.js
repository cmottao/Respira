const { Router } = require('express');
const { verifyFirebaseToken } = require('../../../../middlewares/auth.middleware');
const { list, add, remove } = require('./conditions.controller');

// mergeParams: true makes :childId from the parent router available here
const router = Router({ mergeParams: true });

// All routes require a valid Firebase ID token
router.get('/',                    verifyFirebaseToken, list);    // list linked conditions
router.post('/',                   verifyFirebaseToken, add);     // link condition_ids to child
router.delete('/:conditionId',     verifyFirebaseToken, remove);  // unlink a condition

module.exports = router;
