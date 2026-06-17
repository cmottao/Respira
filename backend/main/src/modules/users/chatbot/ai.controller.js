const { sendConversationMessage } = require('./ai.service');

/**
 * POST /api/v1/chatbot/conversation/message
 * Forwards a conversation message to the AI service.
 */
async function sendMessage(req, res, next) {
  try {
    const data = await sendConversationMessage(req.body);
    res.status(200).json(data);
  } catch (error) {
    next(error);
  }
}

module.exports = { sendMessage };
