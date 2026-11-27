<%@ Page Title="Admin Console - Curriculum Lessons" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AdminLessons.aspx.cs" Inherits="ProjectLocard.AdminLessons" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="screen-head">
        <div>
            <div class="kicker crumb">CHIEF EXAMINER // ADMINISTRATIVE DESK</div>
            <h1 class="title">Administrator Console</h1>
            <p class="lede" style="margin-top:14px">
                Curriculum management for the CaseZero forensic academy: author supplementary lesson modules, curate instructional literature, and sequence the active syllabus.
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
            <a href="AdminLessons.aspx" class="btn marker sm" style="pointer-events:none;">&bull; Curriculum Lessons</a>
            <a href="AdminUsers.aspx" class="btn ghost sm">Cadet Roster &amp; Scores -&gt;</a>
        </div>

        <asp:Label ID="lblAlert" runat="server" CssClass="alert" Visible="false" style="margin-bottom:24px;display:block;" />

        <div class="admin-grid">
            <div>
                <div class="case-form">
                    <h3 id="formHeading" runat="server"><asp:Label ID="lblFormTitle" runat="server" Text="Author Curriculum Lesson" /></h3>
                    <div class="cf-sub" id="formSub" runat="server">LESSON AUTHORING - ACADEMY MASTER SYLLABUS</div>
                    
                    <asp:HiddenField ID="hfLessonID" runat="server" Value="" />

                    <div class="field">
                        <label for="<%= txtUnitCode.ClientID %>">Unit Code / Discipline Identifier</label>
                        <asp:TextBox ID="txtUnitCode" runat="server" placeholder="e.g. BALLISTICS, TOXICOLOGY, ENTOMOLOGY" />
                        <asp:RequiredFieldValidator ID="rfvUnitCode" runat="server" ControlToValidate="txtUnitCode"
                            ErrorMessage="Unit code identifier is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="vgLesson" />
                    </div>

                    <div class="field">
                        <label for="<%= txtTitle.ClientID %>">Lesson Module Title</label>
                        <asp:TextBox ID="txtTitle" runat="server" MaxLength="150" placeholder="e.g. Unit 04: Forensic Ballistics & Striation Matching" />
                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle"
                            ErrorMessage="Lesson title is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="vgLesson" />
                    </div>

                    <div class="field">
                        <label for="<%= txtSummary.ClientID %>">Summary Overview</label>
                        <asp:TextBox ID="txtSummary" runat="server" TextMode="MultiLine" Rows="3" MaxLength="300" placeholder="Brief summary of the unit principles and investigative objectives..." />
                        <asp:RequiredFieldValidator ID="rfvSummary" runat="server" ControlToValidate="txtSummary"
                            ErrorMessage="Lesson summary is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="vgLesson" />
                    </div>

                    <div class="field">
                        <label for="<%= txtContentText.ClientID %>">Comprehensive Instructional Content</label>
                        <asp:TextBox ID="txtContentText" runat="server" TextMode="MultiLine" Rows="8" placeholder="Complete scientific doctrine, morphological taxonomy, procedural protocols, and analysis guidelines..." />
                        <asp:RequiredFieldValidator ID="rfvContentText" runat="server" ControlToValidate="txtContentText"
                            ErrorMessage="Lesson content text is required." CssClass="val-msg" Display="Dynamic" ValidationGroup="vgLesson" />
                    </div>

                    <div class="field">
                        <label for="<%= txtImageUrl.ClientID %>">Diagram / Schematic Image URL (Optional)</label>
                        <asp:TextBox ID="txtImageUrl" runat="server" placeholder="e.g. ~/Images/ballistics_striations.jpg" />
                        <div class="hint">Optional scientific figure or schematic. Leave blank for text-only module.</div>
                    </div>

                    <div class="field">
                        <label for="<%= txtDisplayOrder.ClientID %>">Display Sequence Order</label>
                        <asp:TextBox ID="txtDisplayOrder" runat="server" Text="4" TextMode="Number" />
                        <div class="hint">Determines placement in the Academy curriculum list (Units 1-4 are core).</div>
                    </div>

                    <div class="btn-row" style="margin-top:16px;">
                        <asp:Button ID="btnSaveLesson" runat="server" Text="PUBLISH LESSON -&gt;" CssClass="btn marker" 
                            style="flex:1;justify-content:center" ValidationGroup="vgLesson" OnClick="btnSaveLesson_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn ghost" 
                            CausesValidation="false" OnClick="btnClear_Click" />
                        <asp:Button ID="btnCancelLesson" runat="server" Text="CANCEL" CssClass="btn sm secondary" 
                            OnClick="btnCancelLesson_Click" Visible="false" CausesValidation="false" />
                    </div>
                </div>
            </div>

            <div>
                <div class="admin-cases">
                    <h4>Curriculum Lesson Catalog</h4>

                    <div class="table-scroll">
                    <asp:GridView ID="gvLessons" runat="server" AutoGenerateColumns="false"
                        CssClass="admin-table" GridLines="None"
                        OnRowCommand="gvLessons_RowCommand" DataKeyNames="LessonID">
                        <Columns>
                            <asp:BoundField DataField="LessonID" HeaderText="ID" ItemStyle-CssClass="mono" ItemStyle-Width="35px" />
                            <asp:BoundField DataField="UnitCode" HeaderText="Unit" ItemStyle-CssClass="mono" ItemStyle-Width="80px" />
                            <asp:TemplateField HeaderText="Module Title &amp; Summary" ItemStyle-Width="45%">
                                <ItemTemplate>
                                    <b><%# Eval("Title") %></b><br />
                                    <span style="font-size:12px;color:var(--ink2);display:block;margin-top:4px;line-height:1.4;">
                                        <%# Eval("Summary") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="DisplayOrder" HeaderText="Order" ItemStyle-CssClass="mono" ItemStyle-Width="50px" />
                            <asp:BoundField DataField="DateCreated" HeaderText="Created" DataFormatString="{0:dd MMM yyyy}" ItemStyle-CssClass="ts" ItemStyle-Width="85px" />
                            <asp:TemplateField HeaderText="Actions" ItemStyle-Width="130px">
                                <ItemTemplate>
                                    <div class="row-btns">
                                        <asp:LinkButton ID="btnEdit" runat="server" Text="Edit" CommandName="EditLesson"
                                            CommandArgument='<%# Eval("LessonID") %>' CssClass="btn sm" CausesValidation="false" />
                                        <asp:LinkButton ID="btnDelete" runat="server" Text="Delete" CommandName="DeleteLesson"
                                            CommandArgument='<%# Eval("LessonID") %>' CssClass="btn danger sm" CausesValidation="false"
                                            OnClientClick="return confirm('Permanently remove this lesson module from the curriculum?');" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="evi-empty">NO SUPPLEMENTARY CURRICULUM LESSONS CURRENTLY DEFINED.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                    </div>

                    <p class="kicker" style="margin-top:20px;">
                        Curriculum Engine: CaseZero Academic Framework - Syllabus Sync: Active
                    </p>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
