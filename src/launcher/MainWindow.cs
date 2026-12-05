using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Windows.Forms;

namespace SocorroBoot;

/// <summary>
/// Janela principal do launcher SOCORRO BOOT com tema escuro.
/// Inclui categorias de ferramentas, diagnóstico guiado por sintomas
/// e relatório do sistema.
/// </summary>
public sealed class MainWindow : Form
{
    private const string LegalNotice =
        "AVISO LEGAL: Use apenas em equipamentos de sua propriedade ou com autorização expressa do proprietário.";

    private readonly Catalog _catalog;
    private StatusStrip _statusStrip = null!;
    private ToolStripStatusLabel _statusLabel = null!;
    private Panel _toolsPanel = null!;
    private FlowLayoutPanel _toolsFlow = null!;
    private Panel _mainContent = null!;
    private Panel _menuPanel = null!;

    public MainWindow(Catalog catalog)
    {
        _catalog = catalog;

        Text = "SOCORRO BOOT — Toolkit de Recuperação Windows";
        Size = new Size(1024, 720);
        MinimumSize = new Size(800, 560);
        BackColor = Color.FromArgb(30, 30, 30);
        ForeColor = Color.White;
        Font = new Font("Segoe UI", 9F, FontStyle.Regular);

        BuildMenu();
        BuildToolsArea();
        BuildStatusBar();
        BuildFooter();

        ShowCategory(_catalog.Categories.FirstOrDefault() ?? new ToolCategory("Geral"));
        UpdateStatus("Pronto. Selecione uma categoria ou use o Diagnóstico Guiado.");
    }

    // ------------------------------------------------------------------ menu --
    private void BuildMenu()
    {
        _menuPanel = new Panel
        {
            Dock = DockStyle.Left,
            Width = 220,
            BackColor = Color.FromArgb(20, 20, 20),
            AutoScroll = true
        };

        var titleLabel = new Label
        {
            Text = "CATEGORIAS",
            Dock = DockStyle.Top,
            Height = 40,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.FromArgb(160, 160, 160),
            Font = new Font("Segoe UI", 10F, FontStyle.Bold),
            Padding = new Padding(12, 0, 0, 0)
        };
        _menuPanel.Controls.Add(titleLabel);

        foreach (var category in _catalog.Categories)
        {
            var btn = new Button
            {
                Text = category.Name,
                Dock = DockStyle.Top,
                Height = 44,
                TextAlign = ContentAlignment.MiddleLeft,
                ForeColor = Color.White,
                BackColor = Color.FromArgb(45, 45, 45),
                FlatStyle = FlatStyle.Flat,
                Font = new Font("Segoe UI", 9.5F, FontStyle.Regular),
                Padding = new Padding(12, 0, 0, 0),
                Cursor = Cursors.Hand,
                Tag = category
            };
            btn.FlatAppearance.BorderSize = 0;
            btn.FlatAppearance.MouseOverBackColor = Color.FromArgb(60, 60, 60);
            btn.FlatAppearance.MouseDownBackColor = Color.FromArgb(80, 80, 80);
            btn.Click += (_, _) => ShowCategory(category);
            _menuPanel.Controls.Add(btn);
        }

        // Separador
        var sep = new Panel { Dock = DockStyle.Top, Height = 1, BackColor = Color.FromArgb(45, 45, 45) };
        _menuPanel.Controls.Add(sep);

        // Diagnóstico guiado
        var diagBtn = new Button
        {
            Text = "Diagnóstico Guiado",
            Dock = DockStyle.Top,
            Height = 52,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.FromArgb(255, 215, 0),
            BackColor = Color.FromArgb(60, 60, 60),
            FlatStyle = FlatStyle.Flat,
            Font = new Font("Segoe UI", 10F, FontStyle.Bold),
            Padding = new Padding(12, 0, 0, 0),
            Cursor = Cursors.Hand
        };
        diagBtn.FlatAppearance.BorderSize = 0;
        diagBtn.FlatAppearance.MouseOverBackColor = Color.FromArgb(80, 80, 80);
        diagBtn.Click += (_, _) => ShowDiagnosisWizard();
        _menuPanel.Controls.Add(diagBtn);

        // Relatório do sistema
        var reportBtn = new Button
        {
            Text = "Relatório do Sistema",
            Dock = DockStyle.Top,
            Height = 44,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.White,
            BackColor = Color.FromArgb(45, 45, 45),
            FlatStyle = FlatStyle.Flat,
            Font = new Font("Segoe UI", 9.5F, FontStyle.Regular),
            Padding = new Padding(12, 0, 0, 0),
            Cursor = Cursors.Hand
        };
        reportBtn.FlatAppearance.BorderSize = 0;
        reportBtn.FlatAppearance.MouseOverBackColor = Color.FromArgb(60, 60, 60);
        reportBtn.Click += (_, _) => GenerateSystemReport();
        _menuPanel.Controls.Add(reportBtn);

        Controls.Add(_menuPanel);
    }

    // ------------------------------------------------------------ tools area --
    private void BuildToolsArea()
    {
        _mainContent = new Panel
        {
            Dock = DockStyle.Fill,
            BackColor = Color.FromArgb(30, 30, 30)
        };

        _toolsPanel = new Panel
        {
            Dock = DockStyle.Fill,
            BackColor = Color.FromArgb(30, 30, 30),
            AutoScroll = true,
            Padding = new Padding(16)
        };

        var toolsLabel = new Label
        {
            Text = "FERRAMENTAS",
            Dock = DockStyle.Top,
            Height = 32,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.FromArgb(160, 160, 160),
            Font = new Font("Segoe UI", 10F, FontStyle.Bold),
            Padding = new Padding(0, 0, 0, 8)
        };
        _toolsPanel.Controls.Add(toolsLabel);

        _toolsFlow = new FlowLayoutPanel
        {
            Dock = DockStyle.Fill,
            AutoScroll = true,
            BackColor = Color.FromArgb(30, 30, 30),
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false
        };
        _toolsPanel.Controls.Add(_toolsFlow);

        _mainContent.Controls.Add(_toolsPanel);
        Controls.Add(_mainContent);
    }

    private void BuildStatusBar()
    {
        _statusStrip = new StatusStrip
        {
            Dock = DockStyle.Bottom,
            BackColor = Color.FromArgb(20, 20, 20),
            ForeColor = Color.FromArgb(180, 180, 180),
            SizingGrip = false
        };

        _statusLabel = new ToolStripStatusLabel
        {
            Text = "Inicializando…",
            ForeColor = Color.FromArgb(180, 180, 180),
            Spring = true,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 9F, FontStyle.Regular)
        };
        _statusStrip.Items.Add(_statusLabel);
        Controls.Add(_statusStrip);
    }

    private void BuildFooter()
    {
        var footer = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 40,
            BackColor = Color.FromArgb(20, 20, 20),
            Padding = new Padding(12, 6, 12, 6)
        };

        var notice = new Label
        {
            Text = LegalNotice,
            Dock = DockStyle.Fill,
            ForeColor = Color.FromArgb(200, 80, 80),
            Font = new Font("Segoe UI", 8.5F, FontStyle.Bold),
            TextAlign = ContentAlignment.MiddleLeft
        };
        footer.Controls.Add(notice);
        Controls.Add(footer);
    }

    // ---------------------------------------------------- categoria / sintoma --
    private void ShowCategory(ToolCategory category)
    {
        _toolsFlow.Controls.Clear();

        var title = new Label
        {
            Text = category.Name,
            Dock = DockStyle.Top,
            Height = 32,
            ForeColor = Color.FromArgb(255, 215, 0),
            Font = new Font("Segoe UI", 12F, FontStyle.Bold),
            Padding = new Padding(0, 0, 0, 8)
        };
        _toolsFlow.Controls.Add(title);

        foreach (var tool in category.Tools)
        {
            _toolsFlow.Controls.Add(BuildToolRow(tool));
        }

        UpdateStatus($"Categoria: {category.Name} — {category.Tools.Count} ferramenta(s)");
    }

    private void ShowDiagnosisWizard()
    {
        _toolsFlow.Controls.Clear();

        var title = new Label
        {
            Text = "Diagnóstico Guiado",
            Dock = DockStyle.Top,
            Height = 40,
            ForeColor = Color.FromArgb(255, 215, 0),
            Font = new Font("Segoe UI", 14F, FontStyle.Bold),
            Padding = new Padding(0, 0, 0, 12)
        };
        _toolsFlow.Controls.Add(title);

        var intro = new Label
        {
            Text = "Selecione o sintoma que melhor descreve o problema do PC:",
            Dock = DockStyle.Top,
            Height = 32,
            ForeColor = Color.FromArgb(180, 180, 180),
            Font = new Font("Segoe UI", 10F, FontStyle.Regular),
            Padding = new Padding(0, 0, 0, 16)
        };
        _toolsFlow.Controls.Add(intro);

        var symptoms = new[]
        {
            ("O PC não liga / não inicia o Windows", "repair",
                "Ferramentas para reparar inicialização: bootrec, chkdsk, SFC/DISM."),
            ("Computador lento / travando", "diagnostic",
                "Ferramentas de diagnóstico de hardware: CPU-Z, CrystalDiskInfo, MemTest86."),
            ("Disco com erro / setores defeituosos", "diagnostic",
                "Ferramentas de disco: chkdsk, CrystalDiskInfo, TestDisk."),
            ("Arquivos excluídos / perdidos", "data-recovery",
                "Ferramentas de recuperação de dados: TestDisk, PhotoRec, Robocopy."),
            ("Esqueci a senha do Windows", "password-reset",
                "Ferramenta para redefinir senha offline: chntpw. Aviso legal obrigatório.")
        };

        foreach (var (label, categoryKey, description) in symptoms)
        {
            var row = BuildSymptomRow(label, description, categoryKey);
            _toolsFlow.Controls.Add(row);
        }

        UpdateStatus("Diagnóstico guiado: selecione um sintoma.");
    }

    private Panel BuildSymptomRow(string label, string description, string categoryKey)
    {
        var row = new Panel
        {
            Height = 96,
            Dock = DockStyle.Top,
            BackColor = Color.FromArgb(38, 38, 38),
            Margin = new Padding(0, 0, 0, 8),
            Padding = new Padding(12)
        };

        var nameLabel = new Label
        {
            Text = label,
            Location = new Point(14, 10),
            Size = new Size(420, 22),
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 10.5F, FontStyle.Bold),
            AutoSize = false
        };

        var descLabel = new Label
        {
            Text = description,
            Location = new Point(14, 36),
            Size = new Size(700, 24),
            ForeColor = Color.FromArgb(180, 180, 180),
            Font = new Font("Segoe UI", 8.5F, FontStyle.Regular),
            AutoSize = false
        };

        var goBtn = new Button
        {
            Text = "Ver ferramentas",
            Location = new Point(730, 30),
            Size = new Size(110, 32),
            BackColor = Color.FromArgb(0, 122, 204),
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat,
            Font = new Font("Segoe UI", 9F, FontStyle.Regular),
            Cursor = Cursors.Hand,
            Tag = categoryKey
        };
        goBtn.FlatAppearance.BorderSize = 0;
        goBtn.Click += (_, _) =>
        {
            var cat = _catalog.Categories.FirstOrDefault(c =>
                c.Name.Equals(categoryKey, StringComparison.OrdinalIgnoreCase));
            if (cat != null)
            {
                ShowCategory(cat);
            }
            else
            {
                UpdateStatus($"Categoria '{categoryKey}' não encontrada no catálogo.");
            }
        };

        // Aviso legal para senha
        if (categoryKey.Equals("password-reset", StringComparison.OrdinalIgnoreCase))
        {
            var legalLabel = new Label
            {
                Text = LegalNotice,
                Location = new Point(14, 64),
                Size = new Size(800, 20),
                ForeColor = Color.FromArgb(200, 80, 80),
                Font = new Font("Segoe UI", 8F, FontStyle.Bold),
                AutoSize = false
            };
            row.Controls.Add(legalLabel);
        }

        row.Controls.Add(nameLabel);
        row.Controls.Add(descLabel);
        row.Controls.Add(goBtn);
        return row;
    }

    private Panel BuildToolRow(ToolItem tool)
    {
        var row = new Panel
        {
            Height = 72,
            Dock = DockStyle.Top,
            BackColor = Color.FromArgb(38, 38, 38),
            Margin = new Padding(0, 0, 0, 6),
            Padding = new Padding(10)
        };

        var nameLabel = new Label
        {
            Text = tool.Name,
            Location = new Point(12, 8),
            Size = new Size(260, 20),
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 10F, FontStyle.Bold),
            AutoSize = false
        };

        var descLabel = new Label
        {
            Text = tool.Description,
            Location = new Point(12, 30),
            Size = new Size(600, 36),
            ForeColor = Color.FromArgb(180, 180, 180),
            Font = new Font("Segoe UI", 8.5F, FontStyle.Regular),
            AutoSize = false
        };

        var runBtn = new Button
        {
            Text = "Executar",
            Location = new Point(720, 20),
            Size = new Size(80, 32),
            BackColor = Color.FromArgb(0, 122, 204),
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat,
            Font = new Font("Segoe UI", 9F, FontStyle.Regular),
            Cursor = Cursors.Hand,
            Tag = tool
        };
        runBtn.FlatAppearance.BorderSize = 0;
        runBtn.Click += RunTool_Click;

        row.Controls.Add(nameLabel);
        row.Controls.Add(descLabel);
        row.Controls.Add(runBtn);
        return row;
    }

    // ----------------------------------------------------------- system report--
    private void GenerateSystemReport()
    {
        try
        {
            var desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
            var reportPath = Path.Combine(desktop, $"SOCORRO_BOOT_Relatorio_{DateTime.Now:yyyyMMdd_HHmmss}.txt");

            using var sw = new StreamWriter(reportPath, append: false);
            sw.WriteLine("=== RELATÓRIO DO SISTEMA — SOCORRO BOOT ===");
            sw.WriteLine($"Gerado em: {DateTime.Now:dd/MM/yyyy HH:mm:ss}");
            sw.WriteLine();

            sw.WriteLine("--- Informações do sistema (systeminfo) ---");
            RunCommandToWriter(sw, "systeminfo", "");

            sw.WriteLine();
            sw.WriteLine("--- Configuração de rede (ipconfig /all) ---");
            RunCommandToWriter(sw, "ipconfig", "/all");

            sw.WriteLine();
            sw.WriteLine("--- Verificação de arquivos de sistema (sfc /verifyonly) ---");
            RunCommandToWriter(sw, "sfc", "/verifyonly");

            sw.WriteLine();
            sw.WriteLine("--- Integridade da imagem (DISM /CheckHealth) ---");
            RunCommandToWriter(sw, "dism", "/Online /Cleanup-Image /CheckHealth");

            sw.WriteLine();
            sw.WriteLine("--- Discos e volumes (wmic logicaldisk) ---");
            RunCommandToWriter(sw, "wmic", "logicaldisk get size,freespace,caption");

            sw.WriteLine();
            sw.WriteLine("=== FIM DO RELATÓRIO ===");

            UpdateStatus($"Relatório salvo em: {reportPath}");
            MessageBox.Show(
                $"Relatório do sistema gerado com sucesso:\n{reportPath}",
                "SOCORRO BOOT",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
        catch (Exception ex)
        {
            UpdateStatus($"Falha ao gerar relatório: {ex.Message}");
            MessageBox.Show(
                $"Não foi possível gerar o relatório.\n\n{ex.Message}",
                "SOCORRO BOOT",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
    }

    private void RunCommandToWriter(StreamWriter sw, string command, string arguments)
    {
        try
        {
            var psi = new ProcessStartInfo
            {
                FileName = command,
                Arguments = arguments,
                UseShellExecute = false,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                CreateNoWindow = true
            };
            using var proc = Process.Start(psi);
            if (proc == null) return;
            sw.WriteLine(proc.StandardOutput.ReadToEnd());
            var err = proc.StandardError.ReadToEnd();
            if (!string.IsNullOrWhiteSpace(err))
                sw.WriteLine($"ERRO: {err}");
            proc.WaitForExit(30000);
        }
        catch (Exception ex)
        {
            sw.WriteLine($"Não foi possível executar '{command} {arguments}': {ex.Message}");
        }
    }

    // ------------------------------------------------------------ tool runner --
    private void RunTool_Click(object? sender, EventArgs e)
    {
        if (sender is not Button btn || btn.Tag is not ToolItem tool)
        {
            return;
        }

        var exeDir = AppContext.BaseDirectory;
        var parentDir = Directory.GetParent(exeDir)?.FullName ?? exeDir;
        var commandPath = Path.Combine(parentDir, tool.Command);

        if (!File.Exists(commandPath) && !IsSystemCommand(tool.Command))
        {
            UpdateStatus($"Comando não encontrado: {tool.Command}");
            MessageBox.Show(
                $"O comando '{tool.Command}' não foi encontrado.",
                "SOCORRO BOOT",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        try
        {
            var psi = new ProcessStartInfo
            {
                FileName = tool.Command,
                Arguments = tool.Arguments,
                UseShellExecute = true,
                WorkingDirectory = parentDir
            };
            Process.Start(psi);
            UpdateStatus($"Executando: {tool.Command} {tool.Arguments}");
        }
        catch (Exception ex)
        {
            UpdateStatus($"Falha ao executar {tool.Command}: {ex.Message}");
            MessageBox.Show(
                $"Não foi possível executar '{tool.Command}'.\n\n{ex.Message}",
                "SOCORRO BOOT",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
    }

    private static bool IsSystemCommand(string command)
    {
        var systemCommands = new[] { "sfc.exe", "dism.exe", "chkdsk.exe", "bootrec.exe", "ipconfig.exe",
            "netsh.exe", "ping.exe", "net.exe", "cmd.exe", "regedit.exe", "taskmgr.exe", "mdsched.exe",
            "robocopy.exe", "diskpart.exe", "systeminfo.exe", "msinfo32.exe", "wmic.exe" };
        return systemCommands.Contains(command, StringComparer.OrdinalIgnoreCase);
    }

    private void UpdateStatus(string message)
    {
        _statusLabel.Text = message;
    }
}
