# plasbeach themes for VS Code and IntelliJ, one per profile in assets/palettes.
# Colours: build.py. To install one by hand:
#   nix build ~/nixos#editor-themes
#   result/plasbeach-vscode.vsix    VS Code: Extensions > ... > Install from VSIX
#   result/plasbeach-intellij.jar   IntelliJ: Plugins > gear > Install Plugin from Disk
{
  runCommandLocal,
  python3,
  zip,
}:

runCommandLocal "plasbeach-editor-themes"
  {
    version = "1.0.0"; # same as VERSION in build.py
    nativeBuildInputs = [
      python3
      zip
    ];
  }
  ''
    python3 ${./build.py} ${../palettes} .
    mkdir -p $out

    (cd intellij && zip -qrX $out/plasbeach-intellij.jar .)
    (cd vscode && zip -qrX $out/plasbeach-vscode.vsix .)
  ''
