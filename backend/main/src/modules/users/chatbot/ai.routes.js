const { Router } = require('express');
const { verifyFirebaseToken } = require('../../../middlewares/auth.middleware');
const { sendMessage } = require('./ai.controller');

const router = Router();

router.post('/conversation/message', verifyFirebaseToken, sendMessage);

module.exports = router;
