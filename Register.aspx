<%@ Page Title="Enlist Trainee" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="ProjectLocard.Register" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CADET ENLISTMENT // REGISTRATION</div>
            <h1 class="title">Cadet Registration</h1>
            <p class="lede" style="margin-top:14px">
                Create your badge credentials to access the virtual crime scene simulations, evidence dossier workspace, and graded case assessments.
            </p>
        </div>
        <div class="head-meta">
            Access Level<br />
            <b class="num" style="font-size:22px;color:var(--teal);">Public</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="auth-grid">
            <div class="card teal-tab" style="padding:0">
                <div class="card-tab">Institutional Briefing</div>
                <div class="auth-card" style="border:none;box-shadow:none">
                    <h3>Forensic Admissions</h3>
                    <div class="ac-sub">APU Virtual Investigation Division</div>

                    <div class="demo-strip">
                        <div class="ds-l">
                            <b>Investigator's Creed</b>
                            <em>"Locard's Exchange Principle governs all physical analysis. You will record only what can be verified through friction ridge flow, impact geometry, and material trace."</em>
                        </div>
                    </div>

                    <div style="font-size:13.5px;line-height:1.65;color:var(--ink2);margin-bottom:24px;">
                        <p style="margin-bottom:12px;">Enrolled cadets obtain access to the five-stage forensic learning loop:</p>
                        <ul style="margin-left:20px;list-style:square;line-height:1.8;font-family:var(--mono);font-size:11.5px;color:var(--ink);">
                            <li>Theoretical foundational training (Dactyloscopy, Serology, Trace, Ballistics)</li>
                            <li>Diagnostic assessment gateway testing</li>
                            <li>Interactive 800x437 evidence hot-zone crime scene exploration</li>
                            <li>Laboratory dossier recording with chain-of-custody logging</li>
                            <li>Automated rule-based verdict scoring &amp; academic feedback</li>
                        </ul>
                    </div>

                    <div style="border-top:1px dashed var(--line2);padding-top:18px;">
                        <span class="kicker">Already hold an active badge?</span>
                        <div style="margin-top:8px;">
                            <a href="Login.aspx" class="btn ghost sm">Sign In at Access Terminal &rarr;</a>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card" style="padding:0">
                <div class="card-tab">New Enrollment</div>
                <div class="auth-card" style="border:none;box-shadow:none">
                    <h3>Enroll Cadet</h3>
                    <div class="ac-sub">Create your cadet account below.</div>

                    <asp:ValidationSummary ID="valSummary" runat="server"
                        HeaderText="Registration Anomalies Detected:"
                        CssClass="alert show" />

                    <asp:Label ID="lblError" runat="server" CssClass="alert show" Visible="false" />

                    <div class="field">
                        <label for="<%= txtUsername.ClientID %>">Cadet Badge / Username</label>
                        <asp:TextBox ID="txtUsername" runat="server" placeholder="e.g. detective_kane" />
                        <div class="hint">4&ndash;20 characters; letters, digits, underscore, hyphen</div>
                        <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                            ControlToValidate="txtUsername"
                            ErrorMessage="Badge handle is mandatory."
                            CssClass="val-msg" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revUsername" runat="server"
                            ControlToValidate="txtUsername"
                            ValidationExpression="^[a-zA-Z0-9_-]{4,20}$"
                            ErrorMessage="Username must be 4 to 20 characters (letters, digits, underscore, hyphen)."
                            CssClass="val-msg" Display="Dynamic" />
                    </div>

                    <div class="field">
                        <label for="<%= txtEmail.ClientID %>">Police Department / Student Email</label>
                        <asp:TextBox ID="txtEmail" runat="server" placeholder="cadet@locard.apu.edu" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Official contact email is required."
                            CssClass="val-msg" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"
                            ErrorMessage="Provide a valid email address format (e.g. name@dept.edu)."
                            CssClass="val-msg" Display="Dynamic" />
                    </div>

                    <div class="field">
                        <div class="hint">All cadets follow the same core curriculum and have access to every lesson; registration does not assign a specialist track.</div>
                    </div>

                    <div class="form-row">
                        <div class="field">
                            <label for="<%= txtPassword.ClientID %>">Secure Passcode</label>
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Min. 8 characters" />
                            <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                                ControlToValidate="txtPassword"
                                ErrorMessage="Passcode is required."
                                CssClass="val-msg" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revPassword" runat="server"
                                ControlToValidate="txtPassword"
                                ValidationExpression="^.{8,}$"
                                ErrorMessage="Password must be at least 8 characters in length."
                                CssClass="val-msg" Display="Dynamic" />
                        </div>
                        <div class="field">
                            <label for="<%= txtConfirmPassword.ClientID %>">Confirm Passcode</label>
                            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" placeholder="Repeat passcode" />
                            <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server"
                                ControlToValidate="txtConfirmPassword"
                                ErrorMessage="Passcode confirmation is required."
                                CssClass="val-msg" Display="Dynamic" />
                            <asp:CompareValidator ID="cmpPassword" runat="server"
                                ControlToValidate="txtConfirmPassword"
                                ControlToCompare="txtPassword"
                                ErrorMessage="Passcodes do not match."
                                CssClass="val-msg" Display="Dynamic" />
                        </div>
                    </div>

                    <div style="margin-top:14px;">
                        <asp:Button ID="btnRegister" runat="server" Text="Enlist Badge Credentials &rarr;" CssClass="btn marker" style="width:100%;justify-content:center" OnClick="btnRegister_Click" />
                    </div>

                    <div class="divider-note">
                        By enrolling you accept the cadet training guidelines
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
