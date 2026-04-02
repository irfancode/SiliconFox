//
/*
 *  SiliconFox - Firefox Optimized for Apple Silicon
 *  "Speed of Silicon, Privacy of Fox"
 *
 *  Version: 1.0.0
 *  Author: Irfan
 *  GitHub: https://github.com/irfan/SiliconFox
 *
 *  Built for: MacBook Air/Pro M1, M2, M3, M4 series
 *  Based on: Betterfox (https://github.com/yokoffing/Betterfox)
 *
 *  INSTALLATION:
 *  1. Close Firefox completely
 *  2. Copy this file to your Firefox profile folder
 *  3. Restart Firefox
 *
 *  EASIEST WAY: Run the installer script!
 *  Open Terminal and paste:
 *  curl -fsSL https://raw.githubusercontent.com/irfan/SiliconFox/main/installer/install.sh | bash
 */

/****************************************************************************
 * SECTION: FASTFOX - APPLE SILICON OPTIMIZED                               *
 ****************************************************************************/

/** GENERAL ***/
// Controls how often content is notified of changes (microseconds)
// 100000 = 100ms - balances responsiveness with CPU usage on Apple Silicon
user_pref("content.notify.interval", 100000);

/** GFX - APPLE SILICON TUNED ***/
// Metal backend is default on macOS - these optimize the GPU cache
user_pref("gfx.canvas.accelerated.cache-size", 512);
user_pref("gfx.content.skia-font-cache-size", 20);
// Enable WebRender compositor for smoother rendering on Apple Silicon
user_pref("gfx.webrender.compositor", true);
user_pref("gfx.webrender.compositor.force-enabled", true);
// Ensure hardware acceleration is ON (critical for M-series performance)
user_pref("layers.acceleration.force-enabled", true);
// Use Apple's Metal API for video decoding (M-series hardware decode)
user_pref("media.gpu-process-decoder", true);
// Enable AV1 hardware decoding on Apple Silicon
user_pref("media.av1.enabled", true);

/** DISK CACHE - APPLE SILICON SSD OPTIMIZED ***/
// M-series has blazing fast SSD - small disk cache improves repeat visits
user_pref("browser.cache.disk.enable", true);
user_pref("browser.cache.disk.capacity", 512000); // 512MB - balanced for fast SSD
user_pref("browser.cache.disk.smart_size.enabled", true);
user_pref("browser.cache.disk.smart_size.first_run", false);

/** MEMORY CACHE - 8GB RAM CONSCIOUS ***/
user_pref("browser.cache.memory.capacity", -1); // -1 = auto-manage (smart for 8GB)
user_pref("browser.sessionhistory.max_total_viewers", 3); // Reduced from 4 for 8GB

/** MEDIA CACHE ***/
user_pref("media.memory_cache_max_size", 65536);
user_pref("media.cache_readahead_limit", 7200);
user_pref("media.cache_resume_threshold", 3600);

/** IMAGE CACHE ***/
user_pref("image.mem.decode_bytes_at_a_time", 32768);
// Optimize image handling for Retina display
user_pref("image.mem.shared", true);
user_pref("image.downscale-during-decode.enabled", true);

/** NETWORK ***/
user_pref("network.http.max-connections", 1800);
user_pref("network.http.max-persistent-connections-per-server", 10);
user_pref("network.http.max-urgent-start-excessive-connections-per-host", 5);
user_pref("network.http.pacing.requests.enabled", false);
user_pref("network.dnsCacheExpiration", 3600);
user_pref("network.dnsCacheEntries", 1000);
user_pref("network.ssl_tokens_cache_capacity", 10240);

/** SPECULATIVE LOADING - THERMAL AWARE ***/
// Disable to reduce background CPU usage and thermal load on fanless M1/M2 Air
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.dns.disablePrefetchFromHTTPS", true);
user_pref("browser.urlbar.speculativeConnect.enabled", false);
user_pref("browser.places.speculativeConnect.enabled", false);
user_pref("network.prefetch-next", false);
user_pref("network.predictor.enabled", false);
user_pref("network.predictor.enable-prefetch", false);

/** PROCESS MANAGEMENT - 8GB RAM OPTIMIZED ***/
// Limit content processes to balance performance and memory on 8GB
user_pref("dom.ipc.processCount", 4);
user_pref("dom.ipc.processCount.web", 4);
// Enable GPU process for hardware acceleration
user_pref("gfx.webrender.enabled", true);
user_pref("media.hardware-video-decoding.enabled", true);
// Enable Fission (site isolation) - M-series handles it well
user_pref("fission.autostart", true);

/** TAB MANAGEMENT ***/
// Unload inactive tabs to save memory on 8GB system
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("browser.tabs.min_inactive_duration_before_unload", 600000); // 10 min

/** EXPERIMENTAL ***/
user_pref("layout.css.grid-template-masonry-value.enabled", true);

/****************************************************************************
 * SECTION: SECUREFOX                                                       *
 ****************************************************************************/

/** TRACKING PROTECTION ***/
user_pref("browser.contentblocking.category", "strict");
user_pref("browser.download.start_downloads_in_tmp_dir", true);
user_pref("browser.helperApps.deleteTempFileOnExit", true);
user_pref("browser.uitour.enabled", false);
user_pref("privacy.globalprivacycontrol.enabled", true);

/** OCSP & CERTS ***/
user_pref("security.OCSP.enabled", 1);
user_pref("security.pki.crlite_mode", 2);
user_pref("security.remote_settings.crlite_filters.enabled", true);

/** SSL / TLS ***/
user_pref("security.ssl.treat_unsafe_negotiation_as_broken", true);
user_pref("browser.xul.error_pages.expert_bad_cert", true);
user_pref("security.tls.enable_0rtt_data", false);
user_pref("security.tls.version.max", 4);

/** DISK AVOIDANCE ***/
user_pref("browser.privatebrowsing.forceMediaMemoryCache", true);
user_pref("browser.sessionstore.interval", 60000);

/** SHUTDOWN & SANITIZING ***/
user_pref("browser.privatebrowsing.resetPBM.enabled", true);
user_pref("privacy.history.custom", true);

/** SEARCH / URL BAR ***/
user_pref("browser.urlbar.trimHttps", true);
user_pref("browser.urlbar.untrimOnUserInteraction.featureGate", true);
user_pref("browser.search.separatePrivateDefault.ui.enabled", true);
user_pref("browser.urlbar.update2.engineAliasRefresh", true);
user_pref("browser.search.suggest.enabled", false);
user_pref("browser.urlbar.quicksuggest.enabled", false);
user_pref("browser.urlbar.groupLabels.enabled", false);
user_pref("browser.formfill.enable", false);
user_pref("network.IDN_show_punycode", true);

/** PASSWORDS ***/
user_pref("signon.formlessCapture.enabled", false);
user_pref("signon.privateBrowsingCapture.enabled", false);
user_pref("network.auth.subresource-http-auth-allow", 1);
user_pref("editor.truncate_user_pastes", false);

/** MIXED CONTENT + CROSS-SITE ***/
user_pref("security.mixed_content.block_display_content", true);
user_pref("pdfjs.enableScripting", false);

/** EXTENSIONS ***/
user_pref("extensions.enabledScopes", 5);

/** HEADERS / REFERERS ***/
user_pref("network.http.referer.XOriginTrimmingPolicy", 2);

/** CONTAINERS ***/
user_pref("privacy.userContext.ui.enabled", true);
user_pref("privacy.userContext.enabled", true);

/** SAFE BROWSING ***/
user_pref("browser.safebrowsing.malware.enabled", true);
user_pref("browser.safebrowsing.phishing.enabled", true);
user_pref("browser.safebrowsing.downloads.remote.enabled", true);
user_pref("browser.safebrowsing.downloads.remote.block_potentially_unwanted", true);
user_pref("browser.safebrowsing.downloads.remote.block_uncommon", true);

/** MOZILLA ***/
user_pref("permissions.default.desktop-notification", 2);
user_pref("permissions.default.geo", 2);
user_pref("geo.provider.network.url", "https://beacondb.net/v1/geolocate");
user_pref("browser.search.update", false);
user_pref("permissions.manager.defaultsUrl", "");
user_pref("extensions.getAddons.cache.enabled", false);

/** TELEMETRY ***/
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.server", "data:,");
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("toolkit.telemetry.newProfilePingEnabled", false);
user_pref("toolkit.telemetry.shutdownPingSender.enabled", false);
user_pref("toolkit.telemetry.updatePing.enabled", false);
user_pref("toolkit.telemetry.bhrPing.enabled", false);
user_pref("toolkit.telemetry.firstShutdownPing.enabled", false);
user_pref("toolkit.telemetry.coverage.opt-out", true);
user_pref("toolkit.coverage.opt-out", true);
user_pref("toolkit.coverage.endpoint.base", "");
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
user_pref("datareporting.usage.uploadEnabled", false);

/** EXPERIMENTS ***/
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
user_pref("app.normandy.api_url", "");

/** CRASH REPORTS ***/
user_pref("breakpad.reportURL", "");
user_pref("browser.tabs.crashReporting.sendReport", false);

/** AI FEATURES ***/
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.chat.menu", false);
user_pref("browser.ml.linkPreview.enabled", false);
user_pref("browser.tabs.groups.smart.enabled", false);

/****************************************************************************
 * SECTION: PESKYFOX                                                        *
 ****************************************************************************/

/** MOZILLA UI ***/
user_pref("browser.privatebrowsing.vpnpromourl", "");
user_pref("extensions.getAddons.showPane", false);
user_pref("extensions.htmlaboutaddons.recommendations.enabled", false);
user_pref("browser.discovery.enabled", false);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);
user_pref("browser.preferences.moreFromMozilla", false);
user_pref("browser.aboutConfig.showWarning", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.profiles.enabled", true);

/** THEME ADJUSTMENTS ***/
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.compactmode.show", true);
user_pref("browser.privateWindowSeparation.enabled", false);

/** FULLSCREEN NOTICE ***/
user_pref("full-screen-api.transition-duration.enter", "0 0");
user_pref("full-screen-api.transition-duration.leave", "0 0");
user_pref("full-screen-api.warning.timeout", 0);

/** URL BAR ***/
user_pref("browser.urlbar.unitConversion.enabled", true);
user_pref("browser.urlbar.trending.featureGate", false);
user_pref("dom.text_fragments.create_text_fragment.enabled", true);
user_pref("browser.urlbar.scotchBonnet.enableOverride", false);

/** NEW TAB PAGE ***/
user_pref("browser.newtabpage.activity-stream.default.sites", "");
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.urlbar.suggest.topsites", false);

/** POCKET ***/
user_pref("extensions.pocket.enabled", false);

/** DOWNLOADS ***/
user_pref("browser.download.manager.addToRecentDocs", false);

/** PDF ***/
user_pref("browser.download.open_pdf_attachments_inline", true);

/** TAB BEHAVIOR ***/
user_pref("browser.bookmarks.openInTabClosesMenu", false);
user_pref("browser.menu.showViewImageInfo", true);
user_pref("findbar.highlightAll", true);
user_pref("layout.word_select.eat_space_to_next_word", false);

/****************************************************************************
 * SECTION: APPLE SILICON SPECIFIC                                          *
 ****************************************************************************/

/** MEMORY MANAGEMENT ***/
user_pref("browser.sessionstore.max_tabs_undo", 5);
user_pref("browser.sessionstore.privacy_level", 2);
user_pref("javascript.options.mem.gc_delay", 1000);
user_pref("javascript.options.mem.high_water_mark", 64);
user_pref("media.memory_caches_combined_limit_kb", 524288);

/** APPLE SILICON NATIVE ***/
user_pref("dom.ipc.processPriorityManager.enabled", true);
user_pref("dom.ipc.processPriorityManager.backgroundUsesEcoQoS", true);
user_pref("font.name.sans-serif.x-western", "SF Pro Text");
user_pref("font.name.serif.x-western", "SF Serif");
user_pref("font.name.monospace.x-western", "SF Mono");

/** THERMAL MANAGEMENT ***/
user_pref("dom.ipc.processPriorityManager.backgroundLRUProcessModels", 4);
user_pref("dom.ipc.processPriorityManager.backgroundPerceivableUsesEcoQoS", true);
user_pref("toolkit.cosmeticAnimations.enabled", true);

/** BATTERY OPTIMIZATION ***/
user_pref("dom.min_background_timeout_value", 10000);
user_pref("dom.ipc.processPriorityManager.fgHighPriorityMaxProcessCount", 2);

/** FIREFOX SYNC ***/
user_pref("identity.fxaccounts.enabled", false);
user_pref("browser.firefox-view.feature-tour", "{\"screen\":\"\",\"complete\":true}");

/** HTTPS-ONLY MODE ***/
user_pref("dom.security.https_only_mode", true);
user_pref("dom.security.https_only_mode_error_page_user_suggestions", true);

/** DNS-OVER-HTTPS (DoH) ***/
user_pref("network.trr.mode", 3);
user_pref("network.trr.max-fails", 5);
user_pref("network.trr.uri", "https://mozilla.cloudflare-dns.com/dns-query");

/** COOKIE SETTINGS ***/
user_pref("network.cookie.cookieBehavior", 5);
user_pref("network.cookie.lifetimePolicy", 0);
user_pref("network.cookie.sameSite.laxByDefault", true);
user_pref("network.cookie.sameSite.noneRequiresSecure", true);

/** SHUTDOWN CLEANUP ***/
user_pref("privacy.sanitize.sanitizeOnShutdown", true);
user_pref("privacy.clearOnShutdown_v2.browsingHistoryAndDownloads", false);
user_pref("privacy.clearOnShutdown_v2.cookiesAndStorage", true);
user_pref("privacy.clearOnShutdown_v2.cache", true);
user_pref("privacy.clearOnShutdown_v2.formdata", true);

/****************************************************************************
 * SECTION: SMOOTHFOX - RETINA OPTIMIZED                                    *
 ****************************************************************************/

user_pref("apz.overscroll.enabled", true);
user_pref("general.smoothScroll", true);
user_pref("general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS", 12);
user_pref("general.smoothScroll.msdPhysics.enabled", true);
user_pref("general.smoothScroll.msdPhysics.motionBeginSpringConstant", 600);
user_pref("general.smoothScroll.msdPhysics.regularSpringConstant", 650);
user_pref("general.smoothScroll.msdPhysics.slowdownMinDeltaMS", 25);
user_pref("general.smoothScroll.msdPhysics.slowdownMinDeltaRatio", "2");
user_pref("general.smoothScroll.msdPhysics.slowdownSpringConstant", 250);
user_pref("general.smoothScroll.currentVelocityWeighting", "1");
user_pref("general.smoothScroll.stopDecelerationWeighting", "1");
user_pref("mousewheel.default.delta_multiplier_y", 275);
user_pref("mousewheel.default.delta_multiplier_x", 275);
user_pref("general.smoothScroll.mouseWheel.durationMinMS", 150);
user_pref("general.smoothScroll.mouseWheel.durationMaxMS", 200);

/****************************************************************************
 * END: SILICONFOX                                                          *
 ****************************************************************************/
