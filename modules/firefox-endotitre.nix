# Only on plasbeach's own machine: Firefox opens on Endotitre, in the first
# window and in every new tab. Private windows keep Firefox's own page.
#
# Firefox has no setting for a website as the new tab page, so its autoconfig
# (mozilla.cfg, run at every start) sets it from the inside. Firefox also keeps
# the next new tab ready in the background, but only for its own page: that is
# turned back on here, so Endotitre is already loaded when the tab opens.
{ ... }:

let
  url = "https://www.plasbea.ch/endotitre/";
  refreshMinutes = 10; # reload the waiting tab, so its mails and events are recent
in
{
  programs.firefox.autoConfig = ''
    // Endotitre as home page and new tab
    defaultPref("browser.startup.homepage", "${url}");
    // makes private windows keep about:privatebrowsing
    defaultPref("browser.newtab.extensionControlled", true);
    defaultPref("browser.newtab.privateAllowed", false);
    const endotitreLog = (e) => Services.console.logStringMessage("endotitre new tab: " + e);
    try {
      const url = "${url}";
      const onStartup = () => {
        Services.obs.removeObserver(onStartup, "final-ui-startup");
        try {
          const { AboutNewTab } = ChromeUtils.importESModule("resource:///modules/AboutNewTab.sys.mjs");
          AboutNewTab.newTabURL = url;

          const { NewTabPagePreloading: preloading } = ChromeUtils.importESModule(
            "moz-src:///browser/components/tabbrowser/NewTabPagePreloading.sys.mjs"
          );
          const { BrowserWindowTracker } = ChromeUtils.importESModule(
            "resource:///modules/BrowserWindowTracker.sys.mjs"
          );
          const load = (browser) =>
            browser.loadURI(Services.io.newURI(url), {
              triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
            });

          Object.defineProperty(preloading, "enabled", {
            get() {
              return this.prefEnabled && this.newTabEnabled;
            },
          });

          // The waiting tab may be stuck on the login page (signed in since) or
          // on an error (no wifi yet at startup): load it again when it opens.
          const getPreloadedBrowser = preloading.getPreloadedBrowser;
          preloading.getPreloadedBrowser = function (window) {
            const browser = getPreloadedBrowser.call(this, window);
            if (
              browser &&
              window.BROWSER_NEW_TAB_URL == url &&
              !browser.webProgress?.isLoadingDocument &&
              !browser.documentURI?.spec.startsWith(url)
            ) {
              load(browser);
            }
            return browser;
          };

          // Have one ready from the start, not only after the first new tab.
          Services.obs.addObserver(
            (window) => preloading.maybeCreatePreloadedBrowser(window),
            "browser-delayed-startup-finished"
          );

          const timer = Components.classes["@mozilla.org/timer;1"]
            .createInstance(Components.interfaces.nsITimer);
          timer.initWithCallback(
            () => {
              for (const window of BrowserWindowTracker.orderedWindows) {
                const browser = window.gBrowser?.preloadedBrowser;
                if (browser && window.BROWSER_NEW_TAB_URL == url) {
                  load(browser);
                }
              }
            },
            ${toString refreshMinutes} * 60 * 1000,
            timer.TYPE_REPEATING_SLACK
          );
          // the timer stops if nothing holds on to it
          preloading.endotitreTimer = timer;
        } catch (e) {
          endotitreLog(e);
        }
      };
      Services.obs.addObserver(onStartup, "final-ui-startup");
    } catch (e) {
      endotitreLog(e);
    }
  '';
}
