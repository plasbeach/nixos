# The plasbeach cursors (neon, crystal, diamond, pixel) in the colours of the
# default profile, drawn by plasbeach_cursors.py. For the other profiles the
# desktop shell draws them again on the laptop (home/beach-shell/scripts/cursor.py).
{
  runCommandLocal,
  python3,
  resvg,
}:

runCommandLocal "plasbeach-cursors"
  {
    nativeBuildInputs = [
      (python3.withPackages (ps: [ ps.pillow ]))
      resvg
    ];
  }
  ''
    python3 ${./plasbeach_cursors.py} ${../palettes/plasbeach.json} $out/share/icons
  ''
