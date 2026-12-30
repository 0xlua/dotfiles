{
  pkgs,
  config,
  inputs,
  lib,
  ...
}: {
  imports = [inputs.sops-nix.homeManagerModules.sops];

  home.packages = with pkgs;
    [
      # file viewer
      viu # images
      doxx # docx
      hygg # pdf
      xleak # xlsx

      # system
      dysk
      ncdu

      # tools
      ouch # archiving
      edir # bulk rename
      managarr # *arr
      magic-wormhole-rs
      dig # dns lookup

      # logs
      tailspin
      hl-log-viewer

      # encryption
      age
    ]
    ++ lib.lists.optionals (with config.home-modules.desktop; (enable && !preferLessGuis)) [
      feather # Monero Wallet
      drawio # Diagram Editor
    ];

  sops.secrets = {
    "miniflux/token_eilmeldung".mode = "0440";
    "managarr/radarr_token".mode = "0440";
    "managarr/sonarr_token".mode = "0440";
    "atuin/key".mode = "0440";
  };

  programs.eilmeldung = {
    inherit (config.home-modules.desktop) enable;
    settings = {
      login_setup = {
        login_type = "direct_token";
        provider = "miniflux";
        url = "https://rss.lua.one";
        token = "cmd:cat ${config.sops.secrets."miniflux/token_eilmeldung".path}";
      };
      startup_commands = ["sync"];
      feed_list_scope = "unread";
      zen_mode_show_header = true;
      share_targets = [
        "clipboard"
        "mpv mpv {url}"
      ];
    };
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      key_path = config.sops.secrets."atuin/key".path;
      update_check = false;
      sync_address = "https://atuin.lua.one";
      keymap_mode = "vim-insert";
      dotfiles.enabled = false;
      filter_mode = "host";
      inline_height = 20;
      enter_accept = false;
      filter_mode_shell_up_key_binding = "session";
    };
  };

  programs.bottom = {
    enable = true;
    settings = {
      row = [
        {
          ratio = 30;
          child = [
            {
              type = "cpu";
              ratio = 4;
            }
            {
              type = "gpu";
              ratio = 4;
            }
            (lib.mkIf
              config.home-modules.laptop.enable
              {
                type = "batt";
                ratio = 2;
              })
          ];
        }
        {
          ratio = 40;
          child = [
            {
              ratio = 4;
              type = "mem";
            }
            {
              ratio = 3;
              child = [{type = "temp";} {type = "disk";}];
            }
          ];
        }
        {
          ratio = 30;
          child = [
            {type = "temp";}
            {
              type = "proc";
              default = true;
            }
          ];
        }
      ];
      flags = {
        temperature_type = "celsius";
        battery = true;
        disable_click = true;
        # color = "nord";
      };
    };
  };

  programs.fzf = {
    enable = true;
    historyWidget.command = "";
  };

  programs.numbat.enable = true;

  programs.tealdeer.enable = true;

  programs.rbw = {
    enable = true;
    settings = {
      base_url = "https://vault.lua.one";
      ui_url = "https://vault.lua.one";
      sso_id = "moin@lua.one";
      email = "moin@lua.one";
      # pinentry = pkgs.pinentry-egui;
      pinentry = pkgs.pinentry-gnome3;
    };
  };

  programs.rclone = {
    enable = true;
  };

  programs.television = {
    enable = true;
    settings.use_nerd_font_icons = true;
  };

  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    shellWrapperName = "y";
  };

  xdg.configFile."managarr/config.yaml".source = (pkgs.formats.yaml {}).generate "managarr-config" (let
    host = "ganymede";
  in {
    radarr = [
      {
        inherit host;
        port = 7878;
        api_token_file = config.sops.secrets."managarr/radarr_token".path;
      }
    ];
    sonarr = [
      {
        inherit host;
        port = 8989;
        api_token_file = config.sops.secrets."managarr/sonarr_token".path;
      }
    ];
  });
}
