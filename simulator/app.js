/**
 * Smart Home Hardware Simulator — app.js
 *
 * ⚠️  SETUP: Replace the firebaseConfig values below with your own
 *     from Firebase Console → Project Settings → Web App.
 */

import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import {
  getDatabase,
  ref,
  onValue,
  update,
  push,
  serverTimestamp,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";

// ─────────────────────────────────────────────────────────────────────────────
// ⚠️  REPLACE WITH YOUR FIREBASE CONFIG
// ─────────────────────────────────────────────────────────────────────────────
const firebaseConfig = {
  apiKey:            "YOUR_WEB_API_KEY",
  authDomain:        "YOUR_PROJECT_ID.firebaseapp.com",
  databaseURL:       "https://YOUR_PROJECT_ID-default-rtdb.firebaseio.com",
  projectId:         "YOUR_PROJECT_ID",
  storageBucket:     "YOUR_PROJECT_ID.appspot.com",
  messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
  appId:             "YOUR_WEB_APP_ID",
};

// ─────────────────────────────────────────────────────────────────────────────
// Init
// ─────────────────────────────────────────────────────────────────────────────
const app = initializeApp(firebaseConfig);
const db  = getDatabase(app);

// State
let allDevices = {};
let allFloors  = {};
let activeFloor = null;
let ironTimers  = {};  // deviceId → { intervalId, remaining }
let cameraTimers = {}; // deviceId → intervalId

// DOM
const deviceGrid    = document.getElementById("device-grid");
const floorTabsEl   = document.getElementById("floor-tabs");
const connBadge     = document.getElementById("conn-badge");
const connLabel     = document.getElementById("conn-label");
const alertBanner   = document.getElementById("alert-banner");
const alertText     = document.getElementById("alert-text");
const alertsList    = document.getElementById("alerts-list");
const alertBadge    = document.getElementById("alert-count-badge");
const statActiveEl  = document.getElementById("stat-active-count");
const statIssuesEl  = document.getElementById("stat-issues-count");
const loadingState  = document.getElementById("loading-state");

// ─────────────────────────────────────────────────────────────────────────────
// Firebase listeners
// ─────────────────────────────────────────────────────────────────────────────
function connect() {
  setConnected(false);

  // Floors
  onValue(ref(db, "floors"), (snap) => {
    allFloors = snap.val() || {};
    renderFloorTabs();
    setConnected(true);
  });

  // Devices
  onValue(ref(db, "devices"), (snap) => {
    allDevices = snap.val() || {};
    updateStats();
    if (activeFloor) renderDevices(activeFloor);
  });

  // Alerts
  onValue(ref(db, "alerts"), (snap) => {
    const alerts = snap.val() || {};
    renderAlerts(alerts);
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Floor tabs
// ─────────────────────────────────────────────────────────────────────────────
function renderFloorTabs() {
  floorTabsEl.innerHTML = "";
  const floorIds = Object.keys(allFloors);
  if (!floorIds.length) return;

  if (!activeFloor || !allFloors[activeFloor]) {
    activeFloor = floorIds[0];
  }

  floorIds.forEach((id) => {
    const tab = document.createElement("button");
    tab.className = `floor-tab${id === activeFloor ? " active" : ""}`;
    tab.textContent = allFloors[id].name || id;
    tab.onclick = () => {
      activeFloor = id;
      document.querySelectorAll(".floor-tab").forEach((t) =>
        t.classList.toggle("active", t.textContent === tab.textContent)
      );
      renderDevices(activeFloor);
    };
    floorTabsEl.appendChild(tab);
  });

  renderDevices(activeFloor);
}

// ─────────────────────────────────────────────────────────────────────────────
// Device grid
// ─────────────────────────────────────────────────────────────────────────────
function renderDevices(floorId) {
  // Clear existing timers
  Object.values(ironTimers).forEach((t) => clearInterval(t.id));
  ironTimers = {};
  Object.values(cameraTimers).forEach((id) => clearInterval(id));
  cameraTimers = {};

  const devices = Object.entries(allDevices)
    .filter(([, d]) => d.floor_id === floorId)
    .map(([id, d]) => ({ id, ...d }));

  deviceGrid.innerHTML = "";

  if (!devices.length) {
    deviceGrid.innerHTML =
      '<div class="loading-state"><p>No devices on this floor.</p></div>';
    return;
  }

  devices.forEach((device) => {
    const card = buildDeviceCard(device);
    deviceGrid.appendChild(card);
    if (device.type === "IRON" && device.status === "ON") {
      startIronTimer(device);
    }
    if (device.type === "CAMERA" && device.status === "ON") {
      startCameraRefresh(device);
    }
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Build a device card element
// ─────────────────────────────────────────────────────────────────────────────
function buildDeviceCard(device) {
  const card = document.createElement("div");
  const status = device.status?.toLowerCase() || "off";
  const typeClass = device.type?.toLowerCase() || "outlet";

  card.id = `card-${device.id}`;
  card.className = `device-card ${typeClass} ${
    status === "on" ? "on" : status === "error" ? "error" : status === "disconnected" ? "disconnected" : ""
  }`;

  const isInteractive = status !== "error" && status !== "disconnected";

  card.innerHTML = `
    <div class="card-header">
      <div class="card-icon">${deviceIcon(device.type)}</div>
      ${buildToggle(device, isInteractive)}
    </div>
    <div class="card-title">${device.name || "Device"}</div>
    <div class="card-type">${typeLabel(device.type)}</div>
    <div class="status-badge ${status}">
      <div class="badge-dot"></div>
      ${status.toUpperCase()}
    </div>
    ${device.type === "IRON" ? buildIronTimer(device) : ""}
    ${device.type === "MULTI_SWITCH" ? buildSwitchRows(device) : ""}
    ${device.type === "CAMERA" ? buildCameraFeed(device) : ""}
  `;

  return card;
}

function buildToggle(device, enabled) {
  const status = (device.status || "OFF").toLowerCase();
  const isOn = status === "on";
  const typeClass = device.type.toLowerCase();
  return `
    <button
      class="toggle-btn ${typeClass} ${isOn ? "on" : ""}"
      ${enabled ? "" : "disabled"}
      onclick="toggleDevice('${device.id}', '${device.type}', '${device.status}')"
      id="toggle-${device.id}"
    >
      <div class="toggle-thumb"></div>
    </button>
  `;
}

function buildIronTimer(device) {
  const max = device.max_on_duration || 1800;
  const elapsed = device.turned_on_at
    ? Math.floor((Date.now() - device.turned_on_at) / 1000)
    : 0;
  const remaining = Math.max(0, max - elapsed);
  const pct = ((elapsed / max) * 100).toFixed(1);
  return `
    <div class="iron-timer" id="iron-timer-${device.id}">
      <div class="iron-timer-label">⚠️ Safety cutoff in:</div>
      <div class="iron-time" id="iron-time-${device.id}">${fmtTime(remaining)}</div>
      <div class="iron-progress">
        <div class="iron-progress-bar ${remaining < 300 ? "warning" : ""}"
             id="iron-bar-${device.id}"
             style="width:${pct}%"></div>
      </div>
    </div>
  `;
}

function buildSwitchRows(device) {
  if (!device.switches) return "";
  return `
    <div class="switch-rows">
      ${Object.entries(device.switches)
        .map(
          ([swId, sw]) => `
        <div class="switch-row">
          <div class="switch-row-dot ${sw.status === "ON" ? "on" : ""}" id="dot-${device.id}-${swId}"></div>
          <div class="switch-row-label">${sw.name || swId}</div>
          <button class="switch-mini-btn ${sw.status === "ON" ? "on" : ""}"
                  id="sw-btn-${device.id}-${swId}"
                  onclick="toggleSwitch('${device.id}', '${swId}', '${sw.status}')">
            <div class="switch-mini-thumb"></div>
          </button>
        </div>
      `
        )
        .join("")}
    </div>
  `;
}

function buildCameraFeed(device) {
  const seed = encodeURIComponent(device.id || "cam");
  const feedUrl = device.camera_uri || `https://picsum.photos/seed/${seed}/400/220`;
  return `
    <div class="camera-feed" id="camera-feed-${device.id}">
      <img src="${feedUrl}" alt="Camera feed" id="camera-img-${device.id}" />
      <div class="camera-live-badge">● LIVE</div>
      <div class="camera-ts" id="camera-ts-${device.id}">${currentTimestamp()}</div>
    </div>
  `;
}

// ─────────────────────────────────────────────────────────────────────────────
// Device toggle (from simulator → Firebase)
// ─────────────────────────────────────────────────────────────────────────────
window.toggleDevice = async (deviceId, deviceType, currentStatus) => {
  const newStatus = currentStatus === "ON" ? "OFF" : "ON";
  const updates = {};
  updates[`/devices/${deviceId}/status`] = newStatus;

  if (newStatus === "ON") {
    updates[`/devices/${deviceId}/turned_on_at`] = Date.now();
  } else {
    updates[`/devices/${deviceId}/turned_on_at`] = null;
  }

  await update(ref(db), updates);
};

window.toggleSwitch = async (deviceId, switchId, currentStatus) => {
  const newStatus = currentStatus === "ON" ? "OFF" : "ON";
  await update(ref(db), {
    [`/devices/${deviceId}/switches/${switchId}/status`]: newStatus,
  });

  // Update overall device status
  const deviceSwitches = allDevices[deviceId]?.switches || {};
  const anyOn = Object.entries(deviceSwitches).some(
    ([sid, sw]) =>
      (sid === switchId ? newStatus : sw.status) === "ON"
  );
  await update(ref(db), {
    [`/devices/${deviceId}/status`]: anyOn ? "ON" : "OFF",
  });
};

// ─────────────────────────────────────────────────────────────────────────────
// Iron countdown timer
// ─────────────────────────────────────────────────────────────────────────────
function startIronTimer(device) {
  const max = device.max_on_duration || 1800;

  const tick = () => {
    const elapsed = device.turned_on_at
      ? Math.floor((Date.now() - device.turned_on_at) / 1000)
      : 0;
    const remaining = Math.max(0, max - elapsed);
    const pct = Math.min(100, (elapsed / max) * 100);

    const timeEl = document.getElementById(`iron-time-${device.id}`);
    const barEl  = document.getElementById(`iron-bar-${device.id}`);
    if (timeEl) timeEl.textContent = fmtTime(remaining);
    if (barEl) {
      barEl.style.width = `${pct}%`;
      barEl.classList.toggle("warning", remaining < 300);
    }
  };

  tick();
  const id = setInterval(tick, 1000);
  ironTimers[device.id] = { id };
}

// ─────────────────────────────────────────────────────────────────────────────
// Camera refresh (simulated snapshot cycling)
// ─────────────────────────────────────────────────────────────────────────────
function startCameraRefresh(device) {
  const mockSeeds = ["cam_a", "cam_b", "cam_c", "cam_d"];
  let idx = 0;

  const id = setInterval(() => {
    idx = (idx + 1) % mockSeeds.length;
    const imgEl = document.getElementById(`camera-img-${device.id}`);
    const tsEl  = document.getElementById(`camera-ts-${device.id}`);
    if (imgEl) {
      imgEl.src = `https://picsum.photos/seed/${mockSeeds[idx]}/400/220?t=${Date.now()}`;
    }
    if (tsEl) tsEl.textContent = currentTimestamp();
  }, 5000);

  cameraTimers[device.id] = id;
}

// ─────────────────────────────────────────────────────────────────────────────
// Alerts
// ─────────────────────────────────────────────────────────────────────────────
function renderAlerts(alertsMap) {
  const alerts = Object.entries(alertsMap)
    .map(([id, a]) => ({ id, ...a }))
    .sort((a, b) => (b.timestamp || 0) - (a.timestamp || 0))
    .slice(0, 30);

  const unread = alerts.filter((a) => !a.read).length;
  alertBadge.textContent = unread;
  alertBadge.className = `badge ${unread === 0 ? "zero" : ""}`;

  if (!alerts.length) {
    alertsList.innerHTML = '<p class="empty-msg">No alerts yet.</p>';
    return;
  }

  alertsList.innerHTML = alerts
    .map(
      (a) => `
    <div class="alert-item ${(a.severity || "info").toLowerCase()}">
      <div class="alert-device">${a.device_name || "Device"}</div>
      <div class="alert-msg">${a.message || ""}</div>
      <div class="alert-time">${fmtTimestamp(a.timestamp)}</div>
    </div>
  `
    )
    .join("");

  // Show critical alerts as banner
  const critical = alerts.find(
    (a) => !a.read && a.severity === "CRITICAL"
  );
  if (critical) {
    alertText.textContent = critical.message;
    alertBanner.classList.remove("hidden");
  }
}

window.dismissBanner = () => {
  alertBanner.classList.add("hidden");
};

// ─────────────────────────────────────────────────────────────────────────────
// Stats
// ─────────────────────────────────────────────────────────────────────────────
function updateStats() {
  const devices = Object.values(allDevices);
  const active = devices.filter((d) => d.status === "ON").length;
  const issues = devices.filter(
    (d) => d.status === "ERROR" || d.status === "DISCONNECTED"
  ).length;
  statActiveEl.textContent = active;
  statIssuesEl.textContent = issues;
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
function setConnected(connected) {
  connBadge.className = `conn-badge${connected ? "" : " disconnected"}`;
  connLabel.textContent = connected ? "Live" : "Connecting…";
}

function fmtTime(seconds) {
  const m = Math.floor(seconds / 60).toString().padStart(2, "0");
  const s = (seconds % 60).toString().padStart(2, "0");
  return `${m}:${s}`;
}

function currentTimestamp() {
  const now = new Date();
  return [now.getHours(), now.getMinutes(), now.getSeconds()]
    .map((n) => n.toString().padStart(2, "0"))
    .join(":");
}

function fmtTimestamp(ms) {
  if (!ms) return "—";
  const d = new Date(ms);
  return `${d.getHours().toString().padStart(2,"0")}:${d.getMinutes().toString().padStart(2,"0")} · ${d.toLocaleDateString()}`;
}

function deviceIcon(type) {
  const icons = {
    OUTLET: "🔌",
    MULTI_SWITCH: "🎛️",
    IRON: "🪣",
    LIGHT: "💡",
    CAMERA: "📷",
  };
  return icons[type] || "📟";
}

function typeLabel(type) {
  const labels = {
    OUTLET:       "Power Outlet",
    MULTI_SWITCH: "Multi-Switch Unit",
    IRON:         "Iron · Safety Slot",
    LIGHT:        "Smart Light",
    CAMERA:       "Security Camera",
  };
  return labels[type] || type;
}

// ─────────────────────────────────────────────────────────────────────────────
// Boot
// ─────────────────────────────────────────────────────────────────────────────
connect();
