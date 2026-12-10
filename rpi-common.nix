{ pkgs, ... }:

{
  system.stateVersion = "25.11";

  # Work around mdbook 0.5.2 testsuite failures on aarch64-linux (e.g. under QEMU binfmt)
  # when building wayland documentation.
  nixpkgs.overlays = [
    (_final: prev: {
      mdbook = prev.mdbook.overrideAttrs (_: {
        doCheck = false;
      });
    })
  ];

  networking = {
    hostName = "treble";
    networkmanager.enable = true;
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    publish = {
      enable = true;
      addresses = true;
      workstation = true;
    };
  };

  # Allow initial password authentication so first-boot SSH key provisioning works.
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = true;
    };
  };

  users.mutableUsers = true;

  # Default admin user; scripts/install-ssh-key.sh locks the default password once key login succeeds.
  users.users.pi = {
    isNormalUser = true;
    initialPassword = "treble";
    extraGroups = [ "wheel" "video" "networkmanager" ];
  };

  # Passwordless sudo for administrative tasks and non-interactive password locking during bootstrap.
  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = with pkgs; [
    v4l-utils
  ];

  # Enable Treble Board Server service and Web Admin UI.
  services.treble = {
    enable = true;
    cameras = [ 0 2 4 6 ];
    openFirewall = true;
    webClient = {
      enable = true;
      port = 8080;
    };
  };
}
