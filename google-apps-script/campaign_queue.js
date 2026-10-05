/**
 * AME Bazaar Campaign Queue Engine
 * 
 * This code runs as a modular Google Apps Script wrapper or Node.js module for testing.
 */

class CampaignQueueEngine {
  constructor(telephonyAdapter, config = {}) {
    this.adapter = telephonyAdapter;
    this.maxAttempts = config.maxAttempts || 3;
    this.batchSize = config.batchSize || 1;
    this.timeWindow = config.timeWindow || { start: "09:00", end: "20:00" };
    this.gapBetweenCallsMs = config.gapBetweenCallsMs !== undefined ? config.gapBetweenCallsMs : 240000;
  }

  /**
   * Basic E.164 phone number validator.
   */
  validatePhoneNumber(phone) {
    if (!phone) return false;
    const cleanPhone = phone.replace(/[\s\-\(\)]/g, '');
    const phoneRegex = /^\+?[1-9]\d{1,14}$/; // Valid E.164 format
    return phoneRegex.test(cleanPhone) ? cleanPhone : false;
  }

  /**
   * Deduplicate customer list by normalized phone.
   */
  deduplicateList(customers) {
    const seen = new Set();
    const uniqueList = [];
    const duplicates = [];

    for (const customer of customers) {
      const normalized = this.validatePhoneNumber(customer.phone);
      if (!normalized) {
        customer.status = 'SKIPPED';
        customer.error = 'Invalid Phone Number';
        uniqueList.push(customer); // Keep invalid for logging status
        continue;
      }
      customer.phone = normalized;
      if (seen.has(normalized)) {
        customer.status = 'SKIPPED';
        customer.error = 'Duplicate Customer Entry';
        duplicates.push(customer);
      } else {
        seen.add(normalized);
        uniqueList.push(customer);
      }
    }
    return { uniqueList, duplicates };
  }

  /**
   * Checks if current time is within campaign hours.
   */
  isWithinTimeWindow(currentTimeStr) {
    if (!currentTimeStr) return true;
    const [currH, currM] = currentTimeStr.split(':').map(Number);
    const [startH, startM] = this.timeWindow.start.split(':').map(Number);
    const [endH, endM] = this.timeWindow.end.split(':').map(Number);

    const currTime = currH * 60 + currM;
    const startTime = startH * 60 + startM;
    const endTime = endH * 60 + endM;

    return currTime >= startTime && currTime <= endTime;
  }

  /**
   * Process a single batch of calls from the queue.
   */
  async processBatch(customers, approvalGateState = 'PENDING', currentTimeStr = null) {
    // 1. Check human approval gate
    const normGate = String(approvalGateState).trim().toUpperCase();
    if (normGate !== 'APPROVED') {
      return { status: 'PAUSED', message: 'Approval gate not set to APPROVED.', processedCount: 0 };
    }

    // 2. Check time window
    if (!this.isWithinTimeWindow(currentTimeStr)) {
      return { status: 'PAUSED', message: 'Outside of approved campaign hours.', processedCount: 0 };
    }

    let processedCount = 0;

    // Safety-first: process calls SEQUENTIALLY, never concurrently.
    // The caller may still configure a batch size, but only one PSTN call is
    // allowed to be active at a time in this queue engine.
    for (const customer of customers) {
      if (processedCount >= this.batchSize) break;

      const isEligible = customer.status === 'PENDING' ||
                        (customer.status === 'FAILED' && customer.attempts < this.maxAttempts);
      if (!isEligible) continue;

      customer.status = 'QUEUED';
      processedCount++;

      try {
        customer.status = 'RUNNING';
        customer.attempts = (customer.attempts || 0) + 1;
        customer.last_call_time = new Date().toISOString();

        const runId = await this.adapter.initiateCall(customer.phone, {
          customer_name: customer.customer_name,
          greeting: customer.greeting
        });

        let isComplete = false;
        let pollAttempts = 0;
        const maxPolls = 60;

        while (!isComplete && pollAttempts < maxPolls) {
          isComplete = await this.adapter.getCallStatus(runId);
          if (!isComplete) {
            pollAttempts++;
            if (typeof Utilities !== 'undefined') {
              Utilities.sleep(5000);
            } else {
              await new Promise(resolve => setTimeout(resolve, 5000));
            }
          }
        }

        if (!isComplete) {
          customer.status = 'FAILED';
          customer.error = 'Call polling timeout exceeded';
        } else {
          const result = await this.adapter.getCallResult(runId);
          customer.call_duration = result.call_duration;
          customer.call_result = result.call_result;

          if (result.call_result === 'completed') {
            customer.status = 'COMPLETED';
            customer.error = '';
          } else {
            customer.status = 'FAILED';
            customer.error = `Call failed with disposition: ${result.call_result}`;
          }
        }
      } catch (err) {
        customer.status = 'FAILED';
        customer.error = err.message;
      }

      // Apply the configured delay only AFTER the previous call has finished.
      if (processedCount < this.batchSize && this.gapBetweenCallsMs > 0) {
        await new Promise(resolve => setTimeout(resolve, this.gapBetweenCallsMs));
      }
    }

    return { status: 'RUNNING', message: 'Batch run finished.', processedCount };
  }
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = CampaignQueueEngine;
}
