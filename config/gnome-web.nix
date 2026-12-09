{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (lib.hm.gvariant) mkDictionaryEntry mkVariant;
  vardict = lib.mapAttrsToList (name: value: mkDictionaryEntry [ name (mkVariant value) ]);

  # addons.mozilla.org slug -> manifest display name, which is what
  # webextensions-active matches on.
  extensions = {
    "1password-x-password-manager" = "1Password – Password Manager";
    "user-agent-string-switcher" = "User-Agent Switcher and Manager";
    "remove-paywall" = "Remove Paywall";
    "hide-youtube-shorts" = "Hide shorts for Youtube™";
    "terms-of-service-didnt-read" = "Terms of Service; Didn’t Read";
  };
in
{
  dconf.settings = {
    "org/gnome/epiphany" = {
      homepage-url = "about:newtab";
      restore-session-policy = "crashed";
      default-search-engine = "Kagi";
      incognito-search-engine = "Kagi";
      use-search-suggestions = true;
      search-engine-providers = [
        (vardict {
          name = "Kagi";
          url = "https://kagi.com/search?q=%s";
          bang = "!k";
          suggestions_url = "https://kagi.com/api/autosuggest?q=%s";
        })
      ];
    };
    "org/gnome/epiphany/web" = {
      enable-webextensions = true;
      enable-mouse-gestures = true;
      webextensions-active = builtins.attrValues extensions;
    };
  };

  # Deliberately impure: always fetches the latest release. Downloads go to the
  # parent directory first so Epiphany never scans a half-written .xpi.
  home.activation.gnomeWebExtensions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    profile="${config.xdg.dataHome}/epiphany"
    run mkdir -p "$profile/web_extensions"
    for slug in ${lib.escapeShellArgs (builtins.attrNames extensions)}; do
      tmp="$profile/.$slug.xpi.part"
      if run ${lib.getExe pkgs.curl} -sfL --connect-timeout 10 --retry 2 -o "$tmp" \
        "https://addons.mozilla.org/firefox/downloads/latest/$slug/latest.xpi"; then
        run mv -f "$tmp" "$profile/web_extensions/$slug.xpi"
      else
        rm -f "$tmp"
        warnEcho "GNOME Web extension $slug: download failed, keeping the existing copy"
      fi
    done
  '';
}
