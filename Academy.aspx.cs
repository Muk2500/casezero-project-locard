using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class Academy : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Request.QueryString["gated"] == "true")
                {
                    pnlGatedAlert.Visible = true;
                }

                if (Session["QuizPassed"] != null && (bool)Session["QuizPassed"])
                {
                    pnlClearedBanner.Visible = true;
                    pnlQuizResult.Visible = true;
                    divQuizAlert.Attributes["class"] = "alert ok show";
                    spnQuizIcon.InnerHtml = "&#10003;";
                    lblQuizScore.Text = "DIAGNOSTIC STATUS: FIELD CERTIFIED (75%+ VALIDATED)";
                    lblQuizFeedback.Text = "Your theoretical competency is verified. You may proceed to the virtual crime scene at any time.";
                    btnProceedToScene.Visible = true;
                }

                if (Session["UserID"] == null)
                {
                    btnSubmitQuiz.Visible = false;
                    lnkGuestQuizLogin.Visible = true;
                }
                else
                {
                    btnSubmitQuiz.Visible = true;
                    lnkGuestQuizLogin.Visible = false;
                }

                BindCustomLessons();
            }
        }

        private void BindCustomLessons()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = @"
                        SELECT LessonID, UnitCode, Title, Summary, DisplayOrder 
                        FROM AcademyLessons 
                        ORDER BY DisplayOrder ASC, LessonID ASC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        System.Data.DataTable dt = new System.Data.DataTable();
                        da.Fill(dt);
                        rptCustomLessons.DataSource = dt;
                        rptCustomLessons.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        public string GetLessonUrl(object unitCodeObj, object lessonIdObj)
        {
            string unitCode = (unitCodeObj ?? "").ToString().Trim().ToUpperInvariant();
            switch (unitCode)
            {
                case "DACTYLOSCOPY":
                    return "Lesson.aspx?unit=dactyloscopy";
                case "SEROLOGY":
                    return "Lesson.aspx?unit=serology";
                case "TRACE":
                    return "Lesson.aspx?unit=trace";
                case "BALLISTICS":
                    return "Lesson.aspx?unit=ballistics";
                default:
                    return "Lesson.aspx?customId=" + lessonIdObj;
            }
        }

        public string GetBadgeClass(object unitCodeObj)
        {
            string unitCode = (unitCodeObj ?? "").ToString().Trim().ToUpperInvariant();
            switch (unitCode)
            {
                case "DACTYLOSCOPY":
                    return "badge-cat latent";
                case "SEROLOGY":
                    return "badge-cat serology";
                case "TRACE":
                    return "badge-cat trace";
                case "BALLISTICS":
                    return "badge-cat ballistics";
                default:
                    return "badge-cat latent";
            }
        }

        protected void btnSubmitQuiz_Click(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("~/Login.aspx?auth_required=quiz");
                return;
            }

            if (string.IsNullOrEmpty(rblQ1.SelectedValue) || 
                string.IsNullOrEmpty(rblQ2.SelectedValue) || 
                string.IsNullOrEmpty(rblQ3.SelectedValue) ||
                string.IsNullOrEmpty(rblQ4.SelectedValue))
            {
                pnlQuizResult.Visible = true;
                divQuizAlert.Attributes["class"] = "alert show";
                spnQuizIcon.InnerHtml = "!";
                lblQuizScore.Text = "[INCOMPLETE] Diagnostic Assessment Incomplete";
                lblQuizFeedback.Text = "Please answer all 4 forensic questions before requesting field certification.";
                btnProceedToScene.Visible = false;
                return;
            }

            int correct = 0;
            if (rblQ1.SelectedValue == "Whorl") correct++;
            if (rblQ2.SelectedValue == "Radial") correct++;
            if (rblQ3.SelectedValue == "Circular") correct++;
            if (rblQ4.SelectedValue == "Admissible") correct++;

            int pct = (int)Math.Round((double)correct / 4 * 100);
            pnlQuizResult.Visible = true;

            if (pct >= 75)
            {
                Session["QuizPassed"] = true;
                pnlClearedBanner.Visible = true;
                divQuizAlert.Attributes["class"] = "alert ok show";
                spnQuizIcon.InnerHtml = "&#10003;";
                lblQuizScore.Text = $"DIAGNOSTIC SCORE: {correct}/4 ({pct}%) &bull; FIELD CERTIFIED";
                lblQuizFeedback.Text = "Diagnostic gateway passed. You have demonstrated theoretical proficiency in dactyloscopy, glass mechanics, serology, and chain of custody.";
                btnProceedToScene.Visible = true;

                if (Session["UserID"] != null)
                {
                    try
                    {
                        int userId = Convert.ToInt32(Session["UserID"]);
                        string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
                        using (SqlConnection conn = new SqlConnection(connStr))
                        {
                            conn.Open();
                            // Check if user already passed in DB to prevent point farming
                            string checkSql = "SELECT ISNULL(QuizPassed, 0) FROM Users WHERE UserID = @UserID";
                            using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                            {
                                checkCmd.Parameters.AddWithValue("@UserID", userId);
                                bool alreadyPassed = Convert.ToBoolean(checkCmd.ExecuteScalar());

                                if (!alreadyPassed)
                                {
                                    string updateSql = "UPDATE Users SET QuizPassed = 1, TotalScore = ISNULL(TotalScore, 0) + 15 WHERE UserID = @UserID;";
                                    using (SqlCommand updateCmd = new SqlCommand(updateSql, conn))
                                    {
                                        updateCmd.Parameters.AddWithValue("@UserID", userId);
                                        updateCmd.ExecuteNonQuery();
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
            else
            {
                bool alreadyPassed = Session["QuizPassed"] != null && (bool)Session["QuizPassed"];
                if (Session["UserID"] != null && !alreadyPassed)
                {
                    try
                    {
                        string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
                        using (SqlConnection conn = new SqlConnection(connStr))
                        {
                            conn.Open();
                            string checkSql = "SELECT ISNULL(QuizPassed, 0) FROM Users WHERE UserID = @UserID";
                            using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                            {
                                checkCmd.Parameters.AddWithValue("@UserID", Convert.ToInt32(Session["UserID"]));
                                alreadyPassed = Convert.ToBoolean(checkCmd.ExecuteScalar());
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        System.Diagnostics.Debug.WriteLine(ex);
                    }
                }

                if (!alreadyPassed)
                {
                    Session["QuizPassed"] = false;
                    pnlClearedBanner.Visible = false;
                    btnProceedToScene.Visible = false;
                    divQuizAlert.Attributes["class"] = "alert show";
                    spnQuizIcon.InnerHtml = "!";
                }
                else
                {
                    Session["QuizPassed"] = true;
                    pnlClearedBanner.Visible = true;
                    btnProceedToScene.Visible = true;
                    divQuizAlert.Attributes["class"] = "alert ok show";
                    spnQuizIcon.InnerHtml = "&#10003;";
                }

                lblQuizScore.Text = $"DIAGNOSTIC SCORE: {correct}/4 ({pct}%) &bull; BELOW PASS MARK (75%)";
                lblQuizFeedback.Text = alreadyPassed 
                    ? "Diagnostic score below 75% on this attempt. Your prior field certification remains active, but further review is recommended."
                    : "One or more answers were inconsistent with forensic principles. Review the unit modules above and retake the assessment to unlock scene simulations.";
            }
        }
    }
}
