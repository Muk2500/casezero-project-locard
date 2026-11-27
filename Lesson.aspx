<%@ Page Title="Forensic Field Guide" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Lesson.aspx.cs" Inherits="ProjectLocard.Lesson" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .field-guide {
            display: grid;
            grid-template-columns: minmax(0, 1fr);
            gap: 28px;
        }
        .guide-section {
            background: #FBF8F1;
            border: 1.5px solid var(--ink);
            box-shadow: 5px 5px 0 rgba(27,24,19,.08);
            padding: 34px 38px;
            position: relative;
            min-width: 0;
        }
        .guide-section h3 {
            font-family: var(--serif);
            font-weight: 900;
            font-size: 22px;
            margin-bottom: 12px;
            color: var(--ink);
        }
        .guide-sub {
            font-family: var(--mono);
            font-size: 11px;
            letter-spacing: .16em;
            text-transform: uppercase;
            color: var(--ink3);
            margin-bottom: 20px;
        }
        .guide-body p {
            font-size: 14px;
            line-height: 1.75;
            color: var(--ink2);
            margin-bottom: 16px;
        }
        .diagram-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin: 24px 0;
        }
        .diagram-card {
            background: var(--paper);
            border: 1.5px solid var(--line2);
            padding: 20px;
            border-radius: 2px;
            text-align: center;
        }
        .diagram-card svg {
            width: 100%;
            height: 140px;
            display: block;
            margin-bottom: 12px;
        }
        .diagram-card b {
            font-family: var(--serif);
            font-size: 15px;
            display: block;
            margin-bottom: 4px;
        }
        .diagram-card span {
            font-family: var(--mono);
            font-size: 10px;
            color: var(--ink3);
            letter-spacing: .1em;
            text-transform: uppercase;
        }
        .diagram-card p {
            font-size: 12px;
            color: var(--ink2);
            line-height: 1.5;
            margin-top: 8px;
            text-align: left;
        }
        .lesson-figure {
            margin: 16px 0;
            padding: 12px;
            background: var(--paper);
            border: 1.5px solid var(--line2);
            text-align: center;
        }
        .lesson-figure img {
            display: block;
            width: auto;
            max-width: 100%;
            object-fit: contain;
            margin: 0 auto;
        }
        .fingerprint-figure img {
            max-height: 300px;
        }
        .bloodstain-figure img {
            max-height: 360px;
        }
        .glass-fracture-figure img {
            max-height: 540px;
        }
        .lesson-figure figcaption {
            margin-top: 10px;
            color: var(--ink2);
            font-size: 12px;
            line-height: 1.5;
        }
        @media (max-width: 700px) {
            .fingerprint-figure img {
                max-height: 220px;
            }
            .bloodstain-figure img {
                max-height: 260px;
            }
            .glass-fracture-figure img {
                max-height: 380px;
            }
        }
        .formula-box {
            background: #23201B;
            color: var(--paper);
            border-left: 4px solid var(--marker);
            padding: 24px 28px;
            margin: 22px 0;
            font-family: var(--mono);
        }
        .formula-box .f-title {
            font-size: 11px;
            letter-spacing: .2em;
            color: var(--marker);
            text-transform: uppercase;
            margin-bottom: 8px;
        }
        .formula-box .f-math {
            font-size: 24px;
            font-weight: 700;
            color: #FFFFFF;
            margin-bottom: 10px;
            letter-spacing: .05em;
        }
        .formula-box .f-desc {
            font-size: 12px;
            line-height: 1.6;
            color: rgba(245,241,232,.75);
        }
        .rule-callout {
            border: 2px dashed var(--ox);
            background: #FAF2F0;
            padding: 22px 26px;
            margin: 24px 0;
        }
        .rule-callout > b {
            color: var(--ox);
            font-family: var(--mono);
            font-size: 12px;
            letter-spacing: .16em;
            text-transform: uppercase;
            display: block;
            margin-bottom: 6px;
        }
        .rule-callout.rule-3r {
            border: 0;
            border-left: 4px solid var(--teal);
            background: #EAF2F0;
        }
        .rule-callout .rule-list {
            margin: 12px 0 0 20px;
            font-size: 14px;
            line-height: 1.7;
            color: var(--ink);
        }
        .rule-callout .rule-list li + li {
            margin-top: 6px;
        }
        .rule-callout .rule-list strong {
            color: var(--teal);
        }
        .rule-callout p {
            font-size: 13.5px;
            line-height: 1.65;
            color: var(--ink);
            margin: 0;
        }
        .method-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 18px;
            background: var(--paper);
            border: 1.5px solid var(--ink);
        }
        .method-table th {
            background: var(--ink);
            color: var(--paper);
            font-family: var(--mono);
            font-size: 10px;
            letter-spacing: .14em;
            text-transform: uppercase;
            padding: 10px 14px;
            text-align: left;
        }
        .method-table td {
            padding: 12px 14px;
            border-bottom: 1px dashed var(--line2);
            font-size: 13px;
            color: var(--ink2);
        }
        .method-table tr:last-child td {
            border-bottom: none;
        }
        .instructor-notes {
            background: #F4EFE6;
            border: 1.5px solid var(--ink);
            border-left: 5px solid var(--marker);
            padding: 18px 24px;
            box-shadow: 4px 4px 0 rgba(27,24,19,.08);
            margin-bottom: 24px;
        }
        .instructor-notes .in-badge {
            font-family: var(--mono);
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .14em;
            color: var(--ox);
            text-transform: uppercase;
            display: inline-block;
            margin-bottom: 8px;
        }
        .instructor-notes .in-body {
            font-family: var(--mono);
            font-size: 13px;
            line-height: 1.65;
            color: var(--ink);
        }
        .unit-nav {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: #EDE7DC;
            border: 1.5px solid var(--line2);
            padding: 14px 20px;
            margin-bottom: 28px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .unit-nav-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        @media (max-width: 820px) {
            .diagram-grid {
                grid-template-columns: 1fr;
            }
            .guide-section {
                padding: 24px 20px;
            }
            .guide-section .stamp {
                float: none !important;
                margin: 0 0 14px 0 !important;
                display: inline-block;
            }
            .formula-box {
                padding: 18px 16px;
            }
            .formula-box .f-math {
                font-size: 18px;
                word-break: break-word;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">Forensic Academy <span class="tick">&#10038;</span> Field Guide &amp; Reading Room</div>
            <h1 class="title" id="lblUnitHeading" runat="server">Forensic Field Manual</h1>
            <p class="lede" id="lblUnitLede" runat="server" style="margin-top:14px">
                In-depth scientific reference manuals covering pattern analysis, quantitative trajectory physics, and chemical visualization protocols.
            </p>
        </div>
        <div class="head-meta">
            Curriculum Reference<br />
            <b class="num" style="font-size:22px;color:var(--teal);">Forensic v2.4</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="unit-nav">
            <a href="Academy.aspx" class="btn ghost sm">&larr; Return to Academy Curriculum</a>
            <div class="unit-nav-tabs">
                <asp:HyperLink ID="lnkUnit1Top" runat="server" NavigateUrl="~/Lesson.aspx?unit=dactyloscopy" Text="Unit 1: Dactyloscopy" CssClass="btn sm ghost" />
                <asp:HyperLink ID="lnkUnit2Top" runat="server" NavigateUrl="~/Lesson.aspx?unit=serology" Text="Unit 2: Serology &amp; BPA" CssClass="btn sm ghost" />
                <asp:HyperLink ID="lnkUnit3Top" runat="server" NavigateUrl="~/Lesson.aspx?unit=trace" Text="Unit 3: Trace Evidence" CssClass="btn sm ghost" />
                <asp:HyperLink ID="lnkUnit4Top" runat="server" NavigateUrl="~/Lesson.aspx?unit=ballistics" Text="Unit 4: Ballistics" CssClass="btn sm ghost" />
            </div>
        </div>

        <div class="field-guide">
            <asp:Panel ID="pnlInstructorNotes" runat="server" Visible="false" CssClass="instructor-notes">
                <div class="in-header">
                    <span class="in-badge">ACADEMIC SYLLABUS // INSTRUCTOR NOTES</span>
                </div>
                <div class="in-body">
                    <asp:Literal ID="litInstructorNotes" runat="server" />
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlDactyloscopy" runat="server" Visible="false">
                <div class="guide-section">
                    <span class="stamp" style="float:right;margin-top:-6px;">Henry Classification</span>
                    <h3>Unit 01: Dactyloscopy &amp; Friction Ridge Identification</h3>
                    <div class="guide-sub">Epidermal Morphogenesis - Ridge Minutiae - Chemical Development</div>
                    
                    <div class="guide-body">
                        <p>
                            Friction ridge skin forms on human palmar and plantar surfaces during the 10th to 24th weeks of gestation. Governed by <b>Locard's Exchange Principle</b>, contact between friction skin and a recipient substrate transfers sweat, sebum, and cellular residue, forming a signature latent impression that remains permanent and unique throughout life.
                        </p>

                        <figure class="lesson-figure fingerprint-figure">
                            <img src="Images/Fingerprint-Patterns-1024x576.jpg" alt="Fingerprint pattern comparison showing a loop, whorl, and arch." />
                            <figcaption>Common friction ridge patterns: loop, whorl, and arch. The plain arch has no deltas.</figcaption>
                        </figure>

                        <div class="rule-callout">
                            <b>The Henry Delta &amp; Ridge Count Protocol:</b>
                            <p>
                                When comparing latent friction ridge evidence against known exemplars in AFIS, analysts perform delta counting. A straight imaginary baseline is cast between the center of the core and the triradius delta apex. Every intervening papillary ridge bisected by this vector constitutes the ridge count—providing critical individualizing weight.
                            </p>
                        </div>

                        <h4 style="margin:26px 0 12px;font-family:var(--serif);font-size:18px;">Latent Impression Development Reagents</h4>
                        <div class="table-scroll">
                        <table class="method-table">
                            <thead>
                                <tr>
                                    <th style="width:22%;">Reagent Chemistry</th>
                                    <th style="width:24%;">Target Substrate</th>
                                    <th style="width:26%;">Molecular Reaction</th>
                                    <th>Field Application &amp; Visualization</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><b>Cyanoacrylate</b><br /><span class="mono">(Superglue Fuming)</span></td>
                                    <td>Non-porous (glass, metallic weapons, smooth polymer)</td>
                                    <td>Monomer vapor polymerizes catalyzed by water &amp; amino acid residues.</td>
                                    <td>Yields robust white 3D polycyanoacrylate ridge casts. Visualized with oblique lighting or Rhodamine 6G fluorescent dye.</td>
                                </tr>
                                <tr>
                                    <td><b>Ninhydrin Solution</b><br /><span class="mono">(Triketohydrindene)</span></td>
                                    <td>Porous (cellulose papers, cardboard, archival ledgers)</td>
                                    <td>Reacts with free terminal amino groups in eccrine perspiration.</td>
                                    <td>Produces vivid chromophore <b>Ruhemann's Purple</b> after humid chamber incubation at 20&ndash;25&deg;C.</td>
                                </tr>
                                <tr>
                                    <td><b>Ferromagnetic Powders</b><br /><span class="mono">(Carbon-Based)</span></td>
                                    <td>Semi-porous and finished varnished surfaces</td>
                                    <td>Mechanical adhesion to residual sebaceous lipid secretions.</td>
                                    <td>Applied using a magnetic wand without abrasive bristle contact, preventing destruction of fragile fresh ridge details.</td>
                                </tr>
                            </tbody>
                        </table>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlSerology" runat="server" Visible="false">
                <div class="guide-section">
                    <span class="stamp" style="float:right;margin-top:-6px;">Fluid Mechanics</span>
                    <h3>Unit 02: Forensic Serology &amp; Bloodstain Pattern Analysis (BPA)</h3>
                    <div class="guide-sub">Trajectory Trigonometry - Impact Dynamics - Spatter Classification</div>

                    <div class="guide-body">
                        <p>
                            Bloodstain Pattern Analysis relies on Newtonian physics, fluid dynamics, and surface tension. Blood exists as a non-Newtonian fluid with high viscosity. When expelled under kinetic force, cohesive surface tension holds droplets into true spherical geometry during flight until terminal impact ruptures the droplet membrane.
                        </p>

                        <div class="formula-box">
                            <div class="f-title">Quantitative Impact Physics - Balthazard Trigonometric Theorem</div>
                            <div class="f-math">sin(&theta;) = Width / Length &nbsp;&rArr;&nbsp; &theta; = arcsin( W / L )</div>
                            <div class="f-desc">
                                Where <b>&theta;</b> represents the acute angle of impact relative to the recipient surface plane; <b>W</b> is the droplet's minor transverse axis; and <b>L</b> is the major longitudinal axis (excluding secondary satellite spines and scallops).
                            </div>
                        </div>

                        <figure class="lesson-figure bloodstain-figure">
                            <img src="Images/spatter_angles.png" alt="Bloodstain impact-angle comparison for 90, 45, and 10 degrees, with width-to-length ratios." />
                            <figcaption>Bloodstain impact angle is estimated using sin(&theta;) = width / length; stain shape and direction of travel provide additional context.</figcaption>
                        </figure>

                        <div class="rule-callout">
                            <b>Point of Origin Trigonometric Calculation:</b>
                            <p>
                                By determining the 2D Area of Convergence (intersecting long-axis vectors of multiple spatter droplets) and calculating the impact angle &theta;, analysts compute the 3D Point of Origin:
                                <br />
                                <b>Height (Z-Axis) = Distance to 2D Convergence (D) &times; tan(&theta;)</b>. This confirms whether the victim was standing, seated, or prone at the moment of blunt trauma.
                            </p>
                        </div>

                        <h4 style="margin:26px 0 12px;font-family:var(--serif);font-size:18px;">Spatter Velocity Hierarchy</h4>
                        <div class="table-scroll">
                        <table class="method-table">
                            <thead>
                                <tr>
                                    <th style="width:20%;">Classification</th>
                                    <th style="width:20%;">Velocity Range</th>
                                    <th style="width:22%;">Droplet Diameter</th>
                                    <th>Causal Mechanism &amp; Characteristics</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><b>Low-Velocity Impact</b></td>
                                    <td>Gravitational (&lt; 1.5 m/s)</td>
                                    <td>Large (&gt; 4.0 mm)</td>
                                    <td>Passive blood dripping from wounded person or weapon onto floor. Uniform perimeter; no kinetic atomization.</td>
                                </tr>
                                <tr>
                                    <td><b>Medium-Velocity Impact</b></td>
                                    <td>1.5 to 7.5 m/s</td>
                                    <td>Medium (1.0 &ndash; 4.0 mm)</td>
                                    <td>Blunt force beating, stabbing, or cast-off blood flung from swinging weapon in linear arcs across walls or ceilings.</td>
                                </tr>
                                <tr>
                                    <td><b>High-Velocity Impact</b></td>
                                    <td>&gt; 30 m/s (High-Velocity Aerosol)</td>
                                    <td>Fine Mist (&lt; 1.0 mm)</td>
                                    <td>Gunshot entry/exit wounds, explosive concussion. Exhibits forward spatter (exit path) and back-spatter (entrance wound).</td>
                                </tr>
                            </tbody>
                        </table>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlTrace" runat="server" Visible="false">
                <div class="guide-section">
                    <span class="stamp" style="float:right;margin-top:-6px;">Material Trace</span>
                    <h3>Unit 03: Forensic Trace Evidence &amp; Glass Fracture Mechanics</h3>
                    <div class="guide-sub">Glass Fracture Patterns - 3R Rule - Impact Sequencing</div>

                    <div class="guide-body">
                        <p>
                            Glass is a non-crystalline amorphous silicate solid exhibiting high compressive strength but limited tensile resistance. Under external kinetic force, glass bends elastically until exceeding its rupture threshold. Stress propagation waves leave distinct fracture geometry along structural break margins.
                        </p>

                        <div class="rule-callout rule-3r">
                            <b>The Forensic 3R Principle</b>
                            <p>For a glass pane fractured by impact, use the 3R mnemonic as one clue when assessing force direction:</p>
                            <ul class="rule-list">
                                <li><strong>Radial cracks</strong> radiate outward from the impact area.</li>
                                <li><strong>Right angles</strong> in fracture rib marks are observed on the <strong>reverse side</strong> of the applied force.</li>
                                <li><strong>Reverse side</strong> helps indicate the force direction; confirm an interpretation against the full fracture pattern and scene context.</li>
                            </ul>
                        </div>

                        <figure class="lesson-figure glass-fracture-figure">
                            <img src="Images/FORENSICS%203R.webp" alt="Glass fracture cross-section illustrating the point of impact, radial cracks, and reverse-side fracture ridges." />
                            <figcaption>Glass fracture features, including radial propagation and reverse-side ridges. Interpret the 3R principle with the complete fracture pattern and scene context.</figcaption>
                        </figure>

                        <h4 style="margin:26px 0 12px;font-family:var(--serif);font-size:18px;">Fracture Sequencing &amp; Evidence Documentation</h4>
                        <div class="table-scroll">
                        <table class="method-table">
                            <thead>
                                <tr>
                                    <th style="width:24%;">Forensic Doctrine</th>
                                    <th style="width:36%;">Scientific Mechanism</th>
                                    <th>Investigative Use</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><b>Fracture Termination Law</b></td>
                                    <td>Cracks cannot propagate across an existing void or pre-existing fracture line.</td>
                                    <td>At intersecting fractures, a later crack may terminate at an earlier one. Compare these intersections to assess relative sequence, alongside other scene evidence.</td>
                                </tr>
                                <tr>
                                    <td><b>Conchoidal Stress Marks</b><br /><span class="mono">(Wallner Lines)</span></td>
                                    <td>Curved ridge striations along the broken glass thickness edge revealing tensile wave progression.</td>
                                    <td>Document fracture-surface features and interpret them with the overall pattern and scene context; do not use them alone to determine force direction.</td>
                                </tr>
                                <tr>
                                    <td><b>Scene Documentation</b></td>
                                    <td>Record the pane and its orientation before collection; package and label recovered fragments so their source and handling history remain traceable.</td>
                                    <td>Preserve the context needed for later comparison and maintain a clear chain-of-custody record.</td>
                                </tr>
                            </tbody>
                        </table>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlUnitBallistics" runat="server" Visible="false">
                <div class="guide-section">
                    <span class="stamp" style="float:right;margin-top:-6px;">BALLISTICS</span>
                    <h3>Unit 04: Forensic Ballistics &amp; Striation Matching</h3>
                    <div class="guide-sub">Internal &amp; External Ballistics - Rifling Mechanics - Comparison Microscopy</div>

                    <div class="guide-body">
                        <p>
                            Forensic ballistics examines firearms, ammunition, and projectile trajectories to reconstruct violent shooting incidents. Ballistic science operates across three distinct mechanical regimes: <b>internal ballistics</b> (events within the bore from primer detonation to muzzle exit), <b>external ballistics</b> (aerodynamic projectile flight under gravitational decay and wind drift), and <b>terminal ballistics</b> (deceleration dynamics, kinetic energy transfer, and tissue or substrate perforation).
                        </p>

                        <div class="rule-callout">
                            <b>Class vs. Individual Ballistics Characteristics:</b>
                            <p>
                                A forensic firearm identification begins by differentiating manufacturing design standards from unique microscopic toolmark signatures:
                            </p>
                            <ul class="rule-list" style="margin: 8px 0 0 18px; line-height: 1.7; font-size: 13.5px;">
                                <li><strong>Class Characteristics:</strong> Measurable design dimensions intended by the manufacturer, including nominal caliber (bore diameter), land-and-groove count (e.g. 5, 6, or 8 rifling cuts), direction of twist (right-hand dextrorotatory vs. left-hand levorotatory), and land impression width. These parameters identify firearm make and weapon family.</li>
                                <li><strong>Individual Characteristics:</strong> Microscopic parallel striations (striae) impressed onto the softer projectile jacket as it is driven through the harder steel barrel. These random microscopic irregularities are cut into the barrel during broaching or button-rifling and wear uniquely over time, establishing an individual fingerprint unique to one specific weapon.</li>
                            </ul>
                        </div>

                        <div class="diagram-grid">
                            <div class="diagram-card">
                                <svg viewBox="0 0 100 100" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="50" cy="50" r="40" stroke="#1B1813" stroke-width="3" fill="#FAF7F0" />
                                    <circle cx="50" cy="50" r="28" stroke="#8C827A" stroke-dasharray="4,2" fill="#FFFFFF" />
                                    <path d="M50 10 L50 22 M50 90 L50 78 M10 50 L22 50 M90 50 L78 50" stroke="#004D40" stroke-width="4" stroke-linecap="round" />
                                    <path d="M22 22 L30 30 M78 78 L70 70 M22 78 L30 70 M78 22 L70 30" stroke="#004D40" stroke-width="4" stroke-linecap="round" />
                                    <circle cx="50" cy="50" r="8" fill="#D4AF37" />
                                </svg>
                                <b>01 // Barrel Rifling</b>
                                <span class="mono" style="font-size:11px;color:var(--ink3);display:block;margin-top:4px;">Helical Lands &amp; Grooves</span>
                                <p style="font-size:12px;color:var(--ink2);margin-top:6px;line-height:1.4;">Spiral machining imparts gyroscopic angular momentum to stabilize flight trajectory.</p>
                            </div>

                            <div class="diagram-card">
                                <svg viewBox="0 0 100 100" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="25" y="15" width="50" height="70" rx="6" stroke="#1B1813" stroke-width="3" fill="#FAF7F0" />
                                    <line x1="30" y1="30" x2="70" y2="30" stroke="#004D40" stroke-width="2" />
                                    <line x1="32" y1="38" x2="68" y2="38" stroke="#8C827A" stroke-width="1.5" />
                                    <line x1="28" y1="46" x2="72" y2="46" stroke="#D4AF37" stroke-width="2.5" />
                                    <line x1="33" y1="54" x2="67" y2="54" stroke="#004D40" stroke-width="1" />
                                    <line x1="30" y1="62" x2="70" y2="62" stroke="#8C827A" stroke-width="2" />
                                    <line x1="29" y1="70" x2="71" y2="70" stroke="#004D40" stroke-width="1.5" />
                                </svg>
                                <b>02 // Striation Striae</b>
                                <span class="mono" style="font-size:11px;color:var(--ink3);display:block;margin-top:4px;">Microscopic Toolmarks</span>
                                <p style="font-size:12px;color:var(--ink2);margin-top:6px;line-height:1.4;">Frictional pressure engraves random parallel toolmark contours into the jacket metal.</p>
                            </div>

                            <div class="diagram-card">
                                <svg viewBox="0 0 100 100" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="50" cy="50" r="42" stroke="#1B1813" stroke-width="3" fill="#FAF7F0" />
                                    <line x1="50" y1="8" x2="50" y2="92" stroke="#B71C1C" stroke-width="2.5" stroke-dasharray="2,2" />
                                    <line x1="20" y1="40" x2="50" y2="40" stroke="#004D40" stroke-width="2" />
                                    <line x1="16" y1="50" x2="50" y2="50" stroke="#D4AF37" stroke-width="2.5" />
                                    <line x1="22" y1="60" x2="50" y2="60" stroke="#004D40" stroke-width="1.5" />
                                    <line x1="50" y1="40" x2="80" y2="40" stroke="#004D40" stroke-width="2" />
                                    <line x1="50" y1="50" x2="84" y2="50" stroke="#D4AF37" stroke-width="2.5" />
                                    <line x1="50" y1="60" x2="78" y2="60" stroke="#004D40" stroke-width="1.5" />
                                </svg>
                                <b>03 // Comparison Scope</b>
                                <span class="mono" style="font-size:11px;color:var(--ink3);display:block;margin-top:4px;">Optical Bridge Split-Field</span>
                                <p style="font-size:12px;color:var(--ink2);margin-top:6px;line-height:1.4;">Side-by-side hairline alignment verifies Consecutive Matching Striae (CMS) criteria.</p>
                            </div>
                        </div>

                        <h4 style="margin:26px 0 12px;font-family:var(--serif);font-size:18px;">Forensic Ballistics Examination &amp; Toolmark Protocol</h4>
                        <div class="table-scroll">
                        <table class="method-table">
                            <thead>
                                <tr>
                                    <th style="width:24%;">Ballistic Feature</th>
                                    <th style="width:18%;">Characteristic Class</th>
                                    <th style="width:30%;">Forensic Mechanism</th>
                                    <th>Analytical Instrumentation</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><b>Striation Striae</b><br /><span class="mono">(Engraved Lands)</span></td>
                                    <td><span class="pill-role student" style="font-size:10px;">Individual</span></td>
                                    <td>Microscopic steel imperfections in barrel grooves transfer parallel scrape marks to the copper or lead projectile jacket.</td>
                                    <td>Dual-stage Comparison Microscope (40x - 100x magnification) &amp; IBIS digital scanning.</td>
                                </tr>
                                <tr>
                                    <td><b>Firing Pin Impression</b><br /><span class="mono">(Primer Indentation)</span></td>
                                    <td><span class="pill-role student" style="font-size:10px;">Individual</span></td>
                                    <td>Mechanical impact of the firing pin pinches cartridge percussion primer, imparting unique microscopic crater contours.</td>
                                    <td>Optical Profilometer, stereo-microscopy, and breech-face comparison bridge.</td>
                                </tr>
                                <tr>
                                    <td><b>Caliber &amp; Twist Rate</b><br /><span class="mono">(Bore Taxonomy)</span></td>
                                    <td><span class="pill-role admin" style="font-size:10px;">Class</span></td>
                                    <td>Bore diameter (e.g. 9mm Parabellum, .45 ACP) and rifling direction identify the make and model family of the firearm.</td>
                                    <td>Precision Digital Micrometer, air-gauge bore measurement, and FBI GRC database.</td>
                                </tr>
                                <tr>
                                    <td><b>Gunshot Residue (GSR)</b><br /><span class="mono">(Primer Chemistry)</span></td>
                                    <td><span class="badge-cat trace" style="font-size:10px;">Trace</span></td>
                                    <td>Vaporized lead, barium, and antimony condense into spherical particles on the shooter's hands and clothing fibers.</td>
                                    <td>Scanning Electron Microscopy with Energy Dispersive X-ray Spectroscopy (SEM-EDX).</td>
                                </tr>
                            </tbody>
                        </table>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlCustomLesson" runat="server" Visible="false">
                <div class="guide-section">
                    <span class="stamp" id="lblCustomUnitStamp" runat="server" style="float:right;margin-top:-6px;">ELECTIVE UNIT</span>
                    <h3 id="lblCustomTitle" runat="server">Lesson Title</h3>
                    <div class="guide-sub" id="lblCustomSub" runat="server">CURRICULUM SPECIFICATION - SUPPLEMENTARY DOCTRINE</div>
                    
                    <div class="guide-body">
                        <p id="lblCustomSummary" runat="server" style="font-size:15px;line-height:1.8;color:var(--ink);font-weight:500;margin-bottom:20px;border-left:3px solid var(--marker);padding-left:14px;">
                        </p>

                        <asp:Panel ID="pnlFigure" runat="server" Visible="false">
                            <figure class="lesson-figure">
                                <asp:Image ID="imgCustomLesson" runat="server" AlternateText="Lesson Schematic / Figure" />
                                <figcaption id="lblCustomFigCaption" runat="server">Instructional Schematic - CaseZero Virtual Academy</figcaption>
                            </figure>
                        </asp:Panel>

                        <div style="font-size:14px;line-height:1.85;color:var(--ink2);margin-top:20px;white-space:pre-wrap;font-family:inherit;">
                            <asp:Literal ID="litCustomContent" runat="server" />
                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>

        <div style="display:flex;justify-content:center;align-items:center;margin-top:34px;margin-bottom:0;flex-wrap:wrap;gap:10px;">
            <asp:HyperLink ID="lnkPrevLesson" runat="server" CssClass="btn sm" Text="&lt;- PREVIOUS UNIT" Visible="false" style="margin-right: 8px;" />
            <a href="Academy.aspx" class="btn sm ghost" style="text-decoration:none;">RETURN TO ACADEMY CURRICULUM</a>
            <asp:HyperLink ID="lnkNextLesson" runat="server" CssClass="btn sm marker" Text="NEXT UNIT -&gt;" Visible="false" style="margin-left: 8px;" />
        </div>
    </div>
</asp:Content>
