# Firefox remembers no visited pages, downloads, searches or form entries.
# Cookies, saved logins, bookmarks and the open tabs are kept.
{ ... }:

{
  programs.firefox.policies = {
    # visited pages and downloads
    Preferences."places.history.enabled" = {
      Value = false;
      Status = "locked";
    };
    # searches and form entries
    DisableFormHistory = true;
  };
}
