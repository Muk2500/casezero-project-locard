using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ProjectLocard
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            ApplyRoleBasedNavigation();
            HighlightActiveNavigation();
        }

        private void HighlightActiveNavigation()
        {
            string currentPath = Request.AppRelativeCurrentExecutionFilePath;
            
            // Clear active from all navigation links
            HyperLink[] navLinks = { lnkHome, lnkAcademy, lnkCrimeScene, lnkDossier, lnkReport, lnkAdminLessons, lnkAdminUsers };
            foreach (var link in navLinks)
            {
                if (link != null && !string.IsNullOrEmpty(link.CssClass))
                {
                    link.CssClass = link.CssClass.Replace(" active", "").Replace("active", "").Trim();
                }
            }

            if (currentPath == "~/" || string.Equals(currentPath, "~/Default.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkHome.CssClass = (lnkHome.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/Academy.aspx", StringComparison.OrdinalIgnoreCase) || string.Equals(currentPath, "~/Lesson.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkAcademy.CssClass = (lnkAcademy.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/CrimeScene.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkCrimeScene.CssClass = (lnkCrimeScene.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/EvidenceLog.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkDossier.CssClass = (lnkDossier.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/CaseReport.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkReport.CssClass = (lnkReport.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/AdminLessons.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkAdminLessons.CssClass = (lnkAdminLessons.CssClass + " active").Trim();
            }
            else if (string.Equals(currentPath, "~/AdminUsers.aspx", StringComparison.OrdinalIgnoreCase))
            {
                lnkAdminUsers.CssClass = (lnkAdminUsers.CssClass + " active").Trim();
            }
        }

        private void ApplyRoleBasedNavigation()
        {
            if (Session["Username"] != null)
            {
                pnlAuthenticated.Visible = true;
                pnlUnauthenticated.Visible = false;

                string role = Session["UserType"] != null ? Session["UserType"].ToString() : "Trainee";
                string username = Session["Username"].ToString();

                bool isAdmin = role.Equals("Admin", StringComparison.OrdinalIgnoreCase);
                if (isAdmin)
                {
                    roleBadge.Attributes["class"] = "role-badge admin";
                    lblUserStatus.Text = $"ADMIN: {username}";

                    lnkHome.Visible = true;
                    lnkAcademy.Visible = true;
                    lnkAcademy.NavigateUrl = "~/Academy.aspx";
                    lnkAcademy.Text = "Academy";

                    lnkCrimeScene.Visible = true;
                    lnkCrimeScene.NavigateUrl = "~/CrimeScene.aspx";
                    lnkCrimeScene.Text = "Scene";

                    lnkDossier.Visible = true;
                    lnkDossier.NavigateUrl = "~/EvidenceLog.aspx";
                    lnkDossier.Text = "Evidence Lab";

                    lnkReport.Visible = true;
                    lnkReport.NavigateUrl = "~/CaseReport.aspx";
                    lnkReport.Text = "Verdict";

                    lnkAdminLessons.Visible = true;
                    lnkAdminUsers.Visible = true;
                }
                else
                {
                    roleBadge.Attributes["class"] = "role-badge student";
                    lblUserStatus.Text = $"CADET: {username}";

                    lnkHome.Visible = true;
                    lnkAcademy.Visible = true;
                    lnkAcademy.NavigateUrl = "~/Academy.aspx";
                    lnkAcademy.Text = "Academy";

                    lnkAdminLessons.Visible = false;
                    lnkAdminUsers.Visible = false;

                    bool quizPassed = Session["QuizPassed"] != null && (bool)Session["QuizPassed"];
                    int cluesCount = 0;
                    bool hasSubmission = false;
                    int unclassifiedCount = 1;

                    if (Session["UserID"] != null)
                    {
                        int userId = Convert.ToInt32(Session["UserID"]);
                        string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"]?.ConnectionString;
                        if (!string.IsNullOrEmpty(connStr))
                        {
                            try
                            {
                                using (SqlConnection conn = new SqlConnection(connStr))
                                {
                                    conn.Open();
                                    string query = @"
                                        SELECT 
                                            ISNULL(u.QuizPassed, 0) AS QuizPassed,
                                            (SELECT COUNT(*) FROM TraineeEvidenceLog WHERE UserID = @UserID) AS CluesCount,
                                            (SELECT COUNT(*) FROM CaseSubmissions WHERE UserID = @UserID AND CaseID = 1) AS SubmissionsCount,
                                            (SELECT COUNT(*) FROM MasterEvidence me WHERE me.CaseID = 1 AND NOT EXISTS (
                                                SELECT 1 FROM TraineeEvidenceLog tel 
                                                WHERE tel.EvidenceID = me.EvidenceID AND tel.UserID = @UserID 
                                                  AND tel.TraineeGuess IS NOT NULL AND RTRIM(LTRIM(tel.TraineeGuess)) <> ''
                                            )) AS UnclassifiedCount
                                        FROM Users u
                                        WHERE u.UserID = @UserID;";

                                    using (SqlCommand cmd = new SqlCommand(query, conn))
                                    {
                                        cmd.Parameters.AddWithValue("@UserID", userId);
                                        using (SqlDataReader dr = cmd.ExecuteReader())
                                        {
                                            if (dr.Read())
                                            {
                                                bool dbQuizPassed = Convert.ToBoolean(dr["QuizPassed"]);
                                                quizPassed = quizPassed || dbQuizPassed;
                                                Session["QuizPassed"] = quizPassed;

                                                cluesCount = Convert.ToInt32(dr["CluesCount"]);
                                                hasSubmission = Convert.ToInt32(dr["SubmissionsCount"]) > 0;
                                                unclassifiedCount = Convert.ToInt32(dr["UnclassifiedCount"]);
                                            }
                                        }
                                    }
                                }
                            }
                            catch (Exception ex)
                            {
                                System.Diagnostics.Debug.WriteLine(ex);
                            }
                        }
                    }

                    lnkCrimeScene.Visible = true;
                    lnkDossier.Visible = true;
                    lnkReport.Visible = true;

                    if (!quizPassed)
                    {
                        lnkCrimeScene.Text = "Scene <span class=\"lock\">&#128274;</span>";
                        lnkCrimeScene.NavigateUrl = "~/Academy.aspx?gated=true";

                        lnkDossier.Text = "Evidence Lab <span class=\"lock\">&#128274;</span>";
                        lnkDossier.NavigateUrl = "~/Academy.aspx?gated=true";

                        lnkReport.Text = "Verdict <span class=\"lock\">&#128274;</span>";
                        lnkReport.NavigateUrl = "~/Academy.aspx?gated=true";
                    }
                    else if (cluesCount == 0)
                    {
                        lnkCrimeScene.Text = "Scene";
                        lnkCrimeScene.NavigateUrl = "~/CrimeScene.aspx";

                        lnkDossier.Text = "Evidence Lab <span class=\"lock\">&#128274;</span>";
                        lnkDossier.NavigateUrl = "~/CrimeScene.aspx?gate=clues";

                        lnkReport.Text = "Verdict <span class=\"lock\">&#128274;</span>";
                        lnkReport.NavigateUrl = "~/CrimeScene.aspx?gate=clues";
                    }
                    else
                    {
                        lnkCrimeScene.Text = "Scene";
                        lnkCrimeScene.NavigateUrl = "~/CrimeScene.aspx";

                        lnkDossier.Text = "Evidence Lab";
                        lnkDossier.NavigateUrl = "~/EvidenceLog.aspx";

                        if (hasSubmission || unclassifiedCount == 0)
                        {
                            lnkReport.Text = "Verdict";
                            lnkReport.NavigateUrl = "~/CaseReport.aspx";
                        }
                        else
                        {
                            lnkReport.Text = "Verdict <span class=\"lock\">&#128274;</span>";
                            lnkReport.NavigateUrl = "~/EvidenceLog.aspx?gate=classify";
                        }
                    }
                }
            }
            else
            {
                pnlAuthenticated.Visible = false;
                pnlUnauthenticated.Visible = true;
                roleBadge.Attributes["class"] = "role-badge guest";
                lblUserStatus.Text = "GUEST";

                lnkHome.Visible = true;
                lnkAcademy.Visible = true;
                lnkAcademy.NavigateUrl = "~/Academy.aspx";
                lnkAcademy.Text = "Academy";

                lnkCrimeScene.Visible = true;
                lnkCrimeScene.NavigateUrl = "~/Login.aspx";
                lnkCrimeScene.Text = "Scene <span class=\"lock\">&#128274;</span>";

                lnkDossier.Visible = true;
                lnkDossier.NavigateUrl = "~/Login.aspx";
                lnkDossier.Text = "Evidence Lab <span class=\"lock\">&#128274;</span>";

                lnkReport.Visible = true;
                lnkReport.NavigateUrl = "~/Login.aspx";
                lnkReport.Text = "Verdict <span class=\"lock\">&#128274;</span>";

                lnkAdminLessons.Visible = false;
                lnkAdminUsers.Visible = false;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }
    }
}
