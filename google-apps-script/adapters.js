/**
 * TelephonyAdapter Interface
 * Defines the contract that all telephony gateway adapters must implement.
 */
class TelephonyAdapter {
  constructor() {
    if (this.constructor === TelephonyAdapter) {
      throw new Error("Cannot instantiate abstract TelephonyAdapter class directly.");
    }
  }

  async initiateCall(phone, context) {
    throw new Error("Method 'initiateCall()' must be implemented.");
  }

  async getCallStatus(runId) {
    throw new Error("Method 'getCallStatus()' must be implemented.");
  }

  async getCallResult(runId) {
    throw new Error("Method 'getCallResult()' must be implemented.");
  }

  async hangupCall(runId) {
    throw new Error("Method 'hangupCall()' must be implemented.");
  }
}

/**
 * MockTelephonyAdapter
 * Simulates call sessions and returns mock results instantly for dry-runs.
 */
class MockTelephonyAdapter extends TelephonyAdapter {
  constructor() {
    super();
    this.calls = new Map();
  }

  async initiateCall(phone, context) {
    const runId = `mock_run_${Math.random().toString(36).substring(2, 9)}`;
    const roll = Math.random();
    let result = 'completed';
    let duration = 0;

    if (roll < 0.70) {
      result = 'completed';
      duration = Math.floor(Math.random() * 50) + 10;
    } else if (roll < 0.85) {
      result = 'no-answer';
      duration = 0;
    } else if (roll < 0.95) {
      result = 'busy';
      duration = 0;
    } else {
      result = 'voicemail';
      duration = 15;
    }

    this.calls.set(runId, { phone, context, isCompleted: true, result, duration });
    return runId;
  }

  async getCallStatus(runId) {
    const call = this.calls.get(runId);
    if (!call) return true;
    return call.isCompleted;
  }

  async getCallResult(runId) {
    const call = this.calls.get(runId);
    if (!call) {
      return { call_duration: 0, call_result: 'error', error: 'Session not found' };
    }
    return { call_duration: call.duration, call_result: call.result };
  }

  async hangupCall(runId) {
    const call = this.calls.get(runId);
    if (call) {
      call.isCompleted = true;
      call.result = 'user_hangup';
    }
    return true;
  }
}

/**
 * DograhTelephonyAdapter
 * Implementation of TelephonyAdapter for Dograh / Cloudonix API Gateway.
 */
class DograhTelephonyAdapter extends TelephonyAdapter {
  constructor(config = {}) {
    super();
    this.apiEndpoint = config.apiEndpoint || 'http://localhost:8000';
    this.apiKey = config.apiKey;
    this.workflowId = config.workflowId || 1;

    if (!this.apiKey) {
      throw new Error("API Key (apiKey) is required for DograhTelephonyAdapter");
    }
  }

  async initiateCall(phone, context) {
    const url = `${this.apiEndpoint}/api/v1/telephony/initiate-call`;
    const payload = {
      workflow_id: this.workflowId,
      phone_number: phone
    };

    if (typeof UrlFetchApp !== 'undefined') {
      // Google Apps Script runtime environment
      const options = {
        method: 'post',
        contentType: 'application/json',
        headers: {
          'X-API-Key': this.apiKey
        },
        payload: JSON.stringify(payload),
        muteHttpExceptions: true
      };
      const response = UrlFetchApp.fetch(url, options);
      const code = response.getResponseCode();
      const text = response.getContentText();
      
      if (code !== 200) {
        throw new Error("Dograh API returned HTTP " + code + ": " + text);
      }
      
      const data = JSON.parse(text);
      const match = data.message.match(/run name (WR-TEL-OUT-\d+)/);
      if (!match) {
        throw new Error("Unexpected response message format: " + data.message);
      }
      return match[1];
    } else {
      // Node.js/Test environment
      const fetch = global.fetch || require('node-fetch');
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': this.apiKey
        },
        body: JSON.stringify(payload)
      });

      if (!response.ok) {
        const text = await response.text();
        throw new Error(`Dograh API returned HTTP ${response.status}: ${text}`);
      }

      const data = await response.json();
      const match = data.message.match(/run name (WR-TEL-OUT-\d+)/);
      if (!match) {
        throw new Error(`Unexpected initiate-call response message format: ${data.message}`);
      }
      return match[1];
    }
  }

  async getCallStatus(runId) {
    return true;
  }

  async getCallResult(runId) {
    return { call_duration: 0, call_result: 'completed' };
  }

  async hangupCall(runId) {
    return true;
  }
}

// Module exports for Node.js test environment
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    TelephonyAdapter,
    MockTelephonyAdapter,
    DograhTelephonyAdapter
  };
}
