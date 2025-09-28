<!DOCTYPE html>
<html lang="it">
<head>
  <meta charset="UTF-8" />
  <title>Lista Volontari Cena</title>
  <style>
    body { font-family: Arial, sans-serif; background: #f7f7f7; margin: 0; padding: 20px; }
    h1 { text-align: center; }
    .container { max-width: 900px; margin: auto; background: #fff; padding: 20px; border-radius: 10px; }
    section { border: 1px solid #ccc; padding: 15px; border-radius: 8px; margin-bottom: 20px; background: #fafafa; }
    h2 { margin-top: 0; }
    .role { margin-bottom: 15px; }
    .name-row { display: flex; margin-bottom: 5px; }
    .name-row input { flex: 1; padding: 6px; margin-right: 5px; }
    .btn { padding: 6px 10px; margin: 2px; border: none; border-radius: 4px; cursor: pointer; }
    .add { background: #007bff; color: #fff; }
    .remove { background: #dc3545; color: #fff; }
    .export, .share, .clear { background: #28a745; color: #fff; }
    footer { text-align: center; margin-top: 20px; font-size: 0.9em; color: #555; }
  </style>
</head>
<body>
  <div class="container">
    <h1>Volontari Cena</h1>
    <p>Inserisci i nomi dei volontari per ogni ruolo e condividi il link con lo staff.</p>
    
    <div id="app"></div>

    <div style="text-align:center;margin-top:20px;">
      <button class="btn share" onclick="makeShareLink()">Condividi link</button>
      <button class="btn export" onclick="downloadCSV()">Scarica CSV</button>
      <button class="btn clear" onclick="clearAll()">Cancella tutto</button>
    </div>

    <footer>I dati sono salvati solo nel tuo browser o nel link condiviso. Nessun server esterno è usato.</footer>
  </div>

<script>
const DEFAULT_STATE = {
  nights: [
    { title: "Sera 1", roles: [
      { label: "Griglia / cucina (4)", names: [] },
      { label: "Birra (2)", names: [] },
      { label: "Camerieri ai tavoli (16)", names: [] },
    ]},
    { title: "Sera 2", roles: [
      { label: "Griglia / cucina (4)", names: [] },
      { label: "Birra (2)", names: [] },
      { label: "Camerieri ai tavoli (16)", names: [] },
    ]},
    { title: "Sera 3", roles: [
      { label: "Griglia / cucina (4)", names: [] },
      { label: "Birra (2)", names: [] },
      { label: "Camerieri ai tavoli (16)", names: [] },
    ]},
  ]
};

function encodeState(state) {
  return encodeURIComponent(btoa(JSON.stringify(state)));
}
function decodeState(s) {
  try { return JSON.parse(atob(decodeURIComponent(s))); }
  catch(e) { return null; }
}

let state = loadState();
render();

function loadState() {
  const params = new URLSearchParams(window.location.search);
  const d = params.get("data");
  if (d) {
    const decoded = decodeState(d);
    if (decoded) return decoded;
  }
  const stored = localStorage.getItem("volontari_cena_state");
  if (stored) return JSON.parse(stored);
  return DEFAULT_STATE;
}

function saveState() {
  localStorage.setItem("volontari_cena_state", JSON.stringify(state));
}

function render() {
  const app = document.getElementById("app");
  app.innerHTML = "";
  state.nights.forEach((night, ni) => {
    const section = document.createElement("section");
    section.innerHTML = `<h2>${night.title}</h2>`;
    night.roles.forEach((role, ri) => {
      const roleDiv = document.createElement("div");
      roleDiv.className = "role";
      roleDiv.innerHTML = `<strong>${role.label}</strong>`;
      role.names.forEach((name, idx) => {
        const row = document.createElement("div");
        row.className = "name-row";
        row.innerHTML = `<input value="${name}" placeholder="Nome ${idx+1}"><button class="btn remove">×</button>`;
        row.querySelector("input").oninput = e => {
          role.names[idx] = e.target.value;
          saveState();
        };
        row.querySelector("button").onclick = () => {
          role.names.splice(idx,1);
          saveState(); render();
        };
        roleDiv.appendChild(row);
      });
      const addBtn = document.createElement("button");
      addBtn.textContent = "+ Aggiungi";
      addBtn.className = "btn add";
      addBtn.onclick = () => { role.names.push(""); saveState(); render(); };
      roleDiv.appendChild(addBtn);
      section.appendChild(roleDiv);
    });
    app.appendChild(section);
  });
}

function makeShareLink() {
  const encoded = encodeState(state);
  const url = `${window.location.origin}${window.location.pathname}?data=${encoded}`;
  navigator.clipboard.writeText(url).then(() => {
    alert("Link copiato! Incolllalo e condividilo con lo staff.");
  }).catch(() => {
    prompt("Copia il link manualmente:", url);
  });
}

function downloadCSV() {
  let lines = [];
  state.nights.forEach(n => {
    lines.push([n.title]);
    n.roles.forEach(r => {
      lines.push([r.label, ...r.names]);
    });
    lines.push([]);
  });
  const csv = lines.map(r => r.map(c => `"${(c||"").replace(/"/g,'""')}"`).join(",")).join("\\n");
  const blob = new Blob([csv], {type:"text/csv"});
  const a = document.createElement("a");
  a.href = URL.createObjectURL(blob);
  a.download = "volontari_cena.csv";
  a.click();
}

function clearAll() {
  if (!confirm("Vuoi davvero cancellare tutto?")) return;
  state = DEFAULT_STATE;
  saveState();
  render();
}
</script>
</body>
</html>
