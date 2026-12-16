# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, antigravity-nix, ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@wheel" ];
  };
  nixpkgs.config = {
    allowUnfree = true;
  };

  # Allow debugging using vscode and dlv
  boot.kernel.sysctl."kernel.yama.ptrace_scope" = 0;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  time.timeZone = "America/Los_Angeles";

  services = {
    #xserver.enable = true;
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;
    # Get /bin/bash working: https://unix.stackexchange.com/a/788456
    envfs.enable = true;
    printing = {
      enable = true;
      drivers = [
        # Brother DCP-L2540DW
        pkgs.brlaser
      ];
    };
    pipewire = {
      enable = true;
      pulse.enable = true;
    };
  };

  users.users.masonm = {
    isNormalUser = true;
    extraGroups = [
      "wheel" # Enable ‘sudo’ for the user.
      "docker"
    ];
    shell = pkgs.zsh;
  };

  programs = {
    zsh.enable = true;
    firefox.enable = true;
    steam.enable = true;
    ssh.startAgent = true;
    direnv.enable = true;
    # Mainly for VSCode extensions (e.g. Java)
    nix-ld.enable = true;
    # https://wiki.nixos.org/wiki/Nix-ld
    nix-ld.libraries = with pkgs; [
      # defaults
      zlib
      zstd
      stdenv.cc.cc
      curl
      openssl
      attr
      libssh
      bzip2
      libxml2
      acl
      libsodium
      util-linux
      xz
      systemd

      # additions
      libxcomposite
      libxtst
      libxrandr
      libxext
      libx11
      libxfixes
      libGL
      libva
      pipewire
      libxcb
      libxdamage
      libxshmfence
      libxxf86vm
      libelf

      # build123/ocp-vscode
      libxrender
      expat
    ];
    bash.interactiveShellInit = ''
      # append to the history file, don't overwrite it
      shopt -s histappend
      set -o vi
      export EDITOR='vim'
    '';
  };
  virtualisation.docker.enable = true;
  virtualisation.virtualbox.host.enable = true;

  networking.hosts = {
    # Argo Workflows: https://argo-workflows.readthedocs.io/en/latest/running-locally/#manual-installation
    "127.0.0.1" = ["dex" "minio" "postgres" "mysql" "azurite"];
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    # general CLI tools
    fzf
    gnupg
    jq
    bat
    unzip
    ripgrep
    btop
    file
    bc

    # documents
    ghostscript
    libreoffice
    hunspell
    hunspellDicts.en_US
    lyx
    hugo
    (texliveBasic.withPackages (ps: with ps; [
      # resume
      breakurl
      enumitem
      microtype
      lmodern
      xkeyval
    ]))

    # system
    lshw
    borgbackup
    lm_sensors

    # development
    gnumake
    binutils
    subversion
    delta
    gh
    devenv
    pkgs.unstable.claude-code
    cloc
    shellcheck
    cmake
    godotPackages_4_6.godot
    claude-code
    antigravity-nix.google-antigravity-cli

    # networking
    wget
    mtr
    openssl
    inetutils
    dnsutils

    # Kubernetes
    skopeo
    kubectl
    k3d
    minikube
    kind
    kubernetes-helm
    yq-go
    kustomize

    # languages
    go
    golangci-lint
    delve
    python3
    php
    openjdk
    gcc
    uv
    nodejs

    # desktop
    keepassxc
    pkgs.unstable.vscode
    workrave
    zoom-us
    kdePackages.partitionmanager
    kdePackages.spectacle
    wine
    winetricks
    appimage-run
    pkgs.unstable.winboat

    # desktop - internet
    google-chrome
    thunderbird
    transmission_4-qt
    qbittorrent

    # multimedia
    vlc
    gimp3
    yacreader
    qt5.qtimageformats # webp support for yacreader
    spotify
    calibre
    ffmpeg
    imagemagick
    exiftool
    musescore
    blender
    poppler-utils
    openscad-unstable
    inkscape
  ];
}

