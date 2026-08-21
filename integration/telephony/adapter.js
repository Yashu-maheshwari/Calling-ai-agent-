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

  /**
   * Initiate an outbound call session.
   * @param {string} phone Normalized phone number.
   * @param {Object} context Context variables containing customer_name and greeting.
   * @returns {Promise<string>} Unique session or run ID.
   */
  async initiateCall(phone, context) {
    throw new Error("Method 'initiateCall()' must be implemented.");
  }

  /**
   * Get the active completion status of a call session.
   * @param {string} runId Unique call session identifier.
   * @returns {Promise<boolean>} True if completed/inactive, false if running.
   */
  async getCallStatus(runId) {
    throw new Error("Method 'getCallStatus()' must be implemented.");
  }

  /**
   * Retrieve the final metrics and outcome of the call.
   * @param {string} runId Unique call session identifier.
   * @returns {Promise<Object>} Object containing call_duration (seconds) and call_result (disposition).
   */
  async getCallResult(runId) {
    throw new Error("Method 'getCallResult()' must be implemented.");
  }

  /**
   * Forcibly end/hang up an active call session.
   * @param {string} runId Unique call session identifier.
   * @returns {Promise<boolean>} True if hangup succeeded.
   */
  async hangupCall(runId) {
    throw new Error("Method 'hangupCall()' must be implemented.");
  }
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = TelephonyAdapter;
}
