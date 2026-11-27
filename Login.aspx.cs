using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Request.QueryString["auth_required"] == "admin")
                {
                    lblError.Text = "Access Denied: Administrative credentials required to access the Chief Examiner console.";
                    lblError.Visible = true;
                }
                else if (Session["UserID"] != null)
                {
                    RedirectUserByRoleAndClearance();
                    return;
                }

                if (Request.QueryString["registered"] == "true")
                {
                    lblSuccess.Text = "Badge Registered. You may now sign in.";
                    lblSuccess.Visible = true;
                }

                if (Request.QueryString["auth_required"] == "quiz")
                {
                    lblError.Text = "Authentication Required: Please sign in or register to record your diagnostic score and unlock field simulations.";
                    lblError.Visible = true;
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                ShowError("Please enter both username and password.");
                return;
            }

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = "SELECT UserID, Username, PasswordHash, Role, ISNULL(QuizPassed, 0) AS QuizPassed FROM Users WHERE Username = @Username";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Username", username);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int userId = Convert.ToInt32(reader["UserID"]);
                                string storedHash = reader["PasswordHash"].ToString();
                                string role = reader["Role"].ToString();
                                bool quizPassed = Convert.ToBoolean(reader["QuizPassed"]);

                                string computedHash = SecurityHelper.ComputeSha256(password);

                                if (string.Equals(storedHash, computedHash, StringComparison.OrdinalIgnoreCase))
                                {
                                    Session.Clear();
                                    Session["UserID"] = userId;
                                    Session["Username"] = username;
                                    Session["UserType"] = role;
                                    Session["QuizPassed"] = quizPassed;

                                    RedirectUserByRoleAndClearance();
                                    return;
                                }
                            }
                        }
                    }
                }

                ShowError("Invalid username or password. Please try again.");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowError("Unable to establish database connection. Please try again later.");
            }
        }

        protected void btnDemoTrainee_Click(object sender, EventArgs e)
        {
            txtUsername.Text = "trainee1";
            txtPassword.Text = "pass123";
            btnLogin_Click(sender, e);
        }

        protected void btnDemoAdmin_Click(object sender, EventArgs e)
        {
            txtUsername.Text = "admin1";
            txtPassword.Text = "admin123";
            btnLogin_Click(sender, e);
        }

        private void RedirectUserByRoleAndClearance()
        {
            if (Session["UserType"] != null && Session["UserType"].ToString().Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/AdminLessons.aspx");
            }
            else if (Session["QuizPassed"] != null && (bool)Session["QuizPassed"])
            {
                Response.Redirect("~/CrimeScene.aspx");
            }
            else
            {
                Response.Redirect("~/Academy.aspx");
            }
        }

        private void ShowError(string msg)
        {
            lblError.Text = msg;
            lblError.Visible = true;
        }
    }
}
