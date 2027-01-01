(() => {
  "use strict";
  const get = id => document.getElementById(id);
  const panel = get("options");
  const list = get("results");
  const units = Array.from(list.querySelectorAll("details"));
  const state = value => value >= 1.005 ? "good" : value <= .995 ? "bad" : "neutral";
  const fixed = v => v.toFixed(4);
  const matches = (v, hi, lo, choice) => {
    switch (choice) {
      case "negative": return v < 1;
      case "adverse": return v <= .995;
      case "down": return hi < 1;
      case "up": return lo > 1;
      case "inside": return Math.abs(v - 1) < .005;
      default: return true;
    }
  };
  const data = (row, column) => JSON.parse(row.getAttribute("data-" + column));
  const bounds = (lo, hi) => "[" + fixed(lo) + ", " + fixed(hi) + "]";
  function update() {
    const family = get("family").value;
    const comparison = get("contrast").value;
    const metric = get("metric").value;
    const condition = get("filter").value;
    const sorting = get("sorting").value;
    const word = get("search").value.toLowerCase().trim();
    let n = 0;
    let below = 0;
    for (const item of units) {
      const rows = item.querySelectorAll("tr[data-effect]");
      let chosen;
      for (const row of rows) {
        const selected = row.dataset.effect === comparison;
        const [ratio, lo, hi, wins, ...blocks] = data(row, metric);
        row.classList.toggle("selected", selected);
        if (selected) chosen = row;
        const cell = row.querySelector(".estimate");
        cell.textContent = fixed(ratio);
        cell.className = "estimate " + state(ratio);
        row.querySelector(".band").textContent = bounds(lo, hi);
        row.querySelector(".wins").textContent = wins + " / " + blocks.length;
        row.querySelector(".ser").textContent = blocks.map(fixed).join("  ·  ");
      }
      if (!chosen || (family && family !== item.dataset.family) || !item.dataset.key.includes(word)) {
        item.hidden = true;
        continue;
      }
      const [value, lo, hi, wins, ...blocks] = data(chosen, metric);
      if (!matches(value, hi, lo, condition)) {
        item.hidden = true;
        continue;
      }
      item.hidden = false;
      n++;
      below += Number(value < 1);
      const box = item.querySelector("summary");
      const ratio = box.querySelector(".ratio");
      ratio.textContent = fixed(value);
      ratio.className = "ratio " + state(value);
      box.querySelector(".band").textContent = bounds(lo, hi);
      box.querySelector(".wins").textContent = wins + " / " + blocks.length;
      item.dataset.score = String(value);
    }
    const ordered = units.slice().sort((x, y) => {
      if (x.hidden !== y.hidden) return Number(x.hidden) - Number(y.hidden);
      const cmp = Number(x.dataset.score) - Number(y.dataset.score);
      const change = sorting === "low" ? cmp : sorting === "high" ? -cmp : 0;
      return change || Number(x.dataset.pos) - Number(y.dataset.pos);
    });
    for (const item of ordered) list.appendChild(item);
    get("summary").textContent = "显示 " + n + " / " + units.length + " 个配置，其中 " + below + " 个点估计小于 1";
    get("empty").hidden = !!n;
    const label = id => get(id).selectedOptions[0].textContent;
    get("caption").textContent = label("contrast") + "　·　" + label("metric");
  }
  panel.addEventListener("submit", e => e.preventDefault());
  panel.addEventListener("input", update);
  get("reset").addEventListener("click", () => { panel.reset(); update(); });
  get("open").addEventListener("click", () => { for (const x of units) if (!x.hidden) x.open = true; });
  get("close").addEventListener("click", () => { for (const x of units) x.open = false; });
  update();
  panel.hidden = false;
  get("actions").hidden = false;
})();
