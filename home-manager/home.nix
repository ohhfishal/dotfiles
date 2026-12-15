{ pkgs, pkgs-unstable, user,  ... }@inputs: {
  imports = [
    inputs.zen-browser.homeModules.twilight
    inputs.nixvim.homeModules.nixvim
  ];

  programs.zen-browser = {
    enable = true;
  };
  programs.nixvim.imports = [ ./nvim/nvim.nix ];

  # Use the with syntax here
  home.packages = [
    # Dev packages
    pkgs-unstable.go
    pkgs.clojure
    pkgs.python311

    pkgs.tmux
    pkgs.tree
    pkgs.xclip
    pkgs.zip
    pkgs.unzip
    pkgs.ripgrep
    pkgs.gnumake
    pkgs.gcc
    pkgs.jq
    pkgs.fzf
    pkgs.fastfetch


    pkgs.starship
    # pkgs.lazyjj

    # C# Gamedev stuff
    pkgs.jetbrains.rider # Unfree
    pkgs.godot_4_5
    pkgs.godot_4_5-mono
    pkgs.dotnetCorePackages.dotnet_10.sdk
    pkgs.dotnetCorePackages.dotnet_10.aspnetcore
    pkgs.powershell

    # General use packages
    pkgs.scrcpy
    pkgs.vlc
    pkgs.amdgpu_top

    # Unfree packages
    pkgs.obsidian

    (pkgs.writeShellScriptBin "updatepkgs" ''
      echo updating flake
      nix flake update --flake ${user.homeDirectory}/config/home-manager
      cat $(which switch)
      switch
    '')

    (pkgs.writeShellScriptBin "updateos" ''
      nixos-rebuild switch
    '')

    # Mirror Android devices to record them
    (pkgs.writeShellScriptBin "mirror" ''
      scrcpy -w -t 
    '')

    (pkgs.writeShellScriptBin "switch" ''
      home-manager switch
    '')
  ];

  # Link config files to the right place
  home.file = {
    ".config/nvim/colors" = {
      source = ./themes/vim;
      recursive = true;
    };
    ".config/eza/theme.yaml" = {
      source = ./themes/eza/one_dark.yaml;
    };
    ".clojure/.cljconf" = {
      source = ./sources/cljconf;
      recursive = true;
    };
    ".clojure/deps.edn" = {
      source = ./sources/clojure/deps.edn;
    };
  };

  programs.git = {
    enable = true;
    settings = {
      init = {
        defaultbranch = "main";
      };
      user = {
        name = "ohhfishal";
        email = "ohhfishal@gmail.com";
      };
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      init = {
        defaultbranch = "main";
      };
      user = {
        name = "ohhfishal";
        email = "ohhfishal@gmail.com";
      };
    };
  };

  programs.tmux = {
    enable = true;
    shell = "${pkgs.zsh}/bin/zsh";
    prefix = "C-a";
    terminal = "screen-256color";
    keyMode =  "vi";
    mouse = true;
    disableConfirmationPrompt = true;
    extraConfig = ''
      # Start of programs.tmux.extraConfig
      bind-key | split-window -h
      bind-key - split-window -v

      set-option -sg escape-time 10
      set -g lock-after-time 0
      set -g renumber-windows on

      set -g status-bg colour247
      set -g window-status-current-style bg=colour239,fg=white
      set -g remain-on-exit off

      bind-key h select-pane -L
      bind-key k select-pane -U
      bind-key j select-pane -D
      bind-key l select-pane -R
    '';
  };

  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    initContent = ''
      bindkey -v
    '';
   
    # oh-my-zsh = {
    #   enable = true;
    #   plugins = [
    #     "git"         # also requires `programs.git.enable = true;`
    #   ];
    #   theme = "robbyrussell";
    # };
  };

  programs.bat = {
    enable = true;
  };

  programs.eza = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    colors = "auto";
    git = true;
    icons = "auto";
    theme = builtins.readFile  themes/eza/one_dark.yaml;
  };

  # programs.zoxide = {
  #   enable = true;
  #   enableZshIntegration = true;
  #   enableBashIntegration = true;
  #   options = [
  #     "--cmd cd"
  #   ];
  # };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    enableJujutsuIntegration = true;
  };

  home.shellAliases = {
    ".." = "cd ..";
    "..." = "cd ../..";
    "...." = "cd ../../..";
    "....." = "cd ../../../..";
    cat = "bat";
    less = "bat";
    ls = "eza";
    grep =  "rg";
    tree = "eza --tree";
    t = "tree";
    l = "eza -l";
    g = "git";
    j = "jj";
    jd = "j diff";
    jl = "j log";
    jc = "j commit";
    js = "j status";
    jp = "j git push";
    jb = "j b";
    jba = " j b a";
    gs = "git status";
    gd = "git diff";
    gp = "git push";
    gl = "git log";
    x = "exit";
    c = "clear";
    v = "nvim";
    config = "cd $HOME/config";
    notes = "cd $NOTES";
    dev = "cd $DEV";
    documents = "cd $DOCUMENTS";
  };

  home.sessionVariables = {
    FOO = "BAR";
    PYTHONPYCACHEPREFIX = "$HOME/.cache/python";
    NOTES = "$HOME/notes";
    DOCUMENTS = "$HOME/Documents";
    DOWNLOADS = "$HOME/Downloads";
    DEV = "$HOME/dev";
    NIX_SHELL_PRESERVE_PROMPT = 1;
    MANPAGER = "bat -plman";
    DOTNET_ROOT = "${pkgs.dotnetCorePackages.dotnet_10.sdk}/share/dotnet";
  };

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  home.username = user.username;
  home.homeDirectory = user.homeDirectory;
  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
