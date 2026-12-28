{ config, lib, pkgs, ... }:

{
  imports = [
      ./hardware-configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader.systemd-boot.configurationLimit = 4;

  services.asusd.enable = true;
  programs.rog-control-center.enable = true;  

  boot.supportedFilesystems = [ "ntfs" ];

  services.resolved.enable = true;

  services.xserver.videoDriver = [  "nvidia" ];

  programs.dconf.enable = true;

  services.greetd.enable = true;
  services.displayManager.noctalia-greeter = {
  	enable = true;
  	settings = {
  		session.default = "Niri";
  		user.default = "loqor";
  	};
  };

  xdg.portal = {
  	enable = true;
  	xdgOpenUsePortal = true;

  	extraPortals = with pkgs; [
  		xdg-desktop-portal-gnome
  		xdg-desktop-portal-gtk
  	];
  };

  services.power-profiles-daemon.enable = true;
  
  services.upower.enable = true;

  hardware.nvidia = {
  	modesetting.enable = true;
  	powerManagement.enable = false;
  	powerManagement.finegrained = false;
  	open = true;
  	nvidiaSettings = true;
  	package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  hardware.gpgSmartcards.enable = true;

  services.udev.packages = with pkgs; [
  	yubikey-personalization
  	libu2f-host
  ];

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  nixpkgs.config = {
  	allowUnfree = true;
  	allowInsecure = true;
  };

  programs.nix-ld = {
  	enable = true;
  	libraries = with pkgs; [
  		wayland
  		libdecor
  		libGL
  	];
  };

  programs.gamemode.enable = true;

  programs.steam = {
  	enable = true;
  	remotePlay.openFirewall = true;
  	localNetworkGameTransfers.openFirewall = true;
  	package = pkgs.steam.override {
  		extraLibraries = pkgs': [
  			config.boot.kernelPackages.nvidia_x11
  		];
  	};
  };

  nix = {
  	package = pkgs.lixPackageSets.stable.lix;

  	daemonCPUSchedPolicy = "idle";
  	daemonIOSchedClass = "idle";
  	daemonIOSchedPriority = 7;


    settings = {
		substituters = [
			"https://cache.nixos.org?priority=10"
			"https://noctalia.cachix.org"
		];

		trusted-public-keys = [
		    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
			"noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
		];
    
  		auto-optimise-store = true;

  		trusted-users = [
  			"root"
  			"@wheel"
  		];

  		max-jobs = "auto";

  		experimental-features = [
  			"nix-command"
  			"flakes"
  		];

  		system-features = [ "nixos-test" "kvm" "recursive-nix" "big-parellel" ];
  	};
  };

  programs.obs-studio.enable = true;

  networking.hostName = "REQUIEM";

  services.pcscd.enable = true;

  zramSwap.enable = true;

  networking.networkmanager.enable = true;

  time.timeZone = "America/Chicago";

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  home-manager.backupFileExtension = "backup";

  users.users.loqor = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    packages = with pkgs; [
      tree
    ];
  };

  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    micro
    git
    gh
    xwayland-satellite
    slurp
    grimblast
    nautilus
    grim
    ffmpeg
    zip
    unzip
    yt-dlp
    nh
    alsa-utils
    vlc
    qbittorrent
    baobab
    audacity
    libfido2
    kdePackages.kdenlive
  ];

  services.usbmuxd.enable = true;

  security.pki.caCertificateBlacklist = [
  	"Comodo AAA Services root"
  	# "emSign ECC Root CA - G3"
  ];

  networking.firewall.allowedTCPPorts = [
     7070
     4447
     4444
  ];

  services.openssh = {
  	enable = true;
  	settings.PasswordAuthentication = false;
  	settings.KbdInteractiveAuthentication = false;
  };

  system.stateVersion = "26.11";
}

