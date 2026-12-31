{...}: {
  # -- network
  "network.trr.mode" = 2;
  "network.trr.uri" = "https://dns.cloudflare.com/dns-query";
  "network.proxy.type" = 0;

  # -- zen layout and ui
  "zen.view.sidebar-expanded" = true;
  "zen.view.use-single-toolbar" = true;
  "zen.view.compact.enable-at-startup" = true;
  "zen.view.compact.toolbar-flash-popup" = true;
  "zen.view.drag-window-from-content" = false;
  "zen.view.show-newtab-button-top" = false;
  "zen.tabs.show-newtab-vertical" = true;
  "zen.urlbar.behavior" = "floating-on-type";
  "browser.uidensity" = 1;
  "browser.toolbars.bookmarks.visibility" = "never";

  # -- zen tabs and workspaces
  "zen.glance.enabled" = true;
  "zen.glance.activation-method" = "alt";
  "zen.workspaces.continue-where-left-off" = true;
  "zen.workspaces.separate-essentials" = true;
  "zen.workspaces.open-new-tab-if-last-unpinned-tab-is-closed" = false;
  "zen.tabs.ctrl-tab.ignore-essential-tabs" = true;
  "zen.tabs.ctrl-tab.ignore-pending-tabs" = false;
  "zen.tabs.select-recently-used-on-close" = false;
  "zen.mods.auto-update" = true;

  # -- tabs and session
  "browser.link.open_newwindow" = 3;
  "browser.link.open_newwindow.override.external" = -1;
  "browser.tabs.loadInBackground" = true;
  "browser.ctrlTab.sortByRecentlyUsed" = false;
  "browser.tabs.dragDrop.createGroup.enabled" = true;
  "browser.tabs.warnOnClose" = false;
  "browser.warnOnQuitShortcut" = true;
  "browser.tabs.closeWindowWithLastTab" = true;
  "browser.sessionstore.resume_from_crash" = true;
  "browser.sessionstore.restore_on_demand" = true;
  "browser.sessionstore.restore_pinned_tabs_on_demand" = true;

  # -- containers, search, and forms
  "privacy.userContext.ui.enabled" = true;
  "privacy.userContext.enabled" = true;
  "browser.search.separatePrivateDefault.ui.enabled" = false;
  "browser.search.showOneOffButtons" = false;
  "browser.translations.automaticallyPopup" = false;
  "browser.urlbar.focusOnNewTab" = true;
  "signon.rememberSignons" = true;
  "browser.formfill.enable" = true;
  "browser.aboutConfig.showWarning" = false;

  # -- accessibility and page appearance
  "accessibility.browsewithcaret" = false;
  "accessibility.typeaheadfind" = false;
  "general.autoScroll" = true;
  "general.smoothScroll" = true;
  "widget.gtk.overlay-scrollbars.enabled" = true;
  "layout.css.always_underline_links" = false;
  "browser.zoom.full" = true;
  "browser.display.document_color_use" = 1;
  "font.default.x-western" = "serif";
  "font.name.serif.x-western" = "JetBrainsMono Nerd Font Propo";
  "font.size.variable.x-western" = 16;
  "media.hardwaremediakeys.enabled" = true;

  # -- media and performance
  "media.videocontrols.picture-in-picture.video-toggle.enabled" = true;
  "media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled" = false;
  "browser.preferences.defaultPerformanceSettings.enabled" = true;
  "browser.cache.disk.enable" = true;
  "browser.sessionstore.interval" = 15000;

  # -- safety and platform integration
  "browser.safebrowsing.malware.enabled" = true;
  "browser.safebrowsing.phishing.enabled" = true;
  "widget.disable-workspace-management" = true;

  # -- clipboard and mouse
  "middlemouse.paste" = false; # -- breaks middle mouse drag in figma
  "clipboard.autocopy" = false;
}
