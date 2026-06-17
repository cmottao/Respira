const { Router } = require('express');
const { verifyFirebaseToken } = require('../../middlewares/auth.middleware');
const { signUp, signIn, me } = require('./auth.controller');

const router = Router();

// All routes require a valid Firebase ID token
router.post('/signup', verifyFirebaseToken, signUp); // register user in DB after Firebase sign-up
router.post('/signin', verifyFirebaseToken, signIn); // verify session after Firebase sign-in
router.get('/me',      verifyFirebaseToken, me);     // returns current user profile

module.exports = router;
