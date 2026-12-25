<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Engineering Thinking Lab — Rock Paper Scissors Robot</title>
<style>
  :root {
    --bg: #f6fbff;
    --card: #ffffff;
    --ink: #132238;
    --muted: #5b6d82;
    --emerald: #10b981;
    --emerald-soft: #d1fae5;
    --gold: #f59e0b;
    --gold-soft: #fef3c7;
    --terracotta: #e06d53;
    --terracotta-soft: #ffe4dc;
    --border: #e2ebf5;
  }

  * { box-sizing: border-box; }

  body {
    font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
    background:
      radial-gradient(circle at 12% 12%, rgba(16, 185, 129, 0.16), transparent 38%),
      radial-gradient(circle at 88% 10%, rgba(245, 158, 11, 0.18), transparent 40%),
      radial-gradient(circle at 50% 95%, rgba(224, 109, 83, 0.14), transparent 45%),
      var(--bg);
    color: var(--ink);
    margin: 0;
    min-height: 100vh;
    padding: 20px 14px 36px;
    display: flex;
    justify-content: center;
    overflow-x: hidden;
  }

  .confetti-layer {
    position: fixed;
    inset: 0;
    pointer-events: none;
    overflow: hidden;
    z-index: 999;
  }

  .sparkle {
    position: absolute;
    top: -20px;
    width: 10px;
    height: 14px;
    border-radius: 3px;
    opacity: 0.95;
    animation: fall var(--dur, 2.2s) linear forwards;
  }

  @keyframes fall {
    0% { transform: translateY(-20px) rotate(0deg) scale(1); opacity: 1; }
    85% { opacity: 1; }
    100% { transform: translateY(105vh) rotate(var(--rot, 540deg)) scale(0.8); opacity: 0; }
  }

  .lab-shell {
    width: 100%;
    max-width: 560px;
    display: flex;
    flex-direction: column;
    gap: 14px;
    position: relative;
    z-index: 1;
  }

  .hero {
    background: var(--card);
    border: 2px solid var(--border);
    border-radius: 24px;
    padding: 18px 20px;
    text-align: center;
    box-shadow: 0 12px 28px rgba(19, 34, 56, 0.08);
  }

  .badge {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: var(--emerald-soft);
    color: #065f46;
    padding: 5px 14px;
    border-radius: 999px;
    font-size: 13px;
    font-weight: 700;
  }

  h1 {
    margin: 10px 0 4px;
    font-size: 27px;
    letter-spacing: -0.3px;
    color: var(--ink);
  }

  .subtitle {
    margin: 0;
    color: var(--muted);
    font-size: 14px;
  }

  .controls {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: center;
    gap: 10px;
  }

  button#usb {
    font-size: 16px;
    font-weight: 700;
    padding: 11px 22px;
    border-radius: 14px;
    border: none;
    cursor: pointer;
    background: linear-gradient(135deg, var(--gold), var(--terracotta));
    color: #ffffff;
    box-shadow: 0 8px 18px rgba(224, 109, 83, 0.32);
    transition: transform 0.15s ease, filter 0.15s ease;
  }

  button#usb:hover { filter: brightness(1.05); transform: translateY(-1px); }
  button#usb.connected {
    background: linear-gradient(135deg, #10b981, #059669);
    box-shadow: 0 8px 18px rgba(16, 185, 129, 0.3);
  }

  .status-pill {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 9px 15px;
    border-radius: 14px;
    background: var(--card);
    border: 2px solid var(--border);
    font-size: 14px;
    font-weight: 600;
    color: var(--muted);
  }

  .dot {
    width: 10px;
    height: 10px;
    border-radius: 50%;
    background: #f59e0b;
  }

  .status-pill.live .dot {
    background: var(--emerald);
    box-shadow: 0 0 0 4px rgba(16, 185, 129, 0.2);
  }

  .cam-card {
    background: var(--card);
    border: 2px solid var(--border);
    border-radius: 24px;
    padding: 12px;
    box-shadow: 0 14px 34px rgba(19, 34, 56, 0.08);
    transition: box-shadow 0.25s ease, border-color 0.25s ease;
  }

  .cam-card.hand-live {
    border-color: var(--emerald);
    box-shadow: 0 0 0 5px rgba(16, 185, 129, 0.18), 0 14px 34px rgba(19, 34, 56, 0.08);
  }

  .cam-card.win-flash {
    border-color: var(--gold);
    box-shadow: 0 0 0 6px rgba(245, 158, 11, 0.32), 0 14px 34px rgba(245, 158, 11, 0.2);
  }

  .cam-frame {
    position: relative;
    border-radius: 18px;
    overflow: hidden;
    background: #0f172a;
    aspect-ratio: 4 / 3;
  }

  video {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transform: scaleX(-1);
    display: block;
  }

  .corner {
    position: absolute;
    width: 24px;
    height: 24px;
    border-color: #fde68a;
    pointer-events: none;
  }
  .corner.tl { top: 12px; left: 12px; border-top: 4px solid; border-left: 4px solid; border-top-left-radius: 8px; }
  .corner.tr { top: 12px; right: 12px; border-top: 4px solid; border-right: 4px solid; border-top-right-radius: 8px; }
  .corner.bl { bottom: 12px; left: 12px; border-bottom: 4px solid; border-left: 4px solid; border-bottom-left-radius: 8px; }
  .corner.br { bottom: 12px; right: 12px; border-bottom: 4px solid; border-right: 4px solid; border-bottom-right-radius: 8px; }

  .vision-tag {
    position: absolute;
    top: 12px;
    left: 50%;
    transform: translateX(-50%);
    background: rgba(255, 255, 255, 0.92);
    color: var(--ink);
    padding: 5px 14px;
    border-radius: 999px;
    font-size: 13px;
    font-weight: 700;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.14);
    white-space: nowrap;
  }

  .sign-legend {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 8px;
    margin-top: 10px;
  }

  .legend-item {
    background: #f8fbff;
    border: 1px solid var(--border);
    border-radius: 12px;
    padding: 8px 6px;
    text-align: center;
    font-size: 13px;
    font-weight: 600;
    color: var(--muted);
  }

  .stage-banner {
    background: var(--card);
    border: 2px solid var(--border);
    border-radius: 20px;
    padding: 16px;
    text-align: center;
    box-shadow: 0 10px 24px rgba(19, 34, 56, 0.06);
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
  }

  .arena-row {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 16px;
    flex-wrap: wrap;
  }

  .bot-wrap {
    width: 96px;
    height: 92px;
    display: grid;
    place-items: center;
  }

  .bot-svg {
    width: 92px;
    height: 88px;
    animation: botIdle 2.2s ease-in-out infinite;
    transform-origin: 50% 85%;
  }

  .bot-svg.playing { animation: botThink 0.55s ease-in-out infinite; }
  .bot-svg.happy { animation: botJump 0.65s cubic-bezier(0.28, 1.35, 0.45, 1) 3; }
  .bot-svg.sad { animation: botShake 0.45s ease-in-out 2; }

  @keyframes botIdle {
    0%, 100% { transform: translateY(0) rotate(0deg); }
    50% { transform: translateY(-4px) rotate(1.5deg); }
  }

  @keyframes botThink {
    0%, 100% { transform: translateX(0) rotate(-4deg); }
    50% { transform: translateX(0) rotate(4deg); }
  }

  @keyframes botJump {
    0% { transform: translateY(0) scale(1, 1); }
    20% { transform: translateY(4px) scale(1.08, 0.9); }
    55% { transform: translateY(-20px) scale(0.95, 1.07); }
    85% { transform: translateY(2px) scale(1.04, 0.96); }
    100% { transform: translateY(0) scale(1, 1); }
  }

  @keyframes botShake {
    0%, 100% { transform: translateX(0) rotate(0deg); }
    25% { transform: translateX(-6px) rotate(-4deg); }
    75% { transform: translateX(6px) rotate(4deg); }
  }

  .robot-choice-card {
    background: #f8fbff;
    border: 2px solid var(--border);
    border-radius: 18px;
    padding: 10px 18px;
    min-width: 158px;
    text-align: center;
    transition: transform 0.2s ease, border-color 0.2s ease, background 0.2s ease;
  }

  .robot-choice-card.active {
    border-color: var(--gold);
    background: #fffbeb;
    transform: scale(1.04);
  }

  .robot-choice-label {
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.4px;
    color: var(--muted);
  }

  .robot-choice-emoji {
    font-size: 36px;
    line-height: 1.15;
    margin-top: 2px;
  }

  .robot-choice-name {
    font-size: 15px;
    font-weight: 800;
    color: var(--ink);
  }

  #msg {
    font-size: 22px;
    font-weight: 800;
    min-height: 32px;
    line-height: 1.3;
  }

  .outcome-pill {
    display: inline-block;
    padding: 6px 18px;
    border-radius: 999px;
    font-size: 16px;
    font-weight: 800;
    background: var(--gold-soft);
    color: #92400e;
  }

  .outcome-pill.win { background: var(--emerald-soft); color: #065f46; }
  .outcome-pill.lose { background: var(--terracotta-soft); color: #9a3412; }

  .scoreboard {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 10px;
  }

  .score-box {
    background: var(--card);
    border: 2px solid var(--border);
    border-radius: 18px;
    padding: 12px 10px;
    text-align: center;
    box-shadow: 0 8px 20px rgba(19, 34, 56, 0.05);
  }

  .score-box .label { font-size: 13px; font-weight: 700; color: var(--muted); }
  .score-box .num { font-size: 28px; font-weight: 800; margin-top: 2px; }
  .score-box.robot .num { color: var(--terracotta); }
  .score-box.you .num { color: var(--emerald); }
  .score-box.draw .num { color: var(--gold); }
</style>
</head>
<body>
<div class="confetti-layer" id="confetti"></div>
<main class="lab-shell">
  <header class="hero">
    <span class="badge">⚙️ Engineering Thinking Lab</span>
    <h1>Welcome Makers!</h1>
    <p class="subtitle">Connect the Arduino, show your hand, and challenge the lab robot to Rock • Paper • Scissors</p>
  </header>

  <section class="controls">
    <button id="usb">Connect Arduino</button>
    <div class="status-pill" id="serialStatus">
      <span class="dot"></span>
      <span>Disconnected</span>
    </div>
  </section>

  <section class="cam-card" id="camCard">
    <div class="cam-frame">
      <video id="cam" autoplay playsinline muted></video>
      <div class="vision-tag" id="visionTag">Starting camera…</div>
      <span class="corner tl"></span>
      <span class="corner tr"></span>
      <span class="corner bl"></span>
      <span class="corner br"></span>
    </div>
    <div class="sign-legend">
      <div class="legend-item">✊ Rock (0)</div>
      <div class="legend-item">✋ Paper (1)</div>
      <div class="legend-item">✌️ Scissors (2)</div>
    </div>
  </section>

  <section class="stage-banner">
    <div class="arena-row">
      <div class="bot-wrap">
        <svg class="bot-svg" id="botSvg" viewBox="0 0 120 110" aria-hidden="true">
          <line x1="60" y1="10" x2="60" y2="26" stroke="#132238" stroke-width="5" stroke-linecap="round"/>
          <circle cx="60" cy="10" r="7" fill="#f59e0b"/>
          <path d="M22 64 Q8 54 14 40" fill="none" stroke="#e06d53" stroke-width="7" stroke-linecap="round"/>
          <path d="M98 64 Q112 54 106 40" fill="none" stroke="#10b981" stroke-width="7" stroke-linecap="round"/>
          <rect x="24" y="26" width="72" height="62" rx="22" fill="#e6f2ff" stroke="#132238" stroke-width="4.5"/>
          <rect x="34" y="40" width="52" height="26" rx="13" fill="#132238"/>
          <circle id="eyeL" cx="48" cy="53" r="5.5" fill="#34d399"/>
          <circle id="eyeR" cx="72" cy="53" r="5.5" fill="#34d399"/>
          <path id="botMouth" d="M51 75 Q60 81 69 75" fill="none" stroke="#132238" stroke-width="3.5" stroke-linecap="round"/>
          <circle cx="38" cy="73" r="4" fill="#fca5a5" opacity="0.75"/>
          <circle cx="82" cy="73" r="4" fill="#fca5a5" opacity="0.75"/>
          <rect x="38" y="88" width="16" height="10" rx="5" fill="#132238"/>
          <rect x="66" y="88" width="16" height="10" rx="5" fill="#132238"/>
        </svg>
      </div>

      <div class="robot-choice-card" id="robotChoiceCard">
        <div class="robot-choice-label">Robot Choice</div>
        <div class="robot-choice-emoji" id="robotChoiceEmoji">🤖</div>
        <div class="robot-choice-name" id="robotChoiceName">Waiting…</div>
      </div>
    </div>

    <div id="msg">Loading AI hand tracker…</div>
    <div class="outcome-pill" id="outcome">Ready to build &amp; play</div>
  </section>

  <section class="scoreboard" aria-label="Scoreboard">
    <div class="score-box robot">
      <div class="label">Robot</div>
      <div class="num" id="scoreRobot">0</div>
    </div>
    <div class="score-box you">
      <div class="label">فوز</div>
      <div class="num" id="scoreYou">0</div>
    </div>
    <div class="score-box draw">
      <div class="label">تعادل</div>
      <div class="num" id="scoreDraw">0</div>
    </div>
  </section>
</main>

<script type="module">
import { HandLandmarker, FilesetResolver } from "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.14";
import { serial as usbSerial } from "https://cdn.jsdelivr.net/npm/web-serial-polyfill@1.0.15/+esm";

const $ = id => document.getElementById(id);
const NAMES = ["Rock ✊", "Paper ✋", "Scissors ✌️"];
const EMOJIS = ["✊", "✋", "✌️"];
const LABELS = ["Rock (0)", "Paper (1)", "Scissors (2)"];
const STEP_MS = 260;
const history = [];
const skill = [0, 0, 0];
let writer = null, busy = false, ready = false, landmarker;
let seen = 0, gone = 0, armed = true, lastRobotPos = 0;
const score = { robot: 0, you: 0, draw: 0 };
const sleep = ms => new Promise(r => setTimeout(r, ms));
const video = $("cam");

function renderScores() {
  $("scoreRobot").textContent = score.robot;
  $("scoreYou").textContent = score.you;
  $("scoreDraw").textContent = score.draw;
}

function setRobotChoice(sign) {
  const card = $("robotChoiceCard");
  if (sign === null || sign === undefined) {
    $("robotChoiceEmoji").textContent = "🤖";
    $("robotChoiceName").textContent = "Waiting…";
    card.classList.remove("active");
    return;
  }
  $("robotChoiceEmoji").textContent = EMOJIS[sign];
  $("robotChoiceName").textContent = LABELS[sign];
  card.classList.add("active");
}

function setBotMood(mood) {
  const svg = $("botSvg");
  const mouth = $("botMouth");
  const eyeL = $("eyeL");
  const eyeR = $("eyeR");
  svg.classList.remove("playing", "happy", "sad");

  if (mood === "playing") {
    svg.classList.add("playing");
    eyeL.setAttribute("fill", "#fbbf24");
    eyeR.setAttribute("fill", "#fbbf24");
    mouth.setAttribute("d", "M54 76 Q60 73 66 76");
  } else if (mood === "happy") {
    void svg.offsetWidth;
    svg.classList.add("happy");
    eyeL.setAttribute("fill", "#34d399");
    eyeR.setAttribute("fill", "#34d399");
    mouth.setAttribute("d", "M48 73 Q60 86 72 73");
  } else if (mood === "sad") {
    void svg.offsetWidth;
    svg.classList.add("sad");
    eyeL.setAttribute("fill", "#fb7185");
    eyeR.setAttribute("fill", "#fb7185");
    mouth.setAttribute("d", "M50 81 Q60 72 70 81");
  } else {
    eyeL.setAttribute("fill", "#34d399");
    eyeR.setAttribute("fill", "#34d399");
    mouth.setAttribute("d", "M51 75 Q60 81 69 75");
  }
}

function launchSparkles() {
  const layer = $("confetti");
  const colors = ["#10b981", "#f59e0b", "#e06d53", "#38bdf8", "#f472b6", "#fde047"];
  for (let i = 0; i < 48; i++) {
    const p = document.createElement("div");
    p.className = "sparkle";
    p.style.left = Math.random() * 100 + "vw";
    p.style.background = colors[Math.floor(Math.random() * colors.length)];
    p.style.setProperty("--dur", (1.6 + Math.random() * 1.4).toFixed(2) + "s");
    p.style.setProperty("--rot", (360 + Math.floor(Math.random() * 540)) + "deg");
    p.style.animationDelay = (Math.random() * 0.25).toFixed(2) + "s";
    if (i % 3 === 0) {
      p.style.borderRadius = "50%";
      p.style.width = "10px";
      p.style.height = "10px";
    }
    layer.appendChild(p);
    setTimeout(() => p.remove(), 3400);
  }
}

async function init() {
  const files = await FilesetResolver.forVisionTasks(
    "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.14/wasm");
  landmarker = await HandLandmarker.createFromOptions(files, {
    baseOptions: { modelAssetPath: "https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task" },
    runningMode: "VIDEO", numHands: 1 });
  video.srcObject = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "user" } });
  await video.play();
  ready = true;
  $("visionTag").textContent = "Camera Ready";
  $("msg").textContent = "Connect Arduino, then show your hand";
}

function gesture() {
  const hand = landmarker.detectForVideo(video, performance.now()).landmarks[0];
  if (!hand) return null;
  const d = i => Math.hypot(hand[i].x - hand[0].x, hand[i].y - hand[0].y);
  const [i, m, r, p] = [[8,6],[12,10],[16,14],[20,18]].map(([tip, pip]) => d(tip) > d(pip) * 1.1);
  if (i && m && !r && !p) return 2;
  const n = i + m + r + p;
  return n >= 3 ? 1 : n === 0 ? 0 : null;
}

function guess(k) {
  if (history.length <= k) return null;
  const now = history.slice(history.length - k).join();
  const c = [0, 0, 0];
  for (let i = k; i < history.length; i++)
    if (history.slice(i - k, i).join() === now) c[history[i]]++;
  const max = Math.max(...c);
  return max ? c.indexOf(max) : null;
}

async function play() {
  busy = true;
  setBotMood("playing");
  $("visionTag").textContent = "Playing…";
  $("outcome").className = "outcome-pill";
  $("camCard").classList.remove("win-flash");

  const all = [guess(0), guess(1), guess(2)];
  let best = null;
  all.forEach((g, j) => { if (g !== null && (best === null || skill[j] > skill[best])) best = j; });
  const predicted = best === null ? Math.floor(Math.random() * 3) : all[best];
  const robot = (predicted + 1) % 3;

  setRobotChoice(robot);

  try {
    await writer.write(new TextEncoder().encode(String(robot)));
  } catch (err) {
    $("msg").textContent = "Serial write error: " + err.message;
    $("outcome").textContent = "Reconnect Arduino";
    $("outcome").className = "outcome-pill lose";
    setBotMood("sad");
    writer = null;
    $("serialStatus").classList.remove("live");
    $("serialStatus").lastElementChild.textContent = "Disconnected";
    $("usb").classList.remove("connected");
    $("usb").textContent = "Connect Arduino";
    busy = false;
    return;
  }

  const steps = Math.abs(robot - lastRobotPos);
  const moveTime = steps * STEP_MS;
  lastRobotPos = robot;
  await sleep(Math.max(300, moveTime));

  const votes = [0, 0, 0];
  for (let n = 0; n < 6; n++) {
    const g = gesture();
    if (g !== null) votes[g]++;
    await sleep(40);
  }

  if (Math.max(...votes) > 0) {
    const you = votes.indexOf(Math.max(...votes));
    all.forEach((g, j) => {
      if (g === null) return;
      const r = (g + 1) % 3;
      skill[j] = skill[j] * 0.9 + (r === you ? 0 : r === (you + 1) % 3 ? 1 : -1);
    });
    history.push(you);
    if (robot === you) {
      score.draw++;
      $("outcome").textContent = "تعادل! 🤝";
      setBotMood("idle");
    } else if (robot === (you + 1) % 3) {
      score.robot++;
      $("outcome").textContent = "Robot Wins — Switch up your pattern!";
      $("outcome").className = "outcome-pill lose";
      setBotMood("sad");
    } else {
      score.you++;
      $("outcome").textContent = "فوز! 🎉 You won!";
      $("outcome").className = "outcome-pill win";
      $("camCard").classList.add("win-flash");
      setBotMood("happy");
      launchSparkles();
      setTimeout(() => $("camCard").classList.remove("win-flash"), 1400);
    }
    renderScores();
    $("msg").textContent = `You: ${NAMES[you]}  •  Robot: ${NAMES[robot]}`;
  } else {
    $("msg").textContent = "Robot: " + NAMES[robot];
    $("outcome").textContent = "Hand wasn't clear — try again!";
    setBotMood("idle");
  }

  seen = 0;
  gone = 0;
  armed = false;
  $("visionTag").textContent = "Pull hand back for next round";
  $("camCard").classList.remove("hand-live");
  busy = false;
}

setInterval(() => {
  if (!ready || !writer || busy) return;
  const current = gesture();
  const hand = current !== null;
  seen = hand ? seen + 1 : 0;
  gone = hand ? 0 : gone + 1;
  $("camCard").classList.toggle("hand-live", hand);
  if (gone >= 5) {
    armed = true;
    $("visionTag").textContent = "Waiting for hand…";
  } else if (hand) {
    $("visionTag").textContent = `Detected: ${NAMES[current]}`;
  }
  if (seen >= 2 && armed) { armed = false; play(); }
}, 100);

$("usb").onclick = async () => {
  try {
    const api = /Android/i.test(navigator.userAgent) ? usbSerial : navigator.serial;
    const port = await api.requestPort();
    await port.open({ baudRate: 9600 });
    writer = port.writable.getWriter();
    lastRobotPos = 0;
    setRobotChoice(null);
    $("usb").textContent = "Connected ✓";
    $("usb").classList.add("connected");
    $("serialStatus").classList.add("live");
    $("serialStatus").lastElementChild.textContent = "Connected (9600)";
    $("msg").textContent = "Preparing Arduino…";
    await sleep(2000);
    $("msg").textContent = "Show your hand to start!";
  } catch (e) {
    $("msg").textContent = "Connection failed: " + e.message;
  }
};

init().catch(e => $("msg").textContent = "Error: " + e.message);
</script>
</body>
</html>
