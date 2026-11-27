<%@ Page Title="Sign In" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="ProjectLocard.Login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CADET TERMINAL // AUTHENTICATION</div>
            <h1 class="title">Sign In &amp; Authentication</h1>
            <p class="lede" style="margin-top:14px">
                Access is restricted to authorized forensic personnel and enrolled student detectives. Enter badge credentials to retrieve active case files and your evidence log.
            </p>
        </div>
        <div class="head-meta">
            Security Status<br />
            <b class="num" style="font-size:22px;color:var(--marker);">Secured</b>
        </div>
    </div>
    <div class="rule"></div>

    <div class="screen-body">
        <div class="auth-grid">
            <div class="card teal-tab" style="padding:0">
                <div class="card-tab">Existing Trainee</div>
                <div class="auth-card" style="border:none;box-shadow:none">
                    <h3>Sign In</h3>
                    <div class="ac-sub">CaseZero Member Access</div>

                    <div class="demo-strip">
                        <div class="ds-l">
                            <b>Quick Demo Access</b>
                            Pre-configured shortcuts populate credentials and execute verified SHA-256 login.
                        </div>
                    </div>

                    <asp:Label ID="lblSuccess" runat="server" CssClass="alert ok show" Visible="false" />
                    <asp:Label ID="lblError" runat="server" CssClass="alert show" Visible="false" />

                    <div class="field">
                        <label for="<%= txtUsername.ClientID %>">Badge Handle / Username</label>
                        <asp:TextBox ID="txtUsername" runat="server" placeholder="e.g. trainee1" />
                        <asp:RequiredFieldValidator ID="rfvUsername" runat="server" 
                            ControlToValidate="txtUsername" 
                            ErrorMessage="Operative identifier is required." 
                            ValidationGroup="LoginGroup" 
                            Display="Dynamic" 
                            CssClass="val-msg" />
                    </div>

                    <div class="field">
                        <label for="<%= txtPassword.ClientID %>">Passcode</label>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter secure passcode" />
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" 
                            ControlToValidate="txtPassword" 
                            ErrorMessage="Passcode is required." 
                            ValidationGroup="LoginGroup" 
                            Display="Dynamic" 
                            CssClass="val-msg" />
                    </div>

                    <div style="margin-top:16px;">
                        <asp:Button ID="btnLogin" runat="server" Text="Authorize Access &rarr;" CssClass="btn" style="width:100%;justify-content:center" OnClick="btnLogin_Click" ValidationGroup="LoginGroup" />
                    </div>

                    <div class="divider-note">
                        Secured Session // SHA-256
                    </div>
                </div>
            </div>

            <div class="card" style="padding:0">
                <div class="card-tab">Evaluation Sandbox</div>
                <div class="auth-card" style="border:none;box-shadow:none">
                    <h3>Quick Demo Access</h3>
                    <div class="ac-sub">Standard Evaluation Credentials &amp; Role Testing</div>

                    <p style="font-size:13.5px;line-height:1.65;color:var(--ink2);margin-bottom:20px;">
                        For assessment and evaluation purposes, you may use these one-click buttons to populate test credentials and execute verified SHA-256 authentication:
                    </p>

                    <div style="display:flex;flex-direction:column;gap:12px;margin-bottom:24px;">
                        <asp:Button ID="btnDemoTrainee" runat="server" Text="Sign In as Cadet Detective (trainee1)" CssClass="btn marker" OnClick="btnDemoTrainee_Click" CausesValidation="false" />
                        <asp:Button ID="btnDemoAdmin" runat="server" Text="Sign In as Administrator (admin1)" CssClass="btn danger" OnClick="btnDemoAdmin_Click" CausesValidation="false" />
                    </div>

                    <div style="border-top:1px dashed var(--line2);padding-top:18px;">
                        <span class="kicker">New to CaseZero?</span>
                        <div style="margin-top:8px;">
                            <a href="Register.aspx" class="btn ghost sm">Enlist as New Cadet (Register) &rarr;</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
