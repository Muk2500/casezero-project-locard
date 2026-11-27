<%@ Page Title="Evidence Lab" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="EvidenceLog.aspx.cs" Inherits="ProjectLocard.EvidenceLog" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CASE CZ-2026-0417 // EVIDENCE LABORATORY</div>
            <h1 class="title">Evidence Lab</h1>
            <p class="lede" style="margin-top:14px">
                Process and document every collected clue from the crime scene. Categorize each item, record forensic hypotheses, and verify findings before filing the final indictment.
            </p>
        </div>
        <div class="head-meta">
            Case Ref<br />
            <b class="num" style="font-size:22px;color:var(--teal);">CZ-2026-0417</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="lab-toolbar">
            <div class="lt-l">
                <span class="chip">Investigator: <b style="color:var(--ink)"><asp:Label ID="lblDetectiveBadge" runat="server" Text="Badge #..." /></b></span>
                <span class="chip"><b><asp:Label ID="lblCluesSummary" runat="server" Text="Exhibits Logged: 0 of 3 (0 Classified)" /></b></span>
                <span class="chip">Simulated Chain of Custody</span>
            </div>
            <div>
                <asp:Button ID="btnReturnToScene" Text="&larr; Return to Scene" PostBackUrl="~/CrimeScene.aspx" CssClass="btn ghost sm" runat="server" />
            </div>
        </div>


        <asp:Label ID="lblActionMessage" runat="server" Visible="false" />

        <asp:Panel ID="pnlGateClassifyAlert" runat="server" Visible="false" CssClass="alert show" style="margin-bottom:20px;">
            <span class="a-ico">!</span>
            <div>
                <b>VERDICT EVALUATION LOCKED:</b> You must classify all collected physical evidence items in your laboratory dossier before proceeding to the final indictment.
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlPartialCluesAlert" runat="server" Visible="false" CssClass="alert show" style="margin-bottom:20px;background:#FFF9E6;border-color:var(--marker);">
            <span class="a-ico" style="color:var(--ink);font-weight:700;">&#9888;</span>
            <div>
                <b><asp:Literal ID="litPartialCluesMsg" runat="server" /></b>
                <div style="margin-top:6px;">
                    <a href="CrimeScene.aspx" class="btn sm marker" style="display:inline-flex;">&larr; Return to Crime Scene</a>
                </div>
            </div>
        </asp:Panel>

        <div class="card" style="padding: 16px 20px; margin-bottom: 20px; border-left: 4px solid var(--marker); background: #FAF7F0;">
            <h4 style="font-family: var(--serif); font-size: 16px; margin: 0 0 6px 0; color: var(--ink);">LABORATORY ANALYSIS PROTOCOL</h4>
            <p style="font-size: 13px; line-height: 1.6; margin: 0; color: var(--ink2);">
                Each exhibit displays the forensic examination findings. Review the lab notes and forensic image, and select the correct classification from the dropdown. All classifications are submitted to the evidence database for matching against suspect elimination records.
            </p>
        </div>

        <div class="table-scroll">
        <asp:GridView ID="gvEvidenceLog" runat="server"
            DataKeyNames="LogID"
            AutoGenerateColumns="False"
            CssClass="evi-table"
            GridLines="None"
            OnRowEditing="gvEvidenceLog_RowEditing"
            OnRowCancelingEdit="gvEvidenceLog_RowCancelingEdit"
            OnRowUpdating="gvEvidenceLog_RowUpdating"
            OnRowDeleting="gvEvidenceLog_RowDeleting"
            OnRowDataBound="gvEvidenceLog_RowDataBound">

            <EmptyDataTemplate>
                <div class="evi-empty">
                    <p style="font-size:14px;font-weight:600;margin-bottom:8px;color:var(--ink)">DOSSIER EMPTY &mdash; NO PHYSICAL EVIDENCE LOGGED</p>
                    <p style="margin-bottom:18px;">You have not collected any clues from the active crime scene yet.</p>
                    <asp:Button ID="btnReturnToSceneEmpty" Text="&larr; Deploy to Crime Scene" PostBackUrl="~/CrimeScene.aspx" CssClass="btn marker sm" runat="server" />
                </div>
            </EmptyDataTemplate>

            <Columns>
                <asp:BoundField DataField="EvidenceName" HeaderText="Clue Discovered" ReadOnly="True">
                    <HeaderStyle Width="18%" />
                    <ItemStyle Font-Bold="True" />
                </asp:BoundField>

                <asp:BoundField DataField="DateLogged" HeaderText="Time Logged" ReadOnly="True" DataFormatString="{0:dd MMM yyyy &middot; HH:mm}">
                    <HeaderStyle Width="14%" />
                    <ItemStyle CssClass="ts" />
                </asp:BoundField>

                <asp:TemplateField HeaderText="Laboratory Findings">
                    <HeaderStyle Width="34%" />
                    <ItemTemplate>
                        <div style="font-size: 12px; line-height: 1.6; color: var(--ink2); background: #F9F6F0; padding: 10px 12px; border-radius: 2px; border-left: 3px solid var(--marker);">
                            <asp:Literal ID="litLabFindings" runat="server" 
                                Text='<%# GetLabFindings(Eval("EvidenceID").ToString()) %>' />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Classification Category">
                    <HeaderStyle Width="18%" />
                    <ItemTemplate>
                        <asp:Label ID="lblTraineeGuess" runat="server"
                            Text='<%# string.IsNullOrEmpty(Eval("TraineeGuess") as string) ? "Unclassified" : Eval("TraineeGuess") %>'
                            CssClass='<%# string.IsNullOrEmpty(Eval("TraineeGuess") as string) ? "badge-cat trace" : "badge-cat latent" %>' />
                    </ItemTemplate>
                    <EditItemTemplate>
                        <asp:DropDownList ID="ddlClassification" runat="server">
                            <asp:ListItem Text="-- Select Category --" Value="" />
                            <asp:ListItem Text="Loop Pattern" Value="Loop Pattern" />
                            <asp:ListItem Text="Whorl Pattern" Value="Whorl Pattern" />
                            <asp:ListItem Text="Arch Pattern" Value="Arch Pattern" />
                            <asp:ListItem Text="Passive Floor Drip" Value="Passive Floor Drip" />
                            <asp:ListItem Text="Forced Glass Fracture" Value="Forced Glass Fracture" />
                        </asp:DropDownList>
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Actions">
                    <HeaderStyle Width="16%" />
                    <ItemStyle HorizontalAlign="Center" />
                    <ItemTemplate>
                        <div class="row-btns" style="justify-content:center;">
                            <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit" Text="Analyze" CssClass="btn sm" CausesValidation="false" />
                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" Text="Dismiss" CssClass="btn sm danger" CausesValidation="false"
                                OnClientClick="return confirm('Dismiss this evidence record from your active laboratory dossier?');" />
                        </div>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <div class="row-btns" style="justify-content:center;">
                            <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" Text="Save" CssClass="btn sm marker" />
                            <asp:LinkButton ID="btnCancel" runat="server" CommandName="Cancel" Text="Cancel" CssClass="btn sm ghost" CausesValidation="false" />
                        </div>
                    </EditItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
        </div>

        <asp:Panel ID="pnlSuspectDossier" runat="server" Visible="false" Style="margin-top: 36px;">
            <div class="card" style="padding: 24px 28px; background: #FAF7F0; border: 1.5px solid var(--ink); box-shadow: 6px 6px 0 rgba(27,24,19,.1);">
                <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom: 16px; border-bottom: 1.5px dashed var(--line2); padding-bottom: 12px; flex-wrap: wrap; gap: 10px;">
                    <div>
                        <div class="kicker" style="color:var(--ox)">SUSPECT ELIMINATION DOSSIER // RECONSTRUCTION</div>
                        <h3 style="font-family:var(--serif); font-size: 22px; font-weight: 900; margin-top: 4px; color: var(--ink);">
                            Cross-Reference Laboratory Findings Against Suspect Records
                        </h3>
                    </div>
                    <span class="stamp teal" style="font-size: 9px;">3 Exhibits Analyzed</span>
                </div>

                <p style="font-size: 13.5px; line-height: 1.65; color: var(--ink2); margin-bottom: 20px;">
                    All recovered crime scene exhibits have been scientifically classified. Compare your friction ridge taxonomy, 3R fracture directionality, and blood droplet geometry against the three suspect elimination dossiers below before submitting the official indictment.
                </p>

                <div class="suspect-dossiers">
                    <!-- Dr. Marcus Vance -->
                    <div style="padding: 14px; background: white; border: 1px solid var(--line2); border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; font-family: var(--serif); font-size: 15px; margin-bottom: 2px;">Dr. Marcus Vance</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 8px 0;" />
                        <p style="font-size: 12px; line-height: 1.6; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b> Plain Arch (0 Deltas)<br />
                            <b>Timeline Alibi:</b> Faculty lounge at 21:47<br />
                            <b>Physical:</b> Uninjured
                        </p>
                    </div>

                    <!-- Elena Rostova -->
                    <div style="padding: 14px; background: white; border: 1px solid var(--line2); border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; font-family: var(--serif); font-size: 15px; margin-bottom: 2px;">Elena Rostova</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 8px 0;" />
                        <p style="font-size: 12px; line-height: 1.6; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b> Double Whorl (2 Deltas)<br />
                            <b>Timeline Alibi:</b> Off-campus at 18:00 (Keycard verified)<br />
                            <b>Physical:</b> Uninjured
                        </p>
                    </div>

                    <!-- M. Voss -->
                    <div style="padding: 14px; background: white; border: 1px solid var(--line2); border-left: 4px solid var(--marker); border-radius: 2px;">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="#8C827A" style="display:block; margin: 0 auto 8px auto;"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                        <b style="display: block; font-family: var(--serif); font-size: 15px; margin-bottom: 2px;">M. Voss</b>
                        <hr style="border: none; border-top: 1px solid var(--line); margin: 8px 0;" />
                        <p style="font-size: 12px; line-height: 1.6; margin: 0; color: var(--ink);">
                            <b>Elimination Print:</b> Ulnar Loop (1 Delta)<br />
                            <b>Timeline Alibi:</b> On duty shift change; claims outside break-in<br />
                            <b>Physical:</b> Fresh bandage on right forearm
                        </p>
                    </div>
                </div>

                <div style="display:flex; justify-content:space-between; align-items:center; border-top: 1.5px dashed var(--line2); padding-top: 16px; flex-wrap: wrap; gap: 10px;">
                    <span style="font-family:var(--mono); font-size: 11px; color: var(--ink3);">
                        Deductive findings ready. Proceed to file formal charges.
                    </span>
                    <asp:Button ID="btnProceedFromDossier" Text="Proceed to Official Indictment &rarr;" PostBackUrl="~/CaseReport.aspx" CssClass="btn marker" runat="server" />
                </div>
            </div>
        </asp:Panel>

        <div class="lab-foot" style="justify-content: center; text-align: center;">
            <div class="kicker">
                All physical traces must be classified before filing your final verdict via the suspect elimination dossier above.
            </div>
        </div>
    </div>
</asp:Content>
