using System;
using System.Collections.Generic;
using System.Configuration;
using Npgsql;
using System.Web.UI.WebControls;

namespace ConferenceRegistration
{
    public partial class Default : System.Web.UI.Page
    {
        private string connString = ConfigurationManager.ConnectionStrings["ConferenceDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindParticipants();
            }
        }

        // Валидация чекбокса согласия
        protected void cvConsent_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = chkConsent.Checked;
        }

        // Обработчик кнопки "Зарегистрироваться"
        protected void btnRegister_Click(object sender, EventArgs e)
        {
            // 1. Проверяем, прошла ли страница валидацию
            if (!Page.IsValid)
                return;

            // базовая 23, очно +5
            decimal fee = 23;
            string direction = ddlDirection.SelectedValue;
            string format = rblFormat.SelectedValue;

            // Надбавки за направление
            if (direction == "Mobile") fee += 5;
            else if (direction == "AI") fee += 10;
            else if (direction == "Security") fee += 7;

            // Надбавка за формат
            if (format == "Offline") fee += 15;

            // 3. Сохраняем в базу данных PostgreSQL
            try
            {
                using (NpgsqlConnection conn = new NpgsqlConnection(connString))
                {
                    conn.Open();
                    string sql = @"INSERT INTO participants 
                        (first_name, last_name, email, age, direction, participation_format, fee) 
                        VALUES (@fn, @ln, @em, @age, @dir, @fmt, @fee)";
                    using (NpgsqlCommand cmd = new NpgsqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@fn", txtFirstName.Text.Trim());
                        cmd.Parameters.AddWithValue("@ln", txtLastName.Text.Trim());
                        cmd.Parameters.AddWithValue("@em", txtEmail.Text.Trim());
                        cmd.Parameters.AddWithValue("@age", int.Parse(txtAge.Text));
                        cmd.Parameters.AddWithValue("@dir", ddlDirection.SelectedItem.Text);
                        cmd.Parameters.AddWithValue("@fmt", rblFormat.SelectedItem.Text);
                        cmd.Parameters.AddWithValue("@fee", fee);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = System.Drawing.Color.Red;
                lblMessage.Text = "Ошибка БД: " + ex.Message;
                return;
            }

            // Дополнительно сохраняем в Session (по заданию)
            List<Participant> sessionList = Session["Participants"] as List<Participant> ?? new List<Participant>();
            sessionList.Add(new Participant
            {
                FirstName = txtFirstName.Text.Trim(),
                LastName = txtLastName.Text.Trim(),
                Email = txtEmail.Text.Trim(),
                Age = int.Parse(txtAge.Text),
                Direction = ddlDirection.SelectedItem.Text,
                Format = rblFormat.SelectedItem.Text
            });
            Session["Participants"] = sessionList;

            
            txtFirstName.Text = "";
            txtLastName.Text = "";
            txtEmail.Text = "";
            txtAge.Text = "";
            ddlDirection.SelectedIndex = 0;
            rblFormat.SelectedIndex = 0;
            chkConsent.Checked = false;

            lblMessage.ForeColor = System.Drawing.Color.Green;
            lblMessage.Text = "Регистрация прошла успешно!";
            BindParticipants();
        }

        // привязки данных к GridView (читает из БД)
        private void BindParticipants()
        {
            List<Participant> list = new List<Participant>();

            using (NpgsqlConnection conn = new NpgsqlConnection(connString))
            {
                conn.Open();
                string sql = "SELECT first_name, last_name, email, age, direction, participation_format FROM participants ORDER BY id DESC";
                using (NpgsqlCommand cmd = new NpgsqlCommand(sql, conn))
                using (NpgsqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new Participant
                        {
                            FirstName = reader.GetString(0),
                            LastName = reader.GetString(1),
                            Email = reader.GetString(2),
                            Age = reader.GetInt32(3),
                            Direction = reader.GetString(4),
                            Format = reader.GetString(5)
                        });
                    }
                }
            }

            if (list.Count > 0)
            {
                gvParticipants.DataSource = list;
                gvParticipants.DataBind();
                gvParticipants.Visible = true;
                lblNoParticipants.Visible = false;
            }
            else
            {
                gvParticipants.Visible = false;
                lblNoParticipants.Visible = true;
            }
        }

        public class Participant
        {
            public string FirstName { get; set; }
            public string LastName { get; set; }
            public string Email { get; set; }
            public int Age { get; set; }
            public string Direction { get; set; }
            public string Format { get; set; }
        }
    }
}