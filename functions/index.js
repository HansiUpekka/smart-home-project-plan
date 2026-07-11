/**
 * Smart Home Cloud Functions
 * ──────────────────────────
 * Function 1: ironSafetyCutoff    – Triggered on device write; auto-cuts irons past max_on_duration
 * Function 2: lightScheduleEvaluator – Scheduled every minute; toggles lights per auto_schedule
 * Function 3: logUsageOnStateChange  – Triggered on device status change; records usage logs
 */

const { initializeApp } = require("firebase-admin/app");
const { getDatabase, ServerValue } = require("firebase-admin/database");
const { onValueWritten } = require("firebase-functions/v2/database");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { logger } = require("firebase-functions");

initializeApp();

const db = getDatabase();

// ─────────────────────────────────────────────────────────────────────────────
// FUNCTION 1: Iron Safety Cutoff
// Watches every device write. If an IRON is ON and has exceeded max_on_duration,
// it flips it to OFF and emits a CRITICAL alert + usage log.
// ─────────────────────────────────────────────────────────────────────────────
exports.ironSafetyCutoff = onValueWritten(
  { ref: "/devices/{deviceId}", region: "us-central1" },
  async (event) => {
    const deviceId = event.params.deviceId;
    const after = event.data.after.val();

    if (!after) return null;

    const type = after.type;
    const status = after.status;
    const maxOnDuration = after.max_on_duration;
    const turnedOnAt = after.turned_on_at;

    // Only process IRON devices that are ON
    if (type !== "IRON" || status !== "ON") return null;
    if (!maxOnDuration || !turnedOnAt) return null;

    const nowMs = Date.now();
    const elapsedSeconds = Math.floor((nowMs - turnedOnAt) / 1000);

    if (elapsedSeconds < maxOnDuration) {
      // Schedule a check after remaining time
      // (In production you'd use Cloud Tasks; here we rely on the next write trigger)
      logger.info(`Iron ${deviceId} active for ${elapsedSeconds}s / ${maxOnDuration}s`);
      return null;
    }

    // ─── Safety Cutoff ───────────────────────────────────────────────────────
    logger.warn(`SAFETY CUTOFF: Iron ${deviceId} exceeded max duration. Cutting OFF.`);

    const durationSeconds = elapsedSeconds;
    const updates = {};

    // Flip device to OFF
    updates[`/devices/${deviceId}/status`] = "OFF";
    updates[`/devices/${deviceId}/turned_on_at`] = null;

    // Write usage log
    const logKey = db.ref("usage_logs").push().key;
    updates[`/usage_logs/${logKey}`] = {
      device_id: deviceId,
      device_name: after.name || "Iron",
      event: "SAFETY_CUTOFF",
      timestamp: nowMs,
      duration_seconds: durationSeconds,
    };

    // Write alert
    const alertKey = db.ref("alerts").push().key;
    updates[`/alerts/${alertKey}`] = {
      device_id: deviceId,
      device_name: after.name || "Iron",
      message: `Auto safety cutoff after ${Math.floor(durationSeconds / 60)} min ${durationSeconds % 60}s. Max duration (${maxOnDuration / 60} min) exceeded.`,
      severity: "CRITICAL",
      timestamp: nowMs,
      read: false,
    };

    await db.ref().update(updates);
    logger.info(`Safety cutoff applied to ${deviceId}`);
    return null;
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// FUNCTION 2: Iron Duration Checker (Scheduled every minute)
// Proactively checks all ON irons each minute instead of waiting for a write.
// ─────────────────────────────────────────────────────────────────────────────
exports.ironDurationChecker = onSchedule(
  { schedule: "* * * * *", region: "us-central1" },
  async (_event) => {
    const snapshot = await db.ref("devices").get();
    if (!snapshot.exists()) return;

    const devices = snapshot.val();
    const nowMs = Date.now();
    const updates = {};

    for (const [deviceId, device] of Object.entries(devices)) {
      if (
        device.type !== "IRON" ||
        device.status !== "ON" ||
        !device.max_on_duration ||
        !device.turned_on_at
      ) continue;

      const elapsed = Math.floor((nowMs - device.turned_on_at) / 1000);
      if (elapsed >= device.max_on_duration) {
        logger.warn(`[Scheduled] Cutting off iron: ${deviceId}`);
        const logKey = db.ref("usage_logs").push().key;
        const alertKey = db.ref("alerts").push().key;

        updates[`/devices/${deviceId}/status`] = "OFF";
        updates[`/devices/${deviceId}/turned_on_at`] = null;

        updates[`/usage_logs/${logKey}`] = {
          device_id: deviceId,
          device_name: device.name || "Iron",
          event: "SAFETY_CUTOFF",
          timestamp: nowMs,
          duration_seconds: elapsed,
        };

        updates[`/alerts/${alertKey}`] = {
          device_id: deviceId,
          device_name: device.name || "Iron",
          message: `Auto safety cutoff after ${Math.floor(elapsed / 60)}m ${elapsed % 60}s. Max duration exceeded.`,
          severity: "CRITICAL",
          timestamp: nowMs,
          read: false,
        };
      }
    }

    if (Object.keys(updates).length > 0) {
      await db.ref().update(updates);
      logger.info("Applied scheduled iron cutoffs.");
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// FUNCTION 3: Light Schedule Evaluator (Scheduled every minute)
// Reads all LIGHT devices with auto_schedule and toggles them per time.
// ─────────────────────────────────────────────────────────────────────────────
exports.lightScheduleEvaluator = onSchedule(
  { schedule: "* * * * *", region: "us-central1" },
  async (_event) => {
    const snapshot = await db.ref("devices").get();
    if (!snapshot.exists()) return;

    const devices = snapshot.val();
    const now = new Date();
    const currentTime = `${String(now.getHours()).padStart(2, "0")}:${String(now.getMinutes()).padStart(2, "0")}`;

    const updates = {};

    for (const [deviceId, device] of Object.entries(devices)) {
      if (device.type !== "LIGHT" || !device.auto_schedule) continue;

      const { on_time, off_time } = device.auto_schedule;
      const currentStatus = device.status;

      let targetStatus = currentStatus;

      // Determine if we should be ON or OFF based on current time
      if (on_time <= off_time) {
        // Same-day window e.g., 07:00 → 22:00
        targetStatus =
          currentTime >= on_time && currentTime < off_time ? "ON" : "OFF";
      } else {
        // Overnight window e.g., 22:00 → 06:00
        targetStatus =
          currentTime >= on_time || currentTime < off_time ? "ON" : "OFF";
      }

      if (targetStatus !== currentStatus) {
        logger.info(
          `[Schedule] ${device.name}: ${currentStatus} → ${targetStatus} at ${currentTime}`
        );
        const logKey = db.ref("usage_logs").push().key;
        const event =
          targetStatus === "ON" ? "SCHEDULE_ON" : "SCHEDULE_OFF";

        updates[`/devices/${deviceId}/status`] = targetStatus;

        if (targetStatus === "OFF") {
          // Log usage duration
          const durationSeconds = device.turned_on_at
            ? Math.floor((Date.now() - device.turned_on_at) / 1000)
            : null;
          updates[`/devices/${deviceId}/turned_on_at`] = null;
          updates[`/usage_logs/${logKey}`] = {
            device_id: deviceId,
            device_name: device.name || "Light",
            event,
            timestamp: Date.now(),
            ...(durationSeconds && { duration_seconds: durationSeconds }),
          };
        } else {
          updates[`/devices/${deviceId}/turned_on_at`] = Date.now();
          updates[`/usage_logs/${logKey}`] = {
            device_id: deviceId,
            device_name: device.name || "Light",
            event,
            timestamp: Date.now(),
          };

          // Write an info alert when auto-scheduled ON
          const alertKey = db.ref("alerts").push().key;
          updates[`/alerts/${alertKey}`] = {
            device_id: deviceId,
            device_name: device.name || "Light",
            message: `Turned ON automatically at ${currentTime} per schedule (${on_time}–${off_time}).`,
            severity: "INFO",
            timestamp: Date.now(),
            read: false,
          };
        }
      }
    }

    if (Object.keys(updates).length > 0) {
      await db.ref().update(updates);
      logger.info("Applied light schedule updates.");
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// FUNCTION 4: Log Usage On Manual State Change
// Triggered on status field change, records OFF events with duration.
// ─────────────────────────────────────────────────────────────────────────────
exports.logUsageOnStateChange = onValueWritten(
  { ref: "/devices/{deviceId}/status", region: "us-central1" },
  async (event) => {
    const deviceId = event.params.deviceId;
    const before = event.data.before.val();
    const after = event.data.after.val();

    // Only log when turning OFF from ON (manual)
    if (before !== "ON" || after !== "OFF") return null;

    // Get full device info
    const deviceSnap = await db.ref(`devices/${deviceId}`).get();
    if (!deviceSnap.exists()) return null;
    const device = deviceSnap.val();

    const nowMs = Date.now();
    const durationSeconds = device.turned_on_at
      ? Math.floor((nowMs - device.turned_on_at) / 1000)
      : null;

    await db.ref("usage_logs").push({
      device_id: deviceId,
      device_name: device.name || "Device",
      event: "OFF",
      timestamp: nowMs,
      ...(durationSeconds && { duration_seconds: durationSeconds }),
    });

    logger.info(
      `Logged usage for ${deviceId}: OFF after ${durationSeconds}s`
    );
    return null;
  }
);
