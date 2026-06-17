const { Router } = require('express');
const { verifyFirebaseToken } = require('../../../middlewares/auth.middleware');
const { create, list, show, update, remove } = require('./children.controller');

const router = Router();

// All routes require a valid Firebase ID token
router.post('/',     verifyFirebaseToken, create);
router.get('/',      verifyFirebaseToken, list);
router.get('/:id',   verifyFirebaseToken, show);
router.patch('/:id', verifyFirebaseToken, update);
router.delete('/:id',verifyFirebaseToken, remove);

module.exports = router;
