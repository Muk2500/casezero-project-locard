using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace ProjectLocard
{
    public partial class Lesson : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string customId = Request.QueryString["customId"];
                if (!string.IsNullOrEmpty(customId) && int.TryParse(customId, out int lessonId))
                {
                    LoadCustomLesson(lessonId);
                }
                else
                {
                    string unitParam = Request.QueryString["unit"];
                    string currentUnit = !string.IsNullOrEmpty(unitParam)
                        ? unitParam.Trim().ToLowerInvariant()
                        : "dactyloscopy";

                    LoadUnitContent(currentUnit);
                }
            }
        }

        private void LoadCustomLesson(int lessonId)
        {
            pnlDactyloscopy.Visible = false;
            pnlSerology.Visible = false;
            pnlTrace.Visible = false;
            pnlUnitBallistics.Visible = false;
            pnlCustomLesson.Visible = false;
            pnlInstructorNotes.Visible = false;

            lnkUnit1Top.CssClass = "btn sm ghost";
            lnkUnit2Top.CssClass = "btn sm ghost";
            lnkUnit3Top.CssClass = "btn sm ghost";
            lnkUnit4Top.CssClass = "btn sm ghost";
            lnkPrevLesson.Visible = false;
            lnkNextLesson.Visible = false;

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = @"
                        SELECT LessonID, UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder 
                        FROM AcademyLessons 
                        WHERE LessonID = @LessonID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@LessonID", lessonId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                pnlCustomLesson.Visible = true;

                                string unitCode = reader["UnitCode"].ToString();
                                string title = reader["Title"].ToString();
                                string summary = reader["Summary"].ToString();
                                string contentText = reader["ContentText"].ToString();
                                string imageUrl = reader["ImageUrl"] != DBNull.Value ? reader["ImageUrl"].ToString() : "";
                                int displayOrder = Convert.ToInt32(reader["DisplayOrder"]);

                                lblUnitHeading.InnerText = title;
                                lblUnitLede.InnerText = summary;
                                Title = title;

                                lblCustomUnitStamp.InnerText = $"UNIT {displayOrder}: {unitCode}";
                                lblCustomTitle.InnerText = title;
                                lblCustomSub.InnerHtml = $"CURRICULUM SPECIFICATION - {Server.HtmlEncode(unitCode)} DOCTRINE";
                                lblCustomSummary.InnerText = summary;

            // Render plain text line breaks safely
            litCustomContent.Text = Server.HtmlEncode(contentText).Replace("\r\n", "<br />").Replace("\n", "<br />");

                                if (!string.IsNullOrWhiteSpace(imageUrl))
                                {
                                    pnlFigure.Visible = true;
                                    imgCustomLesson.ImageUrl = imageUrl;
                                    lblCustomFigCaption.InnerText = $"Figure - {title}";
                                }
                                else
                                {
                                    pnlFigure.Visible = false;
                                }

                                return;
                            }
                        }
                    }
                }

                LoadUnitContent("dactyloscopy");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                LoadUnitContent("dactyloscopy");
            }
        }

        private void LoadUnitContent(string unit)
        {
            pnlDactyloscopy.Visible = false;
            pnlSerology.Visible = false;
            pnlTrace.Visible = false;
            pnlUnitBallistics.Visible = false;
            pnlCustomLesson.Visible = false;
            pnlInstructorNotes.Visible = false;

            lnkUnit1Top.CssClass = "btn sm ghost";
            lnkUnit2Top.CssClass = "btn sm ghost";
            lnkUnit3Top.CssClass = "btn sm ghost";
            lnkUnit4Top.CssClass = "btn sm ghost";

            string dbUnitCode = "DACTYLOSCOPY";
            string fallbackHeading = "Unit 01: Dactyloscopy & Friction Ridge Identification";
            string fallbackLede = "Friction ridge morphogenesis, Delta & Core taxonomy, Henry classification rules, and chemical latent visualization protocols.";
            string fallbackTitle = "Unit 01: Dactyloscopy";

            switch (unit)
            {
                case "serology":
                case "bpa":
                    pnlSerology.Visible = true;
                    dbUnitCode = "SEROLOGY";
                    fallbackHeading = "Unit 02: Forensic Serology & Bloodstain Pattern Analysis (BPA)";
                    fallbackLede = "Quantitative trajectory physics, trigonometric impact angle computation sin(theta) = Width/Length, 3D point-of-origin convergence, and spatter dynamics.";
                    fallbackTitle = "Unit 02: Serology & BPA";
                    lnkUnit2Top.CssClass = "btn sm marker";

                    lnkPrevLesson.Visible = true;
                    lnkPrevLesson.Text = "&lt;- UNIT 01 (DACTYLOSCOPY)";
                    lnkPrevLesson.NavigateUrl = "~/Lesson.aspx?unit=dactyloscopy";
                    lnkNextLesson.Visible = true;
                    lnkNextLesson.Text = "NEXT: UNIT 03 (TRACE) -&gt;";
                    lnkNextLesson.NavigateUrl = "~/Lesson.aspx?unit=trace";
                    break;

                case "trace":
                case "glass":
                    pnlTrace.Visible = true;
                    dbUnitCode = "TRACE";
                    fallbackHeading = "Unit 03: Forensic Trace Evidence & Glass Fracture Mechanics";
                    fallbackLede = "Glass fracture patterns, the 3R Rule, fracture-sequence interpretation, and evidence documentation.";
                    fallbackTitle = "Unit 03: Trace Evidence";
                    lnkUnit3Top.CssClass = "btn sm marker";

                    lnkPrevLesson.Visible = true;
                    lnkPrevLesson.Text = "&lt;- UNIT 02 (SEROLOGY)";
                    lnkPrevLesson.NavigateUrl = "~/Lesson.aspx?unit=serology";
                    lnkNextLesson.Visible = true;
                    lnkNextLesson.Text = "NEXT: UNIT 04 (BALLISTICS) -&gt;";
                    lnkNextLesson.NavigateUrl = "~/Lesson.aspx?unit=ballistics";
                    break;

                case "ballistics":
                case "firearms":
                    pnlUnitBallistics.Visible = true;
                    dbUnitCode = "BALLISTICS";
                    fallbackHeading = "Unit 04: Forensic Ballistics & Striation Matching";
                    fallbackLede = "Firearm mechanics, internal/external ballistics, striation rifling impressions, and comparative microscopic identification.";
                    fallbackTitle = "Unit 04: Forensic Ballistics";
                    lnkUnit4Top.CssClass = "btn sm marker";

                    lnkPrevLesson.Visible = true;
                    lnkPrevLesson.Text = "&lt;- UNIT 03 (TRACE)";
                    lnkPrevLesson.NavigateUrl = "~/Lesson.aspx?unit=trace";
                    lnkNextLesson.Visible = true;
                    lnkNextLesson.Text = "TAKE GATEWAY QUIZ -&gt;";
                    lnkNextLesson.NavigateUrl = "~/Academy.aspx#quiz";
                    break;

                case "dactyloscopy":
                case "fingerprints":
                default:
                    pnlDactyloscopy.Visible = true;
                    dbUnitCode = "DACTYLOSCOPY";
                    fallbackHeading = "Unit 01: Dactyloscopy & Friction Ridge Identification";
                    fallbackLede = "Friction ridge morphogenesis, Delta & Core taxonomy, Henry classification rules, and chemical latent visualization protocols.";
                    fallbackTitle = "Unit 01: Dactyloscopy";
                    lnkUnit1Top.CssClass = "btn sm marker";

                    lnkPrevLesson.Visible = false;
                    lnkNextLesson.Visible = true;
                    lnkNextLesson.Text = "NEXT: UNIT 02 (SEROLOGY) -&gt;";
                    lnkNextLesson.NavigateUrl = "~/Lesson.aspx?unit=serology";
                    break;
            }

            lblUnitHeading.InnerText = fallbackHeading;
            lblUnitLede.InnerText = fallbackLede;
            Title = fallbackTitle;

            string connStr = ConfigurationManager.ConnectionStrings["ProjectLocardDB"].ConnectionString;
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = "SELECT Title, Summary, ContentText FROM AcademyLessons WHERE UnitCode = @UnitCode;";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UnitCode", dbUnitCode);
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string dbTitle = reader["Title"] != DBNull.Value ? reader["Title"].ToString() : null;
                                string dbSummary = reader["Summary"] != DBNull.Value ? reader["Summary"].ToString() : null;
                                string dbContent = reader["ContentText"] != DBNull.Value ? reader["ContentText"].ToString() : null;

                                if (!string.IsNullOrWhiteSpace(dbTitle))
                                {
                                    lblUnitHeading.InnerText = dbTitle;
                                    Title = dbTitle;
                                }
                                if (!string.IsNullOrWhiteSpace(dbSummary))
                                {
                                    lblUnitLede.InnerText = dbSummary;
                                }
                                if (!string.IsNullOrWhiteSpace(dbContent))
                                {
                                    pnlInstructorNotes.Visible = true;
                                    litInstructorNotes.Text = Server.HtmlEncode(dbContent).Replace("\r\n", "<br />").Replace("\n", "<br />");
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
