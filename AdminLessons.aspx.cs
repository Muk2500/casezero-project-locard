using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ProjectLocard
{
    public partial class AdminLessons : Page
    {
        private string ConnStr => ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserType"] == null || !Session["UserType"].ToString().Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx?auth_required=admin");
                return;
            }

            if (!IsPostBack)
            {
                BindLessonsGrid();
            }
        }

        private void BindLessonsGrid()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();
                    string query = @"
                        SELECT LessonID, UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated 
                        FROM AcademyLessons 
                        ORDER BY DisplayOrder ASC, LessonID ASC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvLessons.DataSource = dt;
                        gvLessons.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to load curriculum lessons. Please try again.", "warn");
            }
        }

        protected void btnSaveLesson_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string unitCode = txtUnitCode.Text.Trim();
            string title = txtTitle.Text.Trim();
            string summary = txtSummary.Text.Trim();
            string contentText = txtContentText.Text.Trim();
            string imageUrl = string.IsNullOrWhiteSpace(txtImageUrl.Text) ? null : txtImageUrl.Text.Trim();
            int displayOrder = int.TryParse(txtDisplayOrder.Text.Trim(), out int ord) ? ord : 1;

            bool isEditing = !string.IsNullOrEmpty(hfLessonID.Value);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();

                    if (isEditing)
                    {
                        int lessonId = Convert.ToInt32(hfLessonID.Value);
                        string updateQuery = @"
                            UPDATE AcademyLessons
                            SET UnitCode = @UnitCode,
                                Title = @Title,
                                Summary = @Summary,
                                ContentText = @ContentText,
                                ImageUrl = @ImageUrl,
                                DisplayOrder = @DisplayOrder
                            WHERE LessonID = @LessonID";

                        using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@UnitCode", unitCode);
                            cmd.Parameters.AddWithValue("@Title", title);
                            cmd.Parameters.AddWithValue("@Summary", summary);
                            cmd.Parameters.AddWithValue("@ContentText", contentText);
                            cmd.Parameters.AddWithValue("@ImageUrl", (object)imageUrl ?? DBNull.Value);
                            cmd.Parameters.AddWithValue("@DisplayOrder", displayOrder);
                            cmd.Parameters.AddWithValue("@LessonID", lessonId);

                            cmd.ExecuteNonQuery();
                        }

                        ShowAlert($"&#10003; Lesson module '{title}' updated successfully.", "ok");
                    }
                    else
                    {
                        string insertQuery = @"
                            INSERT INTO AcademyLessons (UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated)
                            VALUES (@UnitCode, @Title, @Summary, @ContentText, @ImageUrl, @DisplayOrder, GETDATE())";

                        using (SqlCommand cmd = new SqlCommand(insertQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@UnitCode", unitCode);
                            cmd.Parameters.AddWithValue("@Title", title);
                            cmd.Parameters.AddWithValue("@Summary", summary);
                            cmd.Parameters.AddWithValue("@ContentText", contentText);
                            cmd.Parameters.AddWithValue("@ImageUrl", (object)imageUrl ?? DBNull.Value);
                            cmd.Parameters.AddWithValue("@DisplayOrder", displayOrder);

                            cmd.ExecuteNonQuery();
                        }

                        ShowAlert($"&#10003; New lesson module '{title}' published to Academy curriculum.", "ok");
                    }
                }

                ResetForm(clearAlert: false);
                BindLessonsGrid();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to save lesson module. Please try again.", "warn");
            }
        }

        protected void gvLessons_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditLesson")
            {
                int lessonId = Convert.ToInt32(e.CommandArgument);
                LoadLessonForEdit(lessonId);
            }
            else if (e.CommandName == "DeleteLesson")
            {
                int lessonId = Convert.ToInt32(e.CommandArgument);
                DeleteLesson(lessonId);
            }
        }

        private void LoadLessonForEdit(int lessonId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();
                    string query = "SELECT LessonID, UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder FROM AcademyLessons WHERE LessonID = @LessonID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@LessonID", lessonId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                hfLessonID.Value = reader["LessonID"].ToString();
                                txtUnitCode.Text = reader["UnitCode"].ToString();
                                txtTitle.Text = reader["Title"].ToString();
                                txtSummary.Text = reader["Summary"].ToString();
                                txtContentText.Text = reader["ContentText"].ToString();
                                txtImageUrl.Text = reader["ImageUrl"] != DBNull.Value ? reader["ImageUrl"].ToString() : "";
                                txtDisplayOrder.Text = reader["DisplayOrder"].ToString();

                                if (lblFormTitle != null) lblFormTitle.Text = "Edit Curriculum Lesson";
                                formSub.InnerText = $"Modifying Lesson #{lessonId} - Master Syllabus";
                                btnSaveLesson.Text = "UPDATE LESSON ->";
                                btnCancelLesson.Visible = true;
                                btnClear.Visible = false;

                                ShowAlert($"Loaded module '{txtTitle.Text}' for modification.", "show");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to load lesson for editing. Please try again.", "warn");
            }
        }

        private void DeleteLesson(int lessonId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnStr))
                {
                    conn.Open();
                    string query = "DELETE FROM AcademyLessons WHERE LessonID = @LessonID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@LessonID", lessonId);
                        cmd.ExecuteNonQuery();
                    }
                }

                ShowAlert("Lesson module permanently dismissed from the active curriculum.", "ok");
                ResetForm(clearAlert: false);
                BindLessonsGrid();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowAlert("Failed to delete lesson module. Please try again.", "warn");
            }
        }

        protected void btnCancelLesson_Click(object sender, EventArgs e)
        {
            ResetForm(clearAlert: true);
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ResetForm(clearAlert: true);
        }


        private void ResetForm(bool clearAlert = false)
        {
            hfLessonID.Value = "";
            txtUnitCode.Text = "";
            txtTitle.Text = "";
            txtSummary.Text = "";
            txtContentText.Text = "";
            txtImageUrl.Text = "";
            txtDisplayOrder.Text = "4";

            if (lblFormTitle != null) lblFormTitle.Text = "Author Curriculum Lesson";
            formSub.InnerText = "LESSON AUTHORING - ACADEMY MASTER SYLLABUS";
            btnSaveLesson.Text = "PUBLISH LESSON ->";
            btnCancelLesson.Visible = false;
            btnClear.Visible = true;
            if (clearAlert)
            {
                lblAlert.Visible = false;
            }
        }

        private void ShowAlert(string msg, string type)
        {
            lblAlert.Text = msg;
            lblAlert.CssClass = type == "ok" ? "alert ok show" : "alert show";
            lblAlert.Visible = true;
        }
    }
}
