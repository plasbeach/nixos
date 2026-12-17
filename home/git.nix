{ ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = "plastic";
      user.email = "arnaud@nager.dev";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  programs.gh.enable = true;
}
