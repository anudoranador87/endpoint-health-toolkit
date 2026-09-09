const endpoints = [
  {
    id: 'WIN11-USER01', platform: 'Windows 11 Pro', location: 'Finance / Hyper-V lab', status: 'Warning', updated: '2026-09-09 20:41',
    findings: [
      {category:'System', check:'Operating system', value:'Windows 11 Pro 23H2', status:'Healthy', evidence:'Hostname: WIN11-USER01', recommendation:'No immediate action required.'},
      {category:'System', check:'Memory available', value:'68%', status:'Healthy', evidence:'Free physical memory is within the configured threshold.', recommendation:'Continue monitoring during normal use.'},
      {category:'Storage', check:'Disk C: free space', value:'12%', status:'Warning', evidence:'12 GB free of 100 GB', recommendation:'Review disk usage according to the approved maintenance policy.'},
      {category:'Network', check:'DNS resolution: internal.example.local', value:'Successful', status:'Healthy', evidence:'Name resolution completed successfully.', recommendation:'No immediate action required.'},
      {category:'Services', check:'Spooler', value:'Stopped', status:'Warning', evidence:'Startup type: Automatic', recommendation:'Investigate printer impact before changing service state.'},
      {category:'Events', check:'Recent critical/error events', value:'4', status:'Healthy', evidence:'System and Application logs; last 24 hours.', recommendation:'Correlate event details with the user report if symptoms persist.'}
    ]
  },
  {
    id: 'WIN11-OPS02', platform: 'Windows 11 Pro', location: 'Operations / Hyper-V lab', status: 'Critical', updated: '2026-09-09 20:39',
    findings: [
      {category:'System', check:'Operating system', value:'Windows 11 Pro 23H2', status:'Healthy', evidence:'Hostname: WIN11-OPS02', recommendation:'No immediate action required.'},
      {category:'System', check:'Memory available', value:'8%', status:'Critical', evidence:'Free physical memory is below the critical threshold.', recommendation:'Investigate memory pressure and running processes.'},
      {category:'Storage', check:'Disk C: free space', value:'7%', status:'Critical', evidence:'7 GB free of 100 GB', recommendation:'Escalate for approved disk cleanup or capacity review.'},
      {category:'Network', check:'DNS resolution: www.microsoft.com', value:'Failed', status:'Critical', evidence:'Name resolution did not return a response.', recommendation:'Check resolver configuration and network reachability.'},
      {category:'Services', check:'EventLog', value:'Running', status:'Healthy', evidence:'Startup type: Automatic', recommendation:'No immediate action required.'}
    ]
  },
  {
    id: 'UBUNTU-LAB01', platform: 'Ubuntu 24.04 LTS', location: 'Systems / Linux lab', status: 'Healthy', updated: '2026-09-09 20:38',
    findings: [
      {category:'System', check:'Operating system', value:'Ubuntu 24.04 LTS', status:'Healthy', evidence:'Hostname: UBUNTU-LAB01', recommendation:'No immediate action required.'},
      {category:'System', check:'Memory available', value:'61%', status:'Healthy', evidence:'Available memory is within the configured threshold.', recommendation:'No immediate action required.'},
      {category:'Storage', check:'Root filesystem free space', value:'58%', status:'Healthy', evidence:'34 GB free of 58 GB', recommendation:'Continue monitoring during normal use.'},
      {category:'Network', check:'DNS resolution: archive.ubuntu.com', value:'Successful', status:'Healthy', evidence:'Name resolution completed successfully.', recommendation:'No immediate action required.'},
      {category:'Services', check:'SSH service', value:'Running', status:'Healthy', evidence:'systemd service is active.', recommendation:'No immediate action required.'}
    ]
  }
];

let selectedId = endpoints[0].id;
const $ = (selector) => document.querySelector(selector);
const statusClass = (status) => status.toLowerCase();

function renderStats() {
  const all = endpoints.flatMap(e => e.findings);
  const counts = {Healthy:0, Warning:0, Critical:0, Unknown:0};
  all.forEach(f => counts[f.status]++);
  $('#stats').innerHTML = `
    <div class="stat"><span class="label">Endpoints monitored</span><strong>${endpoints.length}</strong><small>synthetic lab fleet</small></div>
    <div class="stat"><span class="label">Checks performed</span><strong>${all.length}</strong><small>across all samples</small></div>
    <div class="stat warn"><span class="label">Warnings</span><strong>${counts.Warning}</strong><small>requiring investigation</small></div>
    <div class="stat critical"><span class="label">Critical findings</span><strong>${counts.Critical}</strong><small>requiring attention</small></div>`;
}

function renderEndpointCards() {
  $('#endpointCards').innerHTML = endpoints.map(e => `
    <button class="endpoint-card ${e.id === selectedId ? 'active' : ''}" data-id="${e.id}">
      <div class="ep-top"><span class="ep-name"><i class="status-dot dot-${statusClass(e.status)}"></i>${e.id}</span><span class="badge badge-${statusClass(e.status)}">${e.status.toUpperCase()}</span></div>
      <div class="platform">${e.platform} · ${e.location}</div>
    </button>`).join('');
  document.querySelectorAll('.endpoint-card').forEach(card => card.addEventListener('click', () => { selectedId = card.dataset.id; renderAll(); }));
}

function renderReport() {
  const endpoint = endpoints.find(e => e.id === selectedId);
  const filter = $('#statusFilter').value;
  const findings = filter === 'All' ? endpoint.findings : endpoint.findings.filter(f => f.status === filter);
  $('#reportTitle').textContent = endpoint.id;
  $('#reportMeta').innerHTML = `<span>PLATFORM <b>${endpoint.platform}</b></span><span>LOCATION <b>${endpoint.location}</b></span><span>GENERATED <b>${endpoint.updated}</b></span><span>OVERALL <b class="${statusClass(endpoint.status)}-text">${endpoint.status.toUpperCase()}</b></span>`;
  $('#findingList').innerHTML = findings.length ? findings.map(f => `
    <article class="finding">
      <div class="category">${f.category}</div>
      <div><h3>${f.check}</h3><p><code>${f.value}</code> · ${f.evidence}</p><p><strong>Next step:</strong> ${f.recommendation}</p></div>
      <span class="badge badge-${statusClass(f.status)}">${f.status.toUpperCase()}</span>
    </article>`).join('') : '<p class="empty">No findings match this filter.</p>';
}

function renderAll() { renderEndpointCards(); renderReport(); }
function showToast(message) { const toast = $('#toast'); toast.textContent = message; toast.classList.add('show'); setTimeout(() => toast.classList.remove('show'), 2600); }
function downloadReport() {
  const endpoint = endpoints.find(e => e.id === selectedId);
  const blob = new Blob([JSON.stringify(endpoint, null, 2)], {type:'application/json'});
  const url = URL.createObjectURL(blob); const link = document.createElement('a');
  link.href = url; link.download = `${endpoint.id.toLowerCase()}-health-report.json`; link.click(); URL.revokeObjectURL(url);
  showToast('Report downloaded — ready to attach to a ticket.');
}

$('#statusFilter').addEventListener('change', renderReport);
$('#downloadReport').addEventListener('click', downloadReport);
$('#runDemo').addEventListener('click', () => { $('#scanTime').textContent = 'just now'; showToast('Demo scan complete — synthetic data refreshed.'); });
renderStats(); renderAll();
