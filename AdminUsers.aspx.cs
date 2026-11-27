using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ProjectLocard
{
    public partial class AdminUsers : Page
    {
        private string ConnStr => ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserType"] == null || !Session["UserType"].ToString().Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadMetricsAndRoster();
            }
        }

        private void LoadMetricsAndRoster()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();

                    string metricSql = @"
                        SELECT 
                            (SELECT COUNT(*) FROM Users WHERE Role <> 'Admin') AS CadetCount,
                            (SELECT COUNT(*) FROM Users WHERE Role = 'Admin') AS AdminCount,
                            (SELECT COUNT(*) FROM CaseSubmissions) AS SubCount,
                            (SELECT ISNULL(AVG(Score), 0) FROM CaseSubmissions) AS AvgScore;";

                    using (SqlCommand cmd = new SqlCommand(metricSql, conn))
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            lblTotalCadets.InnerText = r["CadetCount"].ToString();
                            lblTotalAdmins.InnerText = r["AdminCount"].ToString();
                            lblTotalSubmissions.InnerText = r["SubCount"].ToString();
                            lblAvgScore.InnerText = r["AvgScore"].ToString() + "%";
                        }
                    }

                    string rosterSql = @"
                        SELECT 
                            u.UserID, 
                            u.Username, 
                            ISNULL(u.Email, 'cadet@locard.apu.edu') AS Email, 
                            u.Role, 
                            ISNULL(u.TotalScore, 0) AS TotalScore,
                            COUNT(cs.SubmissionID) AS SubmissionCount,
                            MAX(cs.Score) AS BestScore
                        FROM Users u
                        LEFT JOIN CaseSubmissions cs ON u.UserID = cs.UserID
                        GROUP BY u.UserID, u.Username, u.Email, u.Role, u.TotalScore
                        ORDER BY 
                            CASE WHEN u.Role = 'Admin' THEN 0 ELSE 1 END,
                            u.TotalScore DESC, 
                            u.UserID ASC;";

                    using (SqlDataAdapter da = new SqlDataAdapter(rosterSql, conn))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvUsers.DataSource = dt;
                        gvUsers.DataBind();
                    }

                    string subSql = @"
                        SELECT TOP 25
                            cs.SubmissionID,
                            u.Username,
                            ISNULL(c.Title, 'Case #01: Forensic Simulation') AS CaseTitle,
                            ISNULL(cs.AccusedSuspect, 'Unspecified') AS AccusedSuspect,
                            cs.Score,
                            ISNULL(cs.FinalVerdict, 'Scored') AS FinalVerdict,
                            CONVERT(VARCHAR(16), cs.DateSubmitted, 120) AS DateFormatted
                        FROM CaseSubmissions cs
                        JOIN Users u ON cs.UserID = u.UserID
                        LEFT JOIN Cases c ON cs.CaseID = c.CaseID
                        ORDER BY cs.DateSubmitted DESC;";

                    using (SqlDataAdapter da2 = new SqlDataAdapter(subSql, conn))
                    {
                        DataTable dt2 = new DataTable();
                        da2.Fill(dt2);
                        gvSubmissions.DataSource = dt2;
                        gvSubmissions.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to load user roster or metrics. Please try again.", false);
            }
        }

        protected void btnSaveUser_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;
            string role = ddlRole.SelectedValue;
            bool isEdit = !string.IsNullOrEmpty(hfEditUserID.Value);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();

                    if (!isEdit)
                    {
                        if (string.IsNullOrWhiteSpace(txtPassword.Text.Trim()))
                        {
                            ShowAlert("Password is required when enlisting a new operative.", false);
                            return;
                        }

                        string checkSql = "SELECT COUNT(*) FROM Users WHERE Username = @Username";
                        using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                        {
                            checkCmd.Parameters.AddWithValue("@Username", username);
                            int count = (int)checkCmd.ExecuteScalar();
                            if (count > 0)
                            {
                                ShowAlert($"Personnel handle '{username}' already exists. Choose a unique username.", false);
                                return;
                            }
                        }

                        string insertSql = @"
                            INSERT INTO Users (Username, PasswordHash, Role, UserType, Email, TotalScore)
                            VALUES (@Username, @PasswordHash, @Role, @Role, @Email, 0)";

                        using (SqlCommand insertCmd = new SqlCommand(insertSql, conn))
                        {
                            insertCmd.Parameters.AddWithValue("@Username", username);
                            insertCmd.Parameters.AddWithValue("@PasswordHash", SecurityHelper.ComputeSha256(password));
                            insertCmd.Parameters.AddWithValue("@Role", role);
                            insertCmd.Parameters.AddWithValue("@Email", email);
                            insertCmd.ExecuteNonQuery();
                        }

                        ShowAlert($"Personnel '{username}' successfully enlisted as [{role}].", true);
                    }
                    else
                    {
                        int editUserId = Convert.ToInt32(hfEditUserID.Value);

                        string checkSql = "SELECT COUNT(*) FROM Users WHERE Username = @Username AND UserID <> @UserID";
                        using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                        {
                            checkCmd.Parameters.AddWithValue("@Username", username);
                            checkCmd.Parameters.AddWithValue("@UserID", editUserId);
                            int count = (int)checkCmd.ExecuteScalar();
                            if (count > 0)
                            {
                                ShowAlert($"Username '{username}' is already in use by another user.", false);
                                return;
                            }
                        }

                        int currentUserId = Convert.ToInt32(Session["UserID"]);
                        if (editUserId == currentUserId && role != "Admin")
                        {
                            ShowAlert("Self-demotion prohibited: cannot remove your own administrative privileges.", false);
                            return;
                        }

                        string updateSql;
                        if (!string.IsNullOrWhiteSpace(password))
                        {
                            updateSql = @"
                                UPDATE Users 
                                SET Username = @Username, Email = @Email, Role = @Role, UserType = @Role, PasswordHash = @PasswordHash
                                WHERE UserID = @UserID";
                        }
                        else
                        {
                            updateSql = @"
                                UPDATE Users 
                                SET Username = @Username, Email = @Email, Role = @Role, UserType = @Role
                                WHERE UserID = @UserID";
                        }

                        using (SqlCommand updateCmd = new SqlCommand(updateSql, conn))
                        {
                            updateCmd.Parameters.AddWithValue("@Username", username);
                            updateCmd.Parameters.AddWithValue("@Email", email);
                            updateCmd.Parameters.AddWithValue("@Role", role);
                            updateCmd.Parameters.AddWithValue("@UserID", editUserId);
                            if (!string.IsNullOrWhiteSpace(password))
                            {
                                updateCmd.Parameters.AddWithValue("@PasswordHash", SecurityHelper.ComputeSha256(password));
                            }
                            updateCmd.ExecuteNonQuery();
                        }

                        if (editUserId == currentUserId)
                        {
                            Session["Username"] = username;
                            Session["UserType"] = role;
                        }

                        ShowAlert($"Personnel dossier '{username}' successfully updated.", true);
                    }
                }

                ResetUserForm(clearAlert: false);
                LoadMetricsAndRoster();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to save personnel dossier. Please try again.", false);
            }
        }

        protected void btnClearUser_Click(object sender, EventArgs e)
        {
            ResetUserForm(clearAlert: true);
        }

        protected void btnCancelUser_Click(object sender, EventArgs e)
        {
            ResetUserForm(clearAlert: true);
        }

        private void ResetUserForm(bool clearAlert = false)
        {
            hfEditUserID.Value = "";
            txtUsername.Text = "";
            txtEmail.Text = "";
            txtPassword.Text = "";
            ddlRole.SelectedIndex = 0;
            if (lblFormTitle != null) lblFormTitle.Text = "Enlist Personnel";
            formSub.InnerText = "PERSONNEL DOSSIER & CREDENTIAL MANAGEMENT";
            btnSaveUser.Text = "ENLIST PERSONNEL ->";
            btnCancelUser.Visible = false;
            btnClearUser.Visible = true;
            lblPassHint.InnerText = "(Required for new accounts)";
            lblPasswordHelp.Text = "Enter a secure temporary passcode for this operative.";
            if (clearAlert)
            {
                lblAlert.Visible = false;
            }
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int targetUserId = Convert.ToInt32(e.CommandArgument);
            int currentUserId = Convert.ToInt32(Session["UserID"]);

            if (e.CommandName == "EditUser")
            {
                try
                {
                    using (SqlConnection conn = new SqlConnection(ConnStr))
                    {
                        conn.Open();
                        string query = "SELECT UserID, Username, Email, Role FROM Users WHERE UserID = @UserID";
                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.AddWithValue("@UserID", targetUserId);
                            using (SqlDataReader r = cmd.ExecuteReader())
                            {
                                if (r.Read())
                                {
                                    hfEditUserID.Value = r["UserID"].ToString();
                                    txtUsername.Text = r["Username"].ToString();
                                    txtEmail.Text = r["Email"].ToString();
                                    txtPassword.Text = "";
                                    ddlRole.SelectedValue = r["Role"].ToString();
                                    if (lblFormTitle != null) lblFormTitle.Text = "Edit Personnel: " + txtUsername.Text;
                                    formSub.InnerText = "UPDATE PERSONNEL CREDENTIALS & PERMISSIONS";
                                    btnSaveUser.Text = "UPDATE PERSONNEL ->";
                                    btnCancelUser.Visible = true;
                                    btnClearUser.Visible = false;
                                    lblPassHint.InnerText = "(Leave blank to keep current)";
                                    lblPasswordHelp.Text = "Leave blank to keep existing password unchanged.";
                                }
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine(ex);
                    ShowAlert("Failed to load user for edit. Please try again.", false);
                }
            }
            else if (e.CommandName == "DeleteUser")
            {
                if (targetUserId == currentUserId)
                {
                    ShowAlert("Self-deletion prohibited: you cannot delete your active administrative account.", false);
                    return;
                }

                try
                {
                    using (SqlConnection conn = new SqlConnection(ConnStr))
                    {
                        conn.Open();
                        using (SqlTransaction trans = conn.BeginTransaction())
                        {
                            try
                            {
                                using (SqlCommand cmdLogs = new SqlCommand("DELETE FROM TraineeEvidenceLog WHERE UserID = @UserID", conn, trans))
                                {
                                    cmdLogs.Parameters.AddWithValue("@UserID", targetUserId);
                                    cmdLogs.ExecuteNonQuery();
                                }

                                using (SqlCommand cmdSubs = new SqlCommand("DELETE FROM CaseSubmissions WHERE UserID = @UserID", conn, trans))
                                {
                                    cmdSubs.Parameters.AddWithValue("@UserID", targetUserId);
                                    cmdSubs.ExecuteNonQuery();
                                }

                                string deletedUser = "";
                                using (SqlCommand cmdUser = new SqlCommand("DELETE FROM Users OUTPUT DELETED.Username WHERE UserID = @UserID", conn, trans))
                                {
                                    cmdUser.Parameters.AddWithValue("@UserID", targetUserId);
                                    object res = cmdUser.ExecuteScalar();
                                    deletedUser = res != null ? res.ToString() : targetUserId.ToString();
                                }

                                trans.Commit();
                                ShowAlert($"Personnel record '{deletedUser}' and associated data permanently purged.", true);
                            }
                            catch (Exception ex)
                            {
                                System.Diagnostics.Debug.WriteLine(ex);
                                trans.Rollback();
                                ShowAlert("Failed to delete user record. Please try again.", false);
                            }
                        }
                    }

                    ResetUserForm();
                    LoadMetricsAndRoster();
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine(ex);
                    ShowAlert("Database error during deletion. Please try again.", false);
                }
            }
            else if (e.CommandName == "ToggleRole")
            {
                if (targetUserId == currentUserId)
                {
                    ShowAlert("Self-demotion prohibited: cannot modify your own administrative session.", false);
                    return;
                }

                try
                {
                    using (SqlConnection conn = new SqlConnection(ConnStr))
                    {
                        conn.Open();

                        string getRoleSql = "SELECT Role, Username FROM Users WHERE UserID = @UserID";
                        string role = "";
                        string username = "";
                        using (SqlCommand cmd = new SqlCommand(getRoleSql, conn))
                        {
                            cmd.Parameters.AddWithValue("@UserID", targetUserId);
                            using (SqlDataReader r = cmd.ExecuteReader())
                            {
                                if (r.Read())
                                {
                                    role = r["Role"].ToString();
                                    username = r["Username"].ToString();
                                }
                            }
                        }

                        string newRole = role.Equals("Admin", StringComparison.OrdinalIgnoreCase) ? "Trainee" : "Admin";

                        string updateSql = "UPDATE Users SET Role = @Role, UserType = @UserType WHERE UserID = @UserID";
                        using (SqlCommand updateCmd = new SqlCommand(updateSql, conn))
                        {
                            updateCmd.Parameters.AddWithValue("@Role", newRole);
                            updateCmd.Parameters.AddWithValue("@UserType", newRole);
                            updateCmd.Parameters.AddWithValue("@UserID", targetUserId);
                            updateCmd.ExecuteNonQuery();
                        }

                        ShowAlert($"Account '{username}' role toggled to [{newRole}]. Audit entry logged.", true);
                    }

                    LoadMetricsAndRoster();
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine(ex);
                    ShowAlert("Error updating user role. Please try again.", false);
                }
            }
        }

        public string GetScoreClass(object scoreObj)
        {
            if (scoreObj == null || scoreObj == DBNull.Value) return "mid";
            int score = Convert.ToInt32(scoreObj);
            if (score >= 80) return "good";
            if (score >= 50) return "mid";
            return "bad";
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            lblAlert.Text = message;
            lblAlert.CssClass = isSuccess ? "alert ok show" : "alert show";
            lblAlert.Visible = true;
        }
    }
}
