# git + GitHub CLI. Name and email: `git config --global user.name/user.email`
# (plasbeach's are in home/plasbeach.nix).
{ ... }:

{
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  programs.gh.enable = true;
}
