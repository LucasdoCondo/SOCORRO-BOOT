using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;

namespace SocorroBoot;

/// <summary>
/// Carrega o catálogo de ferramentas a partir de configs/catalog.json
/// (formato objeto com schema_version, generated_at e tools[]).
/// Dentro do WinPE, o catálogo é lido do diretório pai do executável.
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
        var catalogPath = Path.Combine(parentDir, "configs", CatalogFileName);

        if (!File.Exists(catalogPath))
        {
            // Sem catálogo disponível: inicia vazio (sem placeholders).
            return;
        }

        var json = File.ReadAllText(catalogPath);
        using var doc = JsonDocument.Parse(json);
        var root = doc.RootElement;

        if (!root.TryGetProperty("tools", out var tools))
        {
            return;
        }

        // Agrupa ferramentas por categoria, preservando a ordem de aparição.
        var categoriesByName = new Dictionary<string, ToolCategory>();

        foreach (var toolElement in tools.EnumerateArray())
        {
            var categoryName = GetString(toolElement, "category");
            if (!categoriesByName.TryGetValue(categoryName, out var category))
            {
                category = new ToolCategory(categoryName);
                categoriesByName[categoryName] = category;
                Categories.Add(category);
            }

            var tool = new ToolItem
            {
                Id = GetString(toolElement, "id"),
                Name = GetString(toolElement, "name"),
                Version = GetString(toolElement, "version"),
                Command = GetString(toolElement, "execPath"),
                Arguments = string.Empty,
                Description = GetString(toolElement, "descriptionPtBr"),
                OfficialSource = GetString(toolElement, "officialSource"),
                Sha256 = GetString(toolElement, "sha256"),
                License = GetString(toolElement, "license"),
                Redistributable = GetBool(toolElement, "redistributable"),
                Architecture = GetString(toolElement, "architecture"),
                RequiresAdmin = GetBool(toolElement, "requiresAdmin"),
                LegalNotice = GetOptionalString(toolElement, "legalNotice")
            };
            category.Tools.Add(tool);
        }
    }

    private static string GetString(JsonElement el, string prop) =>
        el.TryGetProperty(prop, out var v) && v.ValueKind == JsonValueKind.String
            ? v.GetString() ?? ""
            : "";

    private static bool GetBool(JsonElement el, string prop) =>
        el.TryGetProperty(prop, out var v) && v.ValueKind == JsonValueKind.True;

    private static string? GetOptionalString(JsonElement el, string prop) =>
        el.TryGetProperty(prop, out var v) && v.ValueKind == JsonValueKind.String
            ? v.GetString()
            : null;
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
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Version { get; set; } = string.Empty;
    public string Command { get; set; } = string.Empty;
    public string Arguments { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string OfficialSource { get; set; } = string.Empty;
    public string Sha256 { get; set; } = string.Empty;
    public string License { get; set; } = string.Empty;
    public bool Redistributable { get; set; }
    public string Architecture { get; set; } = string.Empty;
    public bool RequiresAdmin { get; set; }
    public string? LegalNotice { get; set; }
}
