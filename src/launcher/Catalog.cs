using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;

namespace SocorroBoot;

/// <summary>
/// Carrega o catálogo de ferramentas a partir de catalog.json localizado
/// no diretório pai do executável.
/// </summary>
public sealed class Catalog
{
    private const string CatalogFileName = "catalog.json";

    public List<ToolCategory> Categories { get; } = new();

    public Catalog()
    {
        Load();
    }

    private void Load()
    {
        var exeDir = AppContext.BaseDirectory;
        var parentDir = Directory.GetParent(exeDir)?.FullName ?? exeDir;
        var catalogPath = Path.Combine(parentDir, CatalogFileName);

        if (!File.Exists(catalogPath))
        {
            // Sem catálogo disponível: inicia vazio (sem placeholders).
            return;
        }

        var json = File.ReadAllText(catalogPath);
        var doc = JsonDocument.Parse(json);
        var root = doc.RootElement;

        if (root.ValueKind != JsonValueKind.Array)
        {
            return;
        }

        foreach (var categoryElement in root.EnumerateArray())
        {
            var categoryName = categoryElement.GetProperty("category").GetString() ?? string.Empty;
            var category = new ToolCategory(categoryName);

            if (categoryElement.TryGetProperty("tools", out var toolsElement))
            {
                foreach (var toolElement in toolsElement.EnumerateArray())
                {
                    var tool = new ToolItem
                    {
                        Name = toolElement.GetProperty("name").GetString() ?? string.Empty,
                        Command = toolElement.GetProperty("command").GetString() ?? string.Empty,
                        Arguments = toolElement.TryGetProperty("arguments", out var argsEl)
                            ? argsEl.GetString() ?? string.Empty
                            : string.Empty,
                        Description = toolElement.TryGetProperty("description", out var descEl)
                            ? descEl.GetString() ?? string.Empty
                            : string.Empty
                    };
                    category.Tools.Add(tool);
                }
            }

            Categories.Add(category);
        }
    }
}

/// <summary>
/// Categoria de ferramentas do catálogo.
/// </summary>
public sealed class ToolCategory
{
    public ToolCategory(string name)
    {
        Name = name;
        Tools = new List<ToolItem>();
    }

    public string Name { get; }
    public List<ToolItem> Tools { get; }
}

/// <summary>
/// Uma única ferramenta do catálogo.
/// </summary>
public sealed class ToolItem
{
    public string Name { get; set; } = string.Empty;
    public string Command { get; set; } = string.Empty;
    public string Arguments { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
}
