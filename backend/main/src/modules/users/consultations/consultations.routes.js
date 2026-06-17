const { Router } = require('express');
const { verifyFirebaseToken } = require('../../../middlewares/auth.middleware');
const { create, list, show, update, remove } = require('./consultations.controller');

const router = Router();

// All routes require a valid Firebase ID token
router.post('/',      verifyFirebaseToken, create); // open consultation
router.get('/',       verifyFirebaseToken, list);   // history (optional ?childId=)
router.get('/:id',    verifyFirebaseToken, show);
router.patch('/:id',  verifyFirebaseToken, update); // close / update consultation
router.delete('/:id', verifyFirebaseToken, remove);

module.exports = router;
