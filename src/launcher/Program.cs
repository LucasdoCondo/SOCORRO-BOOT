using System;
using System.Windows.Forms;

namespace SocorroBoot;

/// <summary>
/// Ponto de entrada do launcher SOCORRO BOOT.
/// </summary>
public static class Program
{
    [STAThread]
    public static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);

        var catalog = new Catalog();
        Application.Run(new MainWindow(catalog));
    }
}
