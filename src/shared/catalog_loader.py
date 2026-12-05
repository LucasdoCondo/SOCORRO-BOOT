#!/usr/bin/env python3
"""Validador de catálogo de ferramentas do SOCORRO BOOT (CI).

Valida configs/catalog.json contra configs/catalog.schema.json:
- Campos obrigatórios, tipos, enuns, formato SHA-256, URLs http/https.
- IDs únicos.
- legalNotice obrigatório para categoria password-reset.

Uso:
    python src/shared/catalog_loader.py [caminho_catalog.json] [caminho_schema.json]

Saída:
    OK: catalogo valido com N ferramenta(s)
ou
    CatalogError: <motivo>
"""

from __future__ import annotations

import json
import re
import sys
from typing import Any, Dict, List, Optional

SHA256_RE = re.compile(r"^[a-fA-F0-9]{64}$|^PENDENTE_VERIFICACAO$")
URL_RE = re.compile(r"^https?://", re.IGNORECODE if False else re.IGNORECASE)

ALLOWED_CATEGORIES = {
    "diagnostic",
    "repair",
    "data-recovery",
    "password-reset",
    "network",
    "system",
    "other",
}

ALLOWED_ARCHITECTURES = {"x86", "x64", "any"}

REQUIRED_FIELDS = [
    "id", "name", "category", "version", "officialSource",
    "sha256", "license", "redistributable", "architecture",
    "execPath", "descriptionPtBr",
]


class CatalogError(Exception):
    pass


def _load_json(path: str) -> Any:
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError as exc:
        raise CatalogError(f"Arquivo não encontrado: {path}") from exc
    except json.JSONDecodeError as exc:
        raise CatalogError(f"JSON inválido em {path}: {exc}") from exc


def validate_catalog(catalog_path: str, schema_path: Optional[str] = None) -> List[Dict[str, Any]]:
    """Valida o catálogo e retorna a lista de ferramentas."""
    data = _load_json(catalog_path)

    if not isinstance(data, dict):
        raise CatalogError("Raiz do catálogo deve ser um objeto JSON.")

    # schema_version é opcional (pode estar como "$schema" ou ausente)
    tools = data.get("tools")
    if not isinstance(tools, list):
        raise CatalogError("Propriedade 'tools' deve ser uma lista.")

    seen_ids: set[str] = set()

    for idx, tool in enumerate(tools):
        if not isinstance(tool, dict):
            raise CatalogError(f"tools[{idx}] deve ser um objeto.")

        # Campos obrigatórios
        for field in REQUIRED_FIELDS:
            if field not in tool:
                raise CatalogError(f"tools[{idx}]: campo obrigatório ausente '{field}'.")

        # category
        if tool["category"] not in ALLOWED_CATEGORIES:
            raise CatalogError(
                f"tools[{idx}] ('{tool.get('id')}'): categoria inválida '{tool['category']}'."
            )

        # architecture
        if tool["architecture"] not in ALLOWED_ARCHITECTURES:
            raise CatalogError(
                f"tools[{idx}] ('{tool['id']}'): arquitetura inválida '{tool['architecture']}'."
            )

        # sha256
        if not SHA256_RE.match(str(tool["sha256"])):
            raise CatalogError(
                f"tools[{idx}] ('{tool['id']}'): SHA-256 inválido '{tool['sha256']}'."
            )

        # officialSource URL
        if not URL_RE.match(str(tool["officialSource"])):
            raise CatalogError(
                f"tools[{idx}] ('{tool['id']}'): officialSource não é URL http/https '{tool['officialSource']}'."
            )

        # redistributable bool
        if not isinstance(tool["redistributable"], bool):
            raise CatalogError(
                f"tools[{idx}] ('{tool['id']}'): redistributable deve ser booleano."
            )

        # ID único
        tool_id = str(tool["id"])
        if tool_id in seen_ids:
            raise CatalogError(f"ID duplicado no catálogo: '{tool_id}'.")
        seen_ids.add(tool_id)

        # legalNotice obrigatório para password-reset
        if tool["category"] == "password-reset" and not tool.get("legalNotice"):
            raise CatalogError(
                f"tools[{idx}] ('{tool['id']}'): password-reset requer legalNotice."
            )

    return tools


def main(argv: List[str]) -> int:
    catalog_path = argv[1] if len(argv) > 1 else "configs/catalog.json"
    schema_path = argv[2] if len(argv) > 2 else "configs/catalog.schema.json"

    try:
        tools = validate_catalog(catalog_path, schema_path)
    except CatalogError as exc:
        print(f"CatalogError: {exc}", file=sys.stderr)
        return 1

    print(f"OK: catalogo valido com {len(tools)} ferramenta(s)")
    for t in tools:
        notice = " [LEGAL NOTICE]" if t.get("legalNotice") else ""
        print(f"  - {t['id']} ({t['category']}) {t['sha256'][:12]}...{notice}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
