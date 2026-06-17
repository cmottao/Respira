const prisma = require('../../../config/prisma');

const AI_SERVICE_URL = process.env.AI_SERVICE_URL || 'http://localhost:8000';

function buildAiServiceUrl(pathname) {
  const base = AI_SERVICE_URL.replace(/\/+$/, '');
  return `${base}${pathname}`;
}

// ---------------------------------------------------------------------------
// Low-level HTTP call to the FastAPI AI service.
// ---------------------------------------------------------------------------
async function callAiService(payload) {
  const response = await fetch(buildAiServiceUrl('/conversation/message'), {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
  });

  if (!response.ok) {
    let message = 'AI service unavailable. Try again later.';
    try {
      const body = await response.json();
      if (body && body.detail) {
        // FastAPI returns `detail` as a string for HTTPException, or as an
        // array of validation objects for 422 responses.
        message = typeof body.detail === 'string' ? body.detail : JSON.stringify(body.detail);
      }
    } catch (error) {
      // Ignore invalid JSON error bodies.
    }

    const err = new Error(message);
    err.status = response.status >= 400 && response.status < 500 ? response.status : 502;
    throw err;
  }

  return response.json();
}

// Include block to read the child's conditions as nested objects (matches the
// pattern used in children.service.js).
const conditionsInclude = {
  conditions: {
    include: { condition: true },
  },
};

// ---------------------------------------------------------------------------
// Conversation message — full business logic.
// ---------------------------------------------------------------------------

/**
 * Handles an incoming chat message for an active consultation:
 *  - validates the consultation is ACTIVE and its child exists,
 *  - builds the AI request from the child, consultation and prior history,
 *  - calls the AI service,
 *  - persists the user + assistant messages and updates the consultation and
 *    child inside a single transaction,
 *  - returns only the AI response payload.
 *
 * @param {{ consultation_id: string, user_message: string }} body
 */
async function sendConversationMessage(body) {
  const { consultation_id: consultationId, user_message: userMessage } = body || {};

  if (!consultationId || !userMessage || typeof userMessage !== 'string' || !userMessage.trim()) {
    const err = new Error('consultation_id and user_message are required.');
    err.status = 400;
    throw err;
  }

  // --- Validate state ---
  const consultation = await prisma.consultation.findUnique({
    where: { id: consultationId },
    include: {
      messages: { orderBy: { createdAt: 'asc' } },
      child: { include: conditionsInclude },
    },
  });

  if (!consultation) {
    const err = new Error('Consultation not found.');
    err.status = 404;
    throw err;
  }
  if (consultation.status !== 'ACTIVE') {
    const err = new Error('Consultation is not active.');
    err.status = 409;
    throw err;
  }
  if (!consultation.child) {
    const err = new Error('Child profile not found.');
    err.status = 404;
    throw err;
  }

  // --- Conversation history (prior messages, oldest first) ---
  const history = consultation.messages.map((m) => ({
    role: m.role === 'ASSISTANT' ? 'assistant' : 'user',
    content: m.content,
  }));

  // --- Build AI request ---
  const { child } = consultation;
  const payload = {
    child: {
      name: child.firstName,
      birth_date: child.birthDate.toISOString().slice(0, 10),
      sex: String(child.gender).toUpperCase(),
      conditions: child.conditions.map((c) => c.condition.name),
    },
    consultation: {
      // The AI service expects these as enum values or null — never an empty
      // string (a freshly opened consultation has no stage / risk yet).
      risk_level: consultation.riskLevel || null,
      symptoms: consultation.symptoms ?? [],
      possible_condition: consultation.possibleCondition || null,
      stage: consultation.currentStage || null,
    },
    chat_history: history,
    user_message: userMessage,
  };

  // --- Call AI service (outside the transaction) ---
  const ai = await callAiService(payload);

  // --- Persist everything atomically ---
  await prisma.$transaction(async (tx) => {
    await tx.message.create({
      data: {
        consultationId: consultation.id,
        role: 'USER',
        content: userMessage,
      },
    });

    await tx.message.create({
      data: {
        consultationId: consultation.id,
        role: 'ASSISTANT',
        content: ai.assistant_message,
      },
    });

    const update = {};
    if (ai.risk_level != null) update.riskLevel = ai.risk_level;
    if (ai.possible_condition != null) update.possibleCondition = ai.possible_condition;
    if (ai.symptoms != null) update.symptoms = ai.symptoms;
    if (ai.recommendations != null) update.recommendations = ai.recommendations;
    if (ai.stage != null) update.currentStage = ai.stage;

    await tx.consultation.update({ where: { id: consultation.id }, data: update });

    await tx.child.update({
      where: { id: consultation.childId },
      data: { status: 'SICK' },
    });
  });

  // --- Event for future notification integrations ---
  if (ai.risk_level === 'HIGH') {
    console.error('[chatbot] HIGH risk consultation', consultation.id);
  }

  return ai;
}

module.exports = { sendConversationMessage };
