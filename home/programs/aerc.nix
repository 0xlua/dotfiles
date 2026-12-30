{
  lib,
  config,
  ...
}: {
  programs.aerc = {
    inherit (config.home-modules.mail) enable;
    extraConfig = {
      hooks.mail-received = "notify-send \"New mail from $AERC_FROM_NAME\" \"$AERC_SUBJECT\"";
      compose = {
        editor = "hx";
        address-book-cmd = "khard email --parsable --remove-first-line %s";
      };
      filters = {
        "text/plain" = "wrap -w 100 | colorize";
        "text/html" = "html | colorize";
        "text/calendar" = "calendar";
        "image/*" = "viu -t -w 80 -";
        ".headers" = "colorize";
      };
      openers = {
        "text/calendar" = "khal import";
        "text/html" = lib.getExe config.programs.firefox.package;
        "text/plain" = lib.getExe config.programs.helix.package;
        "application/pdf" = lib.getExe config.programs.zathura.package;
        "video/*" = lib.getExe config.programs.mpv.package;
        "image/*" = lib.getExe config.programs.imv.package;
      };
      general = {
        unsafe-accounts-conf = true;
        pgp-provider = lib.mkIf config.home-modules.gpg.enable "gpg";
        use-terminal-pinentry = true;
      };
    };
    includeDefaultBinds = true;
    extraBinds = {
      global = {
        "gp" = ":prev-tab<Enter>";
        "gn" = ":next-tab<Enter>";
      };
      messages = {
        "g" = "";
        "gg" = ":select 0<Enter>";
        "ge" = ":select -1<Enter>";
        "tr" = ":read -t<Enter>";
        "x" = ":mark -t<Enter>:next<Enter>";
      };
    };
  };
}
