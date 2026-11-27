<%@ Page Title="Active Crime Scene" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CrimeScene.aspx.cs" Inherits="ProjectLocard.CrimeScene" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .scene-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 24px;
        }

        .scene-brief-box {
            width: 800px;
            max-width: 100%;
            background: #FBF8F1;
            border: 1.5px solid var(--ink);
            box-shadow: 6px 6px 0 rgba(27,24,19,.1);
            padding: 24px;
        }

        .scene-canvas-frame {
            width: 800px;
            max-width: 100%;
            height: auto;
            aspect-ratio: 800 / 437;
            border: 2px solid var(--ink);
            box-shadow: 8px 8px 0 rgba(27,24,19,.15);
            background: #000;
            overflow: hidden;
            position: relative;
        }

        .scene-canvas-frame img {
            display: block;
            width: 100% !important;
            height: auto !important;
        }

        .scene-hint {
            display: none;
            width: 800px;
            max-width: 100%;
            border-left: 3px solid var(--marker);
            padding-left: 14px;
            font-family: var(--mono);
            font-size: 11px;
            color: var(--ink3);
            line-height: 1.7;
        }

        .scene-hint.is-visible {
            display: block;
        }

        .scene-dock {
            width: 800px;
            max-width: 100%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }

        .dispatch-console {
            margin-top: 20px;
            padding: 18px 20px;
            color: var(--paper);
            background: #1B1813;
            border: 1px solid rgba(242,183,5,.55);
            border-left: 5px solid var(--marker);
            box-shadow: 4px 4px 0 rgba(27,24,19,.16);
        }

        .dispatch-console-head,
        .dispatch-console-meta,
        .dispatch-console-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }

        .dispatch-console-head {
            margin-bottom: 16px;
            color: var(--marker);
            font-family: var(--mono);
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .12em;
            text-transform: uppercase;
        }

        .dispatch-live-status {
            padding: 5px 8px;
            border: 1px solid rgba(245,241,232,.2);
            color: rgba(245,241,232,.72);
            font-size: 9px;
            letter-spacing: .08em;
            white-space: nowrap;
        }

        .dispatch-console-controls {
            display: grid;
            grid-template-columns: 48px minmax(0, 1fr) 150px;
            align-items: center;
            gap: 16px;
        }

        .dispatch-play-button {
            width: 46px;
            height: 46px;
            border: 1px solid var(--marker);
            color: var(--ink);
            background: var(--marker);
            font-size: 17px;
            cursor: pointer;
        }

        .dispatch-play-button:hover,
        .dispatch-play-button:focus-visible {
            background: #FFD34D;
            outline: 2px solid var(--paper);
            outline-offset: 2px;
        }

        .dispatch-console-meta {
            margin-bottom: 8px;
            color: rgba(245,241,232,.82);
            font-family: var(--mono);
            font-size: 10px;
        }

        .dispatch-console-meta strong {
            color: var(--paper);
            letter-spacing: .06em;
        }

        .dispatch-time {
            color: var(--marker);
            white-space: nowrap;
        }

        .dispatch-range {
            width: 100%;
            height: 6px;
            margin: 4px 0;
            border-radius: 0;
            appearance: none;
            -webkit-appearance: none;
            background: linear-gradient(to right, var(--marker) 0%, var(--marker) var(--range-progress, 0%), rgba(245,241,232,.25) var(--range-progress, 0%), rgba(245,241,232,.25) 100%);
            cursor: pointer;
        }

        .dispatch-range::-webkit-slider-thumb {
            width: 13px;
            height: 13px;
            border: 2px solid var(--ink);
            border-radius: 50%;
            appearance: none;
            -webkit-appearance: none;
            background: var(--marker);
        }

        .dispatch-range::-moz-range-thumb {
            width: 10px;
            height: 10px;
            border: 2px solid var(--ink);
            border-radius: 50%;
            background: var(--marker);
        }

        .dispatch-range:focus-visible {
            outline: 2px solid var(--paper);
            outline-offset: 5px;
        }

        .dispatch-console-footer {
            margin-top: 6px;
            color: rgba(245,241,232,.58);
            font-family: var(--mono);
            font-size: 9px;
            letter-spacing: .08em;
        }

        .dispatch-volume {
            display: grid;
            grid-template-columns: auto minmax(60px, 1fr);
            align-items: center;
            gap: 10px;
            color: rgba(245,241,232,.72);
            font-family: var(--mono);
            font-size: 9px;
            letter-spacing: .08em;
        }

        .dispatch-audio {
            display: none;
        }

        @media (max-width: 600px) {
            .dispatch-console {
                padding: 15px;
            }
            .dispatch-console-controls {
                grid-template-columns: 46px minmax(0, 1fr);
                gap: 12px;
            }
            .dispatch-volume {
                grid-column: 2;
            }
            .dispatch-console-meta strong {
                font-size: 9px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CRIME SCENE INVESTIGATION // INCIDENT ZERO</div>
            <h1 class="title">Virtual Crime Scene</h1>
            <p class="lede" style="margin-top:14px">
                The incident environment has been secured. Survey the room, inspect active evidence zones by clicking on physical traces, and review audio dispatch evidence before processing the laboratory dossier.
            </p>
        </div>
        <div class="head-meta">
            Scene Status<br />
            <span class="stamp teal" style="font-size:10px">Secured / Active</span>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="scene-container">
            <asp:Panel ID="pnlGateCluesAlert" runat="server" Visible="false" CssClass="alert show" style="width: 800px; max-width: 100%; margin-bottom: 20px;">
                <span class="a-ico">!</span>
                <div>
                    <b>EVIDENCE LAB LOCKED:</b> You must collect physical evidence traces from the crime scene before accessing the laboratory dossier. Inspect the room and click on the evidence hotspots below.
                </div>
            </asp:Panel>

            <div class="card" style="width: 800px; max-width: 100%; padding: 24px 28px; margin-bottom: 20px; border-left: 5px solid var(--marker); background: #FAF7F0;">
                <div style="font-family: var(--mono); font-size: 11px; letter-spacing: 0.1em; color: var(--ox); margin-bottom: 4px;">
                    ACTIVE INVESTIGATION // CASE CZ-2026-0417: THE ARCHIVE BREACH
                </div>
                <h3 style="font-family: var(--serif); font-size: 20px; color: var(--ink); margin-bottom: 8px;">
                    North Campus Archive Wing &mdash; Evidence Collection Protocol
                </h3>
                <p style="font-size: 13.5px; line-height: 1.7; color: var(--ink2); margin-bottom: 12px;">
                    At 21:47 hours, security perimeter sensors detected unauthorized entry into the Level 2 Archive Wing. Preliminary inspections reveal ransacked file drawers, a shattered exterior window, and blood markings on the floor. Follow field collection protocol below:
                </p>
                <ul style="font-size: 13px; line-height: 1.8; color: var(--ink); font-family: var(--mono); margin: 0 0 16px 20px;">
                    <li><strong>Step 1 (Dispatch Audio):</strong> Click <em>Play Transmission</em> to review the 911 dispatch log and establish the suspect's timeline.</li>
                    <li><strong>Step 2 (Evidence Hotspots):</strong> Survey the archive. Inspect the room and click on 3 suspicious physical traces to secure them for laboratory examination.</li>
                    <li><strong>Step 3 (Laboratory Dossier):</strong> Once all 3 traces are collected, click <em>Open Evidence Lab</em> to classify patterns and prepare your indictment.</li>
                </ul>
            </div>

            <div class="scene-brief-box">
                <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;margin-bottom:12px;">
                    <div>
                        <span class="kicker" style="color:var(--ox)">CASE BRIEFING &bull; CLASSIFIED</span>
                        <h3 style="font-family:var(--serif);font-size:22px;font-weight:900;margin-top:4px;">
                            <asp:Label ID="lblCaseTitle" runat="server" Text="" />
                        </h3>
                    </div>
                    <span class="chip">
                        <asp:Label ID="lblCaseDifficulty" runat="server" Text="Difficulty: Beginner" />
                    </span>
                </div>

                <p style="font-size:14px;line-height:1.65;color:var(--ink2);margin-bottom:18px;">
                    <asp:Label ID="lblCaseDescription" runat="server" Text="Briefing: At 21:47 hours, perimeter sensors detected unauthorized entry into the Level 2 Archive Wing. Preliminary inspection reveals ransacked file drawers, a shattered exterior window, and passive blood droplets on the floor." />
                </p>

                <div class="dispatch-console" aria-label="Dispatch audio evidence player">
                    <div class="dispatch-console-head">
                        <span>Audio Evidence // Dispatch Recording</span>
                        <span class="dispatch-live-status" id="dispatchStatus" role="status" aria-live="polite">READY // PLAYBACK STANDING BY</span>
                    </div>
                    <div class="dispatch-console-controls">
                        <button class="dispatch-play-button" id="dispatchPlay" type="button" aria-label="Play dispatch recording">
                            <span id="dispatchPlayIcon" aria-hidden="true">&#9654;</span>
                        </button>
                        <div>
                            <div class="dispatch-console-meta">
                                <strong>CASE AUDIO // 911 DISPATCH</strong>
                                <span class="dispatch-time"><span id="dispatchCurrentTime">00:00</span> / <span id="dispatchDuration">--:--</span></span>
                            </div>
                            <input class="dispatch-range" id="dispatchSeek" type="range" min="0" max="1000" value="0" aria-label="Seek through dispatch recording" />
                            <div class="dispatch-console-footer">
                                <span>FREQ 460.125 MHz</span>
                                <span>RECORDING // EVIDENCE LOG</span>
                            </div>
                        </div>
                        <label class="dispatch-volume" for="dispatchVolume">
                            <span>VOLUME</span>
                            <input class="dispatch-range" id="dispatchVolume" type="range" min="0" max="1" step="0.05" value="1" aria-label="Playback volume" />
                        </label>
                    </div>
                    <audio class="dispatch-audio" id="dispatchAudio" preload="metadata">
                        <source src="Media/crime_scene_dispatch_recording.mp3" type="audio/mpeg" />
                        Your browser does not support audio playback.
                    </audio>
                </div>
            </div>

            <div class="scene-canvas-frame">
                <asp:ImageMap ID="imgCrimeScene" runat="server"
                    ImageUrl="~/Images/CrimeScene_Investigation.jpg"
                    Width="800" Height="437" CssClass="scene-image"
                    HotSpotMode="PostBack"
                    OnClick="imgCrimeScene_Click">

                    <asp:CircleHotSpot Radius="28" X="410" Y="264"
                        PostBackValue="1" AlternateText="EV-01: Coffee Mug Latent Print" />

                    <asp:RectangleHotSpot Left="505" Top="50" Right="692" Bottom="224"
                        PostBackValue="2" AlternateText="EV-02: Staged Exterior Window - Fracture Analysis Required" />

                    <asp:RectangleHotSpot Left="520" Top="332" Right="610" Bottom="393"
                        PostBackValue="3" AlternateText="EV-03: Passive Bloodstain - Impact Angle Analysis" />

                </asp:ImageMap>
            </div>

            <p id="sceneHint" class="scene-hint" role="status" aria-live="polite" aria-hidden="true">
                Hint: Try the cup on the desk, the broken glass at the window, or the bloodstains on the floor.
            </p>

            <div class="scene-dock">
                <div class="chip">
                    <span class="dot" style="display:inline-block;width:8px;height:8px;background:var(--marker);border-radius:50%;margin-right:6px;"></span>
                    <asp:Label ID="lblStatusMessage" runat="server" Text="Scan scene and click suspicious objects to collect evidence." />
                </div>
                <div>
                    <asp:Button ID="btnGoToDossier" Text="Open Evidence Lab &rarr;" PostBackUrl="~/EvidenceLog.aspx" CssClass="btn marker" runat="server" />
                </div>
            </div>

        </div>
    </div>
    <script>
        (function () {
            var image = document.getElementById("<%= imgCrimeScene.ClientID %>");
            var map = image && image.useMap ? document.getElementsByName(image.useMap.substring(1))[0] : null;
            if (!image || !map) return;

            var areas = map.getElementsByTagName("area");
            var baseCoordinates = [];
            for (var i = 0; i < areas.length; i++) {
                baseCoordinates.push(areas[i].coords.split(",").map(Number));
            }

            function resizeHotspots() {
                var scaleX = image.clientWidth / 800;
                var scaleY = image.clientHeight / 437;
                if (!scaleX || !scaleY) return;

                for (var areaIndex = 0; areaIndex < areas.length; areaIndex++) {
                    var isCircle = areas[areaIndex].shape.toLowerCase() === "circle";
                    areas[areaIndex].coords = baseCoordinates[areaIndex].map(function (coordinate, coordinateIndex) {
                        var scale = isCircle && coordinateIndex === 2
                            ? Math.min(scaleX, scaleY)
                            : (coordinateIndex % 2 === 0 ? scaleX : scaleY);
                        return Math.round(coordinate * scale);
                    }).join(",");
                }
            }

            image.addEventListener("load", resizeHotspots);
            window.addEventListener("resize", resizeHotspots);
            if (typeof ResizeObserver === "function") {
                new ResizeObserver(resizeHotspots).observe(image);
            }
            resizeHotspots();

            var hint = document.getElementById("sceneHint");
            var status = document.getElementById("<%= lblStatusMessage.ClientID %>");
            var missCount = parseInt(sessionStorage.getItem("crimeSceneMissCount") || "0", 10);

            function showHint() {
                hint.classList.add("is-visible");
                hint.setAttribute("aria-hidden", "false");
            }

            if (status && /secured and logged|already secured/i.test(status.textContent)) {
                missCount = 0;
                sessionStorage.removeItem("crimeSceneMissCount");
            }

            if (missCount >= 3) showHint();

            image.parentNode.addEventListener("click", function (event) {
                if (event.target !== image) return;
                missCount++;
                sessionStorage.setItem("crimeSceneMissCount", missCount.toString());
                if (missCount >= 3) showHint();
            });
        })();
    </script>
    <script>
        (function () {
            var audio = document.getElementById("dispatchAudio");
            var playButton = document.getElementById("dispatchPlay");
            var playIcon = document.getElementById("dispatchPlayIcon");
            var seek = document.getElementById("dispatchSeek");
            var volume = document.getElementById("dispatchVolume");
            var currentTime = document.getElementById("dispatchCurrentTime");
            var duration = document.getElementById("dispatchDuration");
            var status = document.getElementById("dispatchStatus");

            if (!audio || !playButton || !seek || !volume) return;

            function formatTime(seconds) {
                if (!isFinite(seconds) || seconds < 0) return "--:--";
                var minutes = Math.floor(seconds / 60);
                var remainingSeconds = Math.floor(seconds % 60);
                return (minutes < 10 ? "0" : "") + minutes + ":" + (remainingSeconds < 10 ? "0" : "") + remainingSeconds;
            }

            function updateProgress() {
                var progress = audio.duration ? (audio.currentTime / audio.duration) * 100 : 0;
                seek.value = Math.round(progress * 10);
                seek.style.setProperty("--range-progress", progress + "%");
                currentTime.textContent = formatTime(audio.currentTime);
                duration.textContent = formatTime(audio.duration);
            }

            function updatePlaybackState() {
                var isPlaying = !audio.paused && !audio.ended;
                playIcon.innerHTML = isPlaying ? "&#10074;&#10074;" : "&#9654;";
                playButton.setAttribute("aria-label", isPlaying ? "Pause dispatch recording" : "Play dispatch recording");
                status.textContent = isPlaying ? "PLAYING // LIVE PLAYBACK" : (audio.ended ? "END OF RECORDING // PLAYBACK COMPLETE" : "READY // PLAYBACK STANDING BY");
            }

            playButton.addEventListener("click", function () {
                if (audio.paused) {
                    var playRequest = audio.play();
                    if (playRequest && typeof playRequest.catch === "function") {
                        playRequest.catch(function () {
                            status.textContent = "UNAVAILABLE // CHECK AUDIO SOURCE";
                        });
                    }
                } else {
                    audio.pause();
                }
            });

            seek.addEventListener("input", function () {
                if (!isFinite(audio.duration)) return;
                audio.currentTime = audio.duration * (Number(seek.value) / 1000);
                updateProgress();
            });

            volume.addEventListener("input", function () {
                audio.volume = Number(volume.value);
            });

            audio.addEventListener("loadedmetadata", updateProgress);
            audio.addEventListener("durationchange", updateProgress);
            audio.addEventListener("timeupdate", updateProgress);
            audio.addEventListener("play", updatePlaybackState);
            audio.addEventListener("pause", updatePlaybackState);
            audio.addEventListener("ended", updatePlaybackState);
            audio.addEventListener("error", function () {
                status.textContent = "UNAVAILABLE // CHECK AUDIO SOURCE";
            });
            updateProgress();
        }());
    </script>
</asp:Content>
