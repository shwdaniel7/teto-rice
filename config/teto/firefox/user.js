// Teto: ativa o userChrome/userContent
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("svg.context-properties.content.enabled", true);
user_pref("browser.compactmode.show", true);
user_pref("browser.uidensity", 1);
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("layout.css.prefers-color-scheme.content-override", 0);
user_pref("browser.tabs.drawInTitlebar", true);

// Video: YouTube em H.264, que a HD 4000 decodifica
user_pref("media.hardware-video-decoding.force-enabled", true);
user_pref("media.ffmpeg.vaapi.enabled", true);
user_pref("media.av1.enabled", false);
user_pref("media.mediasource.vp9.enabled", false);
