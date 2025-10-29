// Simple diagnostics dashboard using roslibjs
(function(){
  // Default to current host if no ws param; use 9090
  const defaultWs = `ws://${window.location.hostname || 'localhost'}:9090`;
  const WS_URL = (new URLSearchParams(window.location.search).get('ws')) || defaultWs;
  const wsaddr = document.getElementById('wsaddr');
  if (wsaddr) wsaddr.textContent = WS_URL;

  if (!window.ROSLIB) {
    console.error('roslibjs not loaded. Ensure internet access to CDN or provide vendor/roslib.min.js');
    if (wsaddr) wsaddr.textContent = WS_URL + ' (roslibjs missing)';
    const container = document.getElementById('container');
    if (container) {
      const warn = document.createElement('div');
      warn.style.color = '#e67e22';
      warn.style.margin = '8px 0';
      warn.textContent = 'roslibjs is missing. If offline, run scripts/download_web_vendor.bash and reload.';
      container.appendChild(warn);
    }
    return; // stop here
  }

  const ros = new ROSLIB.Ros({ url: WS_URL });
  ros.on('connection', () => {
    console.log('Connected to rosbridge');
    if (wsaddr) wsaddr.textContent = WS_URL + ' (connected)';
  });
  ros.on('error', (err) => {
    console.error('Error connecting to rosbridge', err);
    if (wsaddr) wsaddr.textContent = WS_URL + ' (error)';
  });
  ros.on('close', () => {
    console.log('Connection to rosbridge closed');
    if (wsaddr) wsaddr.textContent = WS_URL + ' (closed)';
  });

  const topic = new ROSLIB.Topic({
    ros: ros,
    name: '/diagnostics',
    messageType: 'diagnostic_msgs/DiagnosticArray'
  });

  const container = document.getElementById('container');
  const items = {}; // name -> DOM element

  // History tracking for chart
  const maxPoints = 100;
  const series = {}; // name -> { color, data: [level], label }
  const colors = {
    0: '#2ecc71', // green
    1: '#f1c40f', // yellow
    2: '#e74c3c', // red
    'default': '#95a5a6'
  };
  function levelToColor(l){
    return (l in colors) ? colors[l] : colors['default'];
  }
  function formatValues(values){
    if(!values || !values.length) return '';
    return values.map(kv => `${kv.key}: ${kv.value}`).join(', ');
  }

  // Chart.js setup
  const ctx = document.getElementById('historyChart');
  const chart = (ctx && window.Chart) ? new Chart(ctx, {
    type: 'line',
    data: { labels: [], datasets: [] },
    options: {
      responsive: true,
      animation: false,
      scales: {
        y: {
          min: -0.5, max: 2.5, ticks: {
            callback: (v) => ({0:'OK',1:'WARN',2:'ERROR'})[v] || ''
          }
        },
        x: { ticks: { display: false } }
      },
      plugins: { legend: { display: true, position: 'bottom' } },
      elements: { point: { radius: 0 } }
    }
  }) : null;

  function ensureSeries(name, color){
    if(series[name]) return;
    series[name] = { label: name, color, data: [] };
    if(chart){
      chart.data.datasets.push({
        label: name,
        data: [],
        borderColor: color,
        backgroundColor: color,
        tension: 0.2
      });
    }
  }

  function pushData(name, level){
    const s = series[name];
    s.data.push(level);
    if(s.data.length > maxPoints) s.data.shift();
  }

  function redrawChart(){
    if(!chart) return;
    // grow labels to match longest series length
    const len = Math.max(0, ...Object.values(series).map(s => s.data.length));
    chart.data.labels = Array.from({length: len}, (_, i) => i);
    chart.data.datasets.forEach(ds => {
      const s = series[ds.label];
      ds.data = s ? s.data.slice() : [];
    });
    chart.update('none');
  }

  // Throttle chart updates
  let lastUpdate = 0; const chartIntervalMs = 1000;

  topic.subscribe(function(msg){
    const now = Date.now();
    msg.status.forEach(function(s){
      const name = s.name || 'unknown';
      const color = levelToColor(s.level);
      const message = s.message || '';
      const values = formatValues(s.values);

      ensureSeries(name, color);
      pushData(name, s.level);

      if(!items[name]){
        const el = document.createElement('div');
        el.className = 'status';
        el.innerHTML = `
          <div class="dot" id="dot-${name}"></div>
          <div style="flex:1">
            <div><span class="name">${name}</span><span class="message" id="msg-${name}"></span></div>
            <div class="values" id="vals-${name}"></div>
          </div>
        `;
        container.appendChild(el);
        items[name] = el;
      }

      const dot = document.getElementById(`dot-${name}`);
      const msgEl = document.getElementById(`msg-${name}`);
      const valsEl = document.getElementById(`vals-${name}`);
      if(dot) dot.style.background = color;
      if(msgEl) msgEl.textContent = message;
      if(valsEl) valsEl.textContent = values;
    });

    if(now - lastUpdate > chartIntervalMs){
      lastUpdate = now;
      redrawChart();
    }
  });
})();
