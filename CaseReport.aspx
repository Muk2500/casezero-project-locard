<%@ Page Title="Case Verdict" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CaseReport.aspx.cs" Inherits="ProjectLocard.CaseReport" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CASE CZ-2026-0417 // INDICTMENT &amp; VERDICT</div>
            <h1 class="title">Case Verdict &amp; Evaluation</h1>
            <p class="lede" style="margin-top:14px">
                Review your evidence audit, name the primary suspect, and justify your indictment. Your submission is scored automatically against the case solution key.
            </p>
        </div>
        <div class="head-meta">
            Evaluation Gateway<br />
            <b class="num" style="font-size:22px;color:var(--marker);">Graded (80%+ Pass)</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="verdict-grid">
            <div>
                <div class="kicker" style="margin-bottom:14px">Evidence Audit &mdash; Analyzed Clues</div>

                <div style="background:var(--line);height:6px;margin:8px 0 10px;border-radius:2px;overflow:hidden;">
                    <div id="progressFill" runat="server" style="width:0%;height:100%;background:var(--teal);transition:width .4s;"></div>
                </div>
                <div style="font-family:var(--mono);font-size:11px;color:var(--ink3);margin-bottom:18px;">
                    <asp:Label ID="lblProgress" runat="server" Text="Loading evidence audit..." />
                </div>

                <div class="table-scroll">
                <asp:GridView ID="gvAudit" runat="server"
                    AutoGenerateColumns="False"
                    CssClass="audit-table"
                    GridLines="None"
                    EmptyDataText="">
                    <Columns>
                        <asp:BoundField DataField="EvidenceName" HeaderText="EXHIBIT" />
                        <asp:BoundField DataField="DateLogged" HeaderText="LOGGED" />
                        <asp:BoundField DataField="TraineeGuess" HeaderText="YOUR CALL" />
                        <asp:BoundField DataField="CorrectClassification" HeaderText="KEY" Visible="false" />
                        <asp:BoundField DataField="MatchStatus" HeaderText="AUDIT STATUS" Visible="false" />
                    </Columns>
                    <EmptyDataTemplate>
                        <div class="evi-empty">
                            No physical evidence logged yet. Visit the Evidence Lab first.
                        </div>
                    </EmptyDataTemplate>
                </asp:GridView>
                </div>

                <div style="margin-top:24px;border:1.5px dashed var(--line2);padding:18px 20px;background:var(--paper2)">
                    <div class="kicker" style="margin-bottom:8px">Automated Grading Rubric (100 pts)</div>
                    <p style="font-size:12.5px;line-height:1.8;color:var(--ink2)">
                        Suspect Identification &mdash; <b>40 pts</b> &middot; 
                        Primary Corroborating Clue &mdash; <b>20 pts</b> &middot; 
                        Justification Memo (&ge;140 chars) &mdash; <b>25 pts</b> &middot; 
                        Dossier Classification Accuracy &mdash; <b>15 pts</b>.<br />
                        <b>Cumulative threshold &ge; 80% certifies the case as resolved.</b>
                    </p>
                </div>
            </div>

            <div class="indict-card">
                <h3>Indictment Submission <span class="stamp" style="font-size:9px">Official</span></h3>

                <div class="suspect-dossiers verdict-dossiers">
                    <!-- Dr. Marcus Vance -->
                    <div style="padding: 12px; background: white; border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; margin-bottom: 2px;">Dr. Marcus Vance</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 6px 0;" />
                        <p style="font-size: 12px; line-height: 1.5; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b><br />Plain Arch (0 Deltas)<br />
                            <b style="display: block; margin-top: 4px;">Alibi:</b> Faculty lounge at 21:47<br />
                            <b style="display: block; margin-top: 4px;">Physical:</b> Uninjured
                        </p>
                    </div>

                    <!-- Elena Rostova -->
                    <div style="padding: 12px; background: white; border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; margin-bottom: 2px;">Elena Rostova</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 6px 0;" />
                        <p style="font-size: 12px; line-height: 1.5; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b><br />Double Whorl (2 Deltas)<br />
                            <b style="display: block; margin-top: 4px;">Alibi:</b> Off-campus at 18:00 (Keycard verified)<br />
                            <b style="display: block; margin-top: 4px;">Physical:</b> Uninjured
                        </p>
                    </div>

                    <!-- M. Voss -->
                    <div style="padding: 12px; background: white; border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; margin-bottom: 2px;">M. Voss</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 6px 0;" />
                        <p style="font-size: 12px; line-height: 1.5; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b><br />Ulnar Loop (1 Delta)<br />
                            <b style="display: block; margin-top: 4px;">Alibi:</b> On duty shift change; claims outside break-in<br />
                            <b style="display: block; margin-top: 4px;">Physical:</b> Fresh bandage on right forearm
                        </p>
                    </div>
                </div>

                <asp:Panel ID="pnlAlreadySubmitted" runat="server" Visible="false">
                    <div class="alert ok show">
                        <span class="a-ico">&#10003;</span>
                        <div><asp:Label ID="lblAlreadySubmittedMsg" runat="server" Text="Official Indictment on record. Case is closed for this operative." /></div>
                    </div>
                    <div class="score-audit" style="margin: 16px 0; padding: 18px 20px; background: #1B1813; color: #F5F1E8; border-left: 4px solid #F2B705; box-shadow: 4px 4px 0 rgba(27,24,19,0.1);">
                        <asp:Literal ID="litScoreBreakdown" runat="server" />
                    </div>
                    <div style="margin-top:12px;margin-bottom:16px;">
                        <asp:Button ID="btnResetCase" runat="server" Text="RESET &amp; REPLAY CASE SIMULATION" CssClass="btn sm secondary" OnClick="btnResetCase_Click" CausesValidation="false" OnClientClick="return confirm('Reset this case investigation? Your evidence log and verdict submission for Case 1 will be cleared.');" />
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlForm" runat="server">
                    <div class="field">
                        <label for="<%= ddlSuspect.ClientID %>">Primary Accused Suspect</label>
                        <asp:DropDownList ID="ddlSuspect" runat="server">
                            <asp:ListItem Value="" Text="-- Select Suspect --" />
                            <asp:ListItem Value="Dr. Marcus Vance" Text="Dr. Marcus Vance &mdash; Archive Curator" />
                            <asp:ListItem Value="Elena Rostova" Text="Elena Rostova &mdash; Lab Technician" />
                            <asp:ListItem Value="M. Voss" Text="M. Voss &mdash; Night Custodian" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvSuspect" runat="server"
                            ControlToValidate="ddlSuspect"
                            InitialValue=""
                            ErrorMessage="You must designate a primary suspect."
                            CssClass="val-msg"
                            Display="Dynamic" />
                    </div>

                    <div class="field">
                        <label for="<%= ddlPrimaryClue.ClientID %>">Primary Corroborating Clue</label>
                        <asp:DropDownList ID="ddlPrimaryClue" runat="server">
                            <asp:ListItem Value="" Text="-- Select Evidence --" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvClue" runat="server"
                            ControlToValidate="ddlPrimaryClue"
                            InitialValue=""
                            ErrorMessage="You must select a primary corroborating clue."
                            CssClass="val-msg"
                            Display="Dynamic" />
                    </div>

                    <div class="field">
                        <label for="<%= txtJustification.ClientID %>">Case Justification</label>
                        <asp:TextBox ID="txtJustification" runat="server"
                            TextMode="MultiLine"
                            Rows="5"
                            placeholder="State, with specific reference to physical evidence, why this suspect is indicted..." />
                        <div class="hint">Minimum 140 characters required for full justification credit (25 pts)</div>
                        <asp:RequiredFieldValidator ID="rfvJustification" runat="server"
                            ControlToValidate="txtJustification"
                            ErrorMessage="A written justification memo is required."
                            CssClass="val-msg"
                            Display="Dynamic" />
                    </div>

                    <asp:ValidationSummary ID="vsSummary" runat="server"
                        CssClass="alert show"
                        HeaderText="Cannot submit &mdash; please correct:"
                        DisplayMode="BulletList"
                        ShowMessageBox="false" />

                    <div style="margin-top:16px;">
                        <asp:Button ID="btnSubmitVerdict" runat="server"
                            Text="Submit Final Indictment &rarr;"
                            CssClass="btn marker"
                            style="width:100%;justify-content:center"
                            OnClick="btnSubmitVerdict_Click"
                            CausesValidation="true"
                            OnClientClick="return confirm('Submit official verdict for grading?');" />
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlVerdict" runat="server" Visible="false">
                    <div class="eval-panel" style="display:block;margin-top:20px;text-align:center;">
                        <asp:Label ID="lblVerdictStamp" runat="server" />
                        <div style="margin-top:16px;font-family:var(--mono);font-size:12px;color:rgba(245,241,232,.85);line-height:1.7;text-align:left;">
                            <asp:Label ID="lblScoreBreakdown" runat="server" />
                        </div>
                    </div>
                </asp:Panel>
            </div>
        </div>
    </div>
</asp:Content>
