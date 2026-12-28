<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="ConferenceRegistration.Default" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Регистрация на конференцию</title>
    <link href="Style.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="card-container">
            <!-- ЛЕВАЯ КАРТОЧКА: Форма -->
            <div class="card" style="min-width: 450px;">
                <h2>Регистрация</h2>

                <!-- Блок для общей сводки ошибок (ValidationSummary) -->
                <asp:ValidationSummary ID="ValidationSummary1" runat="server" 
                    ForeColor="Red" HeaderText="Пожалуйста, исправьте ошибки:" 
                    DisplayMode="BulletList" />

                <div class="form-group">
                    <label>Имя</label>
                    <asp:TextBox ID="txtFirstName" runat="server" CssClass="form-control" placeholder="Имя"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" 
                        ControlToValidate="txtFirstName" ErrorMessage="Имя обязательно" 
                        ForeColor="Red" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label>Фамилия</label>
                    <asp:TextBox ID="txtLastName" runat="server" CssClass="form-control" placeholder="Фамилия"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Почта</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="Email"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" 
                        ControlToValidate="txtEmail" ErrorMessage="Email обязателен" 
                        ForeColor="Red" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" 
                        ControlToValidate="txtEmail" ErrorMessage="Некорректный формат Email" 
                        ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" 
                        ForeColor="Red" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label>Возраст</label>
                    <asp:TextBox ID="txtAge" runat="server" CssClass="form-control" placeholder="Возраст"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvAge" runat="server" 
                        ControlToValidate="txtAge" ErrorMessage="Возраст обязателен" 
                        ForeColor="Red" Display="Dynamic" />
                    <asp:RangeValidator ID="rvAge" runat="server" 
                        ControlToValidate="txtAge" ErrorMessage="Возраст должен быть от 16 до 99" 
                        MinimumValue="16" MaximumValue="99" Type="Integer" 
                        ForeColor="Red" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label>Направления доклада</label>
                    <asp:DropDownList ID="ddlDirection" runat="server" CssClass="form-control" onchange="updatePrice()">
                        <asp:ListItem Text="-- Выберите --" Value="" />
                        <asp:ListItem Text="Web-разработка" Value="Web" />
                        <asp:ListItem Text="Мобильная разработка" Value="Mobile" />
                        <asp:ListItem Text="Искусственный интеллект" Value="AI" />
                        <asp:ListItem Text="Кибербезопасность" Value="Security" />
                    </asp:DropDownList>
                </div>

                <div class="form-group">
                    <label>Формат участия</label><br />
                    <asp:RadioButtonList ID="rblFormat" runat="server" RepeatDirection="Horizontal" onchange="updatePrice()">
                        <asp:ListItem Text="Очно" Value="Offline" Selected="True" />
                        <asp:ListItem Text="Онлайн" Value="Online" />
                    </asp:RadioButtonList>
                </div>

                <div class="form-group">
                    <label>Стоимость взноса составит</label>
                    <div style="font-size: 24px; font-weight: bold; text-align: center; margin: 10px 0;">
                        <asp:Label ID="lblPrice" runat="server" Text="23 Б"></asp:Label>
                    </div>
                </div>

                <div class="form-group">
                    <asp:CheckBox ID="chkConsent" runat="server" Text="Согласие на обработку данных" />
                    <asp:CustomValidator ID="cvConsent" runat="server" 
                        ErrorMessage="Необходимо согласие на обработку данных" 
                        OnServerValidate="cvConsent_ServerValidate" 
                        ForeColor="Red" Display="Dynamic" />
                </div>

                <asp:Button ID="btnRegister" runat="server" Text="Зарегистрироваться" 
                    CssClass="btn-submit" OnClick="btnRegister_Click" />

                <asp:Label ID="lblMessage" runat="server" ForeColor="Green" Font-Bold="true" />
            </div>

            <!-- ПРАВАЯ КАРТОЧКА: Список участников -->
            <div class="card">
                <h2>Присоединись к числу участников</h2>
                <asp:GridView ID="gvParticipants" runat="server" AutoGenerateColumns="False" 
                    CssClass="table" Width="100%" CellPadding="8" GridLines="None">
                    <HeaderStyle BackColor="#f0f0f0" Font-Bold="True" />
                    <Columns>
                        <asp:BoundField DataField="FirstName" HeaderText="Имя" />
                        <asp:BoundField DataField="LastName" HeaderText="Фамилия" />
                        <asp:BoundField DataField="Email" HeaderText="Email" />
                        <asp:BoundField DataField="Age" HeaderText="Возраст" />
                        <asp:BoundField DataField="Direction" HeaderText="Направление" />
                        <asp:BoundField DataField="Format" HeaderText="Формат" />
                    </Columns>
                </asp:GridView>
                <asp:Label ID="lblNoParticipants" runat="server" Text="Пока нет зарегистрированных участников." ForeColor="Gray" />
            </div>
        </div>

        <script type="text/javascript">
    function updatePrice() {
        var direction = document.getElementById('<%= ddlDirection.ClientID %>').value;
        var formatRadio = document.querySelector('input[name="<%= rblFormat.ClientID %>"]:checked');
        var format = formatRadio ? formatRadio.value : 'Offline';

        var price = 23; 

        if (direction === 'Mobile') price += 5;
        else if (direction === 'AI') price += 10;
        else if (direction === 'Security') price += 7;
        // Для 'Web' надбавки нет

        if (format === 'Offline') price += 15;

        // Обновляем текст на странице
        document.getElementById('<%= lblPrice.ClientID %>').innerText = price + ' Б';
    }
</script>
    </form>
</body>
</html>