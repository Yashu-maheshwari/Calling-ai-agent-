const fs = require('fs');
const assert = require('assert');

function runHindiConversationQualityTests() {
  console.log('Running Hindi Conversation Quality & STT Regression Tests...');
  const data = fs.readFileSync('workflow_definitions_backup.json', 'utf8');
  const wf = JSON.parse(data);

  // 1. Verify STT Language and Turn Detection Settings
  const wfConfig = wf.workflow_configurations || {};
  assert.strictEqual(
    wfConfig.turn_start_min_words,
    1,
    'turn_start_min_words must be 1 for responsive 1-word Hindi turn triggers (e.g. haan ji)'
  );

  const sttConfig = wfConfig.model_configuration_v2_override?.byok?.pipeline?.stt;
  assert.ok(sttConfig, 'STT configuration must exist');
  assert.strictEqual(
    sttConfig.language,
    'hi-IN',
    'STT language must be strictly hi-IN (not unknown) to prevent Indic script hallucinations'
  );

  // 2. Locate Nodes
  const nodes = wf.nodes || [];
  const startNode = nodes.find(n => n.id === '1' || (n.data && n.data.name === 'Start Call'));
  const agentNode = nodes.find(n => n.id === '2' || (n.data && n.data.name === 'Main Agenda and Questions'));
  const globalNode = nodes.find(n => n.id === '0' || (n.data && n.data.name === 'Global Node'));

  assert.ok(startNode, 'Start Call node must exist');
  assert.ok(agentNode, 'Main Agenda node must exist');
  assert.ok(globalNode, 'Global node must exist');

  const startPrompt = startNode.data.prompt;
  const agentPrompt = agentNode.data.prompt;
  const globalPrompt = globalNode.data.prompt;

  // 3. Verify Short North Indian Replies Handling
  assert.ok(
    startPrompt.includes('Haan ji') && startPrompt.includes('Hello') && startPrompt.includes('Bataiye'),
    'Start Call prompt must explicitly handle "Haan ji", "Hello", and "Bataiye"'
  );
  assert.ok(
    startPrompt.includes('Kaun bol raha hai?'),
    'Start Call prompt must explicitly handle "Kaun bol raha hai?"'
  );

  // 4. Verify Saree Range & Karwa Chauth Introduction
  assert.ok(
    startPrompt.includes('saree collection') && startPrompt.includes('Karwa Chauth'),
    'Start Call prompt must introduce saree collection and Karwa Chauth after greeting acknowledgment'
  );

  // 5. Verify Prevention of Greeting Loops
  assert.ok(
    startPrompt.includes('repeat mat karna'),
    'Start Call prompt must strictly forbid repeating opening greeting on subsequent turns'
  );
  assert.ok(
    globalPrompt.includes('NEVER repeat the opening greeting'),
    'Global prompt must enforce NEVER repeating the opening greeting once conversation has started'
  );

  // 6. Verify Unclear Speech Single-Turn Fallback
  const expectedFallback = 'Ji, aapki baat thodi clear nahi aayi. Ek baar phir bataiye?';
  assert.ok(
    startPrompt.includes(expectedFallback),
    'Start Call prompt must include exact unclear speech fallback'
  );
  assert.ok(
    agentPrompt.includes(expectedFallback),
    'Main Agenda prompt must include exact unclear speech fallback'
  );
  assert.ok(
    globalPrompt.includes(expectedFallback),
    'Global prompt must include exact unclear speech fallback'
  );

  // 7. Verify WhatsApp Number and Store Location
  assert.ok(
    agentPrompt.includes('9953569533'),
    'Main Agenda prompt must contain official WhatsApp number 9953569533'
  );
  assert.ok(
    globalPrompt.includes('9953569533'),
    'Global prompt must contain official WhatsApp number 9953569533'
  );

  // 8. Verify Edge 1-2 Transition Condition
  const edges = wf.edges || [];
  const edge12 = edges.find(e => e.id === '1-2' || (e.source === '1' && e.target === '2'));
  assert.ok(edge12, 'Edge 1-2 must exist between Start Call and Main Agenda');
  assert.ok(
    !edge12.data.condition.includes('learned who you are speaking with'),
    'Edge 1-2 must not be blocked by learned who you are speaking with barrier'
  );
  assert.ok(
    edge12.data.condition.includes('responds with any acknowledgment'),
    'Edge 1-2 must allow transition as soon as customer acknowledges greeting'
  );

  console.log('Hindi Conversation Quality & STT Regression Tests PASSED (8/8 checks).');
}

runHindiConversationQualityTests();
