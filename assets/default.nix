# Personal look from the plasbeach repo (www.plasbea.ch):
#   fonts/GothicTerminal-Regular.ttf  theme/gothic-terminal-source/dist/
#   wallpapers/postiers.webp          "Dainbramage - Home of the Postiers.png"
#                                     (6400x4000 original, saved as 3840x2400 webp)
#   logo/plasbeach-logo.png           site/public/favicon.svg without its background,
#                                     rendered at 1024px with its neon glow
#                                     (.svg: same without background, greeter)
#   logo/plasbeach-logo-small.svg     theme/logo/logo-one-step.svg without background
#                                     and glow, thicker lines to stay readable small
#   logo/plasbeach-avatar.png         the simplified logo, padded on the background
# Re-copy them from there when they change.
{ runCommandLocal }:

runCommandLocal "plasbeach-assets" { } ''
  install -Dm644 ${./fonts/GothicTerminal-Regular.ttf} $out/share/fonts/truetype/GothicTerminal-Regular.ttf
  install -Dm644 ${./wallpapers/postiers.webp} $out/share/wallpapers/postiers.webp
  install -Dm644 ${./logo/plasbeach-logo.png} $out/share/plasbeach/logo.png
  install -Dm644 ${./logo/plasbeach-logo.svg} $out/share/plasbeach/logo.svg
  install -Dm644 ${./logo/plasbeach-logo-small.svg} $out/share/plasbeach/logo-small.svg
  install -Dm644 ${./logo/plasbeach-avatar.png} $out/share/plasbeach/avatar.png
''
