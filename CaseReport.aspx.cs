using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class CaseReport : Page
    {
        private const int CASE_ID = 1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            int userID = Convert.ToInt32(Session["UserID"]);
            bool isAdmin = Session["UserType"] != null && Session["UserType"].ToString() == "Admin";

            bool isSubmitted = CheckPreviousSubmission();
            if (isSubmitted)
            {
                if (!IsPostBack)
                {
                    LoadAuditGrid(true);
                    PopulatePrimaryClueDropDown();
                }
                return;
            }

            if (!isAdmin)
            {
                if (Session["QuizPassed"] == null || !(bool)Session["QuizPassed"])
                {
                    Response.Redirect("~/Academy.aspx?gated=true");
                    return;
                }

                if (!AllCluesClassified(userID, CASE_ID))
                {
                    Response.Redirect("~/EvidenceLog.aspx?gate=classify");
                    return;
                }
            }

            if (!IsPostBack)
            {
                LoadAuditGrid(false);
                PopulatePrimaryClueDropDown();
            }
        }

        private bool AllCluesClassified(int userId, int caseId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();
                string sql = @"
                    SELECT COUNT(*) 
                    FROM MasterEvidence me
                    WHERE me.CaseID = @CaseID
                      AND NOT EXISTS (
                          SELECT 1 
                          FROM TraineeEvidenceLog tel 
                          WHERE tel.EvidenceID = me.EvidenceID 
                            AND tel.UserID = @UserID 
                            AND tel.TraineeGuess IS NOT NULL 
                            AND RTRIM(LTRIM(tel.TraineeGuess)) <> ''
                      );";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@CaseID", caseId);
                    cmd.Parameters.AddWithValue("@UserID", userId);
                    int unclassifiedCount = Convert.ToInt32(cmd.ExecuteScalar());
                    return unclassifiedCount == 0;
                }
            }
        }

        private void LoadAuditGrid(bool isSubmitted)
        {
            int userID = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = @"
                    SELECT
                        me.EvidenceName,
                        ISNULL(CONVERT(VARCHAR(16), tel.DateLogged, 106), 'Pending') AS DateLogged,
                        ISNULL(tel.TraineeGuess, '(not classified)') AS TraineeGuess,
                        me.CorrectClassification,
                        CASE
                            WHEN tel.TraineeGuess = me.CorrectClassification THEN 'MATCH (VERIFIED)'
                            WHEN tel.TraineeGuess IS NULL                    THEN 'MISSING'
                            ELSE 'MISMATCH'
                        END AS MatchStatus
                    FROM MasterEvidence me
                    LEFT JOIN TraineeEvidenceLog tel
                        ON tel.EvidenceID = me.EvidenceID
                       AND tel.UserID = @UserID
                    WHERE me.CaseID = @CaseID
                    ORDER BY me.EvidenceID;";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID",  userID);
                cmd.Parameters.AddWithValue("@CaseID",  CASE_ID);

                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();
                DataTable dt = new DataTable();
                dt.Load(dr);

                if (gvAudit.Columns.Count >= 5)
                {
                    gvAudit.Columns[3].Visible = isSubmitted;
                    gvAudit.Columns[4].Visible = isSubmitted;
                }

                gvAudit.DataSource = dt;
                gvAudit.DataBind();

                // Progress bar: count classified items
                int total     = dt.Rows.Count;
                int collected = 0;
                foreach (DataRow row in dt.Rows)
                {
                    if (row["TraineeGuess"].ToString() != "(not classified)") collected++;
                }

                int pct = total > 0 ? (collected * 100 / total) : 0;
                progressFill.Style["width"] = pct + "%";
                lblProgress.Text = string.Format("{0} of {1} clue(s) classified &mdash; {2}% complete", collected, total, pct);
            }
        }

        private void PopulatePrimaryClueDropDown()
        {
            int userID = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = @"
                    SELECT me.EvidenceName, tel.TraineeGuess
                    FROM TraineeEvidenceLog tel
                    INNER JOIN MasterEvidence me ON me.EvidenceID = tel.EvidenceID
                    WHERE tel.UserID = @UserID AND me.CaseID = @CaseID;";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);
                cmd.Parameters.AddWithValue("@CaseID", CASE_ID);

                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();
                ddlPrimaryClue.Items.Clear();
                ddlPrimaryClue.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Primary Evidence --", ""));

                while (dr.Read())
                {
                    string name  = dr["EvidenceName"].ToString();
                    string guess = dr["TraineeGuess"].ToString();
                    string label = string.IsNullOrWhiteSpace(guess)
                        ? name
                        : string.Format("{0} ({1})", name, guess);
                    ddlPrimaryClue.Items.Add(new System.Web.UI.WebControls.ListItem(label, name));
                }
            }
        }

        private bool CheckPreviousSubmission()
        {
            int userID = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = @"
                    SELECT TOP 1 AccusedSuspect, Score, DateSubmitted, Justification, SuspectPts, CluePts, ClassPts, JustPts
                    FROM CaseSubmissions
                    WHERE UserID = @UserID AND CaseID = @CaseID
                    ORDER BY DateSubmitted DESC;";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);
                cmd.Parameters.AddWithValue("@CaseID", CASE_ID);

                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    // Already submitted — hide form, reveal notice + previous verdict
                    pnlAlreadySubmitted.Visible = true;
                    lblAlreadySubmittedMsg.Text = "Official Indictment on record. Case is closed for this operative.";
                    pnlForm.Visible             = false;

                    int prevScore       = dr["Score"] != DBNull.Value ? Convert.ToInt32(dr["Score"]) : 0;
                    string prevDate     = Convert.ToDateTime(dr["DateSubmitted"]).ToString("dd MMM yyyy, HH:mm");
                    string accused      = Convert.ToString(dr["AccusedSuspect"]);
                    string justText     = Convert.ToString(dr["Justification"]);
                    int? prevSuspectPts = dr["SuspectPts"] != DBNull.Value ? (int?)Convert.ToInt32(dr["SuspectPts"]) : null;
                    int? prevCluePts    = dr["CluePts"] != DBNull.Value ? (int?)Convert.ToInt32(dr["CluePts"]) : null;
                    int? prevClassPts   = dr["ClassPts"] != DBNull.Value ? (int?)Convert.ToInt32(dr["ClassPts"]) : null;
                    int? prevJustPts    = dr["JustPts"] != DBNull.Value ? (int?)Convert.ToInt32(dr["JustPts"]) : null;

                    RenderVerdictStamp(prevScore, accused, prevDate);
                    PopulateScoreBreakdown(prevScore, accused, justText, prevSuspectPts, prevCluePts, prevClassPts, prevJustPts);
                    return true;
                }
            }
            return false;
        }

        protected void btnSubmitVerdict_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int    userID        = Convert.ToInt32(Session["UserID"]);
            string connStr       = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            if (CheckPreviousSubmission())
            {
                LoadAuditGrid(true);
                return;
            }

            string accusedName   = ddlSuspect.SelectedValue;
            string primaryClue   = ddlPrimaryClue.SelectedValue;
            string justification = txtJustification.Text.Trim();

            int suspectPoints  = 0;
            int cluePoints     = 0;
            int justPoints     = 0;
            int evidencePoints = 0;
            int correctCount   = 0;

            string correctCulprit = GetCorrectCulprit();
            if (!string.IsNullOrEmpty(correctCulprit) && string.Equals(accusedName.Trim(), correctCulprit, StringComparison.OrdinalIgnoreCase))
            {
                suspectPoints = 40;
            }

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                if (primaryClue.IndexOf("Coffee Mug", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    cluePoints = 20;
                }

                if (justification.Length >= 140)
                {
                    justPoints = 25;
                }
                else if (justification.Length >= 40)
                {
                    justPoints = 10;
                }

                string evidenceSql = @"
                    SELECT tel.TraineeGuess, me.CorrectClassification
                    FROM TraineeEvidenceLog tel
                    INNER JOIN MasterEvidence me ON me.EvidenceID = tel.EvidenceID
                    WHERE tel.UserID = @UserID AND me.CaseID = @CaseID;";

                SqlCommand evidenceCmd = new SqlCommand(evidenceSql, conn);
                evidenceCmd.Parameters.AddWithValue("@UserID", userID);
                evidenceCmd.Parameters.AddWithValue("@CaseID", CASE_ID);
                SqlDataReader dr = evidenceCmd.ExecuteReader();

                while (dr.Read())
                {
                    string guess   = dr["TraineeGuess"].ToString().Trim();
                    string correct = dr["CorrectClassification"].ToString().Trim();
                    if (guess.Equals(correct, StringComparison.OrdinalIgnoreCase))
                    {
                        correctCount++;
                    }
                }
                dr.Close();

                evidencePoints = Math.Min(correctCount * 5, 15);

                int finalScore = suspectPoints + cluePoints + justPoints + evidencePoints;
                string finalVerdict = finalScore >= 80 ? "RESOLVED" : "UNRESOLVED";

                string insertSql = @"
                    INSERT INTO CaseSubmissions
                        (UserID, CaseID, AccusedSuspect, FinalVerdict, Justification, Score, DateSubmitted, SuspectPts, CluePts, ClassPts, JustPts)
                    VALUES
                        (@UserID, @CaseID, @Accused, @FinalVerdict, @Justification, @Score, GETDATE(), @SuspectPts, @CluePts, @ClassPts, @JustPts);";

                SqlCommand insertCmd = new SqlCommand(insertSql, conn);
                insertCmd.Parameters.AddWithValue("@UserID",        userID);
                insertCmd.Parameters.AddWithValue("@CaseID",        CASE_ID);
                insertCmd.Parameters.AddWithValue("@Accused",       accusedName);
                insertCmd.Parameters.AddWithValue("@FinalVerdict",   finalVerdict);
                insertCmd.Parameters.AddWithValue("@Justification", justification);
                insertCmd.Parameters.AddWithValue("@Score",         finalScore);
                insertCmd.Parameters.AddWithValue("@SuspectPts",    suspectPoints);
                insertCmd.Parameters.AddWithValue("@CluePts",       cluePoints);
                insertCmd.Parameters.AddWithValue("@ClassPts",      evidencePoints);
                insertCmd.Parameters.AddWithValue("@JustPts",       justPoints);
                insertCmd.ExecuteNonQuery();

                string updateScore = "UPDATE Users SET TotalScore = ISNULL(TotalScore, 0) + @VerdictScore WHERE UserID = @UserID;";
                SqlCommand updateCmd = new SqlCommand(updateScore, conn);
                updateCmd.Parameters.AddWithValue("@VerdictScore", finalScore);
                updateCmd.Parameters.AddWithValue("@UserID",       userID);
                updateCmd.ExecuteNonQuery();

                pnlForm.Visible = false;
                pnlAlreadySubmitted.Visible = true;
                lblAlreadySubmittedMsg.Text = "Official Indictment on record. Case is closed for this operative.";
                RenderVerdictStamp(finalScore, accusedName, DateTime.Now.ToString("dd MMM yyyy, HH:mm"));
                PopulateScoreBreakdown(finalScore, accusedName, justification, suspectPoints, cluePoints, evidencePoints, justPoints);

                LoadAuditGrid(true);
            }
        }

        private void RenderVerdictStamp(int score, string accused, string dateStr)
        {
            pnlVerdict.Visible = true;
            string pct = score + "%";

            if (score >= 80)
            {
                lblVerdictStamp.Text = string.Format(
                    "<span class=\"stamp-solved\">&#10003; CASE RESOLVED<br/>CERTIFIED DETECTIVE<br/>{0}</span>", pct);
            }
            else
            {
                lblVerdictStamp.Text = string.Format(
                    "<span class=\"stamp-reopened\">&#10007; INSUFFICIENT EVIDENCE<br/>CASE REOPENED<br/>{0}</span>", pct);
            }

            StringBuilder sb = new StringBuilder();
            sb.AppendFormat("<div><b>Accused Suspect:</b> {0}</div>", accused);
            sb.AppendFormat("<div><b>Final Evaluated Score:</b> {0}/100 pts ({1})</div>", score, score >= 80 ? "RESOLVED" : "UNRESOLVED");
            sb.AppendFormat("<div><b>Evaluation Date:</b> {0}</div>", dateStr);
            sb.AppendLine("<div style=\"margin-top:8px;font-size:11px;color:rgba(245,241,232,.65);\">Answer key corroboration unlocked in Evidence Audit on left.</div>");

            lblScoreBreakdown.Text = sb.ToString();
        }

        private string GetCorrectCulprit()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string culpritSql = "SELECT CorrectCulprit FROM Cases WHERE CaseID = @CaseID;";
                    using (SqlCommand cmd = new SqlCommand(culpritSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@CaseID", CASE_ID);
                        object res = cmd.ExecuteScalar();
                        if (res != null && res != DBNull.Value && !string.IsNullOrWhiteSpace(res.ToString()))
                        {
                            return res.ToString().Trim();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
            return string.Empty;
        }

        private void PopulateScoreBreakdown(int totalScore, string accused, string justification, int? dbSuspectPts = null, int? dbCluePts = null, int? dbClassPts = null, int? dbJustPts = null)
        {
            string expectedCulprit = GetCorrectCulprit();
            int suspectScore = dbSuspectPts ?? (string.Equals((accused ?? "").Trim(), expectedCulprit, StringComparison.OrdinalIgnoreCase) ? 40 : 0);
            string justText = justification ?? "";
            int justScore = dbJustPts ?? (justText.Length >= 140 ? 25 : (justText.Length >= 40 ? 10 : 0));
            int clueScore = dbCluePts ?? (totalScore >= (suspectScore + justScore + 20) ? 20 : 0);
            int classScore = dbClassPts ?? Math.Max(0, totalScore - suspectScore - clueScore - justScore);

            StringBuilder sb = new StringBuilder();
            sb.Append("<div style=\"font-family:var(--mono);font-size:13.5px;color:#F5F1E8;line-height:1.8;\">");
            sb.Append("<div style=\"font-weight:700;color:#F2B705;margin-bottom:8px;font-size:14px;letter-spacing:0.08em;text-transform:uppercase;\">Forensic Score Audit Breakdown</div>");
            sb.AppendFormat("<div style=\"color:#F5F1E8;font-size:13.5px;line-height:1.8;\">&bull; Primary Suspect Identification: <b>{0}/40 pts</b> ({1})</div>", suspectScore, suspectScore == 40 ? "Correct Identification" : "Incorrect Culprit");
            sb.AppendFormat("<div style=\"color:#F5F1E8;font-size:13.5px;line-height:1.8;\">&bull; Key Physical Exhibit Selection: <b>{0}/20 pts</b> ({1})</div>", clueScore, clueScore == 20 ? "Latent Print / Coffee Mug Corroborated" : "Uncorroborated Clue");
            sb.AppendFormat("<div style=\"color:#F5F1E8;font-size:13.5px;line-height:1.8;\">&bull; Lab Evidence Classifications: <b>{0}/15 pts</b> ({1})</div>", classScore, classScore == 15 ? "All 3 Exhibits Correct" : string.Format("{0}/3 Exhibits Correct", classScore / 5));
            sb.AppendFormat("<div style=\"color:#F5F1E8;font-size:13.5px;line-height:1.8;\">&bull; Investigative Justification Memo: <b>{0}/25 pts</b> ({1})</div>", justScore, justScore == 25 ? "Thorough Analysis (>=140 chars)" : (justScore == 10 ? "Basic Summary (>=40 chars)" : "Insufficient Detail"));
            sb.AppendFormat("<div style=\"margin-top:10px;border-top:1px dashed rgba(245,241,232,0.3);padding-top:6px;color:#F5F1E8;font-size:13.5px;line-height:1.8;\">Cumulative Grade: <b>{0}/100 pts</b> &mdash; <b style=\"color:{1};font-weight:700;\">{2}</b></div>",
                totalScore,
                totalScore >= 80 ? "#4ade80" : "#f87171",
                totalScore >= 80 ? "RESOLVED (PASSED)" : "UNRESOLVED");
            sb.Append("</div>");

            litScoreBreakdown.Text = sb.ToString();
        }

        protected void btnResetCase_Click(object sender, EventArgs e)
        {
            int userID = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    using (SqlTransaction trans = conn.BeginTransaction())
                    {
                        try
                        {
                            string getScoreSql = "SELECT ISNULL(Score, 0) FROM CaseSubmissions WHERE UserID = @UserID AND CaseID = 1;";
                            int prevScore = 0;
                            using (SqlCommand cmdGet = new SqlCommand(getScoreSql, conn, trans))
                            {
                                cmdGet.Parameters.AddWithValue("@UserID", userID);
                                object res = cmdGet.ExecuteScalar();
                                if (res != null && res != DBNull.Value)
                                {
                                    prevScore = Convert.ToInt32(res);
                                }
                            }

                            string delSubSql = "DELETE FROM CaseSubmissions WHERE UserID = @UserID AND CaseID = 1;";
                            using (SqlCommand cmdSub = new SqlCommand(delSubSql, conn, trans))
                            {
                                cmdSub.Parameters.AddWithValue("@UserID", userID);
                                cmdSub.ExecuteNonQuery();
                            }

                            string delLogSql = "DELETE FROM TraineeEvidenceLog WHERE UserID = @UserID;";
                            using (SqlCommand cmdLog = new SqlCommand(delLogSql, conn, trans))
                            {
                                cmdLog.Parameters.AddWithValue("@UserID", userID);
                                cmdLog.ExecuteNonQuery();
                            }

                            if (prevScore > 0)
                            {
                                string deductSql = @"
                                    UPDATE Users 
                                    SET TotalScore = CASE WHEN TotalScore >= @PrevScore THEN TotalScore - @PrevScore ELSE 0 END 
                                    WHERE UserID = @UserID;";
                                using (SqlCommand cmdDeduct = new SqlCommand(deductSql, conn, trans))
                                {
                                    cmdDeduct.Parameters.AddWithValue("@PrevScore", prevScore);
                                    cmdDeduct.Parameters.AddWithValue("@UserID", userID);
                                    cmdDeduct.ExecuteNonQuery();
                                }
                            }

                            trans.Commit();
                        }
                        catch (Exception ex)
                        {
                            System.Diagnostics.Debug.WriteLine(ex);
                            trans.Rollback();
                            throw;
                        }
                    }
                }

                Response.Redirect("~/CrimeScene.aspx");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                Response.Redirect("~/CrimeScene.aspx");
            }
        }
    }
}
