const TelephonyAdapter = require('./adapter');

/**
 * MockTelephonyAdapter
 * Simulates call sessions and returns mock results instantly for dry-runs.
 */
class MockTelephonyAdapter extends TelephonyAdapter {
  constructor() {
    super();
    this.calls = new Map(); // Store simulated call states
  }

  /**
   * Simulate initiating an outbound call.
   * @param {string} phone Normalized phone number.
   * @param {Object} context Context variables.
   * @returns {Promise<string>} Unique mock run ID.
   */
  async initiateCall(phone, context) {
    const runId = `mock_run_${Math.random().toString(36).substring(2, 9)}`;
    
    // Simulate call outcome distribution:
    // 70% Completed, 15% No Answer, 10% Busy, 5% Voicemail
    const roll = Math.random();
    let result = 'completed';
    let duration = 0;

    if (roll < 0.70) {
      result = 'completed';
      // Simulate random talk time up to 60 seconds
      duration = Math.floor(Math.random() * 50) + 10;
    } else if (roll < 0.85) {
      result = 'no-answer';
      duration = 0;
    } else if (roll < 0.95) {
      result = 'busy';
      duration = 0;
    } else {
      result = 'voicemail';
      duration = 15; // Voicemail detection time
    }

    this.calls.set(runId, {
      phone,
      context,
      isCompleted: true, // Mark completed instantly for dry-run efficiency
      result,
      duration
    });

    return runId;
  }

  /**
   * Get simulated completion state.
   */
  async getCallStatus(runId) {
    const call = this.calls.get(runId);
    if (!call) return true; // Treat unknown runs as completed
    return call.isCompleted;
  }

  /**
   * Get simulated metrics and outcomes.
   */
  async getCallResult(runId) {
    const call = this.calls.get(runId);
    if (!call) {
      return { call_duration: 0, call_result: 'error', error: 'Session not found' };
    }
    return {
      call_duration: call.duration,
      call_result: call.result
    };
  }

  /**
   * Terminate active call.
   */
  async hangupCall(runId) {
    const call = this.calls.get(runId);
    if (call) {
      call.isCompleted = true;
      call.result = 'user_hangup';
    }
    return true;
  }
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = MockTelephonyAdapter;
}
