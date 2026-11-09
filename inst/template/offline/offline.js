/* EDM - prova offline
 * Funciona sem internet: questões, figuras e fórmulas (MathML) estão neste arquivo.
 * As respostas são salvas no navegador (localStorage) a cada alteração; se a energia
 * cair, basta abrir o arquivo de novo. Ao CONCLUIR a prova é corrigida e é gerado um
 * código (texto e QR Code) com as respostas, para o professor recorrigir no EDM.
 */
(function () {
  "use strict";

  var D = window.EDM_DATA;
  var TXT = {
    br: {
      version: "Versão", name: "Nome completo", id: "Matrícula", points: "pt",
      question: "Questão", choose_one: "Marque uma alternativa.", choose_many: "Marque todas as alternativas corretas.",
      number_hint: "Use vírgula ou ponto para decimais.", essay: "Resposta discursiva (corrigida pelo professor).",
      finish: "CONCLUIR", saved: "Respostas salvas neste computador.", nosave: "Atenção: este navegador não permite salvar as respostas. Não feche a prova antes de concluir.",
      need_id: "Preencha o nome e a matrícula antes de concluir.",
      confirm: "Depois de concluir, não será possível alterar as respostas. Confirmar?",
      unanswered: " questão(ões) sem resposta.",
      result: "Resultado", grade: "Nota", of: "de", manual_note: "Questões discursivas serão corrigidas pelo professor e não entram nesta nota.",
      ok: "Certa", wrong: "Errada", partial: "Parcial", manual: "Discursiva", blank: "Em branco",
      code_title: "Código de verificação", code_help: "Entregue este código ao professor (copiando o texto, mostrando o QR Code ou enviando o arquivo). A nota oficial é a recorrigida pelo professor.",
      copy: "Copiar código", copied: "Código copiado!", download: "Baixar arquivo de resposta",
      qr_too_long: "As respostas são longas demais para o QR Code. Use o código em texto ou o arquivo.",
      concluded_at: "Prova concluída em",
      start_title: "Antes de começar",
      start_text: "Ao iniciar, a prova ocupa a tela inteira. Não saia da prova (minimizar, trocar de janela ou de aba, apertar Esc ou fechar o navegador) até clicar em CONCLUIR: cada saída é registrada, com o tempo que você ficou fora, e enviada ao professor junto com as suas respostas.",
      start_btn: "Iniciar prova",
      reopen_title: "A prova foi fechada e reaberta",
      reopen_text: "Isso foi registrado como uma saída da prova. Suas respostas foram mantidas.",
      continue_btn: "Continuar prova",
      away_title: "Você saiu da prova",
      away_text: "Esta saída foi registrada e será informada ao professor. Saídas registradas até agora: ",
      back_btn: "Voltar à prova",
      exits: "Saídas da prova registradas: ",
      away_time: "tempo fora: "
    },
    en: {
      version: "Version", name: "Full name", id: "Student ID", points: "pt",
      question: "Question", choose_one: "Choose one alternative.", choose_many: "Choose all correct alternatives.",
      number_hint: "Use comma or point for decimals.", essay: "Essay answer (graded by the teacher).",
      finish: "FINISH", saved: "Answers saved on this computer.", nosave: "Warning: this browser cannot save your answers. Do not close the exam before finishing.",
      need_id: "Fill in your name and student ID before finishing.",
      confirm: "After finishing you will not be able to change your answers. Confirm?",
      unanswered: " unanswered question(s).",
      result: "Result", grade: "Grade", of: "of", manual_note: "Essay questions will be graded by the teacher and are not included in this grade.",
      ok: "Correct", wrong: "Wrong", partial: "Partial", manual: "Essay", blank: "Blank",
      code_title: "Verification code", code_help: "Give this code to your teacher (copy the text, show the QR Code or send the file). The official grade is the one recomputed by the teacher.",
      copy: "Copy code", copied: "Code copied!", download: "Download answer file",
      qr_too_long: "The answers are too long for a QR Code. Use the text code or the file.",
      concluded_at: "Exam finished on",
      start_title: "Before you start",
      start_text: "When you start, the exam fills the whole screen. Do not leave the exam (minimize, switch window or tab, press Esc or close the browser) until you click FINISH: every exit is recorded, with the time you were away, and sent to the teacher with your answers.",
      start_btn: "Start exam",
      reopen_title: "The exam was closed and reopened",
      reopen_text: "This was recorded as an exit from the exam. Your answers were kept.",
      continue_btn: "Continue exam",
      away_title: "You left the exam",
      away_text: "This exit was recorded and will be reported to the teacher. Exits recorded so far: ",
      back_btn: "Back to the exam",
      exits: "Exits from the exam recorded: ",
      away_time: "time away: "
    }
  };
  var T = TXT[D.lang] || TXT.br;
  var LETTERS = "abcdefghijklmnopqrstuvwxyz";

  /* ---------------- gabarito (ofuscado no arquivo) ---------------- */
  function utf8Bytes(s) { return new TextEncoder().encode(s); }
  function decodeKey() {
    var bin = atob(D.key), mask = utf8Bytes(D.exam.id + ":" + D.exam.version);
    var bytes = new Uint8Array(bin.length);
    for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i) ^ mask[i % mask.length];
    return JSON.parse(new TextDecoder().decode(bytes));
  }
  var KEY = decodeKey();

  /* ---------------- armazenamento ---------------- */
  var STORE = "edm-prova-" + D.exam.id + "-v" + D.exam.version;
  var canSave = true;
  function load() {
    try { var s = window.localStorage.getItem(STORE); return s ? JSON.parse(s) : null; }
    catch (e) { canSave = false; return null; }
  }
  function save() {
    try { window.localStorage.setItem(STORE, JSON.stringify(state)); }
    catch (e) { canSave = false; }
  }
  var state = load() || { nome: "", matricula: "", answers: {}, concluded: false };
  // registro de saídas: n = saídas (inclui fechar a prova), t = ms fora, r = vezes que foi reaberta
  if (!state.log) state.log = { n: 0, t: 0, r: 0 };

  /* ---------------- correção ---------------- */
  function toNumber(x) {
    if (x === null || x === undefined) return NaN;
    x = String(x).trim().replace(/\s+/g, "");
    if (x === "") return NaN;
    if (x.indexOf(",") >= 0) x = x.replace(/\./g, "").replace(",", ".");
    return /^[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?$/.test(x) ? parseFloat(x) : NaN;
  }
  function normText(x) {
    return String(x === null || x === undefined ? "" : x).trim().replace(/\s+/g, " ").toLowerCase();
  }
  function isBlank(k, a) {
    if (a === undefined || a === null) return true;
    if (k.t === "s") return typeof a !== "number";
    if (k.t === "m") return a.indexOf(true) < 0;
    if (k.t === "c") { for (var i = 0; i < k.p.length; i++) if (!isBlank(k.p[i], a[i])) return false; return true; }
    return String(a).trim() === "";
  }
  /* devolve a fração da questão (0 a 1) ou null para discursiva */
  function score(k, a) {
    if (k.t === "e") return null;
    if (isBlank(k, a)) return 0;
    if (k.t === "s") return a === k.c ? 1 : 0;
    if (k.t === "m") {
      var ntrue = 0, right = 0, wrong = 0;
      for (var i = 0; i < k.c.length; i++) {
        if (k.c[i]) ntrue++;
        if (a[i] && k.c[i]) right++;
        if (a[i] && !k.c[i]) wrong++;
      }
      if (ntrue === 0) return wrong === 0 ? 1 : 0;
      return Math.max(0, (right - wrong) / ntrue);
    }
    if (k.t === "n") { var v = toNumber(a); return !isNaN(v) && Math.abs(v - k.c) <= k.tol + 1e-9 ? 1 : 0; }
    if (k.t === "t") return normText(a) === normText(k.c) ? 1 : 0;
    if (k.t === "c") {
      var s = 0;
      for (var j = 0; j < k.p.length; j++) s += score(k.p[j], a ? a[j] : undefined) || 0;
      return s / k.p.length;
    }
    return 0;
  }
  function grade() {
    var earned = 0, max = 0, per = [];
    for (var i = 0; i < D.questions.length; i++) {
      var q = D.questions[i], k = KEY[i], a = state.answers[i];
      var f = score(k, a);
      var st = f === null ? "manual" : isBlank(k, a) ? "blank" : f >= 1 - 1e-9 ? "ok" : f <= 1e-9 ? "wrong" : "partial";
      per.push({ status: st, fraction: f, points: q.points });
      if (f !== null) { earned += f * q.points; max += q.points; }
    }
    return { earned: earned, max: max, grade: max > 0 ? 10 * earned / max : 0, per: per };
  }

  /* ---------------- código de verificação ---------------- */
  function b64url(s) {
    var bytes = utf8Bytes(s), bin = "";
    for (var i = 0; i < bytes.length; i++) bin += String.fromCharCode(bytes[i]);
    return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
  }
  function fnv1a(s) {
    var h = 0x811c9dc5;
    for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; }
    return ("0000000" + h.toString(16)).slice(-8);
  }
  function makeCode(r) {
    var payload = { e: D.exam.id, v: D.exam.version, n: state.nome, m: state.matricula,
                    a: D.questions.map(function (q, i) { return state.answers[i] === undefined ? null : state.answers[i]; }),
                    s: Math.round(r.grade * 100) / 100, d: state.concludedAt,
                    x: [state.log.n, Math.round(state.log.t / 1000), state.log.r] };
    var body = b64url(JSON.stringify(payload));
    return "EDM1." + body + "." + fnv1a(body);
  }

  /* ---------------- interface ---------------- */
  function el(tag, attrs, children) {
    var e = document.createElement(tag);
    if (attrs) for (var k in attrs) {
      if (k === "html") e.innerHTML = attrs[k];
      else if (k === "text") e.textContent = attrs[k];
      else if (k === "class") e.className = attrs[k];
      else e.setAttribute(k, attrs[k]);
    }
    (children || []).forEach(function (c) { if (c) e.appendChild(c); });
    return e;
  }
  function fmt(x) { return (Math.round(x * 100) / 100).toLocaleString(D.lang === "br" ? "pt-BR" : "en-US"); }
  function setAnswer(i, value) { state.answers[i] = value; save(); showSaved(); }
  function setPart(i, j, value) {
    var a = state.answers[i] || []; a[j] = value; state.answers[i] = a; save(); showSaved();
  }

  var inputs = [], savedNote;
  function track(node) { inputs.push(node); if (state.concluded) node.disabled = true; return node; }
  function showSaved() { if (savedNote) savedNote.textContent = canSave ? T.saved : T.nosave; }

  function choiceList(name, items, multi, current, onChange) {
    var ul = el("ul", { "class": "edm-options" });
    items.forEach(function (html, j) {
      var input = track(el("input", { type: multi ? "checkbox" : "radio", name: name }));
      if (multi ? (current && current[j]) : current === j) input.checked = true;
      input.addEventListener("change", function () {
        if (multi) {
          var boxes = ul.querySelectorAll("input"), v = [];
          for (var b = 0; b < boxes.length; b++) v.push(boxes[b].checked);
          onChange(v);
        } else onChange(j);
      });
      ul.appendChild(el("li", null, [el("label", null, [input, el("span", { "class": "edm-letter", text: LETTERS[j] + ")" }), el("span", { html: html })])]));
    });
    return ul;
  }
  function textField(current, onChange, numeric) {
    var input = track(el("input", { type: "text", inputmode: numeric ? "decimal" : "text", autocomplete: "off" }));
    input.value = current === undefined || current === null ? "" : current;
    input.addEventListener("input", function () { onChange(input.value); });
    var wrap = el("div", { "class": "edm-answer" }, [input]);
    if (numeric) wrap.appendChild(el("span", { "class": "edm-hint", text: T.number_hint }));
    return wrap;
  }
  function partField(q, i, part, j) {
    var cur = (state.answers[i] || [])[j];
    var cb = function (v) { setPart(i, j, v); };
    if (part.type === "schoice" || part.type === "mchoice")
      return choiceList("q" + i + "p" + j, part.items, part.type === "mchoice", cur, cb);
    return textField(cur, cb, part.type === "num");
  }

  function renderQuestion(q, i) {
    var body = el("div", { "class": "edm-q-body", html: q.html });
    var card = el("div", { "class": "edm-card edm-question", id: "q" + (i + 1) }, [
      el("div", { "class": "edm-q-title" }, [
        el("span", { text: T.question + " " + (i + 1) }),
        el("span", { "class": "edm-q-points", text: fmt(q.points) + " " + T.points })
      ]), body]);
    var cur = state.answers[i];
    if (q.type === "schoice" || q.type === "mchoice") {
      card.appendChild(el("div", { "class": "edm-hint", text: q.type === "schoice" ? T.choose_one : T.choose_many }));
      card.appendChild(choiceList("q" + i, q.items, q.type === "mchoice", cur, function (v) { setAnswer(i, v); }));
    } else if (q.type === "num" || q.type === "string") {
      card.appendChild(textField(cur, function (v) { setAnswer(i, v); }, q.type === "num"));
    } else if (q.type === "essay") {
      var ta = track(el("textarea"));
      ta.value = cur || "";
      ta.addEventListener("input", function () { setAnswer(i, ta.value); });
      card.appendChild(el("div", { "class": "edm-hint", text: T.essay }));
      card.appendChild(el("div", { "class": "edm-answer" }, [ta]));
    } else if (q.type === "cloze") {
      var blanks = body.querySelectorAll(".edm-blank");
      q.parts.forEach(function (part, j) {
        var field = partField(q, i, part, j);
        if (blanks.length > j) { blanks[j].appendChild(field); return; }
        card.appendChild(el("div", { "class": "edm-part" }, [
          part.label ? el("div", { "class": "edm-part-label", html: LETTERS[j] + ") " + part.label }) : null, field]));
      });
    }
    return card;
  }

  function statusText(st) {
    return { ok: T.ok, wrong: T.wrong, partial: T.partial, manual: T.manual, blank: T.blank }[st];
  }
  function statusClass(st) { return st === "ok" ? "certo" : st === "partial" ? "parcial" : st === "manual" ? "manual" : "errado"; }

  function renderResult(app) {
    var r = grade(), code = makeCode(r);
    D.questions.forEach(function (q, i) {
      var card = document.getElementById("q" + (i + 1)), st = r.per[i].status;
      card.appendChild(el("div", { "class": "edm-status " + statusClass(st), text: statusText(st) }));
    });
    var chips = el("div", { "class": "edm-summary" });
    r.per.forEach(function (p, i) {
      chips.appendChild(el("a", { href: "#q" + (i + 1), "class": "edm-chip " + statusClass(p.status), text: (i + 1) + ": " + statusText(p.status) }));
    });
    var codeArea = el("textarea", { readonly: "readonly", id: "edm-code" }); codeArea.value = code;
    var qr = el("div", { "class": "edm-qr", id: "edm-qr" });
    try {
      var qrc = qrcode(0, "L"); qrc.addData(code, "Byte"); qrc.make();
      qr.innerHTML = qrc.createSvgTag({ cellSize: 4, margin: 2, scalable: true });
    } catch (e) { qr.appendChild(el("div", { "class": "edm-warning", text: T.qr_too_long })); }
    var copyBtn = el("button", { type: "button", text: T.copy });
    copyBtn.addEventListener("click", function () {
      codeArea.select();
      var done = function () { copyBtn.textContent = T.copied; };
      if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(code).then(done, function () { document.execCommand("copy"); done(); });
      else { document.execCommand("copy"); done(); }
    });
    var dlBtn = el("button", { type: "button", text: T.download });
    dlBtn.addEventListener("click", function () {
      var txt = [D.exam.title, T.version + " " + D.exam.version, T.name + ": " + state.nome, T.id + ": " + state.matricula,
                 T.grade + ": " + fmt(r.grade), "", code, ""].join("\r\n");
      var a = el("a", { href: URL.createObjectURL(new Blob([txt], { type: "text/plain" })),
                        download: "resposta_" + (state.matricula || "aluno").replace(/[^\w-]+/g, "_") + "_v" + D.exam.version + ".txt" });
      document.body.appendChild(a); a.click(); document.body.removeChild(a);
    });
    var res = el("div", { "class": "edm-card edm-result", id: "edm-result" }, [
      el("h2", { text: T.result }),
      el("div", { text: state.nome + " — " + T.id + " " + state.matricula }),
      el("div", { "class": "edm-meta", text: T.concluded_at + " " + new Date(state.concludedAt).toLocaleString(D.lang === "br" ? "pt-BR" : "en-US") }),
      el("div", { "class": "edm-grade", id: "edm-grade", text: T.grade + ": " + fmt(r.grade) + " " + T.of + " 10" }),
      el("div", { "class": "edm-meta", id: "edm-exits", text: T.exits + state.log.n +
        (state.log.n > 0 ? " (" + T.away_time + duration(state.log.t) + ")" : "") }),
      r.per.some(function (p) { return p.status === "manual"; }) ? el("div", { "class": "edm-meta", text: T.manual_note }) : null,
      chips,
      el("h3", { text: T.code_title }),
      el("div", { "class": "edm-meta", text: T.code_help }),
      el("div", { "class": "edm-code-box" }, [el("div", { style: "flex:1 1 320px" }, [codeArea, el("div", { "class": "edm-code-buttons" }, [copyBtn, dlBtn])]), qr])
    ]);
    app.insertBefore(res, app.children[1]);
    res.scrollIntoView();
  }

  /* ---------------- tela cheia e registro de saídas ----------------
   * Uma página não consegue impedir que o aluno saia (minimizar, Alt+Tab, Esc, fechar).
   * Ela detecta a saída, cobre as questões com um aviso e registra quantas vezes e por
   * quanto tempo; o registro vai no código de verificação para o professor. */
  var monitoring = false, ignoreUntil = 0, guard = null;
  function now() { return Date.now(); }
  function duration(ms) {
    var s = Math.round(ms / 1000), m = Math.floor(s / 60);
    return m > 0 ? m + " min " + (s % 60) + " s" : s + " s";
  }
  function isFullscreen() { return !!(document.fullscreenElement || document.webkitFullscreenElement); }
  function enterFullscreen() {
    var e = document.documentElement, f = e.requestFullscreen || e.webkitRequestFullscreen;
    if (!f) return;
    try { var p = f.call(e); if (p && p.catch) p.catch(function () {}); } catch (err) {}
  }
  function exitFullscreen() {
    var f = document.exitFullscreen || document.webkitExitFullscreen;
    if (f && isFullscreen()) { try { var p = f.call(document); if (p && p.catch) p.catch(function () {}); } catch (err) {} }
  }
  function leave() {
    if (!monitoring || state.concluded || now() < ignoreUntil || state.awayStart) return;
    state.awayStart = now();
    // com o aviso ainda aberto o aluno não voltou às questões: é a mesma saída (só soma o tempo)
    if (!guard) {
      state.log.n++;
      showGuard(T.away_title, T.away_text + state.log.n, T.back_btn);
    }
    save();
  }
  function back() {
    if (!state.awayStart) return;
    state.log.t += Math.max(0, now() - state.awayStart);
    state.awayStart = null;
    save();
  }
  function showGuard(title, text, button) {
    if (guard) guard.parentNode.removeChild(guard);
    var btn = el("button", { type: "button", "class": "edm-primary", id: "edm-guard-btn", text: button });
    btn.addEventListener("click", function () {
      enterFullscreen();
      back();
      monitoring = true;
      state.started = true;
      state.lastSeen = now();
      save();
      guard.parentNode.removeChild(guard); guard = null;
    });
    guard = el("div", { "class": "edm-guard", id: "edm-guard" }, [
      el("div", { "class": "edm-guard-box" }, [el("h2", { text: title }), el("p", { text: text }), btn])]);
    document.body.appendChild(guard);
  }
  function startMonitor() {
    document.addEventListener("visibilitychange", function () { if (document.hidden) leave(); else back(); });
    window.addEventListener("blur", leave);
    window.addEventListener("focus", back);
    var onFs = function () { if (!isFullscreen()) leave(); };
    document.addEventListener("fullscreenchange", onFs);
    document.addEventListener("webkitfullscreenchange", onFs);
    // marca de tempo para saber quanto tempo a prova ficou fechada, se for fechada
    setInterval(function () { if (monitoring && !state.awayStart && !state.concluded) { state.lastSeen = now(); save(); } }, 5000);
    if (state.started) {
      // a prova já tinha começado: foi fechada (ou a energia caiu) e reaberta
      state.log.r++;
      if (!state.awayStart) { state.log.n++; state.awayStart = state.lastSeen || now(); }
      save();
      showGuard(T.reopen_title, T.reopen_text, T.continue_btn);
    } else {
      showGuard(T.start_title, T.start_text, T.start_btn);
    }
  }

  function finish(warn) {
    if (!state.nome.trim() || !state.matricula.trim()) { warn.textContent = T.need_id; return; }
    var r = grade(), blanks = r.per.filter(function (p) { return p.status === "blank"; }).length;
    // a janela de confirmação tira o foco da página: não contar isso como saída
    ignoreUntil = now() + 60000;
    var yes = window.confirm((blanks > 0 ? blanks + T.unanswered + "\n\n" : "") + T.confirm);
    ignoreUntil = now() + 1000;
    if (!yes) return;
    monitoring = false;
    back();
    state.concluded = true;
    state.concludedAt = new Date().toISOString();
    save();
    exitFullscreen();//navegação liberada depois de concluir
    inputs.forEach(function (n) { n.disabled = true; });
    document.getElementById("edm-actions").style.display = "none";
    renderResult(document.getElementById("edm-app"));
  }

  function render() {
    var app = document.getElementById("edm-app"), e = D.exam;
    var nome = track(el("input", { type: "text", id: "edm-nome", autocomplete: "name" })); nome.value = state.nome;
    var mat = track(el("input", { type: "text", id: "edm-matricula", autocomplete: "off" })); mat.value = state.matricula;
    nome.addEventListener("input", function () { state.nome = nome.value; save(); showSaved(); });
    mat.addEventListener("input", function () { state.matricula = mat.value; save(); showSaved(); });
    var meta = [e.discipline, e.unit, e.workload, e.period, e.teacher].filter(function (x) { return x; });
    app.appendChild(el("div", { "class": "edm-card edm-header" }, [
      el("h1", { text: e.title }),
      el("div", { "class": "edm-meta" }, meta.map(function (m) { return el("span", { text: m }); }).concat([el("span", { text: T.version + " " + e.version })])),
      el("div", { "class": "edm-student" }, [
        el("label", null, [document.createTextNode(T.name), nome]),
        el("label", null, [document.createTextNode(T.id), mat])])
    ]));
    D.questions.forEach(function (q, i) { app.appendChild(renderQuestion(q, i)); });
    var warn = el("div", { "class": "edm-warning", id: "edm-warn" });
    var btn = el("button", { type: "button", "class": "edm-primary", id: "edm-finish", text: T.finish });
    btn.addEventListener("click", function () { finish(warn); });
    savedNote = el("div", { "class": "edm-save" });
    app.appendChild(el("div", { "class": "edm-card edm-actions", id: "edm-actions" }, [btn, warn, savedNote]));
    if (state.concluded) { document.getElementById("edm-actions").style.display = "none"; renderResult(app); }
    else { save(); showSaved(); startMonitor(); }
  }

  document.title = D.exam.title + " — " + T.version + " " + D.exam.version;
  render();
})();
