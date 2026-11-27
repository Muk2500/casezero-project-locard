using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ProjectLocard
{
    public partial class EvidenceLog : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            int userId = Convert.ToInt32(Session["UserID"]);
            bool isAdmin = Session["UserType"] != null && Session["UserType"].ToString() == "Admin";

            if (!isAdmin)
            {
                if (Session["QuizPassed"] == null || !(bool)Session["QuizPassed"])
                {
                    Response.Redirect("~/Academy.aspx?gated=true");
                    return;
                }

                if (GetClueCount(userId) == 0)
                {
                    Response.Redirect("~/CrimeScene.aspx?gate=clues");
                    return;
                }
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["gate"] == "classify")
                {
                    pnlGateClassifyAlert.Visible = true;
                }

                string username = Session["Username"] != null ? Session["Username"].ToString() : "Badge #" + Session["UserID"];
                string role = Session["UserType"] != null ? Session["UserType"].ToString() : "Trainee";
                lblDetectiveBadge.Text = $"{username} [{role}]";

                BindGrid();
            }
        }

        private int GetClueCount(int userId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();
                string query = "SELECT COUNT(*) FROM TraineeEvidenceLog WHERE UserID = @UserID";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@UserID", userId);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
        }

        private void BindGrid()
        {
            int userId = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    string query = @"
                        SELECT 
                            t.LogID, 
                            m.EvidenceID,
                            m.EvidenceName, 
                            t.TraineeGuess, 
                            ISNULL(t.Notes, 'No observations recorded') AS Notes, 
                            t.DateLogged 
                        FROM TraineeEvidenceLog t
                        INNER JOIN MasterEvidence m ON t.EvidenceID = m.EvidenceID
                        WHERE t.UserID = @UserID
                        ORDER BY t.DateLogged DESC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userId);

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            DataTable dt = new DataTable();
                            da.Fill(dt);
                            gvEvidenceLog.DataSource = dt;
                            gvEvidenceLog.DataBind();

                            string countQuery = @"
                                SELECT 
                                    (SELECT COUNT(*) FROM TraineeEvidenceLog WHERE UserID = @UserID) AS Collected,
                                    (SELECT COUNT(*) FROM MasterEvidence WHERE CaseID = 1) AS Total,
                                    (SELECT COUNT(*) FROM TraineeEvidenceLog WHERE UserID = @UserID AND TraineeGuess IS NOT NULL AND RTRIM(LTRIM(TraineeGuess)) <> '') AS Classified";

                            using (SqlCommand countCmd = new SqlCommand(countQuery, conn))
                            {
                                countCmd.Parameters.AddWithValue("@UserID", userId);
                                using (SqlDataReader reader = countCmd.ExecuteReader())
                                {
                                    if (reader.Read())
                                    {
                                        int collected = Convert.ToInt32(reader["Collected"]);
                                        int total = Convert.ToInt32(reader["Total"]);
                                        int classified = Convert.ToInt32(reader["Classified"]);
                                        lblCluesSummary.Text = $"Exhibits Logged: {collected} of {total} ({classified} Classified)";

                                        if (collected < total)
                                        {
                                            pnlPartialCluesAlert.Visible = true;
                                            litPartialCluesMsg.Text = $"PARTIAL SCENE RECOVERY // Collect all {total} scene exhibits before Verdict Evaluation unlocks.";
                                        }
                                        else
                                        {
                                            pnlPartialCluesAlert.Visible = false;
                                        }

                                        pnlSuspectDossier.Visible = (collected >= total && classified >= total);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Unable to load evidence log. Please try again.", "warn");
            }
        }

        protected void gvEvidenceLog_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvEvidenceLog.EditIndex = e.NewEditIndex;
            BindGrid();
        }

        protected void gvEvidenceLog_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvEvidenceLog.EditIndex = -1;
            BindGrid();
        }

        protected void gvEvidenceLog_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int logId = Convert.ToInt32(gvEvidenceLog.DataKeys[e.RowIndex].Value);
            int userId = Convert.ToInt32(Session["UserID"]);

            GridViewRow row = gvEvidenceLog.Rows[e.RowIndex];
            DropDownList ddl = (DropDownList)row.FindControl("ddlClassification");

            string classification = ddl != null ? ddl.SelectedValue : "";

            if (string.IsNullOrEmpty(classification))
            {
                ShowMessage("Please select a valid forensic classification category before saving.", "warn");
                e.Cancel = true;
                return;
            }

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string updateQuery = @"UPDATE TraineeEvidenceLog 
                                           SET TraineeGuess = @TraineeGuess 
                                           WHERE LogID = @LogID AND UserID = @UserID";

                    using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@TraineeGuess", (object)classification ?? DBNull.Value);
                        cmd.Parameters.AddWithValue("@LogID", logId);
                        cmd.Parameters.AddWithValue("@UserID", userId);

                        cmd.ExecuteNonQuery();
                    }
                }

                gvEvidenceLog.EditIndex = -1;
                ShowMessage("Forensic classification updated successfully.", "success");
                BindGrid();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Failed to update evidence classification. Please try again.", "warn");
            }
        }

        protected void gvEvidenceLog_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int logId = Convert.ToInt32(gvEvidenceLog.DataKeys[e.RowIndex].Value);
            int userId = Convert.ToInt32(Session["UserID"]);

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string deleteQuery = "DELETE FROM TraineeEvidenceLog WHERE LogID = @LogID AND UserID = @UserID";

                    using (SqlCommand cmd = new SqlCommand(deleteQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@LogID", logId);
                        cmd.Parameters.AddWithValue("@UserID", userId);
                        cmd.ExecuteNonQuery();
                    }
                }

                ShowMessage("Evidence item dismissed from your active dossier.", "warn");
                BindGrid();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Failed to dismiss clue from dossier. Please try again.", "warn");
            }
        }

        protected void gvEvidenceLog_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow && (e.Row.RowState & DataControlRowState.Edit) > 0)
            {
                DropDownList ddl = (DropDownList)e.Row.FindControl("ddlClassification");
                    if (ddl != null && e.Row.DataItem != null)
                    {
                        DataRowView drv = (DataRowView)e.Row.DataItem;
                        int evidenceId = Convert.ToInt32(drv["EvidenceID"]);
                        string currentGuess = drv["TraineeGuess"] != DBNull.Value ? drv["TraineeGuess"].ToString() : "";

                        ddl.Items.Clear();
                        ddl.Items.Add(new ListItem("-- Select Classification --", ""));

                        switch (evidenceId)
                        {
                            case 1: // Coffee Mug Latent Print
                                ddl.Items.Add(new ListItem("Plain Arch Pattern (0 Deltas)", "Plain Arch Pattern"));
                                ddl.Items.Add(new ListItem("Loop Pattern (Single Recurving Delta)", "Loop Pattern"));
                                ddl.Items.Add(new ListItem("Whorl Pattern (Two Diverging Deltas)", "Whorl Pattern"));
                                break;

                            case 2: // Window Glass Shards
                                ddl.Items.Add(new ListItem("Thermal Heat Stress Fracture", "Thermal Heat Stress Fracture"));
                                ddl.Items.Add(new ListItem("Concentric Impact Fracture", "Concentric Impact Fracture"));
                                ddl.Items.Add(new ListItem("Forced Glass Fracture (Reverse 3R Rule)", "Forced Glass Fracture"));
                                break;

                            case 3: // Floor Bloodstain
                                ddl.Items.Add(new ListItem("Passive Floor Drip (Low-Velocity 90°)", "Passive Floor Drip"));
                                ddl.Items.Add(new ListItem("Medium-Velocity Blunt Force Spatter", "Medium-Velocity Spatter"));
                                ddl.Items.Add(new ListItem("High-Velocity Impact Spatter", "High-Velocity Spatter"));
                                break;

                            default:
                                ddl.Items.Add(new ListItem("Loop Pattern", "Loop Pattern"));
                                ddl.Items.Add(new ListItem("Whorl Pattern", "Whorl Pattern"));
                                ddl.Items.Add(new ListItem("Arch Pattern", "Arch Pattern"));
                                ddl.Items.Add(new ListItem("Forced Glass Fracture", "Forced Glass Fracture"));
                                ddl.Items.Add(new ListItem("Passive Floor Drip", "Passive Floor Drip"));
                                break;
                        }

                        ListItem match = ddl.Items.FindByValue(currentGuess);
                        if (match != null)
                        {
                            ddl.ClearSelection();
                            match.Selected = true;
                        }
                    }
            }
        }

        private void ShowMessage(string msg, string type)
        {
            lblActionMessage.Text = "<span class=\"a-ico\">" + (type == "success" ? "&#10003;" : "!") + "</span><div>" + msg + "</div>";
            lblActionMessage.CssClass = "alert show" + (type == "success" ? " ok" : "");
            lblActionMessage.Visible = true;
        }

        /// <summary>
        /// Returns forensic lab examination findings text based on EvidenceID
        /// </summary>
        public string GetLabFindings(string evidenceId)
        {
            switch(evidenceId)
            {
                case "1":
                    return "Latent print developed via cyanoacrylate fuming. Ridge pattern shows recurving morphology with single delta on right margin, consistent with Ulnar Loop formation.";

                case "2":
                    return "Radial fracture fragments analyzed. Microscopic cross-section reveals conchoidal Wallner stress ribs forming 90° right angles on interior face. 3R rule indicates force applied from INSIDE, not outside.";

                case "3":
                    return "Passive floor droplets measured 12mm × 12mm (W/L = 1.0). Circular geometry with uniform scalloped edges and no directional tail. Pattern consistent with low-velocity perpendicular drip from stationary forearm wound.";

                default:
                    return "Forensic examination pending...";
            }
        }
    }
}
