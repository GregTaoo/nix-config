{
  config,
  lib,
  pkgs,
  inputs,
  outputs,
  settings,
  ...
}:

let
  mihomoOverride = (pkgs.formats.yaml { }).generate "clashtui-mihomo-override.yaml" {
    external-controller = "127.0.0.1:9090";
    mixed-port = 7890;
    dns = {
      enable = true;
      enhanced-mode = "fake-ip";
      listen = "127.0.0.1:1053";
      default-nameserver = [ "223.5.5.5" "119.29.29.29" ];
      nameserver = [ "https://dns.alidns.com/dns-query" "https://doh.pub/dns-query" ];
      fake-ip-filter = [ "+.shanghaitech.edu.cn" ];
      nameserver-policy."+.shanghaitech.edu.cn" = "system://";
    };
  };
in
{
  home.username = settings.username;
  home.homeDirectory = "/home/${settings.username}";

  imports = [ ./home-modules.nix ];

  home.activation.clashtuiDnsOverride = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.coreutils}/bin/install -D -m 0644 ${mihomoOverride} \
      "${config.home.homeDirectory}/.config/clashtui/mihomo/core_override_config.yaml"
  '';

  home.packages = with pkgs; [
    cowsay
    lolcat
    nixfmt

    (pkgs.callPackage ../pkgs/parsec.nix { })
    (pkgs.callPackage ../pkgs/paseo.nix { })
    sunshine

    #    kdePackages.kate
    #    pandoc
    #    thunderbird
    #    kdePackages.kolourpaint

    #    obsidian
    jetbrains.clion
    jetbrains.rust-rover
    icu

    deskflow
    #    jetbrains.webstorm
    #    jetbrains.idea-ultimate
    #    jetbrains.datagrip
    #    wpsoffice

    qq
    #    wechat-uos
    #    feishu

    microsoft-edge
    # obs-studio
    imv
    #clash-verge-rev

    codex
    bubblewrap
    
    qjackctl
    jack2
    alsa-utils
  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/github_ed25519";
        IdentitiesOnly = true;
      };
    };
  };
  programs.git = {
    enable = true;
    settings.user = {
      name = settings.usernameUpper;
      email = settings.email;
    };
  };

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "25.05";
}
