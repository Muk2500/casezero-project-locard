using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;
using System.Web;

namespace ProjectLocard
{
    public class Global : HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            InitializeDatabaseIfMissing();
        }

        /// <summary>
        /// Automatically initializes and seeds ProjectLocardDB on application start
        /// if the database or Users table does not exist on the target machine.
        /// </summary>
        private void InitializeDatabaseIfMissing()
        {
            try
            {
                bool usersTableExists = false;
                string targetConnStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"]?.ConnectionString;
                if (!string.IsNullOrEmpty(targetConnStr))
                {
                    using (SqlConnection targetConn = new SqlConnection(targetConnStr))
                    {
                        targetConn.Open();
                        using (SqlCommand tblCmd = new SqlCommand("SELECT COUNT(*) FROM sys.tables WHERE name = 'Users'", targetConn))
                        {
                            int tblCount = (int)tblCmd.ExecuteScalar();
                            usersTableExists = tblCount > 0;
                        }
                    }
                }

                // If database or primary table is missing, execute setup_database.sql automatically
                if (!usersTableExists)
                {
                    string scriptPath = Server.MapPath("~/setup_database.sql");
                    if (File.Exists(scriptPath))
                    {
                        string sqlText = File.ReadAllText(scriptPath);
                        string[] batches = Regex.Split(sqlText, @"(?m)^\s*GO\s*$", RegexOptions.IgnoreCase);

                        string masterConnStr = "Server=(localdb)\\MSSQLLocalDB;Database=master;Integrated Security=True;";
                        using (SqlConnection conn = new SqlConnection(masterConnStr))
                        {
                            conn.Open();
                            foreach (string batch in batches)
                            {
                                string trimmed = batch.Trim();
                                if (!string.IsNullOrWhiteSpace(trimmed))
                                {
                                    using (SqlCommand cmd = new SqlCommand(trimmed, conn))
                                    {
                                        cmd.CommandTimeout = 90;
                                        cmd.ExecuteNonQuery();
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
            }
        }
    }
}
