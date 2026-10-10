const fs = require('fs');
const assert = require('assert');

function runTests() {
  console.log('Running Prompt Compliance Tests...');
  const data = fs.readFileSync('workflow_definitions_backup.json', 'utf8');
  const wf = JSON.parse(data);
  const nodes = wf.nodes || [];

  const globalNode = nodes.find(n => n.data && n.data.name === 'Global Node');
  const startNode = nodes.find(n => n.data && n.data.name === 'Start Call');
  const agentNode = nodes.find(n => n.data && n.data.name === 'Main Agenda and Questions');

  assert.ok(globalNode, 'Global Node must exist');
  assert.ok(startNode, 'Start Call node must exist');
  assert.ok(agentNode, 'Main Agenda and Questions node must exist');

  const globalPrompt = globalNode.data.prompt.toLowerCase();
  
  assert.ok(globalPrompt.includes('ame bazaar'), 'Must use AME Bazaar as canonical identity');
  assert.ok(!globalPrompt.includes('sam.'), 'Must not use the placeholder name Sam');

  assert.ok(globalPrompt.includes('ambey bazaar'), 'Must include Ambey Bazaar alias');
  assert.ok(globalPrompt.includes('tt showroom'), 'Must include TT showroom alias');
  assert.ok(globalPrompt.includes('kapdon ka showroom'), 'Must include Kapdon ka showroom alias');
  assert.ok(globalPrompt.includes('kapdon ki unchi wali dukaan'), 'Must include unchi wali dukaan alias');

  assert.ok(globalPrompt.includes('kaun?'), 'Must handle Kaun? / Kahan se?');
  
  assert.ok(globalPrompt.includes('recognition still fails'), 'Must handle failed recognition');

  assert.ok(globalPrompt.includes('wrong number'), 'Must handle wrong number');
  assert.ok(globalPrompt.includes('end the call'), 'Must gracefully end the call');

  assert.ok(globalPrompt.includes('invent prices, discounts'), 'Must strictly forbid inventing prices/offers');
  assert.ok(globalPrompt.includes('false claims of prior purchases'), 'Must strictly forbid false claims of prior purchases');
  
  const agentPrompt = agentNode.data.prompt.toLowerCase();
  assert.ok(agentPrompt.includes('never invent prices'), 'Agent Node must forbid inventing prices');
  
  console.log('Prompt Compliance Tests PASSED. All brand guidelines and safeguards are in place.');
}
runTests();
