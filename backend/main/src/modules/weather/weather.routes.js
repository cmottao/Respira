const { Router } = require('express');
const { verifyFirebaseToken } = require('../../middlewares/auth.middleware');
const { current } = require('./weather.controller');

const router = Router();

// requires auth to prevent open proxy abuse
router.get('/current', verifyFirebaseToken, current);

module.exports = router;
