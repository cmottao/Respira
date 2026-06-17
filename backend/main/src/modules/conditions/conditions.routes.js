const { Router } = require('express');
const { verifyFirebaseToken } = require('../../middlewares/auth.middleware');
const { list } = require('./conditions.controller');

const router = Router();

// Returns the 6 fixed pre-existing conditions — requires authentication
router.get('/', verifyFirebaseToken, list);

module.exports = router;
