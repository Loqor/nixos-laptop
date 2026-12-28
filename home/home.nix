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

	home.pointerCursor = {
	    enable = true;
		gtk.enable = true;
		x11.enable = true;
		package = pkgs.nur.repos.adam0.bibata.modern.cursors.gruvbox-dark;
		name = "Bibata-Modern-Gruvbox-Dark";
		size = 18;
	};

	home.packages = with pkgs; [
		fastfetch
		eza
		prismlauncher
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

	programs.noctalia = {
		enable = true;

		settings = {
			theme = {
				mode = "dark";
				source = "community";
				community_palette = "Gruvbox Material";
				templates = {
					enable_builtin_templates = false;
					enable_community_templates = false;
				};
			};

			shell = {
				panel.shadow = false;

				setup_wizard_enabled = false;
				polkit_agent = true;
			};

			desktop_widgets.enabled = false;
			lockscreen.fingerprint = false;
			weather.enabled = false;
			wallpaper = {
				enabled = true;
				default.path = "~/Downloads/nix_wallpaper_gruvbox.png";
			};

			backdrop.enabled = true;

			bar.main = {
				shadow = false;

				start = [ "launcher" "keyboard_layout" "workspaces" ];
				end = [ "media" "tray" "notifications" "network" "volume" "brightness" "battery" "control-center" "session" ];
				edge_margin = "0px";
				top_left_corner_radius = "0px";
				top_right_corner_radius = "0px";
			};

			widget.media = {
				# TODO something something about images?
			};

			dock = {
				enabled = true;
				icon_size = 36;
				main_axis_padding = 8;
				item_spacing = 0;
				magnification = false;
				pinned = [
					"com.discord.libdiscord"
					"firefox"
					"org.gnome.Nautilus"
					"kitty"
					"org.prismlauncher.PrismLauncher"
					"spotify"
				];
			};

			lock_screen = {
				auto_sync-greeter = true;
			};
		};
	};

	xdg.configFile."niri/config.kdl".source = pkgs.runCommand "niri-config-checked" {
		nativeBuildInputs = [ pkgs.niri ];
	} ''
		niri validate --config ${./niri.kdl}
		cp ${./niri.kdl} $out
	'';
}
