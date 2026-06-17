const { Router } = require('express');
const { verifyFirebaseToken } = require('../../middlewares/auth.middleware');
const { nearby } = require('./places.controller');

const router = Router();

router.get('/nearby', verifyFirebaseToken, nearby); // nearby healthcare facilities

module.exports = router;
