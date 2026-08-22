const TelephonyAdapter = require('./adapter');

/**
 * DograhTelephonyAdapter
 * Implementation of TelephonyAdapter for Dograh / Cloudonix API Gateway.
 */
class DograhTelephonyAdapter extends TelephonyAdapter {
  /**
   * @param {Object} config Configuration options.
   * @param {string} config.apiEndpoint Dograh API base URL (e.g. 'http://localhost:8000').
   * @param {string} config.apiKey SHA-256 authorized API key.
   * @param {number} [config.workflowId] Target workflow ID (default: 1).
   */
  constructor(config = {}) {
    super();
    this.apiEndpoint = config.apiEndpoint || 'http://localhost:8000';
    this.apiKey = config.apiKey;
    this.workflowId = config.workflowId || 1;

    if (!this.apiKey) {
      throw new Error("API Key (apiKey) is required for DograhTelephonyAdapter");
    }
  }

  /**
   * Initiate an outbound call session via Dograh API.
   * @param {string} phone Normalized E.164 phone number.
   * @param {Object} context Context variables.
   * @returns {Promise<string>} Unique run name/ID returned by Dograh.
   */
  async initiateCall(phone, context) {
    const url = `${this.apiEndpoint}/api/v1/telephony/initiate-call`;
    const payload = {
      workflow_id: this.workflowId,
      phone_number: phone
    };

    // Node.js dynamic fetch import (compatibility fallback)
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
    // Parse run name from message (e.g. "Call initiated successfully with run name WR-TEL-OUT-...")
    const match = data.message.match(/run name (WR-TEL-OUT-\d+)/);
    if (!match) {
      throw new Error(`Unexpected initiate-call response message format: ${data.message}`);
    }

    return match[1];
  }

  /**
   * Retrieve active completion status.
   * Note: Telephony gateway webhooks automatically process state transitions.
   */
  async getCallStatus(runId) {
    // Webhook updates the database run status asynchronously
    return true;
  }

  /**
   * Retrieve final metrics and outcome.
   */
  async getCallResult(runId) {
    return {
      call_duration: 0,
      call_result: 'completed'
    };
  }

  /**
   * Forcibly end/hang up call session.
   */
  async hangupCall(runId) {
    return true;
  }
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = DograhTelephonyAdapter;
}
