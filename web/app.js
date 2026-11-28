const { apiUrl, region, clientId } = window.CONFIG;
const TOKEN_KEY = "idToken";

const loginSection = document.getElementById("login");
const loginTitle = document.getElementById("login-title");
const loginForm = document.getElementById("login-form");
const credentials = document.getElementById("credentials");
const newPasswordStep = document.getElementById("new-password");
const loginSubmit = document.getElementById("login-submit");
const loginError = document.getElementById("login-error");
const dashboard = document.getElementById("dashboard");
const summary = document.getElementById("summary");
const notice = document.getElementById("notice");
const matrix = document.getElementById("matrix");
const propagateButton = document.getElementById("propagate");

let challenge = null;

async function cognito(action, body) {
  const response = await fetch(`https://cognito-idp.${region}.amazonaws.com/`, {
    method: "POST",
    headers: {
      "Content-Type": "application/x-amz-json-1.1",
      "X-Amz-Target": `AWSCognitoIdentityProviderService.${action}`,
    },
    body: JSON.stringify({ ClientId: clientId, ...body }),
  });
  const data = await response.json();
  if (!response.ok) throw new Error(data.message || "Could not sign in");
  return data;
}

async function signIn({ username, password, newPassword, repeatPassword }) {
  if (!challenge) {
    return cognito("InitiateAuth", {
      AuthFlow: "USER_PASSWORD_AUTH",
      AuthParameters: { USERNAME: username, PASSWORD: password },
    });
  }
  if (newPassword !== repeatPassword) throw new Error("The new passwords do not match");
  return cognito("RespondToAuthChallenge", {
    ChallengeName: "NEW_PASSWORD_REQUIRED",
    Session: challenge.session,
    ChallengeResponses: { USERNAME: challenge.username, NEW_PASSWORD: newPassword },
  });
}

function showLoginStep(changingPassword) {
  credentials.hidden = credentials.disabled = changingPassword;
  newPasswordStep.hidden = newPasswordStep.disabled = !changingPassword;
  loginTitle.textContent = changingPassword ? "Set a new password" : "Sign in";
  loginSubmit.textContent = changingPassword ? "Save password" : "Sign in";
}

async function callApi(method, path, body) {
  const response = await fetch(apiUrl + path, {
    method,
    headers: {
      Authorization: `Bearer ${sessionStorage.getItem(TOKEN_KEY)}`,
      "Content-Type": "application/json",
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (response.status === 401) {
    sessionStorage.removeItem(TOKEN_KEY);
    showLogin();
    throw new Error("Your session has expired");
  }
  if (!response.ok) throw new Error(`${method} ${path} gave ${response.status}`);
  return response.json();
}

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function plural(count, one, many) {
  return `${count} ${count === 1 ? one : many}`;
}

function cell(service, library, info) {
  const td = element("td");
  if (!info) {
    td.append(element("span", "empty", "—"));
  } else if (info.status === "UP_TO_DATE") {
    td.append(element("span", "version", info.current), element("span", "badge ok", "Up to date"));
  } else {
    const label = element("label", "update");
    const box = element("input");
    box.type = "checkbox";
    Object.assign(box.dataset, { service, library, from: info.current, to: info.latest });
    label.append(box, element("span", "version", `${info.current} → ${info.latest}`));
    td.append(label);
    if (info.failed) {
      const badge = element("span", "badge failed", `Latest version ${info.latest} failed, rolled back to: ${info.current}`);
      badge.title = info.failed.reason;
      td.append(badge);
    }
  }
  return td;
}

function serviceHeader(name, deployment) {
  const th = element("th", null, name);
  if (deployment) {
    const kind = deployment.status === "SUCCESSFUL" ? "ok" : deployment.status.includes("FAILED") ? "error" : "";
    const when = new Date(deployment.deployed_at).toLocaleString("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" });
    th.append(element("span", `deploy ${kind}`, `Last deploy: ${deployment.status} · ${when}`));
  }
  return th;
}

function render({ libraries, services, deployments }) {
  const names = Object.keys(services).sort();

  const header = element("tr");
  header.append(element("th", null, "Library"), ...names.map((name) => serviceHeader(name, deployments[name])));
  const thead = element("thead");
  thead.append(header);

  const tbody = element("tbody");
  for (const library of libraries) {
    const row = element("tr");
    row.append(element("th", "library", library), ...names.map((name) => cell(name, library, services[name][library])));
    tbody.append(row);
  }

  matrix.replaceChildren(thead, tbody);
  const updates = matrix.querySelectorAll(".update").length;
  summary.textContent = [
    plural(names.length, "service", "services"),
    plural(libraries.length, "library", "libraries"),
    plural(updates, "update available", "updates available"),
  ].join(" · ");
}

function selection() {
  const body = {};
  for (const box of matrix.querySelectorAll("input:checked")) {
    const { service, library, from, to } = box.dataset;
    body[service] = { ...body[service], [library]: { from, to } };
  }
  return body;
}

function showNotice(message, kind) {
  notice.textContent = message;
  notice.className = `notice ${kind}`;
  notice.hidden = false;
}

function showLogin() {
  challenge = null;
  loginForm.reset();
  showLoginStep(false);
  dashboard.hidden = true;
  loginSection.hidden = false;
}

async function loadDashboard() {
  loginSection.hidden = true;
  dashboard.hidden = false;
  summary.textContent = "Loading…";
  try {
    render(await callApi("GET", "/candidates"));
  } catch (error) {
    showNotice(error.message, "error");
  }
}

loginForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  loginError.hidden = true;
  const fields = Object.fromEntries(new FormData(loginForm));
  try {
    const data = await signIn(fields);
    if (data.AuthenticationResult) {
      sessionStorage.setItem(TOKEN_KEY, data.AuthenticationResult.IdToken);
      loadDashboard();
    } else if (data.ChallengeName === "NEW_PASSWORD_REQUIRED") {
      challenge = { username: fields.username, session: data.Session };
      showLoginStep(true);
    } else {
      throw new Error(`Cognito requires a step this page does not support: ${data.ChallengeName}`);
    }
  } catch (error) {
    loginError.textContent = error.message;
    loginError.hidden = false;
  }
});

matrix.addEventListener("change", () => {
  const count = matrix.querySelectorAll("input:checked").length;
  propagateButton.disabled = count === 0;
  propagateButton.textContent = count ? `Propagate (${count})` : "Propagate";
});

propagateButton.addEventListener("click", async () => {
  propagateButton.disabled = true;
  try {
    const { executionArn } = await callApi("POST", "/propagate", selection());
    matrix.querySelectorAll("input").forEach((box) => (box.disabled = true));
    showNotice(`Propagation started (${executionArn.split(":").pop()}). Reload the page when the deployments finish.`, "success");
  } catch (error) {
    propagateButton.disabled = false;
    showNotice(error.message, "error");
  }
});

if (sessionStorage.getItem(TOKEN_KEY)) {
  loadDashboard();
} else {
  showLogin();
}
