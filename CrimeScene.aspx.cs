using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ProjectLocard
{
    public partial class CrimeScene : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            bool isAdmin = Session["UserType"] != null && Session["UserType"].ToString() == "Admin";
            if (!isAdmin && (Session["QuizPassed"] == null || !(bool)Session["QuizPassed"]))
            {
                Response.Redirect("~/Academy.aspx?gated=true");
                return;
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["gate"] == "clues")
                {
                    pnlGateCluesAlert.Visible = true;
                }

                LoadCaseBriefing(1);
            }
        }

        private void LoadCaseBriefing(int caseId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = "SELECT Title, Difficulty, Description FROM Cases WHERE CaseID = @CaseID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CaseID", caseId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                lblCaseTitle.Text = reader["Title"].ToString();
                                lblCaseDifficulty.Text = "Difficulty: " + reader["Difficulty"].ToString();
                                lblCaseDescription.Text = "Briefing: " + reader["Description"].ToString();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                lblCaseTitle.Text = "Case CZ-2026-0417: The Archive Breach";
                lblCaseDifficulty.Text = "Difficulty: Beginner";
                lblCaseDescription.Text = "Briefing: At 21:47 hours, perimeter sensors detected unauthorized entry into the Level 2 Archive Wing. Preliminary inspection reveals ransacked file drawers, a shattered exterior window, and passive blood droplets on the floor.";
            }
        }

        protected void imgCrimeScene_Click(object sender, ImageMapEventArgs e)
        {
            int evidenceId;
            if (!int.TryParse(e.PostBackValue, out evidenceId))
            {
                lblStatusMessage.Text = "Invalid evidence tag.";
                return;
            }

            int userId = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    // Check if already logged (stops duplicate clicks)
                    string checkQuery = "SELECT COUNT(*) FROM TraineeEvidenceLog WHERE UserID = @UserID AND EvidenceID = @EvidenceID";

                    using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@UserID", userId);
                        checkCmd.Parameters.AddWithValue("@EvidenceID", evidenceId);

                        int alreadyLogged = (int)checkCmd.ExecuteScalar();

                        if (alreadyLogged == 0)
                        {
                            string insertQuery = "INSERT INTO TraineeEvidenceLog (UserID, EvidenceID, DateLogged) " +
                                                 "VALUES (@UserID, @EvidenceID, GETDATE())";

                            using (SqlCommand insertCmd = new SqlCommand(insertQuery, conn))
                            {
                                insertCmd.Parameters.AddWithValue("@UserID", userId);
                                insertCmd.Parameters.AddWithValue("@EvidenceID", evidenceId);
                                insertCmd.ExecuteNonQuery();

                                string clueName = "Clue #" + evidenceId;
                                if (evidenceId == 1) clueName = "Coffee Mug Latent Print";
                                else if (evidenceId == 2) clueName = "Window Point of Entry";
                                else if (evidenceId == 3) clueName = "Passive Floor Bloodstain";

                                lblStatusMessage.Text = $"{clueName} secured and logged into your Dossier.";
                            }
                        }
                        else
                        {
                            lblStatusMessage.Text = $"You have already secured Clue #{evidenceId} in your Dossier.";
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                lblStatusMessage.Text = "Unable to log evidence due to a database error. Please try again.";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                lblStatusMessage.Text = "An unexpected error occurred while logging evidence. Please try again.";
            }
        }
    }
}
