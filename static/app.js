const requestForm = document.getElementById("requestForm");
const analysisResult = document.getElementById("analysisResult");
const chatResult = document.getElementById("chatResult");
const requestTableBody = document.getElementById("requestTableBody");

function getFormPayload() {
  return {
    title: document.getElementById("title").value,
    description: document.getElementById("description").value,
    category: document.getElementById("category").value,
    priority: document.getElementById("priority").value,
    location: document.getElementById("location").value,
    timestamp: new Date().toISOString(),
  };
}

async function createRequest(e) {
  e.preventDefault();
  const payload = getFormPayload();

  const res = await fetch("/requests", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload),
  });
  if (!res.ok) {
    const err = await res.text();
    alert(`Create failed: ${err}`);
    return;
  }

  requestForm.reset();
  await Promise.all([loadRequests(), loadDashboard()]);
}

async function analyzeCurrentForm() {
  const payload = getFormPayload();
  const res = await fetch("/ai/analyze", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload),
  });
  const data = await res.json();
  analysisResult.textContent = JSON.stringify(data, null, 2);
}

async function convertChat() {
  const message = document.getElementById("chatInput").value;
  if (!message.trim()) return;
  const res = await fetch("/ai/chat", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ message }),
  });
  const data = await res.json();
  chatResult.textContent = JSON.stringify(data, null, 2);

  if (data?.structured_request) {
    document.getElementById("title").value = data.structured_request.title || "";
    document.getElementById("description").value = data.structured_request.description || "";
    document.getElementById("category").value = data.structured_request.category || "AUTO";
    document.getElementById("priority").value = data.structured_request.priority || "AUTO";
    document.getElementById("location").value = data.structured_request.location || "Unknown";
  }
}

function requestQuery() {
  const status = document.getElementById("filterStatus").value;
  const category = document.getElementById("filterCategory").value;
  const priority = document.getElementById("filterPriority").value;
  const params = new URLSearchParams();
  if (status) params.set("status", status);
  if (category) params.set("category", category);
  if (priority) params.set("priority", priority);
  const q = params.toString();
  return q ? `/requests?${q}` : "/requests";
}

function statusBadge(status) {
  const map = {
    NEW: "#475569",
    ASSIGNED: "#2563eb",
    IN_PROGRESS: "#b45309",
    COMPLETED: "#059669",
  };
  return `<span style="font-weight:700;color:${map[status] || "#334155"}">${status}</span>`;
}

async function updateStatus(id, status) {
  await fetch(`/requests/${id}/status`, {
    method: "PUT",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ status }),
  });
  await Promise.all([loadRequests(), loadDashboard()]);
}

async function assignRequest(id) {
  const name = prompt("Assign to:", "IT Admin");
  if (!name) return;
  await fetch(`/requests/${id}/assign`, {
    method: "PUT",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ assigned_to: name }),
  });
  await loadRequests();
}

function actionButtons(req) {
  const nextStatus =
    req.status === "NEW" ? "ASSIGNED" :
    req.status === "ASSIGNED" ? "IN_PROGRESS" :
    req.status === "IN_PROGRESS" ? "COMPLETED" : null;

  return `
    <button onclick="assignRequest(${req.id})" class="secondary">Assign</button>
    ${nextStatus ? `<button onclick="updateStatus(${req.id}, '${nextStatus}')">Set ${nextStatus}</button>` : ""}
  `;
}

async function loadRequests() {
  const res = await fetch(requestQuery());
  const requests = await res.json();

  requestTableBody.innerHTML = requests
    .map(
      (req) => `
      <tr>
        <td>#${req.id}</td>
        <td>
          <strong>${req.title}</strong><br/>
          <small>${req.summary}</small>
        </td>
        <td>${req.category}</td>
        <td>${req.priority}</td>
        <td>${statusBadge(req.status)}</td>
        <td>${req.assigned_to || "-"}</td>
        <td>${actionButtons(req)}</td>
      </tr>
    `
    )
    .join("");
}

async function loadDashboard() {
  const res = await fetch("/dashboard");
  const data = await res.json();

  const cards = document.getElementById("dashboardCards");
  cards.innerHTML = `
    <div class="card"><small>Total Requests</small><strong>${data.total_requests}</strong></div>
    <div class="card"><small>NEW</small><strong>${data.by_status.NEW || 0}</strong></div>
    <div class="card"><small>IN_PROGRESS</small><strong>${data.by_status.IN_PROGRESS || 0}</strong></div>
    <div class="card"><small>SLA Breaches</small><strong>${data.open_sla_breaches}</strong></div>
  `;

  const alerts = document.getElementById("alerts");
  alerts.innerHTML = data.recent_alerts
    .map((a) => {
      const cls = a.type === "CRITICAL_REQUEST" ? "alert-critical" : "alert-sla";
      return `<li class="${cls}">[${a.type}] ${a.message}</li>`;
    })
    .join("");
}

requestForm.addEventListener("submit", createRequest);
document.getElementById("analyzeBtn").addEventListener("click", analyzeCurrentForm);
document.getElementById("chatBtn").addEventListener("click", convertChat);
document.getElementById("applyFilter").addEventListener("click", loadRequests);

window.assignRequest = assignRequest;
window.updateStatus = updateStatus;

Promise.all([loadRequests(), loadDashboard()]);
