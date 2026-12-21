# Only on plasbeach's own machine: git identity, school tools.
{ pkgs, ... }:

{
  programs.git.settings.user = {
    name = "plastic";
    email = "arnaud@nager.dev";
  };

  home.packages = with pkgs; [
    geogebra6
    typst
  ];

  # Typst lecture-notes template (HEIA-FR / HES-SO), usable from any document:
  #   #import "@local/lesson-template:0.1.0": *
  xdg.dataFile."typst/packages/local/lesson-template/0.1.0".source =
    ../assets/typst/lesson-template;
}
