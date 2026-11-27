using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadModuleCount();

                if (Session["UserID"] != null)
                {
                    lnkHeroSecondary.Text = "CONTINUE INVESTIGATION &rarr;";
                    lnkHeroSecondary.NavigateUrl = "~/Academy.aspx";
                }
            }
        }

        private void LoadModuleCount()
        {
            try
            {
                string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"]?.ConnectionString;
                if (!string.IsNullOrEmpty(connStr))
                {
                    using (SqlConnection conn = new SqlConnection(connStr))
                    {
                        conn.Open();
                        string sql = "SELECT COUNT(*) FROM AcademyLessons";
                        using (SqlCommand cmd = new SqlCommand(sql, conn))
                        {
                            object result = cmd.ExecuteScalar();
                            if (result != null && result != DBNull.Value)
                            {
                                int count = Convert.ToInt32(result);
                                lblModuleCount.Text = count.ToString("D2");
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
}
