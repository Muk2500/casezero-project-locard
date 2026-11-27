using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class Register : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserID"] != null)
                {
                    Response.Redirect("CrimeScene.aspx");
                }
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    string checkQuery = "SELECT COUNT(*) FROM Users WHERE Username = @Username";
                    using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@Username", username);
                        int count = (int)checkCmd.ExecuteScalar();

                        if (count > 0)
                        {
                            lblError.Text = "Badge handle '" + username + "' is already assigned. Please choose a different identifier.";
                            lblError.Visible = true;
                            return;
                        }
                    }

                    string insertQuery = @"
                        INSERT INTO Users (Username, PasswordHash, Role, UserType, Email, TotalScore) 
                        VALUES (@Username, @PasswordHash, 'Trainee', 'Trainee', @Email, 0)";

                    using (SqlCommand insertCmd = new SqlCommand(insertQuery, conn))
                    {
                        insertCmd.Parameters.AddWithValue("@Username", username);
                        insertCmd.Parameters.AddWithValue("@PasswordHash", SecurityHelper.ComputeSha256(password));
                        insertCmd.Parameters.AddWithValue("@Email", email);

                        insertCmd.ExecuteNonQuery();
                    }
                }

                Response.Redirect("Login.aspx?registered=true");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                lblError.Text = "An error occurred during account registration. Please try again.";
                lblError.Visible = true;
            }
        }
    }
}
