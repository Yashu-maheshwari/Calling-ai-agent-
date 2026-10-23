/**
 * TelephonyAdapter Interface
 * Provider-neutral contract shared by Mock and Dograh adapters.
 */
class TelephonyAdapter {
  constructor() {
    if (this.constructor === TelephonyAdapter) {
      throw new Error("Cannot instantiate abstract TelephonyAdapter class directly.");
    }
  }

  async initiateCall(phone, context) { throw new Error("Method 'initiateCall()' must be implemented."); }
  async getCallStatus(runId) { throw new Error("Method 'getCallStatus()' must be implemented."); }
  async getCallResult(runId) { throw new Error("Method 'getCallResult()' must be implemented."); }
  async hangupCall(runId) { throw new Error("Method 'hangupCall()' must be implemented."); }
}

class MockTelephonyAdapter extends TelephonyAdapter {
  constructor() {
    super();
    this.calls = global.mockCallsMap = global.mockCallsMap || new Map();
  }

  async initiateCall(phone, context) {
    const runId = `mock_run_${Math.random().toString(36).substring(2, 9)}`;
    const roll = Math.random();
    let result = 'completed';
    let duration = 0;
    if (roll < 0.70) {
      duration = Math.floor(Math.random() * 50) + 10;
    } else if (roll < 0.85) {
      result = 'no-answer';
    } else if (roll < 0.95) {
      result = 'busy';
    } else {
      result = 'voicemail';
      duration = 15;
    }
    this.calls.set(runId, { phone, context, isCompleted: true, result, duration });
    return runId;
  }

  async getCallStatus(runId) {
    const call = this.calls.get(runId);
    return !call || call.isCompleted;
  }

  async getCallResult(runId) {
    const call = this.calls.get(runId);
    if (!call) return { call_duration: 0, call_result: 'error', error: 'Session not found' };
    return { call_duration: call.duration, call_result: call.result };
  }

  async hangupCall(runId) {
    const call = this.calls.get(runId);
    if (call) { call.isCompleted = true; call.result = 'user_hangup'; }
    return true;
  }
}

class DograhTelephonyAdapter extends TelephonyAdapter {
  constructor(config = {}) {
    super();
    this.apiEndpoint = String(config.apiEndpoint || '').replace(/\/$/, '');
    this.apiKey = config.apiKey;
    this.workflowId = config.workflowId || 1;
    if (!this.apiEndpoint) throw new Error('Dograh API endpoint is required');
    if (!this.apiKey) throw new Error('Dograh API key is required');
  }

  async initiateCall(phone, context) {
    if (phone === null || phone === undefined) throw new Error('Phone number is null or undefined');
    const phoneStr = String(phone).trim();
    if (!phoneStr) throw new Error('Phone number cannot be blank');

    const url = `${this.apiEndpoint}/api/v1/telephony/initiate-call`;
    const payload = { 
      workflow_id: Number(this.workflowId), 
      phone_number: phoneStr 
    };

    if (typeof UrlFetchApp !== 'undefined') {
      const dryRunActive = (typeof DRY_RUN !== 'undefined' && DRY_RUN === true) || (typeof global !== 'undefined' && global.DRY_RUN === true);
      if (dryRunActive) {
        throw new Error('CRITICAL SAFETY BLOCK: Real Dograh call attempted while DRY_RUN is true.');
      }
      let response;
      try {
        response = UrlFetchApp.fetch(url, {
          method: 'post',
          contentType: 'application/json',
          headers: { 'X-API-Key': this.apiKey },
          payload: JSON.stringify(payload),
          muteHttpExceptions: true
        });
      } catch (err) {
        throw new Error('Dograh request failed: ' + sanitizeProviderError(err && err.message ? err.message : err));
      }

      const code = response.getResponseCode();
      const text = response.getContentText() || '';
      if (code < 200 || code >= 300) {
        throw new Error('Dograh API returned HTTP ' + code + ': ' + sanitizeProviderError(text));
      }

      let data;
      try { data = JSON.parse(text); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
      const message = String(data.message || '');
      const match = message.match(/run name (WR-TEL-OUT-\d+)/i);
      if (!match) throw new Error('Unexpected Dograh initiate-call response');
      return match[1];
    }

    const fetch = global.fetch || require('node-fetch');
    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-API-Key': this.apiKey },
      body: JSON.stringify(payload)
    });
    if (!response.ok) {
      throw new Error(`Dograh API returned HTTP ${response.status}: ${sanitizeProviderError(await response.text())}`);
    }
    let data;
    try { data = await response.json(); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
    const message = String(data.message || '');
    const match = message.match(/run name (WR-TEL-OUT-\d+)/i);
    if (!match) throw new Error('Unexpected Dograh initiate-call response');
    return match[1];
  }

  async getCallStatus(runId) {
    const match = runId.match(/\d+/);
    if (!match) throw new Error('Invalid runId format for status polling');
    const numericId = match[0];
    const url = `${this.apiEndpoint}/api/v1/workflow/${this.workflowId}/runs/${numericId}`;
    
    if (typeof UrlFetchApp !== 'undefined') {
      const dryRunActive = (typeof DRY_RUN !== 'undefined' && DRY_RUN === true) || (typeof global !== 'undefined' && global.DRY_RUN === true);
      if (dryRunActive) {
        throw new Error('CRITICAL SAFETY BLOCK: Real Dograh status request blocked while DRY_RUN is true.');
      }
      let response;
      try {
        response = UrlFetchApp.fetch(url, {
          method: 'get',
          headers: { 'X-API-Key': this.apiKey },
          muteHttpExceptions: true
        });
      } catch (err) {
        throw new Error('Dograh status request failed: ' + sanitizeProviderError(err && err.message ? err.message : err));
      }
      const code = response.getResponseCode();
      const text = response.getContentText() || '';
      if (code < 200 || code >= 300) {
        throw new Error('Dograh API returned HTTP ' + code + ': ' + sanitizeProviderError(text));
      }
      let data;
      try { data = JSON.parse(text); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
      return !!data.is_completed;
    }

    const fetch = global.fetch || require('node-fetch');
    const response = await fetch(url, {
      method: 'GET',
      headers: { 'X-API-Key': this.apiKey }
    });
    if (!response.ok) {
      throw new Error(`Dograh API returned HTTP ${response.status}: ${sanitizeProviderError(await response.text())}`);
    }
    let data;
    try { data = await response.json(); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
    return !!data.is_completed;
  }

  async getCallResult(runId) {
    const match = runId.match(/\d+/);
    if (!match) throw new Error('Invalid runId format for result retrieval');
    const numericId = match[0];
    const url = `${this.apiEndpoint}/api/v1/workflow/${this.workflowId}/runs/${numericId}`;
    
    if (typeof UrlFetchApp !== 'undefined') {
      const dryRunActive = (typeof DRY_RUN !== 'undefined' && DRY_RUN === true) || (typeof global !== 'undefined' && global.DRY_RUN === true);
      if (dryRunActive) {
        throw new Error('CRITICAL SAFETY BLOCK: Real Dograh result request blocked while DRY_RUN is true.');
      }
      let response;
      try {
        response = UrlFetchApp.fetch(url, {
          method: 'get',
          headers: { 'X-API-Key': this.apiKey },
          muteHttpExceptions: true
        });
      } catch (err) {
        throw new Error('Dograh result request failed: ' + sanitizeProviderError(err && err.message ? err.message : err));
      }
      const code = response.getResponseCode();
      const text = response.getContentText() || '';
      if (code < 200 || code >= 300) {
        throw new Error('Dograh API returned HTTP ' + code + ': ' + sanitizeProviderError(text));
      }
      let data;
      try { data = JSON.parse(text); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
      
      const duration = data.usage_info && data.usage_info.call_duration_seconds !== undefined
        ? Math.round(data.usage_info.call_duration_seconds)
        : (data.cost_info && data.cost_info.call_duration_seconds !== undefined ? Math.round(data.cost_info.call_duration_seconds) : 0);
      
      let result = 'failed';
      const ctx = data.gathered_context || {};
      const disp = ctx.mapped_call_disposition || ctx.call_disposition || '';
      if (disp === 'completed' || disp === 'user_qualified') {
        result = 'completed';
      } else if (disp === 'busy') {
        result = 'busy';
      } else if (disp === 'no-answer') {
        result = 'no-answer';
      } else if (disp === 'voicemail') {
        result = 'voicemail';
      } else if (disp) {
        result = disp;
      }
      return { call_duration: duration, call_result: result };
    }

    const fetch = global.fetch || require('node-fetch');
    const response = await fetch(url, {
      method: 'GET',
      headers: { 'X-API-Key': this.apiKey }
    });
    if (!response.ok) {
      throw new Error(`Dograh API returned HTTP ${response.status}: ${sanitizeProviderError(await response.text())}`);
    }
    let data;
    try { data = await response.json(); } catch (err) { throw new Error('Dograh API returned invalid JSON'); }
    
    const duration = data.usage_info && data.usage_info.call_duration_seconds !== undefined
      ? Math.round(data.usage_info.call_duration_seconds)
      : (data.cost_info && data.cost_info.call_duration_seconds !== undefined ? Math.round(data.cost_info.call_duration_seconds) : 0);
    
    let result = 'failed';
    const ctx = data.gathered_context || {};
    const disp = ctx.mapped_call_disposition || ctx.call_disposition || '';
    if (disp === 'completed' || disp === 'user_qualified') {
      result = 'completed';
    } else if (disp === 'busy') {
      result = 'busy';
    } else if (disp === 'no-answer') {
      result = 'no-answer';
    } else if (disp === 'voicemail') {
      result = 'voicemail';
    } else if (disp) {
      result = disp;
    }
    return { call_duration: duration, call_result: result };
  }

  async hangupCall(runId) { return true; }
}

function sanitizeProviderError(value) {
  let text = String(value || '');
  text = text.replace(/Bearer\s+[^\s]+/gi, 'Bearer [REDACTED]');
  text = text.replace(/(api[-_]?key|authorization|token|secret)\s*[:=]\s*[^\s,;]+/gi, '$1=[REDACTED]');
  return text.substring(0, 500);
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = { TelephonyAdapter, MockTelephonyAdapter, DograhTelephonyAdapter, sanitizeProviderError };
}
