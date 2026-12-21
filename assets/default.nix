# Personal look from the plasbeach repo (www.plasbea.ch):
#   fonts/GothicTerminal-Regular.ttf  theme/gothic-terminal-source/dist/
#   wallpapers/postiers.webp          "Dainbramage - Home of the Postiers.png"
#                                     (6400x4000 original, saved as 3840x2400 webp)
#   logo/plasbeach-logo.png           site/public/favicon.svg ("P_" pixel logo),
#                                     rendered at 512px with its neon glow
# Re-copy them from there when they change.
{ runCommandLocal }:

runCommandLocal "plasbeach-assets" { } ''
  install -Dm644 ${./fonts/GothicTerminal-Regular.ttf} $out/share/fonts/truetype/GothicTerminal-Regular.ttf
  install -Dm644 ${./wallpapers/postiers.webp} $out/share/wallpapers/postiers.webp
  install -Dm644 ${./logo/plasbeach-logo.png} $out/share/plasbeach/logo.png
''
