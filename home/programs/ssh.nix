{
  lib,
  pkgs,
  ...
}: {
  services.ssh-agent = {
    enable = true;
    askpassword = {
      enable = false;
      program = lib.getExe pkgs.openssh-askpass;
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        ServerAliveInterval = 60;
      };
      galileo = {
        HostName = "lua.one";
        ForwardAgent = true;
      };
      ganymede.ForwardAgent = true;
      backup = {
        HostName = "u413359.your-storagebox.de";
        User = "u413359";
        Port = 23;
      };
      baucons = {
        HostName = "49.12.185.229";
        User = "root";
      };
    };
  };
}
