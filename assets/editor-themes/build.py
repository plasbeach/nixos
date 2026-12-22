#!/usr/bin/env python3
"""build.py <palettes folder> <output folder>: VS Code and IntelliJ themes.

Every profile in assets/palettes becomes one theme in each editor. The window
and the built-in terminal use the colours of the profile; the hues that only
code needs are in CODE below. Writes:

  vscode/     the content of the VS Code .vsix, the extension is in extension/
  intellij/   the content of the IntelliJ plugin's jar
"""

import json
import sys
from pathlib import Path
from xml.sax.saxutils import quoteattr

VERSION = "1.1.0"
ANSI = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]

# Colours of code that are not in the palettes: blue to pink, no green or orange.
CODE = {
    "string": "#ff4fd8",
    "number": "#ff5c9d",
    "function": "#7088ff",
    "type": "#5cb3ff",
    "tag": "#b77dff",
}

# Lightness of the editor background, from 0 (black) to 1. The desktop is
# around 0.05, which is tiring to read code on.
BACKGROUND = 0.15


def mix(a, b, t):
    """Colour t of the way from a to b."""
    pa, pb = ([int(c[i : i + 2], 16) for i in (1, 3, 5)] for c in (a, b))
    return "#" + "".join(f"{round(x + (y - x) * t):02x}" for x, y in zip(pa, pb))


def soften(p):
    """The profile with less contrast, easier to read for hours: backgrounds
    raised to a dark purple instead of near black, text a bit less white. The
    accents and the colours of the terminal are kept."""

    def lightness(c):
        parts = [int(c[i : i + 2], 16) for i in (1, 3, 5)]
        return (max(parts) + min(parts)) / 510

    bg, muted = p["surface"], p["on_surface_variant"]
    t = (BACKGROUND - lightness(bg)) / (lightness(muted) - lightness(bg))
    t = max(t, 0.04)
    raised = {
        key: mix(p[key], muted, t)
        for key in ("surface", "surface_container", "hover", "outline_variant")
    }
    fg = mix(p["on_surface"], muted, 0.35)
    terminal = p["terminal"]
    return {
        **p,
        **raised,
        "on_surface": fg,
        "terminal": {
            **terminal,
            "background": raised["surface"],
            "foreground": fg,
            "selection_bg": mix(terminal["selection_bg"], muted, t),
            "bright": {
                **terminal["bright"],
                "black": mix(terminal["bright"]["black"], muted, 0.3),
            },
        },
    }


def roles(p):
    """What the two editors need, from the dark colours of a profile."""
    p = soften(p)
    bg, fg, accent = p["surface"], p["on_surface"], p["primary"]
    return {
        **CODE,
        "bg": bg,
        "panel": mix(bg, p["surface_container"], 0.5),
        "raised": p["surface_container"],
        "hover": p["hover"],
        "border": p["outline_variant"],
        "line": mix(bg, p["surface_container"], 0.6),
        "selection": mix(bg, p["terminal"]["selection_bg"], 0.8),
        "selection_dim": mix(bg, p["terminal"]["selection_bg"], 0.55),
        "match": mix(bg, p["tertiary"], 0.35),
        "match_dim": mix(bg, p["tertiary"], 0.2),
        "fg": fg,
        "muted": p["on_surface_variant"],
        "faint": mix(p["on_surface_variant"], bg, 0.5),
        "comment": mix(p["on_surface_variant"], bg, 0.15),
        "accent": accent,
        "on_accent": p["on_primary"],
        "button": p["secondary"],
        "on_button": p["on_secondary"],
        "button_hover": mix(p["secondary"], accent, 0.4),
        # a bit lighter than in the window: thin text on a dark background
        "keyword": mix(accent, fg, 0.15),
        "property": mix(p["on_hover"], p["on_surface_variant"], 0.2),
        "special": mix(p["tertiary"], fg, 0.2),
        "error": p["error"],
        "link": CODE["tag"],
        "warning": CODE["string"],
        "info": CODE["function"],
        "added": CODE["type"],
        "changed": accent,
        "removed": CODE["number"],
        "added_bg": mix(bg, CODE["type"], 0.18),
        "changed_bg": mix(bg, accent, 0.25),
        "removed_bg": mix(bg, CODE["number"], 0.2),
        "brackets": [accent, CODE["string"], CODE["type"]],
        "terminal": p["terminal"],
    }


# ── VS Code ─────────────────────────────────────────────────────────────────


def vscode(name, r):
    t = r["terminal"]
    ui = {
        "foreground": "fg",
        "descriptionForeground": "muted",
        "disabledForeground": "faint",
        "errorForeground": "error",
        "focusBorder": "accent",
        "icon.foreground": "muted",
        "selection.background": "selection",
        "textLink.foreground": "link",
        "textLink.activeForeground": "special",
        "textCodeBlock.background": "raised",
        "textPreformat.foreground": "string",
        "textPreformat.background": "raised",
        "progressBar.background": "accent",
        "sash.hoverBorder": "accent",
        "badge.background": "button",
        "badge.foreground": "on_button",
        "button.background": "button",
        "button.foreground": "on_button",
        "button.hoverBackground": "button_hover",
        "button.secondaryBackground": "hover",
        "button.secondaryForeground": "fg",
        "button.secondaryHoverBackground": "border",
        "checkbox.background": "raised",
        "checkbox.border": "border",
        "checkbox.foreground": "accent",
        "input.background": "raised",
        "input.border": "border",
        "input.foreground": "fg",
        "input.placeholderForeground": "comment",
        "inputOption.activeBackground": "hover",
        "inputOption.activeBorder": "accent",
        "inputOption.activeForeground": "fg",
        "inputValidation.errorBackground": "removed_bg",
        "inputValidation.errorBorder": "error",
        "inputValidation.warningBackground": "match_dim",
        "inputValidation.warningBorder": "warning",
        "inputValidation.infoBackground": "raised",
        "inputValidation.infoBorder": "info",
        "dropdown.background": "raised",
        "dropdown.border": "border",
        "dropdown.foreground": "fg",
        "list.activeSelectionBackground": "selection",
        "list.activeSelectionForeground": "fg",
        "list.inactiveSelectionBackground": "hover",
        "list.inactiveSelectionForeground": "fg",
        "list.hoverBackground": "hover",
        "list.focusOutline": "accent",
        "list.highlightForeground": "special",
        "list.errorForeground": "error",
        "list.warningForeground": "warning",
        "tree.indentGuidesStroke": "border",
        "activityBar.background": "panel",
        "activityBar.foreground": "fg",
        "activityBar.inactiveForeground": "comment",
        "activityBar.activeBorder": "accent",
        "activityBar.border": "raised",
        "activityBarBadge.background": "button",
        "activityBarBadge.foreground": "on_button",
        "sideBar.background": "panel",
        "sideBar.foreground": "muted",
        "sideBar.border": "raised",
        "sideBarTitle.foreground": "fg",
        "sideBarSectionHeader.background": "panel",
        "sideBarSectionHeader.foreground": "fg",
        "sideBarSectionHeader.border": "raised",
        "titleBar.activeBackground": "panel",
        "titleBar.activeForeground": "fg",
        "titleBar.inactiveBackground": "panel",
        "titleBar.inactiveForeground": "comment",
        "titleBar.border": "raised",
        "commandCenter.background": "raised",
        "commandCenter.foreground": "muted",
        "commandCenter.border": "border",
        "menu.background": "raised",
        "menu.foreground": "fg",
        "menu.selectionBackground": "selection",
        "menu.selectionForeground": "fg",
        "menu.separatorBackground": "border",
        "menu.border": "border",
        "statusBar.background": "panel",
        "statusBar.foreground": "muted",
        "statusBar.border": "raised",
        "statusBar.noFolderBackground": "panel",
        "statusBar.debuggingBackground": "button",
        "statusBar.debuggingForeground": "on_button",
        "statusBarItem.remoteBackground": "button",
        "statusBarItem.remoteForeground": "on_button",
        "statusBarItem.errorBackground": "removed_bg",
        "statusBarItem.errorForeground": "fg",
        "statusBarItem.warningBackground": "match_dim",
        "statusBarItem.warningForeground": "fg",
        "editorGroup.border": "raised",
        "editorGroupHeader.tabsBackground": "panel",
        "editorGroupHeader.tabsBorder": "raised",
        "tab.activeBackground": "bg",
        "tab.activeForeground": "fg",
        "tab.activeBorderTop": "accent",
        "tab.inactiveBackground": "panel",
        "tab.inactiveForeground": "comment",
        "tab.hoverBackground": "hover",
        "tab.border": "raised",
        "breadcrumb.foreground": "comment",
        "breadcrumb.focusForeground": "fg",
        "breadcrumb.activeSelectionForeground": "accent",
        "breadcrumbPicker.background": "raised",
        "editor.background": "bg",
        "editor.foreground": "fg",
        "editorCursor.foreground": "accent",
        "editorLineNumber.foreground": "faint",
        "editorLineNumber.activeForeground": "accent",
        "editor.lineHighlightBackground": "line",
        "editor.selectionBackground": "selection",
        "editor.inactiveSelectionBackground": "selection_dim",
        "editor.selectionHighlightBackground": "selection_dim",
        "editor.wordHighlightBackground": "selection_dim",
        "editor.wordHighlightStrongBackground": "match_dim",
        "editor.findMatchBackground": "match",
        "editor.findMatchBorder": "special",
        "editor.findMatchHighlightBackground": "match_dim",
        "editor.rangeHighlightBackground": "line",
        "editorWhitespace.foreground": "border",
        "editorIndentGuide.background1": "raised",
        "editorIndentGuide.activeBackground1": "border",
        "editorRuler.foreground": "raised",
        "editorCodeLens.foreground": "comment",
        "editorLightBulb.foreground": "special",
        "editorLightBulbAutoFix.foreground": "info",
        "editorBracketMatch.background": "hover",
        "editorBracketMatch.border": "accent",
        "editorInlayHint.background": "raised",
        "editorInlayHint.foreground": "comment",
        "editorGhostText.foreground": "faint",
        "editorLink.activeForeground": "link",
        "editorError.foreground": "error",
        "editorWarning.foreground": "warning",
        "editorInfo.foreground": "info",
        "editorHint.foreground": "muted",
        "problemsErrorIcon.foreground": "error",
        "problemsWarningIcon.foreground": "warning",
        "problemsInfoIcon.foreground": "info",
        "editorGutter.addedBackground": "added",
        "editorGutter.modifiedBackground": "changed",
        "editorGutter.deletedBackground": "removed",
        "editorOverviewRuler.border": "raised",
        "editorWidget.background": "raised",
        "editorWidget.foreground": "fg",
        "editorWidget.border": "border",
        "editorHoverWidget.background": "raised",
        "editorHoverWidget.border": "border",
        "editorSuggestWidget.background": "raised",
        "editorSuggestWidget.border": "border",
        "editorSuggestWidget.foreground": "fg",
        "editorSuggestWidget.highlightForeground": "special",
        "editorSuggestWidget.selectedBackground": "selection",
        "editorStickyScroll.background": "panel",
        "editorStickyScrollHover.background": "hover",
        "peekView.border": "accent",
        "peekViewEditor.background": "panel",
        "peekViewEditor.matchHighlightBackground": "match",
        "peekViewResult.background": "raised",
        "peekViewResult.matchHighlightBackground": "match",
        "peekViewResult.selectionBackground": "selection",
        "peekViewTitle.background": "raised",
        "peekViewTitleLabel.foreground": "fg",
        "peekViewTitleDescription.foreground": "muted",
        "diffEditor.border": "border",
        "panel.background": "panel",
        "panel.border": "border",
        "panelTitle.activeForeground": "fg",
        "panelTitle.activeBorder": "accent",
        "panelTitle.inactiveForeground": "comment",
        "notifications.background": "raised",
        "notifications.foreground": "fg",
        "notifications.border": "border",
        "notificationCenterHeader.background": "hover",
        "notificationsErrorIcon.foreground": "error",
        "notificationsWarningIcon.foreground": "warning",
        "notificationsInfoIcon.foreground": "info",
        "quickInput.background": "raised",
        "quickInput.foreground": "fg",
        "quickInputList.focusBackground": "selection",
        "pickerGroup.foreground": "accent",
        "pickerGroup.border": "border",
        "keybindingLabel.foreground": "muted",
        "settings.headerForeground": "fg",
        "settings.modifiedItemIndicator": "accent",
        "welcomePage.tileBackground": "raised",
        "gitDecoration.addedResourceForeground": "added",
        "gitDecoration.untrackedResourceForeground": "added",
        "gitDecoration.modifiedResourceForeground": "changed",
        "gitDecoration.renamedResourceForeground": "tag",
        "gitDecoration.deletedResourceForeground": "removed",
        "gitDecoration.conflictingResourceForeground": "special",
        "gitDecoration.ignoredResourceForeground": "faint",
        "gitDecoration.stageModifiedResourceForeground": "changed",
        "gitDecoration.stageDeletedResourceForeground": "removed",
        "gitDecoration.submoduleResourceForeground": "info",
        "charts.foreground": "fg",
        "charts.lines": "border",
        "charts.red": "number",
        "charts.blue": "function",
        "charts.yellow": "string",
        "charts.orange": "special",
        "charts.green": "type",
        "charts.purple": "accent",
        "testing.iconPassed": "added",
        "testing.iconFailed": "error",
        "testing.iconErrored": "error",
        "testing.iconQueued": "muted",
        "testing.runAction": "accent",
        "debugToolBar.background": "raised",
        "debugIcon.breakpointForeground": "removed",
        "debugIcon.startForeground": "accent",
        "debugIcon.continueForeground": "accent",
        "debugIcon.pauseForeground": "accent",
        "debugIcon.restartForeground": "added",
        "debugIcon.stopForeground": "removed",
        "debugIcon.stepOverForeground": "info",
        "debugIcon.stepIntoForeground": "info",
        "debugIcon.stepOutForeground": "info",
        "debugIcon.disconnectForeground": "removed",
        "debugConsole.errorForeground": "error",
        "debugConsole.warningForeground": "warning",
        "debugConsole.infoForeground": "info",
        "debugTokenExpression.name": "property",
        "debugTokenExpression.value": "fg",
        "debugTokenExpression.string": "string",
        "debugTokenExpression.number": "number",
        "debugTokenExpression.boolean": "number",
        "debugTokenExpression.error": "error",
        "editor.stackFrameHighlightBackground": "changed_bg",
        "editor.focusedStackFrameHighlightBackground": "added_bg",
        "terminal.border": "border",
        "extensionButton.prominentBackground": "button",
        "extensionButton.prominentForeground": "on_button",
        "extensionButton.prominentHoverBackground": "button_hover",
        "extensionIcon.starForeground": "special",
        "extensionIcon.verifiedForeground": "info",
    }
    colors = {key: r[role] for key, role in ui.items()}
    # drawn over the code, so see-through
    colors |= {
        "widget.shadow": "#00000080",
        "scrollbar.shadow": "#00000080",
        "scrollbarSlider.background": r["border"] + "80",
        "scrollbarSlider.hoverBackground": r["border"] + "c0",
        "scrollbarSlider.activeBackground": r["accent"] + "80",
        "diffEditor.insertedTextBackground": r["added"] + "30",
        "diffEditor.insertedLineBackground": r["added"] + "18",
        "diffEditor.removedTextBackground": r["removed"] + "38",
        "diffEditor.removedLineBackground": r["removed"] + "1c",
        "merge.currentHeaderBackground": r["added"] + "60",
        "merge.currentContentBackground": r["added"] + "20",
        "merge.incomingHeaderBackground": r["accent"] + "70",
        "merge.incomingContentBackground": r["accent"] + "28",
        "terminal.background": t["background"],
        "terminal.foreground": t["foreground"],
        "terminalCursor.foreground": t["cursor"],
        "terminalCursor.background": t["cursor_text"],
        "terminal.selectionBackground": t["selection_bg"],
        "editorBracketHighlight.unexpectedBracket.foreground": r["error"],
    }
    for i in range(6):
        colors[f"editorBracketHighlight.foreground{i + 1}"] = r["brackets"][i % 3]
    for ansi in ANSI:
        colors[f"terminal.ansi{ansi.title()}"] = t["normal"][ansi]
        colors[f"terminal.ansiBright{ansi.title()}"] = t["bright"][ansi]

    def token(scopes, role, style=None):
        settings = {"foreground": r[role]}
        if style is not None:
            settings["fontStyle"] = style
        return {"scope": scopes.split(", "), "settings": settings}

    return {
        "$schema": "vscode://schemas/color-theme",
        "name": name,
        "type": "dark",
        "semanticHighlighting": True,
        "colors": colors,
        "tokenColors": [
            token("comment, punctuation.definition.comment", "comment", "italic"),
            token("string, punctuation.definition.string, markup.inline.raw, markup.fenced_code.block", "string"),
            token("constant.character.escape, string.regexp, constant.other.placeholder", "special"),
            token("constant.numeric, constant.language, constant.character, constant.other, support.constant, keyword.other.unit", "number"),
            token("keyword, storage, keyword.operator.new, keyword.operator.expression, keyword.operator.logical.python, variable.language", "keyword"),
            token("keyword.operator, punctuation, meta.brace", "muted"),
            token("entity.name.function, support.function, meta.function-call.generic", "function"),
            token("entity.name.type, entity.name.class, entity.other.inherited-class, support.type, support.class, entity.name.namespace, storage.type.java, storage.type.generic.java", "type"),
            token("meta.decorator, punctuation.decorator, entity.name.function.decorator, storage.type.annotation, punctuation.definition.annotation", "special"),
            token("variable, meta.definition.variable", "fg"),
            token("variable.parameter", "property", "italic"),
            token("variable.other.property, variable.other.object.property, support.type.property-name, entity.name.tag.yaml, entity.other.attribute-name.multipart.nix, meta.object-literal.key", "property"),
            token("variable.other.constant, variable.other.enummember", "number"),
            token("entity.name.tag, punctuation.definition.tag", "tag"),
            token("entity.other.attribute-name", "property"),
            token("punctuation.section.embedded, punctuation.definition.template-expression", "special"),
            token("markup.heading, entity.name.section", "keyword", "bold"),
            token("markup.bold", "fg", "bold"),
            token("markup.italic", "fg", "italic"),
            token("markup.underline.link, string.other.link", "function"),
            token("markup.quote", "comment", "italic"),
            token("punctuation.definition.list.begin.markdown", "special"),
            token("markup.inserted", "added"),
            token("markup.deleted", "removed"),
            token("markup.changed", "changed"),
            token("invalid", "error"),
        ],
        "semanticTokenColors": {
            "property": r["property"],
            "variable.constant": r["number"],
            "enumMember": r["number"],
            "decorator": r["special"],
            "parameter": {"foreground": r["property"], "italic": True},
        },
    }


# ── IntelliJ ────────────────────────────────────────────────────────────────


def intellij_ui(name, scheme, r):
    """Window colours. The built-in Islands Dark gives every part of the window
    a step (10 dark, 160 light) of a few named ramps: "colors" swaps the ramps
    and the rest follows."""

    def ramp(hue, tint=1):
        """tint: strength of the backgrounds (banners, badges...)"""
        dark = [t * tint for t in (0.1, 0.15, 0.2, 0.28, 0.38, 0.5, 0.65)] + [0.8, 0.9]
        light = [0, 0.15, 0.3, 0.45, 0.6, 0.75, 0.88]
        values = [mix(r["bg"], hue, t) for t in dark]
        values += [mix(hue, "#ffffff", t) for t in light]
        return values

    neutral = [
        r["bg"],
        r["panel"],
        r["raised"],
        mix(r["raised"], r["border"], 0.4),
        mix(r["raised"], r["border"], 0.8),
        mix(r["border"], r["muted"], 0.2),  # disabled text
        mix(r["border"], r["muted"], 0.4),
        r["comment"],  # secondary text
        mix(r["comment"], r["muted"], 0.5),
        r["muted"],
        mix(r["muted"], r["fg"], 0.4),
        mix(r["muted"], r["fg"], 0.7),  # icons
        r["fg"],  # text
        r["fg"],
        mix(r["fg"], "#ffffff", 0.4),
        mix(r["fg"], "#ffffff", 0.7),
    ]
    accent = ramp(r["accent"])
    accent[3] = r["hover"]  # selected tab
    accent[4] = r["selection"]
    accent[7] = r["button"]
    accent[9] = r["link"]
    ramps = {
        "gray": neutral,
        "blue": accent,
        "green": ramp(r["added"]),
        "teal": ramp(r["type"]),
        "yellow": ramp(r["warning"], 0.55),
        "orange": ramp(r["special"], 0.55),
        "red": ramp(r["error"]),
        "purple": ramp(r["tag"]),
    }
    colours = {
        f"{hue}-{(i + 1) * 10}": value
        for hue, values in ramps.items()
        for i, value in enumerate(values)
    }
    # Islands Dark is itself based on an older theme, with shorter ramps
    for hue, values in ramps.items():
        first = 1 if hue == "gray" else 2
        for i, value in enumerate(values[first:]):
            colours[f"{hue.title()}{i + 1}"] = value

    # each project gets one of these in the toolbar and the project list
    projects = ["string", "number", "special", "type", "function", "tag", "accent", "info", "button"]

    # icons are drawn with fixed colours: old colours -> new one
    icons = {
        "added": "#57965C #499C54 #62B543 #5FAD65 #91CB7B #24A394 #59A869",
        "added_bg": "#253627 #375239",
        "accent": "#548AF7 #3574F0 #3592C4 #40B6E0 #389FD6",
        "changed_bg": "#25324D #2E436E",
        "warning": "#C77D55 #F2C55C #F0A732 #F68E1E #D6AE58 #F5B251 #FF7A00 #FFAD0A #D9A343 #F4AF3D #EDA200",
        "match_dim": "#45322B #3D3223 #5E4D33",
        "removed": "#DB5C5C #C75450 #FF5A6B #DB5860",
        "removed_bg": "#402929",
    }
    return {
        "name": name,
        "dark": True,
        "author": "plasbeach",
        "parentTheme": "Islands Dark",
        "editorScheme": f"/themes/{scheme}",
        "colors": colours | {"search-match-bg": r["special"], "editor-text": r["fg"]},
        "ui": {
            "Island.borderColor": r["raised"],
            "ToolWindow.Button.selectedBackground": r["button"],
            "CompletionPopup.matchForeground": r["special"],
            "Debugger.Variables": {
                "valueForeground": r["string"],
                "changedValueForeground": r["accent"],
                "modifyingValueForeground": r["accent"],
            },
            "MemoryIndicator.usedBackground": r["selection"],
            "RecentProject": {
                f"Color{i + 1}": {
                    "MainToolbarGradientStart": mix(r["raised"], r[role], 0.3),
                    "Avatar.Start": r[role],
                    "Avatar.End": mix(r[role], r["accent"], 0.5),
                }
                for i, role in enumerate(projects)
            },
            "FileColor": {
                "Yellow": r["match_dim"],
                "Green": r["added_bg"],
                "Orange": r["removed_bg"],
                "Rose": r["removed_bg"],
                "Violet": r["hover"],
                "Blue": r["changed_bg"],
                "Gray": r["raised"],
            },
            "VersionControl.Log.Commit.currentBranchBackground": r["line"],
            "VersionControl.FileHistory.Commit.selectedBranchBackground": r["line"],
            "VersionControl.Merge.Status.NoConflicts.foreground": r["added"],
            "VersionControl.GitLog": {
                "headIconColor": r["string"],
                "localBranchIconColor": r["added"],
                "otherIconColor": r["muted"],
                "remoteBranchIconColor": r["accent"],
                "tagIconColor": r["muted"],
            },
        },
        "icons": {
            "ColorPalette": {
                old: r[role] for role, olds in icons.items() for old in olds.split()
            }
            | {
                f"Checkbox.{part}{dark}": value
                for dark in ("", ".Dark")
                for part, value in {
                    "Background.Default": r["raised"],
                    "Border.Default": colours["gray-70"],
                    "Background.Selected": r["button"],
                    "Border.Selected": r["button"],
                    "Foreground.Selected": r["on_button"],
                    "Background.Disabled": r["panel"],
                    "Border.Disabled": r["raised"],
                    "Focus.Wide": r["accent"],
                }.items()
            }
        },
    }


def intellij_editor(name, r):
    """Editor colour scheme: single colours first, then text attributes."""
    t = r["terminal"]
    colours = {
        "CARET_COLOR": "accent",
        "CARET_ROW_COLOR": "line",
        "CONSOLE_BACKGROUND_KEY": "panel",
        "GUTTER_BACKGROUND": "bg",
        "LINE_NUMBERS_COLOR": "faint",
        "LINE_NUMBER_ON_CARET_ROW_COLOR": "accent",
        "SELECTION_BACKGROUND": "selection",
        "SELECTION_FOREGROUND": None,
        "INDENT_GUIDE": "raised",
        "SELECTED_INDENT_GUIDE": "border",
        "MATCHED_BRACES_INDENT_GUIDE_COLOR": "border",
        "RIGHT_MARGIN_COLOR": "raised",
        "VISUAL_INDENT_GUIDE": "raised",
        "WHITESPACES": "border",
        "SOFT_WRAP_SIGN_COLOR": "faint",
        "TEARLINE_COLOR": "raised",
        "SELECTED_TEARLINE_COLOR": "accent",
        "METHOD_SEPARATORS_COLOR": "raised",
        "FOLDED_TEXT_BORDER_COLOR": "border",
        "DOCUMENTATION_COLOR": "raised",
        "LOOKUP_COLOR": "raised",
        "INFORMATION_HINT": "raised",
        "QUESTION_HINT": "raised",
        "RECENT_LOCATIONS_SELECTION": "hover",
        "ERROR_HINT": "removed_bg",
        "NOTIFICATION_BACKGROUND": "raised",
        "PROMOTION_PANE": "raised",
        "EDITOR_GUTTER_BACKGROUND": "bg",
        "HINT_BORDER": "border",
        "DOC_COMMENT_GUIDE": "border",
        "STRING_CONTENT_INDENT_GUIDE": "border",
        "RECURSIVE_CALL_ATTRIBUTES": "match_dim",
        "Bookmark.iconBackground": "accent",
        "Bookmark.Mnemonic.iconBackground": "hover",
        "Bookmark.Mnemonic.iconBorderColor": "accent",
        "DIAGRAM_ANNOTATION_EDGE": "special",
        "DIAGRAM_BEND_SELECTION": "accent",
        "DIAGRAM_EDGE_SELECTION": "accent",
        "DIAGRAM_NOTE_BACKGROUND": "raised",
        "DIAGRAM_NOTE_SLOPPY_BACKGROUND": "raised",
        "DIAGRAM_REALIZATION_EDGE": "type",
        "DIAGRAM_SELECTED_NODE_BORDER": "accent",
        "NEXT_EDIT.DIFF_ADD_BACKGROUND": "added_bg",
        "NEXT_EDIT.DIFF_AFTER_BACKGROUND": "added_bg",
        "STICKY_LINES_BACKGROUND": "panel",
        "STICKY_LINES_BORDER_COLOR": "border",
        "ANNOTATIONS_COLOR": "comment",
        "ADDED_LINES_COLOR": "added",
        "MODIFIED_LINES_COLOR": "changed",
        "DELETED_LINES_COLOR": "removed",
        "WHITESPACES_MODIFIED_LINES_COLOR": "tag",
        "IGNORED_ADDED_LINES_BORDER_COLOR": "added",
        "IGNORED_MODIFIED_LINES_BORDER_COLOR": "changed",
        "IGNORED_DELETED_LINES_BORDER_COLOR": "removed",
        "DIFF_SEPARATORS_BACKGROUND": "panel",
        "FILESTATUS_ADDED": "added",
        "FILESTATUS_addedOutside": "added",
        "FILESTATUS_MODIFIED": "changed",
        "FILESTATUS_modifiedOutside": "changed",
        "FILESTATUS_RENAMED": "tag",
        "FILESTATUS_DELETED": "removed",
        "FILESTATUS_IDEA_FILESTATUS_DELETED_FROM_FILE_SYSTEM": "removed",
        "FILESTATUS_UNKNOWN": "number",
        "FILESTATUS_IDEA_FILESTATUS_IGNORED": "faint",
        "FILESTATUS_COPIED": "tag",
        "FILESTATUS_MERGED": "changed",
        "FILESTATUS_changelistConflict": "special",
        "FILESTATUS_NOT_CHANGED_IMMEDIATE": "changed",
        "FILESTATUS_NOT_CHANGED_RECURSIVE": "changed",
        "FILESTATUS_IDEA_FILESTATUS_MERGED": "changed",
        "FILESTATUS_IDEA_FILESTATUS_MERGED_WITH_CONFLICTS": "special",
        "FILESTATUS_IDEA_FILESTATUS_MERGED_WITH_BOTH_CONFLICTS": "special",
        "FILESTATUS_IDEA_FILESTATUS_MERGED_WITH_PROPERTY_CONFLICTS": "special",
    }
    # key: (text colour, more attributes)
    wave = {"EFFECT_TYPE": 2}
    line = {"EFFECT_TYPE": 1}
    attributes = {
        "TEXT": ("fg", {"BACKGROUND": "bg"}),
        "DEFAULT_KEYWORD": ("keyword", {}),
        "DEFAULT_STRING": ("string", {}),
        "DEFAULT_VALID_STRING_ESCAPE": ("special", {}),
        "DEFAULT_INVALID_STRING_ESCAPE": ("special", {"EFFECT_COLOR": "error", **wave}),
        "DEFAULT_NUMBER": ("number", {}),
        "DEFAULT_CONSTANT": ("number", {}),
        "DEFAULT_IDENTIFIER": ("fg", {}),
        "DEFAULT_LOCAL_VARIABLE": ("fg", {}),
        "DEFAULT_REASSIGNED_LOCAL_VARIABLE": ("fg", {"EFFECT_COLOR": "faint", **line}),
        "DEFAULT_REASSIGNED_PARAMETER": ("property", {"EFFECT_COLOR": "faint", **line}),
        "DEFAULT_GLOBAL_VARIABLE": ("property", {}),
        "DEFAULT_PARAMETER": ("property", {"FONT_TYPE": 2}),
        "DEFAULT_FUNCTION_DECLARATION": ("function", {}),
        "DEFAULT_FUNCTION_CALL": ("function", {}),
        "DEFAULT_INSTANCE_METHOD": ("function", {}),
        "DEFAULT_STATIC_METHOD": ("function", {"FONT_TYPE": 2}),
        "DEFAULT_INSTANCE_FIELD": ("property", {}),
        "DEFAULT_STATIC_FIELD": ("property", {"FONT_TYPE": 2}),
        "DEFAULT_CLASS_NAME": ("type", {}),
        "DEFAULT_CLASS_REFERENCE": ("type", {}),
        "DEFAULT_INTERFACE_NAME": ("type", {}),
        "DEFAULT_PREDEFINED_SYMBOL": ("keyword", {}),
        "DEFAULT_METADATA": ("special", {}),
        "DEFAULT_LABEL": ("special", {}),
        "DEFAULT_LINE_COMMENT": ("comment", {"FONT_TYPE": 2}),
        "DEFAULT_BLOCK_COMMENT": ("comment", {"FONT_TYPE": 2}),
        "DEFAULT_DOC_COMMENT": ("comment", {"FONT_TYPE": 2}),
        "DEFAULT_DOC_MARKUP": ("comment", {}),
        "DEFAULT_DOC_COMMENT_TAG": ("tag", {"FONT_TYPE": 2}),
        "DEFAULT_DOC_COMMENT_TAG_VALUE": ("property", {"FONT_TYPE": 2}),
        "DEFAULT_OPERATION_SIGN": ("muted", {}),
        "DEFAULT_BRACES": ("muted", {}),
        "DEFAULT_BRACKETS": ("muted", {}),
        "DEFAULT_PARENTHS": ("muted", {}),
        "DEFAULT_COMMA": ("muted", {}),
        "DEFAULT_DOT": ("muted", {}),
        "DEFAULT_SEMICOLON": ("muted", {}),
        "DEFAULT_TAG": ("tag", {}),
        "DEFAULT_ATTRIBUTE": ("property", {}),
        "DEFAULT_ENTITY": ("special", {}),
        "DEFAULT_TEMPLATE_LANGUAGE_COLOR": ("fg", {}),
        "BAD_CHARACTER": ("error", {"EFFECT_COLOR": "error", **wave}),
        "MATCHED_BRACE_ATTRIBUTES": ("special", {"BACKGROUND": "hover", "FONT_TYPE": 1}),
        "UNMATCHED_BRACE_ATTRIBUTES": ("error", {"BACKGROUND": "removed_bg"}),
        "ERRORS_ATTRIBUTES": (None, {"EFFECT_COLOR": "error", **wave, "ERROR_STRIPE_COLOR": "error"}),
        "WARNING_ATTRIBUTES": (None, {"EFFECT_COLOR": "warning", **wave, "ERROR_STRIPE_COLOR": "warning"}),
        "INFO_ATTRIBUTES": (None, {"EFFECT_COLOR": "info", **wave, "ERROR_STRIPE_COLOR": "info"}),
        "GENERIC_SERVER_ERROR_OR_WARNING": (None, {"EFFECT_COLOR": "special", **wave, "ERROR_STRIPE_COLOR": "special"}),
        "TYPO": (None, {"EFFECT_COLOR": "tag", **wave}),
        "WRONG_REFERENCES_ATTRIBUTES": ("error", {}),
        "RUNTIME_ERROR": (None, {"EFFECT_COLOR": "error", **wave, "ERROR_STRIPE_COLOR": "error"}),
        "NOT_USED_ELEMENT_ATTRIBUTES": ("faint", {}),
        "DEPRECATED_ATTRIBUTES": (None, {"EFFECT_COLOR": "muted", "EFFECT_TYPE": 3}),
        "MARKED_FOR_REMOVAL_ATTRIBUTES": (None, {"EFFECT_COLOR": "error", "EFFECT_TYPE": 3}),
        "TODO_DEFAULT_ATTRIBUTES": ("special", {"FONT_TYPE": 3, "ERROR_STRIPE_COLOR": "special"}),
        "HYPERLINK_ATTRIBUTES": ("link", {"EFFECT_COLOR": "link", **line}),
        "FOLLOWED_HYPERLINK_ATTRIBUTES": ("tag", {"EFFECT_COLOR": "tag", **line}),
        "INACTIVE_HYPERLINK_ATTRIBUTES": (None, {"EFFECT_COLOR": "faint", **line}),
        "CTRL_CLICKABLE": ("link", {"EFFECT_COLOR": "link", **line}),
        "FOLDED_TEXT_ATTRIBUTES": ("muted", {"BACKGROUND": "raised"}),
        "DELETED_TEXT_ATTRIBUTES": (None, {"BACKGROUND": "removed_bg"}),
        "SEARCH_RESULT_ATTRIBUTES": (None, {"BACKGROUND": "match_dim", "ERROR_STRIPE_COLOR": "special"}),
        "WRITE_SEARCH_RESULT_ATTRIBUTES": (None, {"BACKGROUND": "match", "ERROR_STRIPE_COLOR": "special"}),
        "TEXT_SEARCH_RESULT_ATTRIBUTES": (None, {"BACKGROUND": "match", "ERROR_STRIPE_COLOR": "special"}),
        "IDENTIFIER_UNDER_CARET_ATTRIBUTES": (None, {"BACKGROUND": "selection_dim", "ERROR_STRIPE_COLOR": "accent"}),
        "WRITE_IDENTIFIER_UNDER_CARET_ATTRIBUTES": (None, {"BACKGROUND": "match_dim", "ERROR_STRIPE_COLOR": "special"}),
        "LIVE_TEMPLATE_ATTRIBUTES": (None, {"EFFECT_COLOR": "accent"}),
        "INLINE_PARAMETER_HINT": ("comment", {"BACKGROUND": "raised"}),
        "INLINE_PARAMETER_HINT_HIGHLIGHTED": ("fg", {"BACKGROUND": "hover"}),
        "INLINE_PARAMETER_HINT_CURRENT": ("fg", {"BACKGROUND": "selection"}),
        "INLAY_DEFAULT": ("comment", {"BACKGROUND": "raised"}),
        "INLAY_TEXT_WITHOUT_BACKGROUND": ("comment", {}),
        "INLINE_COMPLETION": ("faint", {}),
        "BREADCRUMBS_DEFAULT": ("muted", {}),
        "BREADCRUMBS_HOVERED": ("fg", {"BACKGROUND": "hover"}),
        "BREADCRUMBS_CURRENT": ("fg", {"BACKGROUND": "raised"}),
        "BREADCRUMBS_INACTIVE": ("faint", {}),
        "BREAKPOINT_ATTRIBUTES": (None, {"BACKGROUND": "removed_bg", "ERROR_STRIPE_COLOR": "removed"}),
        "EXECUTIONPOINT_ATTRIBUTES": (None, {"BACKGROUND": "selection"}),
        "NOT_TOP_FRAME_ATTRIBUTES": (None, {"BACKGROUND": "selection_dim"}),
        "DEBUGGER_INLINED_VALUES": ("comment", {"FONT_TYPE": 2}),
        "DEBUGGER_INLINED_VALUES_MODIFIED": ("special", {"FONT_TYPE": 2}),
        "DEBUGGER_INLINED_VALUES_EXECUTION_LINE": ("property", {"FONT_TYPE": 2}),
        "DIFF_INSERTED": (None, {"BACKGROUND": "added_bg", "ERROR_STRIPE_COLOR": "added"}),
        "DIFF_MODIFIED": (None, {"BACKGROUND": "changed_bg", "ERROR_STRIPE_COLOR": "changed"}),
        "DIFF_DELETED": (None, {"BACKGROUND": "removed_bg", "ERROR_STRIPE_COLOR": "removed"}),
        "DIFF_CONFLICT": (None, {"BACKGROUND": "match", "ERROR_STRIPE_COLOR": "special"}),
        "LINE_FULL_COVERAGE": ("added", {}),
        "LINE_PARTIAL_COVERAGE": ("tag", {}),
        "LINE_NONE_COVERAGE": ("removed", {}),
        "CONSOLE_NORMAL_OUTPUT": ("fg", {}),
        "CONSOLE_SYSTEM_OUTPUT": ("muted", {}),
        "CONSOLE_USER_INPUT": ("property", {"FONT_TYPE": 2}),
        "CONSOLE_ERROR_OUTPUT": ("error", {}),
        "LOG_ERROR_OUTPUT": ("error", {}),
        "LOG_WARNING_OUTPUT": ("warning", {}),
        "LOG_INFO_OUTPUT": ("info", {}),
        "LOG_DEBUG_OUTPUT": ("muted", {}),
        "LOG_VERBOSE_OUTPUT": ("comment", {}),
        "LOG_EXPIRED_ENTRY": ("faint", {}),
    }
    # languages and tools that do not follow the DEFAULT_ colours above
    others = {
        "special": "ANNOTATION_NAME_ATTRIBUTES CSS.IMPORTANT XML_ENTITY_REFERENCE"
        " HTML_ENTITY_REFERENCE REGEXP.META REGEXP.ESC_CHARACTER REGEXP.QUOTE_CHARACTER"
        " REGEXP.REDUNDANT_ESCAPE PROPERTIES.INVALID_STRING_ESCAPE YAML_ANCHOR NG.SIGNAL"
        " CUSTOM_VALID_STRING_ESCAPE_ATTRIBUTES KOTLIN_LABEL",
        "property": "ANNOTATION_ATTRIBUTE_NAME_ATTRIBUTES PROPERTIES.KEY XML_ATTRIBUTE_NAME"
        " HTTP_REQUEST_PARAMETER_NAME KOTLIN_NAMED_ARGUMENT TEMPLATE_VARIABLE_ATTRIBUTES"
        " JS.GLOBAL_VARIABLE CUSTOM_KEYWORD4_ATTRIBUTES HAML_ID",
        "keyword": "CUSTOM_KEYWORD1_ATTRIBUTES JSP_DIRECTIVE_NAME SASS_DIRECTIVE"
        " VELOCITY_DIRECTIVE VELOCITY_KEYWORD XPATH.KEYWORD",
        "string": "CUSTOM_STRING_ATTRIBUTES HTML_ATTRIBUTE_VALUE CSS.URL JS.REGEXP"
        " MARKDOWN_CODE_SPAN",
        "number": "CSS.COLOR CUSTOM_KEYWORD2_ATTRIBUTES",
        "function": "JS.GLOBAL_FUNCTION JS.INSTANCE_MEMBER_FUNCTION XPATH.FUNCTION"
        " IntelliJComposableCallTextAttributes BASH.EXTERNAL_COMMAND",
        "type": "TYPE_PARAMETER_NAME_ATTRIBUTES KOTLIN_TYPE_PARAMETER TS.TYPE_PARAMETER"
        " CUSTOM_KEYWORD3_ATTRIBUTES HAML_CLASS JS.JSX_CLIENT_COMPONENT MERMAID_EDGE"
        " MERMAID_GENERIC MERMAID_TITLE SQL_SYNTHETIC_ENTITY",
        "tag": "HTML_TAG_NAME XML_TAG_NAME HTML_CUSTOM_TAG_NAME XML_CUSTOM_TAG_NAME"
        " XML_PROLOGUE HAML_TAG SASS_RULE REGEXP.CHAR_CLASS XPATH.XPATH_NAME",
        "muted": "HTML_TAG XML_TAG REGEXP.BRACES REGEXP.BRACKETS REGEXP.PARENTHS",
        "comment": "HAML_COMMENT SASS_COMMENT",
        "link": "DOC_COMMENT_LINK MARKDOWN_AUTO_LINK MARKDOWN_LINK_TEXT",
        "fg": "KOTLIN_MUTABLE_VARIABLE",
        "added": "COMPOSE_SERVICE_STATUS_SUCCESS KUBERNETES_POD_STATUS_SUCCESS",
    }
    for role, keys in others.items():
        attributes |= {key: (role, {}) for key in keys.split()}
    for key in (
        "KOTLIN_SMART_CAST_RECEIVER KOTLIN_SMART_CAST_VALUE KOTLIN_SMART_CONSTANT"
        " TS.TYPE_GUARD INJECTED_LANGUAGE_FRAGMENT DUPLICATE_FROM_SERVER"
        " TERMINAL_COMMAND_TO_RUN_USING_IDE MATCHED_TAG_NAME"
    ).split():
        attributes[key] = (None, {"BACKGROUND": "hover"})
    for i, role in enumerate(("accent", "string", "type", "number", "function")):
        attributes[f"RAINBOW_COLOR{i}"] = (role, {})
    attributes |= {
        "BLOCK_TERMINAL_SEARCH_ENTRY": ("fg", {"BACKGROUND": "match_dim"}),
        "BLOCK_TERMINAL_CURRENT_SEARCH_ENTRY": ("fg", {"BACKGROUND": "match"}),
        "CONSOLE_RANGE_TO_EXECUTE": (None, {"EFFECT_COLOR": "accent"}),
        "TEXT_STYLE_WARNING": (None, {"EFFECT_COLOR": "warning", **wave}),
        "DEFAULT_HIGHLIGHTED_REFERENCE": ("string", {}),
    }
    # the terminal has two sets of keys, old (console, runs) and new (blocks)
    names = [("BLACK", "normal", "black"), ("WHITE", "bright", "white")]
    names += [("GRAY", "normal", "white"), ("DARKGRAY", "bright", "black")]
    for ansi in ANSI[1:7]:
        names += [(ansi.upper(), "normal", ansi), (f"{ansi.upper()}_BRIGHT", "bright", ansi)]
    terminal = {f"CONSOLE_{key}_OUTPUT": t[kind][ansi] for key, kind, ansi in names}
    for ansi in ANSI:
        terminal[f"BLOCK_TERMINAL_{ansi.upper()}"] = t["normal"][ansi]
        terminal[f"BLOCK_TERMINAL_{ansi.upper()}_BRIGHT"] = t["bright"][ansi]

    def option(key, value):
        return f"        <option name={quoteattr(key)} value={quoteattr(str(value))}/>"

    def colour(role):
        return r[role][1:]

    lines = [
        f'<scheme name="{name}" version="142" parent_scheme="Darcula">',
        "  <colors>",
    ]
    for key, role in colours.items():
        lines.append(option(key, colour(role) if role else "").replace("        ", "    ", 1))
    lines += [
        f'    <option name="BLOCK_TERMINAL_DEFAULT_BACKGROUND" value="{t["background"][1:]}"/>',
        f'    <option name="BLOCK_TERMINAL_DEFAULT_FOREGROUND" value="{t["foreground"][1:]}"/>',
        "  </colors>",
        "  <attributes>",
    ]
    for key, (text, more) in attributes.items():
        values = {"FOREGROUND": text, **more} if text else more
        lines += [f'    <option name="{key}">', "      <value>"]
        lines += [
            option(k, v if isinstance(v, int) else colour(v)) for k, v in values.items()
        ]
        lines += ["      </value>", "    </option>"]
    for key, value in terminal.items():
        lines += [
            f'    <option name="{key}">',
            "      <value>",
            option("FOREGROUND", value[1:]),
            "      </value>",
            "    </option>",
        ]
    return "\n".join([*lines, "  </attributes>", "</scheme>", ""])


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    palettes, out = Path(sys.argv[1]), Path(sys.argv[2])

    def write(path, content):
        if not isinstance(content, str):
            content = json.dumps(content, indent=2) + "\n"
        path = out / path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)

    names = sorted(p.stem for p in palettes.glob("*.json"))
    contributed, providers = [], []
    for name in names:
        r = roles(json.loads((palettes / f"{name}.json").read_text())["dark"])
        write(f"vscode/extension/themes/{name}.json", vscode(name, r))
        contributed.append(
            {"label": name, "uiTheme": "vs-dark", "path": f"./themes/{name}.json"}
        )
        write(f"intellij/themes/{name}.theme.json", intellij_ui(name, f"{name}.xml", r))
        write(f"intellij/themes/{name}.xml", intellij_editor(name, r))
        providers.append(
            f'    <themeProvider id="ch.plasbea.theme.{name}" path="/themes/{name}.theme.json"/>'
        )

    write(
        "vscode/extension/package.json",
        {
            "name": "plasbeach-theme",
            "displayName": "plasbeach",
            "description": "Dark purple themes, same colours as the plasbeach desktop",
            "publisher": "plasbeach",
            "version": VERSION,
            "engines": {"vscode": "^1.80.0"},
            "categories": ["Themes"],
            "contributes": {
                "themes": contributed,
                # used until another theme is picked in the settings
                "configurationDefaults": {"workbench.colorTheme": "plasbeach"},
            },
        },
    )
    # what VS Code wants around the extension in a .vsix
    write(
        "vscode/extension.vsixmanifest",
        f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="plasbeach-theme" Version="{VERSION}" Publisher="plasbeach"/>
    <DisplayName>plasbeach</DisplayName>
    <Description>Dark purple themes, same colours as the plasbeach desktop</Description>
    <Categories>Themes</Categories>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
  </Assets>
</PackageManifest>
""",
    )
    write(
        "vscode/[Content_Types].xml",
        """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="json" ContentType="application/json"/>
  <Default Extension="vsixmanifest" ContentType="text/xml"/>
</Types>
""",
    )
    write(
        "intellij/META-INF/plugin.xml",
        "\n".join(
            [
                "<idea-plugin>",
                "  <id>ch.plasbea.theme</id>",
                "  <name>plasbeach theme</name>",
                f"  <version>{VERSION}</version>",
                "  <vendor>plasbeach</vendor>",
                "  <description>Dark purple themes, same colours as the plasbeach desktop.</description>",
                "  <!-- Islands Dark, the parent theme, came with 2025.3 -->",
                '  <idea-version since-build="253"/>',
                "  <depends>com.intellij.modules.platform</depends>",
                '  <extensions defaultExtensionNs="com.intellij">',
                *providers,
                "  </extensions>",
                "</idea-plugin>",
                "",
            ]
        ),
    )


if __name__ == "__main__":
    main()
