# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Stage 1: read and validate token sources into an intermediate model.

The model is independent of any output technology. Validation errors are
collected and raised together as ``TokenError`` so that a broken source never
reaches an emitter.

Colour rules (Color System, decisions D-14, D-15; M55 decision D03):
- every public token has a value in every theme (no implicit fallbacks);
- values are ``#RRGGBB`` or ``#AARRGGBB``;
- keys are valid QML property names.

Foundation rules: FOUNDATION-TOKENS.md §5 (structure, values, consistency).
"""
from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from pathlib import Path

THEMES = ("light", "dark")
KEY_RE = re.compile(r"^[a-z][A-Za-z0-9]*$")
HEX_RE = re.compile(r"^#(?:[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")
SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+$")

# FOUNDATION-TOKENS.md §4: complete set of foundation paths.
TYPE_ROLES = ("caption", "body", "bodyLarge", "heading", "title")
FOUNDATION_SCHEMA = {
    "space": ("xs", "sm", "md", "lg", "xl", "xxl"),
    "radius": ("item", "card", "surface"),
    "size": ("compact", "standard", "large", "icon"),
    "border": ("width",),
    "focus": ("width", "gap"),
    "motion": ("fast", "normal"),
    "type": ("family",) + TYPE_ROLES,
    "typeWeight": TYPE_ROLES,
    "typeLineHeight": TYPE_ROLES,
}
FOUNDATION_TOP = ("name", "version", "status", "description", "units", "foundation")
UNITS = {"length": "logical px at 100% scale", "duration": "ms"}


class TokenError(Exception):
    def __init__(self, errors):
        super().__init__("\n".join(errors))
        self.errors = list(errors)


@dataclass
class ColorModel:
    version: str
    # path tuple -> {theme: "#RRGGBB" | "#AARRGGBB"}
    tokens: dict = field(default_factory=dict)


@dataclass
class FoundationModel:
    version: str
    # path tuple -> int | str
    tokens: dict = field(default_factory=dict)


def _flatten(node, path, out, errors, where):
    for key, value in node.items():
        if not KEY_RE.match(key):
            errors.append(f"{where}: key '{key}' at {'.'.join(path) or '<root>'} is not a valid property name")
        p = path + (key,)
        if isinstance(value, dict):
            _flatten(value, p, out, errors, where)
        else:
            out[p] = value


def _load(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        raise TokenError([f"{path}: cannot read JSON: {e}"]) from e


def read_colors(path) -> ColorModel:
    data = _load(path)
    errors = []
    version = data.get("version")
    if not isinstance(version, str) or not SEMVER_RE.match(version):
        errors.append(f"{path}: 'version' must be SemVer, got {version!r}")
    themes = data.get("themes")
    if not isinstance(themes, dict) or set(themes) != set(THEMES):
        raise TokenError(errors + [f"{path}: 'themes' must contain exactly {THEMES}"])
    per_theme = {}
    for t in THEMES:
        colors = themes[t].get("colors") if isinstance(themes[t], dict) else None
        if not isinstance(colors, dict):
            errors.append(f"{path}: themes.{t}.colors missing")
            per_theme[t] = {}
            continue
        flat = {}
        _flatten(colors, (), flat, errors, f"{path}: {t}")
        per_theme[t] = flat
    model = ColorModel(version=version if isinstance(version, str) else "?")
    for p in sorted(set().union(*[set(f) for f in per_theme.values()])):
        name = ".".join(p)
        missing = [t for t in THEMES if p not in per_theme[t]]
        if missing:
            errors.append(f"public token {name} has no value in {', '.join(missing)} (D03)")
            continue
        values = {}
        for t in THEMES:
            v = per_theme[t][p]
            if not isinstance(v, str) or not HEX_RE.match(v):
                errors.append(f"{t} {name}: value {v!r} is not #RRGGBB or #AARRGGBB")
            values[t] = v
        model.tokens[p] = values
    if errors:
        raise TokenError(errors)
    return model


def read_foundation(path) -> FoundationModel:
    data = _load(path)
    errors = []
    if not isinstance(data, dict):
        raise TokenError([f"{path}: top level must be an object"])
    extra = set(data) - set(FOUNDATION_TOP)
    missing = [k for k in FOUNDATION_TOP if k not in data]
    if extra:
        errors.append(f"{path}: unexpected top-level keys {sorted(extra)}")
    if missing:
        errors.append(f"{path}: missing top-level keys {missing}")
    version = data.get("version")
    if not isinstance(version, str) or not SEMVER_RE.match(version):
        errors.append(f"{path}: 'version' must be SemVer, got {version!r}")
    if data.get("units") != UNITS:
        errors.append(f"{path}: 'units' must be {UNITS}")
    for k in ("name", "status", "description"):
        if k in data and (not isinstance(data[k], str) or not data[k]):
            errors.append(f"{path}: '{k}' must be a non-empty string")
    foundation = data.get("foundation")
    model = FoundationModel(version=version if isinstance(version, str) else "?")
    if not isinstance(foundation, dict):
        raise TokenError(errors + [f"{path}: 'foundation' must be an object"])

    for group in foundation:
        if group not in FOUNDATION_SCHEMA:
            errors.append(f"unexpected group '{group}'")
    for group, keys in FOUNDATION_SCHEMA.items():
        node = foundation.get(group)
        if not isinstance(node, dict):
            errors.append(f"missing group '{group}'")
            continue
        for key in node:
            if key not in keys:
                errors.append(f"unexpected key '{group}.{key}'")
            if not KEY_RE.match(key):
                errors.append(f"key '{group}.{key}' is not a valid property name")
        for key in keys:
            if key not in node:
                errors.append(f"missing key '{group}.{key}'")
                continue
            value = node[key]
            name = f"{group}.{key}"
            if name == "type.family":
                if not isinstance(value, str) or not value.strip():
                    errors.append("type.family must be a non-empty string")
            elif group == "typeWeight":
                if type(value) is not int or not 100 <= value <= 900 or value % 100:
                    errors.append(f"{name} must be an integer 100..900 in steps of 100, got {value!r}")
            elif type(value) is not int or value <= 0:
                errors.append(f"{name} must be a positive integer, got {value!r}")
            model.tokens[(group, key)] = value
    if errors:
        raise TokenError(errors)

    t = model.tokens
    def ordered(group, keys, strict=True):
        vals = [t[(group, k)] for k in keys]
        ok = all(a < b if strict else a <= b for a, b in zip(vals, vals[1:]))
        if not ok:
            rel = " < " if strict else " <= "
            errors.append(f"{group}: expected {rel.join(keys)}, got {vals}")
    ordered("space", FOUNDATION_SCHEMA["space"])
    ordered("size", ("compact", "standard", "large"))
    ordered("radius", FOUNDATION_SCHEMA["radius"], strict=False)
    ordered("type", TYPE_ROLES)
    for role in TYPE_ROLES:
        if t[("typeLineHeight", role)] < t[("type", role)]:
            errors.append(f"typeLineHeight.{role} ({t[('typeLineHeight', role)]}) "
                          f"must be >= type.{role} ({t[('type', role)]})")
    if errors:
        raise TokenError(errors)
    return model


def repo_root() -> Path:
    return Path(__file__).resolve().parents[3]
