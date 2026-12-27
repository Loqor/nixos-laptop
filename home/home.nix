{ config, pkgs, inputs, ... }: 

let
	inherit (config.lib.formats.rasi) mkLiteral;
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{

	imports = [
		inputs.spicetify-nix.homeManagerModules.default
	];

	home.stateVersion = "26.11";

	home.enableNixpkgsReleaseCheck = false;

	home.packages = with pkgs; [
		fastfetch
		eza
		wl-clipboard
		swaybg
		(callPackage ../idea.nix { })
		(callPackage ../pkgs/discord-phoenix.nix { })
		nerd-fonts.adwaita-mono
		nerd-fonts.jetbrains-mono
		noto-fonts
	    noto-fonts-cjk-sans
	    noto-fonts-color-emoji
	    nerd-fonts._3270
	    font-awesome
	    liberation_ttf
	    fira-code
	    fira-code-symbols
	    mplus-outline-fonts.githubRelease
	    ironbar
	];

	home.sessionVariables = {
		EDITOR = "micro";
	};

    programs.firefox.enable = true;

	xdg.configFile."ironbar/style.css".text = ''
		/* Gruvbox Dark Palette */
		@define-color bg0_h   #1d2021;
		@define-color bg0     #282828;
		@define-color bg0_s   #32302f;
		@define-color bg1     #3c3836;
		@define-color bg2     #504945;
		@define-color bg3     #665c54;
		@define-color fg0     #fbf1c7;
		@define-color fg1     #ebdbb2;
		@define-color fg2     #d5c4a1;
		@define-color gray    #928374;
		
		@define-color red     #fb4934;
		@define-color green   #b8bb26;
		@define-color yellow  #fabd2f;
		@define-color blue    #83a598;
		@define-color purple  #d3869b;
		@define-color aqua    #8ec07c;
		@define-color orange  #fe8019;
		
		* {
		    font-family: "JetBrainsMono Nerd Font", sans-serif;
		    font-size: 14px;
		    border: none;
		    border-radius: 0;
		}
		
		/* Main bar container */
		.background,
		#bar {
		    background-color: @bg0;
		    color: @fg1;
		}
		
		#bar {
		    border-bottom: 2px solid @bg1;
		    padding: 2px 8px;
		}
		
		/* General widgets & buttons */
		.widget {
		    background-color: @bg1;
		    color: @fg1;
		    border-radius: 6px;
		    margin: 3px 4px;
		    padding: 0 10px;
		}
		
		button {
		    background: transparent;
		    color: @fg1;
		    padding: 2px 6px;
		}
		
		button:hover {
		    background-color: @bg2;
		    color: @fg0;
		}
		
		/* Workspaces */
		.workspaces .item {
		    color: @gray;
		    border-radius: 4px;
		    margin: 2px;
		}
		
		.workspaces .item.focused {
		    background-color: @orange;
		    color: @bg0_h;
		    font-weight: bold;
		}
		
		.workspaces .item.urgent {
		    background-color: @red;
		    color: @bg0_h;
		}
			
		/* Module accents */
		.clock {
		    color: @yellow;
		    font-weight: bold;
		}
		
		.sysinfo {
		    color: @aqua;
		}
		
		.volume {
		    color: @blue;
		}
		
		.tray {
		    background-color: @bg0_s;
		}
		
		/* Popups */
		.popup {
		    background-color: @bg0;
		    color: @fg1;
		    border: 2px solid @bg2;
		    border-radius: 8px;
		    padding: 10px;
		}
	'';

    programs.rofi = {
    	enable = true;
    	theme = {
    		"@import" = "${pkgs.rofi}/share/rofi/themes/gruvbox-dark-soft";

    		"window" = {
    			width = mkLiteral "40%";
    			border = mkLiteral "2px";
    			border-radius = mkLiteral "14px";
    			padding = mkLiteral "16px";
    			background-color = mkLiteral "#32302fe6";
    		};

    		"mainbox" = {
    			background-color = mkLiteral "transparent";
    			spacing = mkLiteral "12px";
    		};

    		"inputbar" = {
    			border-radius = mkLiteral "8px";
    			padding = mkLiteral "8px 12px";
    			background-color = mkLiteral "#3c3836";
    		};

    		"listview" = {
    			lines = 8;
    			spacing = mkLiteral "4px";
    			background-color = mkLiteral "transparent";
    		};

    		"element" = {
    			border-radius = mkLiteral "8px";
    			padding = mkLiteral "8px 12px";	
    		};
    	};
    };

    programs.kitty = {
    	enable = true;

		themeFile = "GruvboxMaterialDarkSoft";
    	
    	settings = {
    		shell = "fish";
    		background_opacity = "0.8";
    	};
    };

    programs.spicetify = {
    	enable = true;
    	theme = spicePkgs.themes.dribbblish;
    	colorScheme = "gruvbox-material-dark";
    };

	programs.fish = {
		enable = true;

		interactiveShellInit = ''
			set -g fish_greeting ""
			fastfetch
		'';
		shellAliases = {
			ls = "eza";
			os-clean = "nh clean all && sudo journalctl --vacuum-time=7d";
			nrs = "sudo nixos-rebuild switch --flake /etc/nixos";
			nixconf = "sudo micro /etc/nixos/configuration.nix";
			homeconf = "sudo micro /etc/nixos/home/home.nix";
			flakeconf = "sudo micro /etc/nixos/flake.nix";
			niriconf = "sudo micro /etc/nixos/home/niri.kdl";
		};

		functions = {
			fish_prompt = ''
				set_color brwhite
				echo -n (pwd | string replace "$HOME" "~")

				set_color brwhite
				echo (fish_git_prompt " (git: %s)")

				set_color bryellow
				echo -n "> "
				set_color normal
			'';
		};
	};

	xdg.configFile."niri/config.kdl".source = pkgs.runCommand "niri-config-checked" {
		nativeBuildInputs = [ pkgs.niri ];
	} ''
		niri validate --config ${./niri.kdl}
		cp ${./niri.kdl} $out
	'';
}
