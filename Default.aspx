<%@ Page Title="Portal" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="ProjectLocard.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .video-description {
            margin-top: 12px;
            color: var(--ink2);
            font-size: 12px;
            line-height: 1.6;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="hero">
        <div class="hero-copy">
            <span class="stamp">Public Access &mdash; Case File #000</span>
            <div class="kicker" style="margin-bottom:18px">Web-based Learning System <span class="tick">//</span> Forensic Science Education</div>
            <h1 class="display">Every clue has a voice.<br><span class="hl">Learn to hear it.</span></h1>
            <p class="lede">
                CaseZero is a digital learning and simulation platform that teaches forensic science, evidence analysis, and investigative procedure through structured theory, immersive scene simulations, and a full evidence-to-verdict workflow &mdash; the same disciplined logic used in real criminalistics laboratories.
            </p>
            <div class="hero-ctas">
                <a href="Academy.aspx" class="btn marker">ACCESS PUBLIC LESSONS <span class="arr">&#8594;</span></a>
                <asp:HyperLink ID="lnkHeroSecondary" runat="server" NavigateUrl="~/Register.aspx" CssClass="btn ghost" Text="REGISTER AS STUDENT" />
            </div>
            <div class="hero-stats">
                <div class="stat"><b>04</b><span>Forensic Disciplines</span></div>
                <div class="stat"><b><asp:Label ID="lblModuleCount" runat="server" Text="04" CssClass="stat-num" /></b><span>Core Modules</span></div>
                <div class="stat"><b>#01</b><span>Case Active</span></div>
                <div class="stat"><b style="font-size:22px;line-height:36px;">AUTO</b><span>Grader Engine</span></div>
            </div>
        </div>

        <div class="hero-right">
            <div class="case-folder">
                <div class="cf-head"><span>Incident Summary</span><span>CZ-2026-0417</span></div>
                <div class="cf-lines">
                    CASE ................ <span class="redact" style="width:110px"></span><br>
                    LOCATION ............ Institute Archive Wing, Level 2<br>
                    REPORTED BY ......... <span class="redact" style="width:90px"></span><br>
                    INCIDENT WINDOW ..... 21:14 &mdash; 21:52 hrs<br>
                    SCENE STATUS ........ SECURED / 3 CLUES FLAGGED<br>
                    EVIDENCE LOG ........ <span class="redact" style="width:64px"></span> ITEMS COLLECTED<br>
                    PRIORITY ............ <b style="color:var(--ox)">HIGH</b>
                </div>
                <div class="cf-barcode"></div>
                <div style="font-family:var(--mono);font-size:9px;letter-spacing:.3em;color:var(--ink3);margin-top:8px">REF&nbsp;CZ-2026-0417-ARCHIVE</div>
            </div>
        </div>
    </div>

    <div class="workflow">
        <div class="kicker">The Learning Workflow</div>
        <h2 class="title" style="margin-top:10px">Three phases. One methodology.</h2>
        <div class="wf-track">
            <div class="wf-step">
                <div class="wf-no">1</div>
                <h3>Theory &amp; Core Principles</h3>
                <p>Master the scientific foundations of dactyloscopy, serology, trace evidence, and forensic ballistics through structured digital lessons, annotated media, and knowledge checks.</p>
                <div class="wf-tag">Academy - 04 Core Modules</div>
            </div>
            <div class="wf-step">
                <div class="wf-no">2</div>
                <h3>Scene Simulation</h3>
                <p>Enter a secured virtual crime scene. Survey the environment, flag interactive evidence zones, and follow dispatch audio to reconstruct the incident timeline.</p>
                <div class="wf-tag">Simulation &middot; Case #01 Active</div>
            </div>
            <div class="wf-step">
                <div class="wf-no">3</div>
                <h3>Evidence Lab &amp; Verdict</h3>
                <p>Process collected evidence in the lab workspace, categorize findings, document your reasoning, and submit a final indictment for automated assessment.</p>
                <div class="wf-tag">Assessment &middot; Automated Grader</div>
            </div>
        </div>
    </div>

    <div class="video-block recon-container" style="margin: 0 auto 64px auto; display: block; max-width: 1000px;">
        <div style="display:flex;justify-content:space-between;align-items:flex-end;flex-wrap:wrap;gap:12px;margin-bottom:18px">
            <div>
                <div class="kicker">Illustrative Incident Reconstruction</div>
                <h3 class="sub" style="margin-top:8px">Archive Wing &mdash; Camera 04 &middot; 21:47 hrs</h3>
            </div>
            <span class="stamp ink">Exhibit A &middot; Animated Reconstruction</span>
        </div>
        <div class="video-shell">
            <canvas id="survCanvas" width="1312" height="420" role="img" aria-label="Animated illustration of a figure entering the archive wing from the right, pausing beside a desk, and leaving toward the left.">Your browser does not support the animation. Read the playback description below.</canvas>
            <div class="video-tag">SIMULATION <span class="cam">CAM 04 / LOBBY EAST</span></div>
            <div class="video-chrome">
                <button type="button" class="vc-btn" id="vidPlay" onclick="toggleVideo()" title="Play / pause" aria-label="Play animated reconstruction">&#9658;</button>
                <div class="vc-track" id="vidTrack" role="slider" tabindex="0" aria-label="Playback position" aria-valuemin="0" aria-valuemax="34" aria-valuenow="0" aria-orientation="horizontal" onkeydown="seekVideoByKeyboard(event)" onclick="seekVideo(event)"><div class="vc-fill" id="vidFill"></div></div>
                <div class="vc-time" id="vidTime">00:00 / 00:34</div>
            </div>
        </div>
        <p class="video-description"><strong>Playback description:</strong> This is an animated reconstruction, not original CCTV footage. At 00:03 a figure enters from the right, pauses beside the desk from about 00:08 to 00:11, then exits left by about 00:16. The on-screen clock shows 21:47; seconds advance with playback.</p>
    </div>

    <script type="text/javascript">
        var cv = document.getElementById('survCanvas');
        var cx = cv ? cv.getContext('2d') : null;
        var vidT = 0, vidPlaying = false, vidRAF, lastTick = 0;
        var VID_DUR = 34;

        function toggleVideo() {
            if (!cv) return;
            vidPlaying = !vidPlaying;
            if (vidPlaying && vidT >= VID_DUR) {
                vidT = 0;
                drawScene(vidT);
                updateVideoControls();
            }
            var btn = document.getElementById('vidPlay');
            if (btn) {
                btn.innerHTML = vidPlaying ? '&#10073;&#10073;' : '&#9658;';
                btn.setAttribute('aria-label', vidPlaying ? 'Pause animated reconstruction' : 'Play animated reconstruction');
            }
            if (vidPlaying) {
                lastTick = performance.now();
                vidLoop();
            } else if (vidRAF) {
                cancelAnimationFrame(vidRAF);
                vidRAF = null;
            }
        }

        function vidLoop() {
            if (!vidPlaying) return;
            var now = performance.now();
            vidT += (now - lastTick) / 1000;
            lastTick = now;
            if (vidT >= VID_DUR) {
                vidT = VID_DUR;
                toggleVideo();
            }
            drawScene(vidT);
            updateVideoControls();
            vidRAF = requestAnimationFrame(vidLoop);
        }

        function seekVideo(e) {
            if (!cv) return;
            var r = e.currentTarget.getBoundingClientRect();
            vidT = Math.max(0, Math.min(1, (e.clientX - r.left) / r.width)) * VID_DUR;
            drawScene(vidT);
            updateVideoControls();
        }

        function seekVideoByKeyboard(e) {
            var nextTime = vidT;
            if (e.key === 'ArrowRight') nextTime += 1;
            else if (e.key === 'ArrowLeft') nextTime -= 1;
            else if (e.key === 'Home') nextTime = 0;
            else if (e.key === 'End') nextTime = VID_DUR;
            else return;

            e.preventDefault();
            vidT = Math.max(0, Math.min(VID_DUR, nextTime));
            drawScene(vidT);
            updateVideoControls();
        }

        function updateVideoControls() {
            var fill = document.getElementById('vidFill');
            if (fill) fill.style.width = (vidT / VID_DUR * 100) + '%';
            var s = Math.floor(vidT % 60);
            var timeEl = document.getElementById('vidTime');
            if (timeEl) timeEl.textContent = '00:' + String(s).padStart(2, '0') + ' / 00:34';
            var track = document.getElementById('vidTrack');
            if (track) track.setAttribute('aria-valuenow', String(s));
        }

        function drawScene(t) {
            if (!cv || !cx) return;
            var W = cv.width, H = cv.height;
            cx.fillStyle = '#16181B';
            cx.fillRect(0, 0, W, H);

            // room perspective
            cx.strokeStyle = 'rgba(160,180,200,.10)';
            cx.lineWidth = 1;
            for (var i = 0; i <= 12; i++) {
                cx.beginPath();
                cx.moveTo(W / 2 + (i - 6) * 140, H * 0.62);
                cx.lineTo(W / 2 + (i - 6) * 420, H);
                cx.stroke();
            }
            for (var j = 1; j <= 4; j++) {
                var y = H * 0.62 + Math.pow(j / 4, 1.7) * H * 0.38;
                cx.beginPath();
                cx.moveTo(0, y);
                cx.lineTo(W, y);
                cx.stroke();
            }

            // back wall + door glow
            cx.fillStyle = '#1E2228';
            cx.fillRect(W * 0.55, H * 0.12, W * 0.16, H * 0.5);
            cx.fillStyle = 'rgba(150,190,230,.10)';
            cx.fillRect(W * 0.585, H * 0.16, W * 0.09, H * 0.42);

            // shelf silhouettes
            cx.fillStyle = '#101215';
            cx.fillRect(W * 0.08, H * 0.2, W * 0.2, H * 0.42);
            for (var r = 0; r < 4; r++) {
                for (var c = 0; c < 6; c++) {
                    cx.fillStyle = 'rgba(60,70,84,' + (0.35 + ((r * 6 + c) % 3) * 0.12) + ')';
                    cx.fillRect(W * 0.085 + c * W * 0.031, H * 0.215 + r * H * 0.1, W * 0.024, H * 0.08);
                }
            }

            // walking figure t=3..13 (enters right, pauses at desk ~8..11, exits left)
            if (t > 3 && t < 16) {
                var fx;
                if (t < 8) fx = W * 0.95 - (t - 3) / 5 * W * 0.45;
                else if (t < 11) fx = W * 0.5 + Math.sin((t - 8) * 2) * 4;
                else fx = W * 0.5 - (t - 11) / 5 * W * 0.55;
                var fy = H * 0.66, sc = 1 + (fx - W * 0.5) / W * 0.35;
                cx.fillStyle = 'rgba(8,9,11,.92)';
                cx.beginPath();
                cx.arc(fx, fy - 78 * sc, 13 * sc, 0, 7);
                cx.fill(); // head
                cx.fillRect(fx - 14 * sc, fy - 66 * sc, 28 * sc, 52 * sc); // torso
                cx.fillRect(fx - 12 * sc, fy - 16 * sc, 9 * sc, 16 * sc);
                cx.fillRect(fx + 3 * sc, fy - 16 * sc, 9 * sc, 16 * sc); // legs
            }

            // desk + mug (static)
            cx.fillStyle = 'rgba(30,26,20,.95)';
            cx.fillRect(W * 0.36, H * 0.55, W * 0.18, H * 0.1);
            cx.fillStyle = 'rgba(120,60,50,.9)';
            cx.fillRect(W * 0.44, H * 0.5, 18, 22);

            // scanlines + vignette
            cx.fillStyle = 'rgba(0,0,0,.16)';
            for (var sy = 0; sy < H; sy += 4) {
                cx.fillRect(0, sy, W, 1.4);
            }
            var vg = cx.createRadialGradient(W / 2, H / 2, H * 0.35, W / 2, H / 2, H * 0.95);
            vg.addColorStop(0, 'rgba(0,0,0,0)');
            vg.addColorStop(1, 'rgba(0,0,0,.55)');
            cx.fillStyle = vg;
            cx.fillRect(0, 0, W, H);

            // timestamp
            cx.font = '600 15px "IBM Plex Mono", monospace';
            cx.fillStyle = 'rgba(235,240,245,.85)';
            cx.fillText('2026-09-17  21:47:' + String(Math.floor(t % 60)).padStart(2, '0'), W - 235, H - 20);
            cx.fillStyle = 'rgba(255,87,87,.9)';
            cx.beginPath();
            cx.arc(W - 255, H - 25, 5, 0, 7);
            cx.fill();
        }

        // Initialize static first frame
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', function () { drawScene(0); });
        } else {
            drawScene(0);
        }
    </script>
</asp:Content>
