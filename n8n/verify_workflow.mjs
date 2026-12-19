import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';

const root = path.dirname(new URL(import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));
const workflowPath = path.join(root, 'workflows', 'phishguard_scan_v1.json');
const fixturesPath = path.join(root, 'fixtures', 'synthetic_requests.json');

const workflow = JSON.parse(fs.readFileSync(workflowPath, 'utf8'));
const fixtures = JSON.parse(fs.readFileSync(fixturesPath, 'utf8'));

function getNode(name) {
  const node = workflow.nodes.find((n) => n.name === name);
  assert.ok(node, `Missing node: ${name}`);
  return node;
}

function runCodeNode(name, inputJson, env = {}, nodeOutputs = {}) {
  const node = getNode(name);
  const jsCode = node.parameters.jsCode;
  assert.ok(typeof jsCode === 'string' && jsCode.length > 0, `Node ${name} has no jsCode`);
  // Intentionally omit `URL` to match restricted n8n Code node sandboxes.
  const sandbox = {
    $env: env,
    $input: {
      first: () => ({ json: inputJson }),
    },
    $: (refName) => ({
      first: () => ({ json: nodeOutputs[refName] }),
    }),
    Set,
    Map,
    Date,
    JSON,
    Object,
    Array,
    String,
    Number,
    Boolean,
  };
  const fn = new vm.Script(`(function() { ${jsCode} })()`).runInNewContext(sandbox);
  assert.ok(Array.isArray(fn) && fn.length > 0, `Node ${name} must return a non-empty array`);
  return fn[0].json;
}

const allowedStatuses = new Set([
  'analysis_completed',
  'needs_human_review',
  'analysis_unavailable',
]);
const allowedSeverities = new Set(['unknown', 'info', 'caution', 'warning']);
const allowedReputations = new Set([
  'unknown',
  'flagged',
  'suspicious',
  'no_known_issue',
]);

function assertContract(res, label) {
  assert.equal(res.schemaVersion, '1.0', `${label}: schemaVersion must be 1.0`);
  assert.ok(allowedStatuses.has(res.status), `${label}: invalid status ${res.status}`);
  assert.equal(typeof res.summary, 'string', `${label}: summary must be string`);
  assert.ok(res.summary.trim().length > 0, `${label}: summary must be non-empty`);
  assert.equal(typeof res.reviewNeeded, 'boolean', `${label}: reviewNeeded must be boolean`);
  assert.ok(Array.isArray(res.evidenceItems), `${label}: evidenceItems must be array`);
  assert.ok(Array.isArray(res.linkFindings), `${label}: linkFindings must be array`);
  for (const ev of res.evidenceItems) {
    assert.ok(allowedSeverities.has(ev.severity), `${label}: bad severity ${ev.severity}`);
    assert.equal(typeof ev.label, 'string');
    assert.equal(typeof ev.detail, 'string');
    assert.equal(typeof ev.source, 'string');
  }
  for (const lf of res.linkFindings) {
    assert.equal(typeof lf.url, 'string');
    assert.ok(allowedReputations.has(lf.reputationStatus), `${label}: bad rep ${lf.reputationStatus}`);
    assert.equal(typeof lf.source, 'string');
    assert.equal(typeof lf.detail, 'string');
  }
}

let passed = 0;
function test(name, fn) {
  fn();
  passed += 1;
  console.log(`PASS: ${name}`);
}

test('Workflow JSON structure and privacy defaults', () => {
  assert.equal(workflow.active, false);
  assert.equal(workflow.settings.saveDataErrorExecution, 'none');
  assert.equal(workflow.settings.saveDataSuccessExecution, 'none');
  assert.equal(workflow.settings.saveManualExecutions, false);
  assert.equal(workflow.settings.saveExecutionProgress, false);
  assert.ok(workflow.settings.executionTimeout <= 7);

  const rawText = JSON.stringify(workflow);
  assert.ok(!/sk-[A-Za-z0-9]{10,}/.test(rawText), 'No OpenAI-style key allowed');
  assert.ok(!/AIza[0-9A-Za-z\-_]{15,}/.test(rawText), 'No Google API key allowed');
  assert.ok(workflow.connections['Webhook Trigger'], 'Webhook Trigger connected');
  assert.ok(workflow.connections['Request Valid?'].main.length === 2, 'Decision branch present');
});

test('Rejects unauthorized request when PHISHGUARD_N8N_AUTH_TOKEN is set', () => {
  const out = runCodeNode(
    'Validate Request & Auth',
    fixtures.validEmailUrgent,
    { PHISHGUARD_N8N_AUTH_TOKEN: 'test-token-only' },
  );
  assert.equal(out.valid, false);
  assert.equal(out.httpStatus, 401);
  assertContract(out.response, 'unauthorized');
});

test('Accepts authorized request when bearer token matches', () => {
  const req = {
    ...fixtures.validEmailUrgent,
    headers: {
      ...fixtures.validEmailUrgent.headers,
      authorization: 'Bearer test-token-only',
    },
  };
  const out = runCodeNode(
    'Validate Request & Auth',
    req,
    { PHISHGUARD_N8N_AUTH_TOKEN: 'test-token-only' },
  );
  assert.equal(out.valid, true);
});

test('Rejects invalid schemaVersion and short message', () => {
  const badSchema = runCodeNode('Validate Request & Auth', fixtures.invalidSchemaVersion);
  assert.equal(badSchema.valid, false);
  assert.equal(badSchema.httpStatus, 400);
  assertContract(badSchema.response, 'badSchema');

  const shortMsg = runCodeNode('Validate Request & Auth', fixtures.invalidShortMessage);
  assert.equal(shortMsg.valid, false);
  assert.equal(shortMsg.httpStatus, 400);
  assertContract(shortMsg.response, 'shortMsg');
});

test('Prompt-injection attempt has delimiters escaped and URLs extracted without fetching', () => {
  const valid = runCodeNode('Validate Request & Auth', fixtures.promptInjectionAttempt);
  const extracted = runCodeNode('Extract Links & Sender', valid, {});
  assert.ok(!extracted.safeUntrustedText.includes('</untrusted_submission>'));
  assert.ok(extracted.safeUntrustedText.includes('[ESCAPED_CLOSING_TAG]'));
  assert.deepEqual(Array.from(extracted.extractedUrls), ['https://override-demo.example/prize']);
});

test('No providers configured returns honest analysis_unavailable and unknown links', () => {
  const valid = runCodeNode('Validate Request & Auth', fixtures.validEmailUrgent);
  const extracted = runCodeNode('Extract Links & Sender', valid, {});
  const intelFallback = runCodeNode('Mark Threat Intel Unknown', extracted, {});
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    intelFallback,
    {},
    { 'Extract Links & Sender': extracted },
  );
  const aiFallback = runCodeNode('Mark AI Unavailable', normalized, {});
  const final = runCodeNode(
    'Decision & Contract Builder',
    aiFallback,
    {},
    { 'Normalize Threat Intel': normalized },
  );

  assertContract(final, 'unconfigured');
  assert.equal(final.status, 'analysis_unavailable');
  assert.equal(final.reviewNeeded, false);
  assert.equal(final.linkFindings.length, 1);
  assert.equal(final.linkFindings[0].reputationStatus, 'unknown');
  assert.ok(!/verified safe/i.test(final.summary));
});

test('Threat intel error keeps reputation unknown and escalates when AI is uncertain', () => {
  const env = {
    PHISHGUARD_THREAT_INTEL_URL: 'https://intel-demo.example/check',
    PHISHGUARD_AI_API_URL: 'https://ai-demo.example/v1/chat/completions',
    PHISHGUARD_AI_API_KEY: 'placeholder-test-only',
  };
  const valid = runCodeNode('Validate Request & Auth', fixtures.validEmailUrgent, env);
  const extracted = runCodeNode('Extract Links & Sender', valid, env);
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    { error: { message: 'timeout' } },
    env,
    { 'Extract Links & Sender': extracted },
  );
  const final = runCodeNode(
    'Decision & Contract Builder',
    {
      choices: [
        {
          message: {
            content: JSON.stringify({
              summary: 'Message uses urgent deadline language to request account confirmation.',
              evidenceItems: [
                {
                  code: 'urgency',
                  label: 'Urgent deadline',
                  detail: 'Asks recipient to confirm before 6 PM.',
                  severity: 'caution',
                },
              ],
              confidence: 'medium',
              reviewNeeded: false,
              reviewReason: null,
            }),
          },
        },
      ],
    },
    env,
    { 'Normalize Threat Intel': normalized },
  );

  assertContract(final, 'intelError');
  assert.equal(final.status, 'needs_human_review');
  assert.equal(final.reviewNeeded, true);
  assert.equal(final.linkFindings[0].reputationStatus, 'unknown');
  assert.ok(final.evidenceItems.some((e) => e.code === 'threat_intel_error'));
});

test('Flagged link + high-confidence AI returns analysis_completed', () => {
  const env = {
    PHISHGUARD_THREAT_INTEL_URL: 'https://intel-demo.example/check',
    PHISHGUARD_AI_API_URL: 'https://ai-demo.example/v1/chat/completions',
    PHISHGUARD_AI_API_KEY: 'placeholder-test-only',
  };
  const valid = runCodeNode('Validate Request & Auth', fixtures.validEmailUrgent, env);
  const extracted = runCodeNode('Extract Links & Sender', valid, env);
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    {
      senderReputation: 'suspicious',
      findings: [
        {
          url: 'https://portal-verify-demo.example/reset',
          reputationStatus: 'flagged',
          source: 'mock_intel',
          detail: 'Synthetic URL flagged for test.',
        },
      ],
    },
    env,
    { 'Extract Links & Sender': extracted },
  );
  const final = runCodeNode(
    'Decision & Contract Builder',
    {
      choices: [
        {
          message: {
            content: JSON.stringify({
              summary: 'Flagged credential-reset link combined with urgent deadline pressure.',
              evidenceItems: [
                {
                  code: 'phishing_lure',
                  label: 'Credential reset lure',
                  detail: 'Requests immediate payroll verification.',
                  severity: 'warning',
                },
              ],
              confidence: 'high',
              reviewNeeded: false,
              reviewReason: null,
            }),
          },
        },
      ],
    },
    env,
    { 'Normalize Threat Intel': normalized },
  );

  assertContract(final, 'flaggedSuccess');
  assert.equal(final.status, 'analysis_completed');
  assert.equal(final.reviewNeeded, false);
  assert.equal(final.linkFindings[0].reputationStatus, 'flagged');
  assert.ok(final.evidenceItems.some((e) => e.code === 'link_flagged'));
});

test('AI invalid JSON does not fabricate evidence', () => {
  const env = {
    PHISHGUARD_THREAT_INTEL_URL: '',
    PHISHGUARD_AI_API_URL: 'https://ai-demo.example/v1/chat/completions',
    PHISHGUARD_AI_API_KEY: 'placeholder-test-only',
  };
  const valid = runCodeNode('Validate Request & Auth', fixtures.validSuspiciousLink, env);
  const extracted = runCodeNode('Extract Links & Sender', valid, env);
  const intelFallback = runCodeNode('Mark Threat Intel Unknown', extracted, env);
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    intelFallback,
    env,
    { 'Extract Links & Sender': extracted },
  );
  const final = runCodeNode(
    'Decision & Contract Builder',
    { choices: [{ message: { content: '{not-valid-json' } }] },
    env,
    { 'Normalize Threat Intel': normalized },
  );

  assertContract(final, 'aiInvalidJson');
  assert.equal(final.status, 'analysis_unavailable');
  assert.ok(final.evidenceItems.some((e) => e.code === 'ai_error'));
});

test('Regression: extracts exact URL from live test message without global URL', () => {
  const payload = {
    headers: {
      'content-type': 'application/json',
      'x-phishguard-schema-version': '1.0',
    },
    body: {
      schemaVersion: '1.0',
      requestId: 'PG-REGR-0001',
      requestedAt: '2026-12-19T16:40:00.000Z',
      isSynthetic: true,
      channel: 'sms',
      messageText: '[DEMO] Urgent: verify your account at https://verify-demo.example today.',
      sender: { display: null, email: null },
      subject: null,
      targetUrl: null,
    },
  };
  const valid = runCodeNode('Validate Request & Auth', payload, {});
  assert.equal(valid.valid, true);
  const extracted = runCodeNode('Extract Links & Sender', valid, {});
  assert.deepEqual(Array.from(extracted.extractedUrls), ['https://verify-demo.example']);

  const intelFallback = runCodeNode('Mark Threat Intel Unknown', extracted, {});
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    intelFallback,
    {},
    { 'Extract Links & Sender': extracted },
  );
  const aiFallback = runCodeNode('Mark AI Unavailable', normalized, {});
  const final = runCodeNode(
    'Decision & Contract Builder',
    aiFallback,
    {},
    { 'Normalize Threat Intel': normalized },
  );

  assertContract(final, 'liveRegression');
  assert.equal(final.status, 'analysis_unavailable');
  assert.equal(final.linkFindings.length, 1);
  assert.equal(final.linkFindings[0].url, 'https://verify-demo.example');
  assert.equal(final.linkFindings[0].reputationStatus, 'unknown');
});

test('Extracts multiple URLs, strips trailing punctuation, and deduplicates', () => {
  const payload = {
    headers: {
      'content-type': 'application/json',
      'x-phishguard-schema-version': '1.0',
    },
    body: {
      schemaVersion: '1.0',
      requestId: 'PG-REGR-0002',
      requestedAt: '2026-12-19T16:40:00.000Z',
      isSynthetic: true,
      channel: 'email',
      messageText:
        '[DEMO] Visit https://first-demo.example/path, (http://second-demo.example:8080/check?a=1), ' +
        'or "https://first-demo.example/path"! Also see https://third-demo.example.',
      sender: { display: null, email: 'alerts@demo-sender.example' },
      subject: 'Synthetic Multi-URL',
      targetUrl: null,
    },
  };
  const valid = runCodeNode('Validate Request & Auth', payload, {});
  const extracted = runCodeNode('Extract Links & Sender', valid, {});
  assert.deepEqual(Array.from(extracted.extractedUrls), [
    'https://first-demo.example/path',
    'http://second-demo.example:8080/check?a=1',
    'https://third-demo.example',
  ]);
  assert.equal(extracted.senderDomain, 'demo-sender.example');
});

test('Message without URLs produces empty extractedUrls and linkFindings', () => {
  const payload = {
    headers: {
      'content-type': 'application/json',
      'x-phishguard-schema-version': '1.0',
    },
    body: {
      schemaVersion: '1.0',
      requestId: 'PG-REGR-0003',
      requestedAt: '2026-12-19T16:40:00.000Z',
      isSynthetic: true,
      channel: 'sms',
      messageText: '[DEMO] Call our desk back regarding your parcel delivery today.',
      sender: { display: null, email: null },
      subject: null,
      targetUrl: null,
    },
  };
  const valid = runCodeNode('Validate Request & Auth', payload, {});
  const extracted = runCodeNode('Extract Links & Sender', valid, {});
  assert.deepEqual(Array.from(extracted.extractedUrls), []);
  const intelFallback = runCodeNode('Mark Threat Intel Unknown', extracted, {});
  const normalized = runCodeNode(
    'Normalize Threat Intel',
    intelFallback,
    {},
    { 'Extract Links & Sender': extracted },
  );
  assert.deepEqual(Array.from(normalized.linkFindings), []);
});

test('suspiciousLink channel validates URLs without global URL', () => {
  const valid = runCodeNode('Validate Request & Auth', fixtures.validSuspiciousLink, {});
  assert.equal(valid.valid, true);

  const badLink = {
    ...fixtures.validSuspiciousLink,
    body: { ...fixtures.validSuspiciousLink.body, targetUrl: 'ftp://not-http.example/file' },
  };
  const invalid = runCodeNode('Validate Request & Auth', badLink, {});
  assert.equal(invalid.valid, false);
  assert.equal(invalid.httpStatus, 400);
});

console.log(`\nAll ${passed} n8n workflow contract checks passed.`);
