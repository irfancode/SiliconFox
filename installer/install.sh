#!/bin/bash
#
#  SiliconFox Installer - One-click Firefox optimization for Apple Silicon
#  "Speed of Silicon, Privacy of Fox"
#
#  Usage: curl -fsSL https://raw.githubusercontent.com/irfan/SiliconFox/main/installer/install.sh | bash
#
#  This script automatically finds your Firefox profile and installs the
#  optimized user.js configuration. No technical knowledge required!
#

set -e

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# SiliconFox version
VERSION="1.0.0"

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}                                                      ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}🦊 SiliconFox Installer v${VERSION}${NC}                         ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}Firefox Optimized for Apple Silicon${NC}                     ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                                      ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}❌ Error: This installer only works on macOS.${NC}"
    echo -e "${YELLOW}   SiliconFox is optimized for Apple Silicon Macs (M1/M2/M3/M4).${NC}"
    exit 1
fi

# Check if running on Apple Silicon
if [[ "$(uname -m)" != "arm64" ]]; then
    echo -e "${YELLOW}⚠️  Warning: You're not running on Apple Silicon (M1/M2/M3/M4).${NC}"
    echo -e "${YELLOW}   SiliconFox is optimized for Apple Silicon Macs.${NC}"
    echo -e "${YELLOW}   You can still proceed, but results may vary.${NC}"
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# Firefox profile paths to check
PROFILE_PATHS=(
    "$HOME/Library/Application Support/Firefox/Profiles"
    "$HOME/Library/Application Support/Firefox Nightly/Profiles"
    "$HOME/Library/Application Support/Firefox Developer Edition/Profiles"
)

echo -e "${BLUE}🔍 Searching for Firefox profiles...${NC}"
echo ""

FOUND_PROFILES=()

for BASE_PATH in "${PROFILE_PATHS[@]}"; do
    if [[ -d "$BASE_PATH" ]]; then
        # Find all profile directories
        while IFS= read -r -d '' profile_dir; do
            profile_name=$(basename "$profile_dir")
            FOUND_PROFILES+=("$profile_dir|$profile_name")
        done < <(find "$BASE_PATH" -maxdepth 1 -type d -name "*.default*" -print0 2>/dev/null || true)
        # Also catch any other profile dirs
        while IFS= read -r -d '' profile_dir; do
            profile_name=$(basename "$profile_dir")
            # Skip if already found
            already_found=false
            for existing in "${FOUND_PROFILES[@]}"; do
                if [[ "$existing" == "$profile_dir|"* ]]; then
                    already_found=true
                    break
                fi
            done
            if [[ "$already_found" == "false" ]]; then
                FOUND_PROFILES+=("$profile_dir|$profile_name")
            fi
        done < <(find "$BASE_PATH" -maxdepth 1 -type d -name "*.dev*" -print0 2>/dev/null || true)
    fi
done

if [[ ${#FOUND_PROFILES[@]} -eq 0 ]]; then
    echo -e "${RED}❌ No Firefox profiles found!${NC}"
    echo ""
    echo -e "${YELLOW}Please install Firefox first:${NC}"
    echo -e "   ${BLUE}https://www.mozilla.org/firefox/new/${NC}"
    echo ""
    echo -e "${YELLOW}Or open Firefox at least once to create a profile.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Found ${#FOUND_PROFILES[@]} Firefox profile(s):${NC}"
echo ""

# Display found profiles
for i in "${!FOUND_PROFILES[@]}"; do
    IFS='|' read -r path name <<< "${FOUND_PROFILES[$i]}"
    echo -e "   ${BOLD}$((i+1)).${NC} $name"
    echo -e "      ${CYAN}$path${NC}"
done

echo ""

# Auto-select if only one profile, otherwise let user choose
if [[ ${#FOUND_PROFILES[@]} -eq 1 ]]; then
    SELECTED_INDEX=0
    echo -e "${GREEN}Auto-selecting the only profile found.${NC}"
else
    echo -e "${BOLD}Which profile would you like to optimize?${NC}"
    echo -ne "${CYAN}Enter number (1-${#FOUND_PROFILES[@]}) [1]: ${NC}"
    read -r CHOICE
    CHOICE=${CHOICE:-1}
    
    if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || [[ "$CHOICE" -lt 1 ]] || [[ "$CHOICE" -gt ${#FOUND_PROFILES[@]} ]]; then
        echo -e "${RED}❌ Invalid selection. Exiting.${NC}"
        exit 1
    fi
    
    SELECTED_INDEX=$((CHOICE - 1))
fi

IFS='|' read -r TARGET_PATH TARGET_NAME <<< "${FOUND_PROFILES[$SELECTED_INDEX]}"

echo ""
echo -e "${BLUE}📁 Selected profile: ${BOLD}$TARGET_NAME${NC}"
echo -e "${BLUE}   Path: $TARGET_PATH${NC}"
echo ""

# Backup existing user.js if present
if [[ -f "$TARGET_PATH/user.js" ]]; then
    BACKUP_NAME="user.js.siliconfox-backup-$(date +%Y%m%d-%H%M%S)"
    echo -e "${YELLOW}📦 Backing up existing user.js...${NC}"
    cp "$TARGET_PATH/user.js" "$TARGET_PATH/$BACKUP_NAME"
    echo -e "${GREEN}   Backup saved as: $BACKUP_NAME${NC}"
    echo ""
fi

# Download and install SiliconFox user.js
echo -e "${BLUE}🦊 Installing SiliconFox v${VERSION}...${NC}"
echo ""

# Try to download from GitHub, fallback to local if available
USER_JS_URL="https://raw.githubusercontent.com/irfan/SiliconFox/main/user.js"

if curl -fsSL "$USER_JS_URL" -o "$TARGET_PATH/user.js" 2>/dev/null; then
    echo -e "${GREEN}✅ Downloaded SiliconFox user.js from GitHub${NC}"
else
    echo -e "${YELLOW}⚠️  Could not download from GitHub.${NC}"
    echo -e "${YELLOW}   Creating optimized configuration locally...${NC}"
    
    # Generate the user.js inline
    cat > "$TARGET_PATH/user.js" << 'USERJS_EOF'
//
/*
 *  SiliconFox - Firefox Optimized for Apple Silicon
 *  "Speed of Silicon, Privacy of Fox"
 *
 *  Version: 1.0.0
 *  GitHub: https://github.com/irfan/SiliconFox
 *
 *  Built for: MacBook Air/Pro M1, M2, M3, M4 series
 *  Based on: Betterfox (https://github.com/yokoffing/Betterfox)
 */

/****************************************************************************
 * SECTION: FASTFOX - APPLE SILICON OPTIMIZED                               *
 ****************************************************************************/
user_pref("content.notify.interval", 100000);
user_pref("gfx.canvas.accelerated.cache-size", 512);
user_pref("gfx.content.skia-font-cache-size", 20);
user_pref("gfx.webrender.compositor", true);
user_pref("gfx.webrender.compositor.force-enabled", true);
user_pref("layers.acceleration.force-enabled", true);
user_pref("media.gpu-process-decoder", true);
user_pref("media.av1.enabled", true);
user_pref("browser.cache.disk.enable", true);
user_pref("browser.cache.disk.capacity", 512000);
user_pref("browser.cache.disk.smart_size.enabled", true);
user_pref("browser.cache.disk.smart_size.first_run", false);
user_pref("browser.cache.memory.capacity", -1);
user_pref("browser.sessionhistory.max_total_viewers", 3);
user_pref("media.memory_cache_max_size", 65536);
user_pref("media.cache_readahead_limit", 7200);
user_pref("media.cache_resume_threshold", 3600);
user_pref("image.mem.decode_bytes_at_a_time", 32768);
user_pref("image.mem.shared", true);
user_pref("image.downscale-during-decode.enabled", true);
user_pref("network.http.max-connections", 1800);
user_pref("network.http.max-persistent-connections-per-server", 10);
user_pref("network.http.max-urgent-start-excessive-connections-per-host", 5);
user_pref("network.http.pacing.requests.enabled", false);
user_pref("network.dnsCacheExpiration", 3600);
user_pref("network.dnsCacheEntries", 1000);
user_pref("network.ssl_tokens_cache_capacity", 10240);
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.dns.disablePrefetchFromHTTPS", true);
user_pref("browser.urlbar.speculativeConnect.enabled", false);
user_pref("browser.places.speculativeConnect.enabled", false);
user_pref("network.prefetch-next", false);
user_pref("network.predictor.enabled", false);
user_pref("network.predictor.enable-prefetch", false);
user_pref("dom.ipc.processCount", 4);
user_pref("dom.ipc.processCount.web", 4);
user_pref("gfx.webrender.enabled", true);
user_pref("media.hardware-video-decoding.enabled", true);
user_pref("fission.autostart", true);
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("browser.tabs.min_inactive_duration_before_unload", 600000);
user_pref("layout.css.grid-template-masonry-value.enabled", true);

/****************************************************************************
 * SECTION: SECUREFOX                                                       *
 ****************************************************************************/
user_pref("browser.contentblocking.category", "strict");
user_pref("browser.download.start_downloads_in_tmp_dir", true);
user_pref("browser.helperApps.deleteTempFileOnExit", true);
user_pref("browser.uitour.enabled", false);
user_pref("privacy.globalprivacycontrol.enabled", true);
user_pref("security.OCSP.enabled", 1);
user_pref("security.pki.crlite_mode", 2);
user_pref("security.remote_settings.crlite_filters.enabled", true);
user_pref("security.ssl.treat_unsafe_negotiation_as_broken", true);
user_pref("browser.xul.error_pages.expert_bad_cert", true);
user_pref("security.tls.enable_0rtt_data", false);
user_pref("security.tls.version.max", 4);
user_pref("browser.privatebrowsing.forceMediaMemoryCache", true);
user_pref("browser.sessionstore.interval", 60000);
user_pref("browser.privatebrowsing.resetPBM.enabled", true);
user_pref("privacy.history.custom", true);
user_pref("browser.urlbar.trimHttps", true);
user_pref("browser.urlbar.untrimOnUserInteraction.featureGate", true);
user_pref("browser.search.separatePrivateDefault.ui.enabled", true);
user_pref("browser.urlbar.update2.engineAliasRefresh", true);
user_pref("browser.search.suggest.enabled", false);
user_pref("browser.urlbar.quicksuggest.enabled", false);
user_pref("browser.urlbar.groupLabels.enabled", false);
user_pref("browser.formfill.enable", false);
user_pref("network.IDN_show_punycode", true);
user_pref("signon.formlessCapture.enabled", false);
user_pref("signon.privateBrowsingCapture.enabled", false);
user_pref("network.auth.subresource-http-auth-allow", 1);
user_pref("editor.truncate_user_pastes", false);
user_pref("security.mixed_content.block_display_content", true);
user_pref("pdfjs.enableScripting", false);
user_pref("extensions.enabledScopes", 5);
user_pref("network.http.referer.XOriginTrimmingPolicy", 2);
user_pref("privacy.userContext.ui.enabled", true);
user_pref("privacy.userContext.enabled", true);
user_pref("browser.safebrowsing.malware.enabled", true);
user_pref("browser.safebrowsing.phishing.enabled", true);
user_pref("browser.safebrowsing.downloads.remote.enabled", true);
user_pref("browser.safebrowsing.downloads.remote.block_potentially_unwanted", true);
user_pref("browser.safebrowsing.downloads.remote.block_uncommon", true);
user_pref("permissions.default.desktop-notification", 2);
user_pref("permissions.default.geo", 2);
user_pref("geo.provider.network.url", "https://beacondb.net/v1/geolocate");
user_pref("browser.search.update", false);
user_pref("permissions.manager.defaultsUrl", "");
user_pref("extensions.getAddons.cache.enabled", false);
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
user_pref("toolkit.telemetry.firstShutdownEnabled", false);
user_pref("toolkit.telemetry.coverage.opt-out", true);
user_pref("toolkit.coverage.opt-out", true);
user_pref("toolkit.coverage.endpoint.base", "");
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
user_pref("datareporting.usage.uploadEnabled", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
user_pref("app.normandy.api_url", "");
user_pref("breakpad.reportURL", "");
user_pref("browser.tabs.crashReporting.sendReport", false);
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.chat.menu", false);
user_pref("browser.ml.linkPreview.enabled", false);
user_pref("browser.tabs.groups.smart.enabled", false);

/****************************************************************************
 * SECTION: PESKYFOX                                                        *
 ****************************************************************************/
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
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.compactmode.show", true);
user_pref("browser.privateWindowSeparation.enabled", false);
user_pref("full-screen-api.transition-duration.enter", "0 0");
user_pref("full-screen-api.transition-duration.leave", "0 0");
user_pref("full-screen-api.warning.timeout", 0);
user_pref("browser.urlbar.unitConversion.enabled", true);
user_pref("browser.urlbar.trending.featureGate", false);
user_pref("dom.text_fragments.create_text_fragment.enabled", true);
user_pref("browser.urlbar.scotchBonnet.enableOverride", false);
user_pref("browser.newtabpage.activity-stream.default.sites", "");
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.urlbar.suggest.topsites", false);
user_pref("extensions.pocket.enabled", false);
user_pref("browser.download.manager.addToRecentDocs", false);
user_pref("browser.download.open_pdf_attachments_inline", true);
user_pref("browser.bookmarks.openInTabClosesMenu", false);
user_pref("browser.menu.showViewImageInfo", true);
user_pref("findbar.highlightAll", true);
user_pref("layout.word_select.eat_space_to_next_word", false);

/****************************************************************************
 * SECTION: APPLE SILICON SPECIFIC                                          *
 ****************************************************************************/
user_pref("browser.sessionstore.max_tabs_undo", 5);
user_pref("browser.sessionstore.privacy_level", 2);
user_pref("javascript.options.mem.gc_delay", 1000);
user_pref("javascript.options.mem.high_water_mark", 64);
user_pref("media.memory_caches_combined_limit_kb", 524288);
user_pref("dom.ipc.processPriorityManager.enabled", true);
user_pref("dom.ipc.processPriorityManager.backgroundUsesEcoQoS", true);
user_pref("font.name.sans-serif.x-western", "SF Pro Text");
user_pref("font.name.serif.x-western", "SF Serif");
user_pref("font.name.monospace.x-western", "SF Mono");
user_pref("dom.ipc.processPriorityManager.backgroundLRUProcessModels", 4);
user_pref("dom.ipc.processPriorityManager.backgroundPerceivableUsesEcoQoS", true);
user_pref("toolkit.cosmeticAnimations.enabled", true);
user_pref("dom.min_background_timeout_value", 10000);
user_pref("dom.ipc.processPriorityManager.fgHighPriorityMaxProcessCount", 2);
user_pref("identity.fxaccounts.enabled", false);
user_pref("browser.firefox-view.feature-tour", "{\"screen\":\"\",\"complete\":true}");
user_pref("dom.security.https_only_mode", true);
user_pref("dom.security.https_only_mode_error_page_user_suggestions", true);
user_pref("network.trr.mode", 3);
user_pref("network.trr.max-fails", 5);
user_pref("network.trr.uri", "https://mozilla.cloudflare-dns.com/dns-query");
user_pref("network.cookie.cookieBehavior", 5);
user_pref("network.cookie.lifetimePolicy", 0);
user_pref("network.cookie.sameSite.laxByDefault", true);
user_pref("network.cookie.sameSite.noneRequiresSecure", true);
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
USERJS_EOF
    echo -e "${GREEN}✅ Created optimized configuration locally${NC}"
fi

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}                                                      ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}  ${BOLD}🎉 SiliconFox installed successfully!${NC}                   ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}                                                      ${GREEN}║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BOLD}Next steps:${NC}"
echo ""
echo -e "  1. ${YELLOW}Restart Firefox completely${NC} (quit with Cmd+Q, then reopen)"
echo -e "  2. ${YELLOW}Enjoy a faster, more private Firefox!${NC}"
echo ""
echo -e "${CYAN}📖 Learn more: https://github.com/irfan/SiliconFox${NC}"
echo -e "${CYAN}🐛 Report issues: https://github.com/irfan/SiliconFox/issues${NC}"
echo ""
echo -e "${GREEN}Thank you for using SiliconFox! 🦊⚡${NC}"
echo ""
