{pkgs, ... }: {

	home.stateVersion = "26.11";

	home.enableNixpkgsReleaseCheck = false;

	home.packages = with pkgs; [
		fastfetch
		eza
		swaybg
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

	programs.fish = {
		enable = true;

		interactiveShellInit = ''
			set -g fish_greeting ""
			fastfetch
		'';
		shellAliases = {
			ls = "eza";
			os-clean = "nh clean all && sudo journalctl --vacuum-time=7d";
			nrs = "sudo nixos-rebuild switch";
			nixconf = "sudo micro /etc/nixos/configuration.nix";
			homeconf = "sudo micro /etc/nixos/home/home.nix";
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
