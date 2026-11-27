<%@ Page Title="Admin Console - Users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AdminUsers.aspx.cs" Inherits="ProjectLocard.AdminUsers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CHIEF EXAMINER // ADMINISTRATIVE DESK</div>
            <h1 class="title">Cadet Roster &amp; Assessment Audit</h1>
            <p class="lede" style="margin-top:14px">
                Review registered student credentials, active system roles, Gateway Quiz certifications, and graded forensic indictment submissions.
            </p>
        </div>
        <div class="head-meta">
            Session<br />
            <span class="stamp" style="font-size:10px;">Elevated / Admin</span>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="btn-row" style="margin-bottom:28px;">
            <a href="AdminLessons.aspx" class="btn ghost sm">&larr; Curriculum Lessons</a>
            <a href="AdminUsers.aspx" class="btn marker sm" style="pointer-events:none;">&bull; Cadet Roster &amp; Scores</a>
        </div>

        <asp:Label ID="lblAlert" runat="server" CssClass="alert" Visible="false" style="margin-bottom:24px;display:block;" />

        <div class="audit-summary" style="margin-top:0;margin-bottom:34px;">
            <div class="as-box">
                <b id="lblTotalCadets" runat="server">0</b>
                <span>Enrolled Trainees</span>
            </div>
            <div class="as-box">
                <b id="lblTotalAdmins" runat="server">0</b>
                <span>Administrators</span>
            </div>
            <div class="as-box">
                <b id="lblTotalSubmissions" runat="server">0</b>
                <span>Case Submissions</span>
            </div>
            <div class="as-box">
                <b id="lblAvgScore" runat="server">0%</b>
                <span>Average Case Grade</span>
            </div>
        </div>

        <div class="admin-grid">
            <div>
                <div class="case-form">
                    <h3 id="formHeading" runat="server"><asp:Label ID="lblFormTitle" runat="server" Text="Enlist Personnel" /></h3>
                    <div class="cf-sub" id="formSub" runat="server">PERSONNEL DOSSIER &amp; CREDENTIAL MANAGEMENT</div>
                    
                    <asp:HiddenField ID="hfEditUserID" runat="server" Value="" />

                    <div class="field">
                        <label for="<%= txtUsername.ClientID %>">Username / Badge Handle</label>
                        <asp:TextBox ID="txtUsername" runat="server" placeholder="e.g. trainee2, examiner_smith" />
                        <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername"
                            ErrorMessage="Username identifier is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="UserGroup" />
                    </div>

                    <div class="field">
                        <label for="<%= txtEmail.ClientID %>">Institutional Email</label>
                        <asp:TextBox ID="txtEmail" runat="server" placeholder="e.g. trainee@locard.apu.edu" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                            ErrorMessage="Institutional email is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="UserGroup" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                            ErrorMessage="Enter a valid email address (e.g. trainee@locard.apu.edu)." CssClass="val-msg" Display="Dynamic"
                            ValidationGroup="UserGroup" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" />
                    </div>

                    <div class="field">
                        <label for="<%= txtPassword.ClientID %>">Password <span id="lblPassHint" runat="server" style="font-weight:normal;color:var(--ink3);">(Required for new accounts)</span></label>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter secure password" />
                        <asp:Label ID="lblPasswordHelp" runat="server" Text="Enter a secure temporary passcode for this operative." CssClass="field-help hint" style="display:block;margin-top:6px;" />
                    </div>

                    <div class="field">
                        <label for="<%= ddlRole.ClientID %>">Assigned System Role</label>
                        <asp:DropDownList ID="ddlRole" runat="server">
                            <asp:ListItem Text="Trainee (Forensic Cadet)" Value="Trainee" Selected="True" />
                            <asp:ListItem Text="Admin (Chief Examiner)" Value="Admin" />
                        </asp:DropDownList>
                    </div>

                    <div class="btn-row" style="margin-top:20px;">
                        <asp:Button ID="btnSaveUser" runat="server" Text="ENLIST PERSONNEL -&gt;" CssClass="btn marker" 
                            style="flex:1;justify-content:center" ValidationGroup="UserGroup" OnClick="btnSaveUser_Click" />
                        <asp:Button ID="btnClearUser" runat="server" Text="Clear" CssClass="btn ghost" 
                            CausesValidation="false" OnClick="btnClearUser_Click" />
                        <asp:Button ID="btnCancelUser" runat="server" Text="CANCEL" CssClass="btn sm secondary" 
                            OnClick="btnCancelUser_Click" Visible="false" CausesValidation="false" />
                    </div>
                </div>
            </div>

            <div class="admin-users" style="margin-top:0;">
                <h4>Registered Personnel Roster &amp; Academic Scores</h4>

                <div class="table-scroll">
                <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="false"
                    CssClass="admin-table" GridLines="None"
                    OnRowCommand="gvUsers_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="UserID" HeaderText="UID" ItemStyle-CssClass="mono" ItemStyle-Width="50px" />
                        <asp:TemplateField HeaderText="Cadet Identifier &amp; Contact">
                            <ItemTemplate>
                                <b><%# Eval("Username") %></b><br />
                                <span class="mono" style="font-size:11px;color:var(--ink3);"><%# Eval("Email") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="System Role" ItemStyle-Width="110px">
                            <ItemTemplate>
                                <span class='pill-role <%# Eval("Role").ToString().ToLower() %>'>
                                    <%# Eval("Role") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="TotalScore" HeaderText="Academy Points" ItemStyle-CssClass="mono" ItemStyle-Width="110px" />
                        <asp:BoundField DataField="SubmissionCount" HeaderText="Case Attempts" ItemStyle-CssClass="mono" ItemStyle-Width="100px" />
                        <asp:TemplateField HeaderText="Best Score" ItemStyle-Width="90px">
                            <ItemTemplate>
                                <span class='score-cell <%# GetScoreClass(Eval("BestScore")) %>'>
                                    <%# Eval("BestScore") != DBNull.Value ? Eval("BestScore") + "%" : "&mdash;" %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Account Status" ItemStyle-Width="100px">
                            <ItemTemplate>
                                <span class="status-dot on"></span>Active
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Admin Actions" ItemStyle-Width="220px">
                            <ItemTemplate>
                                <div style="display: flex; gap: 6px; align-items: center; justify-content: flex-start; flex-wrap: wrap;">
                                    <asp:LinkButton ID="btnEdit" runat="server" 
                                        Text="Edit" 
                                        CommandName="EditUser" 
                                        CommandArgument='<%# Eval("UserID") %>' 
                                        CssClass="btn sm"
                                        CausesValidation="false" />
                                    <asp:LinkButton ID="btnRoleToggle" runat="server" 
                                        Text='<%# Eval("Role").ToString() == "Admin" ? "Demote" : "Promote" %>'
                                        CommandName="ToggleRole"
                                        CommandArgument='<%# Eval("UserID") %>'
                                        CssClass="btn sm ghost"
                                        CausesValidation="false"
                                        Visible='<%# Convert.ToInt32(Eval("UserID")) != Convert.ToInt32(Session["UserID"]) %>'
                                        OnClientClick="return confirm('Change this account role?');" />
                                    <asp:LinkButton ID="btnDelete" runat="server" 
                                        Text="Delete" 
                                        CommandName="DeleteUser" 
                                        CommandArgument='<%# Eval("UserID") %>' 
                                        CssClass="btn danger sm"
                                        CausesValidation="false"
                                        Visible='<%# Convert.ToInt32(Eval("UserID")) != Convert.ToInt32(Session["UserID"]) %>'
                                        OnClientClick="return confirm('Permanently delete this user account and all associated submissions/logs? This action cannot be undone.');" />
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div class="evi-empty">NO USER RECORDS REGISTERED IN DATABASE.</div>
                    </EmptyDataTemplate>
                </asp:GridView>
                </div>

                <p class="kicker" style="margin-top:16px;">
                    Score sync: live &bull; Real-time grader audit active &bull; Role changes and credential audits recorded
                </p>
            </div>
        </div>

        <div class="admin-cases" style="margin-top:40px;">
            <h4>Recent Graded Indictment Submissions (Audit Log)</h4>

            <div class="table-scroll">
            <asp:GridView ID="gvSubmissions" runat="server" AutoGenerateColumns="false"
                CssClass="admin-table" GridLines="None">
                <Columns>
                    <asp:BoundField DataField="SubmissionID" HeaderText="Sub ID" ItemStyle-CssClass="mono" ItemStyle-Width="70px" />
                    <asp:BoundField DataField="Username" HeaderText="Cadet" ItemStyle-CssClass="mono" ItemStyle-Width="140px" />
                    <asp:BoundField DataField="CaseTitle" HeaderText="Simulation Case" />
                    <asp:BoundField DataField="AccusedSuspect" HeaderText="Accused Suspect" ItemStyle-Width="220px" />
                    <asp:TemplateField HeaderText="Score" ItemStyle-Width="90px">
                        <ItemTemplate>
                            <span class='score-cell <%# GetScoreClass(Eval("Score")) %>'>
                                <%# Eval("Score") %>%
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Result" ItemStyle-Width="140px">
                        <ItemTemplate>
                            <span class='badge-cat <%# Convert.ToInt32(Eval("Score")) >= 80 ? "latent" : "serology" %>'>
                                <%# Eval("FinalVerdict") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="DateFormatted" HeaderText="Date &amp; Time" ItemStyle-CssClass="mono" ItemStyle-Width="160px" />
                </Columns>
                <EmptyDataTemplate>
                    <div class="evi-empty">NO GRADED CASE SUBMISSIONS SUBMITTED YET.</div>
                </EmptyDataTemplate>
            </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
