{
  pkgs,
  pkgsUnstable,
  # gpuWrapper,
  # nixglPackages,
  config,
  inputs,
  # lib,
  ...
}:
let
  # installScripts =
  #   if gpuWrapper == "mesa" then
  #     [ "mesa" ]
  #   else if gpuWrapper == "nvidia" then
  #     [
  #       "mesa"
  #       "nvidia"
  #     ]
  #   else
  #     [ ];
  yamlFormatter = pkgs.formats.yaml { };
in
{
  imports = [ ./agents.nix ];

  _module.args = {
    pkgsUnstable = import inputs.nixpkgs-unstable {
      inherit (pkgs.stdenv.hostPlatform) system;
      inherit (config.nixpkgs) config;
    };
  };

  # targets.genericLinux.nixGL = {
  #   packages = nixglPackages;
  #   defaultWrapper = gpuWrapper;
  #   installScripts = installScripts;
  # };

  nix = {
    package = pkgs.nix;
    settings.use-xdg-base-directories = true;
    extraOptions = ''
      !include ${config.xdg.configHome}/nix/local.nix.conf
    '';
  };

  nixpkgs.config.allowUnfreePackages = [
    "claude-code"
    "claude-agent-acp"
    "codex"
    "codex-acp"
    "github-copilot-cli"
    "copilot-language-server"
    # "intelephense"
    "android-cli"
    "antigravity-cli"
  ];

  xdg = {
    configFile = {
      wgetrc = {
        target = "wgetrc";
        text = "hsts-file = ${config.xdg.cacheHome}/wget-hsts";
      };
    };
    dataFile = {
      #   java-debug = {
      #     target = "java-debug";
      #     source = "${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug";
      #   };
      #   java-test = {
      #     target = "java-test";
      #     source = "${pkgs.vscode-extensions.vscjava.vscode-java-test}/share/vscode/extensions/vscjava.vscode-java-test";
      #   };
    };
  };

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home = {
    username = "xecua";
    homeDirectory = "/home/${config.home.username}";
    shell.enableShellIntegration = false;
    preferXdgDirectories = true;

    file = {
      indentconfig = {
        target = ".indentconfig.yaml";
        source = yamlFormatter.generate ".indentconfig.yaml" {
          paths = [ "${./latexindent/setting.yaml}" ];
        };
      };

      # platform-tools は PATH に入れず adb だけ出す (ANDROID_HOME は .zshenv と揃える)
      adb = {
        target = ".local/bin/adb";
        source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.dataHome}/android/sdk/platform-tools/adb";
      };
    };

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "26.05"; # Please read the comment before changing.

    # The home.packages option allows you to install Nix packages into your
    # environment.
    packages =
      (with pkgs; [
        nil
        nixfmt

        # intelephense
        serve
        unar
        sqls
        lazydocker
        termshot
        # browsr
        # gogup # いるかなあ
        captive-browser
        google-clasp
        f2

        oxfmt
        oxlint
        efm-langserver
        vim-language-server
        yaml-language-server
        lemminx
        typos-lsp

        hayagriva
        # xwayland-satellite # これもnixGLいりそう
        usage
        jnv
        # (config.lib.nixGL.wrap neovide) # 動かねえ……
        typescript-go

        (writeShellScriptBin "stylelint-language-server" ''
          exec ${nodejs}/bin/node ${vscode-extensions.stylelint.vscode-stylelint}/share/vscode/extensions/stylelint.vscode-stylelint/dist/index.js "$@"
        '')

        # (writeShellScriptBin "php-debug-adapter" ''
        #   exec ${nodejs}/bin/node ${vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js "$@"
        # '')

        # (writeShellScriptBin "vscode-lldb" ''
        #   exec ${vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
        # '')

        (python314.withPackages (
          ps: with ps; [
            debugpy
          ]
        ))
      ])
      ++ (with pkgsUnstable; [
        claude-agent-acp
        codex-acp
        copilot-language-server
        spec-kit
        bitwarden-cli
        # android-cli は agents.toolSkills (agents.nix) が入れる
        kache
        netwatch
        cf

        tombi
        rumdl
        zmx
        hunk
        tuicr
      ])
      ++ [
        # note: nix flake showでいい感じにoutputが見れる
        inputs.quien.packages.${pkgs.stdenv.hostPlatform.system}.quien
        inputs.elio.packages.${pkgs.stdenv.hostPlatform.system}.elio
        inputs.zeta.packages.${pkgs.stdenv.hostPlatform.system}.zeta
        inputs.goda-mp.packages.${pkgs.stdenv.hostPlatform.system}.goda-mp
        inputs.mddog.packages.${pkgs.stdenv.hostPlatform.system}.mddog
      ];
  };

  mcp-servers.programs = {
    # mcp-servers-nix part
    nixos = {
      enable = true;
      package = pkgsUnstable.mcp-nixos;
    };
  };

  programs = {
    home-manager.enable = true;
    nh = {
      enable = true;
      homeFlake = "${config.xdg.userDirs.projects}/github.com/xecua/dotfiles";
    };

    mcp = {
      # home-manager part
      enable = true;
      servers = {
        postgres = {
          type = "stdio";
          command = "npx";
          args = [
            "@microsoft/postgres-mcp"
            "run"
          ];
        };
        mysql = {
          type = "stdio";
          command = "uvx";
          args = [
            "--from"
            "mysql-mcp-server"
            "mysql_mcp_server"
          ];
        };
      };
    };

    # agents.enableMcpIntegration=trueにするとstoreへのsymlinkになるのでfalseにして、activate時に設定から部分マージする
    github-copilot-cli = {
      enable = true;
      package = pkgsUnstable.github-copilot-cli;
      enableMcpIntegration = false;
    };

    codex = {
      enable = true;
      package = pkgsUnstable.codex;
      enableMcpIntegration = false;
    };

    claude-code = {
      enable = true;
      package = pkgsUnstable.claude-code;
      enableMcpIntegration = true;
      configDir = "${config.xdg.configHome}/claude";
    };

    antigravity-cli = {
      enable = true;
      package = pkgsUnstable.antigravity-cli;
      enableMcpIntegration = false;
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      package = pkgs.direnv.overrideAttrs (oldAttrs: {
        installPhase = ''
          runHook preInstall
        ''
        + (oldAttrs.installPhase or "")
        + ''
          runHook postInstall
        '';
      });
    };
  };
}
