{
  host,
  pkgs,
  nixpkgs-unstable,
  lib,
  ...
}:
let
  starshipConfig = with builtins; fromTOML (readFile ./starship.toml);
  unstable = import nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
  };
in
{
  xdg.configFile = {
    "fish/completions" = {
      source = ../../config/fish/completions;
      recursive = true;
    };

    "fish/conf.d" = {
      source = ../../config/fish/conf.d;
      recursive = true;
    };

    "fish/functions" = {
      source = ../../config/fish/functions;
      recursive = true;
    };
  };

  home.enableNixpkgsReleaseCheck = false;

  home.sessionVariables = {
    EDITOR = "hx";
    VISUAL = "hx";
    MANPAGER = "bat -l man";
  };

  home.shellAliases = {
    # alias for bat
    cat = "bat";
    # alias for bottom
    top = "btm";
    # git aliases
    gs = "git status";
    gc = "git commit";
    gch = "git checkout";
    gp = "git push";
    gpl = "git pull";
  };

  programs.bottom.enable = true;
  programs.devenv = {
    enable = true;
    # The native Fish hook runs `devenv shell` without flags.
    package = pkgs.symlinkJoin {
      name = "devenv";
      paths = [
        (pkgs.writeShellScriptBin "devenv" ''
          for arg in "$@"; do
            case "$arg" in
              --reload|--no-reload) exec ${lib.getExe unstable.devenv} "$@" ;;
              --) break ;;
            esac
          done
          exec ${lib.getExe unstable.devenv} --no-reload "$@"
        '')
        unstable.devenv
      ];
    };
    enableFishIntegration = true;
    settings = {
      tui.statusline.enabled = false;
    };
  };
  programs.direnv = {
    enable = true;
    enableFishIntegration = lib.mkDefault false;
    config = {
      prompt_prefix = false;
      secretspec.enable = true;
    };
  };
  programs.fd.enable = true;
  programs.git.enable = true;
  programs.gh = {
    enable = true;
    settings.aliases.co = "pr checkout";
  };
  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    git = true;
    icons = "always";
    colors = "always";
  };

  programs.delta = {
    enable = true;
    enableJujutsuIntegration = true;
    enableGitIntegration = true;
  };

  programs.fish = {
    enable = true;

    shellAliases = {
      cd = "z";
      cdi = "zi";
    };

    functions = {
      fish_greeting = "";
    };

    interactiveShellInit = ''
      fish_vi_key_bindings
      if set -q REX_BIN_DIR
        fish_add_path --path --prepend --move $REX_BIN_DIR
      end
    '';
  };

  programs.bat = {
    enable = true;

    config = {
      theme = "ansi";
      italic-text = "always";
      map-syntax = [ "*.ignore:Git Ignore" ];
    };
  };

  programs.starship = {
    enable = true;
    package = unstable.starship;
    enableFishIntegration = true;
    enableTransience = true;
    settings = lib.recursiveUpdate starshipConfig {
      add_newline = false;
      command_timeout = 1000;
      fill = {
        symbol = " ";
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
    enableNushellIntegration = false;

    defaultOptions = [
      "--color=16"
      "--color=gutter:-1"
      "--no-mouse"
      "--margin=1"
      "--cycle"
      "--layout=reverse"
      "--height=~60%"
      "--preview-window=wrap"
      "--marker=*"
    ];
  };

  programs.jujutsu = {
    enable = true;
    package = unstable.jujutsu;
    settings = {
      user = {
        email = host.vcs.email;
        name = host.vcs.name;
      };
      ui = {
        default-command = "log";
      };
    };
  };

  programs.jjui = {
    enable = true;
  };

  programs.ghostty.enableFishIntegration = true;
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.man.generateCaches = false;
}
