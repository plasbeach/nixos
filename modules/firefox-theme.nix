# plasbeach Firefox theme (assets/firefox-theme), on by default in every
# Firefox profile (feature firefoxTheme, see features.nix).
#
# Release Firefox only installs add-ons signed by Mozilla, so the theme can't go
# through ExtensionSettings. Instead Firefox's autoconfig (mozilla.cfg, run at
# every start) loads it as a temporary add-on, the way about:debugging does, and
# registers userChrome.css (Gothic Terminal tab titles) for the browser window.
# Picking another theme in about:addons lasts until the next restart.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  theme = ../assets/firefox-theme;
in
{
  config = lib.mkIf config.features.firefoxTheme {
    programs.firefox = {
      # autoconfig needs to reach Firefox internals (AddonManager)
      package = pkgs.firefox.override {
        extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
      };

      autoConfig = ''
        // plasbeach theme
        const plasbeachLog = (e) => Services.console.logStringMessage("plasbeach theme: " + e);
        try {
          const { AddonManager } = ChromeUtils.importESModule("resource://gre/modules/AddonManager.sys.mjs");
          const onStartup = () => {
            Services.obs.removeObserver(onStartup, "final-ui-startup");
            const dir = Components.classes["@mozilla.org/file/local;1"]
              .createInstance(Components.interfaces.nsIFile);
            dir.initWithPath("${theme}");
            AddonManager.installTemporaryAddon(dir).catch(plasbeachLog);

            const sss = Components.classes["@mozilla.org/content/style-sheet-service;1"]
              .getService(Components.interfaces.nsIStyleSheetService);
            sss.loadAndRegisterSheet(Services.io.newURI("file://${theme}/userChrome.css"), sss.USER_SHEET);
          };
          Services.obs.addObserver(onStartup, "final-ui-startup");
        } catch (e) {
          plasbeachLog(e);
        }
      '';
    };
  };
}
