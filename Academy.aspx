<%@ Page Title="Forensic Science Academy" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Academy.aspx.cs" Inherits="ProjectLocard.Academy" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .q-opt-asp label {
            margin-left: 8px;
            font-size: 14px;
            cursor: pointer;
            color: var(--ink);
        }
        .q-opt-asp td {
            padding: 8px 12px;
            background: #FBF8F1;
            border: 1.5px solid var(--line2);
            border-radius: 2px;
            margin-bottom: 6px;
        }
        .q-opt-asp table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0 8px;
        }
        .academy-orientation {
            display: grid;
            grid-template-columns: minmax(0, 1.3fr) minmax(320px, .8fr);
            align-items: start;
            gap: 34px;
            padding: 38px;
            margin-bottom: 38px;
            color: var(--paper);
            background: var(--ink);
            border: 1px solid var(--line2);
            border-left: 8px solid var(--marker);
            box-shadow: 6px 6px 0 rgba(27,24,19,.14);
        }
        .academy-brief-label {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }
        .academy-orientation .kicker {
            color: var(--marker);
        }
        .academy-steps {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            padding: 14px 18px;
            background: rgba(0,0,0,0.03);
            border: 1px solid rgba(245,241,232,.16);
            font-family: var(--mono);
            font-size: 12px;
            color: rgba(245,241,232,.82);
        }
        .academy-orientation h3 {
            margin: 18px 0 16px;
            font-family: var(--serif);
            font-size: 36px;
            line-height: 1.15;
            color: var(--paper);
        }
        .academy-orientation p,
        .academy-orientation li {
            color: rgba(245,241,232,.82);
            font-size: 15px;
            line-height: 1.75;
        }
        .academy-overview p + p {
            margin-top: 14px;
        }
        .academy-path {
            padding: 22px 24px;
            border: 1px solid rgba(245,241,232,.18);
            border-left: 4px solid var(--marker);
            background: #28241D;
        }
        .academy-path ol {
            margin: 12px 0 0 20px;
            padding: 0;
        }
        .academy-path li + li {
            margin-top: 10px;
        }
        .academy-path li::marker {
            color: var(--marker);
            font-weight: 700;
        }
        .academy-path li strong {
            color: var(--paper);
        }
        .academy-protocol {
            grid-column: 1 / -1;
            margin: 0;
            padding: 15px 18px;
            border-left: 4px solid var(--marker);
            background: rgba(255,255,255,.045);
        }
        .academy-protocol strong {
            color: var(--marker);
        }
        .academy-practice {
            grid-column: 1 / -1;
            padding-top: 24px;
            border-top: 1px solid rgba(245,241,232,.2);
        }
        .academy-practice h4 {
            margin: 8px 0 6px;
            color: var(--paper);
            font-family: var(--serif);
            font-size: 24px;
        }
        .academy-practice-intro {
            margin: 0 0 18px;
        }
        .academy-practice-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 14px;
        }
        .academy-practice-item {
            min-height: 124px;
            padding: 18px;
            border: 1px solid rgba(245,241,232,.16);
            border-top: 3px solid var(--marker);
            background: #28241D;
        }
        .academy-practice-item strong {
            display: block;
            margin-bottom: 8px;
            color: var(--marker);
            font-family: var(--mono);
            font-size: 11px;
            letter-spacing: .1em;
            text-transform: uppercase;
        }
        .academy-practice-item p {
            margin: 0;
            font-size: 14px;
            line-height: 1.6;
        }
        .academy-assessment-intro {
            margin: 42px 0 18px;
            padding: 20px 0 18px;
            border-top: 2px solid var(--ink);
            border-bottom: 1px dashed var(--line2);
        }
        .academy-assessment-intro h3 {
            margin: 6px 0;
            font-family: var(--serif);
            font-size: 22px;
        }
        .academy-assessment-intro p {
            color: var(--ink2);
            font-size: 13px;
            line-height: 1.6;
        }
        @media (max-width: 1024px) {
            .academy-orientation {
                grid-template-columns: 1fr;
                gap: 22px;
                padding: 26px;
            }
            .academy-protocol {
                grid-column: 1;
            }
        }
        @media (max-width: 760px) {
            .academy-orientation {
                padding: 22px;
            }
            .academy-orientation h3 {
                font-size: 27px;
            }
            .academy-steps,
            .academy-practice-grid {
                grid-template-columns: 1fr;
            }
            .academy-path {
                padding: 18px;
            }
        }
        @media (max-width: 480px) {
            .academy-brief-label {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">FORENSIC ACADEMY <span style="color:var(--marker);margin:0 2px;">//</span> FOUNDATIONAL CURRICULUM</div>
            <h1 class="title">Cadet Training Syllabus</h1>
            <p class="lede" style="margin-top:14px">
                Learn how forensic methods help investigators document and interpret physical evidence. Study the four field guides before taking the diagnostic knowledge check to unlock the scene simulation.
            </p>
        </div>
        <div class="head-meta">
            Curriculum Status<br />
            <b class="num" style="font-size:22px;color:var(--teal);">4 Modules</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <section class="academy-orientation" aria-labelledby="academyOrientationTitle">
            <div class="academy-overview">
                <div class="academy-brief-label">
                    <div class="kicker">FORENSIC ACADEMY // CADET INDUCTION &amp; INVESTIGATIVE DOCTRINE</div>
                </div>
                <h3 id="academyOrientationTitle" style="font-family: var(--serif); font-size: 24px; color: var(--paper); margin-bottom: 12px;">Empirical Evidence vs. Testimonial Deception</h3>
                <p style="font-size: 14px; line-height: 1.8; color: rgba(245,241,232,.82); margin-bottom: 14px;">Welcome to the forensic training division. Modern criminalistics operates under <strong>Locard's Exchange Principle</strong>: whenever two objects come into contact, physical traces are inevitably transferred. While witness statements and suspect alibis may be fabricated, physical evidence cannot lie. In active casework, an investigator does not guess; they reconstruct events through verifiable friction ridge taxonomy, fluid impact trigonometry, and material fracture physics.</p>
                <p style="font-size: 14px; line-height: 1.8; color: rgba(245,241,232,.82); margin-bottom: 20px;">In <strong>Case CZ-2026-0417</strong>, you will investigate a forced entry into the University Archive Wing. To qualify for field deployment, you must study the four forensic field manuals below. Once you understand pattern recognition and direction-of-force mechanics, complete the Gateway Knowledge Check (75% pass threshold) to earn your active crime scene clearance.</p>
                <div class="academy-steps">
                    <div><strong style="color: var(--marker);">STEP 1: THEORY</strong><br/>Review Dactyloscopy, Serology, Glass Fracture, and Ballistics manuals below.</div>
                    <div><strong style="color: var(--marker);">STEP 2: GATEWAY EXAM</strong><br/>Achieve 3/4 (75%+) on the diagnostic check to unlock the active scene.</div>
                    <div><strong style="color: var(--marker);">STEP 3: INVESTIGATION</strong><br/>Survey the Archive, log evidence to your dossier, and convict the culprit.</div>
                </div>
            </div>
            <div class="academy-path">
                <div class="kicker">CADET PROGRESSION</div>
                <ol>
                    <li><strong>Study the guides.</strong> Open each field guide and review its methods.</li>
                    <li><strong>Pass the diagnostic.</strong> Sign in and score at least 75% (3 of 4 answers).</li>
                    <li><strong>Enter the scene.</strong> Investigate and record your evidence findings.</li>
                </ol>
            </div>
            <div class="academy-practice" aria-labelledby="academyPracticeTitle">
                <div class="kicker">FIELD STANDARD // FROM ACADEMY TO SCENE</div>
                <h4 id="academyPracticeTitle">The habits behind every finding</h4>
                <p class="academy-practice-intro">The guides teach different evidence types; these habits connect them to the Case//Zero scene investigation.</p>
                <div class="academy-practice-grid">
                    <div class="academy-practice-item">
                        <strong>01 // Observe first</strong>
                        <p>Record an item's location, condition, and surroundings before moving or interpreting it.</p>
                    </div>
                    <div class="academy-practice-item">
                        <strong>02 // Test the explanation</strong>
                        <p>Use patterns and comparisons as leads. Check them against scene context and consider alternatives.</p>
                    </div>
                    <div class="academy-practice-item">
                        <strong>03 // Preserve the record</strong>
                        <p>Track collection and every handoff. Chain of custody helps protect an item's integrity and the credibility of its findings.</p>
                    </div>
                </div>
            </div>
            <p class="academy-protocol"><strong>Case//Zero standard:</strong> In the scene simulation, document what you observe and why it matters &mdash; separate evidence from conclusions.</p>
        </section>

        <asp:Panel ID="pnlGatedAlert" runat="server" Visible="false" CssClass="alert show" style="margin-bottom:28px;">
            <span class="a-ico">!</span>
            <div>
                <b>ACCESS RESTRICTED &mdash; GATEWAY ENFORCED:</b> Cadet must pass the Academy diagnostic quiz (75%+) before accessing active crime scenes.
            </div>
        </asp:Panel>

        <div class="academy-grid">
            <asp:Repeater ID="rptCustomLessons" runat="server">
                <ItemTemplate>
                    <article class="mod-card">
                        <div class="mod-top">
                            <div>
                                <div class="mod-no"><%# "UNIT 0" + Eval("DisplayOrder") + " - " + HttpUtility.HtmlEncode(Eval("UnitCode").ToString()) %></div>
                                <h3 style="margin-top:8px"><%# HttpUtility.HtmlEncode(Eval("Title").ToString()) %></h3>
                            </div>
                            <span class='<%# GetBadgeClass(Eval("UnitCode")) %>'><%# HttpUtility.HtmlEncode(Eval("UnitCode").ToString()) %></span>
                        </div>
                        <div class="mod-body">
                            <p><%# HttpUtility.HtmlEncode(Eval("Summary").ToString()) %></p>
                        </div>
                        <div class="mod-foot" style="display:flex;justify-content:space-between;align-items:center;">
                            <a href='<%# GetLessonUrl(Eval("UnitCode"), Eval("LessonID")) %>' class="btn sm marker" style="text-decoration:none;">Open Field Guide -&gt;</a>
                        </div>
                    </article>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <section class="academy-assessment-intro" aria-labelledby="assessmentHeading">
            <div class="kicker">NEXT STEP // KNOWLEDGE VERIFICATION</div>
            <h3 id="assessmentHeading">Complete the field guides before deployment</h3>
            <p>Review the lessons above, then take the formative knowledge check. A score of 75% or higher is required to unlock the virtual crime scene.</p>
        </section>

        <asp:Panel ID="pnlClearedBanner" runat="server" Visible="false" 
            CssClass="card" Style="padding: 18px 24px; margin: 24px 0; border-left: 5px solid #27AE60; background: #EAFAF1;">
            <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 14px;">
                <div>
                    <strong style="color: #27AE60; font-family: var(--mono); font-size: 13px; letter-spacing: 0.08em; display: block; margin-bottom: 4px;">
                        CLEARANCE GRANTED &bull; GATEWAY VALIDATED
                    </strong>
                    <span style="font-size: 13.5px; color: var(--ink);">
                        You have passed the Gateway Diagnostic Check. Active crime scene investigation is unlocked.
                    </span>
                </div>
                <a href="CrimeScene.aspx" class="btn marker" style="text-decoration: none; padding: 10px 18px;">
                    Deploy to Incident Zero Scene &rarr;
                </a>
            </div>
        </asp:Panel>

        <div class="quiz-wrap" id="quiz">
            <div class="quiz-panel">
                <div class="quiz-head">
                    <div class="qh-l">Gateway Knowledge Check &mdash; Diagnostic</div>
                    <div class="qh-r">Pass Mark: 75% &middot; Required for Scene Access</div>
                </div>
                <div class="quiz-body">
                    <div class="q-item">
                        <span class="q-t">
                            <span class="q-n">Q1</span>
                            Which friction ridge pattern represents ~30% of human prints and contains concentric circular ridges with at least two deltas?
                        </span>
                        <asp:RadioButtonList ID="rblQ1" runat="server" CssClass="q-opt-asp">
                            <asp:ListItem Text="Loop Pattern" Value="Loop" />
                            <asp:ListItem Text="Whorl Pattern" Value="Whorl" />
                            <asp:ListItem Text="Arch Pattern" Value="Arch" />
                        </asp:RadioButtonList>
                    </div>

                    <div class="q-item">
                        <span class="q-t">
                            <span class="q-n">Q2</span>
                            In glass fracture analysis under physical impact, which fracture lines develop first on the side opposite the applied force?
                        </span>
                        <asp:RadioButtonList ID="rblQ2" runat="server" CssClass="q-opt-asp">
                            <asp:ListItem Text="Radial Fractures (outward spokes)" Value="Radial" />
                            <asp:ListItem Text="Concentric Fractures (circular rings)" Value="Concentric" />
                            <asp:ListItem Text="Thermal Expansion Lines" Value="Thermal" />
                        </asp:RadioButtonList>
                    </div>

                    <div class="q-item">
                        <span class="q-t">
                            <span class="q-n">Q3</span>
                            A passive blood droplet impacting a smooth surface at exactly 90 degrees produces which geometric shape?
                        </span>
                        <asp:RadioButtonList ID="rblQ3" runat="server" CssClass="q-opt-asp">
                            <asp:ListItem Text="A perfectly spherical / circular droplet" Value="Circular" />
                            <asp:ListItem Text="An elongated teardrop with a directional tail" Value="Elliptical" />
                            <asp:ListItem Text="A wide linear transfer swipe" Value="Swipe" />
                        </asp:RadioButtonList>
                    </div>

                    <div class="q-item">
                        <span class="q-t">
                            <span class="q-n">Q4</span>
                            What is the primary legal and operational objective of documenting a strict physical Chain of Custody?
                        </span>
                        <asp:RadioButtonList ID="rblQ4" runat="server" CssClass="q-opt-asp">
                            <asp:ListItem Text="Evidence integrity and courtroom admissibility" Value="Admissible" />
                            <asp:ListItem Text="Accelerated evidence transport to headquarters" Value="Speed" />
                            <asp:ListItem Text="Field officer weapon safety" Value="Safety" />
                        </asp:RadioButtonList>
                    </div>

                    <div style="margin-top:20px;display:flex;gap:16px;align-items:center;flex-wrap:wrap;">
                        <asp:Button ID="btnSubmitQuiz" Text="Evaluate Knowledge Check &rarr;" OnClick="btnSubmitQuiz_Click" CssClass="btn marker" runat="server" />
                        <asp:HyperLink ID="lnkGuestQuizLogin" runat="server" NavigateUrl="~/Login.aspx?auth_required=quiz" Text="SIGN IN TO TAKE GATEWAY QUIZ &rarr;" CssClass="btn marker" Visible="false" />
                    </div>

                    <asp:Panel ID="pnlQuizResult" runat="server" Visible="false" style="margin-top:24px;">
                        <div id="divQuizAlert" runat="server" class="alert ok show">
                            <span id="spnQuizIcon" runat="server" class="a-ico">&#10003;</span>
                            <div>
                                <asp:Label ID="lblQuizScore" runat="server" Font-Bold="true" style="font-size:14px;display:block;margin-bottom:4px;" />
                                <asp:Label ID="lblQuizFeedback" runat="server" style="font-size:12.5px;line-height:1.5;" />
                            </div>
                        </div>
                        <div style="margin-top:14px;">
                            <asp:Button ID="btnProceedToScene" Text="Deploy to Virtual Crime Scene &rarr;" PostBackUrl="~/CrimeScene.aspx" CssClass="btn marker" runat="server" Visible="false" />
                        </div>
                    </asp:Panel>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
